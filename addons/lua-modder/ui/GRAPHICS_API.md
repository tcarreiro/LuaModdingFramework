# LuaModdingFramework — Graphics API (v10 + extensions)

## Organização

A implementação mantém três registries independentes de `UIStyleRegistry`:

- `UIParticleRegistry` / `UIParticleDefinition`: presets de emissão e movimento.
- `UIShaderRegistry` / `UIShaderDefinition`: shaders `canvas_item` compartilháveis.
- `UIMaterialRegistry` / `UIMaterialDefinition`: associação entre shader e uniforms padrão. Cada aplicação recebe seu próprio `ShaderMaterial`.

`UIPremadeCatalog.install(components, styles)` instala os quatro shaders de exemplo, seus materiais e o preset `ui:smoke`. Também conecta os registries ao applier. O consumidor pode registrar definições adicionais **antes** de `styles.finalize()`/`components.finalize()`.

### Disponibilidade para mods

`UI.define_particles`, `UI.define_shader` e `UI.define_material` estão disponíveis no Content Stage com um `UIComponentRegistry` instalado. **Criar** recursos fica restrito ao `core` por padrão, na mesma lista `style_registration_mods` usada para estilos e animações. O consumidor pode autorizar outros mod IDs no construtor de `ContentState` ou em `ContentLoader.run`.

`exposed_to_mods` começa como `false` para recursos Lua. A permissão de criar um recurso e a permissão de reutilizar um recurso já criado são distintas. Um material exposto pode ser usado sem expor separadamente seu shader.

Arquivos `.gdshader` e texturas resolvem por IDs (`mod:arquivo.gdshader`, `mod:textura.png`) relativos a `<root_do_mod>/assets/`, usando `ModAssetRegistry`, com restrição de caminho e tamanho. Somente `shader_type canvas_item` é aceito.

## Partículas (Content Lua)

```lua
UI.define_particles("core:menu-smoke", {
    exposed_to_mods = true,
    properties = {
        texture = "core:effects/smoke.png",
        emitting = false,
        one_shot = false,
        amount = 54,
        lifetime = 2.25,
        speed_scale = 1.0,
        preprocess = 1.5,
        emission_shape = "rect",
        emission_width = 0.8,     -- fração da largura do componente
        emission_height = 0.06,   -- fração da altura do componente
        position_x = 0.5,
        position_y = 0.65,
        position_relative = true,
        direction = -90,          -- graus, 0 aponta para direita
        spread = 30,
        initial_velocity_min = 14,
        initial_velocity_max = 30,
        gravity_y = -6,
        color = "#73D7FFCC",
        color_ramp = {
            0.0, "#FFFFFF00", 0.25, "#FFFFFFDD",
            0.65, "#FFFFFF60", 1.0, "#FFFFFF00"
        }
    }
})

UI.define_component("core:menu-smoke-layer", {
    tree = {
        component = "ui:particles",
        props = { preset = "core:menu-smoke" }
    }
})
```

Em `GDScript`, registre `UIParticleDefinition` diretamente no `components.particle_registry` e use `instance.update({"emitting": true})` para controlar a emissão. Parâmetros de shape (`point`, `sphere`, `rect`), gravidade, damping, velocidade, escala, ângulo, emissão e cores são propriedades da instância.

`color_ramp` é uma lista de pares `[posição, cor]`, com stops entre 0 e 1. Texturas são sempre IDs do registry de assets, não caminhos soltos no premade.

## Shader e material (Content Lua)

```lua
UI.define_shader("core:highlight", {
    asset = "core:shaders/highlight.gdshader",
    exposed_to_mods = true
})

UI.define_material("core:highlight-blue", {
    shader = "core:highlight",
    exposed_to_mods = true,
    uniforms = { glow_color = "#73D7FF", intensity = 1.2 }
})

UI.define_style("core:menu-button", {
    padding = 12,
    border_radius = 14,
    material = {
        id = "core:highlight-blue",
        target = "overlay",  -- self | background | overlay
        outset = 14,
        uniforms = { intensity = 1.75 }
    }
})
```

Um estilo GDScript utiliza `style.material = {"id": "...", "target": "overlay", "uniforms": {...}}`.

`self`: renderização do próprio CanvasItem. `background`: superfície visual de fundo. `overlay`: ColorRect auxiliar com mouse ignorado, posição e `rect_size` sincronizados ao Control. Para o SDF, o alvo `overlay` evita tingir o texto do botão.

Cada instância recebe um `ShaderMaterial` distinto. Em Runtime Lua, `game.ui.set_material_uniform(handle, "intensity", 2)` atualiza apenas a instância indicada. Em GDScript, use `instance.set_material_uniform("intensity", 2.0)`.

## Premades de efeitos

| ID | Objetivo | Parâmetros importantes |
|---|---|---|
| `ui:particles` | Emissor GPU em um Control | `preset`, `texture`, `emitting`, `one_shot`, `amount`, `lifetime`, `emission_width`, `emission_height`, `color_ramp` |
| `ui:shader-overlay` | Efeito SDF, sem interceptar input | `material_id`, `uniforms`, `outset`, `corner_radius`, `activation`, `activation_transition`, `noise_texture` |
| `ui:gradient-separator` | Linha reta com gradiente nativo ou shader | `glow`, `color`, `thickness`, `glow_radius`, `falloff`, `pulsing` |
| `ui:path` | Faixa ao longo da Bézier com UVs longitudinais | `bezier`, `samples`, `material_id`, `line_thickness`, `fade_power`, `noise_amount`, `flow_speed`, `pulse_speed` |
| `ui:curved-panel` | Recorte real e borda curva | `bezier`, `clip_enabled`, `clip_side`, `background_material`, `border_material`, `noise_texture` |

O array `bezier` contém quatro pontos **normalizados** de 0 a 1, na ordem `[p0.x,p0.y,c1.x,c1.y,c2.x,c2.y,p3.x,p3.y]`. O tamanho real do controle determina as posições; o mesh é regenerado quando ele muda de tamanho. Em GDScript também é possível chamar `UIComponentPath.set_curve(Curve2D)` e `UIComponentCurvedPanel.set_curve(Curve2D)` (coordenadas absolutas). Um `Path2D.curve` pode ser passado diretamente.

### Quem sofre o clip?

Somente os descendentes de `ui:curved-panel` adicionados ao slot **`content`** (slot padrão). O componente usa `CanvasItem.CLIP_CHILDREN_ONLY` nesse nó.

O slot **`overlay`** fica fora da máscara. A borda luminosa também é irmã do nó mascarado; portanto não é cortada. O painel aceita `clip_enabled = false` para comparar composição versus recorte. Máscaras `clip_children` do Godot não podem ser aninhadas arbitrariamente ou combinadas livremente com `CanvasGroup`.

```lua
UI.define_component("core:hero-right", {
    tree = {
        component = "ui:curved-panel",
        props = {
            bezier = {0.34, 0.0, 0.06, 0.32, 0.06, 0.7, 0.34, 1.0},
            clip_side = "right",
            clip_enabled = true,
            background_material = "ui:panel-gradient",
            border_material = "ui:path-glow",
            border_color = "#88DAFF",
            noise_texture = "core:ui/noise.png"
        },
        children = {
            { component = "ui:button", slot = "content", props = { label = "Jogar" } },
            { component = "ui:label", slot = "overlay", props = { text = "Externo ao recorte" } }
        }
    }
})
```

## Testes

`tests/test_ui_graphics_systems.gd` e `tests/test_ui_graphics_lua.gd` cobrem registro, isolamento de material, emissão, curva, clipping e APIs Lua. As demonstrações visuais estão em `res://example/premade_gallery/premade_gallery.tscn`.

**Importante:** os testes devem ser executados no Godot 4.8 (GUT), assim como a Gallery. A geração deste pacote não inclui uma execução local do editor.
