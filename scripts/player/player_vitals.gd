extends Node
class_name PlayerVitals

signal stamina_changed(value: float, maximum: float)
signal health_changed(value: float, maximum: float)
signal damaged(amount: float)
signal died

@export var maximum_stamina: float = 100.0
@export var drain_per_second: float = 20.0
@export var recovery_per_second: float = 14.0
@export var maximum_health: float = 100.0
var stamina: float = 100.0
var health: float = 100.0
var invulnerability_time := 0.0
var is_dead := false

func _ready() -> void:
    stamina = maximum_stamina
    health = maximum_health
    _emit_all()

func _process(delta: float) -> void:
    invulnerability_time = maxf(0.0, invulnerability_time - delta)

func update_stamina(is_running: bool, is_moving: bool, delta: float) -> void:
    if is_running and is_moving:
        stamina = maxf(0.0, stamina - drain_per_second * delta)
    else:
        stamina = minf(maximum_stamina, stamina + recovery_per_second * delta)
    stamina_changed.emit(stamina, maximum_stamina)

func take_damage(amount: float) -> bool:
    if is_dead or invulnerability_time > 0.0 or amount <= 0.0:
        return false
    health = maxf(0.0, health - amount)
    invulnerability_time = 1.15
    damaged.emit(amount)
    health_changed.emit(health, maximum_health)
    if health <= 0.0:
        is_dead = true
        died.emit()
    return true

func heal(amount: float) -> void:
    if is_dead:
        return
    health = minf(maximum_health, health + maxf(amount,0.0))
    health_changed.emit(health, maximum_health)

func consume(amount: float) -> void:
    stamina = maxf(0.0, stamina - amount)
    stamina_changed.emit(stamina, maximum_stamina)

func restore_stamina(amount: float) -> void:
    if is_dead:
        return
    stamina = minf(maximum_stamina, stamina + maxf(amount, 0.0))
    stamina_changed.emit(stamina, maximum_stamina)

func increase_maximum(amount: float) -> void:
    maximum_stamina += amount
    stamina = minf(maximum_stamina, stamina + amount)
    stamina_changed.emit(stamina, maximum_stamina)

func increase_health_maximum(amount: float) -> void:
    maximum_health += amount
    health = minf(maximum_health, health + amount)
    health_changed.emit(health, maximum_health)

func refill() -> void:
    stamina = maximum_stamina
    health = maximum_health
    is_dead = false
    invulnerability_time = 2.0
    _emit_all()

func revive_after_death() -> void:
    is_dead = false
    health = maxf(45.0, maximum_health * 0.62)
    stamina = maximum_stamina * 0.72
    invulnerability_time = 2.8
    _emit_all()

func _emit_all() -> void:
    stamina_changed.emit(stamina, maximum_stamina)
    health_changed.emit(health, maximum_health)
