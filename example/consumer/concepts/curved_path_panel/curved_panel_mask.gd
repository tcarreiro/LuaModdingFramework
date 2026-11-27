extends Control

## Draws an opaque polygon following the left-hand Curve2D.
## CLIP_CHILDREN_ONLY uses this polygon's alpha as a real mask for descendants.

var _path_points := PackedVector2Array()
var _mask_enabled := true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_children = CanvasItem.CLIP_CHILDREN_ONLY


func set_path_points(points: PackedVector2Array) -> void:
	_path_points = points
	queue_redraw()


func set_mask_enabled(enabled: bool) -> void:
	_mask_enabled = enabled
	clip_children = CanvasItem.CLIP_CHILDREN_ONLY if enabled else CanvasItem.CLIP_CHILDREN_DISABLED
	queue_redraw()


func _draw() -> void:
	if not _mask_enabled or _path_points.size() < 2:
		return

	var polygon := PackedVector2Array()
	for point in _path_points:
		polygon.append(point)
	polygon.append(Vector2(size.x, size.y))
	polygon.append(Vector2(size.x, 0.0))
	draw_colored_polygon(polygon, Color.WHITE)
