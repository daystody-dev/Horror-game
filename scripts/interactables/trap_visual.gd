extends Node3D
const KIT=preload("res://scripts/visuals/mesh_kit.gd")
func _ready() -> void:
    var wood:=KIT.material("res://assets/textures/wood.png")
    var iron:=KIT.material("res://assets/textures/metal.png",Color(0.72,0.34,0.32,1),0.45,0.45)
    for side in [-1.0,1.0]:
        var arm:=CylinderMesh.new(); arm.top_radius=0.06; arm.bottom_radius=0.1; arm.height=0.95; arm.radial_segments=7
        KIT.add_mesh(self,"CrossArm",arm,wood,Vector3(side*0.28,0.1,0),Vector3(1,1,0.7),Vector3(0,0,side*0.7))
    var ring:=TorusMesh.new(); ring.inner_radius=0.29; ring.outer_radius=0.37; ring.rings=7; ring.ring_segments=14
    KIT.add_mesh(self,"TriggerRing",ring,iron,Vector3(0,0.18,0),Vector3(1,1,1),Vector3(PI*0.5,0,0))
    var plate:=CylinderMesh.new(); plate.top_radius=0.34; plate.bottom_radius=0.34; plate.height=0.08; plate.radial_segments=10
    KIT.add_mesh(self,"TriggerPlate",plate,iron,Vector3(0,0.12,0))
