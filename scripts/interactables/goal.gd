extends InteractableBase
class_name GoalAltar

func _ready() -> void:
    interaction_prompt = "ПКМ — восстановить фонарь"
    super._ready()

func interact(_player: PlayerController) -> void:
    get_tree().call_group("game_manager", "complete_objective")
