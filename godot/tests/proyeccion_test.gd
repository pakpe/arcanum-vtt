extends SceneTree

func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(1280,720)
	call_deferred("probar")

func esperar() -> void:
	for i in 8: await process_frame

func captura(m) -> PackedByteArray:
	m.pantalla.queue_redraw()
	await esperar()
	await RenderingServer.frame_post_draw
	return m.ventana.get_texture().get_image().get_data()

func escalados(m) -> void:
	var principal = root.size
	var tablero = m.tablero.size
	var p = m.proyeccion
	var inicial = m.datos.mapa
	var otro = m.catalogo.maps.keys().filter(func(k): return k!=inicial)[0]
	for caso in [[1280,720,1.0],[1500,900,1.25],[1440,900,1.5],[1600,900,2.0]]:
		var px := Vector2i(caso[0],caso[1])
		var factor: float = caso[2]
		m.ventana.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		m.ventana.content_scale_factor = factor
		m.ventana.size = px
		await esperar()
		var logico = Vector2(px)/factor
		print("Visor ",m.ventana.size," a ",factor*100,"% · contenido ",m.pantalla.size)
		assert(m.ventana.size==px and m.pantalla.size.distance_to(logico)<2)
		assert(root.size==principal and m.tablero.size==tablero)
		for id in [otro,inicial]:
			assert(m.abrir(id))
			m.todo_niebla(false)
			p.reiniciar()
			await esperar()
			var vista: Rect2 = p.vista(p.medida())
			assert(vista.get_center().distance_to(logico/2)<2)
			assert(vista.size.x<=logico.x+2 and vista.size.y<=logico.y+2)
			assert(is_equal_approx(vista.size.aspect(),m.mapa.get_size().aspect()))
			p.zoom.value = 250
			assert(p.vista(p.medida()).size.is_equal_approx(vista.size*2.5))
		var mapa = await captura(m)
		m.cronicas.publico = "El paso está abierto"
		var pista = await captura(m)
		assert(pista!=mapa)
		m.escena.cronica = "Secreto "+str(factor)
		assert(await captura(m)==pista)
		m.pausa.button_pressed = true
		await captura(m)
		var negro = m.ventana.get_texture().get_image()
		negro.convert(Image.FORMAT_RGB8)
		var vacio := Image.create_empty(px.x,px.y,false,Image.FORMAT_RGB8)
		vacio.fill(Color.BLACK)
		assert(negro.get_data()==vacio.get_data())
		m.pausa.button_pressed = false
		assert(await captura(m)==pista)
		m.cronicas.publico = ""
		assert(await captura(m)==mapa)
	m.ventana.content_scale_factor = 1.0
	p.reiniciar()

func probar() -> void:
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	await esperar()
	m.ui.abrir_extra("visor")
	var p = m.proyeccion
	if "--paquete" in OS.get_cmdline_user_args():
		assert(OS.get_user_data_dir().begins_with(OS.get_cmdline_user_args()[-1]+"/"))
		assert(p.pagina_cast()!="")
		print("Página de proyección integrada OK")
	await esperar()
	print("Monitores ",p.monitor.item_count)
	var anterior = m.tablero.size
	var tam := Vector2(1920,1080)
	var original: Rect2 = p.vista(tam)
	p.zoom.value = 300
	p.centro = Vector2(0.26,0.35)
	p.actualizar()
	var v: Rect2 = p.vista(tam)
	assert(v.size.is_equal_approx(original.size*3))
	assert(v.encloses(Rect2(Vector2.ONE,tam-Vector2.ONE*2)))
	assert(m.zoom==1 and m.tablero.size==anterior)
	m.ui.zoom(4.0)
	assert(p.vista(tam)==v)
	p.copiar()
	assert(p.zoom.value>100)
	p.reiniciar()
	assert(p.vista(tam)==original)
	if DisplayServer.get_name()!="headless":
		m.alternar_visor()
		await esperar()
		await escalados(m)
		p.proyectar()
		await esperar()
		print("Monitor ",m.ventana.current_screen," modo ",m.ventana.mode," tamaño ",m.pantalla.size)
		assert(m.ventana.mode==Window.MODE_FULLSCREEN and m.ventana.current_screen==p.monitor.selected)
		m.todo_niebla(false)
		p.zoom.value = 300
		p.centro = Vector2(0.3,0.4)
		p.actualizar()
		await esperar()
		var img: Image = m.ventana.get_texture().get_image()
		assert(img.get_pixelv(img.get_size()/2).v>0.03)
		m.pausa.button_pressed = true
		await esperar()
		img = m.ventana.get_texture().get_image()
		assert(img.get_pixelv(img.get_size()/2).v<0.02)
		m.centrar_visor()
		await esperar()
		assert(m.ventana.mode==Window.MODE_WINDOWED)
		m.alternar_visor()
		await esperar()
	print("PROYECCION OK")
	quit()
