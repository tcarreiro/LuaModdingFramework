extends GutTest

var styles: UIStyleRegistry
var components: UIComponentRegistry
var premades: UIPremadeCatalog


func before_each() -> void:
	styles = UIStyleRegistry.new()
	components = UIComponentRegistry.new()
	components.style_registry = styles
	premades = UIPremadeCatalog.new()
	assert_true(premades.install(components, styles), str(premades.errors))


func _finish() -> void:
	assert_true(styles.finalize(), str(styles.errors))
	assert_true(components.finalize(), str(components.errors))


func test_gdscript_gradient_matches_inspector_fields() -> void:
	var style := UIStyleDefinition.new()
	style.id = "test:gradient"
	style.visual = {"background_gradient": {
		"fill": "radial", "fill_from": Vector2(0.25, 0.5), "fill_to": Vector2(0.8, 0.5),
		"width": 400, "height": 128, "repeat": "mirror", "use_hdr": true,
		"interpolation_mode": "cubic", "interpolation_color_space": "oklab",
		"stops": [
			{"offset": 0.0, "color": Color("#FF000000")},
			{"offset": 0.5, "color": Color("#FF0000FF")},
			{"offset": 1.0, "color": Color("#0000FF00")}
		]
	}}
	assert_true(styles.register_style(style), str(styles.errors))
	_finish()
	var prepared := styles.prepare_instance(style.id, {}, true)
	assert_not_null(prepared)
	if prepared == null:
		return
	var box := prepared.styleboxes.get("normal") as StyleBoxTexture
	assert_not_null(box)
	if box == null:
		return
	var texture := box.texture as GradientTexture2D
	assert_not_null(texture)
	if texture == null:
		return
	assert_eq(texture.fill, GradientTexture2D.FILL_RADIAL)
	assert_eq(texture.repeat, GradientTexture2D.REPEAT_MIRROR)
	assert_eq(texture.fill_from, Vector2(0.25, 0.5))
	assert_eq(texture.fill_to, Vector2(0.8, 0.5))
	assert_eq(texture.width, 400)
	assert_eq(texture.height, 128)
	assert_true(texture.use_hdr)
	assert_eq(texture.gradient.interpolation_mode, Gradient.GRADIENT_INTERPOLATE_CUBIC)
	assert_eq(texture.gradient.interpolation_color_space, Gradient.GRADIENT_COLOR_SPACE_OKLAB)
	assert_eq(texture.gradient.get_point_count(), 3)
	assert_eq(texture.gradient.get_color(0), Color("#FF000000"))


func test_lua_can_define_gradient_without_asset() -> void:
	var state := ContentState.new(ContentTypeRegistry.new(), components)
	state.start()
	var ok := state.execute('''
		assert(UI.define_style("core:gradient-test", {
			background_gradient = {
				fill = "square", direction = "vertical", repeat = "repeat",
				fill_from = {x=0.5,y=0.1}, fill_to = {x=0.5,y=0.9},
				width = 256, height = 32, use_hdr = false,
				interpolation_mode = "linear", interpolation_color_space = "linear_srgb",
				stops = {
					{offset=0.0, color="#FFFFFF00"},
					{offset=0.5, color="red"},
					{offset=1.0, color="#FFFFFF00"}
				}
			}
		}))
	''', "core")
	assert_true(ok, str(state.get_errors()))
	state.close()
	_finish()
	var prepared := styles.prepare_instance("core:gradient-test", {}, true)
	assert_not_null(prepared)
	if prepared == null:
		return
	var box := prepared.styleboxes["normal"] as StyleBoxTexture
	var texture := box.texture as GradientTexture2D
	assert_eq(texture.fill, GradientTexture2D.FILL_SQUARE)
	assert_eq(texture.repeat, GradientTexture2D.REPEAT)
	assert_eq(texture.fill_from, Vector2(0.5, 0.1))
	assert_eq(texture.gradient.get_color(1), Color.RED)
	assert_eq(texture.gradient.get_color(0).a, 0.0)


func test_inline_gradient_replaces_inherited_solid_background() -> void:
	_finish()
	var instance := components.instantiate_component(UIBuiltinIds.BUTTON, {
		"label": "Gradient", "background_gradient": {
			"direction": "horizontal", "stops": [
				{"offset": 0.0, "color": "transparent"},
				{"offset": 1.0, "color": "#AABBCC"}
			]
		}
	}, true)
	assert_not_null(instance, str(components.errors))
	if instance == null:
		return
	var normal := (instance.content_root as Button).get_theme_stylebox(&"normal")
	assert_true(normal is StyleBoxTexture)
	instance.clear_callbacks()
	instance.root.free()


func test_gradient_as_native_resource() -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color.RED)
	gradient.set_color(1, Color.BLUE)
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 256
	texture.height = 64
	var style := UIStyleDefinition.new()
	style.id = "test:native"
	style.visual = {"background_gradient": texture}
	assert_true(styles.register_style(style), str(styles.errors))
	_finish()
	var prepared := styles.prepare_instance("test:native", {}, true)
	var box := prepared.styleboxes["panel"] as StyleBoxTexture
	assert_true(box.texture is GradientTexture2D)


func test_invalid_gradient_is_rejected_before_compilation() -> void:
	for values in [
		{"stops": [{"offset": 0.0, "color": "red"}]},
		{"stops": [{"offset": 0, "color": "red"}, {"offset": 1, "color": "not-a-color"}]},
		{"fill": "unknown", "stops": [{"offset": 0, "color": "red"}, {"offset": 1, "color": "blue"}]},
		{"width": 99999, "stops": [{"offset": 0, "color": "red"}, {"offset": 1, "color": "blue"}]}
	]:
		var factory := UIGradientFactory.new()
		assert_false(factory.validate(values))
		assert_false(factory.errors.is_empty())
	var compiler := UIStyleBoxCompiler.new()
	assert_false(compiler.validate_properties({"background_gradient": {
		"stops": [{"offset": 0, "color": "red"}, {"offset": 1, "color": "blue"}]
	}, "border_radius": 8}))
