extends Area3D
class_name TrapInteractable

@onready var collision: CollisionShape3D = $CollisionShape3D
@onready var visual: Node3D = $TrapVisual

var triggered := false

func _ready() -> void:
    # A trap is a hazard, not a chest: it activates when the player steps on it.
    body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
    if triggered or not body is PlayerController:
        return

    triggered = true
    monitoring = false
    collision.set_deferred("disabled", true)

    var player := body as PlayerController
    player.take_trap_hit()
    get_tree().call_group(
        "game_manager",
        "show_message",
        "Ловушка сработала: здоровье и выносливость снижены."
    )
    get_tree().call_group("audio_manager", "play_trap")

    # Keep the visual briefly so the player understands what happened,
    # then remove both the model and collision safely.
    await get_tree().create_timer(0.35).timeout
    queue_free()
