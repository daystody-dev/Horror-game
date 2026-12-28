extends Node3D

@export var vertical_limit: float = 1.35

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        var sensitivity: float = SettingsStore.mouse_sensitivity
        var player_root := get_parent() as Node3D
        if player_root != null:
            player_root.rotate_y(-event.relative.x * sensitivity)
        rotation.x = clampf(rotation.x - event.relative.y * sensitivity, -vertical_limit, vertical_limit)
