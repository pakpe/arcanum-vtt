extends SceneTree
const Red = preload("res://red.gd")
var m
var jugador = Red.new()
var observador = Red.new()
var host

func _initialize() -> void:
	call_deferred("probar")

func esperar(condicion: Callable,detalle: String) -> bool:
	var fin := Time.get_ticks_msec()+12000
	while not condicion.call() and Time.get_ticks_msec()<fin: await process_frame
	if condicion.call(): return true
	push_error(detalle)
	quit(1)
	return false

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	root.add_child(jugador)
	root.add_child(observador)
	for i in 4: await process_frame
	host = m.red
	var ana = m.permisos.agregar("Ana","jugador")
	var leo = m.permisos.agregar("Leo","observador")
	var inicial = m.datos.duplicate(true)
	var panel = m.panel_chat
	assert(host.iniciar("127.0.0.1",0))
	var uno = host.invitar(ana)
	var dos = host.invitar(leo)
	assert(jugador.conectar(uno) and observador.conectar(dos))
	if not await esperar(func(): return jugador.chat.disponible and observador.chat.disponible,"conexión"): return
	assert(jugador.chat.escritura and not observador.chat.escritura)
	assert(not observador.chat.enviar(observador,"Hola",""))
	observador.secuencia += 1
	observador.cliente.send_text(JSON.stringify([observador.sesion,observador.secuencia,"chat",{"texto":"Prueba","destino":""}]))
	if not await esperar(func(): return observador.chat.aviso!="","validación del servidor"): return
	assert(host.chat.historial.is_empty())
	assert(not jugador.chat.enviar(jugador," ","") and not jugador.chat.enviar(jugador,"A".repeat(401),""))
	assert(not jugador.chat.enviar(jugador,"Privado",leo))
	assert(jugador.chat.enviar(jugador,"¿Qué vemos en la puerta?",""))
	if not await esperar(func(): return observador.chat.historial.size()==1,"canal público"): return
	assert(observador.chat.historial[0].nombre=="Ana" and panel.nuevos==1)
	panel.boton.pressed.emit()
	assert(panel.visible and panel.nuevos==0)
	panel.escribir.text = "Hay una inscripción en el dintel."
	panel.publicar()
	if not await esperar(func(): return jugador.chat.historial.size()==2,"máster"): return
	assert(jugador.chat.historial.back().rol=="máster")
	await create_timer(.6).timeout
	assert(jugador.chat.enviar(jugador,"[b]Busco trampas[/b]","master"))
	if not await esperar(func(): return host.chat.historial.size()==3,"privado al máster"): return
	assert("[b]Busco trampas[/b]" in panel.lista.get_parsed_text())
	for i in panel.destino.item_count:
		if panel.destino.get_item_metadata(i)==ana: panel.destino.select(i)
	panel.mostrar_permiso()
	panel.escribir.text = "Detectás un hilo de plata."
	panel.publicar()
	if not await esperar(func(): return jugador.chat.historial.size()==4,"respuesta privada"): return
	assert(jugador.chat.historial.back().privado and observador.chat.historial.size()==2)
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(.3).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/chat.png")
	panel.permiso.button_pressed = false
	host.chat.permitir(host,leo,true)
	if not await esperar(func(): return observador.chat.escritura and not jugador.chat.escritura,"permisos individuales"): return
	assert(observador.chat.enviar(observador,"Saludos",""))
	if not await esperar(func(): return jugador.chat.historial.size()==5,"observador autorizado"): return
	assert(jugador.chat.historial.back().rol=="observador")
	assert(m.datos==inicial)
	panel.escribir.text = "Borrador privado"
	jugador.detener()
	assert(jugador.chat.historial.is_empty() and jugador.conectar(uno))
	if not await esperar(func(): return jugador.chat.disponible,"reconexión"): return
	assert(not jugador.chat.escritura and jugador.chat.historial.is_empty())
	assert(panel.enviar.disabled and panel.seleccionado()=="ausente")
	panel.publicar()
	assert(panel.escribir.text=="Borrador privado" and observador.chat.historial.size()==3)
	jugador.secuencia += 1
	jugador.cliente.send_text(JSON.stringify([jugador.sesion,jugador.secuencia,"chat",{"texto":"Mensaje bloqueado","destino":""}]))
	if not await esperar(func(): return jugador.chat.aviso!="","silencio tras reconexión"): return
	assert(host.chat.historial.size()==5)
	host.revocar(leo)
	if not await esperar(func(): return observador.cliente==null,"revocación"): return
	assert(observador.chat.historial.is_empty())
	host.detener()
	assert(panel.lista.get_parsed_text()=="" and host.chat.historial.is_empty() and not panel.visible)
	print("CHAT OK")
	quit()
