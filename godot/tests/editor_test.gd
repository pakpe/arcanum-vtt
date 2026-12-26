extends SceneTree

var directorio_temporal := ""

const P = preload("res://paquete.gd")
const R = preload("res://reglas.gd")
var m

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	var b = m.biblioteca
	directorio_temporal = "res://.godot/editor_%d"%Time.get_ticks_usec()
	b.base = directorio_temporal
	root.add_child(m)
	for i in 5: await process_frame
	b.abrir()
	var e = b.editor
	e.abrir()
	var d = e.campos
	d.nombre.text = "Bruma solar"
	d.dados.text = "99d200"
	e.guardar()
	assert(e.datos.is_empty())
	d.dados.text = "1d4+1"
	d.tipo.select(5)
	d.nivel.value = 1
	d.concentracion.select(1)
	d.rondas.value = 3
	d.alcance.value = 600
	e.guardar()
	var hechizo = e.actual
	assert(hechizo.begins_with("con_"))
	e.cargar("")
	e.clase.select(1)
	e.ajustar()
	d.nombre.text = "Ampolla"
	d.alcance.value = 600
	d.dados.text = "1d4"
	e.guardar()
	var id = e.actual
	assert(id.begins_with("obj_"))
	e.cargar(id)
	d.nombre.text = "Ampolla ígnea"
	e.guardar()
	assert(e.actual==id and b.reglas().size()==2)
	var mal = b.reglas()
	mal[id].tipo = 90
	assert(not R.validar(mal))
	if "--captura" in OS.get_cmdline_user_args():
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		e.get_texture().get_image().save_png("res://.godot/editor.png")
	e.hide()
	b.hide()
	for actor in ["aren","eirik"]:
		m.seleccionar(m.catalogo.actors.keys().find(actor))
		var ev := InputEventMouseButton.new()
		ev.pressed = true
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = m.origen+Vector2(560+m.escena.fichas.size()*320,880)*m.factor()
		m.entrada(ev)
	var bot = m.botin
	bot.recargar()
	bot.filtros.get_child(1).pressed.emit()
	for i in bot.catalogo.item_count:
		assert(preload("res://equipo.gd").tipo(bot.catalogo.get_item_metadata(i))=="arma")
	bot.filtros.get_child(4).pressed.emit()
	bot.recargar()
	assert(bot.filtros.selected==4)
	assert(bot.catalogo.get_item_metadata(bot.catalogo.item_count-1)==id)
	bot.filtros.get_child(0).pressed.emit()
	bot.reserva().items.append([b.reglas()[id].nombre,2,id])
	bot.actualizar()
	bot.objetos.select(bot.objetos.item_count-1)
	bot.cantidad.value = 2
	bot.transferir(false)
	var c = m.combate
	var p = m.magia
	p.volumen.value = 0
	var f = m.escena.fichas[0]
	var t = m.escena.fichas[1]
	f.recursos.maximos[0] = 2
	f.recursos.actual[0] = 2
	t.recursos.defensas.clear()
	c.iniciar()
	while c.activo()!=0: c.avanzar(1)
	var pg = t.pg
	m.elegido = 0
	m.hoja.abrir()
	assert(m.hoja.biblioteca.get_item_metadata(m.hoja.biblioteca.item_count-1)==id)
	m.hoja.usar_objeto(id)
	assert(p.objeto==id)
	p.apuntar(m.centro(t))
	p.lanzar()
	assert(t.pg<pg and f.hoja.items.back()[1]==1)
	p.deshacer()
	assert(t.pg==pg and f.hoja.items.back()[1]==2)
	p.apuntar(m.centro(t))
	p.lanzar()
	m.cancelar()
	p.abrir()
	p.poder.select(12)
	p.configurar(12)
	p.apuntar(m.centro(t))
	p.lanzar()
	assert(c.bendicion(1)>0 and f.recursos.actual[0]==1 and f.recursos.concentracion.fin==c.datos.ronda+3)
	assert(m.archivos.guardar(1,m.datos))
	var estado = m.archivos.cargar(1)
	assert(not estado.is_empty())
	assert(estado.escenas[estado.mapa].combate==JSON.parse_string(JSON.stringify(c.datos)))
	for i in 2:
		var antes = m.escena.fichas[i]
		var despues = estado.escenas[estado.mapa].fichas[i]
		for k in ["pg","hoja","recursos","estado"]:
			assert(JSON.parse_string(JSON.stringify(antes.get(k)))==despues.get(k),k)
	m.restaurar(estado.duplicate(true))
	assert(c.bendicion(1)>0 and c.activo()==0 and m.escena.fichas[0].hoja.items.back()[1]==1)
	assert(m.escena.fichas[1].pg==t.pg and m.escena.fichas[0].recursos.actual[0]==1)
	var zip = b.base+"/editor.zip"
	assert(P.exportar(b.base,b.historia,zip,true))
	assert(P.importar(b.base,zip,"Ensayo")=="Ensayo")
	assert(R.leer(b.base+"/Ensayo")==b.reglas())
	print("EDITOR OK")
	quit()

func _finalize() -> void:
	if not directorio_temporal.is_empty():
		preload("res://tests/limpieza_temporal.gd").limpiar(directorio_temporal)
