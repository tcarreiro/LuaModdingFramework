local function define(name, data)
	assert(UI.define_component("gallery:" .. name, data), "Template inválido: " .. name)
end
local function bind(name) return {["$prop"] = name} end
local function node(id, props, children, name, slot)
	local result = {component=id}
	if props then result.props=props end
	if children then result.children=children end
	if name then result.name=name end
	if slot then result.slot=slot end
	return result
end

define("app", {
	tree=node("ui:div",{style="gallery:page",direction="vertical"},{
		node("ui:div",{style="gallery:header",direction="vertical"},{
			node("ui:label",{text="LUA MODDER · COMPONENT LAB",style="gallery:brand"}),
			node("ui:label",{text="Galeria declarativa em Lua: ajuste valores ao vivo e experimente os premades.  ·  Div organiza; Stack sobrepõe.",style="gallery:intro",autowrap=true})
		}),
		node("ui:scroll",{style="gallery:body-scroll",direction="vertical",vertical_scroll="auto",horizontal_scroll="disabled"},{
			node("ui:div",{style="gallery:sections",direction="vertical"},nil,"sections")
		}),
		node("ui:div",{style="gallery:status-bar",direction="horizontal"},{
			node("ui:label",{text="Pronto: interaja com as demonstrações.",style="gallery:status-text"},nil,"status")
		})
	})
})

define("section", {
	properties={title={type="string",default="Componente"},description={type="string",default=""}},
	tree=node("ui:div",{style="gallery:section",direction="vertical"},{
		node("ui:label",{text=bind("title"),style="gallery:section-title"}),
		node("ui:label",{text=bind("description"),style="gallery:section-desc",autowrap=true}),
		node("ui:div",{style="gallery:section-row",direction="horizontal"},{
			node("ui:div",{style="gallery:preview-pane",direction="vertical"},nil,"preview"),
			node("ui:div",{style="gallery:inspector",direction="vertical"},{
				node("ui:label",{text="AJUSTES EM TEMPO REAL",style="gallery:inspector-heading"}),
				node("ui:div",{style="gallery:control",direction="vertical"},nil,"controls")
			})
		})
	})
})

define("range-control", {
	properties={label={type="string",default="Valor"},readout={type="string",default=""},min={type="float",default=0.0},max={type="float",default=100.0},step={type="float",default=1.0},value={type="float",default=0.0}},
	tree=node("ui:div",{style="gallery:control",direction="vertical"},{
		node("ui:div",{style="gallery:control-head",direction="horizontal"},{
			node("ui:label",{text=bind("label"),style="gallery:inspector-label"}),
			node("ui:label",{text=bind("readout"),style="gallery:readout"},nil,"readout")
		}),
		node("ui:slider",{min=bind("min"),max=bind("max"),step=bind("step"),value=bind("value"),style="gallery:control-input"},nil,"input")
	}),
	events={changed={source="input",event="value_changed"}}
})

define("toggle-control", {
	properties={label={type="string",default="Ativo"},checked={type="bool",default=false}},
	tree=node("ui:div",{style="gallery:control",direction="vertical"},{
		node("ui:toggle",{label=bind("label"),checked=bind("checked")},nil,"input")
	}),
	events={changed={source="input",event="toggled"}}
})

define("choice-control", {
	properties={label={type="string",default="Opção"},options={type="array",default={"A","B"}},selected={type="int",default=0}},
	tree=node("ui:div",{style="gallery:control",direction="vertical"},{
		node("ui:label",{text=bind("label"),style="gallery:inspector-label"}),
		node("ui:dropdown",{options=bind("options"),selected=bind("selected"),style="gallery:control-input"},nil,"input")
	}),
	events={changed={source="input",event="item_selected"}}
})

define("text-control", {
	properties={label={type="string",default="Texto"},value={type="string",default=""}},
	tree=node("ui:div",{style="gallery:control",direction="vertical"},{
		node("ui:label",{text=bind("label"),style="gallery:inspector-label"}),
		node("ui:text-input",{text=bind("value"),style="gallery:control-input"},nil,"input")
	}),
	events={changed={source="input",event="text_changed"}}
})

define("action-control", {
	properties={label={type="string",default="Executar"}},
	tree=node("ui:div",{style="gallery:control",direction="vertical"},{node("ui:button",{label=bind("label"),style="gallery:demo-button"},nil,"input")}),
	events={clicked={source="input",event="pressed"}}
})
