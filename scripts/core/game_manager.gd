extends Node
class_name GameManager

signal objective_updated(fragment_count: int, coin_count: int)
signal message_requested(message: String)
signal inventory_updated(battery_charge: float,reserve_cells: int)
signal demo_completed

@export var required_fragments: int=3
var fragments:=0
var coins:=0
var completed:=false
var opened_chests:=0
var checkpoint_position:=Vector3(0,0.1,4)
var checkpoint_title: String="Начало тропы"
var death_in_progress:=false
var rng:=RandomNumberGenerator.new()
const FRAGMENT_DROP_SCENE: PackedScene = preload("res://scenes/interactables/fragment_drop.tscn")
@onready var player: PlayerController=get_parent().get_node("Player") as PlayerController

func _ready() -> void:
    rng.seed=4721
    add_to_group("game_manager")
    player.prompt_changed.connect(_on_player_prompt)
    player.captured.connect(_on_player_captured)
    player.vitals.died.connect(handle_player_death)
    player.vitals.stamina_changed.connect(_on_stamina_changed)
    player.vitals.health_changed.connect(_on_health_changed)
    player.flashlight_system.battery_changed.connect(_on_battery_changed)
    objective_updated.connect(get_parent().get_node("HUD").set_objective)
    message_requested.connect(get_parent().get_node("HUD").show_message)
    inventory_updated.connect(get_parent().get_node("HUD").set_flashlight_battery)
    objective_updated.emit(fragments,coins)
    message_requested.emit("Найди 3 осколка фонаря. Тропы ведут к старой станции, теплице и святилищу.")
    _on_stamina_changed(player.vitals.stamina,player.vitals.maximum_stamina)
    _on_health_changed(player.vitals.health,player.vitals.maximum_health)
    _on_battery_changed(player.flashlight_system.charge,player.flashlight_system.reserve_cells)

func collect_fragment() -> void:
    if completed: return
    fragments+=1
    coins+=1
    _emit_inventory()
    message_requested.emit("Осколок найден: %d / %d" % [fragments,required_fragments])
    get_tree().call_group("audio_manager","play_pickup")

func reward_chest(_source_player: PlayerController) -> void:
    opened_chests+=1
    var reward_name: String=""
    if fragments<required_fragments and opened_chests<=required_fragments:
        fragments+=1
        reward_name="Осколок фонаря"
    else:
        var roll:=rng.randf()
        if roll<0.24:
            player.flashlight_system.add_battery_cell(1)
            reward_name="Запасная батарея"
        elif roll<0.38:
            player.vitals.heal(24.0)
            reward_name="Тёплый настой: здоровье восстановлено"
        else:
            var found:=rng.randi_range(1,3)
            coins+=found
            reward_name="Монеты: +%d" % found
    _emit_inventory()
    get_parent().get_node("HUD").show_item_popup("НАЙДЕНО",reward_name)
    message_requested.emit("В сундуке: "+reward_name)
    get_tree().call_group("audio_manager","play_pickup")

func complete_objective() -> void:
    if completed: return
    if fragments<required_fragments:
        message_requested.emit("Не хватает осколков: %d / %d" % [fragments,required_fragments])
        return
    completed=true
    message_requested.emit("ФОНАРЬ ВОССТАНОВЛЕН — ДЕМО ПРОЙДЕНО")
    demo_completed.emit()

func show_message(message: String) -> void:
    message_requested.emit(message)

func set_checkpoint(position_value: Vector3,title: String) -> void:
    checkpoint_position=position_value
    checkpoint_title=title
    player.checkpoint_position=position_value
    player.checkpoint_title=title

func purchase_upgrade(upgrade_id: StringName) -> void:
    var prices:Dictionary={&"speed":3,&"stamina":2,&"stun":3,&"health":3,&"resistance":4,&"battery":3}
    var cost:=int(prices.get(upgrade_id,999))
    if coins<cost:
        message_requested.emit("Нужно монет: %d" % cost)
        return
    if player.apply_upgrade(upgrade_id):
        coins-=cost
        _emit_inventory()
        message_requested.emit("Улучшение куплено: "+str(upgrade_id))
        get_tree().call_group("audio_manager","play_pickup")

func handle_player_death() -> void:
    if death_in_progress: return
    death_in_progress=true
    var dropped_fragment := fragments > 0
    if dropped_fragment:
        fragments -= 1
        _spawn_fragment_drop()
    coins=maxi(0,coins-1)
    _emit_inventory()
    var loss_text := "Потеряна 1 монета"
    if dropped_fragment:
        loss_text += " и 1 осколок (его можно вернуть у контрольной точки)"
    message_requested.emit("Ты потерял сознание. " + loss_text + ". Возвращение к точке: " + checkpoint_title)
    get_parent().get_node("HUD").show_death_overlay()
    _respawn_after_delay()


func _spawn_fragment_drop() -> void:
    var drop := FRAGMENT_DROP_SCENE.instantiate() as Node3D
    get_parent().add_child(drop)
    drop.global_position = checkpoint_position + Vector3(1.25, 0.0, -0.5)

func recover_fragment() -> void:
    fragments = mini(required_fragments, fragments + 1)
    _emit_inventory()
    message_requested.emit("Потерянный осколок возвращён. %d / %d" % [fragments, required_fragments])

func _respawn_after_delay() -> void:
    await get_tree().create_timer(2.0).timeout
    player.respawn_at_checkpoint()
    player.vitals.revive_after_death()
    player.set_physics_process(true)
    death_in_progress=false
    get_parent().get_node("HUD").hide_death_overlay()
    message_requested.emit("Ты снова в безопасности. Береги фонарь.")

func _emit_inventory() -> void:
    objective_updated.emit(fragments,coins)
    inventory_updated.emit(player.flashlight_system.charge,player.flashlight_system.reserve_cells)

func _on_player_prompt(message: String) -> void:
    get_parent().get_node("HUD").set_prompt(message)
func _on_player_captured() -> void:
    message_requested.emit("Монстр настиг тебя. Здоровье потеряно.")
func _on_stamina_changed(value: float,maximum: float) -> void:
    get_parent().get_node("HUD").set_stamina(value,maximum)
func _on_health_changed(value: float,maximum: float) -> void:
    get_parent().get_node("HUD").set_health(value,maximum)
func _on_battery_changed(charge: float,cells: int) -> void:
    inventory_updated.emit(charge,cells)
