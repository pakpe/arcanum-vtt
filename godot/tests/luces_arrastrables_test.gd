extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	if DisplayServer.get_name()=="headless": root.size = Vector2i(1280,720)
	var mesa = preload("res://mesa.tscn").instantiate()
	root.add_child(mesa)
	for i in 6: await process_frame
	mesa.abrir_luces()
	for i in 4: await process_frame
	assert(mesa.tipo_luz.columns==4 and mesa.tipo_luz.item_count==8)
	var datos := {"arcanum_luz":mesa.get_instance_id(),"tipo":6}
	var centro: Vector2 = mesa.origen+mesa.dimensiones()*Vector2(.5,.5)
	assert(mesa.puede_soltar_luz(centro,datos))
	assert(not mesa.puede_soltar_luz(centro,{"arcanum_luz":-1,"tipo":6}))
	assert(not mesa.puede_soltar_luz(centro,{"arcanum_luz":mesa.get_instance_id(),"tipo":8}))
	assert(not mesa.puede_soltar_luz(mesa.origen-Vector2.ONE,datos))
	mesa.soltar_luz(centro,datos)
	assert(mesa.luz.datos.luces.size()==1)
	assert(mesa.luz.datos.luces[0].tipo==6 and is_equal_approx(mesa.luz.datos.luces[0].x,.5))
	assert(preload("res://iluminacion.gd").valida(mesa.luz.datos))
	mesa.tipo_luz.elegir(4)
	assert(mesa.luz.datos.luces[0].tipo==6 and mesa.fuente==-1)
	mesa.soltar_luz(centro,{"arcanum_luz":mesa.get_instance_id(),"tipo":4})
	assert(mesa.luz.datos.luces.size()==2 and mesa.luz.datos.luces[1].tipo==4)
	var boton: Button = mesa.tipo_luz.get_child(5)
	var inicio := boton.get_global_rect().get_center()
	var final: Vector2 = mesa.tablero.global_position+mesa.origen+mesa.dimensiones()*Vector2(.3,.3)
	var pulsar := InputEventMouseButton.new()
	pulsar.button_index = MOUSE_BUTTON_LEFT
	pulsar.position = inicio
	pulsar.global_position = inicio
	pulsar.pressed = true
	root.push_input(pulsar)
	await process_frame
	var mover := InputEventMouseMotion.new()
	mover.position = inicio+Vector2(-18,0)
	mover.global_position = mover.position
	mover.relative = Vector2(-18,0)
	mover.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(mover)
	await process_frame
	assert(root.gui_is_dragging())
	mover.position = final
	mover.global_position = final
	mover.relative = final-inicio
	root.push_input(mover)
	await process_frame
	var datos_gui = root.gui_get_drag_data()
	assert(mesa.puede_soltar_luz(final-mesa.tablero.global_position,datos_gui))
	mesa.soltar_luz(final-mesa.tablero.global_position,datos_gui)
	for i in 4: await process_frame
	assert(mesa.luz.datos.luces.size()==3 and mesa.luz.datos.luces[2].tipo==5)
	assert(mesa.archivos.valida(mesa.datos))
	mesa.cancelar()
	assert(not mesa.puede_soltar_luz(centro,datos))
	print("LUCES ARRASTRABLES OK")
	quit()
