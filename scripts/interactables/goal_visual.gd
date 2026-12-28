extends Node3D
const KIT=preload("res://scripts/visuals/mesh_kit.gd")
var phase:=0.0
var crystal: MeshInstance3D
func _ready() -> void:
    var stone:=KIT.material("res://assets/textures/stone.png",Color(0.95,0.9,0.76,1))
    var gold:=KIT.material("res://assets/textures/metal.png",Color(0.95,0.75,0.36,1),0.3,0.68)
    var base:=CylinderMesh.new(); base.top_radius=1.1; base.bottom_radius=1.35; base.height=0.48; base.radial_segments=12
    KIT.add_mesh(self,"AltarBase",base,stone,Vector3(0,0.25,0))
    var ring:=TorusMesh.new(); ring.inner_radius=0.72; ring.outer_radius=0.86; ring.rings=8; ring.ring_segments=20
    KIT.add_mesh(self,"GoldRing",ring,gold,Vector3(0,0.55,0),Vector3(1,1,1),Vector3(PI*0.5,0,0))
    var inner:=TorusMesh.new(); inner.inner_radius=0.42; inner.outer_radius=0.48; inner.rings=6; inner.ring_segments=16
    KIT.add_mesh(self,"InnerRing",inner,stone,Vector3(0,0.58,0),Vector3(1,1,1),Vector3(PI*0.5,0,0))
    var crystal_mesh:=PrismMesh.new(); crystal_mesh.size=Vector3(0.4,0.8,0.4)
    crystal=KIT.add_mesh(self,"LanternCrystal",crystal_mesh,KIT.material("res://assets/textures/linen.png",Color(1,0.79,0.42,1),0.22),Vector3(0,1.0,0))
    var glow_mat:=crystal.material_override as StandardMaterial3D
    glow_mat.emission_enabled=true; glow_mat.emission=Color(1.0,0.62,0.24); glow_mat.emission_energy_multiplier=1.4
    var light:=OmniLight3D.new(); light.light_color=Color(1.0,0.68,0.35); light.light_energy=0.7; light.omni_range=8; light.position.y=1.2; add_child(light)
func _process(delta: float) -> void:
    phase+=delta
    if crystal!=null:
        crystal.position.y=1.0+sin(phase*1.35)*0.07
        crystal.rotation.y=phase*0.45
