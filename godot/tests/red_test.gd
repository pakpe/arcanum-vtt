extends SceneTree

const Red = preload("res://red.gd")
var m
var jugador = Red.new()
var observador = Red.new()

func _initialize() -> void:
	call_deferred("probar")

func esperar(condicion: Callable,detalle: String) -> bool:
	var fin := Time.get_ticks_msec()+15000
	while not condicion.call() and Time.get_ticks_msec()<fin: await process_frame
	if condicion.call(): return true
	push_error(detalle+" · "+jugador.estado+" · "+observador.estado)
	quit(1)
	return false

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	var args := OS.get_cmdline_user_args()
	if "--anfitrion" in args or "--visita" in args:
		await independiente(args)
		return
	root.add_child(jugador)
	root.add_child(observador)
	for i in 4: await process_frame
	var host = m.red
	var p = m.permisos
	var ana = p.agregar("Ana","jugador")
	var leo = p.agregar("Leo","observador")
	var f = m.biblioteca.instanciar("eirik")
	f.x = 0.4
	f.y = 0.5
	m.escena.fichas.append(f)
	m.marcar()
	m.todo_niebla(false)
	m.escena.cronica = "PRIVADO"
	assert(p.asignar(0,ana,true))
	assert(host.iniciar("127.0.0.1",0))
	var invitacion = host.invitar(ana)
	var publico = host.invitar(leo)
	assert(jugador.conectar(invitacion) and observador.conectar(publico))
	if not await esperar(func(): return not jugador.vista.is_empty() and not observador.vista.is_empty(),"autenticación"): return
	assert(jugador.vista.propias.size()==1 and observador.vista.propias.is_empty())
	assert(not "PRIVADO" in JSON.stringify(jugador.vista))
	assert(not invitacion in JSON.stringify(m.datos))
	if "--captura" in OS.get_cmdline_user_args():
		if not await esperar(func(): return observador.imagen!=null,"imagen pública"): return
		var publica = observador.imagen.get_image()
		publica.save_png("res://.godot/red.png")
		# La ficha conserva sus colores en la imagen transmitida aunque cambie la luz.
		var rect: Rect2 = m.proyeccion.vista(Vector2(960,540))
		var punto := Vector2i(rect.position+m.posicion(f)/m.mapa.get_size()*rect.size)
		var color_ficha: Color = publica.get_pixelv(punto)
		m.luz.datos.animar = false
		m.luz.datos.ambiente = 0.0
		m.luz.datos.activa = true
		m.marcar()
		if not await esperar(func(): return observador.imagen.get_image().get_data()!=publica.get_data(),"actualizar iluminación remota"): return
		var color_oscuro: Color = observador.imagen.get_image().get_pixelv(punto)
		assert(absf(color_ficha.r-color_oscuro.r)<0.15 and absf(color_ficha.g-color_oscuro.g)<0.15 and absf(color_ficha.b-color_oscuro.b)<0.15)
		m.luz.datos.activa = false
		m.marcar()
		if not await esperar(func(): return observador.imagen.get_image().get_data()==publica.get_data(),"restaurar iluminación remota"): return
		m.escena.cronica = "OTRO SECRETO"
		await create_timer(0.55).timeout
		assert(observador.imagen.get_image().get_data()==publica.get_data())
		m.todo_niebla(true)
		if not await esperar(func(): return jugador.vista.propias.is_empty(),"ocultar ficha"): return
		await create_timer(0.25).timeout
		assert(observador.imagen.get_image().get_data()!=publica.get_data())
		m.todo_niebla(false)
		if not await esperar(func(): return jugador.vista.propias.size()==1,"revelar ficha"): return
	var x = f.x
	assert(observador.mover(f.control.id,3))
	if not await esperar(func(): return observador.estado=="Movimiento denegado","observador"): return
	assert(f.x==x)
	assert(jugador.mover(f.control.id,3))
	if not await esperar(func(): return jugador.estado=="Movimiento aplicado","movimiento"): return
	assert(f.x>x)
	var movida = f.x
	jugador.cliente.send_text(JSON.stringify([jugador.sesion,1,f.control.id,3]))
	if not await esperar(func(): return jugador.cliente==null,"orden repetida"): return
	assert(f.x==movida)
	assert(jugador.conectar(invitacion))
	if not await esperar(func(): return jugador.vista.get("modo")=="tablero","volver tras duplicado"): return
	m.pausa.button_pressed = true
	if not await esperar(func(): return jugador.vista.modo=="pausa" and observador.vista.modo=="pausa","pausa"): return
	assert(jugador.imagen==null and jugador.vista.propias.is_empty())
	m.pausa.button_pressed = false
	m.cronicas.publico = "Una pista"
	if not await esperar(func(): return observador.vista.get("texto")=="Una pista","pista"): return
	m.cronicas.publico = ""
	var previa = jugador.sesion
	jugador.detener()
	assert(jugador.conectar(invitacion))
	if not await esperar(func(): return jugador.vista.get("modo")=="tablero","reconexión"): return
	assert(jugador.sesion!=previa)
	x = f.x
	jugador.cliente.send_text(JSON.stringify([previa,1,f.control.id,2]))
	if not await esperar(func(): return jugador.cliente==null,"sesión caducada"): return
	assert(f.x==x)
	p.cambiar(leo,"jugador")
	if not await esperar(func(): return observador.cliente==null,"cambio de rol"): return
	assert(observador.conectar(publico))
	if not await esperar(func(): return observador.cliente==null,"invitación revocada"): return
	assert(observador.sesion=="")
	m.nueva()
	assert(not host.servidor.is_listening() and host.claves.is_empty())
	print("RED OK")
	quit()

# Dos procesos de prueba en la interfaz de bucle local, con una mesa en memoria.
func independiente(args: PackedStringArray) -> void:
	AudioServer.set_bus_mute(0,true)
	for i in 4: await process_frame
	var ruta = "res://.godot/red_"+args[-1].validate_filename()+".tmp"
	var panel = m.panel_red
	if "--anfitrion" in args:
		var id = m.permisos.agregar("Alba","jugador")
		var f = m.biblioteca.instanciar("eirik")
		f.x = 0.4
		f.y = 0.5
		m.escena.fichas.append(f)
		m.todo_niebla(false)
		m.marcar()
		assert(m.permisos.asignar(0,id,true))
		assert(m.red.iniciar("127.0.0.1",0))
		var canal = m.mezcla.canales.musica
		canal.config().uid = "incluido_senderos"
		canal.reproducir()
		panel.abrir()
		await create_timer(0.25).timeout
		await RenderingServer.frame_post_draw
		panel.get_texture().get_image().save_png("res://.godot/alojar.png")
		panel.cerrar()
		var archivo = FileAccess.open(ruta,FileAccess.WRITE)
		archivo.store_string(m.red.invitar(id))
		archivo.close()
		if not await esperar(func(): return not m.red.chat.historial.is_empty(),"mensaje del jugador"): return
		assert(m.red.chat.historial.back().nombre=="Alba" and m.red.chat.historial.back().privado)
		assert(m.red.chat.enviar(m.red,"Podés avanzar hacia el puente.",id))
		if not await esperar(func(): return f.x>0.4,"movimiento entre procesos"): return
		m.pausa.button_pressed = true
		await create_timer(1.0).timeout
		m.red.detener()
		print("ANFITRION OK")
	else:
		if not await esperar(func(): return FileAccess.file_exists(ruta),"invitación"): return
		await create_timer(0.15).timeout
		panel.abrir()
		panel.codigo.text = FileAccess.get_file_as_string(ruta)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
		var captura := AudioEffectCapture.new()
		captura.buffer_length = 2
		AudioServer.add_bus_effect(0,captura)
		panel.entrar()
		if not await esperar(func(): return m.red.imagen!=null and panel.fichas.item_count==1,"conexión gráfica"): return
		if not await esperar(func(): return m.red.audio.flujo!=null,"sonido remoto"): return
		await create_timer(0.6).timeout
		var pico := 0.0
		for v in captura.get_buffer(captura.get_frames_available()): pico = maxf(pico,v.abs().length())
		print("Audio entre procesos · pico ",pico)
		assert(pico>0.001)
		assert(m.red.audio.ultima>=5)
		await RenderingServer.frame_post_draw
		panel.get_texture().get_image().save_png("res://.godot/visita.png")
		var chat = panel.panel_chat
		chat.boton.pressed.emit()
		assert(chat.visible and chat.escribir.editable)
		chat.destino.select(1)
		chat.mostrar_permiso()
		chat.escribir.text = "¿Puedo avanzar?"
		chat.escribir.text_submitted.emit(chat.escribir.text)
		if not await esperar(func(): return m.red.chat.historial.size()==2,"respuesta del máster"): return
		assert(m.red.chat.historial.back().privado)
		await create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		panel.get_texture().get_image().save_png("res://.godot/chat_visita.png")
		chat.alternar()
		panel.mover(3)
		if not await esperar(func(): return m.red.vista.get("modo")=="pausa","pausa entre procesos"): return
		assert(panel.ver.texture==null)
		panel.cerrar()
		print("VISITA OK")
	quit()
