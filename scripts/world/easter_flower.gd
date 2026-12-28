extends Node3D
const KIT=preload("res://scripts/visuals/mesh_kit.gd")
var phase:=0.0
func _ready() -> void:
    var petal_mat:=KIT.material("res://assets/textures/cloth_red.png",Color(0.88,0.72,0.24,1))
    var face_mat:=KIT.material("",Color(0.95,0.79,0.26,1),0.85)
    var stem_mat:=KIT.material("res://assets/textures/moss.png")
    var face:=KIT.add_mesh(self,"SmallRoundBloom",KIT.sphere(0.22,9,6),face_mat,Vector3(0,0.42,0),Vector3(1,1,0.6))
    var stem:=CylinderMesh.new(); stem.top_radius=0.035; stem.bottom_radius=0.055; stem.height=0.62; stem.radial_segments=6
    KIT.add_mesh(self,"Stem",stem,stem_mat,Vector3(0,0.08,0))
    for i in range(6):
        var angle:=TAU*float(i)/6.0
        KIT.add_mesh(self,"Petal",KIT.sphere(0.12,8,5),petal_mat,Vector3(cos(angle)*0.23,0.46,sin(angle)*0.23),Vector3(0.8,0.45,0.7),Vector3(0,angle,0))
    var eye:=KIT.material("",Color(0.08,0.06,0.035,1),0.2)
    for side in [-1.0,1.0]:
        KIT.add_mesh(self,"TinyEye",KIT.sphere(0.025,7,5),eye,Vector3(side*0.075,0.46,-0.17))
    KIT.add_mesh(self,"Smile",KIT.sphere(0.055,7,5),eye,Vector3(0,0.36,-0.16),Vector3(0.8,0.25,0.25))
    visible=true
func _process(delta: float) -> void:
    phase+=delta
    rotation.y=sin(phase*0.7)*0.08
