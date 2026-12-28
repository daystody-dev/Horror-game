extends Node3D
const InputSetup=preload("res://scripts/core/input_setup.gd")
func _ready() -> void:
	InputSetup.install_defaults()
