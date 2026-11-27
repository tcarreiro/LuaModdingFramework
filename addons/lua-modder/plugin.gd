@tool
extends EditorPlugin

func _enter_tree() -> void:
	LuaModderProjectSettings.register_settings(
		ModManager.BUILTIN_MODS_PATH,
		ModManager.USER_MODS_PATH,
		LuaExecutionGuard.DEFAULT_MAX_INSTRUCTIONS,
		LuaExecutionGuard.DEFAULT_MAX_DURATION_MS,
		LuaExecutionGuard.DEFAULT_MAX_MEMORY_BYTES
	)
	if not _check_dependencies():
		return

func _check_dependencies() -> bool:
	if not ClassDB.class_exists("LuaState"):
		push_error(
			"[Lua UI Builder] Missing dependency: 'lua-gdextension' "
			+ "need to be downloaded and installed. "
			+ "See: https://github.com/gilzoide/lua-gdextension"
		)
		return false
	return true
