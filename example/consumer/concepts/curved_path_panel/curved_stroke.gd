extends Node2D

## Builds an actual ribbon of triangles along Curve2D, with stable UVs.
## U = cumulative arc length; V = transverse distance across the ribbon.
## This avoids requiring a rectangular shader to reconstruct a Bézier curve.

const EFFECT_SHADER := preload("res://example/consumer/concepts/curved_path_panel/path_glow.gdshader")
const NOISE := preload("res://example/consumer/concepts/curved_path_panel/assets/noise.png")

var _mesh_instance: MeshInstance2D
var _effect: ShaderMaterial
var _curve: Curve2D
var _half_width := 45.0
var _glow_radius := 16.0


func _ready() -> void:
	_mesh_instance = MeshInstance2D.new()
	_mesh_instance.name = "CurvedRibbon"
	add_child(_mesh_instance)

	_effect = ShaderMaterial.new()
	_effect.shader = EFFECT_SHADER
	_effect.set_shader_parameter("noise_map", NOISE)
	_mesh_instance.material = _effect


func set_curve(curve: Curve2D) -> void:
	_curve = curve
	_rebuild_mesh()


func configure(color: Color, thickness: float, glow: float, intensity: float, noise: bool, pulse: bool, flow: float) -> void:
	_glow_radius = glow
	_half_width = max(18.0, glow * 3.1)
	_effect.set_shader_parameter("glow_color", color)
	_effect.set_shader_parameter("line_thickness", thickness)
	_effect.set_shader_parameter("glow_radius", glow)
	_effect.set_shader_parameter("ribbon_half_width", _half_width)
	_effect.set_shader_parameter("intensity", intensity)
	_effect.set_shader_parameter("noise_amount", 0.65 if noise else 0.0)
	_effect.set_shader_parameter("pulsing", pulse)
	_effect.set_shader_parameter("flow_speed", flow)
	_rebuild_mesh()


func _rebuild_mesh() -> void:
	if _mesh_instance == null or _curve == null:
		return

	var points := _curve.get_baked_points()
	if points.size() < 2:
		_mesh_instance.mesh = null
		return

	var cumulative := PackedFloat32Array()
	cumulative.resize(points.size())
	var total := 0.0
	for i in range(1, points.size()):
		total += points[i].distance_to(points[i - 1])
		cumulative[i] = total

	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in range(points.size() - 1):
		var tangent_a := _tangent(points, i)
		var tangent_b := _tangent(points, i + 1)
		var normal_a := Vector2(-tangent_a.y, tangent_a.x)
		var normal_b := Vector2(-tangent_b.y, tangent_b.x)
		var u0 = cumulative[i] / max(total, 0.001)
		var u1 = cumulative[i + 1] / max(total, 0.001)
		var a0 := points[i] - normal_a * _half_width
		var a1 := points[i] + normal_a * _half_width
		var b0 := points[i + 1] - normal_b * _half_width
		var b1 := points[i + 1] + normal_b * _half_width

		var quad := [a0, a1, b0, b0, a1, b1]
		var quad_uvs := [Vector2(u0, 0.0), Vector2(u0, 1.0), Vector2(u1, 0.0), Vector2(u1, 0.0), Vector2(u0, 1.0), Vector2(u1, 1.0)]
		for j in range(6):
			vertices.append(quad[j])
			uvs.append(quad_uvs[j])

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	var generated := ArrayMesh.new()
	generated.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_mesh_instance.mesh = generated


func _tangent(points: PackedVector2Array, i: int) -> Vector2:
	var from_index := maxi(i - 1, 0)
	var to_index := mini(i + 1, points.size() - 1)
	return (points[to_index] - points[from_index]).normalized()
