extends Node
class_name AudioManager
var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var heartbeat_player: AudioStreamPlayer
var sfx_streams: Dictionary={}
var fear_level:=0.0
var sound_volume:=0.75

func _ready() -> void:
    add_to_group("audio_manager")
    music_player=AudioStreamPlayer.new(); music_player.name="AmbientMusic"
    music_player.stream=load("res://assets/audio/cozy_ambience.wav") as AudioStreamWAV
    if music_player.stream is AudioStreamWAV: (music_player.stream as AudioStreamWAV).loop_mode=AudioStreamWAV.LOOP_FORWARD
    add_child(music_player)
    sfx_player=AudioStreamPlayer.new(); sfx_player.name="SFXPlayer"; add_child(sfx_player)
    heartbeat_player=AudioStreamPlayer.new(); heartbeat_player.name="FearHeartbeat"
    heartbeat_player.stream=load("res://assets/audio/heartbeat.wav") as AudioStreamWAV
    if heartbeat_player.stream is AudioStreamWAV: (heartbeat_player.stream as AudioStreamWAV).loop_mode=AudioStreamWAV.LOOP_FORWARD
    heartbeat_player.volume_db=-60.0; add_child(heartbeat_player)
    sfx_streams[&"pickup"]=load("res://assets/audio/pickup.wav")
    sfx_streams[&"click"]=load("res://assets/audio/click.wav")
    sfx_streams[&"stun"]=load("res://assets/audio/stun.wav")
    set_music_volume(SettingsStore.music_volume)
    set_sound_volume(SettingsStore.sound_volume)
    music_player.play()

func set_music_volume(value: float) -> void:
    if music_player!=null: music_player.volume_db=linear_to_db(maxf(value,0.001))
func set_sound_volume(value: float) -> void:
    sound_volume=clampf(value,0.0,1.0)
    if sfx_player!=null: sfx_player.volume_db=linear_to_db(maxf(sound_volume,0.001))
    if heartbeat_player!=null and fear_level>0.08:
        heartbeat_player.volume_db=linear_to_db(maxf(0.001,fear_level*0.58*sound_volume))
func set_fear(value: float) -> void:
    fear_level=clampf(value,0.0,1.0)
    if heartbeat_player==null: return
    if fear_level>0.08 and not heartbeat_player.playing: heartbeat_player.play()
    if fear_level<=0.08:
        heartbeat_player.volume_db=-60.0
    else:
        heartbeat_player.volume_db=linear_to_db(maxf(0.001,fear_level*0.58*sound_volume))
        heartbeat_player.pitch_scale=0.82+fear_level*0.52
func play_pickup() -> void: _play_sfx(&"pickup")
func play_ui_click() -> void: _play_sfx(&"click")
func play_stun() -> void: _play_sfx(&"stun")
func _play_sfx(sound_id: StringName) -> void:
    if sfx_player==null or not sfx_streams.has(sound_id): return
    sfx_player.stream=sfx_streams[sound_id] as AudioStream
    sfx_player.play()
