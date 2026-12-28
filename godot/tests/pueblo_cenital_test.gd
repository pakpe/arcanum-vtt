extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	var m = load("res://mesa.tscn").instantiate()
	m.biblioteca.base = ProjectSettings.globalize_path("res://../build/prueba-pueblo-cenital")
	root.add_child(m)
	for i in 5: await process_frame
	assert(m.datos.mapa=="pueblo_cenital")
	assert(m.catalogo.maps.pueblo_cenital.path.ends_with("pueblo_cenital.png"))
	assert(m.biblioteca.ordenados("maps")[0]=="pueblo_cenital")
	assert(m.config.unidad=="pies" and m.config.escala==5.0)
	assert(m.config.opacidad==7)
	assert(is_equal_approx(m.config.paso,m.mapa.get_width()/144.0))
	assert(m.Cuadricula.valida(m.config))
	m.cambiar_tab("maps")
	assert(m.ui.filas.get_child(0).get_meta("id")=="pueblo_cenital")
	m.biblioteca.abrir()
	m.biblioteca.cambiar("maps")
	assert(m.biblioteca.lista.get_item_metadata(0)=="pueblo_cenital")
	m.biblioteca.hide()
	m.config.paso = 20.0
	var guardada: Dictionary = JSON.parse_string(JSON.stringify(m.datos))
	assert(m.archivos.valida(guardada))
	assert(m.abrir("pueblo_cenital",guardada))
	assert(is_equal_approx(m.config.paso,20.0))
	m.restablecer()
	assert(is_equal_approx(m.config.paso,m.mapa.get_width()/144.0))
	assert(m.config.opacidad==7)
	var Lugares = preload("res://pueblo_lugares.gd")
	assert(Lugares.LUGARES.size()==14 and Lugares.rutas(m).size()==10)
	if "--captura" in OS.get_cmdline_user_args():
		m.todo_niebla(false)
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../build/pueblo-marcadores.png")
	var indice := 0
	for l in Lugares.LUGARES:
		assert(not l.nombre.is_empty() and m.viajes.punto(l.p))
		if not l.destino.is_empty():
			assert(m.catalogo.maps.has(l.destino))
			indice += 1
	assert(indice==10)
	var ficha: Dictionary = m.biblioteca.instanciar("eirik")
	ficha.x = .6
	ficha.y = .4
	m.escena.fichas.append(ficha)
	m.actualizar()
	m.cancelar()
	m.elegido = 0
	var ruta = Lugares.LUGARES[0]
	var pos: Vector2 = m.origen+Vector2(ruta.p[0],ruta.p[1])*m.dimensiones()
	var clic := InputEventMouseButton.new()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	clic.double_click = true
	clic.position = pos
	m.entrada(clic)
	assert(m.datos.mapa==ruta.destino and m.escena.fichas.size()==1)
	assert(Lugares.rutas(m).size()==1)
	pos = m.origen+Vector2(ruta.llegada[0],ruta.llegada[1])*m.dimensiones()
	clic.position = pos
	m.entrada(clic)
	assert(m.datos.mapa=="pueblo_cenital" and m.escena.fichas.size()==1)
	assert(m.archivos.valida(JSON.parse_string(JSON.stringify(m.datos))))
	print("PUEBLO CENITAL OK")
	quit()
