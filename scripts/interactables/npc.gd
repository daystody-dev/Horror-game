extends InteractableBase
class_name VillageNPC

@export var npc_title: String="Житель деревни"
@export_range(0,4,1) var dialogue_variant: int=0
@onready var model: Node3D=$Visual
const COZY_THEME = preload("res://scripts/ui/cozy_theme.gd")
var bubble: Label3D
var bubble_timer:=0.0
var in_dialogue:=false
var dialogue_sets: Array[Array]=[
    ["Ты тоже слышишь, как лес шепчет по ночам?", "Фонарь когда-то освещал всю долину.", "Три осколка спрятаны в разных местах.", "Не иди за красными огоньками: они любят уводить с тропы.", "Вернёшь свет — и дорога домой снова станет видна."],
    ["Добро пожаловать в мою лавку.", "Я меняю монеты на полезные улучшения.", "Выносливость поможет убежать, а спокойствие — не растеряться.", "Батареи редкие. Береги фонарь и выключай его в безопасных местах.", "Проверяй сундуки: иногда там лежит кое-что особенное."],
    ["Старый вокзал закрыли после последней грозы.", "На рельсах остались следы, но поездов здесь больше нет.", "Я видел свет в окне даже тогда, когда станция пустовала.", "Если услышишь звонок — не отвечай сразу.", "Лучше держись ближе к фонарям."],
    ["В теплице ещё растут травы, хотя садовник давно ушёл.", "Лужи после дождя скользкие и тянут сапоги вниз.", "В сухую погоду тропа становится тише.", "Я оставила у костра немного тёплого чая.", "Иногда уют — это тоже способ выжить."],
    ["Я отмечаю места, где почва светится ночью.", "У старого святилища лежит камень с тремя выемками.", "Осколки подходят к ним, будто сами помнят путь.", "Монстр быстрее реагирует на бег и шум.", "Не бойся прятаться и пережидать его поиски."]
]

func _ready() -> void:
    interaction_prompt="ПКМ — поговорить"
    super._ready()
    bubble=Label3D.new()
    bubble.name="SpeechBubble"
    bubble.billboard=BaseMaterial3D.BILLBOARD_ENABLED
    bubble.font=COZY_THEME.create_theme().default_font
    bubble.font_size=42
    bubble.pixel_size=0.003
    bubble.outline_size=11
    bubble.outline_modulate=Color(0.035,0.045,0.065,0.98)
    bubble.modulate=Color(1.0,0.91,0.75,1.0)
    bubble.position=Vector3(0,2.82,0)
    bubble.no_depth_test=false
    bubble.text=""
    bubble.visible=false
    add_child(bubble)
    call_deferred("_connect_dialogue_ui")

func _connect_dialogue_ui() -> void:
    var ui:=get_tree().get_first_node_in_group("dialogue_ui") as DialogueUI
    if ui==null:
        return
    if not ui.line_changed.is_connected(_on_dialogue_line_changed):
        ui.line_changed.connect(_on_dialogue_line_changed)
    if not ui.dialogue_closed.is_connected(_on_dialogue_closed):
        ui.dialogue_closed.connect(_on_dialogue_closed)

func _process(delta: float) -> void:
    if in_dialogue:
        bubble.visible=true
        return
    bubble_timer=maxf(0.0,bubble_timer-delta)
    var player:=get_tree().get_first_node_in_group("player") as PlayerController
    if player==null:
        bubble.visible=bubble_timer>0.0
        return
    var near:=global_position.distance_to(player.global_position)<8.0
    if bubble_timer<=0.0:
        bubble.visible=near
        bubble.text="ПКМ  •  поговорить" if near else ""

func interact(_player: PlayerController) -> void:
    var selected:=dialogue_sets[clampi(dialogue_variant,0,dialogue_sets.size()-1)]
    bubble.text=selected[0]
    bubble.visible=true
    bubble_timer=7.0
    get_tree().call_group("dialogue_ui","show_dialogue",npc_title,selected)
    if is_instance_valid(model) and model.has_method("wave"):
        model.call("wave")

func _on_dialogue_line_changed(speaker: String,line: String) -> void:
    if speaker!=npc_title:
        return
    in_dialogue=true
    bubble.text=line
    bubble.visible=true

func _on_dialogue_closed(speaker: String) -> void:
    if speaker!=npc_title:
        return
    in_dialogue=false
    bubble_timer=1.5
