class_name UIComponentShaderOverlay extends ColorRect

var _materials: UIMaterialRegistry
var _assets: ModAssetRegistry
var _shader_material: ShaderMaterial
var _settings: Dictionary = {}
var _activation_tween: Tween


func _ready() -> void:
	color = Color.WHITE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_update_geometry)
	_update_geometry()


func get_premade_default_size_flags() -> Vector2i:
	return Vector2i(Control.SIZE_EXPAND_FILL, Control.SIZE_EXPAND_FILL)


func set_material_registry(registry: UIMaterialRegistry) -> void:
	_materials = registry


func set_asset_registry(registry: ModAssetRegistry) -> void:
	_assets = registry


func get_premade_definition() -> UIComponentDefinition:
	return UIPremadeContract.create_definition(UIBuiltinIds.SHADER_OVERLAY, {
		"material_id": UIPremadeContract.property(TYPE_STRING, "ui:sdf-border"),
		"uniforms": UIPremadeContract.property(TYPE_DICTIONARY, {}),
		"noise_texture": UIPremadeContract.property(TYPE_STRING, ""),
		"outset": UIPremadeContract.property(TYPE_FLOAT, -1.0),
		"corner_radius": UIPremadeContract.property(TYPE_FLOAT, -1.0),
		"inner_width": UIPremadeContract.property(TYPE_FLOAT, 30.0),
		"outer_width": UIPremadeContract.property(TYPE_FLOAT, 15.0),
		"glow_color": UIPremadeContract.property(TYPE_STRING, "#7EDFFF"),
		"activation": UIPremadeContract.property(TYPE_FLOAT, 1.0),
		"activation_transition": UIPremadeContract.property(TYPE_FLOAT, 0.18),
		"intensity": UIPremadeContract.property(TYPE_FLOAT, 1.0),
		"noise_amount": UIPremadeContract.property(TYPE_FLOAT, 0.5),
		"pulse_speed": UIPremadeContract.property(TYPE_FLOAT, 2.0)
	})


func apply_premade_properties(values: Dictionary) -> void:
	_settings.merge(values, true)
	if _materials != null and (_shader_material == null or values.has("material_id") or values.has("uniforms")):
		_shader_material = _materials.build(str(_settings.get("material_id", "ui:sdf-border")), _settings.get("uniforms", {}), true)
		material = _shader_material
	if _shader_material == null:
		color = Color.TRANSPARENT
		return
	color = Color.WHITE
	for name in ["inner_width", "outer_width", "intensity", "noise_amount", "pulse_speed"]:
		if _settings.has(name):
			_set_uniform_if_exists(name, _settings[name])
	if values.has("activation") and is_inside_tree() and float(_settings.get("activation_transition", 0.0)) > 0.0:
		if _activation_tween != null:
			_activation_tween.kill()
		var current := float(_shader_material.get_shader_parameter("activation"))
		_activation_tween = create_tween()
		_activation_tween.set_trans(Tween.TRANS_SINE)
		_activation_tween.set_ease(Tween.EASE_OUT)
		_activation_tween.tween_method(_set_activation, current, float(_settings["activation"]), float(_settings["activation_transition"]))
	else:
		_set_uniform_if_exists("activation", float(_settings.get("activation", 1.0)))
	_set_uniform_if_exists("glow_color", Color.from_string(str(_settings.get("glow_color", "#7EDFFF")), Color.WHITE))
	if _assets != null and not str(_settings.get("noise_texture", "")).is_empty():
		_set_uniform_if_exists("noise_map", _assets.get_texture(_settings["noise_texture"]))
	_update_geometry()
	UIPremadeContract.apply_common(self, values)


func _update_geometry() -> void:
	if _shader_material == null:
		return
	_set_uniform_if_exists("rect_size", size)
	var target := _find_sibling_button()
	var outset := float(_settings.get("outset", -1.0))
	if outset < 0.0:
		outset = maxf(0.0, (size.x - target.size.x) * 0.5) if target != null else 0.0
	elif target != null:
		# With an explicit outset the overlay's AABB must grow WITH the button.
		# UIStackLayerLayout centers this layer over the preceding button.
		var button_min := target.get_combined_minimum_size()
		var source_size := Vector2(maxf(target.size.x, button_min.x), maxf(target.size.y, button_min.y))
		var desired := source_size + Vector2.ONE * (outset * 2.0)
		if not custom_minimum_size.is_equal_approx(desired):
			custom_minimum_size = desired
	_set_uniform_if_exists("inset_px", outset)
	var radius := float(_settings.get("corner_radius", -1.0))
	if radius < 0.0 and target != null:
		var box := target.get_theme_stylebox(&"normal") as StyleBoxFlat
		if box != null:
			radius = float(box.corner_radius_top_left)
	_set_uniform_if_exists("corner_radius", maxf(radius, 0.0) if radius >= 0.0 else 12.0)


func _set_activation(value: float) -> void:
	if _shader_material != null:
		_shader_material.set_shader_parameter("activation", value)


func _set_uniform_if_exists(name: String, value: Variant) -> void:
	if _shader_material == null:
		return
	for info in _shader_material.shader.get_shader_uniform_list():
		if str(info["name"]) == name:
			_shader_material.set_shader_parameter(name, value)
			return


func _find_sibling_button() -> BaseButton:
	var parent := get_parent()
	if parent == null:
		return null
	for i in range(get_index() - 1, -1, -1):
		var previous := parent.get_child(i)
		if previous is BaseButton:
			return previous as BaseButton
	return null
