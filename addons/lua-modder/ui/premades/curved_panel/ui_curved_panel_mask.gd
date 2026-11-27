class_name UICurvedPanelMask extends Control

var points := PackedVector2Array()
var clip_side := UIKeys.VAL_RIGHT
var enabled := true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_children = CanvasItem.CLIP_CHILDREN_ONLY if enabled else CanvasItem.CLIP_CHILDREN_DISABLED


func configure(new_points: PackedVector2Array, new_side: String, new_enabled: bool) -> void:
	points = new_points
	clip_side = new_side
	enabled = new_enabled
	clip_children = CanvasItem.CLIP_CHILDREN_ONLY if enabled else CanvasItem.CLIP_CHILDREN_DISABLED
	queue_redraw()


func _draw() -> void:
	if not enabled:
		return
	if points.size() < 2:
		draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)
		return
	var polygon := PackedVector2Array()
	for point in points:
		polygon.append(point)
	if clip_side == UIKeys.VAL_LEFT:
		polygon.append(Vector2(0.0, size.y))
		polygon.append(Vector2.ZERO)
	else:
		polygon.append(Vector2(size.x, size.y))
		polygon.append(Vector2(size.x, 0.0))
	draw_colored_polygon(polygon, Color.WHITE)
