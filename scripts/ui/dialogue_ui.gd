extends CanvasLayer
class_name DialogueUI

signal line_changed(speaker: String, line: String)
signal dialogue_closed(speaker: String)

var current_speaker := ""
var panel: PanelContainer
var speaker_label: Label
var text_label: Label
var hint_label: Label
var lines: Array[String] = []
var line_index := 0
var visible_count := 0
var type_timer := 0.0
var current_text := ""
var is_open := false
var _wait_for_open_input_release := false
const COZY_THEME = preload("res://scripts/ui/cozy_theme.gd")

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    add_to_group("dialogue_ui")
    _build()

func _build() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.theme = COZY_THEME.create_theme()
    add_child(root)
    panel = PanelContainer.new()
    panel.anchor_left=0.5; panel.anchor_right=0.5
    panel.anchor_top=1.0; panel.anchor_bottom=1.0
    panel.offset_left=-390; panel.offset_right=390
    panel.offset_top=-190; panel.offset_bottom=-28
    var style:=StyleBoxFlat.new()
    style.bg_color=Color(0.045,0.055,0.075,0.96)
    style.border_color=Color(0.75,0.59,0.34,0.95)
    style.set_border_width_all(2)
    style.set_corner_radius_all(16)
    style.content_margin_left=22; style.content_margin_right=22
    style.content_margin_top=14; style.content_margin_bottom=12
    panel.add_theme_stylebox_override("panel",style)
    root.add_child(panel)
    var column:=VBoxContainer.new()
    column.add_theme_constant_override("separation",8)
    panel.add_child(column)
    speaker_label=Label.new()
    speaker_label.add_theme_font_size_override("font_size",20)
    speaker_label.add_theme_color_override("font_color",Color(0.98,0.79,0.48))
    column.add_child(speaker_label)
    text_label=Label.new()
    text_label.custom_minimum_size=Vector2(0,70)
    text_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    text_label.add_theme_font_size_override("font_size",18)
    text_label.add_theme_color_override("font_color",Color(0.91,0.9,0.84))
    column.add_child(text_label)
    hint_label=Label.new()
    hint_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
    hint_label.text="E / ПКМ — далее     Esc — закрыть"
    hint_label.add_theme_color_override("font_color",Color(0.63,0.67,0.72))
    column.add_child(hint_label)
    panel.hide()

func show_dialogue(speaker: String, dialogue_lines: Array) -> void:
    if is_open:
        close_dialogue()
    lines.clear()
    for value in dialogue_lines:
        lines.append(str(value))
    if lines.is_empty():
        return
    line_index=0
    current_speaker=speaker
    is_open=true
    _wait_for_open_input_release=true
    panel.show()
    _show_current_line()

func _show_current_line() -> void:
    current_text=lines[line_index]
    line_changed.emit(current_speaker,current_text)
    visible_count=0
    type_timer=0.0
    text_label.text=current_text
    text_label.visible_characters=0
    get_tree().call_group("voice_system","speak_line",current_text,1.0)

func _process(delta: float) -> void:
    if not is_open:
        return
    if _wait_for_open_input_release:
        if not Input.is_action_pressed("interact") and not Input.is_action_pressed("dialogue_next"):
            _wait_for_open_input_release=false
        type_timer += delta
        visible_count=mini(current_text.length(),int(type_timer*48.0))
        text_label.visible_characters=visible_count
        return
    type_timer += delta
    visible_count=mini(current_text.length(),int(type_timer*48.0))
    text_label.visible_characters=visible_count
    if Input.is_action_just_pressed("dialogue_next") or Input.is_action_just_pressed("interact"):
        advance()
    if Input.is_action_just_pressed("pause"):
        close_dialogue()

func advance() -> void:
    if visible_count < current_text.length():
        visible_count=current_text.length()
        text_label.visible_characters=-1
        return
    line_index += 1
    if line_index >= lines.size():
        close_dialogue()
    else:
        _show_current_line()

func close_dialogue() -> void:
    if not is_open:
        return
    is_open=false
    _wait_for_open_input_release=false
    panel.hide()
    dialogue_closed.emit(current_speaker)
    current_speaker=""
    get_tree().call_group("voice_system","stop")
