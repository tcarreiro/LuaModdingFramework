# POC 03 — Curved Path + Shader + Painel Mascarado

**Base:** Godot 4.x, compatível com a organização do `LuaModdingFramework(10)`.

## Como abrir

1. Copie a pasta `example/consumer/concepts/curved_path_panel/` para a raiz do projeto Godot.
2. Abra `res://example/consumer/concepts/curved_path_panel/curved_path_poc.tscn`.
3. Use **F6** (Executar Cena Atual).

A cena não depende de autoloads, mods, premades ou registries. Não altera nada no addon e não implementa API Lua ainda.

## O que demonstra

### 01. Separador Bézier com halo e pulsação

`Curve2D` é amostrada e gera uma faixa de triângulos por `ArrayMesh`/`MeshInstance2D`. A malha possui UVs específicas:

- **U:** avanço normalizado ao longo do comprimento real (soma de distâncias).
- **V:** eixo perpendicular ao traço, para núcleo fino e halo difuso.

`path_glow.gdshader` usa as UVs para produzir **fade nas extremidades, brilho transversal, noise animado, efeito de energia fluindo e pulso periódico**. O efeito não precisa de um retângulo nem de textura externa com o formato da curva. A textura de noise é usada somente para modular o brilho.

### 02. Hero-right com margem esquerda curva e máscara REAL

O painel da direita usa dois elementos que recebem exatamente a **mesma Curve2D**:

- **`CurvedPanelMask`**: um `Control` que desenha o polígono da curva até a borda direita, com `CanvasItem.CLIP_CHILDREN_ONLY`. Recorta visualmente todos os filhos desse nó — fundo degradê, faixa decorativa, textos e botões.
- **`CurvedStroke`**: uma faixa Bézier independente desenhada sobre a borda de recorte. É o mesmo shader da demonstração 01, porém com uma curva vertical.

A paisagem de fundo (`assets/harbor.png`) é uma imagem ilustrativa local feita só para ajudar a visualizar o recorte; **o formato do painel NÃO foi desenhado nessa imagem**.

Desmarque **“Recorte REAL do painel”**: você verá o fundo e a faixa decorativa voltarem a ser **retangulares**, apesar da linha curva luminosa continuar na mesma posição. Isso evidencia a diferença entre máscara e decoração.

## Controles

- **Curvatura:** redesenha a Bezier usada na faixa e no painel simultaneamente.
- **Espessura:** altera a espessura do núcleo luminoso.
- **Raio do halo:** amplia ou reduz o brilho difuso (recria a faixa para comportar o halo).
- **Intensidade:** muda a força visual.
- **Noise em movimento:** ativa/desativa a modulação da textura de noise.
- **Pulsação:** ativa/desativa o ritmo temporal no shader.
- **Recorte REAL do painel:** liga/desliga o `clip_children` do polígono.
- **Cor do efeito:** ciano, dourado, violeta.

## Estrutura

```text
curved_path_panel/
├── curved_path_poc.tscn      # cena executável com F6
├── curved_path_poc.gd        # composição visual + controles
├── curved_stroke.gd          # Curve2D -> faixa ArrayMesh com UV
├── curved_panel_mask.gd      # máscara de filhos por polígono
├── path_glow.gdshader        # halo / core / fade / noise / pulse
├── panel_gradient.gdshader   # preenchimento transparente -> escuro
├── assets/
│   ├── harbor.png            # ilustração de fundo
│   └── noise.png             # ruído reutilizado da POC anterior
└── README.md
```

## Conclusão técnica

**Sim: uma borda curva de painel pode ser construída dinamicamente por um componente**, sem precisar desenhar uma imagem com o recorte à mão. É possível preservar um `Curve2D` como fonte de verdade para a máscara e para a borda visual com shader.

Um futuro `ui:path`/`ui:curved-border` poderia expor a curva e o material. Um componente de painel com `mask_path` poderia criar a máscara e alojar os filhos. A implementação desta POC é inteiramente em GDScript, para validar o comportamento antes de desenhar a API Lua.

## Limitações e próximos cuidados

1. `clip_children` recorta **visualmente** os descendentes; hit-testing interativo em regiões irregulares pode exigir validação geométrica adicional.
2. Máscaras `CanvasItem.clip_children` **não devem ser aninhadas** e têm limitações com `CanvasGroup`/backbuffer. Para composições muito complexas e múltiplas máscaras, testar `SubViewport`/composição intermediária.
3. O recorte poligonal pode exibir serrilhado em bordas muito inclinadas se a renderização não usar antialiasing; o halo ajuda a suavizar a leitura visual, mas não substitui AA.
4. A faixa gerada usa distância transversal interpolada nas UVs; não calcula um SDF analítico exato para uma curva arbitrária. Para este brilho ela é suficiente e mais simples. Se precisarmos de SDF exato para máscaras complexas, avaliar aproximação por segmentos em shader ou textura SDF.
5. A geometria é reconstruída quando o path ou raio do halo muda; `TIME`, noise e pulse animam só na GPU. Em produção, cachear faixas que não mudam.
6. **Não foi executada no Godot neste ambiente.** Os caminhos e a organização foram verificados estaticamente; a validação funcional deve ser feita com F6.
