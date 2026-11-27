@tool
class_name UIRelativeSizeContainer extends Container

# Only inserted for explicit/relative dimensions. Existing plain numeric
# min_size styles retain their original Control.custom_minimum_size behavior.
var dimensions: Dictionary = {}
var _layout_parent: Control
var _preferred := Vector2(-1.0, -1.0)
var _minimum := Vector2.ZERO
var _maximum := Vector2(INF, INF)
var _refresh_pending := false


func configure(layout: Dictionary) -> void:
	dimensions = layout.duplicate(true)


func _enter_tree() -> void:
	_layout_parent = get_parent() as Control
	if _layout_parent != null and not _layout_parent.resized.is_connected(_schedule_refresh):
		_layout_parent.resized.connect(_schedule_refresh)
	call_deferred("_refresh")


func _exit_tree() -> void:
	if is_instance_valid(_layout_parent) and _layout_parent.resized.is_connected(_schedule_refresh):
		_layout_parent.resized.disconnect(_schedule_refresh)
	_layout_parent = null


func _schedule_refresh() -> void:
	if not _refresh_pending:
		_refresh_pending = true
		call_deferred("_refresh")


func _refresh() -> void:
	_refresh_pending = false
	if not is_inside_tree() or not is_instance_valid(_layout_parent):
		return
	var reference := _layout_parent.size
	_preferred = Vector2(-1.0, -1.0)
	_minimum = Vector2.ZERO
	_maximum = Vector2(INF, INF)
	for i in range(2):
		var axis := "x" if i == 0 else "y"
		var extent: float = reference[i]
		var desired: Variant = UIStyleDimensions.axis_value(dimensions, "preferred", axis)
		var minimum: Variant = UIStyleDimensions.axis_value(dimensions, "min", axis)
		var maximum: Variant = UIStyleDimensions.axis_value(dimensions, "max", axis)
		if desired != null:
			_preferred[i] = UIStyleDimensions.resolve(desired, extent)
		if minimum != null:
			_minimum[i] = UIStyleDimensions.resolve(minimum, extent)
		if maximum != null:
			_maximum[i] = UIStyleDimensions.resolve(maximum, extent)
	minimum_size_changed.emit()
	if not _layout_parent is Container:
		# A plain Control does not perform container layout for its children.
		# Give the relative wrapper a real rect, rather than a non-zero minimum
		# size on a Control that stays at (0, 0).
		var target := _get_minimum_size()
		for i in range(2):
			var flag: int = size_flags_horizontal if i == 0 else size_flags_vertical
			if _preferred[i] < 0.0 and (flag & Control.SIZE_EXPAND) != 0:
				target[i] = maxf(target[i], reference[i])
		size = target
	queue_sort()


func _child() -> Control:
	for node in get_children():
		if node is Control:
			return node as Control
	return null


func _get_minimum_size() -> Vector2:
	var child := _child()
	var natural := child.get_combined_minimum_size() if child != null else Vector2.ZERO
	var result := natural
	for i in range(2):
		var target := _preferred[i] if _preferred[i] >= 0.0 else _minimum[i]
		target = maxf(_minimum[i], minf(target, _maximum[i]))
		result[i] = maxf(natural[i], target)
	return result


func _notification(what: int) -> void:
	if what != NOTIFICATION_SORT_CHILDREN:
		return
	var child := _child()
	if child == null:
		return
	var natural := child.get_combined_minimum_size()
	var target := size
	for i in range(2):
		if _preferred[i] >= 0.0:
			target[i] = _preferred[i]
		target[i] = maxf(natural[i], maxf(_minimum[i], target[i]))
		target[i] = maxf(natural[i], minf(target[i], _maximum[i]))
	var position := Vector2.ZERO
	# Explicit width/height do not force the child to fill a stretched wrapper.
	# Position within its allocated layout area using the same self-alignment
	# vocabulary as Stack, without changing the parent's layout algorithm.
	for i in range(2):
		var key := "justify_self" if i == 0 else "align_self"
		var alignment: String = dimensions.get(key, "start")
		if alignment == "center":
			position[i] = (size[i] - target[i]) / 2.0
		elif alignment == "end":
			position[i] = size[i] - target[i]
	fit_child_in_rect(child, Rect2(position, target))
