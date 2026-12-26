extends PanelContainer

var red
var chat
var anfitrion := false
var boton: Button
var lista := RichTextLabel.new()
var destino := OptionButton.new()
var escribir := LineEdit.new()
var enviar: Button
var permiso := CheckBox.new()
var estado := Label.new()
var nuevos := 0

func construir(m,acceso: Button,local: bool) -> void:
	red = m.red
	chat = red.chat
	anfitrion = local
	boton = acceso
	chat.cambio.connect(actualizar)
	chat.mensaje.connect(agregar)
	hide()
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	offset_left = -382
	offset_right = -12
	offset_top = 60
	offset_bottom = -60
	add_theme_stylebox_override("panel",m.ui.caja(Color("181d30"),Color("947552"),12,15))
	var v := VBoxContainer.new()
	add_child(v)
	v.add_theme_constant_override("separation",8)
	var fila = m.fila(v)
	m.expandir(m.ui.etiqueta(fila,"CHAT DE LA MESA",15,m.ORO))
	m.boton(fila,"Cerrar ×",alternar)
	lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista.selection_enabled = true
	lista.scroll_following = true
	lista.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lista.add_theme_stylebox_override("normal",m.ui.caja(Color("101424"),Color("283149"),8,10))
	v.add_child(lista)
	estado.modulate = m.ORO
	estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(estado)
	destino.fit_to_longest_item = false
	v.add_child(destino)
	destino.item_selected.connect(func(_i): mostrar_permiso())
	permiso.text = "Permitir escribir en el chat"
	permiso.toggled.connect(func(valor):
		if anfitrion and seleccionado()!="": chat.permitir(red,seleccionado(),valor))
	v.add_child(permiso)
	fila = m.fila(v)
	escribir.max_length = chat.LIMITE
	escribir.text_submitted.connect(func(_texto): publicar())
	m.expandir(escribir)
	fila.add_child(escribir)
	enviar = m.boton(fila,"Enviar",publicar)
	m.ui.acento(enviar)
	actualizar()

func activo() -> bool:
	return chat.disponible and red.servidor.is_listening()==anfitrion

func seleccionado() -> String:
	return destino.get_item_metadata(destino.selected) if destino.selected>=0 else ""

func alternar() -> void:
	visible = not visible
	if visible:
		nuevos = 0
		boton.text = "Chat"
		if escribir.editable: escribir.grab_focus()
	else: escribir.release_focus()

func actualizar() -> void:
	boton.visible = activo()
	if not activo():
		hide()
		lista.clear()
		destino.clear()
		escribir.clear()
		nuevos = 0
		boton.text = "Chat"
		return
	var anterior := seleccionado()
	destino.clear()
	destino.add_item("Toda la mesa")
	destino.set_item_metadata(0,"")
	if anfitrion:
		for c in red.conexiones:
			if c.id=="": continue
			var p = red.m.permisos.grupo().get(c.id)
			if p==null: continue
			destino.add_item("Privado · "+p.nombre+" ("+p.rol+")")
			destino.set_item_metadata(destino.item_count-1,c.id)
			if anterior==c.id: destino.select(destino.item_count-1)
		if anterior!="" and seleccionado()=="":
			destino.add_item("Sin conexión · Elegí otro destino")
			destino.set_item_metadata(destino.item_count-1,"ausente")
			destino.select(destino.item_count-1)
	else:
		destino.add_item("Privado · Máster")
		destino.set_item_metadata(1,"master")
		if anterior=="master": destino.select(1)
	destino.visible = chat.escritura
	escribir.editable = chat.escritura
	enviar.disabled = not chat.escritura
	mostrar_permiso()
	if chat.aviso!="": estado.text = chat.aviso

func mostrar_permiso() -> void:
	var id := seleccionado()
	permiso.visible = anfitrion and id!="" and id!="ausente"
	enviar.disabled = not chat.escritura or id=="ausente"
	if id=="ausente":
		estado.text = "El destinatario se desconectó. Revisá el destino antes de enviar."
		return
	if permiso.visible:
		for c in red.conexiones:
			if c.id==id: permiso.set_pressed_no_signal(c.escritura)
	estado.text = "Solo lectura · El máster puede habilitar el envío." if not chat.escritura else ("Solo el destinatario y vos" if id!="" else "Visible para todos los conectados")
	escribir.placeholder_text = "Solo lectura" if not chat.escritura else ("Mensaje privado" if id!="" else "Mensaje a la mesa")

func publicar() -> void:
	if not activo() or not chat.escritura or enviar.disabled: return
	if chat.enviar(red,escribir.text,seleccionado()):
		escribir.clear()
		mostrar_permiso()
	else: estado.text = chat.aviso if chat.aviso!="" else "Revisá el texto y la conexión."
	escribir.grab_focus()

func agregar() -> void:
	if not activo(): return
	if not visible:
		nuevos = mini(100,nuevos+1)
		boton.text = "Chat (%d)"%nuevos
	lista.clear()
	for d in chat.historial:
		lista.push_color(Color("ffcf82") if d.privado else Color("72dec3"))
		var titulo: String = d.nombre
		if d.rol!="máster": titulo += " · "+d.rol.capitalize()
		if d.privado: titulo += " · Privado"+(" → "+d.para if d.has("para") else "")
		lista.add_text(titulo+"\n")
		lista.pop()
		lista.add_text(d.texto+"\n\n")
