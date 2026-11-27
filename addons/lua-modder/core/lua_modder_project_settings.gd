@tool
class_name LuaModderProjectSettings extends RefCounted

const MODS_BUILTIN_PATH := "lua_modder/mods/builtin_mods_folder_path"
const MODS_USER_PATH := "lua_modder/mods/user_mods_folder_path"
const MODS_CREATE_USER_DIRECTORY := "lua_modder/mods/create_user_directory"
const LUA_MAX_INSTRUCTIONS := "lua_modder/lua/max_instructions"
const LUA_MAX_DURATION_MS := "lua_modder/lua/max_duration_ms"
const LUA_MAX_MEMORY_BYTES := "lua_modder/lua/max_memory_bytes"


static func register_settings(builtin_default: String, user_default: String, instructions: int, duration_ms: int, memory_bytes: int) -> void:
	_register(MODS_BUILTIN_PATH, builtin_default, TYPE_STRING)
	_register(MODS_USER_PATH, user_default, TYPE_STRING)
	_register(MODS_CREATE_USER_DIRECTORY, true, TYPE_BOOL)
	_register(LUA_MAX_INSTRUCTIONS, instructions, TYPE_INT, PROPERTY_HINT_RANGE, "1000,10000000,1000,or_greater")
	_register(LUA_MAX_DURATION_MS, duration_ms, TYPE_INT, PROPERTY_HINT_RANGE, "1,30000,1,or_greater")
	_register(LUA_MAX_MEMORY_BYTES, memory_bytes, TYPE_INT, PROPERTY_HINT_RANGE, "1048576,268435456,1048576,or_greater")


static func get_configured_path(setting: String, fallback: String) -> String:
	var value: Variant = ProjectSettings.get_setting(setting, fallback)
	if typeof(value) != TYPE_STRING or String(value).strip_edges().is_empty():
		return fallback
	return String(value).strip_edges()


static func get_bool(setting: String, fallback: bool) -> bool:
	var value: Variant = ProjectSettings.get_setting(setting, fallback)
	return value if typeof(value) == TYPE_BOOL else fallback


static func get_positive_int(setting: String, fallback: int) -> int:
	var value: Variant = ProjectSettings.get_setting(setting, fallback)
	if typeof(value) != TYPE_INT or value <= 0:
		return fallback
	return value


static func _register(name: String, default_value: Variant, value_type: int, hint: int = PROPERTY_HINT_NONE, hint_string: String = "") -> void:
	if not ProjectSettings.has_setting(name):
		ProjectSettings.set_setting(name, default_value)
	ProjectSettings.set_initial_value(name, default_value)
	var info := {"name": name, "type": value_type}
	if hint != PROPERTY_HINT_NONE:
		info["hint"] = hint
		info["hint_string"] = hint_string
	ProjectSettings.add_property_info(info)
	ProjectSettings.set_as_basic(name, true)
