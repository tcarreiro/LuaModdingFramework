@tool
class_name UIStyleDimensions extends RefCounted

# Dimensions are measured in UI units or relative to the immediate layout parent.
const SINGLE_KEYS := ["width", "height", "min_width", "min_height", "max_width", "max_height"]


static func valid_dimension(value: Variant) -> bool:
	if typeof(value) in [TYPE_INT, TYPE_FLOAT]:
		return is_finite(float(value)) and float(value) >= 0.0
	if typeof(value) != TYPE_STRING:
		return false
	var text := (value as String).strip_edges()
	if not text.ends_with("%"):
		return false
	var number := text.substr(0, text.length() - 1).strip_edges()
	return not number.is_empty() and number.is_valid_float() and is_finite(float(number)) and float(number) >= 0.0


static func valid_vector(value: Variant) -> bool:
	if value is Vector2:
		return is_finite(value.x) and is_finite(value.y) and value.x >= 0.0 and value.y >= 0.0
	if not value is Dictionary:
		return false
	return value.size() == 2 and value.has("x") and value.has("y") \
		and valid_dimension(value["x"]) and valid_dimension(value["y"])


static func resolve(value: Variant, reference: float) -> float:
	if typeof(value) == TYPE_STRING:
		var number := (value as String).strip_edges().trim_suffix("%").strip_edges()
		return maxf(0.0, reference * float(number) / 100.0)
	return maxf(0.0, float(value))


static func axis_value(layout: Dictionary, dimension: String, axis: String) -> Variant:
	var key := ("" if dimension == "preferred" else dimension + "_") + ("width" if axis == "x" else "height")
	if layout.has(key):
		return layout[key]
	var vector_key := "min_size" if dimension == "min" else "size" if dimension == "preferred" else ""
	if vector_key.is_empty() or not layout.has(vector_key):
		return null
	var pair: Variant = layout[vector_key]
	if pair is Vector2:
		return pair.x if axis == "x" else pair.y
	if pair is Dictionary:
		return pair.get(axis)
	return null


static func needs_container(layout: Dictionary) -> bool:
	if layout.has("size"):
		return true
	for key in SINGLE_KEYS:
		if layout.has(key):
			return true
	if layout.has("min_size") and layout["min_size"] is Dictionary:
		return true
	return false
