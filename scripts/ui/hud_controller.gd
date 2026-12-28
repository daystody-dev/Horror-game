extends CanvasLayer
class_name HUDController

var objective_label: Label
var counter_label: Label
var prompt_label: Label
var message_label: Label
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var battery_bar: ProgressBar
var battery_label: Label
var fear_bar: ProgressBar
var overlay: ColorRect
var death_overlay: ColorRect
var item_panel: PanelContainer
var item_label: Label
var item_timer:=0.0
var message_time:=0.0
var vhs_strength:=0.18
var root_control: Control
const COZY_THEME = preload("res://scripts/ui/cozy_theme.gd")

func _ready() -> void:
    add_to_group("hud")
    _build_interface()
    set_vhs_strength(SettingsStore.vhs_strength)

func _build_interface() -> void:
    root_control=Control.new()
    root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root_control.mouse_filter=Control.MOUSE_FILTER_IGNORE
    root_control.theme=COZY_THEME.create_theme()
    add_child(root_control)
    overlay=ColorRect.new()
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
    var shader_material:=ShaderMaterial.new()
    shader_material.shader=load("res://shaders/vhs_overlay.gdshader") as Shader
    overlay.material=shader_material
    root_control.add_child(overlay)
    _build_top_card()
    _build_status_card()
    _build_prompt_and_messages()
    _build_item_popup()
    death_overlay=ColorRect.new()
    death_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    death_overlay.color=Color(0.06,0.015,0.025,0.78)
    death_overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
    death_overlay.visible=false
    root_control.add_child(death_overlay)
    var death_text:=Label.new()
    death_text.text="ТЕМНОТА СМЫКАЕТСЯ\nТы возвращаешься к последнему привалу..."
    death_text.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    death_text.offset_left=-290; death_text.offset_right=290
    death_text.offset_top=-55; death_text.offset_bottom=55
    death_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    death_text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    death_text.add_theme_font_size_override("font_size",25)
    death_text.add_theme_color_override("font_color",Color(1.0,0.82,0.75))
    death_overlay.add_child(death_text)

func _panel_style() -> StyleBoxFlat:
    var style:=StyleBoxFlat.new()
    style.bg_color=Color(0.035,0.05,0.065,0.77)
    style.border_color=Color(0.64,0.54,0.39,0.82)
    style.set_border_width_all(1)
    style.set_corner_radius_all(12)
    style.content_margin_left=14; style.content_margin_right=14
    style.content_margin_top=10; style.content_margin_bottom=10
    return style

func _build_top_card() -> void:
    var card:=PanelContainer.new()
    card.position=Vector2(18,16)
    card.custom_minimum_size=Vector2(360,76)
    card.add_theme_stylebox_override("panel",_panel_style())
    root_control.add_child(card)
    var column:=VBoxContainer.new()
    column.add_theme_constant_override("separation",3)
    card.add_child(column)
    objective_label=Label.new()
    objective_label.text="ЗАДАНИЕ  /  Найди осколки фонаря"
    objective_label.add_theme_font_size_override("font_size",17)
    objective_label.add_theme_color_override("font_color",Color(0.98,0.83,0.59))
    column.add_child(objective_label)
    counter_label=Label.new()
    counter_label.text="Осколки: 0 / 3      Монеты: 0"
    counter_label.add_theme_font_size_override("font_size",14)
    counter_label.add_theme_color_override("font_color",Color(0.84,0.87,0.89))
    column.add_child(counter_label)

func _build_status_card() -> void:
    var card:=PanelContainer.new()
    card.anchor_left=1.0; card.anchor_right=1.0
    card.offset_left=-270; card.offset_right=-18
    card.offset_top=16; card.offset_bottom=174
    card.add_theme_stylebox_override("panel",_panel_style())
    root_control.add_child(card)
    var column:=VBoxContainer.new()
    column.add_theme_constant_override("separation",5)
    card.add_child(column)
    _add_status_title(column,"ЗДОРОВЬЕ")
    health_bar=_make_bar(column,Color(0.72,0.22,0.28))
    _add_status_title(column,"ВЫНОСЛИВОСТЬ")
    stamina_bar=_make_bar(column,Color(0.77,0.63,0.34))
    _add_status_title(column,"ФОНАРЬ")
    battery_bar=_make_bar(column,Color(0.94,0.78,0.43))
    battery_label=Label.new()
    battery_label.add_theme_font_size_override("font_size",12)
    battery_label.add_theme_color_override("font_color",Color(0.86,0.84,0.77))
    column.add_child(battery_label)
    fear_bar=_make_bar(column,Color(0.66,0.22,0.31))
    fear_bar.visible=false

func _add_status_title(parent: VBoxContainer,title: String) -> void:
    var label:=Label.new()
    label.text=title
    label.add_theme_font_size_override("font_size",11)
    label.add_theme_color_override("font_color",Color(0.71,0.76,0.78))
    parent.add_child(label)

func _make_bar(parent: VBoxContainer,color_value: Color) -> ProgressBar:
    var bar:=ProgressBar.new()
    bar.custom_minimum_size=Vector2(0,10)
    bar.max_value=100
    bar.value=100
    bar.show_percentage=false
    var background:=StyleBoxFlat.new(); background.bg_color=Color(0.1,0.12,0.14,0.92); background.set_corner_radius_all(5)
    var fill:=StyleBoxFlat.new(); fill.bg_color=color_value; fill.set_corner_radius_all(5)
    bar.add_theme_stylebox_override("background",background)
    bar.add_theme_stylebox_override("fill",fill)
    parent.add_child(bar)
    return bar

func _build_prompt_and_messages() -> void:
    prompt_label=Label.new()
    prompt_label.anchor_left=0.5; prompt_label.anchor_right=0.5
    prompt_label.anchor_top=1.0; prompt_label.anchor_bottom=1.0
    prompt_label.offset_left=-250; prompt_label.offset_right=250
    prompt_label.offset_top=-78; prompt_label.offset_bottom=-48
    prompt_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    prompt_label.add_theme_font_size_override("font_size",18)
    prompt_label.add_theme_color_override("font_color",Color(1.0,0.9,0.71))
    root_control.add_child(prompt_label)
    message_label=Label.new()
    message_label.anchor_left=0.5; message_label.anchor_right=0.5
    message_label.offset_left=-380; message_label.offset_right=380
    message_label.offset_top=108; message_label.offset_bottom=150
    message_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    message_label.add_theme_font_size_override("font_size",18)
    message_label.add_theme_color_override("font_color",Color(1.0,0.82,0.62))
    message_label.add_theme_color_override("font_shadow_color",Color(0,0,0,0.8))
    message_label.add_theme_constant_override("shadow_offset_x",2)
    message_label.add_theme_constant_override("shadow_offset_y",2)
    root_control.add_child(message_label)
    var reticle:=Label.new()
    reticle.text="·"
    reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    reticle.offset_left=-8; reticle.offset_right=8; reticle.offset_top=-12; reticle.offset_bottom=12
    reticle.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    reticle.add_theme_font_size_override("font_size",26)
    reticle.add_theme_color_override("font_color",Color(0.97,0.89,0.72,0.72))
    root_control.add_child(reticle)

func _build_item_popup() -> void:
    item_panel=PanelContainer.new()
    item_panel.anchor_left=0.5; item_panel.anchor_right=0.5
    item_panel.offset_left=-170; item_panel.offset_right=170
    item_panel.offset_top=185; item_panel.offset_bottom=250
    item_panel.add_theme_stylebox_override("panel",_panel_style())
    root_control.add_child(item_panel)
    item_label=Label.new()
    item_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    item_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    item_label.add_theme_font_size_override("font_size",18)
    item_label.add_theme_color_override("font_color",Color(1.0,0.85,0.54))
    item_panel.add_child(item_label)
    item_panel.hide()

func set_objective(fragment_count: int,coin_count: int) -> void:
    counter_label.text="Осколки: %d / 3      Монеты: %d" % [fragment_count,coin_count]
func set_prompt(message: String) -> void: prompt_label.text=message
func set_stamina(value: float,maximum: float) -> void:
    stamina_bar.max_value=maximum; stamina_bar.value=value
func set_health(value: float,maximum: float) -> void:
    health_bar.max_value=maximum; health_bar.value=value
func set_flashlight_battery(charge: float,cells: int) -> void:
    battery_bar.value=charge
    battery_label.text="%d%%   •   запас: %d   •   R — замена" % [roundi(charge),cells]
func set_fear(value: float,panic: float) -> void:
    var shader:=overlay.material as ShaderMaterial
    if shader!=null:
        shader.set_shader_parameter("fear",panic)
    fear_bar.value=value*100.0
    fear_bar.visible=value>0.22
func show_message(message: String) -> void:
    message_label.text=message
    message_time=4.5
func show_item_popup(title: String,item: String) -> void:
    item_label.text=title+"\n"+item
    item_panel.show()
    item_timer=3.0
func show_death_overlay() -> void: death_overlay.show()
func hide_death_overlay() -> void: death_overlay.hide()
func set_vhs_strength(value: float) -> void:
    vhs_strength=value
    if overlay!=null and overlay.material is ShaderMaterial:
        (overlay.material as ShaderMaterial).set_shader_parameter("strength",value)
func set_blood_moon(active: bool) -> void:
    if overlay!=null and overlay.material is ShaderMaterial:
        (overlay.material as ShaderMaterial).set_shader_parameter("blood_tint",1.0 if active else 0.0)

func _process(delta: float) -> void:
    if message_time>0.0:
        message_time-=delta
        if message_time<=0.0: message_label.text=""
    if item_timer>0.0:
        item_timer-=delta
        if item_timer<=0.0: item_panel.hide()
