extends GutTest

var styles: UIStyleRegistry
var components: UIComponentRegistry
var catalog: UIPremadeCatalog


func before_each() -> void:
	styles = UIStyleRegistry.new()
	components = UIComponentRegistry.new()
	components.style_registry = styles
	catalog = UIPremadeCatalog.new()
	assert_true(catalog.install(components, styles), str(catalog.errors))
	assert_true(styles.finalize(), str(styles.errors))
	assert_true(components.finalize(), str(components.errors))


func _make(id: String, props: Dictionary = {}) -> UIComponentInstance:
	var instance := components.instantiate_component(id, props)
	assert_not_null(instance, str(components.errors))
	return instance


func _free_component(instance: UIComponentInstance) -> void:
	if instance != null and is_instance_valid(instance.root):
		instance.root.free()


func test_graphics_premades_are_discovered() -> void:
	for id in [UIBuiltinIds.PARTICLES, UIBuiltinIds.PATH, UIBuiltinIds.CURVED_PANEL, UIBuiltinIds.SHADER_OVERLAY, UIBuiltinIds.GRADIENT_SEPARATOR]:
		assert_true(components.has_component(id), id)


func test_particle_preset_and_inline_emission_properties() -> void:
	var instance := _make(UIBuiltinIds.PARTICLES, {"preset": "ui:smoke", "amount": 14, "one_shot": true, "emitting": false, "emission_shape": "point"})
	if instance == null:
		return
	var particle := instance.content_root as UIComponentParticles
	var node := particle.get_node("Particles") as GPUParticles2D
	assert_eq(node.amount, 14)
	assert_true(node.one_shot)
	assert_false(node.emitting)
	assert_almost_eq(node.lifetime, 2.25, 0.0001)
	assert_true(node.process_material is ParticleProcessMaterial)
	assert_true(instance.update({"amount": 20, "emitting": true}))
	assert_eq(node.amount, 20)
	_free_component(instance)


func test_sdf_shader_material_is_unique_per_instance() -> void:
	var material_a := components.material_registry.build("ui:sdf-border")
	var material_b := components.material_registry.build("ui:sdf-border")
	assert_not_null(material_a)
	assert_not_null(material_b)
	assert_ne(material_a, material_b)
	if material_a != null and material_b != null:
		material_a.set_shader_parameter("intensity", 2.5)
		assert_ne(material_a.get_shader_parameter("intensity"), material_b.get_shader_parameter("intensity"))


func test_path_bezier_mesh_and_shader() -> void:
	var instance := _make(UIBuiltinIds.PATH, {"bezier": [0.0, 0.5, 0.3, 0.0, 0.7, 1.0, 1.0, 0.5], "glow_radius": 8.0})
	if instance == null:
		return
	instance.root.size = Vector2(500, 140)
	var path := instance.content_root as UIComponentPath
	path._rebuild_geometry()
	var ribbon := path.get_node("Ribbon") as MeshInstance2D
	assert_not_null(ribbon.mesh)
	assert_true(ribbon.material is ShaderMaterial)
	_free_component(instance)


func test_curved_panel_clip_target_is_explicit_slot() -> void:
	var instance := _make(UIBuiltinIds.CURVED_PANEL, {"clip_enabled": true, "border_color": "#A0E0FF"})
	if instance == null:
		return
	assert_not_null(instance.get_slot("content"))
	assert_not_null(instance.get_slot("overlay"))
	assert_ne(instance.get_slot("content"), instance.get_slot("overlay"))
	var mask := instance.content_root.get_node("Mask") as UICurvedPanelMask
	assert_eq(mask.clip_children, CanvasItem.CLIP_CHILDREN_ONLY)
	_free_component(instance)


func test_gradient_separator_native_and_shader_modes() -> void:
	var native := _make(UIBuiltinIds.GRADIENT_SEPARATOR, {"glow": false, "thickness": 4.0})
	var glow := _make(UIBuiltinIds.GRADIENT_SEPARATOR, {"glow": true})
	if native != null:
		assert_null(native.content_root.material)
		_free_component(native)
	if glow != null:
		assert_true(glow.content_root.material is ShaderMaterial)
		_free_component(glow)


func test_gradient_separator_peak_can_move_at_runtime() -> void:
	var instance := _make(UIBuiltinIds.GRADIENT_SEPARATOR, {"glow": false, "peak_position": 0.72})
	if instance == null:
		return
	var separator := instance.content_root as UIComponentGradientSeparator
	assert_eq(separator._gradient.get_point_count(), 3)
	assert_almost_eq(separator._gradient.get_offset(1), 0.72, 0.0001)
	assert_true(instance.update({"peak_position": 0.28}))
	assert_almost_eq(separator._gradient.get_offset(1), 0.28, 0.0001)
	_free_component(instance)


func test_private_graphic_resources_cannot_be_referenced_by_mod() -> void:
	# The builtin graphics are public, but private definitions are only visible to trusted consumers.
	var separate := UIParticleDefinition.new()
	separate.id = "core:private-fog"
	separate.properties = {"amount": 3}
	# A new registry can register private resources; the normal registry was finalized.
	var registry := UIParticleRegistry.new()
	assert_true(registry.register_particles(separate))
	assert_null(registry.get_particles("core:private-fog", false))
	assert_not_null(registry.get_particles("core:private-fog", true))


func test_particle_registry_rejects_bad_parameter_types() -> void:
	var registry := UIParticleRegistry.new()
	var invalid := UIParticleDefinition.new()
	invalid.id = "core:broken-smoke"
	invalid.properties = {"amount": "many", "one_shot": "sometimes"}
	assert_false(registry.register_particles(invalid))
	assert_true(not registry.errors.is_empty())
