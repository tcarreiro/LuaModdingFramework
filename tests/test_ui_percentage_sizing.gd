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


func _release(instance: UIComponentInstance) -> void:
	if instance != null and is_instance_valid(instance.root):
		instance.clear_callbacks()
		instance.root.free()


func test_numeric_min_size_keeps_original_control_without_extra_wrapper() -> void:
	_finish()
	var instance := components.instantiate_component(UIBuiltinIds.LABEL, {"min_size": {"x": 240, "y": 50}}, true)
	assert_not_null(instance, str(components.errors))
	if instance == null:
		return
	assert_same(instance.root, instance.content_root)
	assert_eq(instance.content_root.custom_minimum_size, Vector2(240, 50))
	_release(instance)


func test_percentage_width_and_height_follow_parent_resizing() -> void:
	_finish()
	var parent := Control.new()
	parent.size = Vector2(800, 600)
	add_child_autofree(parent)
	var instance := components.instantiate_component(UIBuiltinIds.LABEL, {
		"text": "Porcentagem", "width": "50%", "height": "25%"
	}, true)
	assert_not_null(instance, str(components.errors))
	if instance == null:
		return
	assert_true(instance.root is UIRelativeSizeContainer)
	parent.add_child(instance.root)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_almost_eq(instance.root.get_combined_minimum_size().x, 400.0, 0.01)
	assert_almost_eq(instance.root.get_combined_minimum_size().y, 150.0, 0.01)
	parent.size = Vector2(400, 320)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_almost_eq(instance.root.get_combined_minimum_size().x, 200.0, 0.01)
	assert_almost_eq(instance.root.get_combined_minimum_size().y, 80.0, 0.01)
	parent.remove_child(instance.root)
	_release(instance)


func test_mixed_min_size_percentage_and_numeric_value() -> void:
	_finish()
	var parent := Control.new()
	parent.size = Vector2(600, 300)
	add_child_autofree(parent)
	var instance := components.instantiate_component(UIBuiltinIds.LABEL, {
		"text": "Misto", "min_size": {"x": "60%", "y": 30}
	}, true)
	assert_not_null(instance, str(components.errors))
	if instance == null:
		return
	parent.add_child(instance.root)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_almost_eq(instance.root.get_combined_minimum_size().x, 360.0, 0.01)
	assert_gte(instance.root.get_combined_minimum_size().y, 30.0)
	parent.remove_child(instance.root)
	_release(instance)


func test_percentage_sizes_are_valid_in_gdscript_styles() -> void:
	var style := UIStyleDefinition.new()
	style.id = "test:relative"
	style.layout = {"size": {"x": "80%", "y": 100}, "min_width": "25%", "max_width": "95%"}
	assert_true(styles.register_style(style), str(styles.errors))


func test_invalid_percentage_rejected() -> void:
	for value in ["banana", "50px", "-10%", "1e999%"]:
		var style := UIStyleDefinition.new()
		style.id = "test:bad-%s" % str(value)
		style.layout = {"width": value}
		assert_false(styles.register_style(style))
		styles.errors.clear()


func test_percentage_size_uses_parent_content_width_in_div() -> void:
	_finish()
	var parent := VBoxContainer.new()
	parent.size = Vector2(500, 360)
	add_child_autofree(parent)
	var instance := components.instantiate_component(UIBuiltinIds.LABEL, {
		"text": "Metade", "width": "50%"
	}, true)
	assert_not_null(instance, str(components.errors))
	if instance == null:
		return
	parent.add_child(instance.root)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_almost_eq(instance.root.get_combined_minimum_size().x, 250.0, 0.01)
	parent.remove_child(instance.root)
	_release(instance)


func test_max_width_limits_rendered_control() -> void:
	_finish()
	var parent := Control.new()
	parent.size = Vector2(1000, 400)
	add_child_autofree(parent)
	var instance := components.instantiate_component(UIBuiltinIds.LABEL, {
		"text": "Limite", "width": "80%", "max_width": 320
	}, true)
	assert_not_null(instance, str(components.errors))
	if instance == null:
		return
	parent.add_child(instance.root)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_almost_eq(instance.root.size.x, 320.0, 0.01)
	assert_almost_eq(instance.content_root.size.x, 320.0, 0.01)
	parent.remove_child(instance.root)
	_release(instance)
