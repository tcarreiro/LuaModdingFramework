class_name UIInteractionSurface extends Node

# A lightweight input adapter for any UI component, regardless of its premade.
# It observes the native Control hierarchy without changing how child controls
# receive their own mouse/keyboard events.
var target: Control
var instance: UIComponentInstance
var interactive := false
var transition: UIStyleTransition

var _armed := false
var _press_position := Vector2.ZERO
var _mouse_down_within := false
var _hover_within := false
var _focus_within := false
var _pressed_within := false
var _saved_mouse_filter := -1
var _saved_focus_mode := -1


func setup(component: UIComponentInstance, enabled: bool) -> void:
	instance = component
	target = component.content_root
	transition = component.transition
	set_interactive(enabled)


func set_interactive(enabled: bool) -> void:
	interactive = enabled
	set_process_input(enabled or _has_within_styles())
	if target == null:
		return
	if enabled:
		target.set_meta(&"ui_interactive", true)
		if target.mouse_filter == Control.MOUSE_FILTER_IGNORE:
			if _saved_mouse_filter < 0:
				_saved_mouse_filter = target.mouse_filter
			target.mouse_filter = Control.MOUSE_FILTER_PASS
		if target.focus_mode == Control.FOCUS_NONE:
			if _saved_focus_mode < 0:
				_saved_focus_mode = target.focus_mode
			target.focus_mode = Control.FOCUS_ALL
	else:
		target.remove_meta(&"ui_interactive")
		_armed = false
		if _saved_mouse_filter >= 0:
			if target.mouse_filter == Control.MOUSE_FILTER_PASS:
				target.mouse_filter = _saved_mouse_filter
			_saved_mouse_filter = -1
		if _saved_focus_mode >= 0:
			if target.focus_mode == Control.FOCUS_ALL:
				target.focus_mode = _saved_focus_mode
			_saved_focus_mode = -1


func _ready() -> void:
	set_process(_has_within_styles())
	set_process_input(interactive or _has_within_styles())


func _has_within_styles() -> bool:
	if transition == null:
		return false
	for name in ["hover_within", "pressed_within", "focus_within"]:
		if transition.style.states.has(name):
			return true
	return false


func _process(_delta: float) -> void:
	_update_within_state()


func _update_within_state() -> void:
	if not _has_within_styles() or target == null or not is_instance_valid(target) or not target.is_inside_tree():
		return
	var hover := _is_within(get_viewport().gui_get_hovered_control())
	var focus := _is_within(get_viewport().gui_get_focus_owner())
	var pressed := _mouse_down_within and hover
	if hover == _hover_within and focus == _focus_within and pressed == _pressed_within:
		return
	_hover_within = hover
	_focus_within = focus
	_pressed_within = pressed
	if transition != null:
		transition.set_within_states(hover, pressed, focus)


func _input(event: InputEvent) -> void:
	if target == null or not is_instance_valid(target) or not target.is_inside_tree():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var hovered := get_viewport().gui_get_hovered_control()
			_mouse_down_within = _is_within(hovered)
			_armed = interactive and _mouse_down_within and not _has_interactive_descendant(hovered)
			_press_position = target.get_global_mouse_position()
			_update_within_state()
		else:
			var hovered := get_viewport().gui_get_hovered_control()
			var should_activate := _armed and _is_within(hovered) and not _has_interactive_descendant(hovered) \
				and not get_viewport().gui_is_dragging()
			_mouse_down_within = false
			_armed = false
			_update_within_state()
			if should_activate:
				_emit_activated()
	elif event is InputEventMouseMotion and _armed:
		if target.get_global_mouse_position().distance_to(_press_position) > 8.0:
			_armed = false
	elif interactive and event.is_action_pressed("ui_accept") and not event.is_echo() and target.has_focus():
		_emit_activated()


func _is_within(other: Control) -> bool:
	return other != null and (other == target or target.is_ancestor_of(other))


func _has_interactive_descendant(other: Control) -> bool:
	var cursor := other
	while cursor != null and cursor != target:
		if cursor is BaseButton or cursor is LineEdit or cursor is TextEdit \
				or cursor is Slider or cursor is ScrollBar or cursor is Tree \
				or cursor is ItemList or cursor.has_meta(&"ui_interactive"):
			return true
		cursor = cursor.get_parent() as Control
	return false


func _emit_activated() -> void:
	if instance != null:
		instance.emit_event(UIKeys.EVENT_ACTIVATED)
