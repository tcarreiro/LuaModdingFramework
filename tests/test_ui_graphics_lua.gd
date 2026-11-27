extends GutTest

var styles: UIStyleRegistry
var components: UIComponentRegistry
var catalog: UIPremadeCatalog
var state: ContentState


func before_each() -> void:
	styles = UIStyleRegistry.new()
	components = UIComponentRegistry.new()
	components.style_registry = styles
	catalog = UIPremadeCatalog.new()
	assert_true(catalog.install(components, styles), str(catalog.errors))
	state = ContentState.new(ContentTypeRegistry.new(), components)
	state.start()


func after_each() -> void:
	if state != null:
		state.close()


func test_lua_definitions_for_shaders_materials_and_particle_presets() -> void:
	var source := '''
		assert(UI.define_particles("core:gold-sparks", {
			properties = { amount = 12, one_shot = true, lifetime = 1.2 },
			exposed_to_mods = true
		}))
		assert(UI.define_shader("core:solid", {
			source = "shader_type canvas_item; void fragment() { COLOR = vec4(1.0); }"
		}))
		assert(UI.define_material("core:solid-material", {
			shader = "core:solid", uniforms = {}
		}))
		assert(UI.define_style("core:shader-line", {
			material = { id = "core:solid-material", target = "self" },
			padding = 2
		}))
	'''
	assert_true(state.execute(source, "core"), str(state.get_errors()))
	assert_not_null(components.particle_registry.get_particles("core:gold-sparks", false))
	assert_not_null(components.shader_registry.get_shader("core:solid", true))
	assert_not_null(components.material_registry.build("core:solid-material", {}, true))
	assert_true(styles.has_style("core:shader-line"))
	assert_true(styles.finalize(), str(styles.errors))
	assert_true(components.finalize(), str(components.errors))


func test_other_mod_cannot_define_graphics_without_permission() -> void:
	assert_false(state.execute('UI.define_shader("other:bad", { source = "shader_type canvas_item;" })', "other"))
	assert_null(components.shader_registry.get_shader("other:bad", true))
