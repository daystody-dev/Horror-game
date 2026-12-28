extends CharacterBody3D
class_name MonsterAI

enum AIState { PATROL, INVESTIGATE, CHASE, STUNNED }
@export var patrol_speed: float=2.25
@export var chase_speed: float=7.15
@export var sight_distance: float=19.0
@export var hearing_distance: float=13.0
@export var lose_target_after: float=6.5
@export var gravity: float=9.8
@onready var visual: Node3D=$MonsterVisual
var target: PlayerController
var state: AIState=AIState.PATROL
var home_position: Vector3
var last_known_position: Vector3
var investigate_timer:=0.0
var stun_timer:=0.0
var catch_cooldown:=0.0
var forced_hunt_timer:=0.0
var patrol_points:Array[Vector3]=[]
var patrol_index:=0
var alert_cooldown:=0.0

func _ready() -> void:
    add_to_group("stunnable")
    add_to_group("monster")
    home_position=global_position
    last_known_position=home_position
    patrol_points=[home_position+Vector3(7,0,0),home_position+Vector3(7,0,8),home_position+Vector3(-6,0,8),home_position]
    target=get_parent().get_node_or_null("Player") as PlayerController

func is_hunting() -> bool:
    return state==AIState.CHASE or forced_hunt_timer>0.0

func force_hunt(duration: float) -> void:
    forced_hunt_timer=maxf(forced_hunt_timer,duration)
    if target!=null:
        state=AIState.CHASE
        last_known_position=target.global_position
        investigate_timer=duration

func stun(duration: float) -> void:
    stun_timer=maxf(stun_timer,duration)
    state=AIState.STUNNED
    velocity=Vector3.ZERO
    if visual.has_method("set_alert"): visual.call("set_alert",false)

func _physics_process(delta: float) -> void:
    if target==null: return
    catch_cooldown=maxf(0.0,catch_cooldown-delta)
    forced_hunt_timer=maxf(0.0,forced_hunt_timer-delta)
    alert_cooldown=maxf(0.0,alert_cooldown-delta)
    if stun_timer>0.0:
        stun_timer-=delta
        velocity=Vector3.ZERO
        move_and_slide()
        if stun_timer<=0.0:
            state=AIState.INVESTIGATE
            investigate_timer=3.0
            last_known_position=target.global_position
        return
    _update_senses(delta)
    var destination:=_get_destination()
    _move_toward(destination,delta)
    if global_position.distance_to(target.global_position)<1.35 and catch_cooldown<=0.0:
        target.take_monster_hit(global_position)
        catch_cooldown=2.25
        last_known_position=target.global_position
        if target.vitals.health<=0.0:
            state=AIState.INVESTIGATE

func _update_senses(delta: float) -> void:
    var distance:=global_position.distance_to(target.global_position)
    var can_see:=distance<=sight_distance and _has_line_of_sight()
    var can_hear:=distance<=hearing_distance and target.noise_level>=0.48
    if can_see or can_hear or forced_hunt_timer>0.0:
        last_known_position=target.global_position
        state=AIState.CHASE
        investigate_timer=lose_target_after
        if visual.has_method("set_alert"): visual.call("set_alert",true)
    elif state==AIState.CHASE:
        investigate_timer-=delta
        if investigate_timer<=0.0:
            state=AIState.INVESTIGATE
            investigate_timer=7.0
            if visual.has_method("set_alert"): visual.call("set_alert",false)
    elif state==AIState.INVESTIGATE:
        investigate_timer-=delta
        if global_position.distance_to(last_known_position)<1.2 or investigate_timer<=0.0:
            state=AIState.PATROL
    elif state==AIState.PATROL:
        if visual.has_method("set_alert"): visual.call("set_alert",false)

func _has_line_of_sight() -> bool:
    var origin:=global_position+Vector3(0,1.55,0)
    var destination:=target.global_position+Vector3(0,1.2,0)
    var query:=PhysicsRayQueryParameters3D.create(origin,destination)
    query.exclude=[get_rid()]
    query.collide_with_bodies=true
    query.collide_with_areas=false
    var result:=get_world_3d().direct_space_state.intersect_ray(query)
    return result.is_empty() or result.get("collider")==target

func _get_destination() -> Vector3:
    match state:
        AIState.CHASE: return target.global_position
        AIState.INVESTIGATE: return last_known_position
        _:
            var point:=patrol_points[patrol_index]
            if global_position.distance_to(point)<1.5:
                patrol_index=(patrol_index+1)%patrol_points.size()
            return patrol_points[patrol_index]

func _move_toward(destination: Vector3,delta: float) -> void:
    var flat:=Vector3(destination.x,global_position.y,destination.z)
    var direction:=global_position.direction_to(flat)
    direction.y=0.0
    direction=direction.normalized()
    var speed:=chase_speed if state==AIState.CHASE else patrol_speed
    if state==AIState.CHASE and target.noise_level>0.7:
        speed+=0.35
    var origin:=global_position+Vector3(0,1.0,0)
    var forward_hit:=_probe(origin,direction*2.0)
    if not forward_hit.is_empty() and forward_hit.get("collider")!=target:
        var left_dir:=direction.rotated(Vector3.UP,0.72)
        var right_dir:=direction.rotated(Vector3.UP,-0.72)
        var left_hit:=_probe(origin,left_dir*2.0)
        var right_hit:=_probe(origin,right_dir*2.0)
        if left_hit.is_empty() and not right_hit.is_empty(): direction=left_dir
        elif right_hit.is_empty() and not left_hit.is_empty(): direction=right_dir
        else:
            var normal:Vector3=forward_hit.get("normal",Vector3.ZERO)
            direction=(direction+Vector3(normal.x,0,normal.z)*1.5).normalized()
    velocity.x=direction.x*speed
    velocity.z=direction.z*speed
    if not is_on_floor(): velocity.y-=gravity*delta
    else: velocity.y=0.0
    move_and_slide()

func _probe(origin: Vector3,offset: Vector3) -> Dictionary:
    var query:=PhysicsRayQueryParameters3D.create(origin,origin+offset)
    query.exclude=[get_rid()]
    return get_world_3d().direct_space_state.intersect_ray(query)
