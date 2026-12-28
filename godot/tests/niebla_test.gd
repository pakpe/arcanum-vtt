extends SceneTree

var mesa
var fallos := 0

func _initialize() -> void:
	call_deferred("probar")

func comprobar(ok: bool, caso: String) -> void:
	if not ok:
		fallos += 1
		push_error(caso)

func pulsar(p: Vector2, inicio: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = mesa.origen+p*mesa.factor()
	e.pressed = inicio
	mesa.entrada(e)

func probar() -> void:
	mesa = preload("res://mesa.tscn").instantiate()
	root.add_child(mesa)
	await process_frame
	await process_frame
	mesa.archivos.base = "res://.godot/niebla_%s_" % Time.get_ticks_usec()
	mesa.refrescar_slots()
	var a = mesa.datos.mapa
	var b = mesa.catalogo.maps.keys()[0]
	var centro := Vector2(880,880)
	var oculto := Vector2(1520,1520)
	comprobar(mesa.niebla.oculta(centro),"cubierto de inicio")
	for p in [centro,oculto]:
		mesa.seleccionar(2)
		pulsar(p,true)
		pulsar(p,false)
		# Esta prueba comprueba la edición manual, sin revelado automático de PJ.
		mesa.escena.fichas[-1].tipo = "NPC"
	mesa.todo_niebla(true)
	mesa.abrir_niebla()
	mesa.forma.get_child(1).pressed.emit()
	pulsar(Vector2(1240,1320),true)
	pulsar(Vector2(460,590),false)
	comprobar(not mesa.niebla.oculta(centro) and mesa.niebla.oculta(oculto),"rectángulo invertido")
	mesa.forma.get_child(0).pressed.emit()
	mesa.modo_niebla(true)
	pulsar(centro,true)
	comprobar(not mesa.niebla.oculta(centro),"no publicar borrador")
	pulsar(centro,false)
	comprobar(mesa.niebla.oculta(centro),"volver a ocultar")
	mesa.deshacer_niebla()
	comprobar(not mesa.niebla.oculta(centro),"deshacer")
	mesa.modo_niebla(false)
	pulsar(oculto,true)
	mesa.cancelar()
	comprobar(mesa.niebla.oculta(oculto),"cancelación")
	mesa.abrir_niebla()
	pulsar(Vector2(1190,1000),true)
	pulsar(Vector2(1600,1000),false)
	comprobar(not mesa.niebla.oculta(Vector2(1430,1000)),"pincel continuo")
	if "--captura" in OS.get_cmdline_user_args():
		mesa.alternar_visor()
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/master.png")
		var vista: Image = mesa.ventana.get_texture().get_image()
		vista.save_png("res://.godot/jugadores.png")
		comprobar(vista.get_pixel(655,475).v > 0.02,"fondo atenuado visible bajo la niebla")
		comprobar(vista.get_pixel(455,275).v > 0.02,"zona visible")
		mesa.todo_niebla(true)
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		var negra: Image = mesa.ventana.get_texture().get_image()
		comprobar(negra.get_pixel(250,275).v < vista.get_pixel(250,275).v,"el mapa cubierto queda atenuado")
		mesa.deshacer_niebla()
		await process_frame
		await RenderingServer.frame_post_draw
		mesa.pausa.button_pressed = true
		await process_frame
		await RenderingServer.frame_post_draw
		comprobar(mesa.ventana.get_texture().get_image().get_pixel(455,275).v < 0.02,"proyección pausada")
		mesa.alternar_visor()
		await process_frame
		mesa.alternar_visor()
		await process_frame
		mesa.alternar_visor()
	var original = mesa.niebla.estado
	mesa.abrir(b)
	comprobar(mesa.niebla.oculta(Vector2(100,100)),"mapa nuevo")
	mesa.todo_niebla(false)
	mesa.escribir(1)
	mesa.nueva()
	mesa.retomar()
	comprobar(mesa.datos.mapa==b and not mesa.niebla.oculta(Vector2(100,100)),"mapa revelado")
	mesa.abrir(a)
	comprobar(mesa.niebla.estado==original and mesa.niebla.oculta(oculto) and not mesa.niebla.oculta(centro),"restaurar máscara")
	mesa.todo_niebla(true)
	comprobar(mesa.niebla.oculta(centro),"cubrir todo")
	mesa.escena.niebla = ""
	comprobar(not mesa.archivos.valida(mesa.datos),"rechazar máscara incompleta")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(mesa.archivos.ruta(1)))
	print("NIEBLA OK" if fallos==0 else "Fallos %s" % fallos)
	quit(fallos)
