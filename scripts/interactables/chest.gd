extends InteractableBase
class_name ChestInteractable

@onready var visual: Node3D=$ChestVisual
@onready var collision: CollisionShape3D=$CollisionShape3D
var opened:=false
var _player: PlayerController

func _ready() -> void:
    interaction_prompt="ПКМ — открыть сундук"
    super._ready()

func interact(player: PlayerController) -> void:
    if opened: return
    opened=true
    _player=player
    collision.set_deferred("disabled",true)
    interaction_prompt=""
    visual.play_open()
    get_tree().call_group("audio_manager","play_pickup")
    _finish_open.call_deferred()

func _finish_open() -> void:
    await get_tree().create_timer(0.52).timeout
    get_tree().call_group("game_manager","reward_chest",_player)
    await get_tree().create_timer(0.85).timeout
    var tween:=create_tween().set_parallel(true)
    tween.tween_property(visual,"scale",Vector3(0.1,0.1,0.1),0.48).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
    tween.tween_property(visual,"position:y",visual.position.y-0.15,0.48)
    await tween.finished
    queue_free()
