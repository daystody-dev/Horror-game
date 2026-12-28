extends Node3D
class_name WorldGenerator

@export var random_seed: int=4721
@export var tree_scene: PackedScene
@export var house_scene: PackedScene
@export var chest_scene: PackedScene
@export var trap_scene: PackedScene
@export var npc_scene: PackedScene
@export var shop_scene: PackedScene
@export var goal_scene: PackedScene
@export var ladder_scene: PackedScene
@export var plant_scene: PackedScene
@export var lantern_scene: PackedScene
@export var poi_scene: PackedScene
@export var checkpoint_scene: PackedScene
@export var flower_scene: PackedScene
@export_range(0,100,1) var tree_count:=48
@export_range(1,20,1) var chest_count:=8
@export_range(0,30,1) var trap_count:=7
@export_range(0,100,1) var plant_count:=54
var _rng:=RandomNumberGenerator.new()
var _reserved:Array[Vector3]=[]
var _landmarks:Array[Vector3]=[]

func _ready() -> void:
    _rng.seed=random_seed
    _place_landmarks()
    _place_props()

func _place_landmarks() -> void:
    _spawn(house_scene,Vector3(-14,0,-13))
    _spawn(shop_scene,Vector3(14,0,-13))
    _spawn(goal_scene,Vector3(25,0,0))
    _spawn(ladder_scene,Vector3(-9.45,0,-13))
    _spawn_checkpoint(Vector3(-14,0,-13),"Тёплый дом")
    _spawn_poi("station","СТАРАЯ СТАНЦИЯ",Vector3(46,0,-38))
    _spawn_poi("greenhouse","ЗАРОСШАЯ ТЕПЛИЦА",Vector3(-46,0,40))
    _spawn_poi("shrine","ТИХОЕ СВЯТИЛИЩЕ",Vector3(52,0,44))
    _spawn_poi("camp","ЛЕСНОЙ ПРИВАЛ",Vector3(-52,0,-38))
    _spawn_npc(Vector3(-14,0,-7),"Мира • смотрительница",0)
    _spawn_npc(Vector3(10,0,-9),"Рэн • торговец",1)
    _spawn_npc(Vector3(43,0,-33),"Томо • станционный мастер",2)
    _spawn_npc(Vector3(-42,0,36),"Сада • садовница",3)
    _spawn_npc(Vector3(48,0,48),"Кай • хранитель камней",4)
    _spawn_checkpoint(Vector3(-50,0,-35),"Лесной привал")
    _spawn_checkpoint(Vector3(49,0,43),"Святилище")
    _landmarks=[Vector3(0,0,4),Vector3(-14,0,-13),Vector3(14,0,-13),Vector3(25,0,0),Vector3(46,0,-38),Vector3(-46,0,40),Vector3(52,0,44),Vector3(-52,0,-38),Vector3(-9.45,0,-13),Vector3(-14,0,-7),Vector3(10,0,-9),Vector3(43,0,-33),Vector3(-42,0,36),Vector3(48,0,48)]
    _reserved.clear()
    for mark in _landmarks: _reserved.append(mark)
    _spawn_hidden_easter_egg()

func _spawn_npc(at: Vector3,title_value: String,variant: int) -> void:
    if npc_scene==null: return
    var instance:=npc_scene.instantiate() as Node3D
    instance.set("npc_title",title_value)
    instance.set("dialogue_variant",variant)
    var visual:=instance.get_node_or_null("Visual")
    if visual!=null: visual.set("palette_index",variant)
    add_child(instance)
    instance.global_position=at
    _reserved.append(at)

func _spawn_poi(kind: String,title_value: String,at: Vector3) -> void:
    if poi_scene==null: return
    var instance:=poi_scene.instantiate() as Node3D
    instance.set("location_type",kind)
    instance.set("title",title_value)
    add_child(instance)
    instance.global_position=at
    _reserved.append(at)

func _spawn_checkpoint(at: Vector3,title_value: String) -> void:
    if checkpoint_scene==null: return
    var instance:=checkpoint_scene.instantiate() as Node3D
    instance.set("checkpoint_name",title_value)
    add_child(instance)
    instance.global_position=at+Vector3(0,0.02,2.4)

func _spawn_hidden_easter_egg() -> void:
    if flower_scene==null: return
    var flower:=flower_scene.instantiate() as Node3D
    add_child(flower)
    flower.global_position=Vector3(-63,0.02,-35)
    flower.scale=Vector3(0.72,0.72,0.72)

func _place_props() -> void:
    for index in range(tree_count):
        var at:=_random_position(5.2)
        if at!=Vector3.INF: _spawn(tree_scene,at)
    for index in range(chest_count):
        var at:=_random_position(3.2)
        if at!=Vector3.INF: _spawn(chest_scene,at)
    for index in range(trap_count):
        var at:=_random_position(3.0)
        if at!=Vector3.INF: _spawn(trap_scene,at)
    for index in range(plant_count):
        var at:=_random_position(1.0)
        if at!=Vector3.INF: _spawn(plant_scene,at)
    _place_lanterns()

func _place_lanterns() -> void:
    var positions:Array[Vector3]=[
        Vector3(-5,0,0),Vector3(-10,0,-7),Vector3(7,0,-5),Vector3(17,0,-8),
        Vector3(15,0,7),Vector3(30,0,10),Vector3(38,0,28),Vector3(-34,0,26),
        Vector3(-46,0,-24),Vector3(34,0,-31),Vector3(42,0,41),Vector3(-45,0,42)
    ]
    for at in positions: _spawn(lantern_scene,at)

func _random_position(clearance: float) -> Vector3:
    for attempt in range(240):
        var candidate:=Vector3(_rng.randf_range(-69,69),0,_rng.randf_range(-69,69))
        if candidate.length()>70.0: continue
        var valid:=true
        for landmark in _landmarks:
            if candidate.distance_to(landmark)<clearance+5.0:
                valid=false; break
        if valid:
            for previous in _reserved:
                if candidate.distance_to(previous)<clearance:
                    valid=false; break
        if valid:
            _reserved.append(candidate)
            return candidate
    return Vector3.INF

func _spawn(scene: PackedScene,at: Vector3) -> Node3D:
    if scene==null:
        push_warning("WorldGenerator: PackedScene is not assigned.")
        return null
    var instance:=scene.instantiate() as Node3D
    if instance==null:
        push_warning("WorldGenerator: spawned root must inherit Node3D.")
        return null
    var authored_offset:=instance.position
    add_child(instance)
    instance.global_position=at+authored_offset
    return instance
