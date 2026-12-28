extends StaticBody3D
class_name InteractableBase

@export var interaction_prompt: String = "ПКМ — использовать"

func _ready() -> void:
    add_to_group("interactable")

func get_interaction_prompt() -> String:
    return interaction_prompt

func interact(_player: PlayerController) -> void:
    pass
