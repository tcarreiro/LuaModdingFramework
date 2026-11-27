class_name GameMods extends Node

# The game-specific entry point. It configures LuaModderHost; the framework
# owns the registries, UI layers and the lifecycle of mod sessions.

@export var game_version := "1.0.0"
@export_dir var pages_path := "res://example/consumer/pages"
@export var first_page := "main_menu.lua"
@export var builtin_mods_path := ""  # Empty = ProjectSettings.
@export var user_mods_path := ""     # Empty = ProjectSettings.
@export var allowed_style_mods: Array[String] = ["core"]

var host: LuaModderHost
var errors: Array[String] = []

var components: UIComponentRegistry:
	get:
		return host.components if host != null else null

var styles: UIStyleRegistry:
	get:
		return host.styles if host != null else null

var animations: UIAnimationRegistry:
	get:
		return host.animations if host != null else null

var mod_manager: ModManager:
	get:
		return host.mod_manager if host != null else null

var installed_mods: Array[ModManifest]:
	get:
		if host != null:
			return host.installed_mods
		return []


func initialize(framework: LuaModderHost) -> bool:
	errors.clear()
	host = framework
	if host == null:
		errors.append("GameMods needs a LuaModderHost in the scene.")
		return false
	var success = host.initialize(create_configuration())
	errors.append_array(host.errors)
	return success


func create_configuration() -> LuaModderConfiguration:
	var config := LuaModderConfiguration.new()
	config.game_version = game_version
	config.pages_path = pages_path
	config.first_page = first_page
	config.builtin_mods_path = builtin_mods_path
	config.user_mods_path = user_mods_path
	config.style_registration_mods = allowed_style_mods.duplicate()
	# Unspecified paths and Lua execution limits are read from ProjectSettings.
	# Override this method to register game-specific APIs, content types, etc.
	return config


func resolve(requested: Array[String]) -> Array[ModManifest]:
	errors.clear()
	var result = host.resolve_mods(requested)
	errors.append_array(host.errors)
	return result


func settings_for(requested: Array[String]) -> SettingsRegistry:
	errors.clear()
	var result = host.prepare_session(requested)
	errors.append_array(host.errors)
	return result


func start_game(values: Dictionary, existing_mod_ids: Array[String] = [], saved_storage: Dictionary = {}) -> bool:
	errors.clear()
	var result = host.start_session(values, existing_mod_ids, saved_storage)
	errors.append_array(host.errors)
	return result


func end_game() -> void:
	if host != null:
		host.end_session()
