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
	root.gui_cancel_drag()
	mesa.soltar_luz(final-mesa.tablero.global_position,datos_gui)
	for i in 4: await process_frame
	assert(mesa.luz.datos.luces.size()==3 and mesa.luz.datos.luces[2].tipo==5)
	assert(mesa.editor_luz.visible)
	assert(is_equal_approx(mesa.radio_directo.value,mesa.luz.datos.luces[2].radio))
	var barra: Rect2 = mesa.radio_directo.get_global_rect()
	var punto_barra := Vector2(barra.position.x+barra.size.x*0.8,barra.get_center().y)
	var clic_barra := InputEventMouseButton.new()
	clic_barra.button_index = MOUSE_BUTTON_LEFT
	clic_barra.position = punto_barra
	clic_barra.global_position = punto_barra
	clic_barra.pressed = true
	root.push_input(clic_barra)
	clic_barra.pressed = false
	root.push_input(clic_barra)
	await process_frame
	assert(mesa.luz.datos.luces[2].radio>10.0)
	mesa.radio_directo.value = 9.5
	mesa.intensidad_directa.value = 145
	assert(is_equal_approx(mesa.luz.datos.luces[2].radio,9.5))
	assert(is_equal_approx(mesa.luz.datos.luces[2].potencia,145))
	assert(is_equal_approx(mesa.campos_luz.radio.value,9.5))
	assert(is_equal_approx(mesa.campos_luz.potencia.value,145))
	var copia = JSON.parse_string(JSON.stringify(mesa.datos))
	assert(mesa.archivos.valida(copia))
	var guardada = copia.escenas[copia.mapa].luz.luces[2]
	assert(is_equal_approx(guardada.radio,9.5) and is_equal_approx(guardada.potencia,145))
	mesa.campos_luz.radio.value = 7.0
	assert(is_equal_approx(mesa.radio_directo.value,7.0))
	if "--captura" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/editor_luz.png")
	mesa.seleccionar_luz(0)
	assert(is_equal_approx(mesa.radio_directo.value,mesa.luz.datos.luces[0].radio))
	mesa.borrar_luz()
	assert(not mesa.editor_luz.visible)
	var anteriores: int = mesa.luz.datos.luces.size()
	boton.button_down.emit()
	var liberacion := InputEventMouseButton.new()
	liberacion.button_index = MOUSE_BUTTON_LEFT
	liberacion.pressed = false
	liberacion.position = final
	liberacion.global_position = final
	root.push_input(liberacion)
	await process_frame
	assert(mesa.luz.datos.luces.size()==anteriores+1 and mesa.luz.datos.luces[-1].tipo==5)
	assert(mesa.archivos.valida(mesa.datos))
	mesa.cancelar()
	assert(not mesa.puede_soltar_luz(centro,datos))
	print("LUCES ARRASTRABLES OK")
	quit()
