extends "res://tests/red_test.gd"

# Iniciar con --anfitrion, --visita y --observador y un mismo identificador único.
func probar() -> void:
	AudioServer.set_bus_mute(0,true)
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 4: await process_frame
	var args := OS.get_cmdline_user_args()
	var ruta := "res://.godot/trio_"+args[-1].validate_filename()
	var r = m.red
	if "--anfitrion" in args:
		var a = m.permisos.agregar("Alba","jugador")
		var b = m.permisos.agregar("Leo","observador")
		var f = m.biblioteca.instanciar("eirik")
		f.x = 0.4
		f.y = 0.5
		m.escena.fichas.append(f)
		m.todo_niebla(false)
		m.marcar()
		assert(m.permisos.asignar(0,a,true))
		assert(r.iniciar("127.0.0.1",0))
		var canal = m.mezcla.canales.musica
		canal.config().uid = "incluido_senderos"
		canal.reproducir()
		for id in [a,b]:
			var archivo := FileAccess.open(ruta+("a" if id==a else "b"),FileAccess.WRITE)
			archivo.store_line(r.invitar(id))
			archivo.store_line(f.control.id)
			archivo.close()
		if not await esperar(func(): return r.conexiones.filter(func(c): return c.audio).size()==2,"dos clientes"): return
		assert(r.chat.enviar(r,"Inicio",""))
		if not await esperar(func(): return r.chat.historial.size()==2,"privado"): return
		assert(r.chat.historial.back().privado)
		assert(r.chat.enviar(r,"Respuesta",a))
		if not await esperar(func(): return f.x>0.4,"movimiento"): return
		r.chat.permitir(r,b,true)
		if not await esperar(func(): return r.chat.historial.size()==4,"observador autorizado"): return
		assert(r.chat.historial.back().rol=="observador")
		r.chat.permitir(r,b,false)
		print(r.informe())
		m.pausa.button_pressed = true
		await create_timer(2).timeout
	else:
		var obs := "--observador" in args
		ruta += "b" if obs else "a"
		if not await esperar(func(): return FileAccess.file_exists(ruta),"invitación"): return
		var archivo := FileAccess.open(ruta,FileAccess.READ)
		var codigo := archivo.get_line()
		var ficha := archivo.get_line()
		archivo.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
		var captura := AudioEffectCapture.new()
		captura.buffer_length = 2
		AudioServer.add_bus_effect(0,captura)
		assert(r.conectar(codigo))
		if not await esperar(func(): return r.imagen!=null and r.bloques>=10 and r.chat.historial.size()>=1,"imagen, música y chat"): return
		assert(r.vista.propias.size()==(0 if obs else 1))
		var pico := 0.0
		for v in captura.get_buffer(captura.get_frames_available()): pico = maxf(pico,v.abs().length())
		print("Pico ",pico)
		assert(pico>0.001)
		var inicial = r.imagen.get_image().get_data()
		if obs:
			assert(not r.chat.enviar(r,"Bloqueado",""))
			assert(r.mover(ficha,3))
			if not await esperar(func(): return r.denegados==1,"movimiento denegado"): return
			if not await esperar(func(): return r.chat.escritura and r.imagen.get_image().get_data()!=inicial,"permiso y tablero actualizado"): return
			assert(r.chat.historial.size()==1)
			assert(r.chat.enviar(r,"Recibido",""))
		else:
			await create_timer(1).timeout
			assert(r.chat.enviar(r,"Privado","master"))
			if not await esperar(func(): return r.chat.historial.size()==3,"respuesta privada"): return
			assert(r.chat.historial.back().privado)
			assert(r.mover(ficha,3))
			if not await esperar(func(): return r.aplicados==1,"movimiento aplicado"): return
		if not await esperar(func(): return r.vista.get("modo")=="pausa","pausa"): return
		assert(r.imagen==null and r.chat.escritura!=obs)
		assert(r.chat.historial.size()==(2 if obs else 4))
		print(r.informe())
	r.detener()
	print("TRIO OK")
	quit()
