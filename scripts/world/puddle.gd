extends Area3D
class_name RainPuddle

@export var drying_seconds: float = 125.0
@export var slow_multiplier: float = 0.72

var age := 0.0
var starting_scale := Vector3.ONE
var _player_inside: PlayerController

func _ready() -> void:
    starting_scale=scale
    var surface:=get_node_or_null("Surface") as MeshInstance3D
    if surface!=null:
        var water:=StandardMaterial3D.new()
        water.albedo_texture=load("res://assets/textures/water.png") as Texture2D
        water.albedo_color=Color(0.62,0.82,0.9,0.55)
        water.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
        water.roughness=0.16
        water.metallic=0.12
        surface.material_override=water
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _physics_process(_delta: float) -> void:
    # Refresh a short effect while standing in water. Once the player leaves,
    # the effect naturally expires instead of permanently changing movement.
    if is_instance_valid(_player_inside):
        _player_inside.apply_surface_slow(slow_multiplier, 0.18)

func _process(delta: float) -> void:
    age += delta
    var remaining := clampf(1.0-age/maxf(drying_seconds,1.0),0.0,1.0)
    scale=starting_scale*Vector3(0.45+remaining*0.55,1.0,0.45+remaining*0.55)
    if age >= drying_seconds:
        queue_free()

func _on_body_entered(body: Node3D) -> void:
    if body is PlayerController:
        _player_inside=body as PlayerController
        _player_inside.apply_surface_slow(slow_multiplier, 0.18)

func _on_body_exited(body: Node3D) -> void:
    if body == _player_inside:
        _player_inside=null
