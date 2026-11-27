class_name UIMaterialRegistry extends Registry

var shaders: UIShaderRegistry
var assets: ModAssetRegistry
var _definitions: Dictionary[String, UIMaterialDefinition] = {}
var _finalized := false


func register_material(definition: UIMaterialDefinition) -> bool:
	if _finalized or definition == null:
		errors.append("Material registry is finalized or the definition is null.")
		return false
	if definition.id.is_empty() or _definitions.has(definition.id) or definition.shader_id.is_empty():
		errors.append("Invalid or duplicate material '%s'." % definition.id)
		return false
	if not definition.owner_mod_id.is_empty() and not definition.id.begins_with(definition.owner_mod_id + ":"):
		errors.append("Material ID does not belong to its owner.")
		return false
	_definitions[definition.id] = definition.copy()
	return true


func get_material(id: String, trusted: bool = false) -> UIMaterialDefinition:
	if not _definitions.has(id):
		errors.append("Unknown material '%s'." % id)
		return null
	var definition: UIMaterialDefinition = _definitions[id]
	if not trusted and not definition.exposed_to_mods:
		errors.append("Material '%s' is private." % id)
		return null
	return definition.copy()


func build(id: String, uniforms: Dictionary = {}, trusted: bool = false) -> ShaderMaterial:
	if not _definitions.has(id) or shaders == null:
		errors.append("Unknown material '%s'." % id)
		return null
	var definition: UIMaterialDefinition = _definitions[id]
	if not trusted and not definition.exposed_to_mods:
		errors.append("Material '%s' is private." % id)
		return null
	var shader := shaders.get_shader(definition.shader_id, true)
	if shader == null:
		errors.append_array(shaders.errors)
		return null
	var result := ShaderMaterial.new()
	result.shader = shader
	var resolved := definition.uniforms.duplicate(true)
	resolved.merge(uniforms, true)
	var valid_names: Dictionary = {}
	for info in shader.get_shader_uniform_list():
		valid_names[String(info["name"])] = true
	for name in resolved:
		if not valid_names.has(str(name)):
			errors.append("Material '%s': unknown uniform '%s'." % [id, name])
			return null
		var value: Variant = resolve_uniform(resolved[name])
		if value == null:
			errors.append("Cannot resolve uniform '%s'." % name)
			return null
		result.set_shader_parameter(str(name), value)
	return result


func resolve_uniform(value: Variant) -> Variant:
	if typeof(value) == TYPE_STRING:
		var text_value := String(value)
		if text_value.contains(":") and assets != null:
			return assets.get_texture(text_value)
		var invalid := Color(-1.0, -1.0, -1.0, -1.0)
		var parsed := Color.from_string(text_value, invalid)
		if parsed != invalid:
			return parsed
	elif value is Dictionary and value.has("x") and value.has("y"):
		return Vector2(float(value["x"]), float(value["y"]))
	return value


func finalize() -> bool:
	if shaders == null:
		errors.append("Shader registry is required.")
		return false
	for definition in _definitions.values():
		if shaders.get_shader(definition.shader_id, true) == null:
			errors.append("Missing shader '%s' for material '%s'." % [definition.shader_id, definition.id])
	_finalized = errors.is_empty()
	return _finalized


func is_finalized() -> bool:
	return _finalized
