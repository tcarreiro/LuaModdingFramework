class_name UIParticleDefinition extends RefCounted

const KNOWN_PROPERTIES := [
	"preset", "texture", "emitting", "one_shot", "amount", "lifetime", "speed_scale",
	"explosiveness", "randomness", "preprocess", "fixed_fps", "local_coords",
	"direction", "spread", "initial_velocity_min", "initial_velocity_max",
	"gravity_x", "gravity_y", "damping_min", "damping_max", "scale_min",
	"scale_max", "angular_velocity_min", "angular_velocity_max", "color",
	"emission_shape", "emission_rect", "emission_width", "emission_height", "emission_radius", "color_ramp", "position_x",
	"position_y", "position_relative", "visibility_rect", "draw_order"
]

const INTEGER_PROPERTIES := ["amount", "fixed_fps"]
const BOOLEAN_PROPERTIES := ["emitting", "one_shot", "local_coords", "position_relative"]
const STRING_PROPERTIES := ["preset", "texture", "color", "emission_shape", "draw_order"]
const ARRAY_PROPERTIES := ["color_ramp"]


static func validate_properties(props: Dictionary, errors: Array[String]) -> bool:
	for name in props:
		if not KNOWN_PROPERTIES.has(name):
			errors.append("Unknown particle property '%s'." % name)
			return false
		var value: Variant = props[name]
		if name in INTEGER_PROPERTIES:
			if typeof(value) != TYPE_INT:
				errors.append("Particle property '%s' must be an integer." % name)
				return false
		elif name in BOOLEAN_PROPERTIES:
			if typeof(value) != TYPE_BOOL:
				errors.append("Particle property '%s' must be a boolean." % name)
				return false
		elif name in STRING_PROPERTIES:
			if typeof(value) != TYPE_STRING:
				errors.append("Particle property '%s' must be a string." % name)
				return false
		elif name in ARRAY_PROPERTIES:
			if not value is Array:
				errors.append("Particle property '%s' must be an array." % name)
				return false
			if name == "color_ramp":
				if value.size() < 4 or value.size() % 2 != 0:
					errors.append("Particle color_ramp must contain at least two [position, color] pairs.")
					return false
				for i in range(0, value.size(), 2):
					if typeof(value[i]) not in [TYPE_INT, TYPE_FLOAT] or typeof(value[i + 1]) != TYPE_STRING:
						errors.append("Particle color_ramp requires numeric positions and color strings.")
						return false
		else:
			if typeof(value) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(value)):
				errors.append("Particle property '%s' must be a finite number." % name)
				return false
	if props.has("amount") and int(props["amount"]) < 1:
		errors.append("Particle amount must be >= 1.")
		return false
	if props.has("lifetime") and float(props["lifetime"]) <= 0.0:
		errors.append("Particle lifetime must be > 0.")
		return false
	if props.has("emission_shape") and not props["emission_shape"] in ["point", "rect", "sphere"]:
		errors.append("Particle emission_shape must be point, rect or sphere.")
		return false
	if props.has("draw_order") and not props["draw_order"] in ["index", "lifetime"]:
		errors.append("Particle draw_order must be index or lifetime.")
		return false
	return true


var id: String = ""
var owner_mod_id: String = ""
var exposed_to_mods: bool = false
var properties: Dictionary = {}


func copy() -> UIParticleDefinition:
	var result := UIParticleDefinition.new()
	result.id = id
	result.owner_mod_id = owner_mod_id
	result.exposed_to_mods = exposed_to_mods
	result.properties = properties.duplicate(true)
	return result
