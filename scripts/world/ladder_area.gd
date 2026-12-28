extends Area3D

func _ready() -> void:
    add_to_group("ladder_area")
    collision_layer = 4
    collision_mask = 0
