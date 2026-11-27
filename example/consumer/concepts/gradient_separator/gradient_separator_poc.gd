extends Control

## Concept only: native GradientTexture2D versus a ShaderMaterial glow overlay.
## This scene does not register premades or modify LuaModdingFramework APIs.

const GLOW_SHADER := preload("res://example/consumer/concepts/gradient_separator/gradient_separator_glow.gdshader")
const CANVAS := Color("#111A2B")
const PANEL := Color("#1B2940")
const PANEL_ALT := Color("#22334D")
const GOLD := Color("#EEC78A")
const MUTED := Color("#93A7C3")
const WHITE := Color("#F2F6FF")

var _accent := Color("#73D7FF")
var _thickness := 3.0
var _falloff := 1.7
var _glow := 11.0
var _pulse := true

var _native_line: TextureRect
var _native_line_secondary: TextureRect
var _vertical_line: TextureRect
var _effect_line: ColorRect
var _button_effect: ColorRect
var _effect_material: ShaderMaterial
var _button_material: ShaderMaterial
var _values: Dictionary = {}


func _ready() -> void:
	_build_ui()
	_refresh()


func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = CANVAS
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var outer := MarginContainer.new()
	outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer.add_theme_constant_override(&"margin_left", 38)
	outer.add_theme_constant_override(&"margin_right", 38)
	outer.add_theme_constant_override(&"margin_top", 26)
	outer.add_theme_constant_override(&"margin_bottom", 38)
	scroll.add_child(outer)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override(&"separation", 20)
	outer.add_child(body)

	var marker := _label("LABORATÓRIO VISUAL  /  CONCEITO 02", 12, GOLD)
	body.add_child(marker)
	body.add_child(_label("Gradient Separator", 35, WHITE))
	body.add_child(_label("Uma linha que nasce no centro e desaparece suavemente nas extremidades.", 16, MUTED))

	var hero := _panel(PANEL)
	body.add_child(hero)
	var hero_column := _card_content(hero, 24)
	hero_column.add_child(_label("01   GRADIENTE NATIVO", 13, GOLD))
	hero_column.add_child(_label("Sem shader: GradientTexture2D + alpha nos color stops", 15, MUTED))
	var hero_spacer := Control.new()
	hero_spacer.custom_minimum_size.y = 16
	hero_column.add_child(hero_spacer)
	_native_line = _native_texture(false)
	hero_column.add_child(_native_line)
	var subtitle := _label("A luz se concentra no meio — as duas pontas desaparecem no fundo.", 13, MUTED)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_column.add_child(subtitle)

	var glow_panel := _panel(PANEL)
	body.add_child(glow_panel)
	var glow_column := _card_content(glow_panel, 24)
	glow_column.add_child(_label("02   GRADIENTE COM HALO", 13, GOLD))
	glow_column.add_child(_label("Mesmo desenho, mas com brilho difuso e pulso opcional no ShaderMaterial", 15, MUTED))
	_effect_line = _shader_line()
	glow_column.add_child(_effect_line)

	var composed := _panel(PANEL)
	body.add_child(composed)
	var composed_column := _card_content(composed, 24)
	composed_column.add_child(_label("03   APLICADO A UMA INTERFACE", 13, GOLD))
	var component_row := HBoxContainer.new()
	component_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	component_row.add_theme_constant_override(&"separation", 30)
	composed_column.add_child(component_row)

	var button_panel := VBoxContainer.new()
	button_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button_panel.add_theme_constant_override(&"separation", 10)
	component_row.add_child(button_panel)
	var top_text := _label("ESCOLHA O DESTINO", 12, MUTED)
	top_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button_panel.add_child(top_text)
	_native_line_secondary = _native_texture(false)
	button_panel.add_child(_native_line_secondary)
	var button_row := HBoxContainer.new()
	button_row.alignment = BoxContainer.ALIGNMENT_CENTER
	button_panel.add_child(button_row)
	var play := Button.new()
	play.text = "INICIAR EXPEDIÇÃO"
	play.custom_minimum_size = Vector2(270, 54)
	play.add_theme_font_size_override(&"font_size", 17)
	play.add_theme_color_override(&"font_color", WHITE)
	play.add_theme_color_override(&"font_hover_color", WHITE)
	play.add_theme_stylebox_override(&"normal", _stylebox(PANEL_ALT, 11, Color("#51758F"), 1))
	play.add_theme_stylebox_override(&"hover", _stylebox(Color("#2D4564"), 11, _accent, 1))
	play.add_theme_stylebox_override(&"pressed", _stylebox(Color("#18263C"), 11, _accent, 1))
	button_row.add_child(play)
	_button_effect = _shader_line()
	button_panel.add_child(_button_effect)

	var vertical_box := VBoxContainer.new()
	vertical_box.custom_minimum_size.x = 105
	vertical_box.add_theme_constant_override(&"separation", 9)
	component_row.add_child(vertical_box)
	var vertical_title := _label("VERTICAL", 11, MUTED)
	vertical_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_box.add_child(vertical_title)
	var vertical_center := HBoxContainer.new()
	vertical_center.alignment = BoxContainer.ALIGNMENT_CENTER
	vertical_box.add_child(vertical_center)
	_vertical_line = _native_texture(true)
	vertical_center.add_child(_vertical_line)

	var controls := _panel(Color("#18243A"))
	body.add_child(controls)
	var control_column := _card_content(controls, 20)
	control_column.add_child(_label("CONTROLES EM TEMPO REAL", 13, GOLD))
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", 13)
	control_column.add_child(rows)
	_add_color_control(rows)
	_add_slider(rows, "Espessura", 1.0, 12.0, _thickness, 1.0, "thickness")
	_add_slider(rows, "Queda do gradiente", 0.35, 4.0, _falloff, 0.05, "falloff")
	_add_slider(rows, "Raio do halo", 1.0, 28.0, _glow, 1.0, "glow")
	var pulse_toggle := CheckBox.new()
	pulse_toggle.text = "Animar pulsação do brilho"
	pulse_toggle.button_pressed = _pulse
	pulse_toggle.add_theme_color_override(&"font_color", WHITE)
	pulse_toggle.toggled.connect(_on_pulse_changed)
	rows.add_child(pulse_toggle)
	var hint := _label("A primeira e a terceira linhas usam somente GradientTexture2D. O halo exige shader.", 12, MUTED)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	control_column.add_child(hint)


func _panel(fill: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override(&"panel", _stylebox(fill, 15, Color("#314561"), 1))
	return panel


func _card_content(parent: PanelContainer, gap: int) -> VBoxContainer:
	var margin := MarginContainer.new()
	for side in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 22)
	parent.add_child(margin)
	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override(&"separation", gap)
	margin.add_child(layout)
	return layout


func _stylebox(fill: Color, radius: int, stroke: Color, border: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.border_color = stroke
	style.set_border_width_all(border)
	style.set_content_margin_all(14.0)
	return style


func _label(value: String, font_size: int, font_color: Color) -> Label:
	var text := Label.new()
	text.text = value
	text.add_theme_font_size_override(&"font_size", font_size)
	text.add_theme_color_override(&"font_color", font_color)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return text


func _native_texture(vertical: bool) -> TextureRect:
	var rect := TextureRect.new()
	rect.name = "NativeGradientVertical" if vertical else "NativeGradientHorizontal"
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if vertical:
		rect.custom_minimum_size = Vector2(_thickness, 156)
	else:
		rect.custom_minimum_size = Vector2(0, _thickness)
		rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return rect


func _shader_line() -> ColorRect:
	var rect := ColorRect.new()
	rect.color = Color.WHITE
	rect.custom_minimum_size = Vector2(0, 48)
	rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _mat := ShaderMaterial.new()
	_mat.shader = GLOW_SHADER
	rect.material = _mat
	if _effect_material == null:
		_effect_material = _mat
	else:
		_button_material = _mat
	rect.resized.connect(_sync_rect_sizes)
	return rect


func _add_color_control(layout: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	layout.add_child(row)
	var tag := _label("Cor principal", 15, WHITE)
	row.add_child(tag)
	var picker := ColorPickerButton.new()
	picker.custom_minimum_size = Vector2(94, 32)
	picker.color = _accent
	picker.color_changed.connect(_on_color_changed)
	row.add_child(picker)
	for pair in [["Ciano", Color("#73D7FF")], ["Dourado", Color("#EEC78A")], ["Violeta", Color("#BE9AFF")]]:
		var preset := Button.new()
		preset.text = pair[0]
		preset.add_theme_font_size_override(&"font_size", 13)
		preset.pressed.connect(_apply_preset.bind(pair[1], picker))
		row.add_child(preset)


func _add_slider(layout: VBoxContainer, title: String, min_value: float, max_value: float, initial: float, tick: float, key: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	layout.add_child(row)
	var caption := _label(title, 15, WHITE)
	caption.custom_minimum_size.x = 195
	row.add_child(caption)
	var slider := HSlider.new()
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = tick
	slider.value = initial
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.x = 125
	slider.value_changed.connect(_on_slider_changed.bind(key))
	row.add_child(slider)
	var output := _label("", 13, MUTED)
	output.custom_minimum_size.x = 58
	output.size_flags_horizontal = Control.SIZE_SHRINK_END
	row.add_child(output)
	_values[key] = output


func _apply_preset(color: Color, picker: ColorPickerButton) -> void:
	picker.color = color
	_on_color_changed(color)


func _on_color_changed(color: Color) -> void:
	_accent = color
	_refresh()


func _on_slider_changed(value: float, key: String) -> void:
	match key:
		"thickness":
			_thickness = value
		"falloff":
			_falloff = value
		"glow":
			_glow = value
	_refresh()


func _on_pulse_changed(enabled: bool) -> void:
	_pulse = enabled
	_refresh()


func _make_gradient(vertical: bool) -> GradientTexture2D:
	var gradient := Gradient.new()
	var color_zero := Color(_accent.r, _accent.g, _accent.b, 0.0)
	var color_medium := Color(_accent.r, _accent.g, _accent.b, 0.35)
	var color_full := Color(_accent.r, _accent.g, _accent.b, 1.0)
	var reach := clampf(0.28 / sqrt(_falloff), 0.07, 0.44)
	gradient.set_color(0, color_zero)
	gradient.set_color(1, color_zero)
	gradient.add_point(0.5 - reach, color_medium)
	gradient.add_point(0.5, color_full)
	gradient.add_point(0.5 + reach, color_medium)

	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 1024 if not vertical else 8
	texture.height = 8 if not vertical else 512
	texture.fill_from = Vector2(0.5, 0.0) if vertical else Vector2(0.0, 0.5)
	texture.fill_to = Vector2(0.5, 1.0) if vertical else Vector2(1.0, 0.5)
	return texture


func _refresh() -> void:
	if _native_line != null:
		_native_line.texture = _make_gradient(false)
		_native_line.custom_minimum_size.y = _thickness
	if _native_line_secondary != null:
		_native_line_secondary.texture = _make_gradient(false)
		_native_line_secondary.custom_minimum_size.y = _thickness
	if _vertical_line != null:
		_vertical_line.texture = _make_gradient(true)
		_vertical_line.custom_minimum_size.x = _thickness

	for _mat in [_effect_material, _button_material]:
		if _mat == null:
			continue
		_mat.set_shader_parameter("glow_color", _accent)
		_mat.set_shader_parameter("line_thickness", _thickness)
		_mat.set_shader_parameter("glow_radius", _glow)
		_mat.set_shader_parameter("edge_falloff", _falloff)
		_mat.set_shader_parameter("pulsing", _pulse)
	_sync_rect_sizes()
	for key in _values:
		var output := _values[key] as Label
		match key:
			"thickness":
				output.text = "%.0f px" % _thickness
			"falloff":
				output.text = "%.2f" % _falloff
			"glow":
				output.text = "%.0f px" % _glow


func _sync_rect_sizes() -> void:
	if _effect_line != null and _effect_material != null:
		_effect_material.set_shader_parameter("rect_size", _effect_line.size)
	if _button_effect != null and _button_material != null:
		_button_material.set_shader_parameter("rect_size", _button_effect.size)
