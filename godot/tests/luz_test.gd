extends SceneTree
var m
var errores := 0

func _initialize() -> void:
	call_deferred("probar")

func prueba(ok: bool, texto: String) -> void:
	if not ok:
		errores += 1
		push_error(texto)

func clic(pos: Vector2, presionado := true) -> void:
	var e := InputEventMouseButton.new()
	e.position = m.origen+pos*m.factor()
	e.pressed = presionado
	e.button_index = MOUSE_BUTTON_LEFT
	m.entrada(e)

func cuadro() -> Image:
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	return m.ventana.get_texture().get_image()

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	await process_frame
	await process_frame
	m.archivos.base = "res://.godot/luz_%s_" % Time.get_ticks_usec()
	m.refrescar_slots()
	var id = m.datos.mapa
	var pj := Vector2(560,880)
	var antorcha := Vector2(1000,880)
	var tras := Vector2(1360,880)
	m.seleccionar(2)
	clic(pj)
	clic(pj,false)
	m.seleccionar(4)
	clic(tras)
	clic(tras,false)
	prueba(not m.luz.visible(pj) and m.luz.ojos.size()==1,"solo los PJ dan visión")
	m.abrir_luces()
	m.campos_luz.activa.button_pressed = true
	prueba(m.luz.visible(pj) and not m.luz.visible(antorcha),"oscuridad")
	clic(antorcha)
	clic(antorcha,false)
	prueba(m.luz.visible(antorcha) and m.luz.visible(tras),"luz en alcance")
	m.campos_luz.encendida.button_pressed = false
	prueba(not m.luz.visible(antorcha),"apagar")
	m.campos_luz.encendida.button_pressed = true
	m.accion_luz.get_child(1).pressed.emit()
	clic(Vector2(1200,600))
	clic(Vector2(1200,1180),false)
	prueba(not m.luz.visible(tras),"muro")
	m.tipo_luz.get_child(2).pressed.emit()
	prueba(m.accion_luz.selected==0 and m.tipo_luz.get_child(2).button_pressed,"tipo de luz activa colocación")
	clic(Vector2(460,1320))
	clic(Vector2(460,1320),false)
	if "--captura" in OS.get_cmdline_user_args():
		m.alternar_visor()
		var img: Image = await cuadro()
		img.save_png("res://.godot/visor_luz.png")
		root.get_texture().get_image().save_png("res://.godot/master_luz.png")
		prueba(img.get_pixel(492,275).v>0.1,"antorcha visible")
		m.luz.datos.activa = false
		m.marcar()
		var fondo: Image = await cuadro()
		prueba(img.get_pixel(605,275)==fondo.get_pixel(605,275),"sin filtraciones tras muro")
		prueba(img.get_pixel(250,55)==fondo.get_pixel(250,55),"fondo atenuado fuera de alcance")
		m.luz.datos.activa = true
		m.marcar()
		m.pausa.button_pressed = true
		img = await cuadro()
		prueba(img.get_pixel(492,275).v<0.01,"proyección pausada")
		m.pausa.button_pressed = false
		await cuadro()
		var copia: Dictionary = m.luz.datos.duplicate(true)
		for i in range(2,24):
			var l: Dictionary = copia.luces[0].duplicate()
			l.x = (i%6+0.5)/6.0
			l.y = (floori(i/6.0)+0.5)/4.0
			m.luz.datos.luces.append(l)
		for i in range(1,48):
			var x := i/48.0
			m.luz.datos.muros.append([x,0.04,x,0.09])
		m.marcar()
		await cuadro()
		var inicio := Time.get_ticks_msec()
		for i in 30: await RenderingServer.frame_post_draw
		print("24 luces y 48 muros, ms por fotograma: ",(Time.get_ticks_msec()-inicio)/30.0)
		m.escena.luz = copia
		m.luz.datos = copia
		m.marcar()
		m.alternar_visor()
	m.escribir(1)
	m.abrir(m.catalogo.maps.keys()[0])
	prueba(not m.luz.datos.activa and m.luz.datos.luces.is_empty(),"por mapa")
	m.nueva()
	m.retomar()
	prueba(m.datos.mapa==id and m.luz.datos.luces.size()==2 and not m.luz.visible(tras) and m.luz.visible(antorcha),"persistencia")
	m.abrir_luces()
	m.accion_luz.get_child(2).pressed.emit()
	clic(Vector2(1200,800))
	prueba(m.luz.visible(tras),"quitar muro")
	m.cancelar()
	m.situar(m.escena.fichas[0],m.origen+Vector2(80,80)*m.factor())
	m.marcar()
	prueba(not m.luz.visible(tras) and m.niebla.oculta(tras),"visión temporal")
	m.todo_niebla(true)
	prueba(not m.luz.datos.activa,"cubrir todo")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.archivos.ruta(1)))
	print("LUZ OK" if errores==0 else "Fallos: %d"%errores)
	quit(errores)
