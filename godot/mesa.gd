extends Control

var hoja := preload("res://hoja.gd").new()
var biblioteca := preload("res://biblioteca.gd").new()
var mezcla := preload("res://mezcla.gd").new()
var cronicas := preload("res://cronicas.gd").new()
var diario := preload("res://diario.gd").new()
var capas := preload("res://capas.gd").new()
var efectos := preload("res://efectos.gd").new()
var edicion := preload("res://edicion_tablero.gd").new(self)
var atajos := preload("res://atajos.gd").new()
var buscador := preload("res://buscador_global.gd").new()
var panel_chat := preload("res://panel_chat.gd").new()
var panel_red := preload("res://panel_red.gd").new()
var red := preload("res://red.gd").new()
var permisos := preload("res://permisos.gd").new(self)
var panel_permisos := preload("res://panel_permisos.gd").new()
var botin := preload("res://botin.gd").new()

const E = preload("res://estados.gd")
var estados := preload("res://panel_estados.gd").new()

var combate := preload("res://combate.gd").new()
var panel_combate := preload("res://panel_combate.gd").new()
var magia := preload("res://panel_magia.gd").new()
var recursos := preload("res://panel_recursos.gd").new()

const Luz = preload("res://iluminacion.gd")
var luz := Luz.new()
var capa_dm: TextureRect
var capa_publica: TextureRect
var marcas := Control.new()
var panel_luz := VBoxContainer.new()
var campos_luz := {}
var tipo_luz := preload("res://botones_opcion.gd").new()
var fuente := -1
var moviendo_luz := false
var trazar_muro := false
var inicio_muro := Vector2.ZERO
var fin_muro := Vector2.ZERO
var accion_luz := preload("res://botones_opcion.gd").new()
var quitar_luz: Button
var estado_luz := Label.new()
var editor_luz := PanelContainer.new()
var radio_directo := HSlider.new()
var intensidad_directa := HSlider.new()
var rotulo_radio := Label.new()
var rotulo_intensidad := Label.new()
var actualizando_editor_luz := false
var luz_pulsada := -1
var omitir_seleccion_luz := -1

var niebla := preload("res://niebla.gd").new()
var posiciones_niebla: Array = []
var panel_niebla := VBoxContainer.new()
var mercado := preload("res://mercado.gd").new()
var eventos := preload("res://eventos.gd").new()
var encuentros := preload("res://panel_encuentros.gd").new()
var viajes := preload("res://viajes.gd").new()
var forma := preload("res://botones_opcion.gd").new()
var pincel := HSlider.new()
var ocultando := false
var editando := false
var desde := Vector2.ZERO
var hasta := Vector2.ZERO
var btn_revelar: Button
var btn_ocultar: Button
var btn_deshacer: Button
var ventana: Window
var proyeccion := preload("res://proyeccion.gd").new()
var pantalla: Control
var btn_visor: Button
var pausa := CheckButton.new()
var opacidad_master := HSlider.new()

const ORO := Color("f4ca83")
const TINTA := Color("101923")
const VERDE := Color("72dec3")
const RADIO := 33.0
const Cuadricula = preload("res://cuadricula.gd")
var config: Dictionary
var ajustes := VBoxContainer.new()
var controles := {}
var herramienta := preload("res://botones_opcion.gd").new()
var midiendo := false
var calibrando := false
var trazo := false
var inicio_medida := Vector2.ZERO
var fin_medida := Vector2.ZERO
var catalogo: Dictionary
var archivos
var datos := {}
var escena: Dictionary
var mapa: Texture2D
var iconos := {}
var zoom := 1.0
var origen := Vector2.ZERO
var elegido := -1
var pendiente := ""
var arrastre := false
var offset := Vector2.ZERO
var auto_guardado = preload("res://autoguardado.gd").new()
var historial = preload("res://historial_panel.gd").new()
var cambios := false:
	set(valor):
		cambios = valor
		auto_guardado.pendiente = valor
var modo := "actors"
var tablero := Control.new()
var lista: ScrollContainer
var filtro := LineEdit.new()
var slots := OptionButton.new()
var partida_activa := 0
var nombres := {}
var dialogo_nombre := ConfirmationDialog.new()
var nombre_partida := LineEdit.new()
var operacion := ""
var objetivo := 0
var acciones_partida: Array[Button] = []
var papelera := CheckButton.new()
var eliminadas := OptionButton.new()
var recuperar_partida: Button
var borrar_definitivo: Button
var campanas := OptionButton.new()
var titulo := Label.new()
var aviso := Label.new()
var detalle := Label.new()
var acciones := GridContainer.new()
var grid := CheckButton.new()
var confirmar := ConfirmationDialog.new()
var siguiente: Callable
var ui := preload("res://interfaz.gd").new()
var medir_limpio: Button
var dado := preload("res://dado.gd").new()

func _process(delta: float) -> void:
	proyeccion.avanzar(delta)
	efectos.animar(delta)
	auto_guardado.avanzar(delta)
	if mapa!=null: eventos.observar()
	if mapa!=null and revelar_niebla_jugadores(): actualizar()
	ubicar_editor_luz()

func ajustar_ventana() -> void:
	var ventana_principal := get_window()
	var tam := ventana_principal.size
	if tam.x<=0 or tam.y<=0: return
	# Mantener el tamaño de los controles y reservar el espacio adicional al tablero.
	var area := Vector2i(maxi(1100,tam.x),maxi(720,tam.y))
	if ventana_principal.content_scale_size!=area:
		ventana_principal.content_scale_size = area

func _ready() -> void:
	if get_tree().current_scene==self: proyeccion.ruta = "user://camara_visor.json"
	if get_tree().current_scene==self: biblioteca.base = "user://Biblioteca"
	ajustar_ventana()
	get_window().size_changed.connect(ajustar_ventana,CONNECT_DEFERRED)
	combate.distancia = distancia_pies
	combate.al_derrotar = func(id,i): eventos.disparar("Derrotar jefe",id,i)
	catalogo = JSON.parse_string(FileAccess.get_file_as_string("res://assets/catalog.json"))
	archivos = preload("res://partidas.gd").new(catalogo)
	for grupo in [catalogo.maps, catalogo.actors]:
		for id in grupo:
			iconos[id] = load("res://assets/" + grupo[id].icon)
	interfaz()
	add_child(hoja)
	hoja.construir(self)
	add_child(biblioteca)
	biblioteca.construir(self)
	atajos.iniciar()
	if biblioteca.base!="":
		if biblioteca.base=="user://Biblioteca": migrar_partidas(archivos.base)
		seleccionar_campana()
	else: refrescar_slots()
	cambiar_tab("actors")
	add_child(botin)
	botin.construir(self)
	add_child(red)
	red.m = self
	add_child(panel_red)
	panel_red.construir(self)
	add_child(panel_chat)
	panel_chat.construir(self,ui.chat,true)
	add_child(panel_permisos)
	panel_permisos.construir(self)
	nueva()
	auto_guardado.iniciar()
	get_tree().auto_accept_quit = false

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		preguntar("Salir sin guardar los cambios de la mesa", get_tree().quit, cambios)
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		niebla.descartar()
		tablero.queue_redraw()
		arrastre = false
		midiendo = false
		luz_pulsada = -1

func estilo(color: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(6)
	s.set_content_margin_all(9)
	return s

func boton(padre: Control, texto: String, fn: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.pressed.connect(fn)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	padre.add_child(b)
	return b

func fila(padre: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	padre.add_child(h)
	return h

func expandir(c: Control) -> void:
	c.size_flags_horizontal = SIZE_EXPAND_FILL

func interfaz() -> void:
	add_child(atajos)
	add_child(buscador)
	ui.construir(self)
	lista = ui.lista
	var lateral := ui.lateral
	expandir(tablero)
	tablero.clip_contents = true
	tablero.draw.connect(dibujar)
	capa_dm = Luz.capa_en(tablero)
	tablero.add_child(marcas)
	dado.m = self
	tablero.add_child(dado)
	dado.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	marcas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marcas.draw.connect(dibujar_marcas)
	tablero.gui_input.connect(entrada)
	tablero.set_drag_forwarding(Callable(),puede_soltar_recurso,soltar_recurso)
	crear_editor_luz()
	tablero.resized.connect(redimensionar_tablero)
	filtro.placeholder_text = "Buscar por nombre…"
	filtro.clear_button_enabled = true
	filtro.text_changed.connect(func(_s): poblar())
	ajustes.add_child(grid)
	grid.text = "Mostrar cuadrícula"
	grid.toggled.connect(func(v): escena.rejilla = v; marcar())
	lateral.add_child(ajustes)
	crear_ajustes()
	lateral.add_child(panel_niebla)
	crear_niebla()
	lateral.add_child(cronicas)
	cronicas.construir(self)
	lateral.add_child(diario)
	diario.construir(self)
	lateral.add_child(capas)
	capas.construir(self)
	lateral.add_child(viajes)
	viajes.construir(self)
	lateral.add_child(efectos)
	efectos.construir(self)
	lateral.add_child(panel_luz)
	crear_luces()
	lateral.add_child(mercado)
	mercado.construir(self)
	lateral.add_child(eventos)
	eventos.construir(self)
	lateral.add_child(encuentros)
	encuentros.construir(self)
	lateral.add_child(panel_combate)
	panel_combate.construir(self)
	lateral.add_child(magia)
	magia.construir(self)
	lateral.add_child(mezcla)
	mezcla.construir(self)
	lateral.add_child(recursos)
	recursos.construir(self)
	lateral.add_child(estados)
	estados.construir(self)
	detalle.modulate = ORO
	detalle.clip_text = true
	lateral.add_child(detalle)
	lateral.add_child(acciones)
	acciones.columns = 3
	for b in [boton(acciones, "− PG", modificar.bind(-1)),boton(acciones, "+ PG", modificar.bind(1)),boton(acciones, "Duplicar", duplicar),boton(acciones, "Quitar", quitar),boton(acciones, "Hoja", hoja.abrir)]: expandir(b)
	herramienta.opciones(["Mover fichas","Distancia","Círculo","Rectángulo","Cono"])
	herramienta.item_selected.connect(elegir_herramienta)
	ui.extras()
	for par in [[panel_luz,"luz"],[panel_niebla,"niebla"],[panel_combate,"combate"],[magia,"magia"],[ajustes,"grid"],[recursos,"recursos"],[estados,"estados"]]:
		par[0].visibility_changed.connect(panel_visible.bind(par[0],par[1]))
	add_child(confirmar)
	confirmar.title = "Arcanum"
	confirmar.ok_button_text = "Continuar"
	confirmar.cancel_button_text = "Cancelar"
	confirmar.confirmed.connect(func(): siguiente.call())
	add_child(dialogo_nombre)
	dialogo_nombre.add_child(nombre_partida)
	dialogo_nombre.register_text_enter(nombre_partida)
	nombre_partida.placeholder_text = "Nombre de la partida"
	nombre_partida.max_length = 80
	nombre_partida.custom_minimum_size.x = 360
	nombre_partida.text_changed.connect(validar_nombre)
	dialogo_nombre.cancel_button_text = "Cancelar"
	dialogo_nombre.confirmed.connect(aplicar_nombre)

func panel_visible(panel: Control,id: String) -> void:
	if panel.visible and is_inside_tree(): ui.indicar(id)

func cambiar_tab(id: String) -> void:
	modo = id
	filtro.clear()
	poblar()
	cancelar()

func poblar() -> void:
	ui.biblioteca()

func seleccionar(i: int) -> void:
	var id: String = ui.filas.get_child(i).get_meta("id")
	cancelar()
	if modo == "maps":
		if datos.get("historia","")!=biblioteca.historia:
			preguntar("Abrir otra historia y descartar los cambios de la mesa",abrir.bind(id,{"version":1,"escenas":{}}),cambios)
			return
		abrir(id)
		poblar()
	else:
		if datos.get("historia","")!=biblioteca.historia:
			aviso.text = "Primero abrí un mapa o retomá una partida de "+biblioteca.historia
			return
		pendiente = id
		ui.seleccion()
		tablero.mouse_default_cursor_shape = CURSOR_CROSS
		aviso.text = "Clic en el mapa para colocar a " + catalogo.actors[id].name + "  ·  Esc para cancelar"

func cancelar() -> void:
	edicion.pendiente = false
	eventos.hide()
	eventos.dibujando = false
	eventos.editando = null
	mercado.hide()
	encuentros.cerrar()
	viajes.cerrar()
	cronicas.hide()
	diario.hide()
	mezcla.hide()
	capas.cancelar()
	efectos.cancelar()
	for c in [ui.partida,ui.visor,ui.medir,ui.vacio,estados,recursos,ajustes,magia,panel_combate,panel_luz,panel_niebla]:
		c.hide()
	for c in [lista,filtro]: c.show()
	for c in [detalle,acciones]: c.visible = modo=="actors"
	magia.arrastrando = false
	moviendo_luz = false
	trazar_muro = false
	fuente = -1
	luz_pulsada = -1
	editor_luz.hide()
	marcas.queue_redraw()
	niebla.descartar()
	editando = false
	calibrando = false
	herramienta.select(0)
	trazo = false
	midiendo = false
	tablero.queue_redraw()
	pendiente = ""
	arrastre = false
	tablero.mouse_default_cursor_shape = CURSOR_ARROW
	ui.indicar(modo)
	ui.seleccion()
	aviso.text = "Rueda para zoom   ·   Botón derecho para desplazar"
	if datos.get("mapa","")=="pueblo_cenital": aviso.text += "   ·   Clic en un marcador para abrir su mapa"
	ui.info()

func nueva() -> void:
	var vacia := {"version":1, "escenas":{}}
	if catalogo.maps.has("pueblo_cenital") and biblioteca.pertenece("maps","pueblo_cenital") and not biblioteca.ocultos.has("pueblo_cenital"):
		if abrir("pueblo_cenital",vacia): return
	for id in catalogo.maps:
		if catalogo.maps[id].path.get_file() == "poblado.jpg" and biblioteca.pertenece("maps",id) and not biblioteca.ocultos.has(id):
			abrir(id,vacia)
			return
	for id in catalogo.maps:
		if biblioteca.pertenece("maps",id) and not biblioteca.ocultos.has(id) and abrir(id,vacia): return
	if datos.is_empty(): abrir(catalogo.maps.keys()[0],vacia)
	else: aviso.text = "Agregá o restaurá un mapa en "+biblioteca.historia

func abrir(id: String, partida := {}) -> bool:
	var cambio_mapa: bool = not datos.is_empty() and datos.get("mapa","")!=id and partida.is_empty()
	var item = catalogo.maps[id]
	var textura: Texture2D
	if item.has("panoramica"):
		textura = load(item.panoramica)
	elif item.get("local",false):
		var img := biblioteca.imagen(item.path)
		if img==null:
			aviso.text = "No se pudo leer el mapa local."
			return false
		textura = ImageTexture.create_from_image(img)
	else: textura = load("res://assets/" + item.path)
	edicion.limpiar(not partida.is_empty())
	biblioteca.limpiar_arte()
	proyeccion.salir_combate()
	if not partida.is_empty():
		red.cerrar_emision()
		if red.servidor.is_listening(): red.detener()
		auto_guardado.reiniciar()
		viajes.copia.clear()
		datos = partida
		partida_activa = 0
		cambios = false
	magia.fx.detener()
	proyeccion.detener()
	proyeccion.centro = Vector2(0.5,0.5)
	proyeccion.cancelar_accion()
	var anterior: bool = datos.escenas.has(id)
	if datos.has("mapa") and datos.mapa != id:
		cambios = true
	datos.mapa = id
	datos.historia = item.get("historia",biblioteca.INICIAL)
	biblioteca.sincronizar_historia(item.get("historia",biblioteca.INICIAL))
	if not datos.escenas.has(id):
		datos.escenas[id] = {"fichas":[], "rejilla":true}
	escena = datos.escenas[id]
	if item.has("original") and textura.get_width()*9==textura.get_height()*16:
		var original := Vector2(item.original[0],item.original[1])
		preload("res://panorama.gd").adaptar(escena,original,textura.get_size(),anterior)
	mezcla.entrar(not partida.is_empty())
	for f in escena.fichas:
		var plantilla: Dictionary = biblioteca.plantillas.get(f.id,{})
		if not f.has("tipo"): f.tipo = plantilla.get("tipo_anterior",catalogo.actors[f.id].type)
		if not f.has("hoja") and catalogo.actors[f.id].get("local",false):
			f.hoja = plantilla.get("hoja_anterior",hoja.bases[f.id]).duplicate(true)
	combate.conectar(escena,catalogo.actors)
	mapa = textura
	capas.cargar_agua()
	if not escena.has("luz"): escena.luz = Luz.inicial()
	luz.datos = escena.luz
	luz.tam = mapa.get_size()
	niebla.cargar(mapa.get_size(),escena.get("niebla",""))
	if not escena.has("cuadricula"):
		escena.cuadricula = Cuadricula.inicial(ancho_referencia(),anterior)
		if id=="pueblo_cenital" and not anterior:
			escena.cuadricula.paso = maxf(8.0,mapa.get_width()/144.0)
	if id=="pueblo_cenital" and escena.cuadricula.get("opacidad",35)==35:
		escena.cuadricula.opacidad = 7
	config = escena.cuadricula
	posiciones_niebla.clear()
	revelar_niebla_jugadores()
	sincronizar()
	elegido = -1
	grid.set_pressed_no_signal(escena.rejilla)
	cancelar()
	encuadrar()
	actualizar()
	if cambio_mapa: eventos.disparar("Entrar al mapa")
	return true

func cambiar_zoom(pos: Vector2,mult: float) -> void:
	var punto := (pos-origen)/dimensiones()
	zoom = clampf(zoom*mult,1,8)
	origen = pos-punto*dimensiones()
	tablero.queue_redraw()

var tam_anterior := Vector2.ZERO

func redimensionar_tablero() -> void:
	var previo := tam_anterior
	tam_anterior = tablero.size
	if mapa==null or previo.x<=0 or previo.y<=0 or zoom==1.0:
		encuadrar()
		return
	var rel := previo/mapa.get_size()
	var foco := (previo*0.5-origen)/(minf(rel.x,rel.y)*zoom)
	origen = tablero.size*0.5-foco*factor()
	tablero.queue_redraw()

func encuadrar() -> void:
	if mapa == null: return
	zoom = 1.0
	origen = (tablero.size - dimensiones()) / 2
	tablero.queue_redraw()

func ancho_referencia() -> float:
	var item = catalogo.maps[datos.mapa]
	if escena.get("panoramica",false) and item.has("original"): return float(item.original[0])
	return mapa.get_size().x

func dimensiones() -> Vector2:
	var rel := tablero.size / mapa.get_size()
	return mapa.get_size() * minf(rel.x, rel.y) * zoom

func marcar() -> void:
	cambios = true
	revelar_niebla_jugadores()
	actualizar()

func revelar_niebla_jugadores() -> bool:
	if niebla.borrador != null: return false
	var nuevas := []
	var recorridos := []
	for f in escena.fichas:
		if f.get("tipo",catalogo.actors[f.id].type)!="PC": continue
		var punto := posicion(f)
		var previo := punto
		var encontrado := false
		for entrada in posiciones_niebla:
			if is_same(entrada.ficha,f):
				previo = entrada.punto
				encontrado = true
				break
		if not encontrado or not previo.is_equal_approx(punto):
			recorridos.append([previo,punto])
		nuevas.append({"ficha":f,"punto":punto})
	posiciones_niebla = nuevas
	if not niebla.revelar_recorridos(recorridos,config.paso,Cuadricula.origen(config)): return false
	escena.niebla = niebla.estado
	if btn_deshacer != null: btn_deshacer.disabled = niebla.historial.is_empty()
	cambios = true
	return true

func actualizar() -> void:
	for ficha in escena.fichas: combate.preparar(ficha)
	if elegido>=0:
		for panel in [recursos,estados]:
			if panel.visible and panel.fichas.selected!=elegido:
				panel.fichas.select(elegido)
				panel.cargar(elegido)
	ui.info()
	panel_combate.refrescar()
	capas.preparar()
	efectos.actualizar()
	luz.actualizar_barreras()
	luz.paso = config.paso
	luz.ojos.clear()
	luz.portatiles.clear()
	for f in escena.fichas:
		if f.recursos.get("brillo",0)>0 and not f.get("oculto_dm",false) and not E.tiene(f,"invisible") and luz.datos.luces.size()+luz.portatiles.size()<Luz.MAX_LUCES:
			var uv := posicion(f)/mapa.get_size()
			luz.portatiles.append({"x":uv.x,"y":uv.y,"radio":4.0,"tipo":2,"potencia":115.0,"encendida":true})
		if f.get("tipo",catalogo.actors[f.id].type)=="PC" and not E.alguno(f,["blinded","unconscious","petrified"]) and luz.ojos.size()<Luz.MAX_OJOS:
			luz.ojos.append(posicion(f))
	marcas.queue_redraw()
	proyeccion.revisar_combate()
	proyeccion.sincronizar()
	titulo.text = ("●  " if cambios else "") + "%s  ·  %d fichas" % [catalogo.maps[datos.mapa].name, escena.fichas.size()]
	titulo.tooltip_text = titulo.text + (" · Sin guardar" if cambios else "")
	detalle.text = "Seleccioná una ficha del mapa"
	for b in acciones.get_children(): b.disabled = elegido < 0
	if elegido >= 0:
		var f = escena.fichas[elegido]
		var a = combate.perfil(f)
		detalle.text = "%s   ·   CA %d   ·   %d PG" % [a.name, combate.ca(elegido), f.pg]
	tablero.queue_redraw()

func modificar(delta: int) -> void:
	if elegido < 0: return
	combate.ultimo.clear()
	var f = escena.fichas[elegido]
	if delta<0: combate.recibir(elegido,-delta,-1)
	elif E.muerto(f): aviso.text = "Para revivir esta ficha usá Estados."
	else: E.curar(f,delta,int(f.hoja.hp) if f.has("hoja") else 9999)
	marcar()

func quitar() -> void:
	if elegido < 0: return
	combate.retirar(elegido,true)
	panel_combate.atacante = -1
	escena.fichas.remove_at(elegido)
	elegido = -1
	arrastre = false
	marcar()

func duplicar() -> void:
	if elegido < 0: return
	if escena.fichas[elegido].get("oculto_dm",false):
		aviso.text = "Revelá el enemigo en Encuentros antes de duplicarlo."
		return
	var f = escena.fichas[elegido].duplicate(true)
	f.erase("control")
	f.erase("evento_id")
	f.erase("enemigo")
	f.erase("oculto_dm")
	f.recursos.concentracion.clear()
	if config.iman:
		var ocupado := {}
		for otra in escena.fichas:
			ocupado[Vector2i(posicion(otra).round())] = true
		var mejor := INF
		var destino := Vector2.ZERO
		var tam := mapa.get_size()
		var base := Cuadricula.ajustar(Vector2.ZERO,tam,config)
		var limite := Cuadricula.ajustar(tam,tam,config)
		var actual := posicion(f)
		for x in roundi((limite.x-base.x)/config.paso)+1:
			for y in roundi((limite.y-base.y)/config.paso)+1:
				var punto := base + Vector2(x,y)*float(config.paso)
				var distancia := actual.distance_squared_to(punto)
				if distancia < mejor and not ocupado.has(Vector2i(punto.round())):
					mejor = distancia
					destino = punto
		if mejor == INF:
			aviso.text = "No quedan casillas libres"
			return
		situar(f,origen + destino * factor())
	else:
		f.x = clampf(f.x + (0.11 if f.x < 0.8 else -0.11), 0, 1)
	escena.fichas.append(f)
	elegido = escena.fichas.size()-1
	marcar()

func centro(f: Dictionary) -> Vector2:
	return origen + posicion(f) * factor()

func distancia_pies(i: int,j: int) -> float:
	var delta := (posicion(escena.fichas[i])-posicion(escena.fichas[j])).abs()
	var d := maxf(delta.x,delta.y) if config.diagonal else delta.length()
	return d/config.paso*config.escala*(1.0 if config.unidad=="pies" else 1.0/0.3)

func factor() -> float:
	return dimensiones().x / mapa.get_size().x

func dibujar_cofres(lienzo: Control,base: Vector2,escala: float,publico: bool) -> void:
	for c in escena.get("cofres",[]):
		var pos := posicion(c)
		if publico and niebla.oculta(pos): continue
		var p := base+pos*escala
		var r := clampf(radio()*0.7,12,32) if not publico else 16.0
		efectos.dibujar(lienzo,c,p,r,publico)
		lienzo.draw_circle(p,r+3,TINTA)
		var rect := Rect2(p-Vector2(r,r*0.65),Vector2(r*2,r*1.3))
		lienzo.draw_rect(rect,Color("8e512f"))
		lienzo.draw_rect(rect,ORO,false,2)
		lienzo.draw_line(p-Vector2(r,0),p+Vector2(r,0),ORO,2)
		lienzo.draw_rect(Rect2(p-Vector2(3,4),Vector2(6,8)),ORO)

func posicion(f: Dictionary) -> Vector2:
	var p := Vector2(f.x,f.y)*mapa.get_size()
	return Cuadricula.ajustar(p,mapa.get_size(),config) if config.iman else p

func radio() -> float:
	if config.iman: return config.paso * factor() * 0.43
	return RADIO * pow(zoom, 0.45)

func situar(f: Dictionary, pos: Vector2) -> void:
	var margen := Vector2.ONE * radio() / dimensiones()
	var uv := ((pos - origen) / dimensiones()).clamp(margen, Vector2.ONE - margen)
	if config.iman:
		uv = Cuadricula.ajustar((pos-origen)/factor(),mapa.get_size(),config)/mapa.get_size()
	f.x = uv.x
	f.y = uv.y

func entrada(event: InputEvent) -> void:
	if eventos.visible and eventos.entrada(event): return
	if mercado.visible and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT: return
	if encuentros.visible and encuentros.entrada(event): return
	if viajes.visible and viajes.entrada(event): return
	if (capas.visible or efectos.visible) and edicion.entrada(event): return
	if capas.visible and capas.entrada(event): return
	if efectos.visible and efectos.entrada(event): return
	if magia.visible and magia.entrada(event): return
	if panel_luz.visible and entrada_luz(event): return
	if editando and entrada_niebla(event): return
	if event is InputEventMouseButton:
		var pos: Vector2 = event.position
		if event.button_index == MOUSE_BUTTON_LEFT:
			arrastre = false
			if herramienta.selected > 0 or calibrando:
				if event.pressed:
					if not Rect2(origen, dimensiones()).has_point(pos): return
					midiendo = true
					trazo = true
					inicio_medida = punto_medida(pos,calibrando or event.shift_pressed)
				if midiendo:
					fin_medida = punto_medida(pos,calibrando or event.shift_pressed)
					midiendo = event.pressed
					if calibrando and not midiendo: calibrar()
					tablero.queue_redraw()
				return
			if not event.pressed: return
			filtro.release_focus()
			var sobre_ficha := false
			if capas.activa("Fichas"):
				for f in escena.fichas:
					if centro(f).distance_to(pos)<=radio(): sobre_ficha = true; break
			if (not sobre_ficha or event.double_click) and pendiente=="" and not botin.colocar and preload("res://pueblo_lugares.gd").activar(self,pos,false): return
			if capas.activa("Objetos") and event.double_click and pendiente=="" and not botin.colocar and efectos.interactuar(pos): return
			if botin.colocar:
				botin.colocar_en(pos)
				return
			for j in (escena.get("cofres",[]).size() if capas.activa("Objetos") else 0):
				var c = escena.cofres[j]
				if centro(c).distance_to(pos)<=radio()*0.8:
					eventos.disparar("Abrir cofre",c.get("evento_id",""),elegido)
					botin.abrir_en(1+escena.fichas.size()+j)
					return
			if not capas.activa("Fichas"):
				aviso.text = "Activá Fichas en Capas para colocar o mover personajes."
				return
			if pendiente != "":
				if not Rect2(origen, dimensiones()).has_point(pos): return
				var f := biblioteca.instanciar(pendiente)
				situar(f, pos)
				escena.fichas.append(f)
				elegido = escena.fichas.size()-1
				cancelar()
				ui.destacar()
				marcar()
				return
			elegido = -1
			for i in range(escena.fichas.size()-1, -1, -1):
				offset = centro(escena.fichas[i]) - pos
				if offset.length() <= radio():
					elegido = i
					if event.double_click:
						actualizar()
						hoja.abrir()
						return
					arrastre = event.shift_pressed or not E.inmovil(escena.fichas[i])
					if not arrastre: aviso.text = "Movimiento bloqueado · Mayús + arrastre para mover como máster"
					break
			ui.destacar()
			actualizar()
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			cambiar_zoom(pos,1.2 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0/1.2)
	if event is InputEventMouseMotion:
		if pendiente!="": marcas.queue_redraw()
		if midiendo and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			fin_medida = punto_medida(event.position,calibrando or event.shift_pressed)
			tablero.queue_redraw()
		elif arrastre and elegido >= 0 and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			situar(escena.fichas[elegido], event.position + offset)
			marcar()
		elif event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			origen += event.relative
			tablero.queue_redraw()

var modo_previo := Window.MODE_WINDOWED

func interaccion_en_curso() -> bool:
	return arrastre or midiendo or edicion.ocupado() or eventos.dibujando or (viajes.visible and viajes.accion in ["arrastre","marco"])

func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed and luz_pulsada>=0:
		var tipo := luz_pulsada
		luz_pulsada = -1
		if not get_viewport().gui_is_dragging():
			var posicion: Vector2 = tablero.get_global_transform_with_canvas().affine_inverse()*e.position
			var datos := {"arcanum_luz":get_instance_id(),"tipo":tipo}
			if puede_soltar_luz(posicion,datos):
				soltar_luz(posicion,datos)
				omitir_seleccion_luz = tipo
				limpiar_seleccion_luz.call_deferred()
	if atajos.visible or buscador.visible or confirmar.visible or dialogo_nombre.visible: return
	if interaccion_en_curso(): return
	if e is InputEventKey and atajos.coincide("pantalla",e):
		var w := get_window()
		if w.mode==Window.MODE_FULLSCREEN:
			w.mode = modo_previo
		else:
			modo_previo = w.mode
			w.mode = Window.MODE_FULLSCREEN
		get_viewport().set_input_as_handled()

func _unhandled_key_input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo: return
	if atajos.visible or buscador.visible or confirmar.visible or dialogo_nombre.visible: return
	if interaccion_en_curso() and e.keycode!=KEY_ESCAPE:
		aviso.text = "Terminá el arrastre o dibujo antes de usar un atajo."
		return
	if atajos.coincide("buscar",e):
		buscador.abrir()
		get_viewport().set_input_as_handled()
		return
	if (cronicas.visible or diario.visible) and atajos.coincide("guardar",e):
		guardar()
		return
	if get_viewport().gui_get_focus_owner() is LineEdit or get_viewport().gui_get_focus_owner() is TextEdit: return
	if filtro.has_focus(): return
	if atajos.coincide("guardar",e): guardar(); return
	if atajos.coincide("encuadrar",e): encuadrar(); return
	if atajos.coincide("biblioteca",e): biblioteca.abrir(); return
	if atajos.coincide("diario",e): ui.mostrar_panel(true); diario.abrir(); return
	if viajes.visible and viajes.tecla(e): return
	if (capas.visible or efectos.visible) and edicion.tecla(e): return
	if editando and atajos.coincide("deshacer",e):
		deshacer_niebla()
		return
	match e.keycode:
		KEY_ESCAPE:
			botin.colocar = false
			cancelar()
		KEY_DELETE:
			if capas.visible:
				capas.retirar()
				return
			if efectos.visible or cronicas.visible or diario.visible or mezcla.visible or encuentros.visible or mercado.visible: return
			if panel_luz.visible: borrar_luz()
			elif not editando and not panel_combate.visible and not magia.visible and not estados.visible and not recursos.visible: quitar()

func dibujar_capas(t: Control,base: Vector2,escala: float,r: float,publico: bool) -> void:
	var tam := mapa.get_size()*escala
	if capas.activa("Fondo"):
		t.draw_texture_rect(mapa,Rect2(base,tam),false)
		capas.dibujar_agua(t,base,escala)
		capas.dibujar(t,base,escala,publico,"Fondo")
	else: t.draw_rect(Rect2(base,tam),TINTA)
	efectos.areas.dibujar(t,base,tam,publico)
	if capas.activa("Objetos"):
		capas.dibujar(t,base,escala,publico,"Objetos")
		efectos.dibujar_puertas(t,base,escala,publico)
		dibujar_cofres(t,base,escala,publico)
	if escena.rejilla and (publico or not calibrando):
		Cuadricula.lineas(t,base,tam,escala,config)
	preload("res://pueblo_lugares.gd").dibujar(self,t,base,escala,publico)
	if capas.activa("Fichas"): dibujar_fichas(t,base,escala,r,publico)
	capas.dibujar(t,base,escala,publico,"Superior")

# Los elementos públicos se dibujan después de iluminar el fondo y se recortan
# por píxel con la misma máscara de niebla que usa el mapa.
func crear_elementos_publicos(destino: Control) -> void:
	var elementos := Control.new()
	elementos.name = "ElementosPublicos"
	elementos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	elementos.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var material := ShaderMaterial.new()
	material.shader = preload("res://niebla_elementos.gdshader")
	elementos.material = material
	destino.add_child(elementos)
	elementos.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	elementos.draw.connect(dibujar_elementos_publicos.bind(elementos))

func dibujar_elementos_publicos(t: Control) -> void:
	if pausa.button_pressed or mapa==null or biblioteca.ilustracion!=null or cronicas.publico!="": return
	var vista := proyeccion.vista(t.size)
	var escala := vista.size.x/mapa.get_size().x
	var r: float = config.paso*escala*0.43 if config.iman else minf(vista.size.x,vista.size.y)*0.055
	if capas.activa("Fondo"): capas.dibujar_agua(t,vista.position,escala)
	if capas.activa("Fondo"): capas.dibujar(t,vista.position,escala,true,"Fondo")
	efectos.areas.dibujar(t,vista.position,vista.size,true)
	preload("res://pueblo_lugares.gd").dibujar(self,t,vista.position,escala,true)
	if capas.activa("Objetos"):
		capas.dibujar(t,vista.position,escala,true,"Objetos")
		efectos.dibujar_puertas(t,vista.position,escala,true)
		dibujar_cofres(t,vista.position,escala,true)
	if capas.activa("Fichas"): dibujar_fichas(t,vista.position,escala,r,true)
	capas.dibujar(t,vista.position,escala,true,"Superior")
	magia.fx.dibujar(t,vista.position,escala,true)

func dibujar() -> void:
	if mapa == null: return
	var tam := dimensiones()
	ui.fondo_mesa(tablero)
	ui.escala.text = "%d %%"%roundi(zoom*100)
	if ui.medir.visible:
		ui.marca_medida.text = Cuadricula.resultado(herramienta.selected,fin_medida-inicio_medida,config) if trazo else "Sin medida"
		medir_limpio.disabled = not trazo
	dibujar_capas(tablero,origen,factor(),radio(),false)
	magia.fx.dibujar(tablero,origen,factor(),false)
	var mascara := niebla.preview if niebla.preview != null else niebla.textura
	marcas.queue_redraw()
	if luz.datos.activa:
		luz.preparar(capa_dm,mascara,origen,tam,opacidad_master.value/100)
	else:
		capa_dm.hide()
		tablero.draw_texture_rect(mascara,Rect2(origen,tam),false,Color(1,1,1,opacidad_master.value/100))
	if editando:
		var color := ORO if ocultando else VERDE
		if forma.selected == 1 and niebla.borrador != null:
			var rect := Rect2(origen+desde*factor(),(hasta-desde)*factor()).abs()
			tablero.draw_rect(rect,Color(color,0.22))
			tablero.draw_rect(rect,color,false,2)
		elif forma.selected == 0 and Rect2(origen,tam).has_point(tablero.get_local_mouse_position()):
			tablero.draw_arc(tablero.get_local_mouse_position(),pincel.value*factor(),0,TAU,64,color,2,true)
	if trazo: dibujar_medida()

func visible_en_visor(f: Dictionary) -> bool:
	if f.get("oculto_dm",false): return false
	if not capas.activa("Fichas"): return false
	var pos := posicion(f)
	return not E.tiene(f,"invisible") and not niebla.oculta(pos)

func dibujar_fichas(lienzo: Control, base: Vector2, escala: float, r: float, publico: bool) -> void:
	for i in escena.fichas.size():
		var f = escena.fichas[i]
		var pos := posicion(f)
		if publico and not visible_en_visor(f): continue
		var p := base + pos * escala
		efectos.dibujar(lienzo,f,p,r,publico)
		var a = catalogo.actors[f.id]
		var borde := VERDE if f.get("tipo",a.type) == "PC" else Color("ef9275")
		var seleccion: bool = not publico and (i in viajes.indices if viajes.visible else i==elegido)
		if not publico and combate.activo()==i:
			lienzo.draw_arc(p,r+8,0,TAU,60,VERDE,3,true)
		if not publico and panel_combate.visible and seleccion and combate.activo()>=0 and combate.activo()!=i:
			lienzo.draw_arc(p,r+8,0,TAU,60,Color("ff806a"),3,true)
		lienzo.draw_circle(p, r+4 if seleccion else r+2, ORO if seleccion else borde)
		lienzo.draw_circle(p, r, TINTA)
		var img: Texture2D = iconos[f.id]
		var puntos := PackedVector2Array()
		var uv := PackedVector2Array()
		var recorte := Vector2.ONE * minf(img.get_width(),img.get_height()) / img.get_size()
		var foco := Vector2(0.5, 0.5 * recorte.y)
		for j in 48:
			var normal := Vector2.from_angle(TAU*j/48.0)
			puntos.append(p + normal * r)
			uv.append(foco + normal * recorte * 0.5)
		lienzo.draw_polygon(puntos, PackedColorArray([Color.WHITE]), uv, img)
		if f.recursos.get("brillo",0)>0:
			for j in 4: lienzo.draw_arc(p,r+4+j*2,0,TAU,48,Color(0.3,0.86,1.0,0.65-j*0.15),2.0,true)
		if not publico and f.get("oculto_dm",false):
			lienzo.draw_rect(Rect2(p-Vector2(27,10),Vector2(54,20)),TINTA)
			lienzo.draw_string(ThemeDB.fallback_font,p+Vector2(-27,5),"Oculto",HORIZONTAL_ALIGNMENT_CENTER,54,13,ORO)
		if not publico and E.resumen(f)!="":
			var marca := p+Vector2(r*0.68,-r*0.68)
			var color := VERDE if f.estado.exitos==3 else Color("fe887a") if f.pg==0 else ORO
			lienzo.draw_circle(marca,11,TINTA)
			lienzo.draw_string(ThemeDB.fallback_font,marca+Vector2(-5,5),"X" if E.muerto(f) else "+" if f.estado.exitos==3 else "!" if f.pg==0 else str(f.estado.condiciones.size()+int(f.estado.agotamiento>0)),HORIZONTAL_ALIGNMENT_LEFT,-1,14,color)
		if publico or (config.iman and i != elegido and r < 30 and combate.activo()!=i and f.recursos.concentracion.is_empty()): continue
		var texto := "%s · %d" % [combate.nombre(i) if combate.activo()>=0 else combate.perfil(f).name, f.pg]
		if not f.recursos.concentracion.is_empty(): texto += " · "+f.recursos.concentracion.nombre
		if i==elegido or i==combate.activo():
			var estado := E.resumen(f)
			if estado!="": texto += " · "+estado.left(26)
		var fuente := ThemeDB.fallback_font
		var ancho := fuente.get_string_size(texto,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
		var inicio := p + Vector2(-ancho/2,r+6)
		if combate.activo()==i: inicio.y = p.y-r-9
		lienzo.draw_rect(Rect2(inicio-Vector2(5,15),Vector2(ancho+10,21)),TINTA)
		lienzo.draw_string(fuente,inicio,texto,HORIZONTAL_ALIGNMENT_LEFT,-1,13,ORO if i==elegido else Color.WHITE)

func dibujar_medida() -> void:
	if trazo:
		if calibrando:
			var extremo := Vector2(fin_medida.x,inicio_medida.y)
			var paso := absf(extremo.x-inicio_medida.x)/3
			Cuadricula.medir(tablero,1,origen+inicio_medida*factor(),origen+extremo*factor(),"3 casillas  ·  %.1f px cada una" % paso)
			for i in 4:
				var p := origen+inicio_medida.lerp(extremo,i/3.0)*factor()
				tablero.draw_line(p-Vector2(0,8),p+Vector2(0,8),ORO,2)
			return
		var resultado := Cuadricula.resultado(herramienta.selected,fin_medida-inicio_medida,config)
		Cuadricula.medir(tablero,herramienta.selected,origen+inicio_medida*factor(),origen+fin_medida*factor(),resultado)

func preguntar(texto: String, fn: Callable, necesario: bool) -> void:
	if not necesario:
		fn.call()
		return
	siguiente = fn
	confirmar.dialog_text = "¿" + texto + "?"
	confirmar.popup_centered()

func migrar_partidas(prefijo: String) -> void:
	var anterior = preload("res://partidas.gd").new(catalogo,prefijo)
	for i in range(1,4):
		var d: Dictionary = anterior.cargar(i)
		if d.is_empty(): continue
		var nombre: String = catalogo.maps[d.mapa].get("historia",biblioteca.INICIAL)
		if not archivos.seleccionar(biblioteca.base,nombre): continue
		if DirAccess.dir_exists_absolute(archivos.base.get_base_dir().path_join(".papelera").path_join(str(i))): continue
		if FileAccess.file_exists(archivos.ruta(i)) or FileAccess.file_exists(archivos.ruta(i)+".bak"): continue
		if not archivos.guardar(i,d): biblioteca.incidencias += 1

func seleccionar_campana() -> void:
	campanas.clear()
	for i in biblioteca.historias.item_count:
		campanas.add_item(biblioteca.historias.get_item_text(i))
	campanas.select(biblioteca.buscar_historia(biblioteca.historia))
	if not archivos.seleccionar(biblioteca.base,biblioteca.historia):
		aviso.text = "No se pudo preparar la carpeta de partidas."
	refrescar_slots()

func seleccionada() -> int:
	return slots.get_item_id(slots.selected) if slots.selected>=0 else 0

func es_activa(n: int) -> bool:
	return n>0 and n==partida_activa and datos.get("historia","")==biblioteca.historia

func diagnosticar(path: String) -> Dictionary:
	return archivos.faltante(path,biblioteca.registros.get(biblioteca.historia,{}))

func mostrar_partida(i: int,partida: Dictionary) -> void:
	var nombre: String = partida.get("nombre","Partida %d"%i)
	var mapa_actual: String = "Incompatible" if partida.is_empty() else catalogo.maps[partida.mapa].name
	if partida.is_empty():
		var falta := diagnosticar(archivos.ruta(i))
		if not falta.is_empty():
			if falta.nombre!="": nombre = falta.nombre
			mapa_actual = "Falta "+falta.recurso[1]
	nombres[i] = nombre
	var texto := nombre+"  ·  "+mapa_actual
	var idx := slots.get_item_index(i)
	if idx<0:
		slots.add_item(texto,i)
		idx = slots.item_count-1
	else: slots.set_item_text(idx,texto)
	slots.set_item_tooltip(idx,texto)
	slots.disabled = false
	for b in acciones_partida: b.disabled = false

func refrescar_slots() -> void:
	auto_guardado.refrescar()
	slots.clear()
	nombres.clear()
	for i in archivos.listar():
		mostrar_partida(i,archivos.cargar(i))
		if es_activa(i): slots.select(slots.item_count-1)
	slots.disabled = nombres.is_empty()
	if slots.disabled: slots.text = "Sin partidas guardadas"
	for b in acciones_partida: b.disabled = slots.disabled
	historial.refrescar()
	refrescar_papelera()

func refrescar_papelera() -> void:
	eliminadas.clear()
	if not papelera.button_pressed: return
	for entrada in archivos.papelera():
		var fecha := Time.get_datetime_string_from_unix_time(int(entrada.fecha)+Time.get_time_zone_from_system().bias*60,true)
		var texto: String = entrada.nombre+" · "+fecha
		if not entrada.valida:
			var falta := diagnosticar(entrada.path)
			texto = ("Incompatible" if falta.is_empty() else "Falta "+falta.recurso[1])+" · "+texto
		eliminadas.add_item(texto)
		eliminadas.set_item_metadata(eliminadas.item_count-1,entrada)
		eliminadas.set_item_tooltip(eliminadas.item_count-1,texto)
	eliminadas.disabled = eliminadas.item_count==0
	if eliminadas.disabled: eliminadas.text = "Papelera vacía"
	estado_papelera()

func estado_papelera() -> void:
	borrar_definitivo.disabled = eliminadas.selected<0
	recuperar_partida.disabled = borrar_definitivo.disabled or not eliminadas.get_selected_metadata().valida

func recuperar_eliminada() -> void:
	var entrada: Dictionary = eliminadas.get_selected_metadata()
	var nombre: String = entrada.nombre
	var usados := []
	for existente in nombres.values(): usados.append(existente.to_lower())
	var i := 1
	while usados.has(nombre.to_lower()):
		i += 1
		nombre = entrada.nombre.left(65)+" (%d)"%i
	var n: int = archivos.restaurar(entrada.path,nombre)
	if n>0:
		mostrar_partida(n,archivos.cargar(n))
		slots.select(slots.get_item_index(n))
		historial.refrescar()
		aviso.text = "Restaurada · "+nombre+" · Pulsá Retomar para abrirla."
	else: aviso.text = "No se pudo restaurar. Revisá los recursos de la historia."
	refrescar_papelera()

func confirmar_destruccion() -> void:
	var entrada: Dictionary = eliminadas.get_selected_metadata()
	preguntar("Eliminar definitivamente «%s» de %s y su respaldo?\n\nEsta acción no se puede deshacer. ¿Continuar"%[entrada.nombre,biblioteca.historia],destruir_partida.bind(entrada.path),true)

func destruir_partida(path: String) -> void:
	aviso.text = "Partida eliminada definitivamente" if archivos.destruir(path) else "No se pudo completar la eliminación."
	refrescar_papelera()

func pedir_nombre(accion: String) -> void:
	operacion = accion
	objetivo = 0 if accion=="Guardar" else seleccionada()
	if accion!="Guardar" and objetivo==0: return
	var sugerencia: String = nombres.get(objetivo,"Partida %d"%archivos.libre())
	if accion=="Duplicar": sugerencia = sugerencia.left(70)+" · copia"
	dialogo_nombre.title = accion+" partida"
	dialogo_nombre.ok_button_text = accion
	nombre_partida.text = sugerencia
	validar_nombre(sugerencia)
	dialogo_nombre.popup_centered()
	nombre_partida.grab_focus()
	nombre_partida.select_all()

func validar_nombre(texto: String) -> void:
	var nombre := texto.strip_edges().to_lower()
	var repetido := false
	for i in nombres:
		if operacion=="Renombrar" and i==objetivo: continue
		if nombres[i].to_lower()==nombre: repetido = true
	dialogo_nombre.get_ok_button().disabled = nombre.is_empty() or repetido
	dialogo_nombre.title = "Ese nombre ya existe" if repetido else operacion+" partida"

func aplicar_nombre() -> void:
	validar_nombre(nombre_partida.text)
	if dialogo_nombre.get_ok_button().disabled: return
	var nombre := nombre_partida.text.strip_edges()
	if operacion=="Guardar":
		escribir(archivos.libre(),nombre)
		return
	var copia: Dictionary = archivos.cargar(objetivo)
	var n: int = objetivo if operacion=="Renombrar" else archivos.libre()
	if copia.is_empty():
		aviso.text = "No se pudo leer la partida."
		return
	copia.nombre = nombre
	if not archivos.guardar(n,copia):
		aviso.text = "No se pudo guardar la partida."
		return
	if es_activa(n): datos.nombre = nombre
	mostrar_partida(n,copia)
	slots.select(slots.get_item_index(n))
	historial.refrescar()
	ui.info()
	aviso.text = ("Copia creada · " if operacion=="Duplicar" else "Nuevo nombre · ")+nombre

func pedir_eliminar() -> void:
	var n := seleccionada()
	if n: preguntar("Eliminar «%s» de %s y moverla a la papelera de la historia"%[nombres[n],biblioteca.historia],eliminar_partida.bind(n),true)

func eliminar_partida(n: int) -> void:
	if not archivos.eliminar(n):
		aviso.text = "No se pudo eliminar la partida."
		return
	if es_activa(n):
		partida_activa = 0
		datos.erase("nombre")
		cambios = true
	refrescar_slots()
	ui.info()
	aviso.text = "Partida movida a la papelera"

func guardar() -> void:
	if datos.get("historia","")!=biblioteca.historia:
		aviso.text = "La mesa pertenece a "+datos.historia+". Seleccioná esa historia para guardar."
		return
	if partida_activa==0: pedir_nombre("Guardar")
	else: escribir(partida_activa)

func escribir(n: int,nombre := "") -> void:
	var copia := datos.duplicate()
	if nombre!="": copia.nombre = nombre
	if archivos.guardar(n,copia):
		if nombre!="": datos.nombre = nombre
		partida_activa = n
		cambios = false
		auto_guardado.completar()
		mostrar_partida(n,copia)
		slots.select(slots.get_item_index(n))
		historial.refrescar()
		actualizar()
		aviso.text = "Guardada · "+nombres[n]
	else:
		aviso.text = "No se pudo guardar la partida."

func retomar() -> void:
	var n := seleccionada()
	if n==0: return
	var partida: Dictionary = archivos.cargar(n)
	if partida.is_empty():
		var falta := diagnosticar(archivos.ruta(n))
		if not falta.is_empty():
			biblioteca.abrir()
			for i in biblioteca.faltantes.item_count:
				if biblioteca.faltantes.get_item_metadata(i)==falta.recurso:
					biblioteca.faltantes.select(i)
					break
			biblioteca.mensaje.text = "Hay recursos faltantes. Volvé a vincularlos y reintentá abrir la partida."
		else: aviso.text = "Espacio vacío o partida incompatible."
		return
	preguntar("Descartar cambios y retomar «%s»"%nombres[n], restaurar.bind(partida,n), cambios)

func restaurar(partida: Dictionary,n := 0) -> void:
	if abrir(partida.mapa,partida):
		partida_activa = n
		ui.info()
		aviso.text = "Partida recuperada"



func crear_ajustes() -> void:
	ajustes.size_flags_vertical = SIZE_EXPAND_FILL

	var acciones_ajustes = ui.columnas(ajustes,3)
	var calibrar_btn = boton(acciones_ajustes,"Calibrar",iniciar_calibracion)
	calibrar_btn.tooltip_text = "Calibrar con 3 casillas"
	expandir(calibrar_btn)
	var restablecer_btn = boton(acciones_ajustes,"Restablecer",restablecer)
	restablecer_btn.tooltip_text = "Restablecer cuadrícula"
	expandir(restablecer_btn)
	var volver_btn = boton(acciones_ajustes,"Volver",mostrar_ajustes.bind(false))
	volver_btn.tooltip_text = "Volver a la biblioteca"
	expandir(volver_btn)
	for k in Cuadricula.CAMPOS:
		var campo: Array = Cuadricula.CAMPOS[k]
		var linea := fila(ajustes)
		var nombre := Label.new()
		nombre.text = campo[0]
		expandir(nombre)
		linea.add_child(nombre)
		var valor := SpinBox.new()
		valor.min_value = campo[1]
		valor.max_value = campo[2]
		valor.step = campo[3]
		valor.custom_minimum_size.x = 122
		valor.value_changed.connect(editar.bind(k))
		linea.add_child(valor)
		controles[k] = valor
	var unidad := OptionButton.new()
	unidad.add_item("Pies")
	unidad.add_item("Metros")
	unidad.item_selected.connect(func(i): editar("pies" if i==0 else "m","unidad"))
	ajustes.add_child(unidad)
	controles.unidad = unidad
	var opciones := {"iman":"Alinear fichas y medidas","diagonal":"Diagonal de 1 casilla (regla)","oscura":"Líneas oscuras"}
	for k in opciones:
		var check := CheckBox.new()
		check.text = opciones[k]
		check.toggled.connect(editar.bind(k))
		ajustes.add_child(check)
		controles[k] = check

func mostrar_ajustes(ver: bool) -> void:
	cancelar()
	if ver:
		ui.activar(ajustes,"grid")
		aviso.text = "Tamaño y origen en píxeles de la imagen original"
func sincronizar() -> void:
	for k in Cuadricula.CAMPOS:
		controles[k].set_value_no_signal(config[k])
	controles.unidad.select(0 if config.unidad=="pies" else 1)
	for k in ["iman","diagonal","oscura"]:
		controles[k].set_pressed_no_signal(config[k])

func editar(valor: Variant, k: String) -> void:
	config[k] = valor
	marcar()

func restablecer() -> void:
	mostrar_ajustes(true)
	config = Cuadricula.inicial(ancho_referencia(),false)
	if datos.mapa=="pueblo_cenital":
		config.paso = maxf(8.0,mapa.get_width()/144.0)
		config.opacidad = 7
	escena.cuadricula = config
	escena.rejilla = true
	grid.set_pressed_no_signal(true)
	sincronizar()
	marcar()

func elegir_herramienta(tipo: int) -> void:
	cancelar()
	herramienta.select(tipo)
	if tipo == 0: return
	ui.activar(ui.medir,"medir")
	tablero.mouse_default_cursor_shape = CURSOR_CROSS
	aviso.text = "Arrastrá para medir   ·   Mayús para medir libre   ·   Esc para salir"

func punto_medida(pos: Vector2, libre: bool) -> Vector2:
	var tam := mapa.get_size()
	var p := ((pos-origen)/factor()).clamp(Vector2.ZERO,tam)
	if libre or not config.iman: return p
	return Cuadricula.ajustar(p,tam,config,herramienta.selected==3)

func iniciar_calibracion() -> void:
	cancelar()
	ui.activar(ajustes,"grid")
	calibrando = true
	tablero.mouse_default_cursor_shape = CURSOR_CROSS
	aviso.text = "Desde una esquina, arrastrá 3 casillas en horizontal   ·   Esc cancela"
	tablero.queue_redraw()

func calibrar() -> void:
	var paso := snappedf(absf(fin_medida.x-inicio_medida.x)/3,0.1)
	trazo = false
	if paso < 8 or paso > 400:
		aviso.text = "Reintentá con 3 casillas de entre 8 y 400 px cada una"
		return
	config.paso = paso
	config.x = snappedf(fposmod(inicio_medida.x,paso),0.1)
	config.y = snappedf(fposmod(inicio_medida.y,paso),0.1)
	grid.set_pressed_no_signal(true)
	escena.rejilla = true
	sincronizar()
	mostrar_ajustes(true)
	marcar()
	aviso.text = "Cuadrícula calibrada   ·   %.1f px por casilla" % paso

func crear_niebla() -> void:
	panel_niebla.hide()
	panel_niebla.size_flags_vertical = SIZE_EXPAND_FILL
	panel_niebla.add_theme_constant_override("separation",9)

	var modos := fila(panel_niebla)
	btn_revelar = boton(modos,"Revelar",modo_niebla.bind(false))
	btn_ocultar = boton(modos,"Ocultar",modo_niebla.bind(true))
	btn_revelar.toggle_mode = true
	btn_ocultar.toggle_mode = true
	expandir(btn_revelar)
	expandir(btn_ocultar)
	forma.opciones(["Pincel circular","Rectángulo"])
	forma.item_selected.connect(func(i): pincel.editable = i==0; tablero.queue_redraw())
	panel_niebla.add_child(forma)
	deslizador(pincel,"Radio del pincel",8,300,90," px")
	var globales := fila(panel_niebla)
	expandir(boton(globales,"Cubrir todo",todo_niebla.bind(true)))
	expandir(boton(globales,"Revelar todo",func(): preguntar("Mostrar el mapa completo a los jugadores",todo_niebla.bind(false),true)))
	var acciones_niebla = ui.columnas(panel_niebla,2)
	btn_deshacer = boton(acciones_niebla,"Deshacer",deshacer_niebla)
	btn_deshacer.tooltip_text = "Deshacer niebla · Ctrl+Z"
	expandir(btn_deshacer)
	var volver_niebla = boton(acciones_niebla,"Volver",cancelar)
	volver_niebla.tooltip_text = "Volver a la mesa"
	expandir(volver_niebla)
	panel_niebla.add_child(HSeparator.new())
	deslizador(opacidad_master,"Oscuridad del máster",10,85,40,"%")
	pausa.text = "Pausar proyección"
	pausa.toggled.connect(func(v):
		if is_instance_valid(ventana):
			btn_visor.text = "Cerrar visor (pausa)" if v else "Cerrar visor"
		actualizar())
	panel_niebla.add_child(pausa)
	tablero.mouse_exited.connect(tablero.queue_redraw)

func deslizador(slider: HSlider, texto: String, minimo: int, maximo: int, valor: int, unidad: String) -> void:
	var etiqueta := Label.new()
	panel_niebla.add_child(etiqueta)
	panel_niebla.add_child(slider)
	slider.min_value = minimo
	slider.max_value = maximo
	slider.value_changed.connect(func(v):
		etiqueta.text = texto + "   ·   " + str(int(v)) + unidad
		tablero.queue_redraw())
	slider.value = valor

func abrir_niebla() -> void:
	if editando:
		cancelar()
		return
	cancelar()
	for c in [lista,filtro,detalle,acciones,ajustes]: c.hide()
	panel_niebla.show()
	editando = true
	btn_deshacer.disabled = niebla.historial.is_empty()
	modo_niebla(ocultando)
	tablero.mouse_default_cursor_shape = CURSOR_CROSS
	aviso.text = "Arrastrá y soltá para aplicar   ·   Esc para salir"

func modo_niebla(ocultar: bool) -> void:
	ocultando = ocultar
	btn_ocultar.set_pressed_no_signal(ocultar)
	btn_revelar.set_pressed_no_signal(not ocultar)
	tablero.queue_redraw()

func aplicar_niebla() -> void:
	escena.niebla = niebla.estado
	btn_deshacer.disabled = niebla.historial.is_empty()
	marcar()

func todo_niebla(cubrir: bool) -> void:
	if cubrir and luz.datos.activa:
		luz.datos.activa = false
		aviso.text = "Mapa cubierto. Reactivá la visión desde Luces."
	niebla.cubrir(cubrir)
	aplicar_niebla()

func deshacer_niebla() -> void:
	if niebla.historial.is_empty(): return
	niebla.deshacer()
	aplicar_niebla()

func entrada_niebla(e: InputEvent) -> bool:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = ((e.position-origen)/factor()).clamp(Vector2.ZERO,mapa.get_size())
		if e.pressed:
			if not Rect2(origen,dimensiones()).has_point(e.position): return true
			desde = p
			hasta = p
			niebla.iniciar()
			if forma.selected==0: niebla.pintar(p,p,pincel.value,ocultando)
		elif niebla.borrador != null:
			if forma.selected==0: niebla.pintar(hasta,p,pincel.value,ocultando)
			else: niebla.rectangulo(desde,p,ocultando)
			niebla.confirmar()
			aplicar_niebla()
		tablero.queue_redraw()
		return true
	if e is InputEventMouseMotion:
		tablero.queue_redraw()
		if niebla.borrador != null:
			var p: Vector2 = ((e.position-origen)/factor()).clamp(Vector2.ZERO,mapa.get_size())
			if forma.selected==0: niebla.pintar(hasta,p,pincel.value,ocultando)
			hasta = p
			return true
	return niebla.borrador != null

func centrar_visor() -> void:
	if not is_instance_valid(ventana):
		alternar_visor()
		return
	var area := DisplayServer.screen_get_usable_rect(get_window().current_screen)
	if area.size.x<=0: return
	if ventana.mode==Window.MODE_FULLSCREEN:
		ventana.mode = Window.MODE_WINDOWED
		ventana.size = proyeccion.anterior
	ventana.mode = Window.MODE_WINDOWED
	ventana.size = ventana.size.min(area.size-Vector2i(64,112))
	ventana.position = area.position+(area.size-ventana.size)/2
	ventana.grab_focus()

func entrada_visor(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed and ventana.mode==Window.MODE_WINDOWED:
		ventana.start_drag()
	if e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE and not e.echo:
		if ventana.mode==Window.MODE_FULLSCREEN:
			ventana.mode = Window.MODE_WINDOWED
			ventana.size = proyeccion.anterior
		else: alternar_visor.call_deferred()

func alternar_visor() -> void:
	if is_instance_valid(ventana):
		biblioteca.limpiar_arte()
		red.cerrar_emision()
		ventana.hide()
		ventana.queue_free()
		ventana = null
		pantalla = null
		capa_publica = null
		btn_visor.text = "Abrir visor"
		proyeccion.actualizar()
		ui.info()
		return
	ventana = Window.new()
	ventana.visible = false
	ventana.force_native = true
	ventana.initial_position = Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	ventana.borderless = false
	ventana.window_input.connect(entrada_visor)
	ventana.title = "Arcanum · Jugadores"
	ventana.size = Vector2i(960,600)
	ventana.min_size = Vector2i(320,240)
	ventana.close_requested.connect(alternar_visor)
	add_child(ventana)
	pantalla = Control.new()
	pantalla.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ventana.add_child(pantalla)
	pantalla.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa_publica = Luz.capa_en(pantalla)
	crear_elementos_publicos(pantalla)
	dado.conectar_visor(pantalla)
	pantalla.draw.connect(dibujar_publico)
	pantalla.resized.connect(proyeccion.actualizar)
	ventana.show()
	centrar_visor()
	ui.info()
	btn_visor.text = "Cerrar visor (pausa)" if pausa.button_pressed else "Cerrar visor"

func dibujar_publico() -> void:
	dado.publico.visible = not pausa.button_pressed and biblioteca.ilustracion==null and cronicas.publico==""
	pintar_visor(pantalla,capa_publica)

func pintar_visor(destino: Control,capa: TextureRect) -> void:
	var elementos := destino.get_node_or_null("ElementosPublicos") as Control
	destino.draw_rect(Rect2(Vector2.ZERO,destino.size),Color.BLACK)
	if pausa.button_pressed or mapa==null:
		capa.hide()
		if elementos: elementos.hide()
		return
	if biblioteca.ilustracion!=null or cronicas.publico!="":
		capa.hide()
		if elementos: elementos.hide()
		cronicas.dibujar(destino,biblioteca.ilustracion)
		return
	var vista := proyeccion.vista(destino.size)
	var escala := vista.size.x/mapa.get_size().x
	var tam := vista.size
	var base := vista.position
	if capas.activa("Fondo"): destino.draw_texture_rect(mapa,Rect2(base,tam),false)
	else: destino.draw_rect(Rect2(base,tam),TINTA)
	if escena.rejilla: Cuadricula.lineas(destino,base,tam,escala,config)
	luz.preparar(capa,niebla.textura,base,tam,1.0,mapa,capas.activa("Fondo"))
	if elementos:
		var material := elementos.material as ShaderMaterial
		material.set_shader_parameter("niebla",niebla.textura)
		material.set_shader_parameter("origen",base)
		material.set_shader_parameter("medida",tam)
		elementos.show()
		elementos.queue_redraw()
	# Recortar el grosor de la cuadrícula y los retratos en los márgenes.
	for eje in 2:
		var banda := destino.size
		banda[eje] = ceilf(base[eje])
		if banda[eje] <= 0: continue
		destino.draw_rect(Rect2(Vector2.ZERO,banda),Color.BLACK)
		destino.draw_rect(Rect2(destino.size-banda,banda),Color.BLACK)


func crear_luces() -> void:
	panel_luz.hide()
	panel_luz.size_flags_vertical = SIZE_EXPAND_FILL
	panel_luz.add_theme_constant_override("separation",5)
	var switches := fila(panel_luz)
	for k in ["activa","animar"]:
		var check := CheckBox.new()
		check.text = "Visión dinámica" if k=="activa" else "Animar"
		switches.add_child(check)
		check.toggled.connect(editar_luz.bind(k))
		campos_luz[k] = check
	campo_luz("ambiente","Ambiente (%)",0,100,1)
	campo_luz("vista","Vista PJ (casillas)",1,40,0.5)
	campo_luz("oscura","En oscuridad",0,40,0.5)
	panel_luz.add_child(HSeparator.new())
	ui.etiqueta(panel_luz,"Herramienta",14,ORO)
	accion_luz.opciones(["Colocar o mover","Dibujar muro","Borrar muro"])
	accion_luz.item_selected.connect(cambiar_accion)
	panel_luz.add_child(accion_luz)
	ui.etiqueta(panel_luz,"ARRASTRÁ UNA LUZ AL MAPA",14,ORO)
	tipo_luz.opciones(Luz.TIPOS)
	tipo_luz.columns = 4
	tipo_luz.item_selected.connect(elegir_tipo_luz)
	tipo_luz.resized.connect(ajustar_paleta_luces)
	panel_luz.add_child(tipo_luz)
	for i in Luz.TIPOS.size():
		var b: Button = tipo_luz.get_child(i)
		b.custom_minimum_size.y = 72
		b.clip_text = true
		b.add_theme_font_size_override("font_size",11)
		b.tooltip_text = "Arrastrar al mapa · "+Luz.TIPOS[i]
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.add_theme_color_override("icon_normal_color",Luz.COLORES[i])
		b.button_down.connect(func(): luz_pulsada = i)
		b.set_drag_forwarding(datos_arrastre_luz.bind(i,b),Callable(),Callable())
	ajustar_paleta_luces.call_deferred()
	ui.ayuda(panel_luz,"Arrastrá una luz al mapa. Para moverla, arrastrala en el tablero; seleccionala para ajustar o quitarla.")
	var crear_luz = ui.columnas(panel_luz,2)
	var nueva_puerta = boton(crear_luz,"Puerta",efectos.nueva_puerta)
	nueva_puerta.tooltip_text = "Colocar puerta de roble"
	expandir(nueva_puerta)
	campo_luz("radio","Radio (casillas)",0.5,20,0.5)
	campo_luz("potencia","Intensidad (%)",10,200,5)
	var opciones := fila(panel_luz)
	var encendida := CheckBox.new()
	encendida.text = "Encendida"
	encendida.toggled.connect(editar_luz.bind("encendida"))
	opciones.add_child(encendida)
	campos_luz.encendida = encendida
	quitar_luz = boton(opciones,"Quitar luz",borrar_luz)
	expandir(quitar_luz)
	estado_luz.modulate = ORO
	panel_luz.add_child(estado_luz)
	panel_luz.add_child(HSeparator.new())
	ui.etiqueta(panel_luz,"Automatización de luces",14,ORO)
	var ronda_auto := SpinBox.new()
	ronda_auto.min_value = 1
	ronda_auto.max_value = 9999
	ronda_auto.prefix = "Ronda"
	panel_luz.add_child(ronda_auto)
	var acciones_luz = ui.columnas(panel_luz,2)
	var programar = boton(acciones_luz,"Programar",func():
		escena.evento_luces = {"ronda":int(ronda_auto.value),"ejecutado":false,"suspendido":false}
		aviso.text = "Encendido programado para la ronda %d"%int(ronda_auto.value)
		marcar())
	programar.tooltip_text = "Programar encendido"
	expandir(programar)
	var suspender = boton(acciones_luz,"Suspender",func():
		if not escena.has("evento_luces"): return
		escena.evento_luces.suspendido = not escena.evento_luces.suspendido
		aviso.text = "Evento suspendido" if escena.evento_luces.suspendido else "Evento reanudado"
		marcar())
	suspender.tooltip_text = "Suspender o reanudar evento"
	expandir(suspender)
	var palanca = boton(acciones_luz,"Palanca",func():
		for l in luz.datos.luces: l.encendida = not l.encendida
		marcar())
	palanca.tooltip_text = "Alternar luces"
	expandir(palanca)
	var volver = boton(acciones_luz,"Volver",cancelar)
	volver.tooltip_text = "Volver a la mesa"
	expandir(volver)

func crear_editor_luz() -> void:
	tablero.add_child(editor_luz)
	editor_luz.hide()
	editor_luz.custom_minimum_size = Vector2(178,0)
	editor_luz.add_theme_stylebox_override("panel",ui.caja(Color("181d30f2"),Color("947552"),8,8))
	var contenido := VBoxContainer.new()
	contenido.add_theme_constant_override("separation",3)
	editor_luz.add_child(contenido)
	rotulo_radio.add_theme_color_override("font_color",ORO)
	contenido.add_child(rotulo_radio)
	radio_directo.min_value = 0.5
	radio_directo.max_value = 20.0
	radio_directo.step = 0.5
	radio_directo.custom_minimum_size.x = 160
	radio_directo.tooltip_text = "Radio de la luz en casillas"
	contenido.add_child(radio_directo)
	rotulo_intensidad.add_theme_color_override("font_color",ORO)
	contenido.add_child(rotulo_intensidad)
	intensidad_directa.min_value = 10
	intensidad_directa.max_value = 200
	intensidad_directa.step = 5
	intensidad_directa.tooltip_text = "Intensidad de la luz"
	contenido.add_child(intensidad_directa)
	radio_directo.value_changed.connect(func(valor):
		if not actualizando_editor_luz and fuente>=0: campos_luz.radio.value = valor)
	intensidad_directa.value_changed.connect(func(valor):
		if not actualizando_editor_luz and fuente>=0: campos_luz.potencia.value = valor)

func ubicar_editor_luz() -> void:
	if not editor_luz.visible or fuente<0 or fuente>=luz.datos.luces.size(): return
	var punto: Vector2 = origen+luz.punto(luz.datos.luces[fuente])*factor()
	var tam := editor_luz.size
	var destino := punto+Vector2(18,-tam.y/2.0)
	if destino.x+tam.x>tablero.size.x: destino.x = punto.x-tam.x-18
	destino.x = clampf(destino.x,0,maxf(0,tablero.size.x-tam.x))
	destino.y = clampf(destino.y,0,maxf(0,tablero.size.y-tam.y))
	editor_luz.position = destino

func sincronizar_editor_luz() -> void:
	if fuente<0 or fuente>=luz.datos.luces.size() or not panel_luz.visible:
		editor_luz.hide()
		return
	var l: Dictionary = luz.datos.luces[fuente]
	actualizando_editor_luz = true
	radio_directo.set_value_no_signal(l.radio)
	intensidad_directa.set_value_no_signal(l.potencia)
	rotulo_radio.text = "Radio · %.1f casillas"%float(l.radio)
	rotulo_intensidad.text = "Intensidad · %d %%"%int(l.potencia)
	actualizando_editor_luz = false
	editor_luz.show()
	ubicar_editor_luz()

func ejecutar_evento_luces() -> void:
	var evento = escena.get("evento_luces",{})
	if evento.is_empty() or evento.ejecutado or evento.suspendido: return
	if combate.datos.ronda < evento.ronda: return
	for l in luz.datos.luces: l.encendida = true
	evento.ejecutado = true
	aviso.text = "Evento ejecutado · luces encendidas"

func campo_luz(k: String, texto: String, minimo: float, maximo: float, salto: float) -> void:
	var linea := fila(panel_luz)
	var etiqueta := Label.new()
	etiqueta.text = texto
	linea.add_child(etiqueta)
	expandir(etiqueta)
	var valor := SpinBox.new()
	valor.min_value = minimo
	valor.max_value = maximo
	valor.step = salto
	valor.custom_minimum_size.x = 108
	linea.add_child(valor)
	valor.value_changed.connect(editar_luz.bind(k))
	campos_luz[k] = valor

func abrir_luces() -> void:
	if panel_luz.visible:
		cancelar()
		return
	cancelar()
	for c in [lista,filtro,detalle,acciones,ajustes]: c.hide()
	panel_luz.show()
	for k in ["activa","animar"]:
		campos_luz[k].set_pressed_no_signal(luz.datos[k])
	for k in ["ambiente","vista","oscura"]:
		campos_luz[k].set_value_no_signal(luz.datos[k])
	campos_luz.radio.set_value_no_signal(4)
	campos_luz.potencia.set_value_no_signal(100)
	campos_luz.encendida.set_pressed_no_signal(true)
	accion_luz.select(0)
	cambiar_accion(0)
	if not luz.datos.activa: aviso.text = "Activá Visión dinámica para revelar el mapa con los PJ"

func cambiar_accion(i: int) -> void:
	moviendo_luz = false
	trazar_muro = false
	seleccionar_luz(-1)
	aviso.text = ["Arrastrá una luz desde el panel al mapa · Arrastrá una luz del mapa para moverla","Arrastrá de un extremo al otro del muro","Clic sobre el muro que quieras borrar"][i]

func ajustar_paleta_luces() -> void:
	var separacion := tipo_luz.get_theme_constant("h_separation")
	var lado := maxf(1.0,floorf((tipo_luz.size.x-separacion*3.0)/4.0))
	for b in tipo_luz.get_children():
		if b is Button and not is_equal_approx(b.custom_minimum_size.y,lado): b.custom_minimum_size.y = lado

func elegir_tipo_luz(i: int) -> void:
	if omitir_seleccion_luz==i: return
	if accion_luz.selected!=0: accion_luz.select(0)
	seleccionar_luz(-1)
	tipo_luz.select(i)
	aviso.text = "Arrastrá %s al mapa"%Luz.TIPOS[i]

func limpiar_seleccion_luz() -> void:
	omitir_seleccion_luz = -1

func datos_arrastre_luz(_pos: Vector2,i: int,b: Button) -> Variant:
	if not panel_luz.visible or i<0 or i>=Luz.TIPOS.size(): return null
	var vista := Label.new()
	vista.text = Luz.TIPOS[i]
	vista.add_theme_color_override("font_color",Luz.COLORES[i])
	vista.add_theme_stylebox_override("normal",ui.caja(Color("191d2d"),Luz.COLORES[i],8,8))
	b.set_drag_preview(vista)
	return {"arcanum_luz":get_instance_id(),"tipo":i}

func puede_soltar_recurso(pos: Vector2,datos: Variant) -> bool:
	return puede_soltar_luz(pos,datos) or capas.puede_soltar(pos,datos)

func soltar_recurso(pos: Vector2,datos: Variant) -> void:
	if capas.puede_soltar(pos,datos): capas.soltar(pos,datos)
	elif puede_soltar_luz(pos,datos): soltar_luz(pos,datos)

func puede_soltar_luz(pos: Vector2,datos: Variant) -> bool:
	return panel_luz.visible and datos is Dictionary and datos.get("arcanum_luz")==get_instance_id() and datos.get("tipo") is int and datos.tipo>=0 and datos.tipo<Luz.TIPOS.size() and Rect2(origen,dimensiones()).has_point(pos) and luz.datos.luces.size()<Luz.MAX_LUCES

func soltar_luz(pos: Vector2,datos: Variant) -> void:
	luz_pulsada = -1
	if not puede_soltar_luz(pos,datos): return
	var uv: Vector2 = (pos-origen)/dimensiones()
	accion_luz.select(0)
	moviendo_luz = false
	trazar_muro = false
	luz.datos.luces.append({"x":uv.x,"y":uv.y,"tipo":datos.tipo,"radio":campos_luz.radio.value,"potencia":campos_luz.potencia.value,"encendida":campos_luz.encendida.button_pressed})
	seleccionar_luz(luz.datos.luces.size()-1)
	marcar()

func seleccionar_luz(i: int) -> void:
	fuente = i
	quitar_luz.disabled = i<0
	if i>=0:
		aviso.text = "Editando luz %d · Arrastrá otra desde la paleta para añadirla" % (i+1)
		var l = luz.datos.luces[i]
		tipo_luz.select(int(l.tipo))
		campos_luz.radio.set_value_no_signal(l.radio)
		campos_luz.potencia.set_value_no_signal(l.potencia)
		campos_luz.encendida.set_pressed_no_signal(l.encendida)
	estado_luz.text = "%d luces   ·   %d muros   ·   %d PJ" % [luz.datos.luces.size(),luz.datos.muros.size(),luz.ojos.size()]
	sincronizar_editor_luz()
	marcas.queue_redraw()

func editar_luz(v: Variant, k: String) -> void:
	if k=="tipo" and accion_luz.selected!=0:
		accion_luz.elegir(0)
	if k in ["tipo","radio","potencia","encendida"]:
		if fuente<0: return
		luz.datos.luces[fuente][k] = v
	else:
		luz.datos[k] = v
	if k=="activa":
		aviso.text = "Visión compartida de los PJ   ·   Clic para colocar luces" if v else "Solo niebla manual"
	marcar()
	if k in ["radio","potencia","encendida","tipo"]: sincronizar_editor_luz()

func borrar_luz() -> void:
	if fuente<0: return
	luz.datos.luces.remove_at(fuente)
	moviendo_luz = false
	seleccionar_luz(-1)
	marcar()

func entrada_luz(e: InputEvent) -> bool:
	if not (e is InputEventMouseButton or e is InputEventMouseMotion): return false
	var uv: Vector2 = ((e.position-origen)/dimensiones()).clamp(Vector2.ZERO,Vector2.ONE)
	if e is InputEventMouseMotion:
		if not e.button_mask & MOUSE_BUTTON_MASK_LEFT: return false
		if moviendo_luz and fuente>=0:
			luz.datos.luces[fuente].x = uv.x
			luz.datos.luces[fuente].y = uv.y
			marcar()
		if trazar_muro:
			fin_muro = uv
			marcas.queue_redraw()
		return true
	if e.button_index!=MOUSE_BUTTON_LEFT: return false
	if not e.pressed:
		moviendo_luz = false
		if trazar_muro:
			trazar_muro = false
			if ((uv-inicio_muro)*dimensiones()).length()>3:
				luz.datos.muros.append([inicio_muro.x,inicio_muro.y,uv.x,uv.y])
				marcar()
			seleccionar_luz(-1)
		return true
	if not Rect2(origen,dimensiones()).has_point(e.position): return true
	if accion_luz.selected==1:
		if luz.datos.muros.size()>=Luz.MAX_MUROS:
			aviso.text = "Máximo de 48 muros por mapa"
			return true
		inicio_muro = uv
		fin_muro = uv
		trazar_muro = true
		return true
	if accion_luz.selected==2:
		for i in range(luz.datos.muros.size()-1,-1,-1):
			var m := luz.muro(luz.datos.muros[i])
			var cerca := Geometry2D.get_closest_point_to_segment(uv*luz.tam,Vector2(m.x,m.y),Vector2(m.z,m.w))
			if cerca.distance_to(uv*luz.tam)*factor()<10:
				luz.datos.muros.remove_at(i)
				seleccionar_luz(-1)
				marcar()
				break
		return true
	for i in range(luz.datos.luces.size()-1,-1,-1):
		if luz.punto(luz.datos.luces[i]).distance_to(uv*luz.tam)*factor()<14:
			seleccionar_luz(i)
			moviendo_luz = true
			return true
	if luz.datos.luces.size()>=Luz.MAX_LUCES:
		aviso.text = "Máximo de 24 luces por mapa"
		return true
	luz.datos.luces.append({"x":uv.x,"y":uv.y,"tipo":tipo_luz.selected,"radio":campos_luz.radio.value,"potencia":campos_luz.potencia.value,"encendida":campos_luz.encendida.button_pressed})
	seleccionar_luz(luz.datos.luces.size()-1)
	moviendo_luz = true
	marcar()
	return true

func dibujar_marcas() -> void:
	ui.dibujar_seleccion(marcas)
	if viajes.visible: viajes.dibujar(marcas)
	if eventos.visible: eventos.dibujar(marcas)
	if encuentros.visible: encuentros.dibujar(marcas)
	magia.dibujar(marcas)
	capas.guia(marcas)
	efectos.guia(marcas)
	if not panel_luz.visible and not efectos.colocar: return
	for m in luz.obstaculos():
		var v := luz.muro(m)
		var a := origen + Vector2(v.x,v.y)*factor()
		var b := origen + Vector2(v.z,v.w)*factor()
		marcas.draw_line(a,b,TINTA,5,true)
		marcas.draw_line(a,b,VERDE,2,true)
		marcas.draw_circle(a,4,VERDE)
		marcas.draw_circle(b,4,VERDE)
	if not panel_luz.visible: return
	if trazar_muro:
		marcas.draw_line(origen+inicio_muro*dimensiones(),origen+fin_muro*dimensiones(),ORO,3,true)
	for i in luz.datos.luces.size():
		var l = luz.datos.luces[i]
		var p := origen + luz.punto(l)*factor()
		var tono: Color = Luz.COLORES[int(l.tipo)] if l.encendida else Color.GRAY
		marcas.draw_circle(p,8,TINTA)
		marcas.draw_circle(p,6,tono)
		marcas.draw_circle(p,3,Color.WHITE)
		if fuente==i:
			marcas.draw_arc(p,12,0,TAU,36,tono,2,true)
			marcas.draw_arc(p,l.radio*luz.paso*factor(),0,TAU,128,Color(tono,0.65),1,true)

