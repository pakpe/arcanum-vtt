extends SceneTree

var m

func _initialize() -> void:
	call_deferred("probar")

func crear(disparador: String,accion: String,origen := "",destino := "",numero := 2,repetir := false) -> Dictionary:
	return {"nombre":disparador,"disparador":disparador,"accion":accion,"origen":origen,"destino":destino,"numero":numero,"area":[0.2,0.2,0.6,0.6],"repetir":repetir,"suspendido":false,"ejecutado":false}

func probar() -> void:
	m = load("res://mesa.tscn").instantiate()
	m.biblioteca.base = "user://eventos_"+Crypto.new().generate_random_bytes(8).hex_encode()
	root.add_child(m)
	for i in 5: await process_frame
	var jefe = m.biblioteca.instanciar(m.biblioteca.plantillas.keys()[0])
	jefe.x = 0.1
	jefe.y = 0.1
	jefe.evento_id = "jefe1"
	m.escena.fichas.append(jefe)
	m.combate.preparar(jefe)
	m.luz.datos.luces.append({"x":0.5,"y":0.5,"tipo":0,"radio":3.0,"potencia":100.0,"encendida":false})
	var puerta = {"tramo":[0.2,0.2,0.2,0.4],"abierta":false,"bloqueada":true,"evento_id":"puerta1"}
	m.luz.datos.puertas = [puerta]
	var v = crear("Derrotar jefe","Desbloquear puerta","jefe1","puerta1")
	var ronda = crear("Ronda","Alternar luces","","",2,true)
	var zona = crear("Entrar en zona","Activar trampa","","",3,true)
	var entrada = crear("Entrar al mapa","Encender luces")
	var cofre = crear("Abrir cofre","Reproducir efecto","cofre1","incluido_campana")
	var abrir = crear("Abrir puerta","Revelar zona","puerta1")
	var mapa_destino: String = m.catalogo.maps.keys().filter(func(k): return k!=m.datos.mapa and m.biblioteca.pertenece("maps",k))[0]
	var salida = {"tipo":"Portal","destino":mapa_destino,"a":[0.5,0.5],"b":[0.5,0.5],"bloqueada":true,"evento_id":"salida1"}
	m.escena.pasos = [salida]
	var jefe_salida = crear("Derrotar jefe","Desbloquear salida","jefe1","salida1")
	m.escena.eventos = [v,ronda,zona,entrada,cofre,abrir,jefe_salida]
	assert(m.archivos.valida(m.datos))
	m.combate.recibir(0,jefe.pg+1,-1)
	assert(not puerta.bloqueada and v.ejecutado and not salida.bloqueada)
	m.combate.datos.ronda = 2
	m.eventos.disparar("Ronda")
	assert(m.luz.datos.luces[0].encendida)
	m.eventos.disparar("Ronda")
	assert(m.luz.datos.luces[0].encendida)
	m.combate.datos.ronda = 0
	jefe.pg = 10
	m.eventos.observar()
	jefe.x = 0.4
	jefe.y = 0.4
	m.eventos.observar()
	assert(jefe.pg==7)
	m.eventos.observar()
	assert(jefe.pg==7)
	jefe.x = 0.1
	m.eventos.observar()
	jefe.x = 0.4
	m.eventos.observar()
	assert(jefe.pg==4)
	m.escena.cofres = [{"nombre":"Cofre","x":0.7,"y":0.7,"items":[],"oro":0,"evento_id":"cofre1"}]
	m.elegido = 0
	var clic := InputEventMouseButton.new()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	clic.position = m.centro(m.escena.cofres[0])
	m.entrada(clic)
	assert(cofre.ejecutado and m.mezcla.canales.efectos.activo!=null)
	m.botin.hide()
	m.efectos.seleccionar("puertas",puerta)
	m.efectos.alternar()
	assert(abrir.ejecutado)
	assert(m.archivos.guardar(1,m.datos))
	var d = m.archivos.cargar(1)
	assert(d.escenas[d.mapa].eventos[0].ejecutado and d.escenas[d.mapa].eventos[1].ultima_ronda==2)
	assert(m.abrir(d.mapa,d))
	assert(m.escena.eventos[0].ejecutado)
	var malo = m.datos.duplicate(true)
	malo.escenas[malo.mapa].eventos[0].accion = "inválida"
	assert(not m.archivos.valida(malo))
	m.ui.botones.eventos.pressed.emit()
	assert(m.eventos.visible)
	m.eventos.nombre.text = "Prueba manual"
	m.eventos.disparador.select(0)
	m.eventos.accion.select(0)
	m.eventos.opciones()
	m.eventos.guardar()
	assert(m.escena.eventos.back().nombre=="Prueba manual")
	m.eventos.editar(m.escena.eventos.back())
	m.eventos.nombre.text = "Editado"
	m.eventos.guardar()
	assert(m.escena.eventos.back().nombre=="Editado")
	if DisplayServer.get_name()!="headless":
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://eventos.png")
	print("EVENTOS OK")
	quit()
