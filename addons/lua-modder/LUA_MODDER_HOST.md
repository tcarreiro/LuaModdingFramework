# LuaModderHost: simple consumer integration

`LuaModderHost` is a scene node and the recommended entry point. Do not make it an autoload unless the game explicitly requires persistent global UI between scene changes.

## Minimum consumer scene

```text
Main (Control)
├── LuaModderHost (Node; script lua_modder_host.gd)
├── GameMods (Node; game-specific bootstrap script)
└── World (optional)
```

`LuaModderHost` automatically creates and owns a `UIRootHost` with `screen`, `overlay`, `modal` and drag-preview CanvasLayers. The drag-preview layer always stays above the other UI layers.

```gdscript
@onready var modder: LuaModderHost = $LuaModderHost

func _ready() -> void:
	var config := LuaModderConfiguration.new()
	config.game_version = "1.0.0"
	config.pages_path = "res://my_game/ui/pages"
	if not modder.initialize(config):
		push_error(str(modder.errors))
		return
	modder.show_screen("core:main-menu")
```

`pages_path` is optional. If supplied, it contains consumer-owned `.lua` files loaded as `core` during bootstrap. `first_page` defaults to `main_menu.lua` (required when pages_path is set); other Lua pages load alphabetically. The framework loads these files **before** finalizing the bootstrap UI registries. `ContentStage` APIs (`UI.define_component`, `UI.define_style`, `UI.define_animation`, etc.) are available there.

## Game-specific bootstrap

See `example/consumer/game_mods.gd`. Its responsibilities are intentionally limited to the game's version, Lua pages directory, optional mod-path overrides and permissions. It delegates to `LuaModderHost` rather than instantiating the registries itself. It is a **scene node**, not an autoload.

Mod directories and Lua execution budgets default to `ProjectSettings > Lua Modder` (and the existing constants when unset). An explicit path in `LuaModderConfiguration` takes precedence over the project setting.

## Sessions

```gdscript
var settings := modder.prepare_session(["ambient"])
if settings == null:
	push_error(str(modder.errors))
	return
# Present the settings screen; obtain the player's choices.
if not modder.start_session({"core:difficulty": "Normal"}):
	push_error(str(modder.errors))
	return
# RuntimeManager is active and accessible through modder.runtime.
```

A session uses the following order:

1. `prepare_session` resolves mod dependencies and executes **Settings Stage** (core included automatically).
2. `start_session` creates **session-specific UI registries**, loads the consumer Lua pages, executes **Content Stage** for the selected mods, and finalizes the UI registries.
3. It configures `UIRuntimeBridge`, calls `RuntimeManager.prepare` and `RuntimeManager.activate` with the consumer's runtime APIs, and exposes `runtime`.
4. `end_session` closes Runtime, clears session settings and returns to the bootstrap registries so the main menu can be used again.

New games pass only chosen settings to `start_session`. To load an existing game, also pass `existing_mod_ids`, `saved_storage` and optional `configuration_changes`.

An active session must be ended before preparing the next one. If mods introduce new settings, their effective defaults are used unless the caller provides an override. Unknown or invalid settings are rejected.

`show_screen`, `open_modal` and `close_modal` are convenience functions for native GDScript consumers. They use the host-managed layers. For more complex presentations, use `ui_root` and the existing UI component registry directly.

## Advanced configuration

`LuaModderConfiguration` also accepts:

- `content_types`: game-specific `ContentTypeRegistry`
- `register_ui`: callback `(UIComponentRegistry, UIStyleRegistry, UIAnimationRegistry, ModAssetRegistry) -> bool` called after builtin premades and before consumer Lua pages, in both bootstrap and session
- `style_registration_mods`: explicit mod IDs authorized to register UI styles, animations and graphics (core always authorized)
- `runtime_api`: `RuntimeApiRegistry` exposed when Runtime activates
- `game_functions`: legacy native runtime functions, if needed

Keep the callback deterministic: it runs once for bootstrap and once per game session. Do not keep references to bootstrap UI registries when operating in a session.

**Notes:** the host is the lifecycle coordinator, not a game-state controller. Save files, menu navigation, world loading and business rules remain the consumer's responsibility. `UIRootHost` supports custom CanvasLayers if needed, but the default scene does not require manually connecting any.
