extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func escoger(c,id: String) -> void:
	assert(c.botones.has(id))
	c.botones[id].pressed.emit()
	assert(c.activo!=null and c.uid==id)

func probar() -> void:
	# Medir las tres salidas sin emitir las muestras por los parlantes.
	AudioServer.set_bus_mute(0,true)
	var cantidad := AudioServer.bus_count
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 6: await process_frame
	m.archivos.base = "res://.godot/mezcla_%d_"%Time.get_ticks_usec()
	var mapa: String = m.datos.mapa
	var anterior: Dictionary = m.datos.duplicate(true)
	var panel = m.mezcla
	var musica = panel.canales.musica
	var ambiente = panel.canales.ambiente
	var fx = panel.canales.efectos
	assert(AudioServer.bus_count==cantidad+3 and m.magia.fx.sonido.bus==fx.bus)
	m.ui.botones.mezcla.pressed.emit()
	assert(panel.visible and m.ui.activo=="mezcla" and not m.escena.has("mezcla"))
	var capturas := {}
	for c in [musica,ambiente,fx]:
		var captura := AudioEffectCapture.new()
		captura.buffer_length = 3
		AudioServer.add_bus_effect(AudioServer.get_bus_index(c.bus),captura)
		capturas[c.bus] = captura
		assert(c.activo==null and not c.botones.is_empty())
	musica.automatico.button_pressed = true
	ambiente.automatico.button_pressed = true
	musica.volumen.value = 36
	ambiente.volumen.value = 61
	fx.volumen.value = 74
	musica.fundido.value = .3
	ambiente.fundido.value = .5
	for c in [musica,ambiente,fx]:
		for id in c.botones: assert(panel.fuentes[id].categoria==c.clave)
	assert(not musica.botones.has("incluido_lluvia") and not fx.botones.has("incluido_senderos"))
	escoger(musica,"incluido_senderos")
	escoger(ambiente,"incluido_lluvia")
	escoger(fx,"incluido_campana")
	assert(musica.activo.playing and ambiente.activo.playing and fx.activo.playing)
	assert(musica.activo.volume_linear<.1 and fx.activo.volume_linear>.99)
	assert(musica.activo.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD and fx.activo.stream.loop_mode==AudioStreamWAV.LOOP_DISABLED)
	await create_timer(.9).timeout
	assert(musica.activo.volume_linear>.99 and ambiente.transiciones.is_empty())
	for bus in capturas:
		var captura: AudioEffectCapture = capturas[bus]
		var pico := 0.
		var n := captura.get_frames_available()
		if n>0:
			for muestra in captura.get_buffer(n): pico = maxf(pico,muestra.abs().length())
		print("Audio ",bus," · ",n," muestras · pico ",pico)
		assert(pico>.0001)
	if "--captura" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/mezcla.png")
	var im := AudioServer.get_bus_index(musica.bus)
	var ia := AudioServer.get_bus_index(ambiente.bus)
	assert(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(im)),.36))
	musica.silencio.button_pressed = true
	assert(AudioServer.is_bus_mute(im) and not AudioServer.is_bus_mute(ia) and ambiente.activo.playing)
	musica.silencio.button_pressed = false
	ambiente.bucle.button_pressed = false
	assert(ambiente.activo.stream.loop_mode==AudioStreamWAV.LOOP_DISABLED)
	ambiente.bucle.button_pressed = true
	var saliente = ambiente.activo
	escoger(ambiente,"incluido_noche")
	assert(saliente.playing and ambiente.activo!=saliente and ambiente.transiciones.size()==2)
	await create_timer(.7).timeout
	assert(not saliente.playing and ambiente.activo.playing)
	fx.parar.pressed.emit()
	assert(fx.activo==null and ambiente.activo.playing)
	assert(m.archivos.guardar(1,m.datos))
	var guardada: Dictionary = m.archivos.cargar(1)
	assert(guardada.escenas[mapa].mezcla==panel.datos)
	var invalida := guardada.duplicate(true)
	invalida.escenas[mapa].mezcla.musica.volumen = 500
	assert(not m.archivos.valida(invalida))
	var otro: String = m.catalogo.maps.keys().filter(func(k): return k!=mapa)[0]
	assert(m.abrir(otro))
	await create_timer(.7).timeout
	assert(musica.activo==null and ambiente.activo==null)
	assert(not m.escena.has("mezcla") and not ambiente.voces[0].playing and not ambiente.voces[1].playing)
	assert(m.abrir(mapa))
	assert(musica.activo.playing and ambiente.activo.playing and fx.activo==null)
	assert(ambiente.uid=="incluido_noche" and musica.config().volumen==36)
	m.restaurar(guardada)
	assert(musica.activo.playing and ambiente.activo.playing and fx.activo==null)
	musica.silencio.button_pressed = true
	ambiente.volumen.value = 10
	await create_timer(.65).timeout
	var anterior_ambiente = ambiente.activo
	assert(m.abrir(otro))
	assert(not musica.voces[0].playing and not musica.voces[1].playing)
	assert(anterior_ambiente.volume_linear<.2)
	panel.detener_todo()
	for c in [musica,ambiente,fx]:
		assert(c.transiciones.is_empty() and not c.voces[0].playing and not c.voces[1].playing)
	m.restaurar(anterior)
	assert(not m.escena.has("mezcla") and fx.config().volumen==100 and musica.activo==null)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.archivos.ruta(1)))
	m.queue_free()
	await process_frame
	assert(AudioServer.bus_count==cantidad)
	print("MEZCLA OK")
	quit()