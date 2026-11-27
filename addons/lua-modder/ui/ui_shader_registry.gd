class_name UIShaderRegistry extends Registry

var _definitions: Dictionary[String, UIShaderDefinition] = {}
var _finalized := false


func register_shader(definition: UIShaderDefinition) -> bool:
	if _finalized or definition == null:
		errors.append("Shader registry is finalized or the definition is null.")
		return false
	if definition.id.is_empty() or _definitions.has(definition.id) or definition.shader == null:
		errors.append("Invalid or duplicate shader '%s'." % definition.id)
		return false
	if not definition.owner_mod_id.is_empty() and not definition.id.begins_with(definition.owner_mod_id + ":"):
		errors.append("Shader ID does not belong to its owner.")
		return false
	if not definition.shader is Shader or not definition.shader.code.contains("shader_type canvas_item"):
		errors.append("UI shaders must use shader_type canvas_item.")
		return false
	_definitions[definition.id] = definition.copy()
	return true


func get_shader(id: String, trusted: bool = false, requester_id: String = "") -> Shader:
	if not _definitions.has(id):
		errors.append("Unknown shader '%s'." % id)
		return null
	var definition: UIShaderDefinition = _definitions[id]
	if not trusted and not definition.exposed_to_mods and requester_id != definition.owner_mod_id:
		errors.append("Shader '%s' is private." % id)
		return null
	return definition.shader


func finalize() -> bool:
	_finalized = errors.is_empty()
	return _finalized


func is_finalized() -> bool:
	return _finalized
