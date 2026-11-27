@tool
class_name UIGradientFactory extends RefCounted

# Converte uma declaração CSS/Lua (ou um recurso nativo do consumidor)
# em GradientTexture2D. A validação não modifica o descriptor recebido.
const MAX_STOPS := 64
const MAX_DIMENSION := 2048
const MAX_PIXELS := 1048576
const FILLS := {
	"linear": GradientTexture2D.FILL_LINEAR,
	"radial": GradientTexture2D.FILL_RADIAL,
	"square": GradientTexture2D.FILL_SQUARE
}
const REPEATS := {
	"none": GradientTexture2D.REPEAT_NONE,
	"repeat": GradientTexture2D.REPEAT,
	"mirror": GradientTexture2D.REPEAT_MIRROR
}
const INTERPOLATIONS := {
	"linear": Gradient.GRADIENT_INTERPOLATE_LINEAR,
	"constant": Gradient.GRADIENT_INTERPOLATE_CONSTANT,
	"cubic": Gradient.GRADIENT_INTERPOLATE_CUBIC
}
const COLOR_SPACES := {
	"srgb": Gradient.GRADIENT_COLOR_SPACE_SRGB,
	"linear_srgb": Gradient.GRADIENT_COLOR_SPACE_LINEAR_SRGB,
	"oklab": Gradient.GRADIENT_COLOR_SPACE_OKLAB
}
const DIRECTIONS := {
	"horizontal": [Vector2(0, 0.5), Vector2(1, 0.5)],
	"horizontal_reverse": [Vector2(1, 0.5), Vector2(0, 0.5)],
	"vertical": [Vector2(0.5, 0), Vector2(0.5, 1)],
	"vertical_reverse": [Vector2(0.5, 1), Vector2(0.5, 0)],
	"diagonal_down": [Vector2.ZERO, Vector2.ONE],
	"diagonal_up": [Vector2(0, 1), Vector2(1, 0)]
}
const FIELDS := [
	"stops", "colors", "offsets", "fill", "fill_from", "fill_to",
	"direction", "repeat", "width", "height", "use_hdr",
	"interpolation_mode", "interpolation_color_space"
]

var errors: Array[String] = []


func validate(value: Variant) -> bool:
	errors.clear()
	if value is GradientTexture2D:
		return _validate_native(value)
	if value is Gradient:
		return (value as Gradient).get_point_count() >= 2 or _fail("Gradient requires at least two points.")
	if not value is Dictionary:
		return _fail("background_gradient must be a map, Gradient, or GradientTexture2D.")
	var descriptor: Dictionary = value
	for key in descriptor:
		if typeof(key) != TYPE_STRING or key not in FIELDS:
			return _fail("Unknown background_gradient property '%s'." % str(key))
	for name in ["fill", "repeat", "interpolation_mode", "interpolation_color_space"]:
		var accepted: Dictionary
		match name:
			"fill": accepted = FILLS
			"repeat": accepted = REPEATS
			"interpolation_mode": accepted = INTERPOLATIONS
			_: accepted = COLOR_SPACES
		if descriptor.has(name) and (typeof(descriptor[name]) != TYPE_STRING or not accepted.has(descriptor[name])):
			return _fail("Invalid background_gradient.%s '%s'." % [name, str(descriptor[name])])
	if descriptor.has("direction") and (typeof(descriptor["direction"]) != TYPE_STRING or not DIRECTIONS.has(descriptor["direction"])):
		return _fail("Invalid background_gradient.direction '%s'." % str(descriptor["direction"]))
	for name in ["fill_from", "fill_to"]:
		if descriptor.has(name) and not _valid_point(descriptor[name]):
			return _fail("background_gradient.%s requires finite x and y (UV coordinates)." % name)
	var width: Variant = descriptor.get("width", 256)
	var height: Variant = descriptor.get("height", 64)
	if not _valid_dimension(width) or not _valid_dimension(height) or int(width) * int(height) > MAX_PIXELS:
		return _fail("background_gradient dimensions must be positive, <= %d each, and <= %d pixels total." % [MAX_DIMENSION, MAX_PIXELS])
	if descriptor.has("use_hdr") and typeof(descriptor["use_hdr"]) != TYPE_BOOL:
		return _fail("background_gradient.use_hdr must be boolean.")
	if descriptor.has("stops") and (descriptor.has("colors") or descriptor.has("offsets")):
		return _fail("Use background_gradient.stops OR colors/offsets, not both.")
	if descriptor.has("stops"):
		return _validate_stops(descriptor["stops"])
	if descriptor.has("colors") or descriptor.has("offsets"):
		if not descriptor.has("colors") or not descriptor.has("offsets"):
			return _fail("background_gradient.colors and offsets must be provided together.")
		var colors: Variant = descriptor["colors"]
		var offsets: Variant = descriptor["offsets"]
		if not colors is Array or not offsets is Array or colors.size() != offsets.size() or colors.size() < 2 or colors.size() > MAX_STOPS:
			return _fail("background_gradient.colors and offsets require 2-%d matching entries." % MAX_STOPS)
		for i in colors.size():
			if _parse_color(colors[i]) == null or not _valid_offset(offsets[i]):
				return _fail("Invalid background_gradient.colors/offsets entry %d." % i)
		return true
	return _fail("background_gradient requires stops, or matching colors and offsets.")


func create(value: Variant) -> GradientTexture2D:
	if not validate(value):
		return null
	if value is GradientTexture2D:
		return (value as GradientTexture2D).duplicate(true) as GradientTexture2D
	var gradient: Gradient
	var descriptor: Dictionary = {}
	if value is Gradient:
		gradient = (value as Gradient).duplicate(true) as Gradient
	else:
		descriptor = value
		gradient = Gradient.new()
		gradient.interpolation_mode = INTERPOLATIONS.get(descriptor.get("interpolation_mode", "linear"))
		gradient.interpolation_color_space = COLOR_SPACES.get(descriptor.get("interpolation_color_space", "srgb"))
		var points: Array[Dictionary] = []
		if descriptor.has("stops"):
			for stop in descriptor["stops"]:
				points.append({"offset": float(stop["offset"]), "color": _parse_color(stop["color"])})
		else:
			for i in descriptor["offsets"].size():
				points.append({"offset": float(descriptor["offsets"][i]), "color": _parse_color(descriptor["colors"][i])})
		points.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return a["offset"] < b["offset"]
		)
		var offsets := PackedFloat32Array()
		var colors := PackedColorArray()
		for point in points:
			offsets.append(point["offset"])
			colors.append(point["color"])
		gradient.offsets = offsets
		gradient.colors = colors
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = int(descriptor.get("width", 256))
	texture.height = int(descriptor.get("height", 64))
	texture.fill = FILLS.get(descriptor.get("fill", "linear"))
	texture.repeat = REPEATS.get(descriptor.get("repeat", "none"))
	texture.use_hdr = descriptor.get("use_hdr", false)
	var default_direction := "horizontal"
	if not descriptor.has("direction") and descriptor.get("fill", "linear") in ["radial", "square"]:
		default_direction = "radial_center"
	var direction: Array = [Vector2(0.5, 0.5), Vector2(1.0, 0.5)] if default_direction == "radial_center" else DIRECTIONS.get(descriptor.get("direction", "horizontal"))
	texture.fill_from = _point(descriptor.get("fill_from", direction[0]))
	texture.fill_to = _point(descriptor.get("fill_to", direction[1]))
	return texture


func _validate_native(texture: GradientTexture2D) -> bool:
	if texture.gradient == null or texture.gradient.get_point_count() < 2:
		return _fail("GradientTexture2D requires a Gradient with at least two points.")
	if not _valid_dimension(texture.width) or not _valid_dimension(texture.height) or texture.width * texture.height > MAX_PIXELS:
		return _fail("GradientTexture2D dimensions exceed UI safety limits.")
	return true


func _validate_stops(value: Variant) -> bool:
	if not value is Array or value.size() < 2 or value.size() > MAX_STOPS:
		return _fail("background_gradient.stops must contain 2-%d points." % MAX_STOPS)
	for i in value.size():
		var stop: Variant = value[i]
		if not stop is Dictionary or stop.size() != 2 or not stop.has("offset") or not stop.has("color"):
			return _fail("background_gradient.stops[%d] needs offset and color." % i)
		if not _valid_offset(stop["offset"]) or _parse_color(stop["color"]) == null:
			return _fail("Invalid background_gradient.stops[%d] offset or color." % i)
	return true


func _valid_dimension(value: Variant) -> bool:
	return typeof(value) == TYPE_INT and value > 0 and value <= MAX_DIMENSION


func _valid_offset(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value)) and value >= 0.0 and value <= 1.0


func _valid_point(value: Variant) -> bool:
	if value is Vector2:
		return is_finite(value.x) and is_finite(value.y)
	if not value is Dictionary or value.size() != 2 or not value.has("x") or not value.has("y"):
		return false
	return typeof(value["x"]) in [TYPE_INT, TYPE_FLOAT] and typeof(value["y"]) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value["x"])) and is_finite(float(value["y"]))


func _point(value: Variant) -> Vector2:
	if value is Vector2:
		return value
	return Vector2(float(value["x"]), float(value["y"]))


func _parse_color(value: Variant) -> Variant:
	if value is Color:
		return value
	if typeof(value) != TYPE_STRING:
		return null
	if Color.html_is_valid(value):
		return Color.html(value)
	var sentinel := Color(-1, -1, -1, -1)
	var color := Color.from_string(value, sentinel)
	return null if color == sentinel else color


func _fail(message: String) -> bool:
	errors.append(message)
	return false
