extends SceneTree
var m

func _initialize() -> void:
	call_deferred("probar")

func raton(uv: Vector2,pulsado := true) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = m.origen+uv*m.dimensiones()
	e.pressed = pulsado
	m.entrada(e)

func mover(uv: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = m.origen+uv*m.dimensiones()
	m.entrada(e)

func imagen() -> Image:
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	return m.ventana.get_texture().get_image()

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 5: await process_frame
	m.archivos.base = "res://.godot/capas_%d_"%Time.get_ticks_usec()
	m.todo_niebla(false)
	m.escena.rejilla = false
	var c = m.capas
	var fx = m.efectos
	var a = fx.areas
	var mapa: String = m.datos.mapa
	var anterior: Dictionary = m.datos.duplicate(true)
	assert(c.objetos().is_empty() and a.datos().is_empty() and m.archivos.valida(anterior))
	m.ui.botones.capas.pressed.emit()
	assert(c.visible and m.ui.activo=="capas")
	for i in 5:
		c.tipo.get_child(i).pressed.emit()
		assert(c.pendiente==i and c.tipo.get_child(i).button_pressed)
		var uv := Vector2(.16+.17*i,.29)
		raton(uv)
		raton(uv,false)
		assert(c.objetos().size()==i+1 and c.seleccionado.tipo==i)
		if i==2:
			c.giro.value = 20
			c.tam.value = 2
			c.capa.get_child(0).pressed.emit()
		c.efecto()
		assert(fx.visible and fx.clase=="entorno")
		fx.botones[fx.COLORES.keys()[i]].pressed.emit()
		c.abrir()
	raton(Vector2(.16,.29))
	mover(Vector2(.16,.32))
	raton(Vector2(.16,.32),false)
	assert(is_equal_approx(c.seleccionado.y,.32))
	c.ordenar(true)
	assert(c.objetos().back().tipo==0)
	c.mostrar(false,"Objetos")
	assert(c.buscar(m.origen+Vector2(.16,.32)*m.dimensiones(),["Objetos"]).is_empty())
	c.mostrar(true,"Objetos")
	c.iniciar(5)
	raton(Vector2(.24,.11))
	c.texto.text = "Secreto del máster"
	c.texto.text_changed.emit(c.texto.text)
	assert(c.seleccionado.texto==c.texto.text)
	if "--captura" in OS.get_cmdline_user_args():
		m.alternar_visor()
		await imagen()
		root.get_texture().get_image().save_png("res://.godot/panel_capas.png")
	fx.abrir()
	for i in 3:
		a.herramienta.get_child(i+1).pressed.emit()
		assert(a.herramienta.selected==i+1 and a.herramienta.get_child(i+1).button_pressed)
		fx.botones[fx.COLORES.keys()[i]].pressed.emit()
		if i==0:
			raton(Vector2(.08,.67))
			for p in [Vector2(.16,.56),Vector2(.31,.62),Vector2(.27,.71),Vector2(.34,.81),Vector2(.18,.87)]:
				mover(p)
			raton(Vector2(.09,.8),false)
		elif i==1:
			raton(Vector2(.5,.72))
			raton(Vector2(.64,.72),false)
		else:
			raton(Vector2(.7,.61))
			raton(Vector2(.94,.85),false)
		assert(a.datos().size()==i+1 and fx.clase=="areas")
		assert(a.datos()[i].efecto_visual==fx.COLORES.keys()[i])
	a.lista.get_child(0).pressed.emit()
	assert(is_same(fx.objetivo,a.datos()[0]) and a.lista.get_child(0).button_pressed)
	assert(not a.lista.get_child(2).button_pressed)
	assert(m.archivos.guardar(1,m.datos))
	var guardada: Dictionary = m.archivos.cargar(1)
	assert(guardada.escenas[mapa].entorno.size()==6 and guardada.escenas[mapa].areas.size()==3)
	assert(guardada.escenas[mapa].entorno[1].giro==20 and guardada.escenas[mapa].entorno[1].capa=="Fondo")
	var invalida := guardada.duplicate(true)
	invalida.escenas[mapa].areas[0].puntos[0][0] = -1
	assert(not m.archivos.valida(invalida))
	invalida = guardada.duplicate(true)
	invalida.escenas[mapa].entorno.back().capa = "Superior"
	assert(not m.archivos.valida(invalida))
	m.restaurar(anterior)
	assert(c.objetos().is_empty() and a.datos().is_empty())
	m.restaurar(guardada)
	fx.abrir()
	m.ui.zoom(1.2)
	raton(Vector2(.5,.72))
	assert(fx.clase=="areas" and fx.objetivo.forma=="Círculo")
	m.encuadrar()
	if "--captura" in OS.get_cmdline_user_args():
		var foto: Image = await imagen()
		foto.save_png("res://.godot/visor_capas.png")
		root.get_texture().get_image().save_png("res://.godot/master_capas.png")
		await create_timer(.45).timeout
		var otra: Image = await imagen()
		assert(foto.get_data()!=otra.get_data())
		m.ui.reducido.button_pressed = true
		var fija: Image = await imagen()
		c.mostrar(false,"Notas privadas")
		var privada: Image = await imagen()
		assert(fija.get_data()==privada.get_data())
		m.alternar_visor()
	fx.aplicar("Aura arcana")
	assert(a.datos()[1].efecto_visual=="Aura arcana")
	fx.aplicar("")
	assert(a.datos().size()==2)
	c.abrir()
	c.elegir(c.objetos()[0])
	c.retirar()
	assert(c.objetos().size()==5)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.archivos.ruta(1)))
	print("CAPAS OK")
	quit()
