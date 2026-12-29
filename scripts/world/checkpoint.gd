extends StaticBody3D
class_name CheckpointInteractable

const KIT=preload("res://scripts/visuals/mesh_kit.gd")

@export var checkpoint_name: String="Тихий привал"
@export var rest_cooldown_seconds: float = 35.0
@export var rest_health: float = 16.0
@export var rest_flashlight_charge: float = 12.0

var rest_remaining := 0.0
var glow: OmniLight3D

func _ready() -> void:
    add_to_group("interactable")
    if get_node_or_null("Marker") == null:
        var marker:=MeshInstance3D.new()
        marker.name="Marker"
        var mesh:=CylinderMesh.new(); mesh.top_radius=0.52; mesh.bottom_radius=0.72; mesh.height=0.28
        marker.mesh=mesh; marker.position.y=0.14
        marker.material_override=KIT.material("res://assets/textures/stone.png",Color(0.65,0.72,0.68,1))
        add_child(marker)
        glow=OmniLight3D.new()
        glow.name="SanctuaryLight"
        glow.light_color=Color(0.48,0.83,0.73)
        glow.light_energy=0.55
        glow.omni_range=5
        glow.position.y=0.8
        add_child(glow)
    else:
        glow=get_node_or_null("SanctuaryLight") as OmniLight3D

func _process(delta: float) -> void:
    rest_remaining=maxf(0.0,rest_remaining-delta)
    if glow != null:
        var pulse := 0.08 * sin(Time.get_ticks_msec() * 0.003)
        glow.light_energy = 0.6 + pulse if rest_remaining <= 0.0 else 0.28

func get_interaction_prompt() -> String:
    if rest_remaining <= 0.0:
        return "ПКМ — сохранить точку и передохнуть"
    return "ПКМ — сохранить точку возвращения"

func interact(player: PlayerController) -> void:
    player.set_checkpoint(global_position+Vector3(0,0.2,1.7),checkpoint_name)
    if rest_remaining > 0.0:
        get_tree().call_group("game_manager","show_message","Точка сохранена: "+checkpoint_name)
        return

    rest_remaining=rest_cooldown_seconds
    player.vitals.heal(rest_health)
    player.vitals.restore_stamina(45.0)
    player.flashlight_system.restore_charge(rest_flashlight_charge)
    player.fear_system.calm(0.3)
    get_tree().call_group("audio_manager","play_checkpoint")
    get_tree().call_group(
        "game_manager",
        "show_message",
        "Тихий привал: здоровье, выносливость и заряд немного восстановлены."
    )
