extends SceneTree
var m
var panel
var errores := 0

func _initialize() -> void:
	call_deferred("probar")

func verificar(ok: bool, texto: String) -> void:
	if not ok:
		errores += 1
		push_error(texto)

func clic(p: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.position = m.origen+p*m.factor()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	m.entrada(e)
	e.pressed = false
	m.entrada(e)

func elegir(i: int) -> void:
	panel.poder.get_child(i).pressed.emit()

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	await process_frame
	await process_frame
	panel = m.magia
	m.archivos.base = "res://.godot/magia_%s_"%Time.get_ticks_usec()
	m.refrescar_slots()
	m.todo_niebla(false)
	var origen := Vector2(240,880)
	var centro := Vector2(1200,880)
	var posiciones := [origen,centro,Vector2(1360,1040),Vector2(1360,560)]
	for i in 4:
		m.seleccionar([7,4,3,2][i])
		clic(posiciones[i])
		m.escena.fichas[i].pg = 80
	m.elegido = 0
	panel.abrir()
	elegir(0)
	panel.preferencias = ConfigFile.new()
	panel.preferencias.set_value("magia","Bola de fuego",true)
	elegir(1)
	panel.favoritos.get_child(0).pressed.emit()
	verificar(panel.poder.selected==0 and panel.forma.selected==1,"favorito y plantilla")
	panel.tipo_dano.resumen.pressed.emit()
	panel.tipo_dano.get_child(0).pressed.emit()
	verificar(not panel.tipo_dano.visible and panel.tipo_dano.selected==0,"botones de daño")
	clic(centro)
	verificar(panel.incluidos==[1,2,3],"área circular")
	panel.alternar(2)
	panel.valor.value = 1
	panel.volumen.value = 0
	var fs: Array = m.escena.fichas
	if "--captura" in OS.get_cmdline_user_args():
		m.alternar_visor()
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/magia.png")
	panel.lanzar()
	verificar(m.proyeccion.accion and m.proyeccion.limites.has_point(origen) and m.proyeccion.limites.has_point(centro) and m.proyeccion.limites.has_point(posiciones[2]),"encuadre de bola de fuego")
	verificar(fs[1].pg==fs[2].pg and fs[1].pg<80 and fs[3].pg==80,"salvación y exclusión")
	verificar(not panel.fx.sonido.playing and panel.lanzar_btn.disabled,"silencio y bloqueo de doble aplicación")
	if "--captura" in OS.get_cmdline_user_args():
		AudioServer.add_bus()
		var canal := AudioServer.bus_count-1
		AudioServer.set_bus_name(canal,"PruebaMagia")
		AudioServer.set_bus_volume_db(canal,-80)
		var captura := AudioEffectCapture.new()
		captura.buffer_length = 2.0
		AudioServer.add_bus_effect(canal,captura)
		panel.fx.sonido.bus = "PruebaMagia"
		panel.fx.sonido.stream = panel.fx.sintetizar(0)
		panel.fx.sonido.global_position = Vector2(640,360)
		panel.fx.sonido.play()
		await create_timer(0.7).timeout
		var pico := 0.0
		for muestra in captura.get_buffer(captura.get_frames_available()):
			pico = maxf(pico,muestra.abs().length())
		print("Pico de audio de prueba ",pico)
		verificar(pico>0.01,"salida de audio espacial")
		panel.fx.sonido.stop()
		panel.fx.sonido.bus = "Master"
		AudioServer.remove_bus(canal)
		panel.fx.set_process(false)
		panel.fx.edad = 0.56
		m.actualizar()
		await process_frame
		await RenderingServer.frame_post_draw
		m.ventana.get_texture().get_image().save_png("res://.godot/impacto.png")
		m.alternar_visor()
	m.escribir(1)
	panel.deshacer()
	verificar(fs[1].pg==80 and fs[2].pg==80,"revertir grupo")
	for i in [4,5,6]:
		elegir(i)
		panel.tam.value = 40
		clic(centro)
		verificar(1 in panel.incluidos and 0 not in panel.incluidos,"plantilla %d"%i)
	elegir(2)
	clic(centro)
	verificar(panel.lanzar_btn.disabled,"fuera de alcance")
	fs[0].pg = 1
	clic(origen)
	panel.lanzar()
	verificar(fs[0].pg>1 and fs[0].pg<=m.catalogo.actors[fs[0].id].hp,"curación")
	elegir(1)
	clic(centro)
	panel.lanzar()
	verificar(fs[1].pg>=65 and fs[1].pg<=74,"proyectil mágico")
	elegir(3)
	clic(centro)
	panel.lanzar()
	verificar("vs CA" in m.combate.datos.registro[0],"tirada ataque")
	for tipo in 5:
		var audio: AudioStreamWAV = panel.fx.sintetizar(tipo)
		verificar(audio.data.size()==66150 and audio.data.count(0)<60000,"sonido")
	m.nueva()
	m.retomar()
	verificar(m.escena.fichas[1].pg<80 and m.escena.fichas[3].pg==80,"guardar daño")
	m.combate.iniciar()
	panel.abrir()
	verificar(panel.emisor.selected==m.combate.activo() and panel.emisor.disabled,"lanzador de turno")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.archivos.ruta(1)))
	print("MAGIA OK" if errores==0 else "Errores %d"%errores)
	quit(errores)
