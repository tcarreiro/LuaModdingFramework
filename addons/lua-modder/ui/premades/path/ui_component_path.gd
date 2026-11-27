class_name UIComponentPath extends Control

const FALLBACK_BEZIER := UIPathGeometry.DEFAULT_BEZIER

var _materials: UIMaterialRegistry
var _assets: ModAssetRegistry
var _mesh: MeshInstance2D
var _settings: Dictionary = {}
var _material: ShaderMaterial
var _native_curve: Curve2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mesh = get_node_or_null("Ribbon") as MeshInstance2D
	if _mesh == null:
		_mesh = MeshInstance2D.new()
		_mesh.name = "Ribbon"
		add_child(_mesh)
	if _material != null:
		_mesh.material = _material
	resized.connect(_rebuild_geometry)
	_rebuild_geometry()


func set_material_registry(registry: UIMaterialRegistry) -> void:
	_materials = registry


func set_asset_registry(registry: ModAssetRegistry) -> void:
	_assets = registry


func get_premade_default_size_flags() -> Vector2i:
	return Vector2i(Control.SIZE_EXPAND_FILL, Control.SIZE_SHRINK_BEGIN)


func get_premade_definition() -> UIComponentDefinition:
	return UIPremadeContract.create_definition(UIBuiltinIds.PATH, {
		"bezier": UIPremadeContract.property(TYPE_ARRAY, FALLBACK_BEZIER),
		"samples": UIPremadeContract.property(TYPE_INT, 48),
		"material_id": UIPremadeContract.property(TYPE_STRING, "ui:path-glow"),
		"uniforms": UIPremadeContract.property(TYPE_DICTIONARY, {}),
		"glow_color": UIPremadeContract.property(TYPE_STRING, "#73D7FF"),
		"line_thickness": UIPremadeContract.property(TYPE_FLOAT, 2.5),
		"glow_radius": UIPremadeContract.property(TYPE_FLOAT, 15.0),
		"fade_power": UIPremadeContract.property(TYPE_FLOAT, 1.2),
		"intensity": UIPremadeContract.property(TYPE_FLOAT, 1.5),
		"noise_amount": UIPremadeContract.property(TYPE_FLOAT, 0.6),
		"flow_speed": UIPremadeContract.property(TYPE_FLOAT, 0.22),
		"pulse_speed": UIPremadeContract.property(TYPE_FLOAT, 2.0),
		"pulsing": UIPremadeContract.property(TYPE_BOOL, true),
		"noise_texture": UIPremadeContract.property(TYPE_STRING, ""),
		"ribbon_half_width": UIPremadeContract.property(TYPE_FLOAT, 0.0)
	}, "", [UIKeys.EVENT_MOUSE_ENTERED, UIKeys.EVENT_MOUSE_EXITED])


func apply_premade_properties(values: Dictionary) -> void:
	_settings.merge(values, true)
	if _mesh == null:
		_mesh = get_node_or_null("Ribbon") as MeshInstance2D
	if _materials != null:
		var material_id := String(_settings.get("material_id", "ui:path-glow"))
		if _material == null or values.has("material_id") or values.has("uniforms"):
			_material = _materials.build(material_id, _settings.get("uniforms", {}), true)
			if _mesh != null:
				_mesh.material = _material
	_update_uniforms()
	_rebuild_geometry()
	UIPremadeContract.apply_common(self, values)


func set_curve(curve: Curve2D) -> void:
	_native_curve = curve
	_rebuild_geometry()


func _update_uniforms() -> void:
	if _material == null:
		return
	for name in ["line_thickness", "glow_radius", "fade_power", "intensity", "noise_amount", "flow_speed", "pulse_speed", "pulsing", "ribbon_half_width"]:
		if _settings.has(name):
			_set_uniform_if_exists(name, _settings[name])
	_set_uniform_if_exists("glow_color", Color.from_string(str(_settings.get("glow_color", "#73D7FF")), Color.WHITE))
	var noise_id := str(_settings.get("noise_texture", ""))
	if not noise_id.is_empty() and _assets != null:
		_set_uniform_if_exists("noise_map", _assets.get_texture(noise_id))


func _rebuild_geometry() -> void:
	if _mesh == null or size.x <= 0.0 or size.y <= 0.0:
		return
	var glow := maxf(0.0, float(_settings.get("glow_radius", 15.0)))
	var thickness := maxf(0.0, float(_settings.get("line_thickness", 2.5)))
	var declared := float(_settings.get("ribbon_half_width", 0.0))
	var half_width := maxf(thickness * 0.5 + 1.0, declared if declared > 0.0 else glow * 3.0)
	var points := _native_curve.get_baked_points() if _native_curve != null else UIPathGeometry.sample(_settings.get("bezier", FALLBACK_BEZIER), size, int(_settings.get("samples", 48)))
	_mesh.mesh = UIPathGeometry.create_ribbon(points, half_width)
	if _material != null:
		_set_uniform_if_exists("ribbon_half_width", half_width)


func _set_uniform_if_exists(name: String, value: Variant) -> void:
	if _material == null:
		return
	for info in _material.shader.get_shader_uniform_list():
		if str(info["name"]) == name:
			_material.set_shader_parameter(name, value)
			return
