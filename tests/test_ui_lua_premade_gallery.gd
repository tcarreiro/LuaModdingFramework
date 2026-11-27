extends GutTest

const PAGES := "res://example/premade_gallery/pages"

var _assets: ModAssetRegistry
var _styles: UIStyleRegistry
var _components: UIComponentRegistry
var _catalog: UIPremadeCatalog
var _state: ContentState


func before_each() -> void:
	_assets = ModAssetRegistry.new()
	var manifest := ModManifest.new()
	manifest.id = "gallery"
	manifest.version = "1.0.0"
	manifest.root_path = "user://premade_gallery"
	var manifests: Array[ModManifest] = [manifest]
	_assets.configure(manifests)
	_styles = UIStyleRegistry.new()
	_styles.texture_resolver = Callable(_assets, "get_texture")
	_styles.sound_resolver = Callable(_assets, "get_sound")
	_components = UIComponentRegistry.new()
	_components.style_registry = _styles
	_components.animation_registry = UIAnimationRegistry.new()
	_catalog = UIPremadeCatalog.new(_assets)
	assert_true(_catalog.install(_components, _styles), str(_catalog.errors))
	_state = ContentState.new(ContentTypeRegistry.new(), _components, ["gallery"])
	_state.start({}, {"gallery": "1.0.0"})


func after_each() -> void:
	if _state != null:
		_state.close()


func test_gallery_lua_pages_register_and_finalize() -> void:
	var folder := DirAccess.open(PAGES)
	assert_not_null(folder)
	if folder == null:
		return
	var paths: Array[String] = []
	for filename in folder.get_files():
		if filename.ends_with(".lua"):
			paths.append(PAGES.path_join(filename))
	paths.sort()
	assert_eq(paths.size(), 3)
	for path in paths:
		var file := FileAccess.open(path, FileAccess.READ)
		assert_not_null(file)
		if file == null:
			return
		assert_true(_state.execute(file.get_as_text(), "gallery", path), str(_state.get_errors()))
		if not _state.get_errors().is_empty():
			return
	assert_not_null(_state.finish(), str(_state.get_errors()))
	assert_true(_styles.finalize(), str(_styles.errors))
	assert_true(_components.animation_registry.finalize(), str(_components.animation_registry.errors))
	assert_true(_components.finalize(), str(_components.errors))
	assert_true(_components.has_component("gallery:app"))
	assert_true(_components.has_component("gallery:section"))
	assert_true(_components.has_component("gallery:demo-button"))
	assert_true(_components.has_component("gallery:demo-curved-panel"))
	assert_true(_components.has_component("gallery:modal-window"))
	var window := _components.get_definition("gallery:modal-window")
	assert_eq(window.event_routes["close_requested"]["source"], "$root")
