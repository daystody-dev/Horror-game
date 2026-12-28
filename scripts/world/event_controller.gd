extends Node
class_name WorldEventController

signal event_started(title: String, description: String)
signal event_finished(title: String)
@export var minimum_interval: float=85.0
@export var maximum_interval: float=145.0
var timer:=30.0
var active_time:=0.0
var active_title: String=""
var rng:=RandomNumberGenerator.new()
var player: PlayerController
var monster: MonsterAI
var firefly_swarm: Node3D
const FIREFLY_SCENE: PackedScene=preload("res://scenes/world/firefly_swarm.tscn")

func _ready() -> void:
    rng.seed=90125
    player=get_parent().get_node("Player") as PlayerController
    monster=get_parent().get_node("Monster") as MonsterAI
    add_to_group("world_events")

func _process(delta: float) -> void:
    if active_time>0.0:
        active_time-=delta
        if active_time<=0.0:
            _end_event()
        return
    timer-=delta
    if timer<=0.0:
        timer=rng.randf_range(minimum_interval,maximum_interval)
        _start_random_event()

func _start_random_event() -> void:
    match rng.randi_range(0,3):
        0:
            _begin("Тихий час","Лес внезапно замолкает. Слушай шаги и не беги без причины.",22.0)
            if player!=null: player.fear_system.set_event_bonus(0.16)
        1:
            _begin("Охота","Монстр заметил движение. Он будет искать тебя активнее.",24.0)
            if monster!=null: monster.force_hunt(24.0)
            if player!=null: player.fear_system.set_event_bonus(0.24)
        2:
            _begin("Сбой фонаря","Свет на мгновение гаснет. Держись ближе к тропе.",8.0)
            if player!=null: player.flashlight_system.start_blackout(4.0)
        _:
            _begin("Светлячки","На тропах появились редкие светлячки. Можно немного передохнуть.",18.0)
            if player!=null: player.fear_system.set_event_bonus(-0.12)
            firefly_swarm=FIREFLY_SCENE.instantiate() as Node3D
            get_parent().get_node("World").add_child(firefly_swarm)

func _begin(title: String,description: String,duration: float) -> void:
    active_title=title
    active_time=duration
    event_started.emit(title,description)
    get_tree().call_group("audio_manager","play_ui_click")
    get_tree().call_group("game_manager","show_message",title+" — "+description)

func _end_event() -> void:
    event_finished.emit(active_title)
    if player!=null: player.fear_system.set_event_bonus(0.0)
    if is_instance_valid(firefly_swarm): firefly_swarm.queue_free()
    active_title=""
