extends Node3D
class_name FloraPatch
const KIT=preload("res://scripts/visuals/mesh_kit.gd")
var phase:=0.0
var blades:Array[MeshInstance3D]=[]
func _ready() -> void:
    var green:=KIT.material("res://assets/textures/moss.png",Color(0.7,0.95,0.65,1),1.0)
    var pale:=KIT.material("res://assets/textures/linen.png",Color(0.95,0.84,0.55,1),0.95)
    var rng:=RandomNumberGenerator.new(); rng.seed=abs(hash(str(global_position)))
    for i in range(5):
        var blade_mesh:=PlaneMesh.new()
        blade_mesh.size=Vector2(rng.randf_range(0.12,0.22),rng.randf_range(0.36,0.62))
        var blade:=KIT.add_mesh(self,"GrassBlade",blade_mesh,green,Vector3(rng.randf_range(-0.22,0.22),blade_mesh.size.y*0.5,rng.randf_range(-0.22,0.22)),Vector3.ONE,Vector3(PI*0.5+rng.randf_range(-0.18,0.18),rng.randf_range(0,TAU),0))
        blades.append(blade)
    if rng.randf()<0.3:
        for i in range(3):
            var petal:=KIT.sphere(0.065,8,5)
            KIT.add_mesh(self,"TinyFlower",petal,pale,Vector3(rng.randf_range(-0.2,0.2),0.18,rng.randf_range(-0.2,0.2)),Vector3(1,0.6,1))
func _process(delta: float) -> void:
    phase+=delta
    for index in range(blades.size()):
        blades[index].rotation.z=sin(phase*1.5+float(index))*0.07
