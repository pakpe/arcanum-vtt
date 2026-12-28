extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func elegir_destino(v,id: String) -> void:
	for i in v.lugar_destino.item_count:
		if v.lugar_destino.get_item_metadata(i)==id:
			v.lugar_destino.select(i)
			return
	assert(false,"Destino no encontrado: "+id)

func clic(m,p: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = p
	m.entrada(e)

func probar() -> void:
	var m = load("res://mesa.tscn").instantiate()
	m.biblioteca.base = ProjectSettings.globalize_path("res://../build/lugares-editables-%d" % Time.get_ticks_usec())
	root.add_child(m)
	for i in 5: await process_frame
	var Lugares = preload("res://pueblo_lugares.gd")
	var v = m.viajes
	v.abrir()
	assert(v.editor_lugares.visible and v.lugares_lista.item_count==15)
	if "--captura" in OS.get_cmdline_user_args():
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../build/lugares-editor.png")
	v.elegir_lugar_en_mapa()
	var original: Array = Lugares.LUGARES[3].p
	clic(m,m.origen+Vector2(original[0],original[1])*m.dimensiones())
	assert(v.lugares_lista.selected==4)
	assert(v.lugar_nombre.text=="Entrada a la Montaña")
	var destino := "4e2a8de31199e648"
	elegir_destino(v,destino)
	v.guardar_lugar()
	assert(m.escena.lugares.size()==14 and m.escena.lugares[3].destino==destino)
	assert(m.escena.lugares[0].destino==Lugares.LUGARES[0].destino)
	assert(m.archivos.valida(m.datos))
	assert(m.archivos.guardar(1,m.datos))
	var partida: Dictionary = m.archivos.cargar(1)
	assert(not partida.is_empty() and partida.escenas.pueblo_cenital.lugares[3].destino==destino)
	assert(m.abrir("pueblo_cenital",partida))
	v.abrir()
	v.lugares_lista.select(0)
	v.cargar_lugar(0)
	v.lugar_nombre.text = "Mirador"
	v.lugar_numero.value = 1
	assert(v.datos_lugar().is_empty())
	v.lugar_numero.value = 15
	elegir_destino(v,"f95a185767d137b2")
	v.ubicar_lugar()
	assert(v.accion=="lugar_pos")
	clic(m,m.origen+m.dimensiones()*Vector2(.8,.4))
	assert(m.escena.lugares.size()==15 and m.escena.lugares[14].nombre=="Mirador")
	assert(m.archivos.guardar(1,m.datos))
	partida = m.archivos.cargar(1)
	assert(partida.escenas.pueblo_cenital.lugares[14].destino=="f95a185767d137b2")
	m.cancelar()
	assert(m.escena.fichas.is_empty())
	var p: Array = m.escena.lugares[3].p
	clic(m,m.origen+Vector2(p[0],p[1])*m.dimensiones())
	assert(m.datos.mapa==destino)
	var regreso := Lugares.rutas(m)
	assert(regreso.size()==1)
	var llegada: Array = regreso[0].paso.b
	clic(m,m.origen+Vector2(llegada[0],llegada[1])*m.dimensiones())
	assert(m.datos.mapa=="pueblo_cenital")
	print("LUGARES EDITABLES OK")
	quit()
