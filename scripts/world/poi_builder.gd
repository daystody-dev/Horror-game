extends Node3D
class_name PointOfInterestBuilder
const KIT=preload("res://scripts/visuals/mesh_kit.gd")
@export_enum("station","greenhouse","shrine","camp") var location_type: String="station"
@export var title: String="СТАРАЯ СТАНЦИЯ"
func _ready() -> void:
    var stone:=KIT.material("res://assets/textures/stone.png")
    var wood:=KIT.material("res://assets/textures/wood.png")
    var glass:=KIT.material("",Color(0.42,0.68,0.72,0.26),0.18)
    glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    glass.cull_mode=BaseMaterial3D.CULL_DISABLED
    match location_type:
        "station":
            _pillar(wood,Vector3(-3,1.3,0)); _pillar(wood,Vector3(3,1.3,0))
            _beam(wood,Vector3(0,2.65,0),Vector3(7,0.22,0.32))
            _beam(wood,Vector3(0,2.85,0.1),Vector3(6,0.1,1.5))
            _beam(stone,Vector3(0,0.35,1.5),Vector3(4,0.7,0.55))
            _beam(wood,Vector3(-2,1.05,-1.2),Vector3(0.15,2.0,0.15))
        "greenhouse":
            for x in [-3.0,3.0]:
                for z in [-2.7,2.7]: _pillar(wood,Vector3(x,1.5,z))
            _beam(wood,Vector3(0,3.0,-2.7),Vector3(6.5,0.16,0.16))
            _beam(wood,Vector3(0,3.0,2.7),Vector3(6.5,0.16,0.16))
            _beam(wood,Vector3(-3,3.0,0),Vector3(0.16,0.16,5.4))
            _beam(wood,Vector3(3,3.0,0),Vector3(0.16,0.16,5.4))
            _beam(glass,Vector3(0,1.5,-2.7),Vector3(5.8,2.6,0.04))
            _beam(glass,Vector3(-3,1.5,0),Vector3(0.04,2.6,5.2))
            _beam(glass,Vector3(3,1.5,0),Vector3(0.04,2.6,5.2))
            for i in range(5):
                var plant:=MeshInstance3D.new(); plant.mesh=KIT.sphere(0.22,8,5); plant.position=Vector3(-2.2+i*1.1,0.45,0.0); plant.scale=Vector3(0.8,1.8,0.8); plant.material_override=KIT.material("res://assets/textures/moss.png"); add_child(plant)
        "shrine":
            _pillar(stone,Vector3(-2.5,1.4,0)); _pillar(stone,Vector3(2.5,1.4,0))
            _beam(stone,Vector3(0,2.85,0),Vector3(7.5,0.28,0.55))
            _beam(wood,Vector3(0,3.2,0),Vector3(6.7,0.18,0.45))
            _beam(stone,Vector3(0,0.42,1.5),Vector3(3.2,0.8,2.0))
        _:
            var base:=CylinderMesh.new(); base.top_radius=2.5; base.bottom_radius=3.2; base.height=0.45; base.radial_segments=12
            KIT.add_mesh(self,"CampRing",base,stone,Vector3(0,0.2,0))
            _beam(wood,Vector3(-2.5,0.5,0),Vector3(0.18,0.9,0.18))
            _beam(wood,Vector3(2.5,0.5,0),Vector3(0.18,0.9,0.18))
            var flame:=KIT.add_mesh(self,"WarmEmber",KIT.sphere(0.32,9,6),KIT.material("",Color(1.0,0.43,0.12,1),0.3),Vector3(0,0.58,0),Vector3(1.0,1.25,1.0))
            var light:=OmniLight3D.new(); light.light_color=Color(1,0.48,0.22); light.light_energy=1.1; light.omni_range=9; light.position=Vector3(0,1.2,0); add_child(light)
    var sign:=Label3D.new()
    sign.text=title
    sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
    sign.font_size=42
    sign.pixel_size=0.0032
    sign.outline_size=8
    sign.modulate=Color(1.0,0.88,0.68,0.95)
    sign.position=Vector3(0,4.0,0)
    sign.no_depth_test=false
    add_child(sign)

func _pillar(material: Material,at: Vector3) -> void:
    var mesh:=CylinderMesh.new(); mesh.top_radius=0.18; mesh.bottom_radius=0.28; mesh.height=2.6; mesh.radial_segments=8
    KIT.add_mesh(self,"Pillar",mesh,material,at)
func _beam(material: Material,at: Vector3,size_value: Vector3) -> void:
    var mesh:=BoxMesh.new(); mesh.size=size_value
    KIT.add_mesh(self,"Timber",mesh,material,at)
