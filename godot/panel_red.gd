extends Window

var m
var red
var panel_chat := preload("res://panel_chat.gd").new()
var escucha := HBoxContainer.new()
var volumen := HSlider.new()
var silencio := CheckBox.new()
var nivel := Label.new()
var menu := VBoxContainer.new()
var direcciones := OptionButton.new()
var personas := OptionButton.new()
var host := VBoxContainer.new()
var unirse := VBoxContainer.new()
var codigo := LineEdit.new()
var estado := Label.new()
var aviso := Label.new()
var participantes := Label.new()
var ver := TextureRect.new()
var barra := HBoxContainer.new()
var fichas := OptionButton.new()
var flechas := []
var salir: Button
var boton: Button
var propias := []
var iniciar: Button
var copiar: Button
var revocar: Button

func construir(mesa) -> void:
	m = mesa
	red = m.red
	theme = m.theme
	transient = true
	exclusive = true
	title = "Arcanum · Juego en red local"
	hide()
	close_requested.connect(cerrar)
	red.recibido.connect(refrescar)
	var fondo := PanelContainer.new()
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.add_theme_stylebox_override("panel",m.ui.caja(Color("181d30"),Color("947552"),12,18))
	var v := VBoxContainer.new()
	fondo.add_child(v)
	v.add_theme_constant_override("separation",12)
	var cabecera = m.fila(v)
	cabecera.add_child(estado)
	m.expandir(estado)
	estado.clip_text = true
	cabecera.add_child(escucha)
	silencio.text = "Silenciar"
	escucha.add_child(silencio)
	volumen.custom_minimum_size.x = 145
	volumen.max_value = 100
	volumen.value = red.audio.volumen
	volumen.tooltip_text = "Volumen de la mesa en este equipo"
	escucha.add_child(volumen)
	nivel.custom_minimum_size.x = 58
	escucha.add_child(nivel)
	volumen.value_changed.connect(func(_valor): ajustar_audio())
	silencio.toggled.connect(func(_valor): ajustar_audio())
	ajustar_audio()
	estado.modulate = m.VERDE
	v.add_child(menu)
	menu.add_theme_constant_override("separation",10)
	m.ui.etiqueta(menu,"ALOJAR LA MESA ABIERTA",15,m.ORO)
	m.ui.ayuda(menu,"Elegí la dirección IPv4 de la red que compartís con tus invitados. Primero creá los participantes en Partida → Permisos y fichas.")
	var fila = m.fila(menu)
	fila.add_child(direcciones)
	m.expandir(direcciones)
	iniciar = m.boton(fila,"Iniciar mesa",alternar)
	menu.add_child(host)
	host.add_theme_constant_override("separation",10)
	fila = m.fila(host)
	fila.add_child(personas)
	personas.fit_to_longest_item = false
	m.expandir(personas)
	copiar = m.boton(fila,"Copiar nueva invitación",invitar)
	revocar = m.boton(fila,"Revocar acceso",anular)
	participantes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	participantes.max_lines_visible = 3
	host.add_child(participantes)
	m.ui.ayuda(host,"Enviá cada invitación en privado. Renovarla desconecta al titular anterior. Volver al tablero mantiene la mesa en línea.")
	menu.add_child(unirse)
	unirse.add_child(HSeparator.new())
	m.ui.etiqueta(unirse,"UNIRSE COMO JUGADOR U OBSERVADOR",15,m.ORO)
	m.ui.ayuda(unirse,"Pegá la invitación completa del máster. El rol se asigna en la mesa de origen.")
	fila = m.fila(unirse)
	codigo.placeholder_text = "Invitación privada ARC1-…"
	codigo.secret = true
	codigo.max_length = 8192
	fila.add_child(codigo)
	m.expandir(codigo)
	codigo.text_submitted.connect(func(_texto): entrar())
	m.boton(fila,"Conectar",entrar)
	aviso.modulate = m.ORO
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu.add_child(aviso)
	menu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ver.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ver.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ver.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(ver)
	fila = m.fila(v)
	fila.add_child(barra)
	m.expandir(barra)
	fichas.fit_to_longest_item = false
	barra.add_child(fichas)
	m.expandir(fichas)
	fichas.item_selected.connect(func(_i): habilitar())
	for texto in ["←","↑","↓","→"]:
		var b = m.boton(barra,texto,mover.bind(flechas.size()))
		b.custom_minimum_size.x = 46
		flechas.append(b)
	salir = m.boton(fila,"Volver al tablero",cerrar)
	add_child(panel_chat)
	var informe := AcceptDialog.new()
	informe.title = "Diagnóstico de red · instantánea"
	add_child(informe)
	m.boton(cabecera,"Diagnóstico",func():
		informe.dialog_text = red.informe()
		informe.popup_centered())
	panel_chat.construir(m,m.boton(cabecera,"Chat",panel_chat.alternar),false)
	refrescar()

func ajustar_audio() -> void:
	red.audio.ajustar(volumen.value,silencio.button_pressed)
	nivel.text = "%d %%"%volumen.value

func abrir() -> void:
	aviso.text = ""
	direcciones.clear()
	var enlaces := []
	for ip in IP.get_local_addresses():
		if "." in ip and not ":" in ip and not ip.begins_with("127.") and ip!="0.0.0.0":
			if ip.begins_with("169.254."): enlaces.append(ip)
			else: direcciones.add_item(ip)
	for ip in enlaces: direcciones.add_item(ip)
	direcciones.add_item("127.0.0.1")
	for i in direcciones.item_count:
		if direcciones.get_item_text(i)==red.direccion: direcciones.select(i)
	personas.clear()
	var grupo = m.permisos.grupo()
	for id in grupo:
		personas.add_item(grupo[id].nombre+" · "+grupo[id].rol.capitalize())
		personas.set_item_metadata(personas.item_count-1,id)
	refrescar()
	popup_centered(Vector2i(730,450))

func cerrar() -> void:
	if red.cliente!=null: red.detener()
	codigo.clear()
	hide()

func alternar() -> void:
	if red.servidor.is_listening():
		red.detener()
		aviso.text = "Mesa cerrada. Todas las invitaciones caducaron."
	else:
		var ip := direcciones.get_item_text(direcciones.selected)
		if not red.iniciar(ip): aviso.text = "No se pudo abrir la mesa. Revisá la dirección y el puerto TCP 28461."
		elif ip=="127.0.0.1": aviso.text = "Esta dirección solo funciona en este equipo."
		else: aviso.text = "Seleccioná un participante para crear su invitación."
	refrescar()

func invitar() -> void:
	if personas.selected<0: return
	var invitacion: String = red.invitar(personas.get_item_metadata(personas.selected))
	if invitacion.is_empty(): return
	DisplayServer.clipboard_set(invitacion)
	aviso.text = "Invitación copiada para "+personas.get_item_text(personas.selected)+". Compartila solo con esa persona."

func anular() -> void:
	if personas.selected<0: return
	red.revocar(personas.get_item_metadata(personas.selected))
	aviso.text = "Invitación anulada y conexión cerrada."

func entrar() -> void:
	if red.cliente!=null or red.servidor.is_listening(): return
	if red.conectar(codigo.text.strip_edges().replace("\n","").replace("\r","")):
		codigo.clear()
		aviso.text = ""
		size = (m.get_window().content_scale_size-Vector2i(70,90)).min(Vector2i(1370,870))
		move_to_center()
	refrescar()

func mover(i: int) -> void:
	if fichas.selected>=0: red.mover(propias[fichas.selected].id,i)

func habilitar() -> void:
	for b in flechas: b.disabled = fichas.selected<0 or not propias[fichas.selected].mover

func refrescar() -> void:
	var visita: bool = red.cliente!=null
	var alojando: bool = red.servidor.is_listening()
	menu.visible = not visita
	host.visible = alojando
	unirse.visible = not alojando
	direcciones.disabled = alojando
	iniciar.text = "Cerrar mesa" if alojando else "Iniciar mesa"
	copiar.disabled = personas.selected<0
	revocar.disabled = personas.selected<0
	salir.text = "Desconectar" if visita else "Volver al tablero"
	estado.text = red.estado
	escucha.visible = visita
	ver.visible = visita
	ver.texture = red.imagen
	var datos: Dictionary = red.vista
	if not datos.is_empty():
		estado.text = datos.rol.capitalize()+" · "+("Proyección en pausa" if datos.modo=="pausa" else red.estado)
	var nuevas: Array = datos.get("propias",[])
	if nuevas!=propias:
		var previa: String = propias[fichas.selected].id if fichas.selected>=0 else ""
		fichas.clear()
		propias = nuevas
		for f in propias:
			fichas.add_item("%s · %d PG"%[f.nombre,f.pg])
			if previa==f.id: fichas.select(fichas.item_count-1)
	barra.visible = not propias.is_empty()
	habilitar()

func _process(_delta: float) -> void:
	if red==null or boton==null: return
	var alojando: bool = red.servidor.is_listening()
	if not alojando:
		if boton.text!="Juego en red": boton.text = "Juego en red"
		return
	var nombres := PackedStringArray()
	for c in red.conexiones:
		if c.id!="": nombres.append(m.permisos.grupo().get(c.id,{}).get("nombre",""))
	var texto := "En línea · %d conectados"%nombres.size()
	if boton.text!=texto: boton.text = texto
	if visible:
		participantes.text = "Sin participantes conectados" if nombres.is_empty() else "En línea · "+", ".join(nombres)
