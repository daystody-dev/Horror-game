extends RefCounted
class_name MeshKit

static func material(texture_path: String, tint: Color = Color.WHITE, roughness: float = 0.88, metallic: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	var texture: Texture2D = null
	if not texture_path.is_empty():
		texture = load(texture_path) as Texture2D
	if texture != null:
		result.albedo_texture = texture
		var normal_path := texture_path.get_basename() + "_normal.png"
		if ResourceLoader.exists(normal_path):
			result.normal_enabled = true
			result.normal_texture = load(normal_path) as Texture2D
			result.normal_scale = 0.28
	result.albedo_color = tint
	result.roughness = roughness
	result.metallic = metallic
	result.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return result

static func add_mesh(parent: Node3D, node_name: String, mesh: Mesh, mat: Material, at: Vector3, scale_value: Vector3 = Vector3.ONE, rotation_value: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = mat
	instance.position = at
	instance.scale = scale_value
	instance.rotation = rotation_value
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(instance)
	return instance

static func sphere(radius: float = 0.5, radial: int = 12, rings: int = 8) -> SphereMesh:
	var result := SphereMesh.new()
	result.radius = radius
	result.height = radius * 2.0
	result.radial_segments = radial
	result.rings = rings
	return result

static func capsule(radius: float, height: float, radial: int = 10, rings: int = 5) -> CapsuleMesh:
	var result := CapsuleMesh.new()
	result.radius = radius
	result.height = height
	result.radial_segments = radial
	result.rings = rings
	return result

static func cone(bottom: float, height_value: float, radial: int = 9) -> CylinderMesh:
	var result := CylinderMesh.new()
	result.top_radius = 0.0
	result.bottom_radius = bottom
	result.height = height_value
	result.radial_segments = radial
	return result
