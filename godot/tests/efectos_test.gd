extends SceneTree

var m

func _initialize() -> void:
	call_deferred("probar")

func clic(p: Vector2,pulsado := true,doble := false) -> void:
	var e := InputEventMouseButton.new()
	e.position = m.origen+p*m.factor()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pulsado
	e.double_click = doble
	m.entrada(e)

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 4: await process_frame
	m.archivos.base = "res://.godot/efectos_%d_"%Time.get_ticks_usec()
	var fx = m.efectos
	var l = m.luz
	var mapa: String = m.datos.mapa
	var original: Dictionary = m.datos.duplicate(true)
	assert(m.archivos.valida(original) and not original.escenas[mapa].luz.has("puertas"))
	m.config.iman = false
	var pj := Vector2(560,880)
	var tras := Vector2(1360,880)
	var umbral := Vector2(1200,880)
	for par in [["eirik",pj],["orco_gritando",tras]]:
		var ficha: Dictionary = m.biblioteca.instanciar(par[0])
		m.situar(ficha,m.origen+par[1]*m.factor())
		m.escena.fichas.append(ficha)
	m.escena.fichas[0].tipo = "PC"
	m.escena.fichas[1].tipo = "NPC"
	m.marcar()
	m.abrir_luces()
	m.campos_luz.activa.button_pressed = true
	clic(Vector2(1000,880))
	clic(Vector2(1000,880),false)
	assert(l.visible(tras) and not m.visible_en_visor(m.escena.fichas[1]))
	m.ui.botones.efectos.pressed.emit()
	assert(fx.visible and m.ui.activo=="efectos" and not m.panel_luz.visible)
	fx.nueva_puerta()
	clic(Vector2(1200,600))
	clic(Vector2(1200,1180),false)
	assert(fx.puertas().size()==1 and fx.objetivo.bloqueada and fx.abrir_btn.disabled)
	fx.alternar()
	assert(not fx.objetivo.abierta and not l.visible(tras) and not m.visible_en_visor(m.escena.fichas[1]))
	assert(l.obstaculos().size()==1 and l.datos.muros.is_empty())
	# Un PJ del mismo lado que el objetivo sigue sin recibir la luz del otro lado.
	l.ojos = PackedVector2Array([Vector2(1800,880)])
	l.datos.oscura = 0
	assert(l.libre(l.ojos[0],tras) and not l.visible(tras))
	fx.llave.pressed.emit()
	fx.abrir_btn.pressed.emit()
	assert(l.visible(tras) and fx.llave.disabled and l.obstaculos().is_empty())
	l.ojos = PackedVector2Array([Vector2(1800,880)])
	assert(l.visible(tras))
	fx.botones["Aura arcana"].pressed.emit()
	clic(umbral,true,true)
	assert(not fx.objetivo.abierta and not l.visible(tras))
	clic(tras)
	assert(fx.clase=="fichas")
	for k in fx.COLORES:
		fx.botones[k].pressed.emit()
		assert(m.escena.fichas[1].efecto_visual==k)
		await process_frame
	var pos := Vector2(830,500)
	m.botin.colocar_en(m.origen+pos*m.factor())
	clic(pos)
	assert(fx.clase=="cofres")
	fx.botones["Escarcha"].pressed.emit()
	if "--captura" in OS.get_cmdline_user_args():
		m.alternar_visor()
		clic(umbral)
		for i in 10: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/master_efectos.png")
		var vista: Rect2 = m.proyeccion.vista(m.pantalla.size)
		var pixel := Vector2i(vista.position+tras*vista.size/l.tam)
		var imagen: Image = m.ventana.get_texture().get_image()
		imagen.save_png("res://.godot/puerta_cerrada.png")
		assert(imagen.get_pixelv(pixel).v<0.02)
		fx.alternar()
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		imagen = m.ventana.get_texture().get_image()
		imagen.save_png("res://.godot/puerta_abierta.png")
		assert(imagen.get_pixelv(pixel).v>0.05)
		# Escena completa con ambiente, pista pública y retorno al encuadre.
		AudioServer.set_bus_mute(0,true)
		m.mezcla.abrir()
		var ambiente = m.mezcla.canales.ambiente
		ambiente.botones["incluido_lluvia"].pressed.emit()
		m.cronicas.abrir()
		m.cronicas.agregar()
		m.cronicas.texto.text = "La sala está inundada."
		m.cronicas.editar_texto()
		m.cronicas.mostrar()
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		var pista: Image = m.ventana.get_texture().get_image()
		assert(pista.get_data()!=imagen.get_data())
		m.cronicas.privado.text = "Solo máster · El cofre es una trampa."
		m.cronicas.editar_privado()
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		assert(pista.get_data()==m.ventana.get_texture().get_image().get_data())
		m.cronicas.volver.pressed.emit()
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		assert(ambiente.activo.playing and m.proyeccion.vista(m.pantalla.size)==vista)
		assert(m.ventana.get_texture().get_image().get_pixelv(pixel).v>0.05)
		m.mezcla.detener_todo()
		fx.abrir()
		clic(umbral)
		fx.alternar()
		m.alternar_visor()
	assert(m.archivos.guardar(1,m.datos))
	var invalida: Dictionary = m.datos.duplicate(true)
	invalida.escenas[mapa].luz.puertas[0].tramo = [0,0,2,1]
	assert(not m.archivos.valida(invalida))
	invalida = m.datos.duplicate(true)
	invalida.escenas[mapa].fichas[0].efecto_visual = "otro"
	assert(not m.archivos.valida(invalida))
	m.restaurar(original)
	assert(fx.puertas().is_empty() and not fx.hay_efectos)
	m.restaurar(m.archivos.cargar(1))
	assert(not l.visible(tras) and fx.puertas()[0].efecto_visual=="Aura arcana")
	assert(m.escena.cofres[0].efecto_visual=="Escarcha" and m.escena.fichas[1].efecto_visual=="Marca dorada")
	clic(umbral,true,true)
	assert(l.visible(tras) and fx.objetivo.abierta and fx.visible)
	fx.botones[""].pressed.emit()
	assert(not fx.objetivo.has("efecto_visual"))
	fx.retirar()
	assert(fx.puertas().is_empty() and l.visible(tras))
	# Una puerta sobre un muro abre un hueco sin borrar los tramos contiguos.
	var tam: Vector2 = l.tam
	l.datos.muros.append([1200/tam.x,300/tam.y,1200/tam.x,1500/tam.y])
	m.marcar()
	fx.nueva_puerta()
	clic(Vector2(1203,1100))
	clic(Vector2(1201,650),false)
	fx.bloquear()
	fx.alternar()
	assert(l.datos.muros.size()==1 and l.obstaculos().size()==2 and l.visible(tras))
	assert(not l.libre(Vector2(900,450),Vector2(1500,450)))
	assert(not l.libre(Vector2(900,1250),Vector2(1500,1250)))
	fx.retirar()
	assert(not l.visible(tras) and l.obstaculos().size()==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.archivos.ruta(1)))
	print("EFECTOS OK")
	quit()
