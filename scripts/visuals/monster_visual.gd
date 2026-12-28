extends Node3D
class_name MonsterVisual
const KIT = preload("res://scripts/visuals/mesh_kit.gd")
var phase := 0.0
var arm_a: Node3D
var arm_b: Node3D
var head: Node3D
var core: MeshInstance3D
var eye_mat: StandardMaterial3D
var alert := false

func _ready() -> void:
    var hide_mat := KIT.material("res://assets/textures/monster_skin.png",Color(0.7,0.66,0.78,1),0.96)
    var bone_mat := KIT.material("res://assets/textures/stone.png",Color(0.62,0.57,0.59,1),0.8)
    eye_mat = KIT.material("",Color(1.0,0.08,0.12,1),0.18)
    eye_mat.emission_enabled=true; eye_mat.emission=Color(1.0,0.015,0.035,1); eye_mat.emission_energy_multiplier=1.2
    core = KIT.add_mesh(self,"Torso",KIT.sphere(0.55,10,7),hide_mat,Vector3(0,1.05,0),Vector3(0.88,1.45,0.78))
    KIT.add_mesh(self,"RibShape",KIT.capsule(0.28,1.1,9,5),bone_mat,Vector3(0,1.1,-0.1),Vector3(1,1,0.82))
    head=Node3D.new(); head.position=Vector3(0,2.0,-0.03); add_child(head)
    KIT.add_mesh(head,"Skull",KIT.sphere(0.4,10,7),hide_mat,Vector3.ZERO,Vector3(1.0,1.12,0.88))
    for side in [-1.0,1.0]:
        KIT.add_mesh(head,"Eye",KIT.sphere(0.085,10,7),eye_mat,Vector3(side*0.17,-0.02,-0.34),Vector3(1,0.85,0.55))
        KIT.add_mesh(head,"EyeGlint",KIT.sphere(0.022,8,5),KIT.material("",Color(1,0.9,0.85,1),0.1),Vector3(side*0.17,0.005,-0.37))
        KIT.add_mesh(head,"Horn",KIT.cone(0.12,0.46,7),bone_mat,Vector3(side*0.25,0.4,0.04),Vector3(1,1,0.8),Vector3(0,0,side*0.3))
    KIT.add_mesh(head,"Mouth",KIT.sphere(0.14,8,6),KIT.material("",Color(0.012,0.008,0.018,1)),Vector3(0,-0.2,-0.32),Vector3(1.1,0.5,0.35))
    arm_a=_make_limb(-1.0,hide_mat,bone_mat)
    arm_b=_make_limb(1.0,hide_mat,bone_mat)
    _make_leg(-1.0,hide_mat); _make_leg(1.0,hide_mat)
    KIT.add_mesh(self,"ShoulderSpines",KIT.cone(0.2,0.72,7),bone_mat,Vector3(0.38,1.48,0.14),Vector3(1,1,0.85),Vector3(0,0,-0.7))

func _make_limb(side: float, skin: Material, bone: Material) -> Node3D:
    var pivot:=Node3D.new(); pivot.position=Vector3(side*0.42,1.52,0); add_child(pivot)
    KIT.add_mesh(pivot,"LongArm",KIT.capsule(0.16,0.9),skin,Vector3(0,-0.34,0),Vector3(1.0,1.25,0.8),Vector3(0,0,side*0.25))
    for i in range(3):
        KIT.add_mesh(pivot,"Claw",KIT.cone(0.065,0.28,6),bone,Vector3((i-1)*0.09,-0.83,-0.06),Vector3(0.55,1.0,0.55),Vector3(0.12,0,(i-1)*-0.22))
    return pivot

func _make_leg(side: float, skin: Material) -> void:
    var pivot:=Node3D.new(); pivot.position=Vector3(side*0.2,0.42,0); add_child(pivot)
    KIT.add_mesh(pivot,"Leg",KIT.capsule(0.17,0.75),skin,Vector3(0,-0.2,0),Vector3(1.05,1.1,0.88))

func set_alert(value: bool) -> void:
    alert=value

func _process(delta: float) -> void:
    phase += delta*(10.0 if alert else 4.0)
    if head != null:
        head.rotation.x=sin(phase*0.55)*0.08 + (-0.15 if alert else 0.0)
        head.rotation.y=sin(phase*0.3)*0.10
        rotation.y=sin(phase*0.22)*0.025
    if arm_a != null:
        arm_a.rotation.x=sin(phase)*0.24
        arm_b.rotation.x=-sin(phase)*0.24
    if eye_mat != null:
        eye_mat.emission_energy_multiplier=1.4 if alert else 0.72+sin(phase*1.7)*0.18
