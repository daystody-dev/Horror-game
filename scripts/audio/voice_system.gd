extends Node
class_name VoiceSystem

var voice_id := ""
var available := false
var enabled := false

func _ready() -> void:
    add_to_group("voice_system")
    var russian := DisplayServer.tts_get_voices_for_language("ru")
    if not russian.is_empty():
        voice_id = russian[0]
        available = true
    enabled = bool(SettingsStore.voice_enabled) and available

func set_enabled(value: bool) -> void:
    enabled = value and available
    if value and not available:
        push_warning("No system TTS voice was returned; dialogue stays text-only.")

func has_voice() -> bool:
    return available

func speak_line(text_value: String, pitch: float = 1.0) -> void:
    if not enabled or not available or text_value.is_empty():
        return
    DisplayServer.tts_stop()
    DisplayServer.tts_speak(text_value,voice_id,72,pitch,0.96,0,true)

func stop() -> void:
    if available:
        DisplayServer.tts_stop()
