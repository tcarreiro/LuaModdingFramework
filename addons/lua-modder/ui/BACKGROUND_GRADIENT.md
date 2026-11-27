# Background gradients (Lua / GDScript)

`background_gradient` é uma propriedade CSS de estilo e pode ser usada em `UI.define_style()` ou nas `props` de qualquer premade que aceite estilos inline. O framework gera um `Gradient` e um `GradientTexture2D` e aplica a textura num `StyleBoxTexture`, sem precisar carregar uma imagem externa. Em GDScript, também é possível passar um `Gradient` ou `GradientTexture2D` pronto.

## Content Stage Lua

```lua
UI.define_style("core:soft-divider", {
    stretch_x = "expand_fill",
    min_size = {x = 350, y = 3},
    background_gradient = {
        fill = "linear",
        direction = "horizontal",
        width = 512,
        height = 8,
        interpolation_mode = "cubic",
        interpolation_color_space = "oklab",
        repeat = "none",
        use_hdr = false,
        stops = {
            {offset = 0.0, color = "#7ACBFF00"},
            {offset = 0.5, color = "#BFEFFF"},
            {offset = 1.0, color = "#7ACBFF00"}
        }
    }
})

UI.define_component("core:soft-divider", {
    tree = {
        component = "ui:div",
        props = {style = "core:soft-divider"}
    }
})
```

Também funciona inline:

```lua
{
    component = "ui:label",
    props = {
        text = "Texto sobre gradiente",
        padding = 16,
        background_gradient = {
            fill = "radial",
            fill_from = {x = 0.5, y = 0.5},
            fill_to = {x = 1.0, y = 0.5},
            stops = {
                {offset = 0.0, color = "#8BCFFFCC"},
                {offset = 1.0, color = "transparent"}
            }
        }
    }
}
```

## GDScript (consumidor)

```gdscript
var style := UIStyleDefinition.new()
style.id = "core:gradient-example"
style.visual = {
    "background_gradient": {
        "fill": "square",
        "fill_from": Vector2(0.5, 0.5),
        "fill_to": Vector2(1, 0.5),
        "width": 512,
        "height": 256,
        "stops": [
            {"offset": 0.0, "color": Color("#BDEFFF")},
            {"offset": 1.0, "color": Color.TRANSPARENT}
        ]
    }
}
styles.register_style(style)
```

Também aceita `style.visual = {"background_gradient": existing_gradient_texture}` ou uma instância de `Gradient` nativa.

## Propriedades do gradiente

| Campo | Tipo | Padrão | Correspondência no Inspector |
|---|---|---|---|
| `stops` | array de `{offset, color}` | obrigatório* | Gradient: Offsets e Colors |
| `colors` + `offsets` | arrays de mesmo comprimento | alternativo a stops | Gradient: Colors / Offsets |
| `interpolation_mode` | `linear`, `constant`, `cubic` | `linear` | Gradient: Interpolation Mode |
| `interpolation_color_space` | `srgb`, `linear_srgb`, `oklab` | `srgb` | Gradient: Interpolation Color Space |
| `fill` | `linear`, `radial`, `square` | `linear` | GradientTexture2D: Fill |
| `fill_from` | `{x, y}` | `{x=0,y=0.5}` | GradientTexture2D: Fill From |
| `fill_to` | `{x, y}` | `{x=1,y=0.5}` | GradientTexture2D: Fill To |
| `repeat` | `none`, `repeat`, `mirror` | `none` | GradientTexture2D: Repeat |
| `width` | inteiro | `256` | GradientTexture2D: Width |
| `height` | inteiro | `64` | GradientTexture2D: Height |
| `use_hdr` | boolean | `false` | GradientTexture2D: Use HDR |
| `direction` | string | `horizontal` | Atalho próprio que configura Fill From/To |

`*` São exigidos 2 a 64 stops, ou `colors` e `offsets` com o mesmo número de entradas. Os offsets estão em `[0,1]` e cada cor pode ter alpha (`#RRGGBBAA`) ou um nome de cor conhecido pelo Godot.

Direções disponíveis: `horizontal`, `horizontal_reverse`, `vertical`, `vertical_reverse`, `diagonal_down`, `diagonal_up`. As posições explícitas `fill_from` e `fill_to` têm precedência sobre `direction`. Ambas são coordenadas UV, geralmente entre zero e um.

Por segurança, as dimensões são limitadas a 2048 por lado, com no máximo 1.048.576 pixels no total (inclusive HDR).

## Limitações e escolhas explícitas

- `background_gradient` substitui um `background_color`/`background_image` herdado; não combina múltiplas origens de fundo no mesmo StyleBox. Em estados (`states`), uma origem nova substitui a antiga.
- O resultado utiliza `StyleBoxTexture`. Assim como no Godot, este StyleBox **não oferece** border radius, contorno ou sombra com os mesmos controles do `StyleBoxFlat`. Configurações incompatíveis são rejeitadas com mensagem clara; componha outra camada (`ui:stack`) se precisar desses efeitos ao mesmo tempo.
- `background_image_tint`, `background_image_stretch`, `background_image_slice` podem ajustar a textura de gradiente, mas slices podem distorcer a distribuição espacial e geralmente devem ficar em zero.
- O gradiente é estático. Para movimento, glow e pulse, use um `ShaderMaterial` do sistema gráfico.
- Não são necessários novos premades nem assets para a API genérica.
