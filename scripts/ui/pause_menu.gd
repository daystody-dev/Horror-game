extends CanvasLayer
class_name PauseMenu

const SETTINGS_PANEL_SCENE: PackedScene = preload("res://scenes/ui/settings_panel.tscn")
const COZY_THEME = preload("res://scripts/ui/cozy_theme.gd")
var panel: PanelContainer
var content: VBoxContainer
var paused: bool = false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    add_to_group("pause_menu")
    _create_panel()
    _show_main_menu()
    panel.hide()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("pause"):
        var dialogue := get_tree().get_first_node_in_group("dialogue_ui") as DialogueUI
        if dialogue != null and dialogue.is_open:
            dialogue.close_dialogue()
            get_viewport().set_input_as_handled()
            return
        if paused:
            resume_game()
        else:
            open_pause_menu()
        get_viewport().set_input_as_handled()
    elif event.is_action_pressed("upgrade_menu") and not paused:
        open_upgrade_menu()
        get_viewport().set_input_as_handled()

func _create_panel() -> void:
    panel = PanelContainer.new()
    panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    panel.offset_left = -220.0
    panel.offset_right = 220.0
    panel.offset_top = -285.0
    panel.offset_bottom = 285.0
    panel.theme=COZY_THEME.create_theme()
    add_child(panel)
    content = VBoxContainer.new()
    content.add_theme_constant_override("separation", 10)
    panel.add_child(content)

func _clear_content() -> void:
    for child in content.get_children():
        child.queue_free()

func _add_title(text: String) -> void:
    var title := Label.new()
    title.text = text
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 25)
    content.add_child(title)

func _add_button(text: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = Vector2(0.0, 42.0)
    button.pressed.connect(callback)
    content.add_child(button)

func open_pause_menu() -> void:
    paused = true
    get_tree().paused = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    panel.show()
    _show_main_menu()
    get_tree().call_group("audio_manager", "set_menu_mode", true)

func open_upgrade_menu() -> void:
    if not paused:
        paused = true
        get_tree().paused = true
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    panel.show()
    _clear_content()
    _add_title("УЛУЧШЕНИЯ")
    _add_button("Скорость +0.35  •  3 монеты", _buy_speed)
    _add_button("Выносливость +20  •  2 монеты", _buy_stamina)
    _add_button("Вспышка оглушения +0.8 сек  •  3 монеты", _buy_stun)
    _add_button("Максимум здоровья +20  •  3 монеты", _buy_health)
    _add_button("Сопротивление урону  •  4 монеты", _buy_resistance)
    _add_button("Запасная батарея  •  3 монеты", _buy_battery)
    _add_button("Закрыть", resume_game)

func _show_main_menu() -> void:
    _clear_content()
    _add_title("ПАУЗА")
    _add_button("Продолжить", resume_game)
    _add_button("Настройки", _open_settings)
    _add_button("Выйти из игры", _quit_game)

func _open_settings() -> void:
    _clear_content()
    var settings := SETTINGS_PANEL_SCENE.instantiate() as SettingsPanel
    settings.back_requested.connect(_show_main_menu)
    content.add_child(settings)

func _buy_speed() -> void:
    get_tree().call_group("game_manager", "purchase_upgrade", &"speed")

func _buy_stamina() -> void:
    get_tree().call_group("game_manager", "purchase_upgrade", &"stamina")

func _buy_stun() -> void:
    get_tree().call_group("game_manager", "purchase_upgrade", &"stun")
func _buy_health() -> void:
    get_tree().call_group("game_manager", "purchase_upgrade", &"health")
func _buy_resistance() -> void:
    get_tree().call_group("game_manager", "purchase_upgrade", &"resistance")
func _buy_battery() -> void:
    get_tree().call_group("game_manager", "purchase_upgrade", &"battery")

func resume_game() -> void:
    paused = false
    panel.hide()
    get_tree().paused = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    get_tree().call_group("audio_manager", "set_menu_mode", false)

func _quit_game() -> void:
    get_tree().quit()
