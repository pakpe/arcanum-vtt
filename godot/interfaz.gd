extends RefCounted

const ORO := Color("f2c88c")
const MENTA := Color("79dfcc")
const HUMO := Color("a2acc1")
const PAPEL := Color("edf1fa")
const BARRA := Color("111420")
const PANEL := Color("191d2d")
const LINEA := Color("33394e")
const ACCIONES := {
	"actors":["Personajes","M15 21v-2a5 5 0 0 0-5-5H7a5 5 0 0 0-5 5v2 M12.5 7.5a4 4 0 1 1-8 0a4 4 0 1 1 8 0 M16 4a4 4 0 0 1 0 7.5 M17 14a6 6 0 0 1 5 6v1"],
	"maps":["Mapas","M2 6l7-3 6 3 7-3v15l-7 3-6-3-7 3z M9 3v15 M15 6v15"],
	"grid":["Cuadrícula","M3 3h18v18H3z M9 3v18 M15 3v18 M3 9h18 M3 15h18"],
	"grupo":["Grupo y viajes","M2 4L8 2L16 5L22 3V20L16 22L8 19L2 21Z M8 2V19 M16 5V22 M4 12H20 M17 9L20 12L17 15"],
	"medir":["Mediciones","M2 16L16 2l6 6L8 22z M6 12l3 3 M9 9l2 2 M12 6l3 3 M15 3l2 2"],
	"encuentros":["Encuentros","M4 22V3M4 4Q8 1 13 4T21 4V15Q17 18 13 15T4 15M9 7L15 13M15 7L9 13"],
	"eventos":["Eventos","M12 2L14 9L21 12L14 15L12 22L10 15L3 12L10 9Z"],
	"mercado":["Mercado mágico","M8 2H16 M10 2V9L4 18Q2 22 7 22H17Q22 22 20 18L14 9V2 M7 14Q10 12 13 14T18 14 M10 18H11 M14 17H15"],
	"combate":["Combate","M3 3l4 1 10 11-2 2L4 7z M14 18l4-4 M16 16l5 5 M21 3l-4 1-3.5 4 M21 3l-1 4-4 4 M9 14l-2 2 M6 14l4 4 M8 16l-5 5"],
	"magia":["Magia","M10 3l2.4 6.6L19 12l-6.6 2.4L10 21l-2.4-6.6L1 12l6.6-2.4z M19 2v6 M16 5h6 M20 16v5 M17.5 18.5h5"],
	"estados":["Estados","M12 21L3.5 12A5.7 5.7 0 0 1 12 4.7A5.7 5.7 0 0 1 20.5 12z M2 12h5l2-4 4 8 2-4h7"],
	"recursos":["Recursos","M8 2h8 M10 2v7L4 18q-2 4 3 4h10q5 0 3-4l-6-9V2 M7 14q3-2 5 0t5 0 M10 18h.3"],
	"capas":["Capas","M2 7l10-5 10 5-10 5z M2 12l10 5 10-5 M2 17l10 5 10-5"],
	"efectos":["Efectos","M12 2l3 7 7 3-7 3-3 7-3-7-7-3 7-3z M3 3l3 3 M18 18l3 3 M21 3l-3 3 M6 18l-3 3"],
	"luz":["Iluminación","M12 2c1 6-6 7-3 12 2-1 4-3 5-6 3 2 6 5 5 9a7.5 7.5 0 0 1-14-2c0-4 2-7 7-13z M12 15q-5 6 0 7 5-1 0-7z"],
	"niebla":["Niebla de guerra","M3 12a4 4 0 0 1 3-6 6.2 6.2 0 0 1 12 2 4 4 0 0 1 3 4 M2 15h13 M18 15h4 M5 19h15 M2 22h9"],
	"mezcla":["Mezcla de audio","M5 3v5 M5 14v7 M12 3v11 M12 20v1 M19 3v2 M19 11v10 M2 8h6v6H2z M9 14h6v6H9z M16 5h6v6h-6z"],
	"diario":["Diario de campaña","M4 3H20V21H4z M8 2V6 M16 2V6 M4 9H20 M8 13H16 M8 17H16"],
	"cronicas":["Crónicas","M12 6Q7 2 2 4v15q5-2 10 2 5-4 10-2V4q-5-2-10 2v15 M5 8l4 1 M5 12l4 1 M15 9l4-1 M15 13l4-1"],
	"visor":["Jugadores","M2 4h20v13H2z M12 17v4 M7 21h10 M9 8l6 3-6 3z"],
	"partida":["Partida","M4 3h13l4 4v14H3V3z M7 3v6h9V3 M7 21v-8h10v8 M13 6h.2"]
}
const SIMBOLOS := {
	"logo":"M16 1L30 9v14l-14 8-14-8V9z M2 23L16 5l14 18H2 M9 23l7 8 7-8 M2 9l14-4 14 4 M11 17l5-5 5 5-5 5z",
	"buscar":"M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0 M15 15l6 6",
	"fit":"M3 9V3h6 M15 3h6v6 M21 15v6h-6 M9 21H3v-6 M9 12h6 M12 9v6",
	"mas":"M5 12h14 M12 5v14","menos":"M5 12h14",
	"flecha":"M8 5l7 7-7 7",
	"escudo":"M12 2l9 4v6c0 5-5 8-9 10-4-2-9-5-9-10V6z",
	"punto":"M12 3l8 9-8 9-8-9z",
	"accion_agregar":"M12 3v18 M3 12h18",
	"accion_quitar":"M4 6h16 M9 3h6 M7 6l1 15h8l1-15 M10 10v7 M14 10v7",
	"accion_guardar":"M4 3h13l4 4v14H3V3z M7 3v6h9V3 M7 21v-8h10v8",
	"accion_editar":"M4 20l4-1L20 7l-3-3L5 16z M14 7l3 3",
	"accion_copiar":"M8 8h12v13H8z M4 16V3h12v3",
	"accion_volver":"M10 5l-7 7 7 7 M4 12h16",
	"accion_avanzar":"M14 5l7 7-7 7 M20 12H4",
	"accion_ver":"M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z M15 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0",
	"accion_configurar":"M12 3v3 M12 18v3 M3 12h3 M18 12h3 M5.5 5.5l2 2 M16.5 16.5l2 2 M18.5 5.5l-2 2 M7.5 16.5l-2 2 M16 12a4 4 0 1 1-8 0 4 4 0 0 1 8 0",
	"accion_reproducir":"M7 4l13 8-13 8z",
	"accion_pausa":"M7 4h3v16H7z M14 4h3v16h-3z",
	"accion_dado":"M4 4h16v16H4z M8 8h.1 M12 12h.1 M16 16h.1",
	"accion_confirmar":"M3 12l6 6L21 5",
	"accion_salud":"M12 21L3.5 12A5.7 5.7 0 0 1 12 4.7A5.7 5.7 0 0 1 20.5 12z",
	"accion_chat":"M3 4h18v13H9l-5 4v-4H3z M7 9h10 M7 13h6"
}

var m
var botones := {}
var dock: PanelContainer
var marco_panel := Control.new()
var desplegado := true
var apertura := 1.0
var deslizamiento: Tween
var borde := Control.new()
var plegar: Button
var ancho := 348.0
var arrastrando := false
var recuperar: Button

func mostrar_panel(ver: bool) -> void:
	var cambio := desplegado!=ver
	desplegado = ver
	arrastrando = false
	plegar.text = "»" if ver else "«"
	plegar.tooltip_text = "Ocultar panel derecho" if ver else "Mostrar panel derecho"
	if not cambio: return
	if deslizamiento: deslizamiento.kill()
	var fin := 1.0 if ver else 0.0
	if reducido.button_pressed:
		deslizar(fin)
		return
	deslizamiento = marco_panel.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	deslizamiento.tween_method(deslizar,apertura,fin,0.26*absf(fin-apertura))

func deslizar(valor: float) -> void:
	apertura = valor
	marco_panel.visible = valor>0
	borde.visible = valor>0
	ajustar_panel()

func ajustar_panel() -> void:
	var medida := clampf(ancho,348,maxf(348,m.size.x-680))
	dock.offset_right = medida
	marco_panel.custom_minimum_size.x = roundf(medida*apertura)
	borde.custom_minimum_size.x = roundf(8*apertura)

func mover_borde(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		arrastrando = e.pressed
		if e.double_click:
			ancho = 348
			ajustar_panel()
			arrastrando = false
	elif e is InputEventMouseMotion and arrastrando:
		arrastrando = bool(e.button_mask & MOUSE_BUTTON_MASK_LEFT)
		if arrastrando:
			ancho = clampf(m.size.x-borde.global_position.x-e.position.x-5,348,maxf(348,m.size.x-680))
			ajustar_panel()
var iconos := {}
var activo := ""
var titulo := Label.new()
var contador := Label.new()
var imagen := TextureRect.new()
var lateral := VBoxContainer.new()
var scroll := ScrollContainer.new()
var medir := VBoxContainer.new()
var acceso_red: Button
var chat: Button
var partida := VBoxContainer.new()
var visor := VBoxContainer.new()
var escala := Label.new()
var pista := Label.new()
var info_visor := Label.new()
var sesion := Label.new()
var reducido := CheckBox.new()
var entrada: Tween
var vacio := VBoxContainer.new()
var progreso := 1.0
var pulso: Tween
var guia := Label.new()
var filas := VBoxContainer.new()
var grupos := TabBar.new()
var lista := ScrollContainer.new()
var foco := Panel.new()
var viaje: Tween
var acciones := {}
var marca_mapa := Label.new()

func simbolo(id: String,px := 22) -> Texture2D:
	var llave := id+str(px)
	if not iconos.has(llave):
		var path: String = ACCIONES[id][1] if ACCIONES.has(id) else SIMBOLOS[id]
		var n := 32 if id=="logo" else 24
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d"><path d="%s" fill="none" stroke="white" stroke-width="1.65" stroke-linecap="round" stroke-linejoin="round"/></svg>'%[px,px,n,n,path]
		var img := Image.new()
		img.load_svg_from_string(svg,2.0)
		img.resize(px,px,Image.INTERPOLATE_LANCZOS)
		iconos[llave] = ImageTexture.create_from_image(img)
	return iconos[llave]

# Los formularios del panel comparten el mismo lenguaje visual que la barra lateral.
func icono_boton(texto: String) -> String:
	var t := texto.to_lower().strip_edges()
	for par in [
		["accion_quitar",["borrar","eliminar","quitar","retirar","vaciar","×"]],
		["accion_copiar",["duplicar","copiar","pegar"]],
		["efectos",["fuego","escarcha","veneno","aura","dorado","efecto"]],
		["magia",["lanzar","hechizo","magia","conjuro"]],
		["accion_dado",["tirar","iniciativa","dados"]],
		["accion_guardar",["guardar","grabar","exportar"]],
		["accion_editar",["editar","renombrar","modificar"]],
		["accion_volver",["volver","anterior","deshacer","restaurar","cerrar"]],
		["accion_avanzar",["siguiente","continuar","rehacer"]],
		["accion_agregar",["añadir","agregar","sumar","nuevo","nueva","colocar","crear","+ "]],
		["accion_pausa",["pausar","detener","silenciar"]],
		["accion_reproducir",["reproducir","iniciar","desplegar","abrir","retomar"]],
		["accion_ver",["mostrar","ocultar","revelar","visible","visor","niebla"]],
		["accion_salud",["pg","curar","revivir","estabilizar","descanso","salud"]],
		["accion_chat",["chat","mensaje"]],
		["combate",["atacar","combate","ataque"]],
		["mercado",["mercado","comprar","vender","botín","recompensa"]],
		["grupo",["viajar","grupo","trasladar"]],
		["accion_confirmar",["aplicar","aceptar","confirmar","asignar","éxito"]],
		["accion_configurar",["configurar","ajustar","opciones","permiso"]]
	]:
		for palabra in par[1]:
			if palabra in t: return par[0]
	return ""

func icono_contexto(b: Button) -> String:
	for par in [[m.panel_combate,"combate"],[m.encuentros,"encuentros"],[m.magia,"magia"],
		[m.estados,"estados"],[m.recursos,"recursos"],[m.mercado,"mercado"],
		[m.viajes,"grupo"],[m.eventos,"eventos"],[m.capas,"capas"],
		[m.efectos,"efectos"],[m.panel_luz,"luz"],[m.panel_niebla,"niebla"],
		[m.cronicas,"cronicas"],[m.diario,"diario"],[m.mezcla,"mezcla"],
		[visor,"visor"],[partida,"partida"],[medir,"medir"],[m.ajustes,"grid"]]:
		if par[0].is_ancestor_of(b): return par[1]
	return "actors"

func decorar_boton(nodo: Node) -> void:
	if not is_instance_valid(lateral) or not is_instance_valid(nodo) or not nodo is Button or nodo is OptionButton or nodo is CheckBox or nodo is CheckButton: return
	var b := nodo as Button
	if not lateral.is_ancestor_of(b) or b.text.strip_edges().is_empty(): return
	if b.icon!=null and (not b.has_meta("icono_automatico") or b.get_meta("icono_automatico")!=b.icon): return
	var id := icono_boton(b.text)
	if id.is_empty(): id = icono_contexto(b)
	b.icon = simbolo(id,16)
	b.set_meta("icono_automatico",b.icon)
	if not b.has_theme_color_override("icon_normal_color"): b.add_theme_color_override("icon_normal_color",ORO)
	if not b.has_theme_color_override("icon_disabled_color"): b.add_theme_color_override("icon_disabled_color",HUMO)

func nodo_anadido(nodo: Node) -> void:
	if nodo is Button:
		decorar_boton(nodo)
		call_deferred("decorar_diferido",nodo.get_instance_id())

func decorar_diferido(id: int) -> void:
	var nodo = instance_from_id(id)
	if is_instance_valid(nodo): decorar_boton(nodo)

func columnas(padre: Control,cantidad: int) -> GridContainer:
	var tabla := GridContainer.new()
	tabla.columns = cantidad
	tabla.add_theme_constant_override("h_separation",6)
	tabla.add_theme_constant_override("v_separation",6)
	padre.add_child(tabla)
	m.expandir(tabla)
	return tabla

func caja(color: Color, borde := Color.TRANSPARENT, radio := 8, margen := 7) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = borde
	s.set_border_width_all(1 if borde.a>0 else 0)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(margen)
	return s

func tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 14
	for clase in ["Button","OptionButton","CheckBox","CheckButton"]:
		var plano: bool = clase in ["CheckBox","CheckButton"]
		t.set_stylebox("normal",clase,caja(Color.TRANSPARENT if plano else Color("272d42"),Color.TRANSPARENT if plano else LINEA))
		t.set_stylebox("hover",clase,caja(Color("333c55"),Color("4d5a76")))
		t.set_stylebox("pressed",clase,caja(Color("234044"),Color("468e86")))
		t.set_stylebox("disabled",clase,caja(Color("1e2333"),LINEA))
		t.set_stylebox("focus",clase,caja(Color.TRANSPARENT,Color("79dfcca0"),8,0))
		t.set_color("font_color",clase,PAPEL)
		t.set_color("font_disabled_color",clase,Color("9298aa"))
		t.set_color("font_pressed_color",clase,MENTA)
	t.set_color("font_color","Label",PAPEL)
	t.set_stylebox("normal","LineEdit",caja(Color("101421"),LINEA))
	t.set_stylebox("read_only","LineEdit",caja(Color("1b2030"),LINEA))
	t.set_stylebox("focus","LineEdit",caja(Color.TRANSPARENT,MENTA,8,0))
	for clase in ["ItemList","RichTextLabel","PopupMenu","TooltipPanel","AcceptDialog"]:
		t.set_stylebox("panel",clase,caja(Color("111624"),LINEA,8,6))
	t.set_stylebox("selected","ItemList",caja(Color("254748")))
	t.set_stylebox("selected_focus","ItemList",caja(Color("254748")))
	t.set_stylebox("hover","PopupMenu",caja(Color("284544")))
	t.set_stylebox("normal","RichTextLabel",caja(Color("111624"),LINEA,6,5))
	for k in ["grabber","grabber_highlight","grabber_pressed"]:
		var bar := caja(Color("525c79") if k=="grabber" else MENTA,Color.TRANSPARENT,3,3)
		t.set_stylebox(k,"VScrollBar",bar)
	t.set_stylebox("scroll","VScrollBar",caja(Color.TRANSPARENT,Color.TRANSPARENT,0,3))
	t.set_stylebox("panel","TabContainer",caja(Color("141927"),LINEA,7,9))
	t.set_stylebox("tab_selected","TabContainer",caja(Color("294347"),Color.TRANSPARENT,6,9))
	t.set_stylebox("tab_unselected","TabContainer",caja(Color("212639"),Color.TRANSPARENT,6,9))
	t.set_stylebox("tab_hovered","TabContainer",caja(Color("343b52"),Color.TRANSPARENT,6,9))
	t.set_color("font_selected_color","TabContainer",MENTA)
	t.set_stylebox("slider","HSlider",caja(Color("323a52"),Color.TRANSPARENT,2,2))
	t.set_stylebox("grabber_area","HSlider",caja(MENTA,Color.TRANSPARENT,2,2))
	t.set_stylebox("grabber_area_highlight","HSlider",caja(ORO,Color.TRANSPARENT,2,2))
	t.set_stylebox("separator","HSeparator",caja(LINEA,Color.TRANSPARENT,0,0))
	t.set_stylebox("separator","VSeparator",caja(LINEA,Color.TRANSPARENT,0,0))
	return t

func etiqueta(padre: Control,texto: String,px := 14, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",color)
	padre.add_child(l)
	return l

func emblema(padre: Control,id: String,px: int,color: Color) -> TextureRect:
	var t := TextureRect.new()
	t.texture = simbolo(id,px)
	t.modulate = color
	t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(t)
	return t

func acento(b: Button) -> void:
	b.add_theme_stylebox_override("normal",caja(Color("86e1cc"),Color.TRANSPARENT,8,9))
	b.add_theme_stylebox_override("hover",caja(Color("adf3e2"),Color.TRANSPARENT,8,9))
	for k in ["font_color","font_hover_color"]: b.add_theme_color_override(k,Color("102927"))

func superficie(padre: Control,color: Color,pad: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel",caja(color,Color.TRANSPARENT,0,pad))
	padre.add_child(panel)
	return panel

func herramienta(padre: Control,id: String,fn: Callable) -> Button:
	var b: Button = m.boton(padre,"",func():
		var reabrir := not desplegado and activo==id
		mostrar_panel(true)
		if not reabrir: fn.call())
	b.icon = simbolo(id,23)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(46,35)
	b.accessibility_name = ACCIONES[id][0]
	b.tooltip_text = b.accessibility_name
	b.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover",caja(Color("343a5144")))
	b.add_theme_color_override("icon_normal_color",HUMO)
	b.add_theme_color_override("icon_hover_color",ORO)
	b.mouse_entered.connect(animar_boton.bind(b,1.11))
	b.mouse_exited.connect(animar_boton.bind(b,1.0))
	botones[id]=b
	return b

func animar_boton(b: Button, factor: float) -> void:
	guia.visible = factor>1
	if guia.visible:
		guia.text = b.accessibility_name
		guia.reset_size()
		guia.position = Vector2(75,b.global_position.y+(b.size.y-guia.size.y)/2)
	if reducido.button_pressed: return
	b.pivot_offset = b.size/2
	var viejo = b.get_meta("animacion") if b.has_meta("animacion") else null
	if viejo is Tween and viejo.is_valid(): viejo.kill()
	var t := b.create_tween()
	b.set_meta("animacion",t)
	t.tween_property(b,"scale",Vector2.ONE*factor,0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func construir(mesa) -> void:
	m = mesa
	m.get_tree().node_added.connect(nodo_anadido)
	m.theme = tema()
	var raiz := HBoxContainer.new()
	m.add_child(raiz)
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.add_theme_constant_override("separation",1)
	var rail := superficie(raiz,BARRA,10)
	var columna := VBoxContainer.new()
	rail.add_child(columna)
	columna.add_theme_constant_override("separation",2)
	emblema(columna,"logo",36,ORO).custom_minimum_size.y = 46
	acciones = {"actors":m.cambiar_tab.bind("actors"),"maps":m.cambiar_tab.bind("maps"),
		"grupo":m.viajes.abrir,"grid":m.mostrar_ajustes.bind(true),"medir":abrir_medidas,
		"combate":m.panel_combate.abrir,"encuentros":m.encuentros.abrir,"mercado":m.mercado.abrir,"magia":m.magia.abrir,
		"eventos":m.eventos.abrir,
		"estados":m.estados.abrir,"recursos":m.recursos.abrir,
		"capas":m.capas.abrir,"efectos":m.efectos.abrir,"luz":m.abrir_luces,"niebla":m.abrir_niebla,
		"mezcla":m.mezcla.abrir,"diario":m.diario.abrir,"cronicas":m.cronicas.abrir,"visor":abrir_extra.bind("visor"),"partida":abrir_extra.bind("partida")}
	foco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foco.add_theme_stylebox_override("panel",caja(Color("383139"),Color("87684d"),10,0))

	var fondo := Control.new()
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondo.custom_minimum_size = Vector2.ZERO
	fondo.add_child(foco)
	columna.add_child(fondo)
	for id in ACCIONES:
		if id in ["combate","luz","visor"]:
			if id=="visor": columna.add_spacer(false)
			columna.add_child(HSeparator.new())
		herramienta(columna,id,acciones[id])
	columna.sort_children.connect(ubicar_foco,CONNECT_DEFERRED)
	var centro := VBoxContainer.new()
	m.expandir(centro)
	raiz.add_child(centro)
	centro.add_theme_constant_override("separation",0)
	var cab := m.fila(superficie(centro,BARRA,10)) as HBoxContainer
	cab.add_theme_constant_override("separation",13)
	var logo := etiqueta(cab," A R C A N U M ",17,ORO)
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia","Cambria","Times New Roman"])
	serif.font_weight = 700
	logo.add_theme_font_override("font",serif)
	cab.add_child(VSeparator.new())
	emblema(cab,"maps",18,HUMO)
	m.expandir(m.titulo)
	m.titulo.clip_text = true
	cab.add_child(m.titulo)
	marca_mapa = etiqueta(cab,"",12,MENTA)
	var menos: Button = m.boton(cab,"",zoom.bind(1.0/1.2))
	menos.icon = simbolo("menos",16)
	menos.tooltip_text = "Alejar"
	escala = etiqueta(cab,"100 %",13,PAPEL)
	var mas: Button = m.boton(cab,"",zoom.bind(1.2))
	mas.icon = simbolo("mas",16)
	mas.tooltip_text = "Acercar"
	var fit: Button = m.boton(cab,"",m.encuadrar)
	fit.icon = simbolo("fit",17)
	fit.tooltip_text = "Encuadrar mapa"
	m.boton(cab,"Biblioteca",m.biblioteca.abrir)
	m.dado.boton = m.boton(cab,"D20",m.dado.lanzar)
	m.dado.boton.icon = simbolo("logo",20)
	m.dado.boton.tooltip_text = "Tirar D20 sobre la mesa y en el visor de jugadores"
	m.dado.boton.add_theme_color_override("font_color",ORO)
	m.dado.selector = m.boton(cab,"Dados ▾",m.dado.abrir)
	m.dado.selector.tooltip_text = "Combinar dados y ajustar el modificador"
	plegar = m.boton(cab,"",func(): mostrar_panel(not desplegado))
	plegar.custom_minimum_size.x = 34
	plegar.add_theme_font_size_override("font_size",19)
	m.tablero.size_flags_vertical = Control.SIZE_EXPAND_FILL
	centro.add_child(m.tablero)
	var pie := m.fila(superficie(centro,BARRA,9)) as HBoxContainer
	emblema(pie,"punto",16,ORO)
	m.expandir(m.aviso)
	m.aviso.clip_text = true
	m.aviso.add_theme_font_size_override("font_size",13)
	m.aviso.modulate = HUMO
	pie.add_child(m.aviso)
	var buscar_global: Button = m.boton(pie,"",m.buscador.abrir)
	buscar_global.icon = simbolo("buscar",17)
	buscar_global.tooltip_text = "Buscar recursos y acciones"
	buscar_global.accessibility_name = "Buscar recursos y acciones"
	acceso_red = m.boton(pie,"Red y chat",func():
		m.panel_chat.hide()
		mostrar_panel(true)
		abrir_extra("partida"))
	acceso_red.tooltip_text = "Asignar fichas, alojar una mesa o conectarse con invitación"
	acceso_red.add_theme_color_override("font_color",MENTA)
	chat = m.boton(pie,"Chat",m.panel_chat.alternar)
	pista = etiqueta(pie,"",12,MENTA)
	raiz.add_child(borde)
	borde.custom_minimum_size.x = 8
	borde.mouse_default_cursor_shape = Control.CURSOR_HSIZE
	borde.tooltip_text = "Arrastrá para ajustar el ancho · Doble clic para restablecer"
	borde.draw.connect(func():
		var y := borde.size.y/2
		borde.draw_rect(Rect2(0,0,8,borde.size.y),BARRA)
		borde.draw_line(Vector2(4,y-26),Vector2(4,y+26),ORO,2,true))
	raiz.add_child(marco_panel)
	marco_panel.clip_contents = true
	dock = superficie(marco_panel,PANEL,14)
	dock.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	borde.gui_input.connect(mover_borde)
	m.resized.connect(ajustar_panel)
	ajustar_panel()
	mostrar_panel(true)
	var cuerpo := VBoxContainer.new()
	dock.add_child(cuerpo)
	cuerpo.add_theme_constant_override("separation",10)
	var header := m.fila(cuerpo) as HBoxContainer
	header.add_child(imagen)
	imagen.modulate = ORO
	imagen.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	header.add_child(titulo)
	titulo.add_theme_font_size_override("font_size",21)
	titulo.add_theme_font_override("font",serif)
	m.expandir(titulo)
	header.add_child(contador)
	contador.modulate = MENTA
	cuerpo.add_child(HSeparator.new())
	cuerpo.add_child(scroll)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.add_child(lateral)
	m.expandir(lateral)
	lateral.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lateral.add_theme_constant_override("separation",9)
	lateral.add_child(m.filtro)
	lateral.add_child(grupos)
	m.biblioteca.preparar_grupos(grupos)
	grupos.tab_changed.connect(func(_i):
		if m.modo=="actors":
			m.cancelar()
			m.poblar())
	m.filtro.right_icon = simbolo("buscar",17)
	lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lista.follow_focus = true
	lateral.add_child(lista)
	lista.add_child(filas)
	m.expandir(filas)
	filas.add_theme_constant_override("separation",5)

func ubicar_foco() -> void:
	if not botones.has(activo): return
	var b: Button = botones[activo]
	foco.size = b.size
	if viaje==null or not viaje.is_running(): foco.global_position = b.global_position

func indicar(id: String) -> void:
	grupos.visible = id=="actors"
	if id==activo: return
	activo = id
	titulo.text = ACCIONES[id][0]
	imagen.texture = simbolo(id,23)
	contador.text = str(filas.get_child_count()) if id in ["actors","maps"] else ""
	scroll.scroll_vertical = 0
	for k in botones:
		botones[k].add_theme_color_override("icon_normal_color",ORO if k==id else HUMO)
	if viaje!=null: viaje.kill()
	if entrada!=null: entrada.kill()
	var b: Button = botones[id]
	foco.size = b.size
	if reducido.button_pressed or b.global_position.y<10:
		lateral.modulate.a = 1
		imagen.modulate.a = 1
		lateral.position.x = 0
		ubicar_foco()
		return
	viaje = b.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	viaje.tween_property(foco,"global_position",b.global_position,0.21)
	entrada = lateral.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	entrada.tween_property(lateral,"modulate:a",1.0,0.19).from(0.3)
	entrada.tween_property(lateral,"position:x",0.0,0.22).from(15.0)
	entrada.tween_property(imagen,"modulate:a",1.0,0.22).from(0.1)

func zoom(mult: float) -> void:
	m.cambiar_zoom(m.tablero.size/2,mult)

func extras() -> void:
	m.add_child(guia)
	guia.hide()
	guia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	guia.add_theme_stylebox_override("normal",caja(BARRA,Color("86694c"),7,9))
	guia.modulate = ORO
	for caja_panel in [medir,partida,visor,vacio]:
		caja_panel.hide()
		lateral.add_child(caja_panel)
		caja_panel.add_theme_constant_override("separation",11)
	ayuda(vacio,"Colocá una ficha en el mapa para acceder a sus controles.")
	m.boton(vacio,"Elegir personaje",m.cambiar_tab.bind("actors"))
	etiqueta(medir,"FORMA DE MEDICIÓN",12,ORO)
	medir.add_child(m.herramienta)
	ayuda(medir,"Arrastrá en el tablero para medir. Mantené Mayús para ignorar el ajuste a la cuadrícula.")
	medir.add_child(HSeparator.new())
	marca_medida = etiqueta(medir,"",17,MENTA)
	marca_medida.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var medidas_botones := columnas(medir,2)
	m.medir_limpio = m.boton(medidas_botones,"Borrar medida",func(): m.trazo=false; m.midiendo=false; m.tablero.queue_redraw())
	m.expandir(m.medir_limpio)
	m.expandir(m.boton(medidas_botones,"Cuadrícula",m.mostrar_ajustes.bind(true)))
	etiqueta(visor,"PANTALLA DE JUGADORES",12,ORO)
	info_visor = etiqueta(visor,"",16,MENTA)
	var visor_botones := columnas(visor,2)
	m.btn_visor = m.boton(visor_botones,"Abrir visor",m.alternar_visor)
	m.expandir(m.btn_visor)
	acento(m.btn_visor)
	recuperar = m.boton(visor_botones,"Centrar",m.centrar_visor)
	recuperar.tooltip_text = "Centrar visor en esta pantalla"
	m.expandir(recuperar)
	var pausa := CheckButton.new()
	pausa.text = "Pausar proyección"
	visor.add_child(pausa)
	pausa.toggled.connect(func(v): m.pausa.button_pressed=v)
	m.pausa.toggled.connect(pausa.set_pressed_no_signal)
	m.proyeccion.construir(m,visor)
	var visibilidad_botones := columnas(visor,2)
	m.expandir(m.boton(visibilidad_botones,"Editar niebla",m.abrir_niebla))
	m.expandir(m.boton(visibilidad_botones,"Iluminación",m.abrir_luces))
	etiqueta(partida,"RED Y CHAT",12,ORO)
	var red_botones := columnas(partida,2)
	m.expandir(m.boton(red_botones,"Permisos y fichas",m.panel_permisos.abrir))
	m.panel_red.boton = m.boton(red_botones,"Juego en red",m.panel_red.abrir)
	m.expandir(m.panel_red.boton)
	acento(m.panel_red.boton)
	ayuda(partida,"Iniciá una mesa o conectate con una invitación para habilitar el chat. El máster lo abre abajo y los invitados junto al volumen.")
	partida.add_child(HSeparator.new())
	etiqueta(partida,"HISTORIA · PARTIDAS LOCALES",12,ORO)
	partida.add_child(m.campanas)
	m.campanas.fit_to_longest_item = false
	m.slots.fit_to_longest_item = false
	m.campanas.item_selected.connect(func(i):
		m.biblioteca.elegir_historia(m.campanas.get_item_text(i))
		abrir_extra("partida"))
	sesion = etiqueta(partida,"",14,MENTA)
	sesion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var partida_botones := columnas(partida,2)
	var guardar: Button = m.boton(partida_botones,"Guardar partida",m.guardar)
	m.expandir(guardar)
	acento(guardar)
	m.expandir(m.boton(partida_botones,"Nueva partida",func(): m.preguntar("Abrir una mesa nueva sin guardar los cambios",m.nueva,m.cambios)))
	m.auto_guardado.construir(m,partida)
	etiqueta(partida,"PARTIDAS GUARDADAS",12,ORO)
	partida.add_child(m.slots)
	var fila_guardadas := columnas(partida,2)
	for accion in ["Retomar","Duplicar","Renombrar","Eliminar"]:
		var fn: Callable = m.pedir_nombre.bind(accion)
		if accion=="Retomar": fn = m.retomar
		elif accion=="Eliminar": fn = m.pedir_eliminar
		var boton_guardado: Button = m.boton(fila_guardadas,accion,fn)
		m.expandir(boton_guardado)
		m.acciones_partida.append(boton_guardado)
	m.historial.construir(m,partida)
	partida.add_child(m.papelera)
	m.papelera.text = "Papelera de la historia"
	var papelera := VBoxContainer.new()
	partida.add_child(papelera)
	papelera.hide()
	papelera.add_child(m.eliminadas)
	m.eliminadas.fit_to_longest_item = false
	m.eliminadas.item_selected.connect(func(_i): m.estado_papelera())
	var papelera_botones := columnas(papelera,2)
	m.recuperar_partida = m.boton(papelera_botones,"Restaurar",m.recuperar_eliminada)
	m.expandir(m.recuperar_partida)
	m.borrar_definitivo = m.boton(papelera_botones,"Eliminar",m.confirmar_destruccion)
	m.borrar_definitivo.tooltip_text = "Eliminar definitivamente"
	m.expandir(m.borrar_definitivo)
	m.borrar_definitivo.add_theme_color_override("font_color",Color("ffaba2"))
	m.papelera.toggled.connect(func(ver):
		papelera.visible = ver
		m.refrescar_papelera())
	var comercio_botones := columnas(partida,2)
	m.expandir(m.boton(comercio_botones,"Botín y cofres",func(): m.botin.abrir_en(m.elegido+1)))
	m.expandir(m.boton(comercio_botones,"Mercado mágico",m.mercado.abrir))
	partida.add_child(HSeparator.new())
	etiqueta(partida,"INTERFAZ",12,ORO)
	var herramientas := columnas(partida,2)
	m.atajos.construir(m,herramientas)
	m.buscador.construir(m,herramientas)
	for b in herramientas.get_children():
		b.tooltip_text = b.text
		b.text = "Atajos" if b.text.begins_with("Configurar") else "Buscar"
		m.expandir(b)
	reducido.text = "Reducir animaciones"
	partida.add_child(reducido)
	reducido.toggled.connect(func(v):
		if v:
			for b in botones.values():
				if b.has_meta("animacion"): b.get_meta("animacion").kill()
				b.scale=Vector2.ONE)
	ayuda(partida,"Guardar conserva la mesa abierta. Duplicar copia la última versión guardada de la partida seleccionada.")
	for b in [m.panel_combate.siguiente,m.magia.lanzar_btn]: acento(b)

var marca_medida: Label
func ayuda(padre: Control,texto: String) -> Label:
	var l := etiqueta(padre,texto,14,HUMO)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func abrir_medidas() -> void:
	m.elegir_herramienta(1)

func abrir_extra(id: String) -> void:
	m.cancelar()
	scroll.scroll_vertical = 0
	var destino := visor if id=="visor" else partida
	if id=="partida": m.historial.refrescar()
	activar(destino,id)
	info()

func activar(panel: Control,id: String) -> void:
	for c in [m.filtro,lista,m.detalle,m.acciones,m.ajustes]: c.hide()
	panel.show()
	indicar(id)

func info() -> void:
	var vivo := is_instance_valid(m.ventana)
	if recuperar!=null: recuperar.visible = vivo
	info_visor.text = ("En pausa" if m.pausa.button_pressed else "En vivo") if vivo else "Visor cerrado"
	marca_mapa.text = ("●  PAUSA" if m.pausa.button_pressed else "●  EN VIVO") if vivo else ""
	pista.text = "●  Sin guardar" if m.cambios else ""
	pista.add_theme_color_override("font_color",ORO)
	sesion.text = ("● " if m.cambios else "")+"Mesa · "+m.nombres.get(m.partida_activa,"Sin guardar")
	if m.datos.get("historia",m.biblioteca.historia)!=m.biblioteca.historia:
		sesion.text = "Mesa abierta en otra historia"
		sesion.tooltip_text = m.datos.historia
	else: sesion.tooltip_text = ""
	if m.aviso.text!="": m.aviso.tooltip_text=m.aviso.text

func biblioteca() -> void:
	for n in filas.get_children():
		filas.remove_child(n)
		n.queue_free()
	lista.scroll_vertical = 0
	var actores: bool = m.modo=="actors"
	for id in m.biblioteca.ordenados(m.modo):
		if m.biblioteca.ocultos.has(id) or not m.biblioteca.pertenece(m.modo,id): continue
		var item: Dictionary = m.catalogo[m.modo][id]
		if actores and not m.biblioteca.coincide(grupos,item): continue
		var filtro: String = m.filtro.text.strip_edges()
		if not filtro.is_empty() and item.name.findn(filtro)<0: continue
		var b: Button = m.boton(filas,"",m.seleccionar.bind(filas.get_child_count()))
		b.set_meta("id",id)
		b.custom_minimum_size.y = 56 if actores else 64
		b.accessibility_name = item.name
		b.tooltip_text = ("Colocar " if actores else "Abrir ")+item.name
		b.add_theme_stylebox_override("normal",caja(Color("202638"),Color("2c334a"),9,0))
		b.add_theme_stylebox_override("hover",caja(Color("2a3449"),Color("7d7966"),9,0))
		var h := HBoxContainer.new()
		b.add_child(h)
		h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,5)
		h.add_theme_constant_override("separation",12)
		var marco := PanelContainer.new()
		marco.custom_minimum_size.x = 46 if actores else 80
		marco.add_theme_stylebox_override("panel",caja(Color("10131c"),Color.TRANSPARENT,7,0))
		marco.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		h.add_child(marco)
		var imagen_item := TextureRect.new()
		imagen_item.texture = m.iconos[id]
		imagen_item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		imagen_item.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		marco.add_child(imagen_item)
		var col := VBoxContainer.new()
		m.expandir(col)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(col)
		var nombre := etiqueta(col,item.name,15,PAPEL)
		nombre.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var subtitulo := ""
		if actores:
			subtitulo = "%s    ·    CA %d    ·    %d PG"%["PJ" if item.type=="PC" else "PNJ",item.ac,item.hp]
		else:
			subtitulo = "Mapa actual" if m.datos.get("mapa","")==id else "Abrir mapa"
		etiqueta(col,subtitulo,12,MENTA if actores and item.type=="PC" else HUMO)
		if actores: emblema(h,"mas",17,ORO)
		ignorar(h)
		if not actores:
			var quitar: Button = m.boton(h,"Quitar",m.biblioteca.pedir_quitar_mapa.bind(id))
			quitar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			quitar.tooltip_text = "Archivar "+item.name+" sin borrar sus escenas ni partidas"
	if activo==m.modo: contador.text = str(filas.get_child_count())
	if filas.get_child_count()==0: ayuda(filas,"No se encontraron coincidencias.")
	seleccion()

func ignorar(n: Control) -> void:
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for hijo in n.get_children(): ignorar(hijo)

func seleccion() -> void:
	for b in filas.get_children():
		if not b is Button: continue
		var clave: String = b.get_meta("id")
		var es_actual: bool = clave==m.pendiente or (m.modo=="maps" and m.datos.get("mapa","")==clave)
		b.add_theme_stylebox_override("normal",caja(Color("243d42"),Color("498778"),9,0) if es_actual else caja(Color("202638"),Color("2c334a"),9,0))

func fondo_mesa(t: Control) -> void:
	t.draw_rect(Rect2(Vector2.ZERO,t.size),Color("0e111d"))
	for x in range(12,int(t.size.x),24):
		for y in range(12,int(t.size.y),24):
			t.draw_circle(Vector2(x,y),1.0,Color("252b3d"))
	for x in [32,t.size.x-32]:
		var p := Vector2(x,t.size.y/2)
		for j in [-1,1]:
			t.draw_line(p+Vector2(0,18*j),p+Vector2(0,84*j),Color("494251"))
		t.draw_polyline(PackedVector2Array([p-Vector2(0,12),p+Vector2(5,0),p+Vector2(0,12),p-Vector2(5,0),p-Vector2(0,12)]),Color("766350"),1.0,true)
		t.draw_circle(p,1.8,ORO)

func destacar() -> void:
	if pulso!=null: pulso.kill()
	progreso = 1.0
	if reducido.button_pressed or m.elegido<0: return
	pulso = m.create_tween()
	pulso.tween_method(func(v: float):
		progreso = v
		m.marcas.queue_redraw(),0.0,1.0,0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func dibujar_seleccion(t: Control) -> void:
	if progreso<1 and m.elegido>=0 and m.elegido<m.escena.fichas.size():
		var pos: Vector2 = m.centro(m.escena.fichas[m.elegido])
		t.draw_arc(pos,m.radio()+4+progreso*21,0,TAU,64,Color(ORO,1-progreso),2.5,true)
	if m.pendiente=="": return
	var cursor := t.get_local_mouse_position()
	if not Rect2(m.origen,m.dimensiones()).has_point(cursor): return
	var f := {}
	m.situar(f,cursor)
	var p: Vector2 = m.centro(f)
	var r: float = m.radio()
	t.draw_circle(p,r,Color("162335bd"))
	t.draw_arc(p,r,0,TAU,64,MENTA,2,true)
	var img: Texture2D = m.iconos[m.pendiente]
	var ancho := img.get_size() * r*1.45 / maxf(img.get_width(),img.get_height())
	t.draw_texture_rect(img,Rect2(p-ancho/2,ancho),false,Color(1,1,1,0.82))

