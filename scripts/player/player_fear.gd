extends Node
class_name PlayerFear

signal fear_changed(fear: float, panic: float)
@export var rise_speed: float = 0.72
@export var calm_speed: float = 0.16
var fear := 0.0
var panic := 0.0
var event_bonus := 0.0
var _send_timer := 0.0

func _process(delta: float) -> void:
    var player := get_parent() as CharacterBody3D
    if player == null:
        return
    var desired := 0.0
    var monster := get_tree().get_first_node_in_group("monster") as Node3D
    if monster != null:
        var distance := player.global_position.distance_to(monster.global_position)
        desired = clampf(1.0-distance/24.0,0.0,1.0)*0.72
        if monster.has_method("is_hunting") and bool(monster.call("is_hunting")):
            desired = minf(1.0,desired+0.28)
            if distance < 8.0:
                desired = 1.0
    desired = clampf(desired+event_bonus,0.0,1.0)
    fear = move_toward(fear,desired,(rise_speed if desired>fear else calm_speed)*delta)
    var vitals := player.get_node_or_null("Vitals")
    var health_ratio := 1.0
    if vitals != null:
        var max_health := maxf(float(vitals.get("maximum_health")),1.0)
        health_ratio = clampf(float(vitals.get("health"))/max_health,0.0,1.0)
    panic = clampf(fear*0.88 + (1.0-health_ratio)*0.12,0.0,1.0)
    _send_timer -= delta
    if _send_timer <= 0.0:
        _send_timer = 0.06
        fear_changed.emit(fear,panic)
        get_tree().call_group("hud","set_fear",fear,panic)
        get_tree().call_group("audio_manager","set_fear",fear)

func set_event_bonus(value: float) -> void:
    # Positive values raise fear during hunts; negative values let sanctuary
    # events such as fireflies calm the player down.
    event_bonus = clampf(value,-0.6,0.6)

func calm(amount: float) -> void:
    fear = maxf(0.0, fear - maxf(amount, 0.0))
    panic = minf(panic, fear)
    fear_changed.emit(fear,panic)
