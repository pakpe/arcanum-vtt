extends SceneTree
const Red = preload("res://red.gd")
var jugador = Red.new()
var observador = Red.new()
var receptores := []
var m
var canales
var fallos := 0

func _initialize() -> void:
	call_deferred("probar")

func comprobar(ok: bool,texto: String) -> void:
	if not ok:
		fallos += 1
		push_error(texto)

func pista(canal: String,id: String) -> void:
	var c = canales[canal]
	c.config().uid = id
	c.config().fundido = 0.0
	c.config().volumen = 80
	c.actualizar_lista()
	c.reproducir()

func pico(c: AudioEffectCapture) -> float:
	var n := c.get_frames_available()
	if n==0: return 0.
	var mayor := 0.0
	for v in c.get_buffer(n):
		mayor = maxf(mayor,v.abs().length())
	return mayor

func medir(caso: String,uno: bool,dos: bool) -> void:
	await create_timer(.4).timeout
	for receptor in receptores: receptor.clear_buffer()
	await create_timer(.55).timeout
	var a := pico(receptores[0])
	var b := pico(receptores[1])
	print(caso," · ",a," / ",b)
	comprobar((a>.0001)==uno and (b>.0001)==dos,caso)

func probar() -> void:
	AudioServer.set_bus_mute(0,true)
	var inicial := AudioServer.bus_count
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	root.add_child(jugador)
	root.add_child(observador)
	for i in 5: await process_frame
	canales = m.mezcla.canales
	for receptor in [jugador,observador]:
		var bus := AudioServer.bus_count
		AudioServer.add_bus()
		var nombre := "Control%d"%bus
		AudioServer.set_bus_name(bus,nombre)
		receptor.audio.salida.bus = nombre
		var c := AudioEffectCapture.new()
		c.buffer_length = 2.0
		AudioServer.add_bus_effect(bus,c)
		receptores.append(c)
	var ana = m.permisos.agregar("Ana","jugador")
	var leo = m.permisos.agregar("Leo","observador")
	var anfitrion = m.red
	assert(anfitrion.iniciar("127.0.0.1",0))
	var uno = anfitrion.invitar(ana)
	var dos = anfitrion.invitar(leo)
	pista("musica","incluido_senderos")
	await create_timer(.45).timeout
	assert(jugador.conectar(uno) and observador.conectar(dos))
	var limite := Time.get_ticks_msec()+10000
	while (jugador.vista.is_empty() or observador.vista.is_empty()) and Time.get_ticks_msec()<limite: await process_frame
	await medir("Música en curso",true,true)
	comprobar(jugador.audio.ultima>0 and absi(jugador.audio.ultima-observador.audio.ultima)<=2,"misma secuencia de audio")
	comprobar(canales.musica.activo.get_playback_position()>1,"no reiniciar al entrar")
	jugador.audio.ajustar(65,true)
	await medir("Silencio local",false,true)
	jugador.audio.ajustar(65,false)
	canales.musica.silencio.button_pressed = true
	await medir("Silencio de origen",false,false)
	pista("ambiente","incluido_lluvia")
	m.pausa.button_pressed = true
	await medir("Ambiente con pausa visual",true,true)
	m.pausa.button_pressed = false
	canales.ambiente.detener(true)
	pista("efectos","incluido_campana")
	await medir("Efecto",true,true)
	canales.musica.silencio.button_pressed = false
	pista("ambiente","incluido_noche")
	await medir("Tres canales",true,true)
	m.mezcla.detener_todo()
	m.biblioteca.sonido.stream = m.mezcla.cargar("incluido_trueno")
	m.biblioteca.sonido.play()
	await medir("Preescucha privada",false,false)
	m.biblioteca.sonido.stop()
	var ruta := "res://assets/audio/lluvia.wav"
	m.mezcla.fuentes["importada"] = {"ruta":ruta,"nombre":"Lluvia local","categoria":"ambiente"}
	pista("ambiente","importada")
	await medir("WAV de biblioteca",true,true)
	m.mezcla.detener_todo()
	var p = m.magia
	for i in 2:
		var f = m.biblioteca.instanciar("eirik")
		f.x = 0.42+i*.15
		f.y = 0.5
		f.pg = 80
		m.escena.fichas.append(f)
	m.marcar()
	m.elegido = 0
	p.abrir()
	p.volumen.value = 80
	for oculto in [true,false]:
		m.todo_niebla(oculto)
		p.poder.select(1)
		p.configurar(1)
		p.apuntar(m.centro(m.escena.fichas[1]))
		p.lanzar()
		comprobar(p.fx.sonido.playing,"conjuro reproducido")
		await medir("Magia oculta" if oculto else "Magia pública",not oculto,not oculto)
		p.fx.detener()
	pista("ambiente","incluido_lluvia")
	anfitrion.revocar(ana)
	await medir("Revocación",false,true)
	comprobar(jugador.audio.flujo==null and not jugador.audio.salida.playing,"limpiar reproductor")
	uno = anfitrion.invitar(ana)
	assert(jugador.conectar(uno))
	await medir("Reconexión",true,true)
	anfitrion.detener()
	await medir("Cerrar mesa",false,false)
	comprobar(AudioServer.bus_count==inicial+5 and canales.ambiente.activo.playing,"restaurar buses")
	print("AUDIO RED OK" if fallos==0 else "Fallos %d"%fallos)
	quit(fallos)
