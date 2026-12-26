extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	AudioServer.set_bus_mute(0,true)
	var m = load("res://mesa.tscn").instantiate()
	m.biblioteca.base = "user://pruebas_audio_"+Crypto.new().generate_random_bytes(8).hex_encode()
	root.add_child(m)
	for i in 5: await process_frame
	var panel = m.mezcla
	panel.abrir()
	var vistos := {}
	for clave in panel.canales:
		var c = panel.canales[clave]
		c.fundido.value = 0
		for id in c.botones:
			assert(not vistos.has(id))
			vistos[id] = true
			c.botones[id].pressed.emit()
			assert(c.activo!=null and c.activo.playing and c.uid==id and c.activo.stream.get_length()>0)
			assert(c.botones[id].button_pressed)
			print(clave," · ",id," · ",c.activo.stream.get_length())
	assert(vistos.size()==15)
	if DisplayServer.get_name()!="headless":
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://mezclador.png")
	panel.detener_todo()
	var b = m.biblioteca
	panel.biblioteca()
	var archivo := "user://Bosque.wav"
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.data = PackedByteArray([0,0,1,0,1,0,0,0])
	assert(wav.save_to_wav(archivo)==OK)
	b.importar([archivo])
	assert(b.lista.item_count==1)
	var item = m.catalogo.audio[b.lista.get_item_metadata(0)]
	assert(b.categoria_audio(item)=="ambiente")
	b.botones_audio.musica.pressed.emit()
	assert(b.categoria_audio(item)=="musica")
	b.hide()
	assert(panel.canales.musica.botones.has(item.uid))
	assert(not panel.canales.ambiente.botones.has(item.uid) and not panel.canales.efectos.botones.has(item.uid))
	var tags = load("res://etiquetas.gd").leer(b.base.path_join(b.historia),b.registros[b.historia])
	assert("Música" in tags[item.uid])
	print("CATEGORIAS OK")
	quit()
