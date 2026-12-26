extends Window

var m
var reglas
var nombre := LineEdit.new()
var rol := OptionButton.new()
var personas := OptionButton.new()
var fichas := OptionButton.new()
var movimiento := CheckBox.new()
var cambio: Button
var retirar: Button
var asignar: Button
var liberar: Button
var resumen := Label.new()
var estado := Label.new()
var flechas := []
var confirmacion := ConfirmationDialog.new()
var pendiente := ""
var destino := ""

func construir(mesa) -> void:
	m = mesa
	reglas = m.permisos
	hide()
	title = "Juego remoto · Permisos y propiedad de fichas"
	transient = true
	exclusive = true
	theme = m.theme
	close_requested.connect(hide)
	window_input.connect(func(e):
		if e.is_action_pressed("ui_cancel") and not confirmacion.visible: hide())
	add_child(confirmacion)
	confirmacion.confirmed.connect(func():
		reglas.cambiar(pendiente,destino)
		recargar(pendiente)
		estado.text = "Permisos actualizados en toda la partida.")
	var fondo := PanelContainer.new()
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.add_theme_stylebox_override("panel",m.ui.caja(Color("181d30"),Color("947552"),12,18))
	var v := VBoxContainer.new()
	fondo.add_child(v)
	v.add_theme_constant_override("separation",10)
	m.ui.etiqueta(v,"PARTICIPANTES DE LA PARTIDA",14,m.ORO)
	m.ui.ayuda(v,"El máster conserva el control. Los observadores solo ven lo revelado. Abrí Juego en red para enviar invitaciones.")
	var fila = m.fila(v)
	nombre.placeholder_text = "Nombre del participante"
	nombre.max_length = 40
	fila.add_child(nombre)
	m.expandir(nombre)
	rol.add_item("Jugador")
	rol.add_item("Observador")
	fila.add_child(rol)
	m.boton(fila,"Añadir",crear)
	nombre.text_submitted.connect(func(_s): crear())
	fila = m.fila(v)
	fila.add_child(personas)
	personas.fit_to_longest_item = false
	m.expandir(personas)
	personas.item_selected.connect(func(_i): actualizar())
	cambio = m.boton(fila,"Cambiar rol",confirmar.bind(false))
	retirar = m.boton(fila,"Retirar",confirmar.bind(true))
	v.add_child(HSeparator.new())
	m.ui.etiqueta(v,"FICHAS DE ESTA ESCENA",14,m.ORO)
	fichas.fit_to_longest_item = false
	v.add_child(fichas)
	fichas.item_selected.connect(func(_i): actualizar())
	fila = m.fila(v)
	movimiento.text = "Permitir movimiento"
	fila.add_child(movimiento)
	m.expandir(movimiento)
	asignar = m.boton(fila,"Asignar",guardar)
	liberar = m.boton(fila,"Solo máster",func():
		reglas.asignar(fichas.selected,"",false)
		recargar(actual())
		estado.text = "Ficha reservada al máster.")
	m.ui.ayuda(v,"Asignar sustituye al titular anterior. El jugador ve el nombre y los PG de sus fichas visibles. En combate solo puede mover durante su turno.")
	v.add_child(HSeparator.new())
	m.ui.etiqueta(v,"PERMISOS EFECTIVOS · PRUEBA LOCAL",14,m.ORO)
	resumen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resumen.custom_minimum_size.y = 48
	resumen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(resumen)
	fila = m.fila(v)
	m.expandir(m.ui.etiqueta(fila,"Mover la ficha en la mesa como participante",14,m.VERDE))
	for par in [["←",Vector2i.LEFT],["↑",Vector2i.UP],["↓",Vector2i.DOWN],["→",Vector2i.RIGHT]]:
		var boton = m.boton(fila,par[0],probar.bind(par[1]))
		boton.custom_minimum_size.x = 42
		flechas.append(boton)
	fila = m.fila(v)
	estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	estado.modulate = m.ORO
	fila.add_child(estado)
	m.expandir(estado)
	m.boton(fila,"Cerrar",hide)

func abrir() -> void:
	nombre.clear()
	fichas.clear()
	recargar("",m.elegido)
	estado.text = "Los cambios son inmediatos. Guardá la partida al cerrar."
	title = "Permisos y fichas · "+m.datos.get("historia","Mesa actual")
	popup_centered(Vector2i(740,600))

func actual() -> String:
	return personas.get_item_metadata(personas.selected) if personas.selected>=0 else ""

func crear() -> void:
	var id: String = reglas.agregar(nombre.text,"jugador" if rol.selected==0 else "observador")
	if id=="":
		estado.text = "Usá un nombre único y válido. Hasta 32 participantes."
		return
	nombre.clear()
	recargar(id)
	estado.text = "Participante añadido a esta partida."

func confirmar(baja: bool) -> void:
	pendiente = actual()
	if pendiente=="": return
	var p = reglas.grupo()[pendiente]
	destino = "retirar" if baja else "observador" if p.rol=="jugador" else "jugador"
	if destino=="jugador":
		reglas.cambiar(pendiente,destino)
		recargar(pendiente)
		estado.text = "Jugador sin fichas asignadas."
		return
	confirmacion.dialog_text = ("¿Retirar a %s?" if baja else "¿Pasar a %s a observador?")%p.nombre+"\nSe revocarán sus fichas en todas las escenas."
	confirmacion.popup_centered()

func recargar(id: String,indice := -1) -> void:
	var grupo = reglas.grupo()
	personas.clear()
	for k in grupo:
		personas.add_item(grupo[k].nombre+" · "+grupo[k].rol.capitalize())
		personas.set_item_metadata(personas.item_count-1,k)
		if k==id: personas.select(personas.item_count-1)
	if indice<0: indice = fichas.selected
	fichas.clear()
	for i in m.escena.fichas.size():
		var c = m.escena.fichas[i].get("control",{})
		var titular = grupo.get(c.get("titular",""),{}).get("nombre","Solo máster")
		fichas.add_item("%s  ·  %s%s"%[m.combate.nombre(i),titular,"  ·  Movimiento" if c.get("mover",false) else ""])
	if indice>=0 and indice<fichas.item_count: fichas.select(indice)
	actualizar()

func guardar() -> void:
	if actual()=="" or not reglas.asignar(fichas.selected,actual(),movimiento.button_pressed): return
	recargar(actual())
	estado.text = "Asignación guardada en la mesa."

func actualizar() -> void:
	var id := actual()
	var jugador: bool = reglas.grupo().get(id,{}).get("rol")=="jugador"
	var i := fichas.selected
	var c = m.escena.fichas[i].get("control",{}) if i>=0 else {}
	cambio.disabled = id==""
	retirar.disabled = id==""
	cambio.text = "Pasar a observador" if jugador else "Pasar a jugador"
	asignar.disabled = not jugador or i<0
	liberar.disabled = c.is_empty()
	movimiento.disabled = asignar.disabled
	movimiento.button_pressed = c.get("titular")==id and c.get("mover",false)
	asignar.text = "Actualizar" if c.get("titular")==id else "Asignar"
	for boton in flechas: boton.disabled = not reglas.puede_mover(id,i)
	var vista = reglas.vista(id)
	match vista.get("modo",""):
		"pausa": resumen.text = "Proyección en pausa. Sin acceso a las fichas."
		"publicación": resumen.text = "Solo la publicación del visor. Movimiento bloqueado."
		"tablero":
			var propias := 0
			for f in vista.fichas:
				if f.has("id"): propias += 1
			resumen.text = "Visibles %d · Propias visibles %d · "%[vista.fichas.size(),propias]
			resumen.text += "Puede mover la ficha seleccionada." if reglas.puede_mover(id,i) else "Sin movimiento para esta selección."
		_: resumen.text = "Añadí un participante para revisar sus permisos."

func probar(paso: Vector2i) -> void:
	if fichas.selected<0: return
	var c = m.escena.fichas[fichas.selected].get("control",{})
	var ok: bool = reglas.mover(actual(),c.get("id",""),paso)
	estado.text = "Ficha movida en el tablero." if ok else "Movimiento bloqueado."
	actualizar()
