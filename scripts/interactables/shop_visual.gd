extends Node3D
const KIT=preload("res://scripts/visuals/mesh_kit.gd")
func _ready() -> void:
    var wood:=KIT.material("res://assets/textures/wood.png")
    var awning:=KIT.material("res://assets/textures/cloth_red.png",Color(0.9,0.68,0.42,1))
    var brass:=KIT.material("res://assets/textures/metal.png",Color(0.92,0.75,0.45,1),0.4,0.55)
    var base:=BoxMesh.new(); base.size=Vector3(2.4,1.8,1.7)
    KIT.add_mesh(self,"Counter",base,wood,Vector3(0,0.9,0))
    var canopy:=PrismMesh.new(); canopy.size=Vector3(3.0,0.26,2.1)
    KIT.add_mesh(self,"Awning",canopy,awning,Vector3(0,2.12,-0.05),Vector3(1,1,1),Vector3(0,0.08,0))
    for x in [-1.0,1.0]:
        var post:=CylinderMesh.new(); post.top_radius=0.07; post.bottom_radius=0.09; post.height=2.4; post.radial_segments=7
        KIT.add_mesh(self,"AwningPost",post,brass,Vector3(x,1.2,-0.65))
    var sign:=Label3D.new(); sign.text="ТРАВЫ  •  БАТАРЕИ  •  УЛУЧШЕНИЯ"; sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
    sign.font_size=36; sign.pixel_size=0.0032; sign.outline_size=8; sign.modulate=Color(1.0,0.85,0.63)
    sign.position=Vector3(0,2.75,-0.9); add_child(sign)
    var light:=OmniLight3D.new(); light.light_color=Color(1.0,0.65,0.34); light.light_energy=0.5; light.omni_range=5; light.position=Vector3(0,2.4,-0.6); add_child(light)
