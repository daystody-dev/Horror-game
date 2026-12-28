extends Node

signal settings_changed

const SETTINGS_PATH := "user://fox_vhs_settings.cfg"
var music_volume: float = 0.45
var sound_volume: float = 0.75
var mouse_sensitivity: float = 0.0025
var vhs_strength: float = 0.18
var quality_level: int = 1
var voice_enabled: bool = false
var key_bindings: Dictionary = {}
var _config := ConfigFile.new()

func _ready() -> void:
    var error := _config.load(SETTINGS_PATH)
    if error == OK:
        music_volume = float(_config.get_value("audio", "music", music_volume))
        sound_volume = float(_config.get_value("audio", "sound", sound_volume))
        mouse_sensitivity = float(_config.get_value("controls", "sensitivity", mouse_sensitivity))
        vhs_strength = float(_config.get_value("video", "vhs", vhs_strength))
        quality_level = int(_config.get_value("video", "quality", quality_level))
        voice_enabled = bool(_config.get_value("audio", "voice_enabled", voice_enabled))
        key_bindings = _config.get_value("controls", "keys", {})
    music_volume = clampf(music_volume, 0.0, 1.0)
    sound_volume = clampf(sound_volume, 0.0, 1.0)
    mouse_sensitivity = clampf(mouse_sensitivity, 0.0005, 0.01)
    vhs_strength = clampf(vhs_strength, 0.0, 1.0)
    quality_level = clampi(quality_level, 0, 2)
    var quality_scales: Array[float] = [0.65, 0.82, 1.0]
    get_viewport().scaling_3d_scale = quality_scales[quality_level]

func get_key_binding(action_name: String, default_key: int) -> int:
    return int(key_bindings.get(action_name, default_key))

func set_key_binding(action_name: String, keycode: int) -> void:
    key_bindings[action_name] = keycode
    _config.set_value("controls", "keys", key_bindings)
    _save()

func set_music_volume(value: float) -> void:
    music_volume = clampf(value, 0.0, 1.0)
    get_tree().call_group("audio_manager", "set_music_volume", music_volume)
    _save()

func set_sound_volume(value: float) -> void:
    sound_volume = clampf(value, 0.0, 1.0)
    get_tree().call_group("audio_manager", "set_sound_volume", sound_volume)
    _save()

func set_mouse_sensitivity(value: float) -> void:
    mouse_sensitivity = clampf(value, 0.0005, 0.01)
    _save()

func set_vhs_strength(value: float) -> void:
    vhs_strength = clampf(value, 0.0, 1.0)
    get_tree().call_group("hud", "set_vhs_strength", vhs_strength)
    _save()

func set_voice_enabled(value: bool) -> void:
    var voice_system := get_tree().get_first_node_in_group("voice_system")
    var voice_available := voice_system != null and voice_system.has_method("has_voice") and bool(voice_system.call("has_voice"))
    voice_enabled = value and voice_available
    get_tree().call_group("voice_system","set_enabled",voice_enabled)
    _save()

func set_quality_level(value: int) -> void:
    quality_level = clampi(value, 0, 2)
    var scales: Array[float] = [0.65, 0.82, 1.0]
    get_viewport().scaling_3d_scale = scales[quality_level]
    _save()

func _save() -> void:
    _config.set_value("audio", "music", music_volume)
    _config.set_value("audio", "sound", sound_volume)
    _config.set_value("controls", "sensitivity", mouse_sensitivity)
    _config.set_value("video", "vhs", vhs_strength)
    _config.set_value("video", "quality", quality_level)
    _config.set_value("audio", "voice_enabled", voice_enabled)
    _config.set_value("controls", "keys", key_bindings)
    _config.save(SETTINGS_PATH)
    settings_changed.emit()
