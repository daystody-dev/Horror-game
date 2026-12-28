extends Node3D
const KIT=preload("res://scripts/visuals/mesh_kit.gd")
var phase:=0.0
var crowns:Array[Node3D]=[]
func _ready() -> void:
    var trunk_body:=StaticBody3D.new()
    trunk_body.position.y=1.3
    var trunk_collision:=CollisionShape3D.new()
    var trunk_shape:=CylinderShape3D.new()
    trunk_shape.radius=0.34
    trunk_shape.height=2.6
    trunk_collision.shape=trunk_shape
    trunk_body.add_child(trunk_collision)
    add_child(trunk_body)
    var bark:=KIT.material("res://assets/textures/bark.png")
    var leaf:=KIT.material("res://assets/textures/moss.png",Color(0.82,0.97,0.79,1))
    var trunk:=CylinderMesh.new(); trunk.top_radius=0.2; trunk.bottom_radius=0.36; trunk.height=3.2; trunk.radial_segments=8
    var base:=Node3D.new(); base.position.y=1.6; add_child(base)
    KIT.add_mesh(base,"Bark",trunk,bark,Vector3.ZERO)
    for i in range(5):
        var crown:=Node3D.new(); crown.position=Vector3(randf_range(-0.5,0.5),2.6+float(i%2)*0.48,randf_range(-0.5,0.5)); add_child(crown); crowns.append(crown)
        var shape:=KIT.sphere(randf_range(0.78,1.2),8,5)
        KIT.add_mesh(crown,"LeafCluster",shape,leaf,Vector3.ZERO,Vector3(1.0,0.9,1.0))
    var roots:=KIT.material("res://assets/textures/wood.png")
    for i in range(4):
        var root_mesh:=CylinderMesh.new(); root_mesh.top_radius=0.03; root_mesh.bottom_radius=0.12; root_mesh.height=0.75; root_mesh.radial_segments=6
        var a:=TAU*float(i)/4.0
        KIT.add_mesh(self,"Root",root_mesh,roots,Vector3(cos(a)*0.35,0.18,sin(a)*0.35),Vector3(1,1,0.8),Vector3(0,0,a))
func _process(delta: float) -> void:
    phase+=delta
    for i in range(crowns.size()):
        crowns[i].rotation.z=sin(phase*0.5+float(i))*0.025
