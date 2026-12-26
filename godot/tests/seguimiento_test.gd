extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	var m = preload("res://mesa.tscn").instantiate()
	m.proyeccion.ruta = ""
	root.add_child(m)
	for j in 5: await process_frame
	m.todo_niebla(false)
	var p = m.proyeccion
	var tam := Vector2(1920,1080)
	for x in [0.3,0.7]:
		m.seleccionar(2)
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		e.position = m.origen+m.dimensiones()*Vector2(x,0.5)
		m.entrada(e)
	if DisplayServer.get_name()!="headless": m.alternar_visor()
	p.zoom.value = 400
	p.interruptores[1].button_pressed = true
	m.panel_combate.abrir()
	m.panel_combate.iniciar()
	assert(p.activo=="Combate" and p.zoom.value==250)
	p.zoom.value = 400
	var f = m.escena.fichas[m.combate.activo()]
	assert(p.interruptores[0].button_pressed)
	assert(p.en_movimiento)
	p.avanzar(2.0)
	assert(p.centro.is_equal_approx(m.posicion(f)/m.mapa.get_size()))
	var primera = p.vista(tam)
	var inicial: Vector2 = p.centro
	m.panel_combate.avanzar(1)
	assert(p.centro==inicial)
	p.rapidez.value = 0.5
	p.avanzar(0.1)
	var distancia := inicial.distance_to(p.centro)
	assert(distancia>0 and distancia<inicial.distance_to(p.destino))
	assert(p.vista(tam)!=primera and p.zoom.value==400)
	var intermedio: Vector2 = p.centro
	m.panel_combate.avanzar(-1)
	assert(p.centro==intermedio)
	p.avanzar(3.0)
	assert(p.vista(tam)==primera)
	p.rapidez.value = 2.0
	m.panel_combate.avanzar(1)
	p.avanzar(0.1)
	assert(inicial.distance_to(p.centro)>distancia)
	m.panel_combate.avanzar(-1)
	p.avanzar(1.0)
	f.x = 0.5
	m.marcar()
	assert(p.en_movimiento and p.centro==inicial)
	p.avanzar(0.05)
	assert(p.vista(tam)!=primera)
	var fija = p.vista(tam)
	f.estado.condiciones.invisible = 1
	f.x = 0.7
	m.marcar()
	p.avanzar(1.0)
	assert(p.vista(tam)==fija)
	f.estado.condiciones.clear()
	m.todo_niebla(true)
	assert(p.vista(tam)==fija)
	p.interruptores[0].button_pressed = false
	m.todo_niebla(false)
	m.panel_combate.avanzar(1)
	assert(p.vista(tam)==fija and p.zoom.value==400 and not p.interruptores[1].button_pressed)
	p.seguir(true)
	m.ui.reducido.button_pressed = true
	assert(not p.en_movimiento and p.centro==p.destino)
	m.ui.reducido.button_pressed = false
	p.rapidez.value = 1.0
	m.panel_combate.avanzar(-1)
	var desde: Vector2 = p.centro
	var objetivo: Vector2 = p.destino
	if desde==objetivo:
		m.escena.fichas[m.combate.activo()].x = 0.4
		m.marcar()
		objetivo = p.destino
	await create_timer(0.18).timeout
	assert(p.centro!=desde and p.centro!=objetivo)
	p.seguir(false)
	var quieta: Vector2 = p.centro
	await create_timer(0.12).timeout
	assert(p.centro==quieta and p.zoom.value==400)
	p.seguir(true)
	await create_timer(1.6).timeout
	assert(p.centro==objetivo and not p.en_movimiento)
	p.zoom.value = 350
	m.panel_combate.terminar()
	assert(p.activo=="Personal" and p.zoom.value==400 and m.zoom==1)
	for j in 6: await process_frame
	if is_instance_valid(m.ventana): m.alternar_visor()
	print("SEGUIMIENTO OK")
	quit()
