extends InteractableBase
class_name TrapInteractable

var triggered: bool = false

func _ready() -> void:
    interaction_prompt = "ПКМ — проверить ловушку"
    super._ready()

func interact(player: PlayerController) -> void:
    if triggered:
        return
    triggered = true
    player.take_trap_hit()
    get_tree().call_group("game_manager", "show_message", "Ловушка сработала: часть выносливости потеряна.")
    visible = false
    collision_layer = 0
    collision_mask = 0
