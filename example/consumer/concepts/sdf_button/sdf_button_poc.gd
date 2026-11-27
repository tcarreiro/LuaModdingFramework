extends Control

# Proof of concept: deliberately isolated from LuaModdingFramework registries.
# The node order emulates Stack layers: smoke -> button -> shader overlay.

const BUTTON_SIZE := Vector2(390.0, 96.0)
const OVERLAY_INSET := 18.0
const SHADER_PATH := "res://example/consumer/concepts/sdf_button/sdf_border.gdshader"
const NOISE_PATH := "res://example/consumer/concepts/sdf_button/assets/noise.png"
const SMOKE_PATH := "res://example/consumer/concepts/sdf_button/assets/smoke.png"
const shader_res := preload(SHADER_PATH)
const noise_tex := preload(NOISE_PATH)
const smoke_tex := preload(SMOKE_PATH)
var _button: Button
var _glow: ColorRect
var _glow_material: ShaderMaterial
var _smoke: GPUParticles2D
var _status: Label
var _hovered := false
var _particles_enabled := true
var _animation: Tween
var _radius := 18.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_scene()
	_sync_geometry()
	_refresh_activity(true)


func _build_scene() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#101827")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(730, 500)
	column.add_theme_constant_override("separation", 18)
	center.add_child(column)

	var title := _label("PROVA DE CONCEITO  /  SDF + PARTICLES", 26, Color("#F2E7D1"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	var subtitle := _label("Hover ou foco: borda SDF, ruido UV animado, pulso e fumaca.", 16, Color("#9EACC6"))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(subtitle)

	# Demo stage. Children are drawn in order; smoke is behind the button.
	var stage := Control.new()
	stage.custom_minimum_size = Vector2(730, 265)
	stage.mouse_filter = Control.MOUSE_FILTER_PASS
	column.add_child(stage)

	var stack := Control.new()
	stack.position = Vector2(150, 73)
	stack.size = BUTTON_SIZE + Vector2(OVERLAY_INSET * 2, OVERLAY_INSET * 2)
	stack.mouse_filter = Control.MOUSE_FILTER_PASS
	stage.add_child(stack)

	_smoke = GPUParticles2D.new()
	_smoke.name = "Smoke_Back_Layer"
	_smoke.position = Vector2(stack.size.x * 0.5, stack.size.y * 0.1)
	_smoke.amount = 54
	_smoke.lifetime = 0.85
	_smoke.preprocess = 1.8
	_smoke.texture = smoke_tex
	_smoke.process_material = _make_particle_material()
	_smoke.emitting = false
	stack.add_child(_smoke)

	_button = Button.new()
	_button.name = "Button_Middle_Layer"
	_button.position = Vector2(OVERLAY_INSET, OVERLAY_INSET)
	_button.size = BUTTON_SIZE
	_button.custom_minimum_size = BUTTON_SIZE
	_button.focus_mode = Control.FOCUS_ALL
	_button.text = "INICIAR EXPEDICAO"
	_button.add_theme_font_size_override("font_size", 24)
	_button.add_theme_color_override("font_color", Color("#F6EBD7"))
	_button.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	_button.add_theme_color_override("font_focus_color", Color("#FFFFFF"))
	_button.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))
	_install_button_styles()
	stack.add_child(_button)

	_glow_material = ShaderMaterial.new()
	_glow_material.shader = shader_res
	_glow_material.set_shader_parameter("noise_map", noise_tex)
	_glow_material.set_shader_parameter("activation", 0.0)

	_glow = ColorRect.new()
	_glow.name = "SDF_Overlay_Front_Layer"
	_glow.position = Vector2.ZERO
	_glow.size = stack.size
	_glow.color = Color.WHITE
	_glow.material = _glow_material
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(_glow)

	_button.mouse_entered.connect(func() -> void:
		_hovered = true
		_refresh_activity()
	)
	_button.mouse_exited.connect(func() -> void:
		_hovered = false
		_refresh_activity()
	)
	_button.focus_entered.connect(_refresh_activity)
	_button.focus_exited.connect(_refresh_activity)
	_button.pressed.connect(func() -> void:
		_status.text = "Clique recebido. O material nao interfere no botao."
	)

	var settings := HBoxContainer.new()
	settings.add_theme_constant_override("separation", 12)
	column.add_child(settings)

	var intensity_title := _label("Brilho", 15, Color("#B5C5DF"))
	settings.add_child(intensity_title)
	var intensity := _slider(0.0, 2.5, 1.0)
	settings.add_child(intensity)
	intensity.value_changed.connect(func(value: float) -> void:
		_glow_material.set_shader_parameter("intensity", value)
	)

	var radius_title := _label("Raio", 15, Color("#B5C5DF"))
	settings.add_child(radius_title)
	var radius_slider := _slider(0.0, 40.0, _radius)
	settings.add_child(radius_slider)
	radius_slider.value_changed.connect(func(value: float) -> void:
		_radius = value
		_install_button_styles()
		_sync_geometry()
	)

	var toggles := HBoxContainer.new()
	toggles.add_theme_constant_override("separation", 28)
	column.add_child(toggles)

	var noise_toggle := CheckButton.new()
	noise_toggle.text = "Noise animado"
	noise_toggle.button_pressed = true
	toggles.add_child(noise_toggle)
	noise_toggle.toggled.connect(func(enabled: bool) -> void:
		_glow_material.set_shader_parameter("noise_amount", 0.9 if enabled else 0.0)
	)

	var particle_toggle := CheckButton.new()
	particle_toggle.text = "Fumaca atras"
	particle_toggle.button_pressed = true
	toggles.add_child(particle_toggle)
	particle_toggle.toggled.connect(func(enabled: bool) -> void:
		_particles_enabled = enabled
		_refresh_activity()
	)

	var focus_button := Button.new()
	focus_button.text = "Dar foco ao botao"
	toggles.add_child(focus_button)
	focus_button.pressed.connect(func() -> void:
		_button.grab_focus()
		_refresh_activity()
	)

	var clear_button := Button.new()
	clear_button.text = "Remover foco"
	toggles.add_child(clear_button)
	clear_button.pressed.connect(func() -> void:
		_button.release_focus()
		_refresh_activity()
	)

	_status = _label("Passe o mouse sobre o botao, ou navegue por teclado.", 14, Color("#93A9C9"))
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_status)


func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _slider(minimum: float, maximum: float, value: float) -> HSlider:
	var slider := HSlider.new()
	slider.custom_minimum_size.x = 105
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 0.01
	slider.value = value
	return slider


func _make_button_box(background: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = background
	box.border_color = Color("#53677C")
	box.set_border_width_all(2)
	box.set_corner_radius_all(roundi(_radius))
	box.set_content_margin_all(16)
	return box


func _install_button_styles() -> void:
	_button.add_theme_stylebox_override("normal", _make_button_box(Color("#24334C")))
	_button.add_theme_stylebox_override("hover", _make_button_box(Color("#2B3D58")))
	_button.add_theme_stylebox_override("pressed", _make_button_box(Color("#1B2A42")))
	_button.add_theme_stylebox_override("focus", _make_button_box(Color.TRANSPARENT))
	_button.add_theme_stylebox_override("disabled", _make_button_box(Color("#192333")))


func _sync_geometry() -> void:
	_glow_material.set_shader_parameter("rect_size", _glow.size)
	_glow_material.set_shader_parameter("inset_px", OVERLAY_INSET)
	_glow_material.set_shader_parameter("corner_radius", _radius)


func _make_particle_material() -> ParticleProcessMaterial:
	var _mat := ParticleProcessMaterial.new()
	_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	_mat.emission_box_extents = Vector3(155.0, 5.0, 0.0)
	_mat.direction = Vector3(0, -1, 0)
	_mat.spread = 30.0
	_mat.gravity = Vector3(0.0, -6.0, 0.0)
	_mat.initial_velocity_min = 14.0
	_mat.initial_velocity_max = 30.0
	_mat.scale_min = 0.25
	_mat.scale_max = 0.8
	_mat.color = Color(0.45, 0.75, 1.0, 0.75)

	var fade := Gradient.new()
	fade.set_color(0, Color(1.0, 1.0, 1.0, 0.0))
	fade.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	fade.add_point(0.25, Color(1.0, 1.0, 1.0, 0.85))
	fade.add_point(0.65, Color(1.0, 1.0, 1.0, 0.38))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	_mat.color_ramp = ramp
	return _mat


func _refresh_activity(immediate := false) -> void:
	if _button == null or _glow_material == null or _smoke == null:
		return

	var active := _hovered or _button.has_focus()
	var target := 1.0 if active else 0.08
	_smoke.emitting = active and _particles_enabled

	if _animation != null and _animation.is_running():
		_animation.kill()

	if immediate:
		_glow_material.set_shader_parameter("activation", target)
		return

	var initial := float(_glow_material.get_shader_parameter("activation"))
	_animation = create_tween()
	_animation.set_trans(Tween.TRANS_SINE)
	_animation.set_ease(Tween.EASE_OUT)
	_animation.tween_method(_set_activation, initial, target, 0.22)


func _set_activation(value: float) -> void:
	_glow_material.set_shader_parameter("activation", value)
