extends CharacterBody3D
class_name PlayerController

signal prompt_changed(message: String)
signal captured
@export var walk_speed: float=3.6
@export var run_speed: float=6.0
@export var crouch_speed: float=2.0
@export var jump_velocity: float=4.3
@export var climb_speed: float=2.4
@export var gravity: float=9.8
@onready var collision_shape: CollisionShape3D=$CollisionShape3D
@onready var visual_root: Node3D=$FoxVisual
@onready var head_pivot: Node3D=$HeadPivot
@onready var ladder_sensor: Area3D=$LadderSensor
@onready var vitals: PlayerVitals=$Vitals
@onready var flashlight_system: FlashlightSystem=$FlashlightSystem
@onready var fear_system: PlayerFear=$FearSystem
var noise_level:=0.0
var speed_upgrade:=0.0
var stun_upgrade:=0.0
var crawl_toggled:=false
var checkpoint_position:=Vector3(0,0.1,4)
var checkpoint_title: String="Начало тропы"
var terrain_slow:=1.0
var terrain_slow_time:=0.0
var resistance_upgrade:=0.0

func _ready() -> void:
    collision_shape.shape=collision_shape.shape.duplicate()
    vitals.died.connect(_on_vitals_died)
    add_to_group("player")
    Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
    var ray:=get_node("HeadPivot/Camera3D/InteractionRay") as PlayerInteractor
    ray.prompt_changed.connect(_on_prompt_changed)

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("crawl_toggle"):
        crawl_toggled=not crawl_toggled

func _physics_process(delta: float) -> void:
    if vitals.is_dead: return
    terrain_slow_time=maxf(0.0,terrain_slow_time-delta)
    if terrain_slow_time<=0.0: terrain_slow=1.0
    var input_vector:=Input.get_vector("move_left","move_right","move_forward","move_back")
    var moving:=input_vector.length_squared()>0.01
    var crouched:=Input.is_action_pressed("crouch")
    var crawling:=crawl_toggled
    var low_profile:=crouched or crawling
    _update_stance(delta,crawling,crouched)
    var climbing:=_inside_ladder_area()
    var running:=Input.is_action_pressed("run") and not low_profile and not climbing and moving and vitals.stamina>0.0
    var current_speed:=walk_speed+speed_upgrade
    if low_profile: current_speed=crouch_speed
    elif running: current_speed=run_speed+speed_upgrade
    current_speed*=terrain_slow
    var local_direction:=Vector3(input_vector.x,0.0,input_vector.y)
    var world_direction:Vector3=(global_transform.basis*local_direction).normalized()
    velocity.x=world_direction.x*current_speed
    velocity.z=world_direction.z*current_speed
    if climbing:
        velocity.x=0.0; velocity.z=0.0
        velocity.y=(-input_vector.y)*climb_speed if absf(input_vector.y)>0.05 else 0.0
    else:
        if not is_on_floor(): velocity.y-=gravity*delta
        elif Input.is_action_just_pressed("jump") and not low_profile: velocity.y=jump_velocity
    vitals.update_stamina(running,moving,delta)
    noise_level=1.0 if running else (0.1 if low_profile else 0.38)
    if not moving: noise_level=0.0
    move_and_slide()

func _update_stance(delta: float,crawling: bool,crouched: bool) -> void:
    var target_height:float=0.82 if crawling else (1.15 if crouched else 1.7)
    var shape:=collision_shape.shape as CapsuleShape3D
    shape.height=move_toward(shape.height,target_height,delta*4.0)
    collision_shape.position.y=shape.height*0.5
    visual_root.scale.y=lerpf(0.52,1.0,inverse_lerp(0.82,1.7,shape.height))
    head_pivot.position.y=maxf(0.65,shape.height-0.12)

func _inside_ladder_area() -> bool:
    for area in ladder_sensor.get_overlapping_areas():
        if area is Area3D and area.is_in_group("ladder_area"): return true
    return false

func _on_prompt_changed(message: String) -> void:
    prompt_changed.emit(message)

func take_trap_hit() -> void:
    vitals.take_damage(maxf(6.0,18.0-resistance_upgrade))
    vitals.consume(18.0)

func take_monster_hit(source_position: Vector3) -> void:
    if vitals.take_damage(maxf(10.0,28.0-resistance_upgrade)):
        var direction:=global_position-source_position
        direction.y=0.0
        if direction.length_squared()>0.001:
            velocity+=direction.normalized()*2.2
        captured.emit()

func capture() -> void:
    take_monster_hit(global_position-Vector3.FORWARD)

func set_checkpoint(position_value: Vector3,title: String) -> void:
    checkpoint_position=position_value
    checkpoint_title=title
    get_tree().call_group("game_manager","set_checkpoint",position_value,title)

func respawn_at_checkpoint() -> void:
    global_position=checkpoint_position
    velocity=Vector3.ZERO

func apply_surface_slow(multiplier: float,duration: float) -> void:
    terrain_slow=minf(terrain_slow,multiplier)
    terrain_slow_time=maxf(terrain_slow_time,duration)

func apply_upgrade(upgrade_id: StringName) -> bool:
    match upgrade_id:
        &"speed": speed_upgrade=minf(speed_upgrade+0.35,1.4)
        &"stamina": vitals.increase_maximum(20.0)
        &"stun": stun_upgrade=minf(stun_upgrade+0.8,4.0)
        &"health": vitals.increase_health_maximum(20.0)
        &"resistance": resistance_upgrade=minf(resistance_upgrade+4.0,16.0)
        &"battery": flashlight_system.add_battery_cell(1)
        _:
            return false
    return true

func _on_vitals_died() -> void:
    set_physics_process(false)
    get_tree().call_group("game_manager","handle_player_death")
