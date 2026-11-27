class_name UIMaterialDefinition extends RefCounted

var id: String = ""
var owner_mod_id: String = ""
var exposed_to_mods: bool = false
var shader_id: String = ""
var uniforms: Dictionary = {}


func copy() -> UIMaterialDefinition:
	var result := UIMaterialDefinition.new()
	result.id = id
	result.owner_mod_id = owner_mod_id
	result.exposed_to_mods = exposed_to_mods
	result.shader_id = shader_id
	result.uniforms = uniforms.duplicate(true)
	return result
