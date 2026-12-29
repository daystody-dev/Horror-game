extends Node
class_name FlashlightSystem

signal battery_changed(charge: float, reserve_cells: int)
signal light_state_changed(enabled: bool)

@export var drain_per_second: float = 0.08
@export var stun_cost: float = 4.0
@export var reload_threshold: float = 72.0
@onready var light: SpotLight3D = get_node("../HeadPivot/Camera3D/Flashlight") as SpotLight3D
var charge := 100.0
var reserve_cells := 1
var enabled := true
var event_blackout_time := 0.0

func _ready() -> void:
    light.light_energy = 2.65
    light.spot_range = 21.0
    light.spot_angle = 37.0
    light.spot_angle_attenuation = 1.7
    light.spot_attenuation = 1.35
    light.shadow_enabled = false
    light.light_color = Color(1.0,0.88,0.68,1.0)
    light.visible = true
    enabled = true
    _emit_state()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("flashlight"):
        toggle()
        get_viewport().set_input_as_handled()
    elif event.is_action_pressed("reload_flashlight"):
        reload_cell()
        get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
    if event_blackout_time > 0.0:
        event_blackout_time = maxf(0.0,event_blackout_time-delta)
    if enabled and charge > 0.0 and event_blackout_time <= 0.0:
        charge = maxf(0.0,charge-drain_per_second*delta)
        if charge <= 0.0:
            enabled = false
            _emit_state()
        if Engine.get_physics_frames() % 10 == 0:
            battery_changed.emit(charge,reserve_cells)
    light.visible = enabled and charge > 0.0 and event_blackout_time <= 0.0

func toggle() -> void:
    if charge <= 0.0 and reserve_cells > 0:
        reload_cell()
    if charge <= 0.0:
        get_tree().call_group("game_manager","show_message","Батарея фонаря разряжена. Нажми R для замены.")
        return
    enabled = not enabled
    _emit_state()

func add_battery_cell(count: int = 1) -> void:
    reserve_cells = mini(reserve_cells + count,4)
    battery_changed.emit(charge,reserve_cells)
    get_tree().call_group("game_manager","show_message","Найдена батарея для фонаря.")

func restore_charge(amount: float) -> void:
    charge = minf(100.0, charge + maxf(amount, 0.0))
    _emit_state()

func reload_cell() -> void:
    if reserve_cells <= 0:
        get_tree().call_group("game_manager","show_message","Запасных батарей нет.")
        return
    if charge >= reload_threshold:
        get_tree().call_group("game_manager","show_message","Батарея ещё достаточно заряжена.")
        return
    reserve_cells -= 1
    charge = 100.0
    enabled = true
    _emit_state()
    get_tree().call_group("audio_manager","play_pickup")
    get_tree().call_group("game_manager","show_message","Батарея заменена. Заряд 100%.")

func spend_for_stun() -> bool:
    if not enabled or charge < stun_cost:
        return false
    charge = maxf(0.0,charge-stun_cost)
    battery_changed.emit(charge,reserve_cells)
    return true

func start_blackout(duration: float) -> void:
    event_blackout_time = maxf(event_blackout_time,duration)
    light.visible = false

func get_charge() -> float:
    return charge

func _emit_state() -> void:
    light_state_changed.emit(enabled)
    light.visible = enabled and charge > 0.0 and event_blackout_time <= 0.0
    battery_changed.emit(charge,reserve_cells)
