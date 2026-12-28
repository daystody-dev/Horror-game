extends Node3D
class_name NPCVisual
const KIT = preload("res://scripts/visuals/mesh_kit.gd")
@export var palette_index := 0
var phase := 0.0
var arm: Node3D
var wave_requested:=false

func _ready() -> void:
    var palettes:Array[Color]=[Color(0.48,0.38,0.62),Color(0.48,0.30,0.18),Color(0.24,0.48,0.40),Color(0.55,0.42,0.24),Color(0.30,0.39,0.55)]
    var cloth:=KIT.material("res://assets/textures/cloth_blue.png",palettes[palette_index%palettes.size()])
    var skin:=KIT.material("res://assets/textures/linen.png",Color(1.0,0.83,0.73,1))
    var hair:=KIT.material("res://assets/textures/bark.png",Color(0.72,0.64,0.52,1))
    var dark:=KIT.material("",Color(0.08,0.07,0.11,1))
    KIT.add_mesh(self,"Coat",KIT.capsule(0.28,1.0),cloth,Vector3(0,0.92,0),Vector3(1.0,1.1,0.82))
    var head:=Node3D.new(); head.position=Vector3(0,1.65,-0.02); add_child(head)
    KIT.add_mesh(head,"Face",KIT.sphere(0.31,12,8),skin,Vector3.ZERO,Vector3(0.96,1.05,0.85))
    KIT.add_mesh(head,"Hair",KIT.sphere(0.33,12,7),hair,Vector3(0,0.1,0.05),Vector3(1.1,0.82,0.95))
    for side in [-1.0,1.0]:
        KIT.add_mesh(head,"Eye",KIT.sphere(0.03,8,6),dark,Vector3(side*0.12,-0.02,-0.27))
        KIT.add_mesh(self,"Leg",KIT.capsule(0.09,0.44),dark,Vector3(side*0.14,0.25,0))
    arm=Node3D.new(); arm.position=Vector3(0.3,1.25,0); add_child(arm)
    KIT.add_mesh(arm,"Sleeve",KIT.capsule(0.1,0.55),cloth,Vector3(0,-0.2,0),Vector3(1,1,0.8))
    KIT.add_mesh(arm,"Hand",KIT.sphere(0.08,8,6),skin,Vector3(0,-0.5,-0.02))
    KIT.add_mesh(self,"Scarf",KIT.sphere(0.19,8,6),KIT.material("res://assets/textures/cloth_red.png"),Vector3(0,1.33,-0.03),Vector3(1.2,0.4,0.8))

func wave() -> void:
    wave_requested=true

func _process(delta: float) -> void:
    phase += delta*2.2
    if arm != null:
        arm.rotation.x=sin(phase)*0.07 if not wave_requested else sin(phase*4.0)*0.62-0.55
        if wave_requested and sin(phase*4.0)>0.93: wave_requested=false
    position.y=sin(phase*0.8)*0.015
