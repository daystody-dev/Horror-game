extends StaticBody3D
class_name CheckpointInteractable
const KIT=preload("res://scripts/visuals/mesh_kit.gd")
@export var checkpoint_name: String="Тихий привал"
func _ready() -> void:
    add_to_group("interactable")
    if get_node_or_null("Marker") == null:
        var marker:=MeshInstance3D.new()
        var mesh:=CylinderMesh.new(); mesh.top_radius=0.52; mesh.bottom_radius=0.72; mesh.height=0.28
        marker.mesh=mesh; marker.position.y=0.14
        marker.material_override=KIT.material("res://assets/textures/stone.png",Color(0.65,0.72,0.68,1))
        add_child(marker)
        var light:=OmniLight3D.new(); light.light_color=Color(0.48,0.83,0.73); light.light_energy=0.55; light.omni_range=5; light.position.y=0.8; add_child(light)
func get_interaction_prompt() -> String:
    return "ПКМ — сохранить точку возвращения"
func interact(player: PlayerController) -> void:
    player.set_checkpoint(global_position+Vector3(0,0.2,1.7),checkpoint_name)
    get_tree().call_group("game_manager","show_message","Точка сохранена: "+checkpoint_name)
