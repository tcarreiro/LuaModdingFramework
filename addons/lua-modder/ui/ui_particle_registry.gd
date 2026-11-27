class_name UIParticleRegistry extends Registry

var _definitions: Dictionary[String, UIParticleDefinition] = {}
var _finalized := false


func register_particles(definition: UIParticleDefinition) -> bool:
	if _finalized or definition == null:
		errors.append("Particle registry is finalized or the definition is null.")
		return false
	if definition.id.is_empty() or _definitions.has(definition.id):
		errors.append("Invalid or duplicate particle ID '%s'." % definition.id)
		return false
	if not definition.owner_mod_id.is_empty() and not definition.id.begins_with(definition.owner_mod_id + ":"):
		errors.append("Particle ID does not belong to its owner.")
		return false
	if not UIParticleDefinition.validate_properties(definition.properties, errors):
		return false
	_definitions[definition.id] = definition.copy()
	return true


func get_particles(id: String, trusted: bool = false) -> UIParticleDefinition:
	if not _definitions.has(id):
		errors.append("Unknown particle preset '%s'." % id)
		return null
	var definition: UIParticleDefinition = _definitions[id]
	if not trusted and not definition.exposed_to_mods:
		errors.append("Particle preset '%s' is private." % id)
		return null
	return definition.copy()


func finalize() -> bool:
	_finalized = errors.is_empty()
	return _finalized


func is_finalized() -> bool:
	return _finalized
