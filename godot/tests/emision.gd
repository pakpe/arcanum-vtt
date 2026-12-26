extends SceneTree
# Prueba gráfica con un receptor local independiente de la red de juego.
var m
var ws: WebSocketPeer
var imagenes := 0
var pausas := 0
var pico := 0
var audio := 0

func _initialize() -> void:
	call_deferred("probar")

func conectar(valida := true) -> void:
	var acceso: String = m.red.emision.iniciar()
	var partes := acceso.split("-")
	assert(partes.size()==2)
	ws = WebSocketPeer.new()
	ws.inbound_buffer_size = 2097152
	assert(ws.connect_to_url("ws://127.0.0.1:"+partes[0]+"/")==OK)
	while ws.get_ready_state()==WebSocketPeer.STATE_CONNECTING:
		ws.poll()
		await process_frame
	assert(ws.send_text(partes[1] if valida else "incorrecta")==OK)
	await medir(0.6)
	assert(m.red.emision.activo==valida)

func medir(segundos: float) -> void:
	imagenes = 0
	pausas = 0
	pico = 0
	audio = 0
	var fin := Time.get_ticks_msec()+int(segundos*1000)
	while Time.get_ticks_msec()<fin:
		ws.poll()
		while ws.get_available_packet_count()>0:
			var paquete := ws.get_packet()
			if ws.was_string_packet():
				assert(paquete.get_string_from_utf8()=="pausa")
				pausas += 1
			elif paquete.decode_u32(0)==0x31445541:
				audio += 1
				for i in range(16,paquete.size(),2):
					pico = maxi(pico,absi(paquete.decode_s16(i)))
			else:
				var foto := Image.new()
				assert(foto.load_jpg_from_buffer(paquete)==OK)
				assert(foto.get_width()<=1280 and foto.get_height()<=720)
				imagenes += 1
		if ws.get_ready_state()==WebSocketPeer.STATE_CLOSED: break
		await process_frame
	print("Imágenes ",imagenes," · pausas ",pausas," · audio ",audio," · pico ",pico)

func probar() -> void:
	AudioServer.set_bus_mute(0,true)
	m = load("res://mesa.tscn").instantiate()
	root.add_child(m)
	m.alternar_visor()
	m.todo_niebla(false)
	await conectar(false)
	assert(imagenes==0 and audio==0)
	await conectar()
	var c = m.mezcla.canales.musica
	c.config().uid = "incluido_senderos"
	c.config().fundido = 0
	c.reproducir()
	await medir(1.4)
	assert(pico>0 and imagenes>0)
	assert(m.red.iniciar("127.0.0.1",0))
	m.pausa.button_pressed = true
	await medir(.5)
	await medir(.8)
	assert(pausas>0 and imagenes==0 and pico>0)
	m.red.detener()
	m.pausa.button_pressed = false
	await medir(.9)
	assert(imagenes>0 and pico>0)
	m.mezcla.detener_todo()
	m.biblioteca.sonido.stream = m.mezcla.cargar("incluido_trueno")
	m.biblioteca.sonido.play()
	await medir(.7)
	await medir(.8)
	assert(imagenes>0 and pico==0)
	m.alternar_visor()
	assert(not m.red.emision.activo and m.red.audio.captura==null)
	m.alternar_visor()
	await conectar()
	m.nueva()
	assert(not m.red.emision.activo and m.red.audio.captura==null)
	print("EMISION OK")
	quit()
