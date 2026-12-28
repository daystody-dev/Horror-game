extends InteractableBase
class_name UpgradeShop

func _ready() -> void:
    interaction_prompt = "ПКМ — открыть лавку"
    super._ready()

func interact(_player: PlayerController) -> void:
    get_tree().call_group("pause_menu", "open_upgrade_menu")
