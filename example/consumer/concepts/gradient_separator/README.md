# POC 02 — Gradient Separator

**Objetivo:** experimentar a aparência de um `ui:separator` com cor mais forte no centro e alpha diminuindo até zero nas extremidades, antes de integrar `background_gradient` ao LuaModdingFramework.

## Como executar

1. Extraia o ZIP na **raiz do projeto Godot v10** (onde fica `project.godot`).
2. Abra `res://example/consumer/concepts/gradient_separator/gradient_separator_poc.tscn`.
3. Execute a cena com **F6**.

Não requer autoloads, modificações nos registries ou instalação de outro addon. O projeto existente não é substituído.

## O que há na POC

- **Exemplo 01 — nativo:** `GradientTexture2D` com cinco stops e transparência nas pontas, aplicado a um `TextureRect` horizontal.
- **Exemplo 02 — shader:** `ColorRect` com shader `canvas_item` para a linha, halo e pulsação. A intensidade longitudinal também desaparece nas pontas.
- **Exemplo 03 — composição:** dois separadores em torno de um botão, além de uma versão vertical.
- **Controles:** cor (com presets), espessura, queda do gradiente, halo e pulsação.

## Pontos para observar

1. O caso simples dispensa shader: `Gradient` + `GradientTexture2D` são suficientes.
2. O halo é desenhado numa área maior que a linha; a composição não é igual a simplesmente trocar a cor de um `ColorRect` de 2 pixels.
3. As extremidades precisam ser *transparentes* (alpha zero) e não necessariamente pretas.
4. O separador existente na v10 é um `ColorRect`: esta POC **não** modifica `UIComponentSeparator` nem oferece ainda `background_gradient` aos estilos Lua.
5. Nenhum recurso é compartilhado por engano entre instâncias: os dois exemplos de shader recebem materiais separados.

## API Lua futura (apenas proposta, NÃO implementada)

```lua
UI.define_style("core:separator-accent", {
    background_gradient = {
        type = "linear",
        direction = "horizontal",
        stops = {
            {offset = 0.0, color = "#73D7FF00"},
            {offset = 0.28, color = "#73D7FF59"},
            {offset = 0.5, color = "#73D7FFFF"},
            {offset = 0.72, color = "#73D7FF59"},
            {offset = 1.0, color = "#73D7FF00"}
        }
    }
})
```

## Arquivos

- `gradient_separator_poc.tscn` — cena autônoma.
- `gradient_separator_poc.gd` — construção da interface e controles de experimentação.
- `gradient_separator_glow.gdshader` — linha com brilho e pulso.
