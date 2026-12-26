extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	var m = preload("res://mesa.tscn").instantiate()
	m.proyeccion.ruta = "res://.godot/camara_%d.json"%Time.get_ticks_usec()
	root.add_child(m)
	for j in 4: await process_frame
	m.todo_niebla(false)
	var p = m.proyeccion
	for x in [0.25,0.55,0.7]:
		m.seleccionar(m.catalogo.actors.keys().find("eirik"))
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		e.position = m.origen+m.dimensiones()*Vector2(x,0.5)
		m.entrada(e)
	if DisplayServer.get_name()!="headless":
		m.alternar_visor()
		for j in 5: await process_frame
	var fs = m.escena.fichas
	var tam: Vector2 = p.medida()
	p.seguir(true)
	m.panel_combate.abrir()
	m.panel_combate.iniciar()
	p.zoom.value = 600
	p.avanzar(2.0)
	var i: int = m.combate.activo()
	var j: int = (i+1)%3
	m.elegido = j
	m.actualizar()
	var inicial: Rect2 = p.vista(tam)
	m.panel_combate.resolver()
	assert(p.accion)
	p.avanzar(0.4)
	assert(p.vista(tam)!=inicial)
	var previa: Rect2 = p.vista(tam)
	p.encuadrar_accion(i,[0,1,2])
	assert(p.vista(tam).is_equal_approx(previa))
	p.avanzar(0.4)
	var vista: Rect2 = p.vista(tam)
	for f in fs:
		assert(Rect2(Vector2.ZERO,tam).has_point(vista.position+m.posicion(f)/m.mapa.get_size()*vista.size))
	await create_timer(2.3).timeout
	assert(not p.accion and p.vista(tam).is_equal_approx(inicial) and p.zoom.value==600)
	p.permanencia.value = 3
	p.acercamiento.value = 1
	p.regreso.value = 0.5
	p.encuadrar_accion(i,[j])
	p.avanzar(3.25)
	assert(p.accion and p.retorno==0)
	p.avanzar(0.5)
	assert(is_equal_approx(p.retorno,0.5))
	p.regreso.value = 2
	p.avanzar(0.13)
	assert(not p.accion and p.vista(tam).is_equal_approx(inicial))
	p.permanencia.value = 0
	p.encuadrar_accion(i,[j])
	p.avanzar(0.51)
	assert(not p.accion)
	fs[j].estado.condiciones.invisible = 1
	p.encuadrar_accion(i,[j])
	assert(not p.accion)
	fs[j].estado.condiciones.clear()
	p.encuadrar_accion(i,[j])
	p.zoom.value = 400
	assert(not p.accion)
	p.automatica.button_pressed = false
	p.encuadrar_accion(i,[j])
	assert(not p.accion)
	p.automatica.button_pressed = true
	p.maximo.value = 150
	p.acercamiento.value = 0.25
	p.permanencia.value = 2
	p.encuadrar_accion(i,[i])
	p.avanzar(0.5)
	assert(is_equal_approx(p.tiempo,0.125))
	p.avanzar(0.5)
	assert(is_equal_approx(p.vista(tam).size.x,m.mapa.get_width()*p.ajuste(tam)*1.5))
	p.guardar_ajustes()
	p.maximo.value = 200
	await create_timer(0.45).timeout
	var otra = preload("res://mesa.tscn").instantiate()
	otra.proyeccion.ruta = p.ruta
	root.add_child(otra)
	assert(otra.proyeccion.activo=="Personal")
	otra.proyeccion.elegir_perfil(otra.proyeccion.perfiles.keys().find("Combate"))
	assert(otra.proyeccion.maximo.value==200 and otra.proyeccion.acercamiento.value==0.25)
	assert(otra.proyeccion.regreso.value==2 and otra.proyeccion.permanencia.value==2)
	otra.queue_free()
	if is_instance_valid(m.ventana): m.alternar_visor()
	print("ACCION OK")
	quit()
