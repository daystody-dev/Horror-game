extends Node
class_name PuddleSystem

const PUDDLE_SCENE: PackedScene = preload("res://scenes/world/puddle.tscn")
var rng:=RandomNumberGenerator.new()
var previous_weather: StringName=&"clear"
var next_spawn_delay:=0.0
var pending_spawn:=false
var world: Node3D

func _ready() -> void:
    rng.seed=88124
    world=get_parent().get_node("World") as Node3D
    var weather:=get_parent().get_node("Weather") as WeatherController
    previous_weather=weather.current_weather
    weather.weather_changed.connect(_on_weather_changed)

func _process(delta: float) -> void:
    if pending_spawn:
        next_spawn_delay-=delta
        if next_spawn_delay<=0.0:
            pending_spawn=false
            _spawn_puddles()

func _on_weather_changed(old_weather: StringName,new_weather: StringName) -> void:
    var was_wet=old_weather==&"rain" or old_weather==&"storm"
    var is_wet=new_weather==&"rain" or new_weather==&"storm"
    if was_wet and not is_wet:
        pending_spawn=true
        next_spawn_delay=4.0

func _spawn_puddles() -> void:
    if world==null:
        return
    for index in range(4):
        var puddle:=PUDDLE_SCENE.instantiate() as RainPuddle
        var point:=Vector2.ZERO
        for attempt in range(60):
            point=Vector2(rng.randf_range(-63.0,63.0),rng.randf_range(-63.0,63.0))
            if point.length()<66.0:
                break
        world.add_child(puddle)
        puddle.global_position=Vector3(point.x,0.035,point.y)
        var size:=rng.randf_range(0.7,1.25)
        puddle.scale=Vector3(size,1.0,size*0.82)
        puddle.starting_scale=puddle.scale
