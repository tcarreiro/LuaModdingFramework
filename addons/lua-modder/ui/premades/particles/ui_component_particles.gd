class_name UIComponentParticles extends Control

signal finished

# Each setting is a regular premade property, editable by GDScript or Lua.
const PARTICLE_PROPERTIES := UIParticleDefinition.KNOWN_PROPERTIES

var _assets: ModAssetRegistry
var _presets: UIParticleRegistry
var _particles: GPUParticles2D
var _values: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_particles = get_node_or_null("Particles") as GPUParticles2D
	if _particles == null:
		_particles = GPUParticles2D.new()
		_particles.name = "Particles"
		add_child(_particles)
	_particles.finished.connect(func() -> void: finished.emit())
	resized.connect(_update_geometry)
	_update_geometry()


func set_asset_registry(value: ModAssetRegistry) -> void:
	_assets = value


func set_particle_registry(value: UIParticleRegistry) -> void:
	_presets = value


func get_premade_default_size_flags() -> Vector2i:
	return Vector2i(Control.SIZE_EXPAND_FILL, Control.SIZE_EXPAND_FILL)


func get_premade_definition() -> UIComponentDefinition:
	var schema := {
		"preset": UIPremadeContract.property(TYPE_STRING, ""),
		"texture": UIPremadeContract.property(TYPE_STRING, ""),
		"emitting": UIPremadeContract.property(TYPE_BOOL, true),
		"one_shot": UIPremadeContract.property(TYPE_BOOL, false),
		"amount": UIPremadeContract.property(TYPE_INT, 32),
		"lifetime": UIPremadeContract.property(TYPE_FLOAT, 2.0),
		"speed_scale": UIPremadeContract.property(TYPE_FLOAT, 1.0),
		"explosiveness": UIPremadeContract.property(TYPE_FLOAT, 0.0),
		"randomness": UIPremadeContract.property(TYPE_FLOAT, 0.4),
		"preprocess": UIPremadeContract.property(TYPE_FLOAT, 0.0),
		"fixed_fps": UIPremadeContract.property(TYPE_INT, 30),
		"local_coords": UIPremadeContract.property(TYPE_BOOL, true),
		"direction": UIPremadeContract.property(TYPE_FLOAT, -90.0),
		"spread": UIPremadeContract.property(TYPE_FLOAT, 25.0),
		"initial_velocity_min": UIPremadeContract.property(TYPE_FLOAT, 20.0),
		"initial_velocity_max": UIPremadeContract.property(TYPE_FLOAT, 45.0),
		"gravity_x": UIPremadeContract.property(TYPE_FLOAT, 0.0),
		"gravity_y": UIPremadeContract.property(TYPE_FLOAT, -8.0),
		"damping_min": UIPremadeContract.property(TYPE_FLOAT, 0.0),
		"damping_max": UIPremadeContract.property(TYPE_FLOAT, 4.0),
		"scale_min": UIPremadeContract.property(TYPE_FLOAT, 0.35),
		"scale_max": UIPremadeContract.property(TYPE_FLOAT, 1.0),
		"angular_velocity_min": UIPremadeContract.property(TYPE_FLOAT, -20.0),
		"angular_velocity_max": UIPremadeContract.property(TYPE_FLOAT, 20.0),
		"color": UIPremadeContract.property(TYPE_STRING, "#FFFFFF"),
		"emission_shape": UIPremadeContract.property(TYPE_STRING, "rect"),
		"emission_rect": UIPremadeContract.property(TYPE_FLOAT, 0.75),
		"emission_width": UIPremadeContract.property(TYPE_FLOAT, 0.75),
		"emission_height": UIPremadeContract.property(TYPE_FLOAT, 0.08),
		"color_ramp": UIPremadeContract.property(TYPE_ARRAY, []),
		"emission_radius": UIPremadeContract.property(TYPE_FLOAT, 15.0),
		"position_x": UIPremadeContract.property(TYPE_FLOAT, 0.5),
		"position_y": UIPremadeContract.property(TYPE_FLOAT, 0.5),
		"position_relative": UIPremadeContract.property(TYPE_BOOL, true),
		"visibility_rect": UIPremadeContract.property(TYPE_FLOAT, 100.0),
		"draw_order": UIPremadeContract.property(TYPE_STRING, "index")
	}
	# Optional properties must not override preset values with schema defaults.
	for name in schema:
		if name != "preset":
			schema[name].erase("default")
	return UIPremadeContract.create_definition(UIBuiltinIds.PARTICLES, schema, "", [&"finished"])


func apply_premade_properties(values: Dictionary) -> void:
	if _particles == null:
		_particles = get_node_or_null("Particles") as GPUParticles2D
	if _particles == null:
		return
	var merged := values.duplicate(true)
	var preset_id := String(merged.get("preset", ""))
	if not preset_id.is_empty() and _presets != null:
		var preset := _presets.get_particles(preset_id, true)
		if preset != null:
			merged = preset.properties.duplicate(true)
			merged.merge(values, true)
	_values.merge(merged, true)
	var material := _particles.process_material as ParticleProcessMaterial
	if material == null:
		material = ParticleProcessMaterial.new()
		_particles.process_material = material
	_particles.amount = maxi(1, int(_values.get("amount", 32)))
	_particles.one_shot = bool(_values.get("one_shot", false))
	_particles.lifetime = maxf(0.01, float(_values.get("lifetime", 2.0)))
	_particles.speed_scale = maxf(0.0, float(_values.get("speed_scale", 1.0)))
	_particles.explosiveness = clampf(float(_values.get("explosiveness", 0.0)), 0.0, 1.0)
	_particles.randomness = clampf(float(_values.get("randomness", 0.4)), 0.0, 1.0)
	_particles.preprocess = maxf(0.0, float(_values.get("preprocess", 0.0)))
	_particles.fixed_fps = maxi(0, int(_values.get("fixed_fps", 30)))
	_particles.local_coords = bool(_values.get("local_coords", true))
	_particles.draw_order = GPUParticles2D.DRAW_ORDER_LIFETIME if _values.get("draw_order", "index") == "lifetime" else GPUParticles2D.DRAW_ORDER_INDEX
	var texture_id := String(_values.get("texture", ""))
	if _assets != null and not texture_id.is_empty():
		_particles.texture = _assets.get_texture(texture_id)
	elif texture_id.is_empty():
		_particles.texture = null
	var angle := deg_to_rad(float(_values.get("direction", -90.0)))
	material.direction = Vector3(cos(angle), sin(angle), 0.0)
	material.spread = clampf(float(_values.get("spread", 25.0)), 0.0, 180.0)
	material.initial_velocity_min = float(_values.get("initial_velocity_min", 20.0))
	material.initial_velocity_max = float(_values.get("initial_velocity_max", 45.0))
	material.gravity = Vector3(float(_values.get("gravity_x", 0.0)), float(_values.get("gravity_y", -8.0)), 0.0)
	material.damping_min = float(_values.get("damping_min", 0.0))
	material.damping_max = float(_values.get("damping_max", 4.0))
	material.scale_min = float(_values.get("scale_min", 0.35))
	material.scale_max = float(_values.get("scale_max", 1.0))
	material.angular_velocity_min = float(_values.get("angular_velocity_min", -20.0))
	material.angular_velocity_max = float(_values.get("angular_velocity_max", 20.0))
	material.color = Color.from_string(str(_values.get("color", "#FFFFFF")), Color.WHITE)
	var ramp_values: Array = _values.get("color_ramp", [])
	if ramp_values.size() >= 4 and ramp_values.size() % 2 == 0:
		var gradient := Gradient.new()
		gradient.set_color(0, Color.from_string(str(ramp_values[1]), Color.WHITE))
		gradient.set_color(1, Color.from_string(str(ramp_values[ramp_values.size() - 1]), Color.WHITE))
		for i in range(2, ramp_values.size() - 2, 2):
			gradient.add_point(clampf(float(ramp_values[i]), 0.0, 1.0), Color.from_string(str(ramp_values[i + 1]), Color.WHITE))
		var ramp := GradientTexture1D.new()
		ramp.gradient = gradient
		material.color_ramp = ramp
	elif values.has("color_ramp"):
		material.color_ramp = null
	match String(_values.get("emission_shape", "rect")):
		"point": material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
		"sphere": material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		_: material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	_particles.emitting = bool(_values.get("emitting", true))
	_update_geometry()
	UIPremadeContract.apply_common(self, values)


func _update_geometry() -> void:
	if _particles == null:
		return
	var px := float(_values.get("position_x", 0.5))
	var py := float(_values.get("position_y", 0.5))
	_particles.position = Vector2(px * size.x, py * size.y) if _values.get("position_relative", true) else Vector2(px, py)
	var process := _particles.process_material as ParticleProcessMaterial
	if process != null:
		var width := maxf(0.0, float(_values.get("emission_width", _values.get("emission_rect", 0.75))))
		var height := maxf(0.0, float(_values.get("emission_height", _values.get("emission_rect", 0.75))))
		process.emission_box_extents = Vector3(size.x * width * 0.5, size.y * height * 0.5, 0.0)
		process.emission_sphere_radius = maxf(0.0, float(_values.get("emission_radius", 15.0)))
	var margin := maxf(0.0, float(_values.get("visibility_rect", 100.0)))
	_particles.visibility_rect = Rect2(-_particles.position - Vector2(margin, margin), size + Vector2(margin * 2, margin * 2))
