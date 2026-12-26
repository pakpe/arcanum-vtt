extends SceneTree

var dir := "res://.godot/atajos_buscador_%d" % Time.get_ticks_usec()
var m

func _initialize() -> void:
	call_deferred("probar")

func evento(tecla: int,ctrl := false,shift := false) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = tecla
	e.ctrl_pressed = ctrl
	e.shift_pressed = shift
	e.pressed = true
	return e

func crear_mesa():
	var mesa = preload("res://mesa.tscn").instantiate()
	mesa.biblioteca.base = dir
	root.add_child(mesa)
	return mesa

func probar() -> void:
	m = crear_mesa()
	for i in 5: await process_frame
	var a = m.atajos
	assert(a.coincide("buscar",evento(KEY_K,true)))
	assert(a.coincide("guardar",evento(KEY_S,true)))
	assert(a.coincide("rehacer",evento(KEY_Z,true,true)))
	assert(not a.asignar("buscar",evento(KEY_S,true)))
	assert(not a.asignar("buscar",evento(KEY_A,true)))
	assert(not a.asignar("buscar",evento(KEY_Z,true,true)))
	assert(not a.asignar("guardar",evento(KEY_F)))
	a.abrir()
	a.esperar("buscar")
	a.push_input(evento(KEY_M,true))
	await process_frame
	assert(a.esperando=="" and a.coincide("buscar",evento(KEY_M,true)))
	a.hide()
	assert(a.asignar("copiar",evento(KEY_Q,true)))
	assert(FileAccess.file_exists(a.ruta()))
	assert(a.coincide("buscar",evento(KEY_M,true)) and not a.coincide("buscar",evento(KEY_K,true)))
	var anterior := FileAccess.get_sha256(a.ruta())
	assert(not a.asignar("guardar",evento(KEY_Q,true)) and FileAccess.get_sha256(a.ruta())==anterior)
	m.arrastre = true
	m._unhandled_key_input(evento(KEY_M,true))
	assert(not m.buscador.visible and m.aviso.text.contains("Terminá"))
	m.arrastre = false
	m._unhandled_key_input(evento(KEY_M,true))
	assert(m.buscador.visible)
	var b = m.buscador
	b.consulta.text = "luz"
	b.actualizar()
	var luz := false
	for j in b.resultados.item_count:
		var d: Dictionary = b.resultados.get_item_metadata(j)
		if d.tipo=="accion" and d.id=="luz": luz = true
	assert(luz)
	b.consulta.text = "cronicas"
	b.actualizar()
	var i := -1
	for j in b.resultados.item_count:
		var d: Dictionary = b.resultados.get_item_metadata(j)
		if d.tipo=="accion" and d.id=="cronicas": i = j
	assert(i>=0)
	b.resultados.select(i)
	b.ejecutar()
	assert(not b.visible and m.cronicas.visible)
	var id: String = m.biblioteca.plantillas.keys()[0]
	var item: Dictionary = m.catalogo.actors[id]
	b.abrir()
	b.consulta.text = str(item.name)
	b.actualizar()
	i = -1
	for j in b.resultados.item_count:
		var d: Dictionary = b.resultados.get_item_metadata(j)
		if d.tipo=="recurso" and d.id==id: i = j
	assert(i>=0)
	b.resultados.select(i)
	b.ejecutar()
	assert(m.biblioteca.visible and m.biblioteca.grupo=="actors")
	assert(m.biblioteca.lista.get_item_metadata(m.biblioteca.lista.get_selected_items()[0])==id)
	m.biblioteca.hide()
	var arte := ""
	for candidato in m.catalogo.arte:
		if m.biblioteca.pertenece("arte",candidato) and not m.biblioteca.ocultos.has(candidato):
			arte = candidato
			break
	assert(arte!="")
	b.abrir()
	b.consulta.text = m.catalogo.arte[arte].name
	b.actualizar()
	i = -1
	for j in b.resultados.item_count:
		var d: Dictionary = b.resultados.get_item_metadata(j)
		if d.tipo=="recurso" and d.id==arte: i = j
	assert(i>=0)
	b.resultados.select(i)
	b.ejecutar()
	assert(m.biblioteca.visible and m.biblioteca.grupo=="arte")
	assert(m.biblioteca.ilustracion==null and m.cronicas.publico=="")
	m.biblioteca.hide()
	var obj := {"tipo":2,"x":.5,"y":.5,"capa":"Objetos","tam":1.0,"giro":0.0}
	m.escena.entorno = [obj]
	m.capas.abrir()
	m.capas.elegir(obj)
	m._unhandled_key_input(evento(KEY_Q,true))
	assert(m.edicion.portapapeles.get("tipo","")=="entorno")
	m.edicion.portapapeles.clear()
	m._unhandled_key_input(evento(KEY_C,true))
	assert(m.edicion.portapapeles.is_empty())
	m.escribir(1,"Prueba de atajos")
	assert(not m.cambios)
	m.escena.rejilla = not m.escena.rejilla
	m.marcar()
	assert(a.asignar("guardar",evento(KEY_R,true)))
	m._unhandled_key_input(evento(KEY_S,true))
	assert(m.cambios)
	m._unhandled_key_input(evento(KEY_R,true))
	assert(not m.cambios and m.archivos.cargar(1).escenas[m.datos.mapa].rejilla==m.escena.rejilla)
	var vieja = m
	vieja.queue_free()
	await process_frame
	m = crear_mesa()
	for j in 5: await process_frame
	assert(m.atajos.coincide("buscar",evento(KEY_M,true)))
	assert(m.atajos.coincide("copiar",evento(KEY_Q,true)))
	assert(m.atajos.coincide("guardar",evento(KEY_R,true)))
	assert(not m.atajos.coincide("copiar",evento(KEY_C,true)))
	m.atajos.restablecer()
	assert(m.atajos.coincide("buscar",evento(KEY_K,true)) and m.atajos.coincide("copiar",evento(KEY_C,true)))
	var archivo: String = m.atajos.ruta()
	var f := FileAccess.open(archivo,FileAccess.WRITE)
	assert(f!=null)
	f.store_string("{")
	f.close()
	var firma := FileAccess.get_sha256(archivo)
	m.queue_free()
	await process_frame
	m = crear_mesa()
	for j in 5: await process_frame
	assert(m.atajos.coincide("buscar",evento(KEY_K,true)))
	assert(FileAccess.get_sha256(archivo)==firma)
	print("ATAJOS Y BUSCADOR OK")
	quit()

func _finalize() -> void:
	preload("res://tests/limpieza_temporal.gd").limpiar(dir)
