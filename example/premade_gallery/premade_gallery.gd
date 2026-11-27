extends Control

const LUA_PAGES := "res://example/premade_gallery/pages"
const ASSET_ROOT := "user://premade_gallery"
const ASSET_DIRECTORY := ASSET_ROOT + "/assets/ui"

const DEMOS := [
	{
		"key": "label",
		"title": "Label",
		"description": "Texto, alinhamento e quebra de linhas.",
		"sample": "gallery:demo-label",
		"controls": [
			{
				"kind": "text",
				"prop": "text",
				"label": "Conteúdo",
				"value": "Texto de demonstração",
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "autowrap",
				"label": "Quebrar linhas",
				"value": true,
				"target": "target"
			},
			{
				"kind": "choice",
				"prop": "align",
				"label": "Alinhamento",
				"options": [
					"left",
					"center",
					"right"
				],
				"value": "left",
				"target": "target"
			}
		]
	},
	{
		"key": "div",
		"title": "Div",
		"description": "BoxContainer com direção horizontal/vertical; não confundir com Stack.",
		"sample": "gallery:demo-div",
		"controls": [
			{
				"kind": "choice",
				"prop": "direction",
				"label": "Direção",
				"options": [
					"horizontal",
					"vertical"
				],
				"value": "horizontal",
				"target": "target"
			}
		]
	},
	{
		"key": "button",
		"title": "Button",
		"description": "Botão com estados hover/pressed provenientes de estilos Lua.",
		"sample": "gallery:demo-button",
		"controls": [
			{
				"kind": "text",
				"prop": "label",
				"label": "Texto do botão",
				"value": "INICIAR EXPEDIÇÃO",
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "disabled",
				"label": "Desabilitado",
				"value": false,
				"target": "target"
			}
		]
	},
	{
		"key": "checkbox",
		"title": "Checkbox",
		"description": "Alteração do estado marcado e disponível.",
		"sample": "gallery:demo-checkbox",
		"controls": [
			{
				"kind": "toggle",
				"prop": "checked",
				"label": "Marcado",
				"value": true,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "disabled",
				"label": "Desabilitado",
				"value": false,
				"target": "target"
			}
		]
	},
	{
		"key": "dropdown",
		"title": "Dropdown",
		"description": "Seleção de opções sem recriar o componente.",
		"sample": "gallery:demo-dropdown",
		"controls": [
			{
				"kind": "range",
				"prop": "selected",
				"label": "Índice selecionado",
				"value": 1,
				"min": 0,
				"max": 2,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "disabled",
				"label": "Desabilitado",
				"value": false,
				"target": "target"
			}
		]
	},
	{
		"key": "sprite",
		"title": "Sprite",
		"description": "Sprite sheet carregada via ModAssetRegistry.",
		"sample": "gallery:demo-sprite",
		"controls": [
			{
				"kind": "range",
				"prop": "fps",
				"label": "Frames por segundo",
				"value": 5,
				"min": 1,
				"max": 20,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "playing",
				"label": "Reproduzir",
				"value": true,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "loop",
				"label": "Loop",
				"value": true,
				"target": "target"
			}
		]
	},
	{
		"key": "grid",
		"title": "Grid",
		"description": "Organização de seis células, com número de colunas ajustável.",
		"sample": "gallery:demo-grid",
		"controls": [
			{
				"kind": "range",
				"prop": "columns",
				"label": "Colunas",
				"value": 3,
				"min": 1,
				"max": 6,
				"step": 1,
				"target": "target"
			}
		]
	},
	{
		"key": "stack",
		"title": "Stack",
		"description": "Camadas realmente sobrepostas; botão alinhado ao fundo do container.",
		"sample": "gallery:demo-stack",
		"controls": [
			{
				"kind": "toggle",
				"prop": "disabled",
				"label": "Desabilitar botão",
				"value": false,
				"target": "target"
			}
		]
	},
	{
		"key": "scroll",
		"title": "Scroll",
		"description": "Contêiner rolável com filhos declarados em Lua.",
		"sample": "gallery:demo-scroll",
		"controls": [
			{
				"kind": "choice",
				"prop": "direction",
				"label": "Direção",
				"options": [
					"vertical",
					"horizontal"
				],
				"value": "vertical",
				"target": "target"
			},
			{
				"kind": "choice",
				"prop": "vertical_scroll",
				"label": "Barra vertical",
				"options": [
					"auto",
					"always",
					"disabled"
				],
				"value": "auto",
				"target": "target"
			}
		]
	},
	{
		"key": "text-input",
		"title": "TextInput",
		"description": "Campo de texto validável.",
		"sample": "gallery:demo-text-input",
		"controls": [
			{
				"kind": "text",
				"prop": "text",
				"label": "Texto",
				"value": "Olá, Godot!",
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "editable",
				"label": "Permitir edição",
				"value": true,
				"target": "target"
			}
		]
	},
	{
		"key": "modal",
		"title": "Modal",
		"description": "Abrir e fechar um modal REAL no CanvasLayer com backdrop; configuração dinâmica via Lua.",
		"sample": "gallery:demo-modal",
		"controls": [
			{"kind": "toggle", "prop": "open", "label": "Modal aberto", "value": false},
			{"kind": "text", "prop": "title", "label": "Título", "value": "Modal em Lua"},
			{"kind": "toggle", "prop": "closeable", "label": "Exibir fechar (X)", "value": true},
			{"kind": "toggle", "prop": "draggable", "label": "Arrastável", "value": false}
		]
	},
	{
		"key": "slider",
		"title": "Slider",
		"description": "Controle de valores nativo.",
		"sample": "gallery:demo-slider",
		"controls": [
			{
				"kind": "range",
				"prop": "value",
				"label": "Valor",
				"value": 35,
				"min": 0,
				"max": 100,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "step",
				"label": "Passo",
				"value": 1,
				"min": 1,
				"max": 20,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "editable",
				"label": "Editável",
				"value": true,
				"target": "target"
			}
		]
	},
	{
		"key": "progress-bar",
		"title": "ProgressBar",
		"description": "Barra de progresso dinâmica.",
		"sample": "gallery:demo-progress-bar",
		"controls": [
			{
				"kind": "range",
				"prop": "value",
				"label": "Progresso",
				"value": 65,
				"min": 0,
				"max": 100,
				"step": 1,
				"target": "target"
			}
		]
	},
	{
		"key": "toggle",
		"title": "Toggle",
		"description": "Botão de seleção do tipo CheckButton.",
		"sample": "gallery:demo-toggle",
		"controls": [
			{
				"kind": "toggle",
				"prop": "checked",
				"label": "Ativo",
				"value": true,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "disabled",
				"label": "Desabilitado",
				"value": false,
				"target": "target"
			}
		]
	},
	{
		"key": "separator",
		"title": "Separator",
		"description": "Separador nativo, sem shader; espessura e orientação variáveis.",
		"sample": "gallery:demo-separator",
		"controls": [
			{
				"kind": "range",
				"prop": "thickness",
				"label": "Espessura",
				"value": 3,
				"min": 1,
				"max": 16,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "choice",
				"prop": "direction",
				"label": "Orientação",
				"options": [
					"horizontal",
					"vertical"
				],
				"value": "horizontal",
				"target": "target"
			},
			{
				"kind": "choice",
				"prop": "color",
				"label": "Cor",
				"options": [
					"#73D7FF",
					"#E8C67A",
					"#D7A6FF"
				],
				"value": "#73D7FF",
				"target": "target",
				"convert": "color"
			}
		]
	},
	{
		"key": "radio-button",
		"title": "RadioButton",
		"description": "Seleção exclusiva compartilhada pelos irmãos.",
		"sample": "gallery:demo-radio-button",
		"controls": [
			{
				"kind": "toggle",
				"prop": "disabled",
				"label": "Desabilitar primeira opção",
				"value": false,
				"target": "target"
			}
		]
	},
	{
		"key": "tabs",
		"title": "Tabs",
		"description": "Alterna entre panes reais, declarados em Lua.",
		"sample": "gallery:demo-tabs",
		"controls": [
			{
				"kind": "range",
				"prop": "selected_tab",
				"label": "Aba ativa",
				"value": 0,
				"min": 0,
				"max": 1,
				"step": 1,
				"target": "target"
			}
		]
	},
	{
		"key": "tooltip",
		"title": "Tooltip",
		"description": "Dica contextual que acompanha os filhos.",
		"sample": "gallery:demo-tooltip",
		"controls": [
			{
				"kind": "text",
				"prop": "text",
				"label": "Mensagem",
				"value": "Tooltip gerenciado pelo premade",
				"target": "target"
			}
		]
	},
	{
		"key": "list",
		"title": "List",
		"description": "ItemList nativo com múltipla seleção e colunas.",
		"sample": "gallery:demo-list",
		"controls": [
			{
				"kind": "range",
				"prop": "columns",
				"label": "Colunas",
				"value": 1,
				"min": 1,
				"max": 3,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "multi_select",
				"label": "Múltipla seleção",
				"value": false,
				"target": "target"
			}
		]
	},
	{
		"key": "drag-container",
		"title": "DragContainer",
		"description": "Drag no UIRootHost, preview no CanvasLayer acima de modais.",
		"sample": "gallery:demo-drag-container",
		"controls": [
			{
				"kind": "toggle",
				"prop": "can_drag",
				"label": "Pode arrastar",
				"value": true,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "can_receive",
				"label": "Pode receber",
				"value": true,
				"target": "target"
			}
		]
	},
	{
		"key": "context-menu",
		"title": "ContextMenu",
		"description": "Menu com itens reutilizáveis; fechamento opcional.",
		"sample": "gallery:demo-context-menu",
		"controls": [
			{
				"kind": "toggle",
				"prop": "close_on_select",
				"label": "Fechar ao escolher",
				"value": false,
				"target": "target"
			}
		]
	},
	{
		"key": "color-picker",
		"title": "ColorPicker",
		"description": "Escolha uma cor no controle; presets também podem vir do consumidor.",
		"sample": "gallery:demo-color-picker",
		"controls": [
			{
				"kind": "choice",
				"prop": "color",
				"label": "Cor",
				"options": [
					"#73D7FF",
					"#EAC77A",
					"#B7A2FF"
				],
				"value": "#73D7FF",
				"target": "target",
				"convert": "color"
			}
		]
	},
	{
		"key": "spin-box",
		"title": "SpinBox",
		"description": "Entrada numérica com prefixo, passo e limites.",
		"sample": "gallery:demo-spin-box",
		"controls": [
			{
				"kind": "range",
				"prop": "value",
				"label": "Valor",
				"value": 25,
				"min": 0,
				"max": 100,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "step",
				"label": "Passo",
				"value": 1,
				"min": 1,
				"max": 10,
				"step": 1,
				"target": "target"
			}
		]
	},
	{
		"key": "tree",
		"title": "Tree",
		"description": "Hierarquia nativa montada por opções Lua.",
		"sample": "gallery:demo-tree",
		"controls": [
			{
				"kind": "toggle",
				"prop": "hide_root",
				"label": "Ocultar raiz",
				"value": true,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "columns",
				"label": "Colunas",
				"value": 1,
				"min": 1,
				"max": 3,
				"step": 1,
				"target": "target"
			}
		]
	},
	{
		"key": "text-area",
		"title": "TextArea",
		"description": "Texto multilinha com wrap.",
		"sample": "gallery:demo-text-area",
		"controls": [
			{
				"kind": "toggle",
				"prop": "wrap",
				"label": "Quebrar linhas",
				"value": true,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "editable",
				"label": "Permitir edição",
				"value": true,
				"target": "target"
			}
		]
	},
	{
		"key": "rich-text",
		"title": "RichText",
		"description": "BBCode e formatação do texto.",
		"sample": "gallery:demo-rich-text",
		"controls": [
			{
				"kind": "toggle",
				"prop": "bbcode",
				"label": "Interpretar BBCode",
				"value": true,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "fit_content",
				"label": "Ajustar à altura do texto",
				"value": true,
				"target": "target"
			}
		]
	},
	{
		"key": "accordion",
		"title": "Accordion",
		"description": "Expandir e recolher a região de conteúdo.",
		"sample": "gallery:demo-accordion",
		"controls": [
			{
				"kind": "toggle",
				"prop": "expanded",
				"label": "Expandido",
				"value": true,
				"target": "target"
			},
			{
				"kind": "text",
				"prop": "title",
				"label": "Título",
				"value": "Detalhes da expedição",
				"target": "target"
			}
		]
	},
	{
		"key": "split-container",
		"title": "SplitContainer",
		"description": "Divisor arrastável entre painéis independentes.",
		"sample": "gallery:demo-split-container",
		"controls": [
			{
				"kind": "range",
				"prop": "split_offset",
				"label": "Deslocamento",
				"value": 0,
				"min": -130,
				"max": 130,
				"step": 5,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "collapsed",
				"label": "Recolher",
				"value": false,
				"target": "target"
			}
		]
	},
	{
		"key": "texture-button",
		"title": "TextureButton",
		"description": "Texturas de estados carregadas pelo registry de assets.",
		"sample": "gallery:demo-texture-button",
		"controls": [
			{
				"kind": "toggle",
				"prop": "disabled",
				"label": "Desabilitado",
				"value": false,
				"target": "target"
			}
		]
	},
	{
		"key": "file-dialog",
		"title": "FileDialog",
		"description": "Abrir arquivo no user://; interação segura sem acesso irrestrito.",
		"sample": "gallery:demo-file-dialog",
		"controls": [
			{
				"kind": "text",
				"prop": "title",
				"label": "Título",
				"value": "Escolha um arquivo",
				"target": "target"
			}
		]
	},
	{
		"key": "item-slot",
		"title": "ItemSlot",
		"description": "Slot nativo; o consumidor pode compor botões e itens em Lua.",
		"sample": "gallery:demo-item-slot",
		"controls": [
			{
				"kind": "toggle",
				"prop": "selected",
				"label": "Selecionado",
				"value": true,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "disabled",
				"label": "Desabilitado",
				"value": false,
				"target": "target"
			}
		]
	},
	{
		"key": "particles",
		"title": "Particles",
		"description": "Emissão configurável, preset e textura do registry de assets.",
		"sample": "gallery:demo-particles",
		"controls": [
			{
				"kind": "toggle",
				"prop": "emitting",
				"label": "Emitindo",
				"value": true,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "one_shot",
				"label": "Disparo único",
				"value": false,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "amount",
				"label": "Quantidade",
				"value": 40,
				"min": 1,
				"max": 120,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "lifetime",
				"label": "Duração",
				"value": 2.25,
				"min": 0.3,
				"max": 6,
				"step": 0.05,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "spread",
				"label": "Dispersão",
				"value": 28,
				"min": 0,
				"max": 180,
				"step": 1,
				"target": "target"
			}
		]
	},
	{
		"key": "shader-overlay",
		"title": "ShaderOverlay · SDF",
		"description": "Halo, ruído animado e brilho em camada independente.",
		"sample": "gallery:demo-shader-overlay",
		"controls": [
			{"kind": "range", "prop": "outset", "label": "Margem externa (px)", "value": 18.0, "min": 0, "max": 30, "step": 1, "target": "target"},
			{"kind": "range", "prop": "corner_radius", "label": "Raio SDF (-1 = automático)", "value": -1.0, "min": -1, "max": 40, "step": 1, "target": "target"},
			{"kind": "range", "prop": "outer_width", "label": "Alcance do brilho externo", "value": 12.0, "min": 0, "max": 40, "step": 1, "target": "target"},
			{
				"kind": "range",
				"prop": "activation",
				"label": "Ativação",
				"value": 1,
				"min": 0,
				"max": 1,
				"step": 0.05,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "intensity",
				"label": "Intensidade",
				"value": 1.2,
				"min": 0,
				"max": 4,
				"step": 0.05,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "inner_width",
				"label": "Largura interna",
				"value": 30,
				"min": 0,
				"max": 80,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "noise_amount",
				"label": "Noise",
				"value": 0.5,
				"min": 0,
				"max": 2,
				"step": 0.05,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "pulse_speed",
				"label": "Velocidade do pulso",
				"value": 2,
				"min": 0,
				"max": 6,
				"step": 0.1,
				"target": "target"
			}
		]
	},
	{
		"key": "gradient-separator",
		"title": "GradientSeparator",
		"description": "Centro luminoso; halo, cor e animação controláveis.",
		"sample": "gallery:demo-gradient-separator",
		"controls": [
			{"kind": "range", "prop": "peak_position", "label": "Centro luminoso", "value": 0.5, "min": 0.05, "max": 0.95, "step": 0.01, "target": "target"},
			{
				"kind": "toggle",
				"prop": "glow",
				"label": "Halo",
				"value": true,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "pulsing",
				"label": "Pulsar",
				"value": true,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "thickness",
				"label": "Espessura",
				"value": 3,
				"min": 1,
				"max": 12,
				"step": 0.5,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "glow_radius",
				"label": "Raio do halo",
				"value": 12,
				"min": 1,
				"max": 30,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "intensity",
				"label": "Intensidade",
				"value": 1.5,
				"min": 0,
				"max": 4,
				"step": 0.1,
				"target": "target"
			},
			{
				"kind": "choice",
				"prop": "color",
				"label": "Cor",
				"options": [
					"#73D7FF",
					"#EAC77A",
					"#D8A4FF"
				],
				"value": "#73D7FF",
				"target": "target"
			}
		]
	},
	{
		"key": "background-gradient",
		"title": "BackgroundGradient",
		"description": "GradientTexture2D definido em Lua: stops, alpha, direção e modo de preenchimento.",
		"sample": "gallery:demo-background-gradient",
		"controls": [
			{
				"kind": "choice",
				"prop": "sample",
				"label": "Modelo",
				"options": [
					"Azul linear",
					"Dourado linear",
					"Radial"
				],
				"value": "Azul linear",
				"target": "target",
				"convert": "variant"
			}
		],
		"variants": {
			"Azul linear": "gallery:demo-background-gradient",
			"Dourado linear": "gallery:demo-background-gradient-gold",
			"Radial": "gallery:demo-background-gradient-radial"
		}
	},
	{
		"key": "path",
		"title": "Path · Bézier",
		"description": "Malha UV sobre curva: fade, halo, noise e pulso.",
		"sample": "gallery:demo-path",
		"controls": [
			{
				"kind": "range",
				"prop": "intensity",
				"label": "Intensidade",
				"value": 1.5,
				"min": 0,
				"max": 4,
				"step": 0.1,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "fade_power",
				"label": "Fade nas pontas",
				"value": 0.9,
				"min": 0,
				"max": 4,
				"step": 0.1,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "glow_radius",
				"label": "Raio halo",
				"value": 17,
				"min": 0,
				"max": 40,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "line_thickness",
				"label": "Espessura",
				"value": 3,
				"min": 1,
				"max": 10,
				"step": 0.5,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "pulsing",
				"label": "Pulsar",
				"value": true,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "flow_speed",
				"label": "Fluxo do noise",
				"value": 0.22,
				"min": 0,
				"max": 2,
				"step": 0.05,
				"target": "target"
			}
		]
	},
	{
		"key": "curved-panel",
		"title": "CurvedPanel · máscara",
		"description": "Recorte real dos filhos do slot content; overlay fora da máscara.",
		"sample": "gallery:demo-curved-panel",
		"controls": [
			{
				"kind": "toggle",
				"prop": "clip_enabled",
				"label": "Recortar conteúdo",
				"value": true,
				"target": "target"
			},
			{
				"kind": "choice",
				"prop": "clip_side",
				"label": "Lado do recorte",
				"options": [
					"right",
					"left"
				],
				"value": "right",
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "intensity",
				"label": "Intensidade borda",
				"value": 1.5,
				"min": 0,
				"max": 4,
				"step": 0.1,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "glow_radius",
				"label": "Raio halo",
				"value": 13,
				"min": 0,
				"max": 30,
				"step": 1,
				"target": "target"
			},
			{
				"kind": "range",
				"prop": "line_thickness",
				"label": "Espessura",
				"value": 2,
				"min": 0,
				"max": 10,
				"step": 0.5,
				"target": "target"
			},
			{
				"kind": "toggle",
				"prop": "pulsing",
				"label": "Pulsar",
				"value": true,
				"target": "target"
			}
		]
	}
]

var _assets: ModAssetRegistry
var _styles: UIStyleRegistry
var _components: UIComponentRegistry
var _animations: UIAnimationRegistry
var _catalog: UIPremadeCatalog
var _host: UIRootHost
var _app: UIComponentInstance
var _status: UIComponentInstance
var _sections_mount: Control
var _section_mounts: Dictionary = {}
var _samples: Dictionary = {}
var _instances: Array[UIComponentInstance] = []
var _modal_dialog: UIComponentInstance
var _modal_wrapper: Control
var _modal_open_inspector: UIComponentInstance
var _modal_syncing := false
var _modal_options := {"title": "Modal em Lua", "closeable": true, "draggable": false}


func _ready() -> void:
	if not _prepare_assets() or not _initialize_catalog():
		return
	_host = UIRootHost.new()
	add_child(_host)
	_app = _spawn("gallery:app")
	if _app == null:
		return
	_host.screen_root.add_child(_app.root)
	_app.root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sections := _named(_app, "sections")
	_sections_mount = sections.get_slot() if sections != null else null
	_status = _named(_app, "status")
	if _sections_mount == null:
		push_error("Gallery: o template Lua não expõe a região sections.")
		return
	for i in range(DEMOS.size()):
		_build_section(i)


func _initialize_catalog() -> bool:
	var manifest := ModManifest.new()
	manifest.id = "gallery"
	manifest.version = "1.0.0"
	manifest.root_path = ASSET_ROOT
	var manifests: Array[ModManifest] = [manifest]
	_assets = ModAssetRegistry.new()
	_assets.configure(manifests)
	_styles = UIStyleRegistry.new()
	_styles.texture_resolver = Callable(_assets, "get_texture")
	_styles.sound_resolver = Callable(_assets, "get_sound")
	_components = UIComponentRegistry.new()
	_components.style_registry = _styles
	_animations = UIAnimationRegistry.new()
	_components.animation_registry = _animations
	_catalog = UIPremadeCatalog.new(_assets)
	if not _catalog.install(_components, _styles):
		push_error("Gallery: catálogo de premades: %s" % str(_catalog.errors))
		return false

	var state := ContentState.new(ContentTypeRegistry.new(), _components, ["gallery"])
	state.start({}, {"gallery": "1.0.0"})
	var files: Array[String] = []
	var folder := DirAccess.open(LUA_PAGES)
	if folder == null:
		push_error("Gallery: pasta Lua não encontrada: " + LUA_PAGES)
		return false
	for _name in folder.get_files():
		if _name.ends_with(".lua"):
			files.append(_name)
	files.sort()
	for _name in files:
		var path := LUA_PAGES.path_join(_name)
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null or not state.execute(file.get_as_text(), "gallery", path):
			push_error("Gallery: falha ao registrar '%s': %s" % [path, str(state.get_errors())])
			state.close()
			return false
	if state.finish() == null:
		push_error("Gallery: Content Stage: %s" % str(state.get_errors()))
		return false
	if not _styles.finalize() or not _animations.finalize() or not _components.finalize():
		push_error("Gallery: erro ao finalizar registries. Style=%s, Animation=%s, Component=%s" % [str(_styles.errors), str(_animations.errors), str(_components.errors)])
		return false
	return true


func _prepare_assets() -> bool:
	var directory := ProjectSettings.globalize_path(ASSET_DIRECTORY)
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		push_error("Gallery: não foi possível criar o diretório de assets.")
		return false
	var sheet := Image.create_empty(128, 32, false, Image.FORMAT_RGBA8)
	sheet.fill(Color.TRANSPARENT)
	var colors := [Color("#77C8FF"), Color("#A38AFF"), Color("#FFD178"), Color("#77E3AD")]
	for i in range(4):
		sheet.fill_rect(Rect2i(i * 32 + 4, 4, 24, 24), colors[i])
	var icon := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	icon.fill(Color.TRANSPARENT)
	icon.fill_rect(Rect2i(4, 4, 24, 24), Color("#88C9F0"))
	icon.fill_rect(Rect2i(10, 10, 12, 12), Color("#1A304A"))
	for _name in ["sprite_sheet.png", "icon.png"]:
		var image: Image = sheet if _name == "sprite_sheet.png" else icon
		if image.save_png(ASSET_DIRECTORY.path_join(_name)) != OK:
			push_error("Gallery: não foi possível criar '%s'." % _name)
			return false
	for _name in ["noise.png", "smoke.png"]:
		var src := ProjectSettings.globalize_path("res://example/premade_gallery/assets/" + _name)
		var dst := ProjectSettings.globalize_path(ASSET_DIRECTORY.path_join(_name))
		if DirAccess.copy_absolute(src, dst) != OK:
			push_error("Gallery: não foi possível copiar o asset '%s'." % _name)
			return false
	return true


func _spawn(id: String, props: Dictionary = {}) -> UIComponentInstance:
	_components.errors.clear()
	var instance := _components.instantiate_component(id, props, true)
	if instance == null:
		push_error("Gallery: não foi possível criar '%s': %s" % [id, str(_components.errors)])
	else:
		_instances.append(instance)
	return instance


func _named(_owner: UIComponentInstance, _name: String) -> UIComponentInstance:
	if _owner == null:
		return null
	return _owner._named_children.get(_name) as UIComponentInstance


func _build_section(index: int) -> void:
	var data: Dictionary = DEMOS[index]
	var section := _spawn("gallery:section", {"title": data["title"], "description": data["description"]})
	if section == null:
		return
	_sections_mount.add_child(section.root)
	var preview := _named(section, "preview")
	var inspector := _named(section, "controls")
	if preview == null or inspector == null:
		push_error("Gallery: section não definiu os dois slots esperados.")
		return
	var preview_mount := preview.get_slot()
	var inspector_mount := inspector.get_slot()
	_section_mounts[index] = preview_mount
	_switch_preview(index, data["sample"])
	for control_data in data["controls"]:
		_add_inspector_control(index, inspector_mount, control_data)


func _switch_preview(index: int, id: String) -> void:
	var mount := _section_mounts.get(index) as Control
	if mount == null:
		return
	var prior := _samples.get(index) as UIComponentInstance
	if prior != null and is_instance_valid(prior.root):
		prior.clear_callbacks()
		mount.remove_child(prior.root)
		prior.root.queue_free()
		_instances.erase(prior)
	var instance := _spawn(id)
	if instance == null:
		return
	mount.add_child(instance.root)
	_samples[index] = instance
	if DEMOS[index]["key"] == "modal":
		var launcher := _named(instance, "target")
		if launcher != null:
			launcher.on_event(&"pressed", Callable(self, "_open_demo_modal"))
	if DEMOS[index]["key"] == "drag-container":
		var draggable := _named(instance, "target")
		if draggable != null:
			draggable.update({"payload": {"id": "gallery:drag", "quantity": 1}})
	if DEMOS[index]["key"] == "context-menu":
		var launcher := _named(instance, "launcher")
		var context := _named(instance, "target")
		if launcher != null and context != null:
			launcher.on_event(&"pressed", Callable(self, "_open_context_menu").bind(launcher, context))
	if DEMOS[index]["key"] == "shader-overlay":
		var button := _named(instance, "button")
		var overlay := _named(instance, "target")
		if button != null and overlay != null:
			button.on_event(&"mouse_entered", Callable(self, "_on_shader_hover").bind(overlay, true))
			button.on_event(&"mouse_exited", Callable(self, "_on_shader_hover").bind(overlay, false))
	_bind_feedback(index, instance)


func _open_demo_modal(_event: Dictionary = {}) -> void:
	if _modal_wrapper != null and is_instance_valid(_modal_wrapper):
		return
	_modal_dialog = _spawn("gallery:modal-window", _modal_options)
	if _modal_dialog == null:
		return
	_modal_dialog.on_event(&"close_requested", Callable(self, "_close_demo_modal"))
	_modal_dialog.on_event(&"cancel", Callable(self, "_close_demo_modal"))
	_modal_wrapper = _host.mount_component(_modal_dialog.root, "modal", true, null, Control.MOUSE_FILTER_STOP)
	if _modal_wrapper == null:
		push_error("Gallery modal: falha ao montar janela na camada modal.")
		_close_demo_modal()
		return
	var backdrop := _modal_wrapper.get_node_or_null("Backdrop") as Control
	if backdrop != null:
		backdrop.gui_input.connect(_on_modal_backdrop_input)
	_sync_modal_toggle(true)
	_set_status("Modal aberto na camada de modais.")


func _on_modal_backdrop_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_close_demo_modal()


func _unhandled_key_input(event: InputEvent) -> void:
	if _modal_dialog != null and event.is_action_pressed("ui_cancel"):
		_close_demo_modal()
		get_viewport().set_input_as_handled()


func _close_demo_modal(_event: Dictionary = {}) -> void:
	if _modal_dialog != null:
		_modal_dialog.clear_callbacks()
		_instances.erase(_modal_dialog)
		if _modal_wrapper != null and is_instance_valid(_modal_wrapper):
			_modal_wrapper.queue_free()
		elif is_instance_valid(_modal_dialog.root):
			_modal_dialog.root.queue_free()
	_modal_dialog = null
	_modal_wrapper = null
	_sync_modal_toggle(false)
	_set_status("Modal fechado.")


func _sync_modal_toggle(opened: bool) -> void:
	if _modal_open_inspector == null or not is_instance_valid(_modal_open_inspector.root):
		return
	_modal_syncing = true
	_modal_open_inspector.update({"checked": opened})
	_modal_syncing = false


func _open_context_menu(_event: Dictionary, launcher: UIComponentInstance, context: UIComponentInstance) -> void:
	if launcher == null or context == null or not is_instance_valid(context.root):
		return
	if context.content_root is UIComponentContextMenu:
		(context.content_root as UIComponentContextMenu).open_anchored(launcher.content_root)


func _on_shader_hover(_event: Dictionary, overlay: UIComponentInstance, entered: bool) -> void:
	if overlay == null or not is_instance_valid(overlay.root):
		return
	overlay.update({"activation": 1.0 if entered else 0.12})


func _bind_feedback(index: int, sample: UIComponentInstance) -> void:
	var target := _named(sample, "target")
	if target == null:
		return
	var def := _components.get_definition(target.component_id)
	if def == null:
		return
	for _name in ["pressed", "toggled", "value_changed", "item_selected", "text_submitted", "activated", "item_dropped"]:
		if def.events.has(StringName(_name)):
			target.on_event(StringName(_name), Callable(self, "_on_sample_event").bind(index, _name))


func _on_sample_event(event: Dictionary, index: int, _name: String) -> void:
	var args: Array = event.get("arguments", [])
	var value := ": " + str(args[0]) if not args.is_empty() else ""
	_set_status("%s · %s%s" % [DEMOS[index]["title"], _name, value])


func _add_inspector_control(index: int, parent: Control, control_data: Dictionary) -> void:
	var kind: String = control_data["kind"]
	var props: Dictionary = {"label": control_data["label"]}
	var template := ""
	match kind:
		"range":
			template = "gallery:range-control"
			props.merge({"min": float(control_data["min"]), "max": float(control_data["max"]), "step": float(control_data["step"]), "value": float(control_data["value"]), "readout": _display_value(control_data["value"])})
		"toggle":
			template = "gallery:toggle-control"
			props["checked"] = bool(control_data["value"])
		"choice":
			template = "gallery:choice-control"
			props["options"] = control_data["options"]
			props["selected"] = control_data["options"].find(control_data["value"])
		"text":
			template = "gallery:text-control"
			props["value"] = str(control_data["value"])
		_:
			return
	var instance := _spawn(template, props)
	if instance == null:
		return
	parent.add_child(instance.root)
	if DEMOS[index]["key"] == "modal" and str(control_data["prop"]) == "open":
		_modal_open_inspector = instance
	instance.on_event(&"changed", Callable(self, "_on_inspector_change").bind(index, control_data, instance))


func _on_inspector_change(event: Dictionary, index: int, config: Dictionary, inspector: UIComponentInstance) -> void:
	var args: Array = event.get("arguments", [])
	if args.is_empty():
		return
	var raw: Variant = args[0]
	var value: Variant = raw
	match String(config["kind"]):
		"range":
			value = float(raw)
			if is_equal_approx(float(config["step"]), roundf(float(config["step"]))) and is_equal_approx(float(config["min"]), roundf(float(config["min"]))):
				value = int(roundf(value))
			var readout := _named(inspector, "readout")
			if readout != null:
				readout.update({"text": _display_value(value)})
		"choice":
			var options: Array = config["options"]
			var selected := int(raw)
			if selected < 0 or selected >= options.size():
				return
			value = options[selected]
			match String(config.get("convert", "")):
				"color": value = Color.from_string(str(value), Color.WHITE)
				"variant":
					var variants: Dictionary = DEMOS[index].get("variants", {})
					var id := str(variants.get(str(value), ""))
					if not id.is_empty():
						_switch_preview(index, id)
						_set_status("%s · %s" % [DEMOS[index]["title"], str(value)])
					return
		"toggle": value = bool(raw)
		"text": value = str(raw)
	if DEMOS[index]["key"] == "modal":
		if _modal_syncing:
			return
		var setting_name := String(config["prop"])
		if setting_name == "open":
			if value:
				_open_demo_modal()
			else:
				_close_demo_modal()
			return
		_modal_options[setting_name] = value
		if _modal_dialog != null and is_instance_valid(_modal_dialog.root):
			_modal_dialog.update({setting_name: value})
		_set_status("Modal · %s = %s" % [setting_name, _display_value(value)])
		return
	var sample := _samples.get(index) as UIComponentInstance
	var target := _named(sample, str(config.get("target", "target")))
	if target == null or not is_instance_valid(target.root):
		return
	var property_name: String = config["prop"]
	_components.errors.clear()
	if not target.update({property_name: value}):
		_set_status("Falha em %s.%s: %s" % [target.component_id, property_name, str(_components.errors)])
		return
	_set_status("%s · %s = %s" % [DEMOS[index]["title"], property_name, _display_value(value)])


func _display_value(value: Variant) -> String:
	if value is float:
		return "%.2f" % float(value)
	if value is Color:
		return (value as Color).to_html(true)
	return str(value)


func _exit_tree() -> void:
	for instance in _instances:
		if instance != null:
			instance.clear_callbacks()
	_instances.clear()


func _set_status(value: String) -> void:
	if _status != null and is_instance_valid(_status.root):
		_status.update({"text": value})
