extends SceneTree

const Paquete = preload("res://paquete.gd")
const Equipo = preload("res://equipo.gd")
var dir := "res://.godot/cierre_etapa5_%d" % Time.get_ticks_usec()
var m

func _initialize() -> void:
	call_deferred("probar")

func mesa():
	var instancia = preload("res://mesa.tscn").instantiate()
	instancia.biblioteca.base = dir
	root.add_child(instancia)
	return instancia

func probar() -> void:
	m = mesa()
	for i in 5: await process_frame
	m.todo_niebla(false)
	var f: Dictionary = m.biblioteca.instanciar(m.biblioteca.plantillas.keys()[0])
	f.tipo = "PC"
	f.x = .2
	f.y = .3
	f.hoja.items = []
	f.hoja.equipo = Equipo.inicial(f.hoja)
	m.escena.fichas.append(f)
	m.elegido = 0
	m.marcar()
	m.hoja.abrir()
	m.hoja.agregar_id("anillo_zafiro")
	m.hoja.equipar("anillo_zafiro")
	m.hoja.aplicar()
	assert(Equipo.buscar(f,"anillo_zafiro")>=0 and f.hoja.equipo.anillo=="anillo_zafiro")
	var jugador: String = m.permisos.agregar("Ana","jugador")
	assert(jugador!="" and m.permisos.asignar(0,jugador,true))
	m.escribir(1,"Campaña de prueba")
	assert(not m.cambios and m.partida_activa==1)
	var original: String = FileAccess.get_sha256(m.archivos.ruta(1))
	m.auto_guardado.configurar(1)
	f.pg = maxi(1,int(f.pg)-1)
	var pg: int = f.pg
	m.marcar()
	m.auto_guardado.avanzar(60)
	assert(m.auto_guardado.ruta!="" and FileAccess.file_exists(m.auto_guardado.ruta))
	var vieja = m
	vieja.queue_free()
	await process_frame
	m = mesa()
	for i in 5: await process_frame
	assert(m.auto_guardado.lista.item_count==1)
	m.auto_guardado.solicitar()
	assert(m.partida_activa==0 and m.cambios)
	assert(m.escena.fichas.size()==1 and m.escena.fichas[0].pg==pg)
	assert(FileAccess.get_sha256(m.archivos.ruta(1))==original)
	var origen: String = m.datos.mapa
	var destino := ""
	for id in m.catalogo.maps:
		if id!=origen and m.biblioteca.pertenece("maps",id):
			destino = id
			break
	assert(destino!="")
	m.viajes.abrir()
	m.viajes.indices = [0]
	m.viajes.actualizar()
	m.viajes.viajar(destino,[.3,.3])
	assert(m.datos.mapa==destino and m.escena.fichas.size()==1)
	assert(m.datos.escenas[origen].fichas.is_empty())
	assert(m.escena.fichas[0].control.titular==jugador)
	assert(Equipo.buscar(m.escena.fichas[0],"anillo_zafiro")>=0)
	m.todo_niebla(false)
	var panel = m.encuentros
	panel.abrir()
	panel.nombre.text = "Emboscada de prueba"
	panel.nombre.text_changed.emit(panel.nombre.text)
	panel.secreto.button_pressed = true
	panel.plantilla.pressed.emit()
	var clic := InputEventMouseButton.new()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	clic.position = m.origen+m.dimensiones()*Vector2(.6,.5)
	m.entrada(clic)
	assert(panel.borrador.enemigos.size()==1)
	panel.guardar()
	panel.desplegar()
	assert(m.escena.fichas.size()==2 and m.escena.fichas[1].oculto_dm)
	var vista_tablero: Dictionary = m.permisos.vista(jugador)
	assert(vista_tablero.modo=="tablero" and vista_tablero.fichas.size()==1)
	panel.revelar(1)
	m.panel_combate.abrir()
	m.panel_combate.iniciar()
	assert(m.combate.datos.orden.size()==2)
	var pg_enemigo: int = m.escena.fichas[1].pg
	m.combate.recibir(1,1,-1)
	assert(m.escena.fichas[1].pg==maxi(0,pg_enemigo-1))
	m.luz.datos.luces.append({"x":.5,"y":.5,"tipo":0,"radio":3.0,"potencia":100.0,"encendida":false})
	var evento := {"nombre":"Encender farol","disparador":"Manual","accion":"Encender luces","origen":"","destino":"","numero":2,"area":[.2,.2,.6,.6],"repetir":false,"suspendido":false,"ejecutado":false}
	m.escena.eventos = [evento]
	m.eventos.ejecutar(evento,-1)
	assert(evento.ejecutado and m.luz.datos.luces[0].encendida)
	m.diario.abrir()
	m.diario.titulo.text = "El encuentro"
	m.diario.resumen.text = "El grupo llegó al farol."
	m.diario.guardar_sesion()
	var r = m.diario.registro
	r.nombre.text = "Guardiana"
	r.publico.text = "Custodia el farol."
	r.privado.text = "SECRETO DE PRUEBA"
	r.compartible.button_pressed = true
	r.guardar()
	var capturar := "--captura" in OS.get_cmdline_user_args()
	m.ventana = Window.new()
	m.pantalla = Control.new()
	r.publicar()
	var vista: Dictionary = m.permisos.vista(jugador)
	assert(vista.modo=="publicación" and vista.texto.contains("Guardiana"))
	assert(not JSON.stringify(vista).contains("SECRETO DE PRUEBA"))
	if capturar:
		var render := SubViewport.new()
		render.size = Vector2i(640,480)
		render.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var lienzo := Control.new()
		lienzo.size = render.size
		var capa: TextureRect = m.Luz.capa_en(lienzo)
		lienzo.draw.connect(func(): m.pintar_visor(lienzo,capa))
		render.add_child(lienzo)
		m.add_child(render)
		for i in 8: await process_frame
		await RenderingServer.frame_post_draw
		var antes: Image = render.get_texture().get_image()
		r.privado.text = "OTRO SECRETO DE PRUEBA"
		r.guardar()
		lienzo.queue_redraw()
		for i in 8: await process_frame
		await RenderingServer.frame_post_draw
		var despues: Image = render.get_texture().get_image()
		assert(antes.get_data()==despues.get_data())
		render.queue_free()
	m.ventana.free()
	m.pantalla.free()
	m.ventana = null
	m.pantalla = null
	m.biblioteca.limpiar_arte()
	assert(m.archivos.valida(m.datos))
	m.escribir(2,"Sesión recuperada")
	assert(not m.cambios and m.partida_activa==2)
	assert(FileAccess.get_sha256(m.archivos.ruta(1))==original)
	var zip := dir+"/cierre.zip"
	var historia: String = m.biblioteca.historia
	assert(Paquete.exportar(dir,historia,zip,true))
	assert(Paquete.importar(dir,zip,"Copia de cierre")=="Copia de cierre")
	m.biblioteca.cargar_historia("Copia de cierre")
	m.biblioteca.elegir_historia("Copia de cierre")
	var importada: Dictionary = m.archivos.cargar(2)
	assert(not importada.is_empty() and m.abrir(importada.mapa,importada))
	assert(m.datos.escenas.size()>=2 and m.escena.eventos[0].ejecutado)
	assert(m.escena.encuentro.plan.nombre=="Emboscada de prueba")
	assert(Equipo.buscar(m.escena.fichas[0],"anillo_zafiro")>=0)
	assert(m.datos.diario.sesiones[0].resumen=="El grupo llegó al farol.")
	assert(m.datos.diario.registro.entidades[0].privado.contains("SECRETO DE PRUEBA"))
	assert(FileAccess.get_sha256(dir.path_join(historia).path_join("Partidas/mesa_1.json"))==original)
	print("CIERRE ETAPA 5 OK")
	quit()

func _finalize() -> void:
	preload("res://tests/limpieza_temporal.gd").limpiar(dir)
