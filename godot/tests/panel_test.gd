extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func esperar() -> void:
	for i in 8: await process_frame

func probar() -> void:
	# El controlador headless usa 64×64 por defecto; probar un tamaño de ventana real.
	if DisplayServer.get_name()=="headless": root.size = Vector2i(1280,720)
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	await esperar()
	var ui = m.ui
	var ancho: float = m.tablero.size.x
	ui.plegar.pressed.emit()
	await create_timer(0.07).timeout
	assert(ui.apertura>0 and ui.apertura<1)
	await create_timer(0.30).timeout
	await esperar()
	assert(m.tablero.size.x>ancho+340)
	ui.plegar.pressed.emit()
	await create_timer(0.32).timeout
	await esperar()
	assert(is_equal_approx(m.tablero.size.x,ancho))
	ui.reducido.button_pressed = true
	ui.plegar.pressed.emit()
	assert(ui.apertura==0)
	ui.plegar.pressed.emit()
	assert(ui.apertura==1)
	ui.reducido.button_pressed = false
	var clic := InputEventMouseButton.new()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	ui.borde.gui_input.emit(clic)
	var mover := InputEventMouseMotion.new()
	mover.button_mask = MOUSE_BUTTON_MASK_LEFT
	mover.position = Vector2(-68,100)
	ui.borde.gui_input.emit(mover)
	clic.pressed = false
	ui.borde.gui_input.emit(clic)
	await esperar()
	assert(m.tablero.size.x<ancho)
	if DisplayServer.get_name()!="headless":
		var previo := root.mode
		var e := InputEventKey.new()
		e.keycode = KEY_F11
		e.pressed = true
		root.push_input(e)
		await esperar()
		assert(root.mode==Window.MODE_FULLSCREEN)
		m.alternar_visor()
		await esperar()
		var area := DisplayServer.screen_get_usable_rect(root.current_screen)
		print("Visor ",m.ventana.position," ",m.ventana.size," monitor ",area)
		assert(area.encloses(Rect2i(m.ventana.position-Vector2i(0,30),m.ventana.size+Vector2i(0,30))))
		m.ventana.position = area.position
		m.centrar_visor()
		await esperar()
		assert(m.ventana.position.y>=area.position.y+30)
		var esc := InputEventKey.new()
		esc.keycode = KEY_ESCAPE
		esc.pressed = true
		m.ventana.window_input.emit(esc)
		await esperar()
		assert(m.ventana==null)
		root.push_input(e)
		await esperar()
		print("Modo ",previo," -> ",root.mode)
		assert(root.mode==previo)
	print("PANEL OK")
	quit()
