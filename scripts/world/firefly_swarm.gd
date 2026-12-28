extends Node3D
const KIT=preload("res://scripts/visuals/mesh_kit.gd")
var lights:Array[MeshInstance3D]=[]
var base_points:Array[Vector3]=[]
var phase:=0.0
func _ready() -> void:
    var glow:=KIT.material("",Color(0.7,1.0,0.66,1),0.2)
    glow.emission_enabled=true; glow.emission=Color(0.42,1.0,0.34); glow.emission_energy_multiplier=1.8
    var rng:=RandomNumberGenerator.new(); rng.seed=8821
    for index in range(12):
        var point:=Vector3(rng.randf_range(-18,18),rng.randf_range(0.5,2.2),rng.randf_range(-18,18))
        base_points.append(point)
        var orb:=KIT.add_mesh(self,"Firefly",KIT.sphere(0.045,7,5),glow,point,Vector3.ONE)
        orb.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        lights.append(orb)
func _process(delta: float) -> void:
    phase+=delta
    for index in range(lights.size()):
        var point:=base_points[index]
        lights[index].position=point+Vector3(sin(phase*0.7+float(index))*0.45,sin(phase*1.3+float(index))*0.3,cos(phase*0.6+float(index))*0.4)
