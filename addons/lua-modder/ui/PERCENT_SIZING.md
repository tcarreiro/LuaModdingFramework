# Percentage sizes — CSS-style sizing

UI styles and inline component properties now accept numeric UI units and percentages for:

- `width`, `height`, `min_width`, `min_height`, `max_width`, `max_height`
- `size = {x=..., y=...}` and existing `min_size = {x=..., y=...}`

```lua
UI.define_style("core:sidebar", {
    width = "30%",
    height = "100%",
    min_width = 220,
    max_width = "45%"
})

UI.define_component("core:example", {
    tree = {
        component = "ui:div",
        props = {
            width = "80%",
            min_size = {x = "40%", y = 80}
        }
    }
})
```

The same keys can be set in GDScript with `UIStyleDefinition.layout`.

## How percentages are measured

Percentages are relative to the immediate layout parent's allocated `Control.size` (the containing content area, such as a Div's internal BoxContainer). If the parent is full-screen, the base is the UI viewport. Resizing the parent or changing the window resolution recomputes the values.

Numeric values still mean fixed UI units. `min_size = Vector2(...)` retains its original behavior and does not create an extra node. Relative sizes/explicit constraints add one `UIRelativeSizeContainer` to follow the parent size; this wrapper lives only as long as the component does.

`width` and `height` are desired sizes; `min_*` and `max_*` constrain the rendered area. Natural native minimum sizes cannot be violated. If both an explicit width and a `stretch_*` style are declared, the parent may allocate a larger wrapper, but the child's rendered area remains bounded by the explicit size.

**Limitation:** percentages require a parent with an independently determined size. Using e.g. `height = "100%"` within an entirely auto-sized parent can create an unsatisfiable/circular constraint (as with CSS auto sizing). The framework does not guess a viewport fallback in this case.

The currently implemented `translate` stays in UI units; percentage transforms are not part of this sizing feature.
