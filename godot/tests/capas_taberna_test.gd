extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	var m = load("res://mesa.tscn").instantiate()
	m.biblioteca.base = ProjectSettings.globalize_path("res://../build/prueba-capas-taberna")
	root.add_child(m)
	for i in 5: await process_frame
	assert(m.capas.botones_taberna.size()==16)
	for i in 16:
		var boton: Button = m.capas.botones_taberna[i]
		assert(boton.icon != null and boton.get_parent().columns==4)
		m.capas.iniciar(i+6)
		assert(m.capas.pendiente==i+6 and boton.button_pressed)
		var obj := {"tipo":i+6,"x":.5,"y":.5,"capa":"Objetos","tam":1.0,"giro":0.0}
		assert(m.capas.valida({"entorno":[obj]}))
	for i in range(22,54):
		assert(m.capas.botones_objetos.has(i) and m.capas.texturas.has(i))
		assert(m.capas.valida({"entorno":[{"tipo":i,"x":.5,"y":.5,"capa":"Objetos","tam":1.0,"giro":0.0}]}))
	assert(not m.capas.valida({"entorno":[{"tipo":54,"x":.5,"y":.5,"capa":"Objetos","tam":1.0,"giro":0.0}]}))
	m.capas.abrir()
	assert(m.capas.grupos_objetos.has("Muros y estructuras") and not m.capas.grupos_objetos["Muebles"].visible)
	var grilla: GridContainer = m.capas.grupos_objetos["Muebles"]
	var cabecera: Button = m.capas.get_child(grilla.get_index()-1)
	cabecera.pressed.emit()
	assert(grilla.visible and cabecera.text.ends_with("▾"))
	cabecera.pressed.emit()
	assert(not grilla.visible)
	var centro: Vector2 = m.origen+m.dimensiones()*.5
	var datos := {"arcanum_objeto":m.get_instance_id(),"tipo":6}
	assert(m.puede_soltar_recurso(centro,datos))
	assert(not m.puede_soltar_recurso(m.origen-Vector2.ONE,datos))
	m.soltar_recurso(centro,datos)
	assert(m.capas.seleccionado.tipo==6 and m.capas.objetos().size()==1)
	var obj: Dictionary = m.capas.seleccionado
	var radio: float = obj.tam*m.config.paso*m.factor()*.5
	var pulsar := InputEventMouseButton.new()
	pulsar.button_index = MOUSE_BUTTON_LEFT
	pulsar.pressed = true
	pulsar.position = centro+Vector2(radio,0)
	m.capas.entrada(pulsar)
	var mover := InputEventMouseMotion.new()
	mover.button_mask = MOUSE_BUTTON_MASK_LEFT
	mover.position = centro+Vector2(radio*1.5,0)
	m.capas.entrada(mover)
	assert(obj.tam>2.2)
	pulsar.pressed = false
	m.capas.entrada(pulsar)
	radio = obj.tam*m.config.paso*m.factor()*.5
	pulsar.pressed = true
	pulsar.position = centro+Vector2(0,-radio-24)
	m.capas.entrada(pulsar)
	mover.position = centro+Vector2(radio+24,0)
	m.capas.entrada(mover)
	assert(is_equal_approx(obj.giro,90.0))
	pulsar.pressed = false
	m.capas.entrada(pulsar)
	assert(m.capas.valida({"entorno":[obj]}))
	m.edicion.revertir(false)
	assert(is_equal_approx(obj.giro,0.0))
	m.edicion.revertir(true)
	assert(is_equal_approx(obj.giro,90.0))
	m.capas.activar_agua(false)
	pulsar.position = centro
	pulsar.pressed = true
	m.capas.entrada(pulsar)
	pulsar.pressed = false
	m.capas.entrada(pulsar)
	var punto_agua: Vector2 = m.mapa.get_size()*.5
	assert(m.capas.agua.oculta(punto_agua))
	assert(not m.capas.agua.oculta(Vector2.ZERO))
	var borde: Vector2 = punto_agua+Vector2(m.config.paso*m.capas.radio_agua.value*.8,0)
	var alpha_borde: float = m.capas.agua.imagen.get_pixelv(m.capas.agua.pixel(borde)).a
	assert(alpha_borde>0.05 and alpha_borde<0.95)
	assert(m.capas.botones_agua.size()==4)
	for b in m.capas.botones_agua: assert(b.icon!=null and b.get_parent()==m.capas.grupos_objetos["Agua"])
	if "--visual" in OS.get_cmdline_user_args():
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		var primera: Image = m.capas.agua_vista.get_texture().get_image()
		assert(primera.get_pixel(256,256).a>0.5)
		assert(primera.get_pixel(0,0).a<0.01)
		await create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		var segunda: Image = m.capas.agua_vista.get_texture().get_image()
		assert(primera.get_data()!=segunda.get_data())
		segunda.save_png("res://../build/agua-prueba.png")
	var guardada: String = m.escena.agua
	assert(m.capas.valida({"agua":guardada}))
	var partida: Dictionary = JSON.parse_string(JSON.stringify(m.datos))
	assert(m.archivos.valida(partida) and partida.escenas[partida.mapa].agua==guardada)
	assert(not m.capas.valida({"agua":42}))
	m.capas.cargar_agua()
	assert(m.capas.agua.oculta(punto_agua))
	m.capas.activar_agua(true)
	pulsar.pressed = true
	m.capas.entrada(pulsar)
	pulsar.pressed = false
	m.capas.entrada(pulsar)
	assert(not m.capas.agua.oculta(punto_agua))
	m.capas.deshacer_agua()
	assert(m.capas.agua.oculta(punto_agua))
	m.capas.elegir_agua(2)
	assert(m.capas.estilo_agua==2 and m.capas.botones_agua[2].button_pressed)
	var otro: Vector2 = m.mapa.get_size()*Vector2(.75,.75)
	var otro_pantalla: Vector2 = m.origen+otro*m.factor()
	pulsar.position = otro_pantalla
	pulsar.pressed = true
	m.capas.entrada(pulsar)
	pulsar.pressed = false
	m.capas.entrada(pulsar)
	assert(absf(m.capas.agua.imagen.get_pixelv(m.capas.agua.pixel(otro)).r-2.0/3.0)<0.02)
	assert(m.capas.agua.imagen.get_pixelv(m.capas.agua.pixel(punto_agua)).r<0.02)
	var agua_mixta: String = m.escena.agua
	m.capas.cargar_agua()
	assert(m.escena.agua==agua_mixta and absf(m.capas.agua.imagen.get_pixelv(m.capas.agua.pixel(otro)).r-2.0/3.0)<0.02)
	print("CAPAS TABERNA OK")
	quit()
