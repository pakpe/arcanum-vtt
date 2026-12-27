extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	AudioServer.set_bus_mute(0,true)
	if DisplayServer.get_name()=="headless": root.size = Vector2i(1280,720)
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 6: await process_frame
	var musica = m.mezcla.canales.musica
	var ambiente = m.mezcla.canales.ambiente
	var fx = m.mezcla.canales.efectos
	m.mezcla.abrir()
	for i in 5: await process_frame
	for c in [musica,ambiente,fx]:
		assert(c.rejilla.columns==4)
		for boton in c.botones.values():
			var celda: AspectRatioContainer = boton.get_parent()
			assert(is_equal_approx(celda.ratio,1.0))
			assert(absf(boton.size.x-boton.size.y)<1.1)
			assert(boton.size.y<=celda.size.y+1.1)
	for c in [musica,ambiente,fx]: c.fundido.value = 0
	musica.botones["incluido_senderos"].pressed.emit()
	musica.botones["incluido_taberna"].pressed.emit()
	ambiente.botones["incluido_lluvia"].pressed.emit()
	ambiente.botones["incluido_noche"].pressed.emit()
	fx.botones["incluido_campana"].pressed.emit()
	fx.botones["incluido_trueno"].pressed.emit()
	assert(musica.pistas.size()==2 and ambiente.pistas.size()==2 and fx.pistas.size()==2)
	for c in [musica,ambiente,fx]:
		for voz in c.pistas.values(): assert(voz.playing and voz.bus==c.bus)
	musica.botones["incluido_senderos"].pressed.emit()
	assert(not musica.pistas.has("incluido_senderos") and musica.pistas.has("incluido_taberna"))
	assert(ambiente.pistas.size()==2 and fx.pistas.size()==2)
	musica.silencio.button_pressed = true
	assert(AudioServer.is_bus_mute(AudioServer.get_bus_index(musica.bus)))
	assert(not AudioServer.is_bus_mute(AudioServer.get_bus_index(ambiente.bus)))
	m.mezcla.detener_todo()
	for c in [musica,ambiente,fx]:
		assert(c.pistas.is_empty())
		for voz in c.voces: assert(not voz.playing)
	print("MEZCLA SIMULTANEA OK")
	quit()
