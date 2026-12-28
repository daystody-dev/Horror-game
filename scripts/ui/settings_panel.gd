extends ScrollContainer
class_name SettingsPanel

signal back_requested

var stack: VBoxContainer

const InputSetup = preload("res://scripts/core/input_setup.gd")
const COZY_THEME = preload("res://scripts/ui/cozy_theme.gd")
var waiting_for_action: String = ""
var binding_buttons: Dictionary = {}

func _ready() -> void:
    theme = COZY_THEME.create_theme()
    custom_minimum_size = Vector2(400.0, 400.0)
    stack = VBoxContainer.new()
    stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    stack.custom_minimum_size = Vector2(380.0, 620.0)
    add_child(stack)
    _build()

func _build() -> void:
    var title := Label.new()
    title.text = "НАСТРОЙКИ"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 22)
    stack.add_child(title)

    _add_slider("Громкость музыки", SettingsStore.music_volume, SettingsStore.set_music_volume)
    _add_slider("Громкость звуков", SettingsStore.sound_volume, SettingsStore.set_sound_volume)
    _add_slider("Сила VHS", SettingsStore.vhs_strength, SettingsStore.set_vhs_strength)
    _add_slider("Чувствительность мыши", _normalized_sensitivity(), _set_sensitivity)
    var voice_toggle := CheckButton.new()
    var voice_system := get_tree().get_first_node_in_group("voice_system") as VoiceSystem
    var voice_available := voice_system != null and voice_system.has_voice()
    voice_toggle.text = "Системный голос NPC (TTS)"
    voice_toggle.button_pressed = SettingsStore.voice_enabled and voice_available
    voice_toggle.disabled = not voice_available
    voice_toggle.toggled.connect(SettingsStore.set_voice_enabled)
    stack.add_child(voice_toggle)
    var voice_note := Label.new()
    voice_note.text = "Русский голос ОС не найден — диалоги останутся текстовыми." if not voice_available else "Голос использует установленный русский голос ОС."
    voice_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    voice_note.add_theme_font_size_override("font_size",12)
    stack.add_child(voice_note)

    var quality_label := Label.new()
    quality_label.text = "Качество 3D"
    stack.add_child(quality_label)
    var quality := OptionButton.new()
    quality.add_item("Низкое", 0)
    quality.add_item("Среднее", 1)
    quality.add_item("Высокое", 2)
    quality.select(SettingsStore.quality_level)
    quality.item_selected.connect(SettingsStore.set_quality_level)
    stack.add_child(quality)

    var controls_title := Label.new()
    controls_title.text = "Назначение клавиш"
    controls_title.add_theme_font_size_override("font_size", 17)
    stack.add_child(controls_title)
    var actions: Array[String] = [
        "move_forward", "move_back", "move_left", "move_right", "run",
        "jump", "crouch", "crawl_toggle", "flashlight", "reload_flashlight", "dialogue_next", "upgrade_menu", "pause"
    ]
    for action_name in actions:
        var row := HBoxContainer.new()
        var label := Label.new()
        label.text = _action_label(action_name)
        label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(label)
        var bind_button := Button.new()
        bind_button.text = _binding_text(action_name)
        bind_button.pressed.connect(_begin_rebind.bind(action_name))
        row.add_child(bind_button)
        binding_buttons[action_name] = bind_button
        stack.add_child(row)

    var back := Button.new()
    back.text = "Назад"
    back.pressed.connect(func() -> void: back_requested.emit())
    stack.add_child(back)

func _add_slider(label_text: String, initial_value: float, callback: Callable) -> void:
    var label := Label.new()
    label.text = label_text
    stack.add_child(label)
    var slider := HSlider.new()
    slider.min_value = 0.0
    slider.max_value = 1.0
    slider.step = 0.01
    slider.value = initial_value
    slider.value_changed.connect(callback)
    stack.add_child(slider)

func _normalized_sensitivity() -> float:
    return inverse_lerp(0.0005, 0.01, SettingsStore.mouse_sensitivity)

func _set_sensitivity(value: float) -> void:
    SettingsStore.set_mouse_sensitivity(lerpf(0.0005, 0.01, value))

func _begin_rebind(action_name: String) -> void:
    waiting_for_action = action_name
    var button := binding_buttons[action_name] as Button
    button.text = "Нажми клавишу..."

func _input(event: InputEvent) -> void:
    if waiting_for_action.is_empty():
        return
    if event is InputEventKey and event.pressed and not event.echo:
        if event.physical_keycode == KEY_ESCAPE:
            var cancelled_action := waiting_for_action
            waiting_for_action = ""
            var cancelled_button := binding_buttons[cancelled_action] as Button
            cancelled_button.text = _binding_text(cancelled_action)
            get_viewport().set_input_as_handled()
            return
        InputSetup.rebind_action(waiting_for_action, event.physical_keycode)
        var button := binding_buttons[waiting_for_action] as Button
        button.text = _binding_text(waiting_for_action)
        waiting_for_action = ""
        get_viewport().set_input_as_handled()

func _binding_text(action_name: String) -> String:
    var events := InputMap.action_get_events(action_name)
    if events.is_empty():
        return "—"
    var event := events[0]
    if event is InputEventKey:
        return OS.get_keycode_string((event as InputEventKey).physical_keycode)
    return "Назначено"

func _action_label(action_name: String) -> String:
    var labels := {
        "move_forward": "Вперёд", "move_back": "Назад", "move_left": "Влево",
        "move_right": "Вправо", "run": "Бег", "jump": "Прыжок",
        "crouch": "Присесть", "crawl_toggle": "Ползать", "flashlight": "Фонарь", "reload_flashlight": "Сменить батарею", "dialogue_next": "Следующая реплика",
        "upgrade_menu": "Улучшения", "pause": "Пауза"
    }
    return str(labels.get(action_name, action_name))
