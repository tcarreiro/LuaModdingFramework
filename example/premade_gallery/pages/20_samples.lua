-- Amostras declarativas; nenhuma montagem de interface é feita em GDScript.
local function define(name, tree)
	assert(UI.define_component("gallery:demo-" .. name, {
		tree={component="ui:div",props={style="gallery:preview-root",direction="vertical"},children={tree}}
	}), "Amostra inválida: " .. name)
end
local function N(id, props, children, name, slot)
	local n={component=id}
	if props then n.props=props end
	if children then n.children=children end
	if name then n.name=name end
	if slot then n.slot=slot end
	return n
end
local function label(text, style) return N("ui:label",{text=text,style=style or "gallery:demo-text"}) end

-- Premades básicos

define("label",N("ui:label",{text="Texto de demonstração",style="gallery:demo-text",autowrap=true},nil,"target"))
define("div",N("ui:div",{direction="horizontal",style="gallery:demo-panel"},{label("Primeiro"),label("Segundo")},"target"))
define("button",N("ui:button",{label="INICIAR EXPEDIÇÃO",style="gallery:demo-button"},nil,"target"))
define("checkbox",N("ui:checkbox",{label="Receber notificações",checked=true},nil,"target"))
define("dropdown",N("ui:dropdown",{options={"Básico","Avançado","Especialista"},selected=1,style="gallery:demo-wide"},nil,"target"))
define("sprite",N("ui:sprite",{texture="gallery:ui/sprite_sheet.png",hframes=4,vframes=1,frame_count=4,fps=5.0,playing=true,style="gallery:demo-sprite"},nil,"target"))
define("grid",N("ui:grid",{columns=3,style="gallery:demo-wide"},{
	N("ui:label",{text="01",background_color="#294563",padding=12}),
	N("ui:label",{text="02",background_color="#365171",padding=12}),
	N("ui:label",{text="03",background_color="#294563",padding=12}),
	N("ui:label",{text="04",background_color="#365171",padding=12}),
	N("ui:label",{text="05",background_color="#294563",padding=12}),
	N("ui:label",{text="06",background_color="#365171",padding=12})
},"target"))
define("stack",N("ui:stack",{style="gallery:demo-stack"},{
	N("ui:div",{background_color="#29415E",border_radius=12,padding=16,stretch_x="expand_fill",stretch_y="expand_fill"}),
	N("ui:label",{text="CAMADAS SUPERPOSTAS",font_color="#FFF1C6",font_size=20,justify_self="center",align_self="center"}),
	N("ui:button",{label="Interativo",style="gallery:demo-button",justify_self="center",align_self="end",translate={x=0,y=-12}},nil,"target")
}))
define("scroll",N("ui:scroll",{style="gallery:demo-high",direction="vertical",horizontal_scroll="disabled",vertical_scroll="auto"},{
	label("A · Elemento"),label("B · Elemento"),label("C · Elemento"),label("D · Elemento"),label("E · Elemento"),label("F · Elemento"),label("G · Elemento")
},"target"))
define("text-input",N("ui:text-input",{text="Olá, Godot!",placeholder="Digite aqui",style="gallery:demo-wide"},nil,"target"))
-- O lançamento fica na seção; a janela de verdade é instanciada na camada modal do UIRootHost.
define("modal",N("ui:button",{label="Abrir modal",style="gallery:demo-button"},nil,"target"))
assert(UI.define_component("gallery:modal-window", {
	properties = {
		title={type="string",default="Modal em Lua"},
		closeable={type="bool",default=true},
		draggable={type="bool",default=false}
	},
	tree=N("ui:modal",{
		title={["$prop"]="title"},closeable={["$prop"]="closeable"},
		draggable={["$prop"]="draggable"},style="gallery:demo-modal-window"
	},{
		N("ui:label",{text="Janela na camada modal, com backdrop real. Feche pelo X, pelo botão abaixo, clicando fora ou usando Esc.",style="gallery:modal-text",autowrap=true}),
		N("ui:button",{label="Fechar modal",style="gallery:demo-button"},nil,"close")
	}),
	events = {
		close_requested={source="$root",event="close_requested"},
		cancel={source="close",event="pressed"}
	}
}),"Não foi possível definir o modal da Gallery")
define("slider",N("ui:slider",{min=0.0,max=100.0,value=35.0,step=1.0,style="gallery:demo-wide"},nil,"target"))
define("progress-bar",N("ui:progress-bar",{min=0.0,max=100.0,value=65.0,style="gallery:demo-wide"},nil,"target"))
define("toggle",N("ui:toggle",{label="Habilitar efeitos",checked=true},nil,"target"))
define("separator",N("ui:separator",{direction="horizontal",thickness=3.0,style="gallery:demo-divider"},nil,"target"))
define("radio-button",N("ui:div",{direction="horizontal",style="gallery:demo-row"},{
	N("ui:radio-button",{label="Fácil",group="gallery:radio",checked=true},nil,"target"),
	N("ui:radio-button",{label="Normal",group="gallery:radio"}),
	N("ui:radio-button",{label="Difícil",group="gallery:radio"})
}))
define("tabs",N("ui:tabs",{tabs={"Visão geral","Ajustes"},selected_tab=0,style="gallery:demo-high"},{
	N("ui:div",{style="gallery:demo-panel"},{label("Painel da primeira aba")}),
	N("ui:div",{style="gallery:demo-panel"},{label("Painel da segunda aba")})
},"target"))
define("tooltip",N("ui:tooltip",{text="Tooltip gerenciado pelo premade",style="gallery:demo-tooltip"},{N("ui:button",{label="Passe o mouse",style="gallery:demo-button"})},"target"))
define("list",N("ui:list",{options={"Bronze","Ferro","Prata","Ouro","Cristal"},selected=1,columns=1,style="gallery:demo-list"},nil,"target"))
define("drag-container",N("ui:drag-container",{can_drag=true,can_receive=true,style="gallery:demo-slot"},{N("ui:button",{label="Arraste-me",style="gallery:demo-button"})},"target"))
define("context-menu",N("ui:div",{style="gallery:demo-column",direction="vertical"},{
	N("ui:button",{label="Abrir menu contextual",style="gallery:demo-button"},nil,"launcher"),
	N("ui:context-menu",{options={"Editar","Duplicar","Excluir"},close_on_select=false,style="gallery:demo-list"},nil,"target")
}))
define("color-picker",N("ui:color-picker",{},nil,"target"))
define("spin-box",N("ui:spin-box",{min=0.0,max=100.0,value=25.0,step=1.0,prefix="Nível ",style="gallery:demo-wide"},nil,"target"))
define("tree",N("ui:tree",{items={"Inventário","Equipamentos","Consumíveis","Material"},hide_root=true,style="gallery:demo-list"},nil,"target"))
define("text-area",N("ui:text-area",{text="Você pode editar várias linhas.\nModifique as propriedades ao lado.",wrap=true,style="gallery:demo-textarea"},nil,"target"))
define("rich-text",N("ui:rich-text",{text="[b]RichText[/b] com [color=#8BE7FF]BBCode[/color] e links.",bbcode=true,fit_content=true,style="gallery:demo-rich"},nil,"target"))
define("accordion",N("ui:accordion",{title="Detalhes da expedição",expanded=true,style="gallery:demo-accordion"},{label("Os descendentes ocupam o slot interno."),label("Outro conteúdo em Lua.")},"target"))
define("split-container",N("ui:split-container",{split_offset=0,style="gallery:demo-split"},{
	N("ui:div",{style="gallery:demo-panel"},{label("Painel esquerdo")},nil,"first"),
	N("ui:div",{style="gallery:demo-panel"},{label("Painel direito")},nil,"second")
},"target"))
define("texture-button",N("ui:texture-button",{texture="gallery:ui/icon.png",texture_hover="gallery:ui/icon.png",style="gallery:demo-sprite"},nil,"target"))
define("file-dialog",N("ui:file-dialog",{label="Abrir arquivo",title="Escolha um arquivo",access="user_data",file_mode="open_file"},nil,"target"))
define("item-slot",N("ui:item_slot",{selected=true,slot_id="gallery-01",style="gallery:demo-slot"},{label("01")},"target"))

-- Demonstrações gráficas com assets do ModAssetRegistry.
define("particles",N("ui:stack",{style="gallery:fx-stack"},{
	-- A primeira camada define a área do Stack: EXATAMENTE as dimensões do botão.
	N("ui:particles",{preset="ui:smoke",texture="gallery:ui/smoke.png",emitting=true,one_shot=false,amount=40,lifetime=1.5,initial_velocity_min=10.0,initial_velocity_max=22.0,scale_min=0.12,scale_max=0.52,color="#73D7FF",emission_width=0.62,emission_height=0.04,position_x=0.5,position_y=0.90,style="gallery:fx-particles"},nil,"target"),
	N("ui:button",{label="Partículas atrás do botão",style="gallery:fx-button"})
}))
define("shader-overlay",N("ui:stack",{style="gallery:fx-stack"},{
	-- Primeiro filho define a caixa: o botão tem geometria definida pelo próprio StyleBox.
	N("ui:button",{label="BRILHO SDF",style="gallery:fx-button"},nil,"button"),
	-- Camada seguinte maior e centralizada: 18px extras em cada lado.
	-- corner_radius=-1 deriva o raio do StyleBox normal do botão.
	N("ui:shader-overlay",{material_id="ui:sdf-border",noise_texture="gallery:ui/noise.png",activation=1.0,outset=18.0,corner_radius=-1.0,inner_width=30.0,outer_width=12.0,intensity=1.2,justify_self="center",align_self="center",style="gallery:fx-overlay"},nil,"target")
}))
define("gradient-separator",N("ui:gradient-separator",{direction="horizontal",color="#73D7FF",glow=true,thickness=3.0,glow_radius=12.0,intensity=1.5,pulsing=true,style="gallery:demo-glow-separator"},nil,"target"))
define("background-gradient",N("ui:div",{style="gallery:demo-gradient-blue",direction="vertical"},{label("Gradiente linear · centro luminoso")},"target"))
define("background-gradient-gold",N("ui:div",{style="gallery:demo-gradient-gold",direction="vertical"},{label("Gradiente linear dourado")},"target"))
define("background-gradient-radial",N("ui:div",{style="gallery:demo-gradient-radial",direction="vertical"},{label("Gradiente radial")},"target"))
define("path",N("ui:path",{bezier={0.04,0.80,0.25,0.05,0.75,0.92,0.96,0.20},samples=64,noise_texture="gallery:ui/noise.png",glow_color="#D1A5FF",line_thickness=3.0,glow_radius=17.0,intensity=1.5,fade_power=0.9,pulsing=true,style="gallery:demo-path"},nil,"target"))
define("curved-panel",N("ui:curved-panel",{bezier={0.34,0.0,0.07,0.32,0.06,0.69,0.34,1.0},samples=56,clip_side="right",clip_enabled=true,background_material="ui:panel-gradient",border_material="ui:path-glow",border_color="#88D9FF",noise_texture="gallery:ui/noise.png",glow_radius=13.0,intensity=1.5,style="gallery:demo-curved-panel"},{
	N("ui:div",{direction="vertical",padding_left=125,padding_top=34,stretch_x="expand_fill",stretch_y="expand_fill",gap=14},{
		label("CONTEÚDO RECORTADO"),N("ui:button",{label="Jogar",style="gallery:demo-button"})
	},nil,"content"),
	N("ui:label",{text="Overlay não recortado",font_color="#C8E9FF",font_size=13,justify_self="end",align_self="end",translate={x=-12,y=-10}},nil,nil,"overlay")
},"target"))
