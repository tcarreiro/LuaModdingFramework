class_name LuaModderConfiguration extends RefCounted

# Consumer-owned settings. Empty paths defer to ProjectSettings and ModManager defaults.
var game_version := ""
var pages_path := ""
var first_page := "main_menu.lua"
var builtin_mods_path := ""
var user_mods_path := ""
var style_registration_mods: Array[String] = ["core"]

# Optional advanced integration; the simple consumer never needs these.
var content_types: ContentTypeRegistry
var runtime_api: RuntimeApiRegistry
var game_functions: Dictionary = {}
var register_ui: Callable
