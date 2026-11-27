class_name LuaModderHost extends Node

var errors: Array[String] = []
var ui_root: UIRootHost
var mod_manager: ModManager
var assets: ModAssetRegistry
var styles: UIStyleRegistry
var animations: UIAnimationRegistry
var components: UIComponentRegistry
var premades: UIPremadeCatalog
var content: ContentRegistry
var settings: SettingsRegistry
var runtime: RuntimeManager
var installed_mods: Array[ModManifest] = []

var _config: LuaModderConfiguration
var _types: ContentTypeRegistry
var _bootstrap_catalogs: Dictionary = {}
var _resolved_mods: Array[ModManifest] = []
var _initialized := false
var _active := false
var _screen_instance: UIComponentInstance
var _modal_entries: Array[Dictionary] = []


func _ready() -> void:
	ui_root = UIRootHost.new()
	ui_root.name = "UIRoot"
	add_child(ui_root)


func initialize(configuration: LuaModderConfiguration) -> bool:
	errors.clear()
	if _initialized:
		return _fail("LuaModderHost has already been initialized.")
	if not is_inside_tree() or ui_root == null or not ui_root.is_node_ready():
		return _fail("LuaModderHost must be inside the SceneTree before initialization.")
	if configuration == null or not ModVersion.is_valid(configuration.game_version):
		return _fail("Consumer must provide a valid semantic game_version.")
	_config = configuration
	_types = configuration.content_types if configuration.content_types != null else ContentTypeRegistry.new()
	mod_manager = ModManager.new(configuration.game_version, configuration.builtin_mods_path, configuration.user_mods_path)
	mod_manager.discover()
	if not mod_manager.discovery_errors.is_empty():
		errors.append_array(mod_manager.discovery_errors)
		return false
	installed_mods = mod_manager.get_available_mods()
	assets = ModAssetRegistry.new()
	assets.configure(installed_mods)
	var catalogs := _create_catalogs()
	if catalogs.is_empty() or not _load_consumer_pages(catalogs) or not _finalize_catalogs(catalogs):
		return false
	_bootstrap_catalogs = catalogs
	_activate_catalogs(catalogs)
	_initialized = true
	return true


func resolve_mods(requested: Array[String]) -> Array[ModManifest]:
	errors.clear()
	if not _initialized:
		_fail("Initialize LuaModderHost before resolving mods.")
		return []
	var resolved := mod_manager.resolve(requested)
	if not mod_manager.resolution_errors.is_empty():
		errors.append_array(mod_manager.resolution_errors)
	return resolved


func prepare_session(requested: Array[String]) -> SettingsRegistry:
	errors.clear()
	if _active:
		_fail("End the current session before preparing a new one.")
		return null
	_resolved_mods = resolve_mods(requested)
	settings = null
	if _resolved_mods.is_empty() or not errors.is_empty():
		return null
	var loader := SettingsLoader.new()
	settings = loader.run(_resolved_mods)
	if settings == null:
		errors.append_array(loader.errors)
	return settings


func start_session(values: Dictionary = {}, existing_mod_ids: Array[String] = [], saved_storage: Dictionary = {}, configuration_changes: Variant = null) -> bool:
	errors.clear()
	if _active or settings == null or _resolved_mods.is_empty():
		return _fail("Call prepare_session() before starting a session.")
	var startup := _effective_settings(values)
	if not errors.is_empty():
		return false
	var catalogs := _create_catalogs()
	if catalogs.is_empty() or not _load_consumer_pages(catalogs, startup):
		return false
	var loader := ContentLoader.new(_types)
	var session_content := loader.run(_resolved_mods, startup, catalogs["components"], _authorized_styles())
	if session_content == null:
		errors.append_array(loader.errors)
		return false
	if not _finalize_catalogs(catalogs):
		return false
	var session_runtime := RuntimeManager.new()
	if not session_runtime.configure_ui_bridge(Callable(self, "_create_ui_bridge").bind(catalogs["components"])) \
			or not session_runtime.prepare(_resolved_mods) \
			or not session_runtime.activate(_config.game_functions, existing_mod_ids, configuration_changes, saved_storage, _config.runtime_api):
		errors.append_array(session_runtime.errors)
		session_runtime.close()
		return false
	_activate_catalogs(catalogs)
	content = session_content
	runtime = session_runtime
	_active = true
	return true


func end_session() -> void:
	if runtime != null:
		runtime.close()
		runtime = null
	_active = false
	settings = null
	_resolved_mods.clear()
	if not _bootstrap_catalogs.is_empty():
		_activate_catalogs(_bootstrap_catalogs)


func is_session_active() -> bool:
	return _active


func show_screen(component_id: String, properties: Dictionary = {}) -> UIComponentInstance:
	if not _initialized:
		_fail("Cannot show a screen before initialization.")
		return null
	var instance := _make_component(component_id, properties)
	if instance == null:
		return null
	if _screen_instance != null and is_instance_valid(_screen_instance.root):
		_screen_instance.clear_callbacks()
		_screen_instance.root.queue_free()
	var visual := ui_root.mount_component(instance.root, "screen")
	if visual == null:
		instance.root.free()
		_fail("Cannot mount the screen component.")
		return null
	instance.root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen_instance = instance
	return instance


func open_modal(component_id: String, properties: Dictionary = {}) -> UIComponentInstance:
	var instance := _make_component(component_id, properties)
	if instance == null:
		return null
	var visual := ui_root.mount_component(instance.root, "modal", true)
	if visual == null:
		instance.root.free()
		_fail("Cannot mount the modal component.")
		return null
	_modal_entries.append({"instance": instance, "visual": visual})
	return instance


func close_modal() -> void:
	if _modal_entries.is_empty():
		return
	var entry: Dictionary = _modal_entries.pop_back()
	var instance: UIComponentInstance = entry["instance"]
	instance.clear_callbacks()
	var visual: Control = entry["visual"]
	if is_instance_valid(visual):
		visual.queue_free()


func _make_component(id: String, properties: Dictionary) -> UIComponentInstance:
	if components == null:
		_fail("The UI component registry is unavailable.")
		return null
	var instance := components.instantiate_component(id, properties, true)
	if instance == null:
		errors.append_array(components.errors)
	return instance


func _create_catalogs() -> Dictionary:
	var ui_styles := UIStyleRegistry.new()
	ui_styles.texture_resolver = Callable(assets, "get_texture")
	ui_styles.sound_resolver = Callable(assets, "get_sound")
	var ui_components := UIComponentRegistry.new()
	ui_components.style_registry = ui_styles
	var ui_animations := UIAnimationRegistry.new()
	ui_components.animation_registry = ui_animations
	var ui_premades := UIPremadeCatalog.new(assets)
	if not ui_premades.install(ui_components, ui_styles):
		errors.append_array(ui_premades.errors)
		return {}
	if _config.register_ui.is_valid() and not _config.register_ui.call(ui_components, ui_styles, ui_animations, assets):
		return _catalog_error("Consumer registration callback failed.")
	return {"components": ui_components, "styles": ui_styles, "animations": ui_animations, "premades": ui_premades}


func _load_consumer_pages(catalogs: Dictionary, startup: Dictionary = {}) -> bool:
	if _config.pages_path.is_empty():
		return true
	var files: Array[String] = []
	var directory := DirAccess.open(_config.pages_path)
	if directory == null:
		return _fail("Cannot read consumer Lua pages: %s" % _config.pages_path)
	for name in directory.get_files():
		if name.get_extension().to_lower() == "lua":
			files.append(name)
	files.sort()
	if not _config.first_page.is_empty():
		if not files.has(_config.first_page):
			return _fail("Required first Lua page '%s' not found in '%s'." % [_config.first_page, _config.pages_path])
		files.erase(_config.first_page)
		files.push_front(_config.first_page)
	var versions: Dictionary = {}
	for manifest in installed_mods:
		versions[manifest.id] = manifest.version
	var state := ContentState.new(_types, catalogs["components"], _authorized_styles())
	state.start(startup, versions)
	for name in files:
		var path := _config.pages_path.path_join(name)
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			errors.append("Cannot open consumer Lua page: %s" % path)
			state.close()
			return false
		var source := file.get_as_text()
		file.close()
		if not state.execute(source, "core", path):
			errors.append_array(state.get_errors())
			state.close()
			return false
	var parsed := state.finish()
	if parsed == null:
		errors.append_array(state.get_errors())
		return false
	catalogs["content"] = parsed
	return true


func _finalize_catalogs(catalogs: Dictionary) -> bool:
	var ui_styles: UIStyleRegistry = catalogs["styles"]
	var ui_animations: UIAnimationRegistry = catalogs["animations"]
	var ui_components: UIComponentRegistry = catalogs["components"]
	if not ui_styles.finalize():
		errors.append_array(ui_styles.errors)
		return false
	if not ui_animations.finalize():
		errors.append_array(ui_animations.errors)
		return false
	if not ui_components.finalize():
		errors.append_array(ui_components.errors)
		return false
	return true


func _activate_catalogs(catalogs: Dictionary) -> void:
	components = catalogs["components"]
	styles = catalogs["styles"]
	animations = catalogs["animations"]
	premades = catalogs["premades"]
	content = catalogs.get("content")


func _effective_settings(values: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for key in values:
		if not settings.has_setting(str(key)):
			errors.append("Unknown session setting '%s'." % key)
	for setting in settings.get_all_settings():
		var value: Variant = setting.get_effective_value()
		if values.has(setting.id):
			var supplied: Variant = values[setting.id]
			if setting.is_forced() or setting.hidden:
				if supplied != value:
					errors.append("Setting '%s' cannot be overwritten." % setting.id)
			else:
				var problem := settings.validate_player_value(setting.id, supplied)
				if not problem.is_empty():
					errors.append(problem)
				else:
					value = supplied
		result[setting.id] = value
	return result


func _create_ui_bridge(_mod_id: String, state: RuntimeState, ui_components: UIComponentRegistry) -> UIRuntimeBridge:
	var bridge := UIRuntimeBridge.new()
	bridge.setup(ui_components, ui_root.overlay_root, state, ui_root)
	return bridge


func _authorized_styles() -> Array[String]:
	var authorized := _config.style_registration_mods.duplicate()
	if "core" not in authorized:
		authorized.append("core")
	return authorized


func _catalog_error(message: String) -> Dictionary:
	errors.append(message)
	return {}


func _fail(message: String) -> bool:
	errors.append(message)
	return false


func _exit_tree() -> void:
	end_session()
