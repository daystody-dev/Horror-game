extends Node3D
class_name PathBuilder

const KIT=preload("res://scripts/visuals/mesh_kit.gd")
@export var path_width: float=3.0
func _ready() -> void:
    var material:=KIT.material("res://assets/textures/path_dirt.png",Color(1.0,0.92,0.82,1),1.0)
    material.uv1_scale=Vector3(1.0,1.0,2.2)
    var routes:Array[PackedVector3Array]=[
        PackedVector3Array([Vector3(0,0.02,4),Vector3(-3,0.02,-4),Vector3(-14,0.02,-13)]),
        PackedVector3Array([Vector3(0,0.02,4),Vector3(10,0.02,0),Vector3(14,0.02,-13)]),
        PackedVector3Array([Vector3(0,0.02,4),Vector3(14,0.02,10),Vector3(25,0.02,0)]),
        PackedVector3Array([Vector3(0,0.02,4),Vector3(-12,0.02,22),Vector3(-44,0.02,38)]),
        PackedVector3Array([Vector3(14,0.02,-13),Vector3(29,0.02,-25),Vector3(46,0.02,-38)]),
        PackedVector3Array([Vector3(25,0.02,0),Vector3(40,0.02,25),Vector3(52,0.02,44)]),
    ]
    for route in routes:
        _add_route(route,material)

func _add_route(points: PackedVector3Array,material: Material) -> void:
    if points.size()<2: return
    var tool:=SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    for index in range(points.size()-1):
        var a:=points[index]
        var b:=points[index+1]
        var direction:=Vector3(b.x-a.x,0.0,b.z-a.z).normalized()
        var side:=Vector3(-direction.z,0.0,direction.x)*(path_width*0.5)
        var p0:=a-side; var p1:=a+side; var p2:=b+side; var p3:=b-side
        var uv_length:=a.distance_to(b)*0.22
        tool.set_uv(Vector2(0,0)); tool.add_vertex(p0)
        tool.set_uv(Vector2(1,0)); tool.add_vertex(p1)
        tool.set_uv(Vector2(1,uv_length)); tool.add_vertex(p2)
        tool.set_uv(Vector2(0,0)); tool.add_vertex(p0)
        tool.set_uv(Vector2(1,uv_length)); tool.add_vertex(p2)
        tool.set_uv(Vector2(0,uv_length)); tool.add_vertex(p3)
    tool.generate_normals()
    var mesh:=tool.commit()
    var visual:=MeshInstance3D.new()
    visual.mesh=mesh
    visual.material_override=material
    visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(visual)
