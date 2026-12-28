extends Node3D
class_name MountainRing

const KIT=preload("res://scripts/visuals/mesh_kit.gd")
@export var radius: float=79.0
@export var peak_count: int=34
@export var seed_value: int=2277
var rng:=RandomNumberGenerator.new()

func _ready() -> void:
    rng.seed=seed_value
    var stone:=KIT.material("res://assets/textures/stone.png",Color(0.93,0.95,0.98,1),0.98)
    var moss:=KIT.material("res://assets/textures/moss.png",Color(0.75,0.82,0.78,1),1.0)
    for index in range(peak_count):
        var angle:=TAU*float(index)/float(peak_count)
        var center:=Vector3(cos(angle)*radius,0.0,sin(angle)*radius)
        _make_peak(center,rng.randf_range(8.0,10.5),rng.randf_range(13.0,25.0),angle,stone,moss)

func _make_peak(center: Vector3,width: float,height_value: float,angle: float,stone: Material,moss: Material) -> void:
    var body:=StaticBody3D.new()
    body.position=center
    add_child(body)
    var base_points:=PackedVector3Array()
    var ring_count:=7
    for i in range(ring_count):
        var a:=TAU*float(i)/float(ring_count)
        var wobble:=rng.randf_range(0.78,1.22)
        base_points.append(Vector3(cos(a)*width*wobble,0.0,sin(a)*width*wobble))
    var shoulder:=Vector3(0.0,height_value*rng.randf_range(0.34,0.53),0.0)
    var summit:=Vector3(rng.randf_range(-width*0.25,width*0.25),height_value,rng.randf_range(-width*0.25,width*0.25))
    var points:=PackedVector3Array()
    for p in base_points: points.append(p)
    points.append(shoulder); points.append(summit)
    var collision:=CollisionShape3D.new()
    var convex:=ConvexPolygonShape3D.new()
    convex.points=points
    collision.shape=convex
    body.add_child(collision)
    var surface:=SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in range(ring_count):
        var next: int=(i+1)%ring_count
        var b0:=base_points[i]
        var b1:=base_points[next]
        var mid0:=b0.lerp(shoulder,0.63)+Vector3(rng.randf_range(-1,1),rng.randf_range(-1,1),rng.randf_range(-1,1))
        var mid1:=b1.lerp(shoulder,0.63)+Vector3(rng.randf_range(-1,1),rng.randf_range(-1,1),rng.randf_range(-1,1))
        surface.set_color(Color(0.72+rng.randf()*0.22,0.72+rng.randf()*0.22,0.74+rng.randf()*0.22,1))
        surface.add_vertex(b0); surface.add_vertex(b1); surface.add_vertex(mid1)
        surface.add_vertex(b0); surface.add_vertex(mid1); surface.add_vertex(mid0)
        surface.add_vertex(mid0); surface.add_vertex(mid1); surface.add_vertex(summit)
    surface.generate_normals()
    var mesh:=surface.commit()
    var instance:=MeshInstance3D.new()
    instance.mesh=mesh
    instance.material_override=stone
    instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    body.add_child(instance)
    # A thin moss line on the lower slopes breaks up the rocky silhouette.
    var moss_mesh:=MeshInstance3D.new()
    var moss_sphere:=KIT.sphere(1.0,7,4)
    moss_mesh.mesh=moss_sphere
    moss_mesh.material_override=moss
    moss_mesh.position=Vector3(0.0,1.0,0.0)
    moss_mesh.scale=Vector3(width*0.9,0.3,width*0.9)
    moss_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    body.add_child(moss_mesh)
