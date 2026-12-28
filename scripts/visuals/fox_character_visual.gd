extends Node3D
class_name FoxCharacterVisual

const KIT = preload("res://scripts/visuals/mesh_kit.gd")
var phase := 0.0
var torso: Node3D
var head: Node3D
var tail: Node3D
var arm_left: Node3D
var arm_right: Node3D
var leg_left: Node3D
var leg_right: Node3D
var walk_weight := 0.0
var running := false
var wave_requested := false

func _ready() -> void:
    _build_character()

func _build_character() -> void:
    var fur := KIT.material("res://assets/textures/fox_fur.png")
    var linen := KIT.material("res://assets/textures/linen.png")
    var dress := KIT.material("res://assets/textures/cloth_blue.png")
    var red := KIT.material("res://assets/textures/cloth_red.png")
    var skin := KIT.material("res://assets/textures/linen.png", Color(1.0,0.82,0.76,1.0))
    var eye_white := KIT.material("", Color(0.99,0.97,0.92,1.0),0.3)
    var eye_iris := KIT.material("", Color(0.08,0.58,0.88,1.0),0.25)
    var eye_dark := KIT.material("", Color(0.025,0.04,0.08,1.0),0.2)
    var glint := KIT.material("", Color.WHITE,0.12)
    torso = Node3D.new(); torso.name="TorsoPivot"; add_child(torso)
    KIT.add_mesh(torso,"Blouse",KIT.capsule(0.29,0.82),linen,Vector3(0,0.99,0),Vector3(1.0,1.08,0.82))
    var skirt := CylinderMesh.new(); skirt.top_radius=0.25; skirt.bottom_radius=0.49; skirt.height=0.72; skirt.radial_segments=12
    KIT.add_mesh(torso,"IndigoDress",skirt,dress,Vector3(0,0.57,0),Vector3(1.0,1.0,0.82))
    var collar := CylinderMesh.new(); collar.top_radius=0.19; collar.bottom_radius=0.22; collar.height=0.12; collar.radial_segments=12
    KIT.add_mesh(torso,"Collar",collar,linen,Vector3(0,1.38,-0.015))
    head = Node3D.new(); head.name="HeadPivot"; head.position=Vector3(0,1.65,-0.035); add_child(head)
    KIT.add_mesh(head,"Face",KIT.sphere(0.42,16,10),skin,Vector3.ZERO,Vector3(0.93,1.0,0.82))
    KIT.add_mesh(head,"HairCap",KIT.sphere(0.44,14,8),fur,Vector3(0,0.12,0.045),Vector3(1.12,0.92,0.98))
    KIT.add_mesh(head,"HairLeft",KIT.sphere(0.22,10,7),fur,Vector3(-0.31,-0.14,-0.015),Vector3(0.78,1.05,0.72))
    KIT.add_mesh(head,"HairRight",KIT.sphere(0.22,10,7),fur,Vector3(0.31,-0.14,-0.015),Vector3(0.78,1.05,0.72))
    for side in [-1.0,1.0]:
        var ear := KIT.cone(0.145,0.58,9)
        KIT.add_mesh(head,"FoxEar",ear,fur,Vector3(side*0.245,0.57,0.04),Vector3(1.0,1.0,0.8),Vector3(0,0,side*-0.13))
        KIT.add_mesh(head,"EarInner",KIT.cone(0.075,0.34,8),skin,Vector3(side*0.245,0.54,-0.008),Vector3(1.0,1.0,0.55),Vector3(0,0,side*-0.13))
        KIT.add_mesh(head,"EyeWhite",KIT.sphere(0.086,12,8),eye_white,Vector3(side*0.16,-0.035,-0.337),Vector3(1.0,1.22,0.62))
        KIT.add_mesh(head,"Iris",KIT.sphere(0.062,12,8),eye_iris,Vector3(side*0.16,-0.048,-0.386),Vector3(1.0,1.22,0.6))
        KIT.add_mesh(head,"Pupil",KIT.sphere(0.034,10,7),eye_dark,Vector3(side*0.16,-0.052,-0.419),Vector3(0.95,1.0,0.7))
        KIT.add_mesh(head,"EyeGlint",KIT.sphere(0.017,8,6),glint,Vector3(side*0.18,-0.018,-0.445))
        KIT.add_mesh(head,"Cheek",KIT.sphere(0.07,8,5),KIT.material("",Color(1.0,0.55,0.55,0.35)),Vector3(side*0.28,-0.16,-0.30),Vector3(1.3,0.55,0.25))
    KIT.add_mesh(head,"Nose",KIT.sphere(0.025,8,6),eye_dark,Vector3(0,-0.18,-0.355),Vector3(1,0.7,0.55))
    KIT.add_mesh(head,"HairFringe",KIT.sphere(0.23,12,7),fur,Vector3(0,0.19,-0.28),Vector3(1.2,0.43,0.52))
    # Red ribbon on the back/right side of her hair.
    KIT.add_mesh(head,"BowLeft",KIT.sphere(0.11,9,6),red,Vector3(-0.23,0.26,0.02),Vector3(1.3,0.7,0.38),Vector3(0,0,-0.35))
    KIT.add_mesh(head,"BowRight",KIT.sphere(0.11,9,6),red,Vector3(-0.04,0.26,0.02),Vector3(1.3,0.7,0.38),Vector3(0,0,0.35))
    KIT.add_mesh(torso,"FrontBowLeft",KIT.sphere(0.11,9,6),red,Vector3(-0.095,1.35,-0.27),Vector3(1.4,0.78,0.42),Vector3(0,0,-0.35))
    KIT.add_mesh(torso,"FrontBowRight",KIT.sphere(0.11,9,6),red,Vector3(0.095,1.35,-0.27),Vector3(1.4,0.78,0.42),Vector3(0,0,0.35))
    KIT.add_mesh(torso,"BowKnot",KIT.sphere(0.055,8,6),red,Vector3(0,1.35,-0.31))
    tail = Node3D.new(); tail.name="TailPivot"; tail.position=Vector3(0.04,0.82,0.35); add_child(tail)
    KIT.add_mesh(tail,"TailBase",KIT.sphere(0.32,12,8),fur,Vector3(0,0.0,0.22),Vector3(0.82,1.0,1.48),Vector3(-0.35,0,0))
    KIT.add_mesh(tail,"TailTip",KIT.sphere(0.25,12,8),KIT.material("",Color(1.0,0.88,0.58,1)),Vector3(0,0.16,0.56),Vector3(0.88,0.95,0.98))
    arm_left = _make_arm(torso,-1.0,linen,skin); arm_right = _make_arm(torso,1.0,linen,skin)
    leg_left = _make_leg(torso,-1.0,dress,eye_dark); leg_right = _make_leg(torso,1.0,dress,eye_dark)
    # Keep the first-person camera outside the head mesh; external cameras can render layer 2.
    for node in head.find_children("*", "MeshInstance3D", true, false):
        (node as MeshInstance3D).layers = 2

func _make_arm(parent: Node3D, side: float, sleeve_mat: Material, hand_mat: Material) -> Node3D:
    var pivot := Node3D.new(); pivot.position=Vector3(side*0.32,1.18,-0.005); parent.add_child(pivot)
    KIT.add_mesh(pivot,"Sleeve",KIT.capsule(0.125,0.58),sleeve_mat,Vector3(0,-0.22,0),Vector3(1,1.0,0.88),Vector3(0,0,side*-0.22))
    KIT.add_mesh(pivot,"Hand",KIT.sphere(0.11,10,7),hand_mat,Vector3(0,-0.52,-0.02),Vector3(1.0,0.78,0.84))
    return pivot

func _make_leg(parent: Node3D, side: float, dress_mat: Material, shoe_mat: Material) -> Node3D:
    var pivot := Node3D.new(); pivot.position=Vector3(side*0.16,0.32,0); parent.add_child(pivot)
    KIT.add_mesh(pivot,"Leg",KIT.capsule(0.105,0.52),dress_mat,Vector3(0,-0.08,0))
    KIT.add_mesh(pivot,"Shoe",KIT.sphere(0.12,10,7),shoe_mat,Vector3(0,-0.33,-0.07),Vector3(1.1,0.58,1.55))
    return pivot

func wave() -> void:
    wave_requested = true

func _process(delta: float) -> void:
    phase += delta * (11.0 if running else 6.0)
    var actor := get_parent() as CharacterBody3D
    var speed := 0.0
    if actor != null: speed = Vector2(actor.velocity.x,actor.velocity.z).length()
    walk_weight = move_toward(walk_weight,1.0 if speed>0.25 else 0.0,delta*5.5)
    var swing := sin(phase) * walk_weight
    torso.position.y = absf(sin(phase*2.0))*0.035*walk_weight
    if arm_left != null:
        arm_left.rotation.x = swing*0.55
        if wave_requested:
            arm_right.rotation.x = sin(phase*3.0)*0.42-0.8
            if sin(phase*3.0)>0.88: wave_requested = false
        else:
            arm_right.rotation.x = -swing*0.55
        leg_left.rotation.x = -swing*0.48
        leg_right.rotation.x = swing*0.48
        tail.rotation.x = sin(phase*0.8)*0.16
        tail.rotation.z = sin(phase*0.55)*0.13
        head.rotation.x = sin(phase*0.5)*0.025
    running = speed > 4.2
