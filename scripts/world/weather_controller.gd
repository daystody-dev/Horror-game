extends Node
class_name WeatherController
signal weather_changed(old_weather: StringName,new_weather: StringName)

@export var full_day_seconds: float = 600.0
@export var minimum_weather_seconds: float = 50.0
@export var maximum_weather_seconds: float = 95.0
@onready var world_environment: WorldEnvironment = get_node("../World/WorldEnvironment") as WorldEnvironment
@onready var sun: DirectionalLight3D = get_node("../World/Sun") as DirectionalLight3D
@onready var player: PlayerController = get_node("../Player") as PlayerController

var environment_resource: Environment
var day_phase: float = 0.28
var weather_timer: float = 0.0
var current_weather: StringName = &"clear"
var rng := RandomNumberGenerator.new()
var rain: CPUParticles3D
var lightning_timer: float = 0.0
var lightning_flash_time: float = 0.0

func _ready() -> void:
    add_to_group("weather_controller")
    rng.seed=4722
    _create_environment()
    _create_rain()
    _choose_weather()

func _process(delta: float) -> void:
    day_phase = fposmod(day_phase + delta / maxf(full_day_seconds, 60.0), 1.0)
    weather_timer -= delta
    if weather_timer <= 0.0:
        _choose_weather()
    _update_day_night()
    if is_instance_valid(player) and is_instance_valid(rain):
        rain.global_position = player.global_position + Vector3(0.0, 7.0, 0.0)
    _update_lightning(delta)

func _create_environment() -> void:
    environment_resource = Environment.new()
    environment_resource.background_mode = Environment.BG_COLOR
    environment_resource.background_color = Color(0.12, 0.15, 0.21, 1.0)
    environment_resource.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment_resource.ambient_light_color = Color(0.42, 0.45, 0.55, 1.0)
    environment_resource.ambient_light_energy = 0.5
    environment_resource.fog_enabled = true
    environment_resource.fog_light_color = Color(0.2, 0.23, 0.3, 1.0)
    environment_resource.fog_density = 0.011
    world_environment.environment = environment_resource

func _create_rain() -> void:
    rain = CPUParticles3D.new()
    rain.name = "RainParticles"
    rain.amount = 64
    rain.lifetime = 1.35
    rain.emitting = false
    rain.visibility_aabb = AABB(Vector3(-15.0, -9.0, -15.0), Vector3(30.0, 18.0, 30.0))
    rain.direction = Vector3(0.0, -1.0, 0.0)
    rain.gravity = Vector3(0.0, -9.8, 0.0)
    rain.initial_velocity_min = 8.0
    rain.initial_velocity_max = 11.0
    rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
    rain.emission_box_extents = Vector3(14.0, 2.0, 14.0)
    var drop := BoxMesh.new()
    drop.size = Vector3(0.018, 0.28, 0.018)
    rain.mesh = drop
    add_child(rain)

func _choose_weather() -> void:
    var previous_weather:=current_weather
    weather_timer = rng.randf_range(minimum_weather_seconds, maximum_weather_seconds)
    var roll := rng.randf()
    if roll < 0.045:
        current_weather = &"blood_moon"
    elif roll < 0.11:
        current_weather = &"storm"
    elif roll < 0.42:
        current_weather = &"rain"
    else:
        current_weather = &"clear"
    rain.emitting = current_weather == &"rain" or current_weather == &"storm"
    get_tree().call_group("hud", "set_blood_moon", current_weather == &"blood_moon")
    if previous_weather!=current_weather:
        weather_changed.emit(previous_weather,current_weather)

func _update_day_night() -> void:
    var sun_height := sin(day_phase * TAU)
    var daylight := clampf(0.18 + maxf(0.0, sun_height) * 0.82, 0.12, 1.0)
    sun.rotation_degrees = Vector3(-25.0 - day_phase * 360.0, -35.0, 0.0)
    sun.light_energy = daylight * (0.55 if current_weather == &"rain" or current_weather == &"storm" else 0.9)
    environment_resource.ambient_light_energy = 0.22 + daylight * 0.38
    environment_resource.fog_density = 0.021 if current_weather == &"rain" or current_weather == &"storm" else 0.011
    if current_weather == &"blood_moon":
        environment_resource.ambient_light_color = Color(0.55, 0.24, 0.25, 1.0)
        environment_resource.fog_light_color = Color(0.35, 0.13, 0.16, 1.0)
    else:
        environment_resource.ambient_light_color = Color(0.42, 0.45, 0.55, 1.0)
        environment_resource.fog_light_color = Color(0.2, 0.23, 0.3, 1.0)

func _update_lightning(delta: float) -> void:
    if current_weather != &"storm":
        lightning_timer = 0.0
        lightning_flash_time = 0.0
        return
    lightning_timer -= delta
    if lightning_timer <= 0.0:
        lightning_timer = rng.randf_range(7.0, 14.0)
        lightning_flash_time = 0.16
    if lightning_flash_time > 0.0:
        lightning_flash_time -= delta
        sun.light_energy = 1.8
