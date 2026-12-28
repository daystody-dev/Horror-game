extends Node3D
const KIT=preload("res://scripts/visuals/mesh_kit.gd")
var lid_pivot: Node3D
var reward_mesh: MeshInstance3D
var is_open:=false

func _ready() -> void:
    var wood:=KIT.material("res://assets/textures/wood.png",Color(0.92,0.83,0.72,1))
    var metal:=KIT.material("res://assets/textures/metal.png",Color(0.9,0.72,0.42,1),0.36,0.58)
    var base_mesh:=BoxMesh.new(); base_mesh.size=Vector3(0.95,0.62,0.72)
    KIT.add_mesh(self,"ChestBody",base_mesh,wood,Vector3(0,0.34,0))
    var band:=BoxMesh.new(); band.size=Vector3(0.1,0.66,0.76)
    for x in [-0.28,0.28]: KIT.add_mesh(self,"IronBand",band,metal,Vector3(x,0.34,0))
    lid_pivot=Node3D.new(); lid_pivot.position=Vector3(0,0.64,0.31); add_child(lid_pivot)
    var lid:=BoxMesh.new(); lid.size=Vector3(0.98,0.22,0.74)
    KIT.add_mesh(lid_pivot,"CurvedLid",lid,wood,Vector3(0,0,0.0))
    var top_band:=BoxMesh.new(); top_band.size=Vector3(0.11,0.24,0.76)
    for x in [-0.28,0.28]: KIT.add_mesh(lid_pivot,"LidIronBand",top_band,metal,Vector3(x,0,0))
    var latch:=KIT.add_mesh(self,"Latch",KIT.sphere(0.11,8,6),metal,Vector3(0,0.45,-0.38),Vector3(0.8,1.1,0.35))
    reward_mesh=KIT.add_mesh(self,"RewardGlow",KIT.sphere(0.16,9,6),KIT.material("",Color(1.0,0.73,0.34,1),0.25),Vector3(0,0.72,0),Vector3.ZERO)
    var glow_mat:=reward_mesh.material_override as StandardMaterial3D
    glow_mat.emission_enabled=true; glow_mat.emission=Color(1.0,0.54,0.2); glow_mat.emission_energy_multiplier=0.8
    reward_mesh.visible=false

func play_open() -> void:
    if is_open: return
    is_open=true
    var tween:=create_tween()
    tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    tween.tween_property(lid_pivot,"rotation_degrees:x",-72.0,0.42)
    tween.parallel().tween_property(lid_pivot,"position:y",0.77,0.3)
    tween.tween_callback(_show_reward)

func _show_reward() -> void:
    reward_mesh.visible=true
    reward_mesh.scale=Vector3(0.1,0.1,0.1)
    reward_mesh.position=Vector3(0,0.75,0)
    var tween:=create_tween().set_parallel(true)
    tween.tween_property(reward_mesh,"scale",Vector3.ONE,0.28).set_trans(Tween.TRANS_BACK)
    tween.tween_property(reward_mesh,"position:y",1.55,0.7).set_trans(Tween.TRANS_CUBIC)
    tween.tween_property(reward_mesh,"rotation:y",TAU,0.7)

