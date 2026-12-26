extends Node

# PCM estéreo intercalado. La captura recibe únicamente los tres buses de la escena.
const MARCA := 0x31445541 # AUD1
const CABECERA := 16
const MAX_COLA := 98304
var captura: AudioEffectCapture
var bus := ""
var privado := ""
var envios := {}
var frecuencia := 0
var secuencia := 0
var cola_silenciosa := 0
var recibido_ms := 0
var salida := AudioStreamPlayer.new()
var flujo: AudioStreamGeneratorPlayback
var tasa := 0
var capacidad := 0
var ultima := -1
var volumen := 80.0
var silenciado := false
var locales := {}

func _ready() -> void:
	add_child(salida)
	set_process(false)
	ajustar(volumen,silenciado)

func ajustar(nivel: float,mudo: bool) -> void:
	volumen = clampf(nivel,0,100)
	silenciado = mudo
	salida.volume_linear = 0 if silenciado else volumen/100.0

func iniciar(m) -> void:
	frecuencia = int(AudioServer.get_mix_rate())
	bus = "MesaLAN_%d"%get_instance_id()
	privado = "Privado_%d"%get_instance_id()
	# Godot procesa los envíos de derecha a izquierda. Master permanece en 0.
	AudioServer.add_bus(1)
	AudioServer.set_bus_name(1,bus)
	AudioServer.add_bus(2)
	AudioServer.set_bus_name(2,privado)
	captura = AudioEffectCapture.new()
	captura.buffer_length = 0.5
	AudioServer.add_bus_effect(1,captura)
	# Un conjuro anterior a la sesión queda solo en el anfitrión.
	m.magia.fx.sonido.bus = privado
	ajustar_privado(m.mezcla.canales.efectos.bus)
	for c in m.mezcla.canales.values():
		var i := AudioServer.get_bus_index(c.bus)
		envios[c.bus] = AudioServer.get_bus_send(i)
		AudioServer.set_bus_send(i,bus)
	secuencia = 0
	cola_silenciosa = 0

func ajustar_privado(efectos: String) -> void:
	if captura==null: return
	var i := AudioServer.get_bus_index(efectos)
	var j := AudioServer.get_bus_index(privado)
	AudioServer.set_bus_volume_db(j,AudioServer.get_bus_volume_db(i))
	AudioServer.set_bus_mute(j,AudioServer.is_bus_mute(i))

func cerrar(m) -> void:
	if captura==null: return
	for nombre in envios:
		var i := AudioServer.get_bus_index(nombre)
		if i>0: AudioServer.set_bus_send(i,envios[nombre])
	envios.clear()
	m.magia.fx.sonido.bus = m.mezcla.canales.efectos.bus
	for nombre in [privado,bus]:
		var i := AudioServer.get_bus_index(nombre)
		if i>0: AudioServer.remove_bus(i)
	captura = null

# Silenciar solo la mesa local del visitante durante la conexión.
func visitar(m) -> void:
	if m==null or not locales.is_empty(): return
	m.biblioteca.sonido.stop()
	for c in m.mezcla.canales.values():
		var i := AudioServer.get_bus_index(c.bus)
		locales[c.bus] = AudioServer.is_bus_mute(i)
		AudioServer.set_bus_mute(i,true)

func salir() -> void:
	for nombre in locales:
		var i := AudioServer.get_bus_index(nombre)
		if i>0: AudioServer.set_bus_mute(i,locales[nombre])
	locales.clear()
	parar()

func parar() -> void:
	set_process(false)
	salida.stop()
	salida.stream = null
	flujo = null
	ultima = -1

func _process(_delta: float) -> void:
	if Time.get_ticks_msec()-recibido_ms>600: parar()

func transmitir(conexiones: Array,participantes: Dictionary,visor: WebSocketPeer = null) -> void:
	if captura==null: return
	var destinos := []
	if visor!=null and visor.get_current_outbound_buffered_amount()<1048576:
		destinos.append(visor)
	for c in conexiones:
		if c.audio and participantes.has(c.id) and c.ws.get_current_outbound_buffered_amount()<MAX_COLA:
			destinos.append(c.ws)
	var disponibles := captura.get_frames_available()
	if destinos.is_empty():
		if disponibles>0: captura.clear_buffer()
		cola_silenciosa = 0
		return
	# Si la mesa se bloqueó, descartar el pasado en vez de acumular retraso.
	var tramo := maxi(1,roundi(frecuencia*0.04))
	if disponibles>tramo*5:
		captura.get_buffer(disponibles-tramo*2)
		disponibles = tramo*2
		secuencia += 1
	while disponibles>=tramo:
		var muestras := captura.get_buffer(tramo)
		disponibles -= tramo
		if muestras.size()!=tramo: break
		secuencia += 1
		var silencio := muestras.count(Vector2.ZERO)==tramo
		# Conservar los huecos breves sin cortar el final de un efecto.
		if silencio and cola_silenciosa==0: continue
		cola_silenciosa = cola_silenciosa-1 if silencio else 7
		var paquete := PackedByteArray()
		paquete.resize(CABECERA if silencio else CABECERA+tramo*4)
		paquete.encode_u32(0,MARCA)
		paquete.encode_u32(4,frecuencia)
		paquete.encode_u64(8,secuencia)
		if not silencio:
			for j in tramo:
				var par := muestras[j]
				paquete.encode_s16(CABECERA+j*4,clampi(roundi(par.x*32767),-32768,32767))
				paquete.encode_s16(CABECERA+j*4+2,clampi(roundi(par.y*32767),-32768,32767))
		for ws in destinos:
			ws.put_packet(paquete)

func recibir(datos: PackedByteArray) -> void:
	if datos.size()<CABECERA or datos.decode_u32(0)!=MARCA: return
	var hz := datos.decode_u32(4)
	var numero := datos.decode_u64(8)
	if hz<8000 or hz>192000 or numero<=ultima: return
	var cantidad := roundi(hz*0.04)
	var silencio := datos.size()==CABECERA
	if silencio and flujo==null: return
	if not silencio and datos.size()!=CABECERA+cantidad*4: return
	var muestras := PackedVector2Array()
	muestras.resize(cantidad)
	if not silencio:
		for j in cantidad:
			muestras[j] = Vector2(datos.decode_s16(CABECERA+j*4),datos.decode_s16(CABECERA+j*4+2))/32768.0
	if flujo==null or tasa!=hz or numero!=ultima+1 or capacidad-flujo.get_frames_available()>hz*0.24:
		parar()
		tasa = hz
		var fuente := AudioStreamGenerator.new()
		fuente.mix_rate = hz
		fuente.buffer_length = 0.5
		salida.stream = fuente
		salida.play()
		flujo = salida.get_stream_playback()
		capacidad = flujo.get_frames_available()
		var margen := PackedVector2Array()
		margen.resize(cantidad*2)
		flujo.push_buffer(margen)
	ultima = numero
	recibido_ms = Time.get_ticks_msec()
	set_process(true)
	flujo.push_buffer(muestras)
