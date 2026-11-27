class_name UIComponentGradientSeparator extends TextureRect

var _materials: UIMaterialRegistry
var _shader_material: ShaderMaterial
var _settings: Dictionary = {}
var _gradient := Gradient.new()
var _gradient_texture := GradientTexture2D.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	_gradient_texture.gradient = _gradient
	texture = _gradient_texture
	resized.connect(_update_geometry)


func set_material_registry(registry: UIMaterialRegistry) -> void:
	_materials = registry


func get_premade_definition() -> UIComponentDefinition:
	return UIPremadeContract.create_definition(UIBuiltinIds.GRADIENT_SEPARATOR, {
		"direction": UIPremadeContract.property(TYPE_STRING, "horizontal"),
		"thickness": UIPremadeContract.property(TYPE_FLOAT, 3.0),
		"color": UIPremadeContract.property(TYPE_STRING, "#73D7FF"),
		"peak_position": UIPremadeContract.property(TYPE_FLOAT, 0.5),
		"falloff": UIPremadeContract.property(TYPE_FLOAT, 1.5),
		"glow_radius": UIPremadeContract.property(TYPE_FLOAT, 12.0),
		"intensity": UIPremadeContract.property(TYPE_FLOAT, 1.5),
		"pulse_speed": UIPremadeContract.property(TYPE_FLOAT, 2.0),
		"pulsing": UIPremadeContract.property(TYPE_BOOL, true),
		"glow": UIPremadeContract.property(TYPE_BOOL, true),
		"material_id": UIPremadeContract.property(TYPE_STRING, "ui:gradient-glow")
	})


func apply_premade_properties(values: Dictionary) -> void:
	_settings.merge(values, true)
	var vertical := String(_settings.get("direction", "horizontal")) == "vertical"
	var thickness := maxf(0.0, float(_settings.get("thickness", 3.0)))
	var glow_span := maxf(thickness, float(_settings.get("glow_radius", 12.0)) * 3.0) if _settings.get("glow", true) else thickness
	custom_minimum_size = Vector2(glow_span, 0.0) if vertical else Vector2(0.0, glow_span)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if vertical else Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL if vertical else Control.SIZE_SHRINK_BEGIN
	var accent := Color.from_string(str(_settings.get("color", "#73D7FF")), Color.WHITE)
	var transparent := Color(accent.r, accent.g, accent.b, 0.0)
	var peak := clampf(float(_settings.get("peak_position", 0.5)), 0.01, 0.99)
	if _gradient.get_point_count() < 3:
		_gradient.set_color(0, transparent)
		_gradient.set_color(1, transparent)
		_gradient.add_point(peak, accent)
	else:
		_gradient.set_offset(1, peak)
		_gradient.set_color(0, transparent)
		_gradient.set_color(1, accent)
		_gradient.set_color(2, transparent)
	_gradient_texture.fill_from = Vector2(0, 0) if vertical else Vector2(0, 0.5)
	_gradient_texture.fill_to = Vector2(0, 1) if vertical else Vector2(1, 0.5)
	if _settings.get("glow", true) and _materials != null:
		if _shader_material == null or values.has("material_id"):
			_shader_material = _materials.build(str(_settings.get("material_id", "ui:gradient-glow")), {}, true)
		material = _shader_material
		if _shader_material != null:
			_shader_material.set_shader_parameter("glow_color", accent)
			_shader_material.set_shader_parameter("falloff", float(_settings.get("falloff", 1.5)))
			_shader_material.set_shader_parameter("peak_position", peak)
			_shader_material.set_shader_parameter("thickness", thickness)
			_shader_material.set_shader_parameter("glow_radius", float(_settings.get("glow_radius", 12.0)))
			_shader_material.set_shader_parameter("intensity", float(_settings.get("intensity", 1.5)))
			_shader_material.set_shader_parameter("pulse_speed", float(_settings.get("pulse_speed", 2.0)))
			_shader_material.set_shader_parameter("pulsing", bool(_settings.get("pulsing", true)))
			_shader_material.set_shader_parameter("vertical", vertical)
			_update_geometry()
	else:
		material = null
	UIPremadeContract.apply_common(self, values)


func _update_geometry() -> void:
	if _shader_material != null:
		_shader_material.set_shader_parameter("rect_size", size)
