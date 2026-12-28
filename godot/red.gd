extends Node

# Sesión LAN. Solo el anfitrión conoce la relación entre invitaciones y participantes.
const PUERTO = 28461
const DOMINIO = "arcanum.local"
const DIRECCIONES = [Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT]
const MAX_IMAGEN = 1048576
var m
var servidor := TCPServer.new()
var emision := preload("res://emision.gd").new()
var tls: TLSOptions
var certificado := ""
var direccion := ""
var claves := {}
var conexiones := []
var cliente: WebSocketPeer
var secreto := ""
var sesion := ""
var secuencia := 0
var ultimo := 0
var estado := "Sin conexión"
var vistas := 0
var imagenes := 0
var bloques := 0
var aplicados := 0
var denegados := 0

func informe() -> String:
	var privados := 0
	for entrada in chat.historial:
		if entrada.privado: privados += 1
	var resumen := "Chat en historial · públicos %d · privados %d" % [chat.historial.size()-privados,privados]
	if servidor.is_listening():
		var activos := 0
		for c in conexiones:
			if c.id!="": activos += 1
		return "Máster · conexiones autenticadas %d\n%s" % [activos,resumen]
	if sesion=="": return "Iniciá una mesa o conectate para consultar el diagnóstico."
	return "Desde la conexión actual · vistas %d · imágenes %d\nBloques de audio recibidos %d\nMovimientos aplicados %d · denegados %d\n%s\n%s" % [vistas,imagenes,bloques,aplicados,denegados,resumen,"Escritura habilitada" if chat.escritura else "Solo lectura"]

var vista := {}
var imagen: ImageTexture
var lienzo: SubViewport
var superficie: Control
var mascara: TextureRect
var dado: Control
var proximo := 0
var capturando := false
var generacion := 0
signal recibido
var chat := preload("res://chat.gd").new()
var audio := preload("res://audio_red.gd").new()

func _ready() -> void:
	add_child(audio)

func clave() -> String:
	return Crypto.new().generate_random_bytes(32).hex_encode()

func iniciar(ip: String,puerto := PUERTO) -> bool:
	if servidor.is_listening() or cliente!=null or not ip.is_valid_ip_address(): return false
	if ip!="127.0.0.1" and not ip in IP.get_local_addresses(): return false
	var crypto := Crypto.new()
	var llave := crypto.generate_rsa(2048)
	if not llave: return false
	var cert := crypto.generate_self_signed_certificate(llave,"CN="+DOMINIO,"20200101000000","20500101000000")
	if not cert or servidor.listen(puerto,ip)!=OK: return false
	tls = TLSOptions.server(llave,cert)
	certificado = cert.save_to_string()
	chat.iniciar(true)
	if audio.captura==null: audio.iniciar(m)
	direccion = ip
	estado = "Alojando en %s · Puerto %d"%[ip,servidor.get_local_port()]
	return true

func invitar(id: String) -> String:
	if not servidor.is_listening() or not m.permisos.grupo().has(id): return ""
	revocar(id)
	claves[id] = clave()
	var info := [direccion,servidor.get_local_port(),certificado,claves[id]]
	return "ARC1-"+Marshalls.utf8_to_base64(JSON.stringify(info))

func revocar(id: String) -> void:
	claves.erase(id)
	chat.permisos.erase(id)
	for c in conexiones.duplicate():
		if c.id==id: expulsar(c)

func expulsar(c: Dictionary) -> void:
	if c.ws!=null: c.ws.close(-1)
	c.tcp.disconnect_from_host()
	conexiones.erase(c)
	if c.id!="": chat.cambio.emit()

func cerrar_emision() -> void:
	emision.cerrar()
	if not servidor.is_listening(): audio.cerrar(m)

func detener() -> void:
	if not emision.activo: audio.cerrar(m)
	generacion += 1
	if servidor.is_listening(): servidor.stop()
	for c in conexiones.duplicate(): expulsar(c)
	claves.clear()
	tls = null
	certificado = ""
	if lienzo!=null:
		lienzo.queue_free()
		lienzo = null
	desconectar("Sin conexión")

func _exit_tree() -> void:
	emision.cerrar()
	detener()

func desconectar(mensaje: String) -> void:
	if cliente!=null: cliente.close(-1)
	chat.limpiar()
	audio.salir()
	cliente = null
	estado = mensaje
	sesion = ""
	secreto = ""
	vista = {}
	imagen = null
	recibido.emit()

func conectar(codigo: String) -> bool:
	if servidor.is_listening() or cliente!=null: return false
	estado = "Invitación inválida"
	if not codigo.begins_with("ARC1-") or codigo.length()>8192: return false
	var info = JSON.parse_string(Marshalls.base64_to_utf8(codigo.substr(5)))
	if not info is Array or info.size()!=4: return false
	if not info[0] is String or not info[0].is_valid_ip_address() or ":" in info[0]: return false
	if not info[1] is float or info[1]<1 or info[1]>65535: return false
	if not info[2] is String or not info[3] is String or info[3].length()!=64: return false
	var cert := X509Certificate.new()
	if cert.load_from_string(info[2])!=OK: return false
	var ws := WebSocketPeer.new()
	ws.inbound_buffer_size = MAX_IMAGEN*2
	ws.max_queued_packets = 16
	if ws.connect_to_url("wss://%s:%d/"%[info[0],info[1]],TLSOptions.client(cert,DOMINIO))!=OK: return false
	cerrar_emision()
	cliente = ws
	ultimo = Time.get_ticks_msec()
	secreto = info[3]
	secuencia = 0
	estado = "Verificando la mesa…"
	return true

func mover(ficha: String,direccion_paso: int) -> bool:
	if cliente==null or sesion=="" or direccion_paso not in range(4): return false
	secuencia += 1
	return cliente.send_text(JSON.stringify([sesion,secuencia,ficha,direccion_paso]))==OK

func _process(_delta: float) -> void:
	var ahora := Time.get_ticks_msec()
	if cliente!=null: leer_cliente(ahora)
	emision.actualizar(m,ahora)
	if emision.activo and audio.captura==null: audio.iniciar(m)
	if not servidor.is_listening():
		if emision.activo: audio.transmitir([],{},emision.ws)
		elif audio.captura!=null: audio.cerrar(m)
		return
	if servidor.is_connection_available():
		var tcp := servidor.take_connection()
		var canal := StreamPeerTLS.new()
		if conexiones.size()>=40 or canal.accept_stream(tcp,tls)!=OK:
			tcp.disconnect_from_host()
		else:
			conexiones.append({"tcp":tcp,"tls":canal,"ws":null,"inicio":ahora,"id":"","audio":false,"escritura":false,"ultimo_chat":-500,"seq":0,"ultimo":0,"sesion":""})
	var activos := false
	for c in conexiones.duplicate():
		if not atender(c,ahora):
			expulsar(c)
		elif c.id!="": activos = true
	audio.transmitir(conexiones,m.permisos.grupo(),emision.ws if emision.activo else null)
	if activos and ahora>=proximo and not capturando:
		proximo = ahora+200
		capturar()

func atender(c: Dictionary,ahora: int) -> bool:
	if c.id=="" and ahora-c.inicio>10000: return false
	if c.ws==null:
		c.tls.poll()
		if c.tls.get_status()==StreamPeerTLS.STATUS_HANDSHAKING: return true
		if c.tls.get_status()!=StreamPeerTLS.STATUS_CONNECTED: return false
		c.ws = WebSocketPeer.new()
		c.ws.inbound_buffer_size = 4096
		c.ws.outbound_buffer_size = MAX_IMAGEN*2
		c.ws.max_queued_packets = 12
		c.ws.heartbeat_interval = 5.0
		if c.ws.accept_stream(c.tls)!=OK: return false
	var ws: WebSocketPeer = c.ws
	ws.poll()
	if ws.get_ready_state()==WebSocketPeer.STATE_CONNECTING: return true
	if ws.get_ready_state()!=WebSocketPeer.STATE_OPEN: return false
	if c.id!="" and not m.permisos.grupo().has(c.id): return false
	while ws.get_available_packet_count()>0:
		var datos := ws.get_packet()
		if not ws.was_string_packet() or datos.size()>2048: return false
		var texto := datos.get_string_from_utf8()
		if c.id=="":
			if texto.length()!=64: return false
			for id in claves:
				if Crypto.new().constant_time_compare(claves[id].to_ascii_buffer(),datos):
					c.id = id
					break
			if c.id=="" or not m.permisos.grupo().has(c.id): return false
			for anterior in conexiones.duplicate():
				if anterior!=c and anterior.id==c.id: expulsar(anterior)
			c.sesion = clave()
			c.escritura = chat.permisos.get(c.id,m.permisos.grupo()[c.id].rol=="jugador")
			if ws.send_text(JSON.stringify({"sesion":c.sesion,"audio":1,"escritura":c.escritura}))!=OK: return false
			chat.cambio.emit()
		elif texto=="AUD1" and not c.audio:
			c.audio = true
		else:
			var orden = JSON.parse_string(texto)
			if not orden is Array or orden.size()!=4 or orden[0]!=c.sesion: return false
			if orden[1]!=c.seq+1 or not orden[2] is String: return false
			c.seq += 1
			if orden[2]=="chat":
				if not chat.aceptar(self,c,orden[3],ahora): return false
				continue
			if orden[3] not in [0.0,1.0,2.0,3.0]: return false
			var ok: bool = ahora-c.ultimo>=100 and m.permisos.mover(c.id,orden[2],DIRECCIONES[int(orden[3])])
			c.ultimo = ahora
			if ws.send_text(JSON.stringify({"movido":ok}))!=OK: return false
	return true

func capturar() -> void:
	if m.pausa.button_pressed or DisplayServer.get_name()=="headless":
		enviar(PackedByteArray())
		return
	if lienzo==null:
		lienzo = SubViewport.new()
		lienzo.size = Vector2i(960,540)
		lienzo.disable_3d = true
		add_child(lienzo)
		superficie = Control.new()
		lienzo.add_child(superficie)
		superficie.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mascara = preload("res://iluminacion.gd").capa_en(superficie)
		m.crear_elementos_publicos(superficie)
		superficie.draw.connect(m.pintar_visor.bind(superficie,mascara))
		dado = Control.new()
		superficie.add_child(dado)
		dado.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dado.draw.connect(m.dado.pintar.bind(dado))
	capturando = true
	var inicio := generacion
	dado.visible = m.permisos.en_tablero()
	dado.queue_redraw()
	superficie.queue_redraw()
	lienzo.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	capturando = false
	if inicio!=generacion or lienzo==null or not servidor.is_listening(): return
	var foto := lienzo.get_texture().get_image()
	if foto!=null: enviar(foto.save_jpg_to_buffer(0.78))

func enviar(jpg: PackedByteArray) -> void:
	for c in conexiones.duplicate():
		if c.id=="" or not m.permisos.grupo().has(c.id): continue
		var ws: WebSocketPeer = c.ws
		if ws.get_current_outbound_buffered_amount()>32768: continue
		var datos: Dictionary = m.permisos.vista(c.id)
		var propias := []
		for f in datos.get("fichas",[]):
			if f.has("id"): propias.append(f)
		var mensaje := {"modo":datos.modo,"rol":m.permisos.grupo()[c.id].rol,"propias":propias}
		if datos.has("texto"): mensaje.texto = datos.texto
		if ws.send_text(JSON.stringify(mensaje))!=OK:
			expulsar(c)
		elif datos.modo!="pausa" and not jpg.is_empty() and jpg.size()<=MAX_IMAGEN:
			if ws.put_packet(jpg)!=OK: expulsar(c)

func vista_valida(dato: Dictionary) -> bool:
	if dato.get("modo") not in ["tablero","pausa","publicación"] or dato.get("rol") not in ["jugador","observador"]: return false
	if not dato.get("propias") is Array: return false
	for f in dato.propias:
		if not f is Dictionary or not f.get("nombre") is String or not f.get("id") is String: return false
		if not f.get("pg") is float or not f.get("mover") is bool: return false
	return true

func leer_cliente(ahora: int) -> void:
	cliente.poll()
	var fase := cliente.get_ready_state()
	if fase>=WebSocketPeer.STATE_CLOSING or ahora-ultimo>12000:
		desconectar("Conexión perdida o invitación rechazada. Revisá la red y la invitación.")
		return
	if fase!=WebSocketPeer.STATE_OPEN: return
	if secreto!="":
		if cliente.send_text(secreto)!=OK:
			desconectar("No se pudo autenticar.")
			return
		secreto = ""
	while cliente.get_available_packet_count()>0:
		var bytes := cliente.get_packet()
		ultimo = ahora
		if cliente.was_string_packet():
			var dato = JSON.parse_string(bytes.get_string_from_utf8())
			if not dato is Dictionary: continue
			if sesion=="":
				if not dato.get("sesion") is String: continue
				sesion = dato.sesion
				vistas = 0
				imagenes = 0
				bloques = 0
				aplicados = 0
				denegados = 0
				estado = "Conectado"
				if dato.get("escritura") is bool: chat.iniciar(dato.escritura)
				if dato.get("audio")==1:
					audio.visitar(m)
					cliente.send_text("AUD1")
			elif dato.has("chat") or dato.has("escritura") or dato.has("error_chat"):
				chat.recibir(dato)
				continue
			elif dato.has("movido"):
				if dato.movido==true: aplicados += 1
				else: denegados += 1
				estado = "Movimiento aplicado" if dato.movido==true else "Movimiento denegado"
			elif vista_valida(dato):
				if vista.get("modo")!=dato.modo: imagen = null
				vista = dato
				vistas += 1
		elif sesion!="" and bytes.size()>=4 and bytes.decode_u32(0)==audio.MARCA:
			var antes = audio.ultima
			audio.recibir(bytes)
			if audio.ultima>antes: bloques += 1
			continue
		elif sesion!="" and vista.get("modo","pausa")!="pausa" and bytes.size()<=MAX_IMAGEN:
			var foto := Image.new()
			if foto.load_jpg_from_buffer(bytes)==OK and foto.get_size()==Vector2i(960,540):
				imagenes += 1
				if imagen==null: imagen = ImageTexture.create_from_image(foto)
				else: imagen.update(foto)
		recibido.emit()
