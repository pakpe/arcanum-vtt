extends VBoxContainer

const E = preload("res://estados.gd")
var m
var fichas := OptionButton.new()
var etiquetas := {}
var duraciones := {}
var cansancio := SpinBox.new()
var origen := OptionButton.new()
var vida := Label.new()
var puntos := Label.new()
var exito: Button
var fallo: Button
var estable: Button
var reinicio: Button
var revivir: Button
var cargando := false

func etiqueta(padre: Control, texto: String) -> Label:
	var l := Label.new()
	l.text = texto
	if texto.length()>24: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	padre.add_child(l)
	return l

func construir(mesa) -> void:
	m = mesa
	hide()
	size_flags_vertical = SIZE_EXPAND_FILL
	var base := VBoxContainer.new()
	base.add_theme_constant_override("separation",8)
	add_child(base)
	base.add_child(fichas)
	fichas.fit_to_longest_item = false
	fichas.item_selected.connect(elegir_ficha)
	var h = VBoxContainer.new()
	base.add_child(h)
	m.expandir(vida)
	vida.modulate = m.ORO
	h.add_child(vida)
	h.add_child(puntos)
	puntos.modulate = m.VERDE
	var fila := GridContainer.new()
	fila.columns = 2
	base.add_child(fila)
	exito = m.boton(fila,"+ Éxito",manual.bind("éxito"))
	fallo = m.boton(fila,"+ Fallo",manual.bind("fallo"))
	estable = m.boton(fila,"Estabilizar",manual.bind("estable"))
	reinicio = m.boton(fila,"Reiniciar tiradas",manual.bind("reiniciar"))
	revivir = m.boton(fila,"Revivir · 1 PG",manual.bind("revivir"))
	for b in fila.get_children(): m.expandir(b)
	base.add_child(HSeparator.new())
	etiqueta(base,"Duración en turnos de la ficha · 0 mantiene la condición hasta que la retires.")
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.custom_minimum_size.y = 185
	scroll.follow_focus = true
	base.size_flags_vertical = SIZE_EXPAND_FILL
	base.add_child(scroll)
	var columnas := VBoxContainer.new()
	m.expandir(columnas)
	scroll.add_child(columnas)
	for grupo in 2:
		var tabla := GridContainer.new()
		tabla.columns = 2
		m.expandir(tabla)
		columnas.add_child(tabla)
		for j in 7:
			var k: String = E.NOMBRES.keys()[grupo*7+j]
			var check := Button.new()
			check.toggle_mode = true
			check.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			check.text = E.NOMBRES[k]
			m.expandir(check)
			tabla.add_child(check)
			check.toggled.connect(cambiar.bind(k))
			etiquetas[k] = check
			var dur := SpinBox.new()
			dur.max_value = 999
			dur.custom_minimum_size.x = 82
			dur.value_changed.connect(duracion.bind(k))
			tabla.add_child(dur)
			duraciones[k] = dur
	var extra = m.fila(base)
	etiqueta(extra,"Agotamiento")
	cansancio.max_value = 6
	cansancio.value_changed.connect(agotar)
	extra.add_child(cansancio)
	extra = m.fila(base)
	etiqueta(extra,"Hechizado por")
	m.expandir(origen)
	origen.fit_to_longest_item = false
	extra.add_child(origen)
	origen.item_selected.connect(hechizar)
	etiqueta(base,"A 0 PG la inconsciencia es automática. El d20 se tira al comenzar el turno.")

func abrir() -> void:
	if m.escena.fichas.is_empty():
		m.cancelar()
		m.ui.activar(m.ui.vacio,"estados")
		m.aviso.text = "Primero colocá una ficha."
		return
	fichas.clear()
	for i in m.escena.fichas.size(): fichas.add_item(m.combate.nombre(i))
	var i: int = m.elegido if m.elegido>=0 else maxi(0,m.combate.activo())
	fichas.select(i)
	cargar(i)
	m.cancelar()
	m.elegido = i
	m.ui.activar(self,"estados")
	m.actualizar()
	m.aviso.text = "Estados · Elegí una ficha del tablero o del selector"

func elegir_ficha(i: int) -> void:
	m.elegido = i
	cargar(i)
	m.actualizar()

func ficha() -> Dictionary:
	return m.escena.fichas[fichas.selected]

func cargar(i: int) -> void:
	cargando = true
	var f = m.escena.fichas[i]
	var e = f.estado
	var caido: bool = f.pg==0
	var muerto := E.muerto(f)
	var salvo: bool = e.exitos==3
	vida.text = "%d PG · "%f.pg + ("Muerto" if muerto else "Estable" if salvo else "Inconsciente" if caido else "Con vida")
	puntos.text = "Éxitos %d / 3     Fallos %d / 3"%[e.exitos,e.fallos]
	exito.disabled = not caido or muerto or salvo
	fallo.disabled = not caido or muerto
	estable.disabled = exito.disabled
	reinicio.disabled = not caido or muerto
	revivir.disabled = not muerto
	revivir.visible = muerto
	exito.get_parent().visible = caido
	for k in etiquetas:
		var automatico: bool = caido and k=="unconscious"
		etiquetas[k].disabled = automatico
		etiquetas[k].set_pressed_no_signal(E.tiene(f,k))
		duraciones[k].set_value_no_signal(e.condiciones.get(k,0))
		duraciones[k].editable = not automatico and e.condiciones.has(k)
	cansancio.set_value_no_signal(e.agotamiento)
	origen.clear()
	origen.add_item("Sin especificar")
	for j in m.escena.fichas.size():
		origen.add_item(m.combate.nombre(j))
		origen.set_item_disabled(j+1,j==i)
	origen.select(int(e.origen)+1)
	origen.disabled = not E.tiene(f,"charmed")
	cargando = false

func actualizar(texto: String) -> void:
	m.combate.anotar(m.combate.nombre(fichas.selected)+" · "+texto)
	m.marcar()
	if m.magia.visible:
		m.magia.actualizar_registro()
		m.magia.refrescar()
	cargar(fichas.selected)

func cambiar(v: bool,k: String) -> void:
	if cargando: return
	var f := ficha()
	m.combate.ultimo = m.combate.instantanea()
	if v:
		f.estado.condiciones[k] = 0
	else:
		f.estado.condiciones.erase(k)
		if k=="invisible": f.estado.erase("capa")
		if k=="charmed": f.estado.origen = -1
	actualizar(("Aplica " if v else "Retira ")+E.NOMBRES[k])

func duracion(v: float,k: String) -> void:
	if cargando or not ficha().estado.condiciones.has(k): return
	m.combate.ultimo = m.combate.instantanea()
	ficha().estado.condiciones[k] = int(v)
	actualizar(E.NOMBRES[k]+(" · %d turnos"%v if v>0 else " · Sin límite"))

func hechizar(idx: int) -> void:
	m.combate.ultimo = m.combate.instantanea()
	ficha().estado.origen = idx-1
	actualizar("Hechizado · "+origen.get_item_text(idx))

func agotar(v: float) -> void:
	if cargando: return
	var f := ficha()
	m.combate.ultimo = m.combate.instantanea()
	f.estado.agotamiento = int(v)
	if v>=4: f.pg = mini(int(f.pg),E.maximo(f,int(m.combate.perfil(f).hp)))
	if v==6:
		f.pg = 0
		f.estado.fallos = 3
		f.estado.exitos = 0
	actualizar("Agotamiento %d"%v)

func manual(accion: String) -> void:
	var f := ficha()
	if f.pg!=0: return
	m.combate.ultimo = m.combate.instantanea()
	match accion:
		"éxito": E.marcar(f,true)
		"fallo": E.marcar(f,false)
		"estable": E.marcar(f,true,3)
		"reiniciar","revivir":
			if accion=="revivir":
				f.estado.agotamiento = mini(5,int(f.estado.agotamiento))
				f.pg = 1
			f.estado.exitos = 0
			f.estado.fallos = 0
	actualizar("Ajuste manual · "+accion+" · "+E.resumen(f))

