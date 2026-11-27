# Componentes interativos e estados `within`

Comportamento válido para premades e templates Lua. O layout do Div e as camadas
sobrepostas do Stack não são alterados.

## Superfície interativa

Qualquer componente aceita `interactive = true` nas `props`. O evento `activated`
é emitido ao completar um clique na superfície ou ao ativá-la pelo teclado com
`ui_accept` quando o próprio controle tem foco. Um controle filho interativo (por
exemplo Checkbox, Button, LineEdit, Slider ou outro componente com `interactive`)
recebe sua própria interação e não ativa automaticamente o contêiner.

```lua
UI.define_component("core:entry", {
    tree = {component="ui:div", props={interactive=true}, children={
        {component="ui:checkbox", name="enabled", props={label=""}},
        {component="ui:label", props={text="Detalhes"}}
    }},
    events = {
        inspect = {source="$root", event="activated"},
        changed = {source="enabled", event="toggled"}
    }
})
```

O `activated` pode ser observado com `instance.on_event()` em GDScript ou com
a API de eventos Lua existente, sem exigir um Button auxiliar.

## Estados de descendentes

```lua
UI.define_style("core:entry-style", {
    background_color = "#202F49",
    states = {
        hover_within = {background_color = "#344C6B"},
        pressed_within = {background_color = "#192A41"},
        focus_within = {border_color = "#80C9F2"}
    },
    transition_property = {"background_color"},
    transition_duration = 0.15
})
```

`hover_within` ativa quando o cursor está no controle ou em um descendente;
`pressed_within`, durante um clique iniciado na área; `focus_within`, quando o
controle ou algum descendente tem foco. Estados próprios e estados `within`
coexistem, com prioridade dos estados `within` na ordem: focus, hover, pressed.

Sem `interactive` ou estados `within`, nenhum nó observador adicional é criado.
As superfícies interativas não recebem eventos quando a viewport está coberta por
outro controle (por exemplo um modal).
