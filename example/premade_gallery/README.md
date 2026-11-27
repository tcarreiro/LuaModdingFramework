# Nova Gallery Lua — LuaModdingFramework v10

Cena: `res://example/premade_gallery/premade_gallery.tscn` (F6).

Esta Gallery **substitui** o arquivo antigo `premade_gallery.gd` e não utiliza
`premade_gallery_styles.gd`. Se estiver mantendo esse arquivo no projeto, ele
pode ser apagado; a nova Gallery não faz referência a ele.

## Organização

- `pages/00_styles.lua`: todos os estilos, inclusive gradientes por stops.
- `pages/10_shell.lua`: estrutura de página, seções e controles interativos.
- `pages/20_samples.lua`: 37 amostras e composições definidas em Lua.
- `premade_gallery.gd`: código mínimo de integração: ContentStage, assets,
  instâncias, sinais dos controles e atualização de propriedades.
- `assets/noise.png`, `assets/smoke.png`: texturas usadas pelas amostras.

A montagem visual usa **somente templates e estilos Lua**. O GDScript cria e liga
instâncias, conecta eventos e utiliza `UIComponentInstance.update()` para ajustar
propriedades nativas. Não modifica nem recria o framework ou os premades.

## Interatividade

As seções têm sliders, toggles, seletores ou inputs para propriedades nativas
suportadas por `UIComponentInstance.update()`.

- **Modal:** o botão da amostra abre um `gallery:modal-window` definido em Lua,
  montado no `UIRootHost.modal_root` com backdrop. Fechar pelo X, botão interno,
  clique fora ou `ui_cancel`. O toggle lateral reflete o estado real da janela;
  enquanto o backdrop estiver aberto, ele corretamente impede cliques na página.
- **Particles:** o primeiro filho do Stack e o botão têm a **mesma área** de
  280 × 64. A imagem das partículas pode se estender além do emissor durante
  a simulação, mas não é causada por um componente quatro vezes maior.
- **ShaderOverlay:** o efeito usa o raio do StyleBox do botão automaticamente
  (`corner_radius = -1`). A propriedade `outset` aumenta a área de desenho
  ao redor do botão e `outer_width` regula a dispersão do halo.
- **GradientSeparator:** `peak_position` desloca o centro de luminosidade do
  gradiente e do shader, mantendo halo e pulsação sincronizados. A exceção é o gradiente de fundo,
porque o framework atual não permite mudar `style` via `update()`; seu seletor
recria apenas a amostra do gradiente, usando um de três estilos Lua declarativos.

O `Stack` é usado **apenas para camadas sobrepostas**. Linhas e colunas são
montadas com `ui:div` (BoxContainer). O preview de drag utiliza o CanvasLayer
do `UIRootHost` e não chama `set_drag_preview`.

O registry de assets funciona como no exemplo anterior: a Gallery prepara
texturas de demonstração no `user://premade_gallery/assets/ui` e as resolve
por ID (`gallery:ui/noise.png`, etc.).

## Limitações

- A Gallery usa a API Lua de **Content Stage**. O Runtime e gerenciamento de
  eventos ficam por conta do controlador consumidor GDScript, como no Consumer.
- O tamanho e posição das demonstrações usam estilos Lua; os detalhes gráficos
  dos premades vêm dos registries existentes.
- Não há controles para todas as propriedades: cada seção foca nas principais.
- Não foi possível executar o Godot/GUT no ambiente de preparação; a primeira
  execução na engine ainda precisa ser conferida.
