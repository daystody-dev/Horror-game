extends InteractableBase
class_name FragmentDrop

var phase := 0.0
@onready var visual: Node3D = $Visual

func _ready() -> void:
    interaction_prompt = "ПКМ — поднять потерянный осколок"
    super._ready()

func _process(delta: float) -> void:
    phase += delta
    if is_instance_valid(visual):
        visual.position.y = 0.42 + sin(phase * 2.4) * 0.07
        visual.rotation.y += delta * 0.85

func interact(_player: PlayerController) -> void:
    get_tree().call_group("game_manager", "recover_fragment")
    get_tree().call_group("audio_manager", "play_pickup")
    queue_free()
