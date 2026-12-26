extends SceneTree

var directorio_temporal := ""

const Eq = preload("res://equipo.gd")
const P = preload("res://paquete.gd")
const R = preload("res://reglas.gd")

func _initialize() -> void:
	call_deferred("probar")

func poner(h,id: String) -> void:
	for i in h.biblioteca.item_count:
		if h.biblioteca.get_item_metadata(i).begins_with(id):
			h.biblioteca.select(i)
			h.agregar_equipo()
			h.objetos.get_child(0).get_child(2).pressed.emit()
			return
	assert(false,"Falta "+id)

func probar() -> void:
	var m = preload("res://mesa.tscn").instantiate()
	var b = m.biblioteca
	directorio_temporal = "res://.godot/armeria_%d"%Time.get_ticks_usec()
	b.base = directorio_temporal
	root.add_child(m)
	for i in 5: await process_frame
	b.abrir()
	var e = b.editor
	e.abrir()
	var d = e.campos
	e.clase.select(2)
	e.ajustar()
	d.nombre.text = "Lanza de ámbar"
	d.manos.select(2)
	e.ajustar()
	assert(d.alternativo.visible and not d.nivel.visible)
	d.dados.text = "2d6+3"
	e.guardar()
	assert(e.datos.is_empty())
	d.dados.text = "1d8"
	d.alternativo.text = "1d10"
	d.tipo.select(11)
	d.atributo.select(2)
	d.bono.value = 2
	e.guardar()
	var arma = e.actual
	assert(arma.begins_with("arm_"))
	e.cargar("")
	e.clase.select(3)
	e.ajustar()
	d.nombre.text = "Escamas de cobre"
	d.ca.value = 15
	d.destreza.select(1)
	e.guardar()
	var coraza = e.actual
	e.cargar("")
	e.clase.select(4)
	e.ajustar()
	d.nombre.text = "Broquel lunar"
	d.defensa.value = 3
	e.guardar()
	var escudo = e.actual
	assert(b.reglas().size()==3)
	e.hide()
	b.hide()
	m.seleccionar(m.catalogo.actors.keys().find("eirik"))
	var ev := InputEventMouseButton.new()
	ev.pressed = true
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.position = m.tablero.size/2
	m.entrada(ev)
	m.elegido = 0
	var h = m.hoja
	h.abrir()
	h.campos.dex.value = 18
	h.campos.fue.value = 12
	poner(h,arma)
	poner(h,coraza)
	poner(h,escudo)
	h.aplicar()
	var f = m.escena.fichas[0]
	var escudo_entregado = f.hoja.equipo.escudo
	assert(m.combate.ca(0)==20)
	var a = Eq.ataques(f.hoja,[])[0]
	assert(a.dano=="1d8+6" and a.bono==8 and a.tipo==11)
	h.abrir()
	h.doble.button_pressed = true
	h.aplicar()
	assert(m.combate.ca(0)==17 and Eq.ataques(f.hoja,[])[0].dano=="1d10+6")
	e.cargar(arma)
	d.manos.select(1)
	d.dados.text = "2d6"
	e.guardar()
	m.botin.recargar()
	var menu = m.botin.catalogo
	var total = menu.item_count
	m.botin.recargar()
	assert(menu.item_count==total)
	var nueva := ""
	for i in menu.item_count:
		if menu.get_item_metadata(i).begins_with(arma): nueva = menu.get_item_metadata(i)
	assert(Eq.obligatorio(nueva) and Eq.nombre(nueva)=="Lanza de ámbar")
	assert(Eq.tipo(nueva+"x")=="")
	var bot = m.botin
	bot.reserva().items.append([Eq.nombre(nueva),1,nueva])
	bot.actualizar()
	bot.objetos.select(bot.objetos.item_count-1)
	bot.cantidad.value = 1
	bot.transferir(false)
	assert(Eq.buscar(f,nueva)>=0)
	h.abrir()
	h.equipar(nueva)
	assert(h.equipo.doble)
	h.equipar(escudo_entregado)
	assert(h.equipo.arma=="" and not h.equipo.doble)
	h.cerrar()
	assert(m.archivos.guardar(1,m.datos))
	var guardado = m.archivos.cargar(1)
	assert(not guardado.is_empty())
	m.restaurar(guardado)
	assert(Eq.ataques(m.escena.fichas[0].hoja,[])[0].dano=="1d10+6")
	var zip = b.base+"/equipo.zip"
	assert(P.exportar(b.base,b.historia,zip,true))
	assert(P.importar(b.base,zip,"Ensayo")=="Ensayo")
	assert(R.leer(b.base+"/Ensayo")==b.reglas())
	print("ARMERIA OK")
	quit()

func _finalize() -> void:
	if not directorio_temporal.is_empty():
		preload("res://tests/limpieza_temporal.gd").limpiar(directorio_temporal)
