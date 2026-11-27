extends Control

## Concept 03: Curve2D -> generated ribbon UVs -> ShaderMaterial.
## Same Curve2D -> polygon alpha mask -> CLIP_CHILDREN_ONLY panel.
## This POC does NOT modify LuaModdingFramework, its registries or premades.

const STROKE_SCRIPT := preload("res://example/consumer/concepts/curved_path_panel/curved_stroke.gd")
const MASK_SCRIPT := preload("res://example/consumer/concepts/curved_path_panel/curved_panel_mask.gd")
const PANEL_SHADER := preload("res://example/consumer/concepts/curved_path_panel/panel_gradient.gdshader")
const HARBOR_TEXTURE := preload("res://example/consumer/concepts/curved_path_panel/assets/harbor.png")

const GOLD := Color("#EFCB8A")
const MUTED := Color("#9CB1CA")
const LIGHT := Color("#F4F2ED")
const NAVY := Color("#101B2C")
const PANEL := Color("#1C2B42")

var _accent := Color("#83DFFF")
var _bend := 82.0
var _thickness := 2.6
var _glow_radius := 15.0
var _intensity := 1.6
var _noise_enabled := true
var _pulse_enabled := true
var _clip_enabled := true
var _flow_speed := 0.22

var _line_stage: Control
var _hero_stage: Control
var _line_stroke
var _hero_stroke
var _hero_panel: Control
var _hero_mask
var _panel_fill: ColorRect
var _hero_content: VBoxContainer
var _hero_banner: ColorRect
var _left_text: VBoxContainer
var _status: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_scene()
	# Initial geometry requires layout to have measured the containers.
	call_deferred("_refresh_all")


func _build_scene() -> void:
	var background := ColorRect.new()
	background.color = Color("#0D1727")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var scroll := ScrollContainer.new()
	scroll.name = "POCScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override(&"margin_left", 50)
	margin.add_theme_constant_override(&"margin_right", 50)
	margin.add_theme_constant_override(&"margin_top", 30)
	margin.add_theme_constant_override(&"margin_bottom", 50)
	scroll.add_child(margin)

	var body := VBoxContainer.new()
	body.custom_minimum_size.x = 980
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override(&"separation", 17)
	margin.add_child(body)

	body.add_child(_label("LABORATÓRIO VISUAL  /  CONCEITO 03", 13, GOLD))
	body.add_child(_label("Curved path + shader + panel mask", 36, LIGHT))
	var summary := _label("A mesma curva Bézier controla o traço luminoso e recorta o conteúdo de um painel de verdade.", 17, MUTED)
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(summary)

	var line_card := _panel(PANEL, 14)
	body.add_child(line_card)
	var line_col := _card_column(line_card, 17)
	line_col.add_child(_label("01  ·  CURVE2D → MALHA COM UV → SHADER", 13, GOLD))
	line_col.add_child(_label("Halo perpendicular à curva, fade nas duas pontas, ruído que percorre U e pulsação temporal.", 15, MUTED))

	_line_stage = Control.new()
	_line_stage.name = "CurvedStrokeStage"
	_line_stage.custom_minimum_size.y = 177
	_line_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_line_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line_col.add_child(_line_stage)
	_line_stroke = STROKE_SCRIPT.new()
	_line_stroke.name = "CurvedSeparatorRibbon"
	_line_stage.add_child(_line_stroke)
	_line_stage.resized.connect(_refresh_curved_line)

	var hero_card := _panel(PANEL, 14)
	body.add_child(hero_card)
	var hero_col := _card_column(hero_card, 16)
	hero_col.add_child(_label("02  ·  HERO-RIGHT COM BORDA BÉZIER E CLIPPING REAL", 13, GOLD))
	hero_col.add_child(_label("O preenchimento e os CONTROLES são filhos de uma máscara CanvasItem; a curva brilhante fica por cima.", 15, MUTED))

	_hero_stage = Control.new()
	_hero_stage.name = "HeroRightStage"
	_hero_stage.custom_minimum_size.y = 490
	_hero_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hero_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_stage.clip_contents = true
	hero_col.add_child(_hero_stage)

	var scenery := TextureRect.new()
	scenery.name = "HarborBackdrop"
	scenery.texture = HARBOR_TEXTURE
	scenery.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scenery.stretch_mode = TextureRect.STRETCH_SCALE
	scenery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_stage.add_child(scenery)
	scenery.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var darkening := ColorRect.new()
	darkening.color = Color(0.025, 0.060, 0.11, 0.15)
	darkening.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_stage.add_child(darkening)
	darkening.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_left_text = VBoxContainer.new()
	_left_text.name = "UnmaskedHeroCaption"
	_left_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_left_text.add_theme_constant_override(&"separation", 10)
	_hero_stage.add_child(_left_text)
	_left_text.add_child(_label("L U M I N A R A", 34, LIGHT))
	_left_text.add_child(_label("AS MARÉS NÃO ESQUECEM", 13, GOLD))
	var tagline := _label("Explore o que restou entre as pontes, as ruínas e a luz do farol.", 17, Color("#CBD9E9"))
	tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_left_text.add_child(tagline)

	_hero_panel = Control.new()
	_hero_panel.name = "HeroRightOverlay"
	_hero_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_stage.add_child(_hero_panel)

	_hero_mask = MASK_SCRIPT.new()
	_hero_mask.name = "CurvedClipMask"
	_hero_panel.add_child(_hero_mask)

	_panel_fill = ColorRect.new()
	_panel_fill.name = "GradientFill_InsideMask"
	_panel_fill.color = Color.WHITE
	_panel_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill_material := ShaderMaterial.new()
	fill_material.shader = PANEL_SHADER
	_panel_fill.material = fill_material
	_hero_mask.add_child(_panel_fill)
	_panel_fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# This horizontal ribbon deliberately extends outside the curved edge;
	# disabling the actual mask reveals its rectangular left portion.
	_hero_banner = ColorRect.new()
	_hero_banner.name = "ChildClippedByCurve"
	_hero_banner.color = Color(0.49, 0.85, 1.0, 0.16)
	_hero_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_mask.add_child(_hero_banner)

	_hero_content = VBoxContainer.new()
	_hero_content.name = "InteractiveChildrenInsideMask"
	_hero_content.add_theme_constant_override(&"separation", 15)
	_hero_mask.add_child(_hero_content)
	_hero_content.add_child(_label("ESCREVA SUA HISTÓRIA", 12, GOLD))
	_hero_content.add_child(_label("Uma nova expedição", 27, LIGHT))
	var description := _label("O limite curvo é uma máscara real. O gradiente, estes textos e os botões estão dentro dela.", 15, MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hero_content.add_child(description)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 12
	_hero_content.add_child(spacer)
	_hero_content.add_child(_menu_button("Jogar", true))
	_hero_content.add_child(_menu_button("Configurações", false))
	_hero_content.add_child(_menu_button("Sair", false))

	_hero_stroke = STROKE_SCRIPT.new()
	_hero_stroke.name = "CurveGlow_SamePathAsMask"
	_hero_panel.add_child(_hero_stroke)
	_hero_stage.resized.connect(_refresh_hero)

	var controls_card := _panel(Color("#162338"), 12)
	body.add_child(controls_card)
	var controls_col := _card_column(controls_card, 15)
	controls_col.add_child(_label("03  ·  CONTROLES EM TEMPO REAL", 13, GOLD))

	var knobs := HBoxContainer.new()
	knobs.add_theme_constant_override(&"separation", 22)
	controls_col.add_child(knobs)
	_add_slider(knobs, "Curvatura", 0.0, 130.0, _bend, 1.0, func(value: float) -> void:
		_bend = value
		_refresh_all()
	)
	_add_slider(knobs, "Espessura", 1.0, 9.0, _thickness, 0.1, func(value: float) -> void:
		_thickness = value
		_refresh_materials()
	)
	_add_slider(knobs, "Raio do halo", 3.0, 34.0, _glow_radius, 0.5, func(value: float) -> void:
		_glow_radius = value
		_refresh_materials()
	)
	_add_slider(knobs, "Intensidade", 0.1, 3.0, _intensity, 0.05, func(value: float) -> void:
		_intensity = value
		_refresh_materials()
	)

	var switches := HBoxContainer.new()
	switches.add_theme_constant_override(&"separation", 30)
	controls_col.add_child(switches)
	_add_toggle(switches, "Noise em movimento", _noise_enabled, func(enabled: bool) -> void:
		_noise_enabled = enabled
		_refresh_materials()
	)
	_add_toggle(switches, "Pulsação", _pulse_enabled, func(enabled: bool) -> void:
		_pulse_enabled = enabled
		_refresh_materials()
	)
	_add_toggle(switches, "Recorte REAL do painel", _clip_enabled, func(enabled: bool) -> void:
		_clip_enabled = enabled
		_hero_mask.set_mask_enabled(_clip_enabled)
	)

	var palette := HBoxContainer.new()
	palette.add_theme_constant_override(&"separation", 15)
	controls_col.add_child(palette)
	palette.add_child(_label("Cor do efeito", 14, MUTED))
	var presets := OptionButton.new()
	presets.add_item("Ciano", 0)
	presets.add_item("Dourado", 1)
	presets.add_item("Violeta", 2)
	presets.custom_minimum_size.x = 175
	presets.item_selected.connect(func(index: int) -> void:
		match index:
			0: _accent = Color("#83DFFF")
			1: _accent = Color("#F3CC82")
			2: _accent = Color("#C79BFF")
		_refresh_materials()
	)
	palette.add_child(presets)

	_status = _label("Experimente alterar a curvatura. A borda e a máscara acompanham o mesmo path.", 14, MUTED)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(_status)


func _make_separator_curve(width: float, height: float) -> Curve2D:
	var bend := _bend
	var curve := Curve2D.new()
	curve.bake_interval = 4.0
	curve.add_point(Vector2(0, height * 0.56), Vector2.ZERO, Vector2(width * 0.17, -bend * 0.45))
	curve.add_point(Vector2(width * 0.41, height * 0.56 - bend * 0.60), Vector2(-width * 0.14, -bend * 0.16), Vector2(width * 0.17, bend * 0.22))
	curve.add_point(Vector2(width * 0.75, height * 0.56 + bend * 0.38), Vector2(-width * 0.12, -bend * 0.06), Vector2(width * 0.12, -bend * 0.23))
	curve.add_point(Vector2(width, height * 0.56), Vector2(-width * 0.14, bend * 0.08), Vector2.ZERO)
	return curve


func _make_panel_edge(width: float, height: float) -> Curve2D:
	var bend := _bend
	var curve := Curve2D.new()
	curve.bake_interval = 3.5
	var start_x := width * 0.23
	curve.add_point(Vector2(start_x, 0.0), Vector2.ZERO, Vector2(-bend * 0.32, height * 0.28))
	curve.add_point(Vector2(start_x - bend * 0.89, height * 0.52), Vector2(-bend * 0.28, -height * 0.23), Vector2(bend * 0.30, height * 0.24))
	curve.add_point(Vector2(start_x + bend * 0.06, height), Vector2(-bend * 0.26, -height * 0.28), Vector2.ZERO)
	return curve


func _refresh_all() -> void:
	_refresh_curved_line()
	_refresh_hero()


func _refresh_curved_line() -> void:
	if _line_stage == null or _line_stroke == null or _line_stage.size.x < 100:
		return
	_line_stroke.position = Vector2(16, 0)
	_line_stroke.set_curve(_make_separator_curve(_line_stage.size.x - 32.0, _line_stage.size.y))
	_refresh_materials()


func _refresh_hero() -> void:
	if _hero_stage == null or _hero_stage.size.x < 100 or _hero_stroke == null:
		return
	var width := _hero_stage.size.x
	var height := _hero_stage.size.y
	var panel_width := maxf(width * 0.53, 500.0)
	_hero_panel.position = Vector2(width - panel_width, 0)
	_hero_panel.size = Vector2(panel_width, height)
	_hero_mask.size = Vector2(panel_width, height)
	_panel_fill.set_deferred("size", _hero_mask.size)

	var edge := _make_panel_edge(panel_width, height)
	_hero_mask.set_path_points(edge.get_baked_points())
	_hero_mask.set_mask_enabled(_clip_enabled)
	_hero_stroke.set_curve(edge)

	_hero_banner.position = Vector2.ZERO
	_hero_banner.size = Vector2(panel_width, 46)
	_hero_banner.position.y = height * 0.11

	_hero_content.position = Vector2(panel_width * 0.33, height * 0.19)
	_hero_content.size = Vector2(panel_width * 0.60, height * 0.77)

	_left_text.position = Vector2(40.0, height * 0.18)
	_left_text.size = Vector2(maxf(width - panel_width + 120, 250), 210)
	_refresh_materials()


func _refresh_materials() -> void:
	if _line_stroke != null and _line_stroke.is_inside_tree():
		_line_stroke.configure(_accent, _thickness, _glow_radius, _intensity, _noise_enabled, _pulse_enabled, _flow_speed)
	if _hero_stroke != null and _hero_stroke.is_inside_tree():
		_hero_stroke.configure(_accent, _thickness, _glow_radius, _intensity, _noise_enabled, _pulse_enabled, _flow_speed)


func _panel(fill: Color, radius: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#3A506B")
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	panel.add_theme_stylebox_override(&"panel", style)
	return panel


func _card_column(panel: PanelContainer, spacing: int) -> VBoxContainer:
	var margin := MarginContainer.new()
	for side in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 19)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", spacing)
	margin.add_child(column)
	return column


func _label(value: String, font_size: int, font_color: Color) -> Label:
	var output := Label.new()
	output.text = value
	output.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	output.add_theme_font_size_override(&"font_size", font_size)
	output.add_theme_color_override(&"font_color", font_color)
	return output


func _menu_button(text_value: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size.y = 51
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override(&"font_size", 17)
	for state in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color"]:
		button.add_theme_color_override(state, LIGHT)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#3B506B") if primary else Color("#182A40")
	normal.border_color = Color("#AF9B73") if primary else Color("#55748E")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(7)
	normal.set_content_margin_all(9.0)
	var hovered := normal.duplicate() as StyleBoxFlat
	hovered.bg_color = Color("#4B6685") if primary else Color("#2B445F")
	hovered.border_color = _accent
	button.add_theme_stylebox_override(&"normal", normal)
	button.add_theme_stylebox_override(&"hover", hovered)
	button.add_theme_stylebox_override(&"focus", hovered)
	button.add_theme_stylebox_override(&"pressed", normal)
	button.pressed.connect(func() -> void:
		_status.text = "Botão '%s' clicado dentro do painel mascarado. O clipping não impediu a interação." % text_value
	)
	return button


func _add_slider(parent: HBoxContainer, caption: String, minimum: float, maximum: float, value: float, step_value: float, handler: Callable) -> void:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", 4)
	parent.add_child(column)
	var title := _label(caption, 13, MUTED)
	column.add_child(title)
	var slider := HSlider.new()
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.x = 150
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step_value
	slider.value = value
	column.add_child(slider)
	slider.value_changed.connect(handler)


func _add_toggle(parent: HBoxContainer, caption: String, enabled: bool, handler: Callable) -> void:
	var toggle := CheckButton.new()
	toggle.text = caption
	toggle.button_pressed = enabled
	toggle.add_theme_color_override(&"font_color", MUTED)
	toggle.toggled.connect(handler)
	parent.add_child(toggle)
