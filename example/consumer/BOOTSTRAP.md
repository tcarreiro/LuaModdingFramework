# Consumer bootstrap

This example is wired through two scene nodes:

- `LuaModderHost`: creates UI layers and registries, discovers mods, prepares Settings and Content, and starts Runtime with UI bridge.
- `GameMods`: owns only the game's version and Lua page paths, and delegates to the host. It can be customized in the Inspector; empty mod paths use ProjectSettings.

The `consumer.gd` script still manages game-specific screens, saves, inventory mocks and input. It no longer assembles registries or directly configures RuntimeManager. Its HUD, modal and loading mounts are added to the default `UIRootHost` CanvasLayers at runtime, rather than declared as separate infrastructure in the scene.

The bootstrap UI is available before any mod selection. A game session reruns the consumer UI declarations into session registries and then runs the selected mods' Content Stage, allowing them to introduce their own definitions. `GameMods.end_game()` restores the bootstrap UI.

`GameMods.create_configuration()` is the extension point for game-specific content types, native UI registrations and runtime game APIs.

### Upgrade note for existing projects

When replacing an older Consumer Demo by extracting the updates ZIP, manually remove the obsolete `example/consumer/consumer_catalog.gd` and `example/consumer/consumer_catalog.gd.uid` files. The new `GameMods` node uses `game_mods.gd` instead. These two obsolete files are not needed by the framework.
