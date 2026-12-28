extends RayCast3D
class_name PlayerInteractor

signal prompt_changed(message: String)
@export var default_stun_duration: float=2.8
@export var stun_cooldown: float=4.8
var _cooldown_left:=0.0
var _current_target: Node
var _player: Node3D
var _last_prompt: String=""

func _ready() -> void:
    _player=get_node("../../..") as Node3D
    if _player!=null: add_exception(_player)
    enabled=true
    collide_with_areas=false
    collide_with_bodies=true

func _physics_process(delta: float) -> void:
    _cooldown_left=maxf(0.0,_cooldown_left-delta)

    # Right mouse is also used to advance dialogue. Do not let the world
    # interaction ray reopen the NPC dialogue on the same click.
    var dialogue := get_tree().get_first_node_in_group("dialogue_ui") as DialogueUI
    if dialogue != null and dialogue.is_open:
        _clear_prompt()
        return

    force_raycast_update()
    _current_target=get_collider() as Node
    var prompt:=""
    if _current_target!=null and _current_target.is_in_group("interactable"):
        if _current_target.has_method("get_interaction_prompt"):
            prompt=str(_current_target.call("get_interaction_prompt"))
        if Input.is_action_just_pressed("interact"):
            _current_target.call("interact",_player)
    if prompt!=_last_prompt:
        _last_prompt=prompt
        prompt_changed.emit(prompt)
    if Input.is_action_just_pressed("stun") and _cooldown_left<=0.0:
        if _player==null or _current_target==null or not _current_target.is_in_group("stunnable"):
            return
        var flashlight:=_player.get_node_or_null("FlashlightSystem") as FlashlightSystem
        if flashlight==null or not flashlight.spend_for_stun():
            get_tree().call_group("game_manager","show_message","Для вспышки нужен включённый фонарь и заряд.")
            return
        var stun_bonus:=float(_player.get("stun_upgrade"))
        _current_target.call("stun",default_stun_duration+stun_bonus)
        _cooldown_left=stun_cooldown
        get_tree().call_group("audio_manager","play_stun")

func _clear_prompt() -> void:
    if _last_prompt.is_empty():
        return
    _last_prompt=""
    prompt_changed.emit("")
