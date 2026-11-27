class_name UIBuiltinGraphics extends RefCounted

const SHADER_FILES := {
	"ui:path-glow": "res://addons/lua-modder/ui/shaders/path_glow.gdshader",
	"ui:sdf-border": "res://addons/lua-modder/ui/shaders/sdf_border.gdshader",
	"ui:gradient-glow": "res://addons/lua-modder/ui/shaders/gradient_glow.gdshader",
	"ui:panel-gradient": "res://addons/lua-modder/ui/shaders/panel_gradient.gdshader"
}


static func install(components: UIComponentRegistry, styles: UIStyleRegistry, assets: ModAssetRegistry) -> bool:
	if components.particle_registry == null:
		components.particle_registry = UIParticleRegistry.new()
	if components.shader_registry == null:
		components.shader_registry = UIShaderRegistry.new()
	if components.material_registry == null:
		components.material_registry = UIMaterialRegistry.new()
	components.material_registry.shaders = components.shader_registry
	components.material_registry.assets = assets
	styles.material_registry = components.material_registry
	for shader_id in SHADER_FILES:
		if components.shader_registry.get_shader(shader_id, true) != null:
			continue
		components.shader_registry.errors.clear()
		var resource := load(SHADER_FILES[shader_id]) as Shader
		if resource == null:
			push_error("Builtin UI shader cannot be loaded: %s" % SHADER_FILES[shader_id])
			return false
		var definition := UIShaderDefinition.new()
		definition.id = shader_id
		definition.exposed_to_mods = true
		definition.shader = resource
		if not components.shader_registry.register_shader(definition):
			return false
	for shader_id in SHADER_FILES:
		var material_id = shader_id
		if components.material_registry.build(material_id, {}, true) != null:
			continue
		components.material_registry.errors.clear()
		var definition := UIMaterialDefinition.new()
		definition.id = material_id
		definition.shader_id = shader_id
		definition.exposed_to_mods = true
		if not components.material_registry.register_material(definition):
			return false
	if components.particle_registry.get_particles("ui:smoke", true) == null:
		components.particle_registry.errors.clear()
		var smoke := UIParticleDefinition.new()
		smoke.id = "ui:smoke"
		smoke.exposed_to_mods = true
		smoke.properties = {"amount": 54, "lifetime": 2.25, "spread": 28.0, "initial_velocity_min": 12.0, "initial_velocity_max": 35.0, "gravity_y": -15.0, "emission_shape": "rect", "emission_width": 0.8, "emission_height": 0.06, "scale_min": 0.3, "scale_max": 1.1,
			"color_ramp": [0.0, "#FFFFFF00", 0.25, "#FFFFFFDD", 0.65, "#FFFFFF60", 1.0, "#FFFFFF00"]}
		if not components.particle_registry.register_particles(smoke):
			return false
	return true
