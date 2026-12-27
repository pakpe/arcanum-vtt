extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	AudioServer.set_bus_mute(0,true)
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 5: await process_frame
	var d = m.dado
	assert(d.caras.size()==20)
	for i in 20:
		var cara: Dictionary = d.caras[i]
		assert(cara.centro.is_equal_approx(-d.caras[19-i].centro))
		assert((cara.base.transposed()*cara.centro).normalized().is_equal_approx(Vector3.BACK))
	m.todo_niebla(false)
	if DisplayServer.get_name()!="headless":
		m.alternar_visor()
		for i in 5: await process_frame
	var fx = m.mezcla.canales.efectos
	var captura := AudioEffectCapture.new()
	captura.buffer_length = 2
	AudioServer.add_bus_effect(AudioServer.get_bus_index(fx.bus),captura)
	d.boton.pressed.emit()
	assert(d.sonido.playing and d.sonido.bus==fx.bus and d.sonido.stream==d.INDIVIDUAL)
	assert(d.permanencia==5.0)
	assert(d.girando and d.boton.disabled and d.resultado in range(1,21))
	var valor: int = d.resultado
	d.lanzar()
	assert(d.resultado==valor)
	await create_timer(0.55).timeout
	assert(d.girando)
	var pico := 0.0
	for muestra in captura.get_buffer(captura.get_frames_available()):
		pico = maxf(pico,muestra.abs().length())
	assert(pico>.001)
	print("Rodadura · pico ",pico)
	await create_timer(d.duracion-0.45).timeout
	assert(not d.girando and not d.boton.disabled and m.aviso.text.ends_with(str(valor)))
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/ui_dado.png")
		assert(d.publico.visible and d.publico.size==m.pantalla.size)
		m.pausa.button_pressed = true
		for i in 5: await process_frame
		assert(not d.publico.visible)
		m.alternar_visor()
	assert(not d.sonido.playing)
	d._process(3.0)
	assert(d.is_processing())
	d._process(2.0)
	assert(not d.is_processing())
	d.lanzar([6,8])
	assert(d.sonido.playing and d.sonido.stream==d.GRUPO and d.permanencia==7.0)
	d._process(d.duracion+0.1)
	m.ui.reducido.button_pressed = true
	d.lanzar()
	assert(not d.girando and not d.sonido.playing)
	print("DADO OK")
	quit()
