extends RefCounted

# Un único receptor local de solo lectura. Nunca acepta órdenes de juego.
var servidor := TCPServer.new()
var ws: WebSocketPeer
var clave := ""
var vence := 0
var inicio := 0
var siguiente := 0
var activo := false

func iniciar() -> String:
	cerrar()
	if servidor.listen(0,"127.0.0.1")!=OK: return ""
	clave = Crypto.new().generate_random_bytes(32).hex_encode()
	vence = Time.get_ticks_msec()+120000
	return str(servidor.get_local_port())+"-"+clave

func cerrar() -> void:
	if servidor.is_listening(): servidor.stop()
	if ws!=null: ws.close(-1)
	ws = null
	clave = ""
	activo = false

func actualizar(m,ahora: int) -> void:
	if not activo and not servidor.is_listening(): return
	if not is_instance_valid(m.ventana) or (not activo and ahora>vence):
		cerrar()
		return
	if ws==null and servidor.is_connection_available():
		ws = WebSocketPeer.new()
		ws.inbound_buffer_size = 4096
		ws.outbound_buffer_size = 2097152
		ws.heartbeat_interval = 5.0
		inicio = ahora
		if ws.accept_stream(servidor.take_connection())!=OK:
			ws = null
			return
	if ws==null: return
	ws.poll()
	if ws.get_ready_state() in [WebSocketPeer.STATE_CLOSING,WebSocketPeer.STATE_CLOSED] or (not activo and ahora-inicio>5000):
		if activo: cerrar()
		else:
			ws.close(-1)
			ws = null
		return
	if ws.get_ready_state()!=WebSocketPeer.STATE_OPEN: return
	if not activo and ws.get_available_packet_count()>0:
		if ws.get_packet().get_string_from_utf8()!=clave:
			ws.close(-1)
			ws = null
			return
		activo = true
		clave = ""
		servidor.stop()
		siguiente = 0
	if not activo: return
	if ws.get_available_packet_count()>0:
		cerrar()
		return
	if ahora<siguiente or ws.get_current_outbound_buffered_amount()>32768: return
	siguiente = ahora+83
	if m.pausa.button_pressed:
		ws.send_text("pausa")
		return
	var foto: Image = m.ventana.get_texture().get_image()
	if foto==null or foto.is_empty(): return
	var factor := minf(1280.0/foto.get_width(),720.0/foto.get_height())
	if factor<1: foto.resize(maxi(1,roundi(foto.get_width()*factor)),maxi(1,roundi(foto.get_height()*factor)),Image.INTERPOLATE_BILINEAR)
	ws.put_packet(foto.save_jpg_to_buffer(0.82))
