class_name UIShaderDefinition extends RefCounted

var id: String = ""
var owner_mod_id: String = ""
var exposed_to_mods: bool = false
var shader: Shader


func copy() -> UIShaderDefinition:
	var result := UIShaderDefinition.new()
	result.id = id
	result.owner_mod_id = owner_mod_id
	result.exposed_to_mods = exposed_to_mods
	result.shader = shader
	return result
