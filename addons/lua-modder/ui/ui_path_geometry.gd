class_name UIPathGeometry extends RefCounted

const DEFAULT_BEZIER := [0.0, 0.5, 0.32, 0.1, 0.68, 0.9, 1.0, 0.5]
const DEFAULT_PANEL_BEZIER := [0.32, 0.0, 0.0, 0.32, 0.0, 0.67, 0.32, 1.0]


static func sample(bezier: Array, rect_size: Vector2, steps: int = 48) -> PackedVector2Array:
	var coords := bezier if bezier.size() == 8 else DEFAULT_BEZIER
	var points := PackedVector2Array()
	var p0 := Vector2(float(coords[0]), float(coords[1])) * rect_size
	var p1 := Vector2(float(coords[2]), float(coords[3])) * rect_size
	var p2 := Vector2(float(coords[4]), float(coords[5])) * rect_size
	var p3 := Vector2(float(coords[6]), float(coords[7])) * rect_size
	var subdivisions := clampi(steps, 2, 256)
	for i in range(subdivisions + 1):
		var t := float(i) / float(subdivisions)
		var inv := 1.0 - t
		points.append(p0 * pow(inv, 3) + p1 * (3.0 * inv * inv * t) + p2 * (3.0 * inv * t * t) + p3 * pow(t, 3))
	return points


static func create_ribbon(points: PackedVector2Array, half_width: float) -> ArrayMesh:
	if points.size() < 2:
		return null
	var lengths := PackedFloat32Array()
	lengths.resize(points.size())
	var total := 0.0
	for i in range(1, points.size()):
		total += points[i].distance_to(points[i - 1])
		lengths[i] = total
	var verts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in range(points.size() - 1):
		var tangent_a := (points[mini(i + 1, points.size() - 1)] - points[maxi(0, i - 1)]).normalized()
		var tangent_b := (points[mini(i + 2, points.size() - 1)] - points[i]).normalized()
		var normal_a := Vector2(-tangent_a.y, tangent_a.x) * half_width
		var normal_b := Vector2(-tangent_b.y, tangent_b.x) * half_width
		var u0 := lengths[i] / maxf(total, 0.001)
		var u1 := lengths[i + 1] / maxf(total, 0.001)
		var quad := [points[i] - normal_a, points[i] + normal_a, points[i + 1] - normal_b, points[i + 1] - normal_b, points[i] + normal_a, points[i + 1] + normal_b]
		var quad_uv := [Vector2(u0, 0.0), Vector2(u0, 1.0), Vector2(u1, 0.0), Vector2(u1, 0.0), Vector2(u0, 1.0), Vector2(u1, 1.0)]
		for j in range(6):
			verts.append(quad[j])
			uvs.append(quad_uv[j])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	return mesh
