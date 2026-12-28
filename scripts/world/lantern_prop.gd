extends Node3D
class_name LanternProp
const KIT=preload("res://scripts/visuals/mesh_kit.gd")
var phase:=0.0
var glow: OmniLight3D
func _ready() -> void:
    var wood:=KIT.material("res://assets/textures/bark.png")
    var brass:=KIT.material("res://assets/textures/metal.png",Color(0.9,0.72,0.42,1),0.45,0.55)
    var glass:=KIT.material("",Color(1.0,0.69,0.32,0.75),0.2)
    var pole:=CylinderMesh.new(); pole.top_radius=0.08; pole.bottom_radius=0.13; pole.height=2.3; pole.radial_segments=7
    KIT.add_mesh(self,"WoodPost",pole,wood,Vector3(0,1.15,0))
    KIT.add_mesh(self,"LanternBase",CylinderMesh.new(),brass,Vector3(0,2.35,0),Vector3(0.35,0.08,0.35))
    KIT.add_mesh(self,"LanternGlass",KIT.sphere(0.2,9,6),glass,Vector3(0,2.62,0),Vector3(0.8,1.1,0.8))
    KIT.add_mesh(self,"LanternTop",KIT.cone(0.26,0.22,8),brass,Vector3(0,2.84,0))
    glow=OmniLight3D.new(); glow.light_color=Color(1.0,0.62,0.29); glow.light_energy=0.72; glow.omni_range=7.5
    glow.shadow_enabled=false; glow.position=Vector3(0,2.58,0); add_child(glow)
func _process(delta: float) -> void:
    phase+=delta
    if glow!=null:
        glow.light_energy=0.68+sin(phase*2.7)*0.045+sin(phase*7.1)*0.025
