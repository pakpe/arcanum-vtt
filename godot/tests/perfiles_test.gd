extends SceneTree
var ruta := "res://.godot/perfiles_%d.json"%Time.get_ticks_usec()

func _initialize() -> void:
	call_deferred("probar")

func mesa():
	var m = preload("res://mesa.tscn").instantiate()
	m.proyeccion.ruta = ruta
	root.add_child(m)
	return m

func elegir(p,nombre: String) -> void:
	for i in p.selector.item_count:
		if p.selector.get_item_text(i)==nombre:
			p.selector.select(i)
			p.selector.item_selected.emit(i)
			return
	assert(false)

func probar() -> void:
	var archivo := FileAccess.open(ruta,FileAccess.WRITE)
	archivo.store_string(JSON.stringify({"version":1,"maximo":350,"permanencia":2.5}))
	archivo.close()
	var m = mesa()
	var p = m.proyeccion
	m.ui.abrir_extra("visor")
	assert(p.activo=="Personal" and p.maximo.value==350 and p.permanencia.value==2.5)
	elegir(p,"Combate")
	assert(p.seguimiento and p.automatica.button_pressed and p.zoom.value==250)
	p.nombre_perfil.text = "Bosque"
	p.crear_perfil()
	p.zoom.value = 375
	p.regreso.value = 2.5
	p.seguir(false)
	elegir(p,"Exploración")
	assert(not p.seguimiento and not p.automatica.button_pressed)
	elegir(p,"Cinemática")
	assert(p.permanencia.value==3.0 and p.automatica.button_pressed)
	elegir(p,"Bosque")
	assert(p.zoom.value==375 and p.regreso.value==2.5 and not p.seguimiento)
	p.nombre_perfil.text = "Puerto"
	p.crear_perfil(true)
	await create_timer(0.5).timeout
	m.queue_free()
	await process_frame
	m = mesa()
	p = m.proyeccion
	assert(p.activo=="Puerto" and p.zoom.value==375 and p.regreso.value==2.5)
	assert(not p.perfiles.has("Bosque"))
	p.borrar_perfil()
	m.confirmar.confirmed.emit()
	m.confirmar.hide()
	assert(not p.perfiles.has("Puerto"))
	elegir(p,"Personal")
	assert(p.maximo.value==350)
	m.archivos.base = "res://.godot/perfil_combate_%d_"%Time.get_ticks_usec()
	for j in 4: await process_frame
	m.seleccionar(2)
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = m.tablero.size/2
	m.entrada(e)
	elegir(p,"Exploración")
	p.zoom.value = 175
	m.panel_combate.abrir()
	m.panel_combate.iniciar()
	assert(p.activo=="Combate" and p.seguimiento and p.zoom.value==250)
	assert(m.archivos.guardar(1,m.datos))
	elegir(p,"Cinemática")
	m.panel_combate.avanzar(1)
	assert(p.activo=="Cinemática")
	m.panel_combate.terminar()
	assert(p.activo=="Exploración" and p.zoom.value==175 and not p.seguimiento)
	elegir(p,"Personal")
	m.restaurar(m.archivos.cargar(1))
	assert(p.activo=="Combate")
	m.combate.retirar(0)
	m.marcar()
	assert(p.activo=="Exploración" and p.zoom.value==175)
	elegir(p,"Cinemática")
	p.nombre_perfil.text = "Emboscada"
	p.crear_perfil()
	var indice: int = p.perfiles.keys().find("Emboscada")
	p.selector_iniciativa.select(indice)
	p.selector_iniciativa.item_selected.emit(indice)
	p.nombre_perfil.text = "Duelo"
	p.crear_perfil(true)
	elegir(p,"Exploración")
	m.panel_combate.iniciar()
	assert(p.activo=="Duelo" and p.zoom.value==200)
	p.cambio_iniciativa.button_pressed = false
	m.panel_combate.terminar()
	assert(p.activo=="Exploración")
	m.panel_combate.iniciar()
	assert(p.activo=="Exploración" and p.selector_iniciativa.disabled)
	elegir(p,"Personal")
	m.panel_combate.terminar()
	assert(p.activo=="Personal")
	p.guardar_ajustes()
	var otra = mesa()
	assert(otra.proyeccion.perfil_iniciativa=="Duelo" and not otra.proyeccion.cambio_iniciativa.button_pressed)
	otra.queue_free()
	print("PERFILES OK")
	quit()
