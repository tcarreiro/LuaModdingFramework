class_name UIGraphicsContentRegistration extends RefCounted

const MAX_ENTRIES := 128
const MAX_DEPTH := 8
const MAX_SHADER_SOURCE_LENGTH := 262144

var errors: Array[String] = []
var assets: ModAssetRegistry
var particles: UIParticleRegistry
var shaders: UIShaderRegistry
var materials: UIMaterialRegistry


func _init(asset_registry: ModAssetRegistry, particle_registry: UIParticleRegistry, shader_registry: UIShaderRegistry, material_registry: UIMaterialRegistry) -> void:
	assets = asset_registry
	particles = particle_registry
	shaders = shader_registry
	materials = material_registry


func define_particles(owner: String, id: Variant, data: Variant) -> bool:
	errors.clear()
	if particles == null or not _valid_id(owner, id) or not data is LuaTable:
		return _fail("UI.define_particles expects an owned ID and a Lua table.")
	var descriptor := _convert(data)
	if descriptor == null or not descriptor is Dictionary or not errors.is_empty():
		return false
	if not _valid_keys(descriptor, ["properties", "exposed_to_mods"]):
		return false
	var props: Variant = descriptor.get("properties", {})
	if not props is Dictionary:
		return _fail("Particle properties must be a map.")
	var definition := UIParticleDefinition.new()
	definition.id = id
	definition.owner_mod_id = owner
	definition.exposed_to_mods = descriptor.get("exposed_to_mods", false) == true
	definition.properties = props
	if not particles.register_particles(definition):
		errors.append_array(particles.errors)
		return false
	return true


func define_shader(owner: String, id: Variant, data: Variant) -> bool:
	errors.clear()
	if shaders == null or not _valid_id(owner, id) or not data is LuaTable:
		return _fail("UI.define_shader expects an owned ID and a Lua table.")
	var descriptor := _convert(data)
	if not descriptor is Dictionary or not errors.is_empty() or not _valid_keys(descriptor, ["asset", "source", "exposed_to_mods"]):
		return false
	if descriptor.has("source") == descriptor.has("asset"):
		return _fail("Specify exactly one of 'source' or 'asset'.")
	var shader: Shader
	if descriptor.has("asset"):
		var asset_id := str(descriptor["asset"])
		if not asset_id.begins_with(owner + ":"):
			return _fail("Shader asset must belong to the registering mod.")
		shader = assets.get_shader(asset_id) if assets != null else null
	else:
		var source := str(descriptor["source"])
		if source.length() > MAX_SHADER_SOURCE_LENGTH or not source.contains("shader_type canvas_item"):
			return _fail("Invalid or excessively large UI shader source.")
		shader = Shader.new()
		shader.code = source
	if shader == null:
		return _fail("Cannot load UI shader '%s'." % id)
	var definition := UIShaderDefinition.new()
	definition.id = id
	definition.owner_mod_id = owner
	definition.exposed_to_mods = descriptor.get("exposed_to_mods", false) == true
	definition.shader = shader
	if not shaders.register_shader(definition):
		errors.append_array(shaders.errors)
		return false
	return true


func define_material(owner: String, id: Variant, data: Variant) -> bool:
	errors.clear()
	if materials == null or not _valid_id(owner, id) or not data is LuaTable:
		return _fail("UI.define_material expects an owned ID and a Lua table.")
	var descriptor := _convert(data)
	if not descriptor is Dictionary or not errors.is_empty() or not _valid_keys(descriptor, ["shader", "uniforms", "exposed_to_mods"]):
		return false
	if typeof(descriptor.get("shader")) != TYPE_STRING or not descriptor.get("uniforms", {}) is Dictionary:
		return _fail("Material expects a shader ID and a uniforms map.")
	var definition := UIMaterialDefinition.new()
	definition.id = id
	definition.owner_mod_id = owner
	definition.exposed_to_mods = descriptor.get("exposed_to_mods", false) == true
	definition.shader_id = descriptor["shader"]
	if shaders.get_shader(definition.shader_id, owner == "core", owner) == null:
		return _fail("Shader '%s' is unknown or not available to this mod." % definition.shader_id)
	definition.uniforms = descriptor.get("uniforms", {})
	if not materials.register_material(definition):
		errors.append_array(materials.errors)
		return false
	return true


func _valid_id(owner: String, id: Variant) -> bool:
	return typeof(id) == TYPE_STRING and id.length() <= 128 and id.begins_with(owner + ":")


func _valid_keys(data: Dictionary, names: Array[String]) -> bool:
	for key in data:
		if not key in names:
			return _fail("Unknown graphics definition property '%s'." % str(key))
	return true


func _convert(value: Variant, depth: int = 0) -> Variant:
	if depth > MAX_DEPTH:
		_fail("Graphics descriptor nesting exceeds limits.")
		return null
	if value is LuaTable:
		var source := (value as LuaTable).to_dictionary()
		if source.size() > MAX_ENTRIES:
			_fail("Graphics descriptor exceeds size limits.")
			return null
		var sequential := true
		for index in range(1, source.size() + 1):
			if not source.has(index):
				sequential = false
				break
		if sequential and not source.is_empty():
			var array: Array = []
			for index in range(1, source.size() + 1):
				array.append(_convert(source[index], depth + 1))
			return array
		var result := {}
		for key in source:
			if typeof(key) != TYPE_STRING:
				_fail("Graphics descriptor map keys must be strings.")
				return null
			result[key] = _convert(source[key], depth + 1)
		return result
	if typeof(value) == TYPE_FLOAT and not is_finite(value):
		_fail("Graphics descriptor contains a nonfinite number.")
		return null
	if typeof(value) in [TYPE_INT, TYPE_FLOAT, TYPE_BOOL, TYPE_STRING]:
		return value
	_fail("Unsupported value in graphics descriptor.")
	return null


func _fail(message: String) -> bool:
	errors.append(message)
	return false
