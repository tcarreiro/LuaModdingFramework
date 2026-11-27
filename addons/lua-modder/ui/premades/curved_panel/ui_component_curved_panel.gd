class_name UIComponentCurvedPanel extends Control

const PANEL_BEZIER := UIPathGeometry.DEFAULT_PANEL_BEZIER
const DEFAULT_NOISE := "res://addons/lua-modder/ui/premades/curved_panel/default_noise.png"

@onready var _mask: UICurvedPanelMask = %Mask
@onready var _background: ColorRect = %Background
@onready var _stroke: UIComponentPath = %Border

var _assets: ModAssetRegistry
var _materials: UIMaterialRegistry
var _settings: Dictionary = {}
var _native_curve: Curve2D

func _ready() -> void:
	resized.connect(_update_geometry)
	_update_geometry()


func set_asset_registry(assets: ModAssetRegistry) -> void:
	_assets = assets
	if _stroke != null:
		_stroke.set_asset_registry(assets)


func set_material_registry(materials: UIMaterialRegistry) -> void:
	_materials = materials
	if _stroke != null:
		_stroke.set_material_registry(materials)


func get_premade_default_size_flags() -> Vector2i:
	return Vector2i(Control.SIZE_EXPAND_FILL, Control.SIZE_EXPAND_FILL)


func get_premade_definition() -> UIComponentDefinition:
	return UIPremadeContract.create_definition(UIBuiltinIds.CURVED_PANEL, {
		"bezier": UIPremadeContract.property(TYPE_ARRAY, PANEL_BEZIER),
		"samples": UIPremadeContract.property(TYPE_INT, 48),
		"clip_enabled": UIPremadeContract.property(TYPE_BOOL, true),
		"clip_side": UIPremadeContract.property(TYPE_STRING, "right"),
		"background_color": UIPremadeContract.property(TYPE_STRING, "#1A2940DD"),
		"background_material": UIPremadeContract.property(TYPE_STRING, ""),
		"border_material": UIPremadeContract.property(TYPE_STRING, "ui:path-glow"),
		"border_color": UIPremadeContract.property(TYPE_STRING, "#73D7FF"),
		"line_thickness": UIPremadeContract.property(TYPE_FLOAT, 2.0),
		"glow_radius": UIPremadeContract.property(TYPE_FLOAT, 5.0),
		"intensity": UIPremadeContract.property(TYPE_FLOAT, 1.0),
		"fade_power": UIPremadeContract.property(TYPE_FLOAT, 0.5),
		"noise_amount": UIPremadeContract.property(TYPE_FLOAT, 0.0),
		"flow_speed": UIPremadeContract.property(TYPE_FLOAT, 0.0),
		"pulse_speed": UIPremadeContract.property(TYPE_FLOAT, 0.0),
		"pulsing": UIPremadeContract.property(TYPE_BOOL, false),
		"noise_texture": UIPremadeContract.property(TYPE_STRING, DEFAULT_NOISE)
	}, "", [], {"default": NodePath("Mask/Content"), "content": NodePath("Mask/Content"), "overlay": NodePath("Overlay")})


func apply_premade_properties(values: Dictionary) -> void:
	_settings.merge(values, true)
	if _mask == null:
		_mask = get_node_or_null("Mask") as UICurvedPanelMask
		_background = get_node_or_null("Mask/Background") as ColorRect
		_stroke = get_node_or_null("Border") as UIComponentPath
	if _mask == null:
		return
	_background.color = Color.from_string(str(_settings.get("background_color", "#1A2940DD")), Color.WHITE)
	if _materials != null:
		var material_id := str(_settings.get("background_material", ""))
		_background.material = _materials.build(material_id, {}, true) if not material_id.is_empty() else null
	if _stroke != null:
		_stroke.set_asset_registry(_assets)
		_stroke.set_material_registry(_materials)
		_stroke.apply_premade_properties({
			"bezier": _settings.get("bezier", PANEL_BEZIER),
			"samples": _settings.get("samples", 48),
			"material_id": _settings.get("border_material", "ui:path-glow"),
			"glow_color": _settings.get("border_color", "#73D7FF"),
			"line_thickness": _settings.get("line_thickness", 2.0),
			"glow_radius": _settings.get("glow_radius", 5.0),
			"intensity": _settings.get("intensity", 1.0),
			"fade_power": _settings.get("fade_power", 0.5),
			"noise_amount": _settings.get("noise_amount", 0.0),
			"flow_speed": _settings.get("flow_speed", 0.0),
			"pulse_speed": _settings.get("pulse_speed", 0.0),
			"pulsing": _settings.get("pulsing", false),
			"noise_texture": _settings.get("noise_texture", DEFAULT_NOISE)
		})
	_update_geometry()
	UIPremadeContract.apply_common(self, values)


func set_curve(curve: Curve2D) -> void:
	_native_curve = curve
	if _stroke != null:
		_stroke.set_curve(curve)
	_update_geometry()


func _update_geometry() -> void:
	if _mask == null or size.x <= 0.0 or size.y <= 0.0:
		return
	var curve := _native_curve.get_baked_points() if _native_curve != null else UIPathGeometry.sample(_settings.get("bezier", PANEL_BEZIER), size, int(_settings.get("samples", 48)))
	_mask.configure(curve, str(_settings.get("clip_side", "right")), bool(_settings.get("clip_enabled", true)))
	if _stroke != null:
		_stroke._rebuild_geometry()
