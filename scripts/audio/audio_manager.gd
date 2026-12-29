extends Node
class_name AudioManager

const MUSIC_FADE_SECONDS := 1.2

var music_player: AudioStreamPlayer
var alternate_music_player: AudioStreamPlayer
var active_music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var heartbeat_player: AudioStreamPlayer

var music_tracks: Dictionary = {}
var sfx_streams: Dictionary = {}
var fear_level := 0.0
var music_volume := 0.45
var sound_volume := 0.75
var current_track: StringName = &""
var menu_mode := false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    add_to_group("audio_manager")
    _create_players()
    _load_audio()
    set_music_volume(SettingsStore.music_volume)
    set_sound_volume(SettingsStore.sound_volume)
    _play_music(&"explore", true)
    call_deferred("_connect_weather")

func _create_players() -> void:
    music_player = AudioStreamPlayer.new()
    music_player.name = "MusicA"
    add_child(music_player)

    alternate_music_player = AudioStreamPlayer.new()
    alternate_music_player.name = "MusicB"
    add_child(alternate_music_player)
    active_music_player = music_player

    sfx_player = AudioStreamPlayer.new()
    sfx_player.name = "SFXPlayer"
    add_child(sfx_player)

    heartbeat_player = AudioStreamPlayer.new()
    heartbeat_player.name = "FearHeartbeat"
    heartbeat_player.stream = load("res://assets/audio/heartbeat.wav") as AudioStreamWAV
    if heartbeat_player.stream is AudioStreamWAV:
        (heartbeat_player.stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
    heartbeat_player.volume_db = -60.0
    add_child(heartbeat_player)

func _load_audio() -> void:
    # All supplied music is now used: quiet exploration, unsettling weather,
    # a high-threat chase layer, and a pause/menu track.
    music_tracks[&"explore"] = _load_looping_stream("res://assets/audio/Mysterious Peace.mp3")
    music_tracks[&"calm"] = _load_looping_stream("res://assets/audio/cozy_ambience.wav")
    music_tracks[&"tension"] = _load_looping_stream("res://assets/audio/Liminal.mp3")
    music_tracks[&"danger"] = _load_looping_stream("res://assets/audio/Pacificator.mp3")
    music_tracks[&"menu"] = _load_looping_stream("res://assets/audio/Menu.mp3")

    sfx_streams[&"pickup"] = load("res://assets/audio/pickup.wav")
    sfx_streams[&"click"] = load("res://assets/audio/click.wav")
    sfx_streams[&"stun"] = load("res://assets/audio/stun.wav")

func _load_looping_stream(path: String) -> AudioStream:
    var stream := load(path) as AudioStream
    if stream is AudioStreamWAV:
        (stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
    elif stream is AudioStreamMP3:
        (stream as AudioStreamMP3).loop = true
    return stream

func _connect_weather() -> void:
    var weather := get_parent().get_node_or_null("Weather") as WeatherController
    if weather != null:
        weather.weather_changed.connect(_on_weather_changed)
        _on_weather_changed(&"clear", weather.current_weather)

func set_music_volume(value: float) -> void:
    music_volume = clampf(value, 0.0, 1.0)
    if active_music_player != null and active_music_player.playing:
        active_music_player.volume_db = _music_volume_db()

func set_sound_volume(value: float) -> void:
    sound_volume=clampf(value,0.0,1.0)
    if sfx_player!=null:
        sfx_player.volume_db=linear_to_db(maxf(sound_volume,0.001))
    if heartbeat_player!=null and fear_level>0.08:
        heartbeat_player.volume_db=linear_to_db(maxf(0.001,fear_level*0.58*sound_volume))

func set_fear(value: float) -> void:
    fear_level=clampf(value,0.0,1.0)
    if heartbeat_player==null:
        return
    if fear_level>0.08 and not heartbeat_player.playing:
        heartbeat_player.play()
    if fear_level<=0.08:
        heartbeat_player.volume_db=-60.0
    else:
        heartbeat_player.volume_db=linear_to_db(maxf(0.001,fear_level*0.58*sound_volume))
        heartbeat_player.pitch_scale=0.82+fear_level*0.52
    if not menu_mode:
        _select_music_for_state()

func set_menu_mode(active: bool) -> void:
    menu_mode = active
    if menu_mode:
        _play_music(&"menu")
    else:
        _select_music_for_state()

func _on_weather_changed(_old_weather: StringName, new_weather: StringName) -> void:
    if menu_mode or fear_level >= 0.25:
        return
    match new_weather:
        &"storm", &"blood_moon": _play_music(&"tension")
        &"rain": _play_music(&"calm")
        _: _play_music(&"explore")

func _select_music_for_state() -> void:
    if fear_level >= 0.68:
        _play_music(&"danger")
    elif fear_level >= 0.25:
        _play_music(&"tension")
    else:
        _play_music(&"explore")

func _play_music(track_id: StringName, immediate := false) -> void:
    if track_id == current_track or not music_tracks.has(track_id):
        return
    var stream := music_tracks[track_id] as AudioStream
    if stream == null:
        return

    var next_player := alternate_music_player if active_music_player == music_player else music_player
    next_player.stream = stream
    next_player.volume_db = -60.0
    next_player.play()

    var target_volume := _music_volume_db()
    if immediate or not active_music_player.playing:
        active_music_player.stop()
        next_player.volume_db = target_volume
    else:
        var fade := create_tween().set_parallel(true)
        fade.tween_property(active_music_player, "volume_db", -60.0, MUSIC_FADE_SECONDS)
        fade.tween_property(next_player, "volume_db", target_volume, MUSIC_FADE_SECONDS)
        fade.chain().tween_callback(active_music_player.stop)

    active_music_player = next_player
    current_track = track_id

func _music_volume_db() -> float:
    return linear_to_db(maxf(music_volume, 0.001))

func play_pickup() -> void:
    _play_sfx(&"pickup")

func play_ui_click() -> void:
    _play_sfx(&"click")

func play_stun() -> void:
    _play_sfx(&"stun")

func play_trap() -> void:
    _play_sfx(&"stun")

func play_checkpoint() -> void:
    _play_sfx(&"pickup")

func _play_sfx(sound_id: StringName) -> void:
    if sfx_player==null or not sfx_streams.has(sound_id):
        return
    sfx_player.stream=sfx_streams[sound_id] as AudioStream
    sfx_player.play()
