extends Node3D
class_name FirstPersonHand

const KIT=preload("res://scripts/visuals/mesh_kit.gd")
var phase:=0.0
var lens: MeshInstance3D
var flashlight_system: FlashlightSystem

func _ready() -> void:
    var sleeve:=KIT.material("res://assets/textures/linen.png")
    var cuff:=KIT.material("res://assets/textures/cloth_red.png")
    var skin:=KIT.material("res://assets/textures/linen.png",Color(1.0,0.82,0.75,1))
    var metal:=KIT.material("res://assets/textures/metal.png",Color(0.44,0.48,0.54,1),0.34,0.72)
    KIT.add_mesh(self,"Forearm",KIT.capsule(0.105,0.48),sleeve,Vector3(0.34,-0.36,-0.42),Vector3(1.0,1.0,0.88),Vector3(1.18,0.0,-0.18))
    KIT.add_mesh(self,"Cuff",KIT.capsule(0.11,0.12),cuff,Vector3(0.34,-0.18,-0.55),Vector3(1,0.55,0.9),Vector3(1.18,0,-0.18))
    KIT.add_mesh(self,"Palm",KIT.sphere(0.12,10,7),skin,Vector3(0.37,-0.16,-0.64),Vector3(1.0,0.78,0.74))
    KIT.add_mesh(self,"Thumb",KIT.sphere(0.07,8,6),skin,Vector3(0.25,-0.18,-0.63),Vector3(1.0,0.75,0.7),Vector3(0,0,-0.6))
    KIT.add_mesh(self,"Bow",KIT.sphere(0.045,8,6),cuff,Vector3(0.34,-0.13,-0.56),Vector3(1.6,0.7,0.45))
    var barrel:=CylinderMesh.new()
    barrel.top_radius=0.052; barrel.bottom_radius=0.064; barrel.height=0.42; barrel.radial_segments=12
    KIT.add_mesh(self,"FlashlightBarrel",barrel,metal,Vector3(0.22,-0.27,-0.86),Vector3.ONE,Vector3(PI*0.5,0.0,-0.14))
    var bezel:=CylinderMesh.new()
    bezel.top_radius=0.09; bezel.bottom_radius=0.09; bezel.height=0.075; bezel.radial_segments=12
    KIT.add_mesh(self,"FlashlightBezel",bezel,metal,Vector3(0.22,-0.27,-1.07),Vector3.ONE,Vector3(PI*0.5,0.0,-0.14))
    var lens_material:=KIT.material("",Color(1.0,0.84,0.52,1.0),0.16,0.0)
    lens_material.emission_enabled=true
    lens_material.emission=Color(1.0,0.72,0.34,1.0)
    lens_material.emission_energy_multiplier=1.1
    lens=KIT.add_mesh(self,"FlashlightLens",KIT.sphere(0.068,10,7),lens_material,Vector3(0.22,-0.27,-1.115),Vector3(1.0,1.0,0.35))
    for child in get_children():
        if child is MeshInstance3D:
            (child as MeshInstance3D).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    call_deferred("_bind_flashlight")

func _bind_flashlight() -> void:
    var player_node:=get_parent().get_parent().get_parent()
    flashlight_system=player_node.get_node_or_null("FlashlightSystem") as FlashlightSystem
    _sync_lens()

func _process(delta: float) -> void:
    phase += delta
    position.y=-0.015+sin(phase*2.2)*0.012
    rotation.z=sin(phase*1.1)*0.012
    _sync_lens()

func _sync_lens() -> void:
    if lens==null or flashlight_system==null:
        return
    lens.visible=flashlight_system.light.visible
