extends SceneTree

var mesa
var fallos := 0

func _initialize() -> void:
	call_deferred("probar")

func verificar(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func clic(pos: Vector2, btn := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.position = pos
	e.pressed = true
	e.button_index = btn
	mesa.entrada(e)

func probar() -> void:
	mesa = preload("res://mesa.tscn").instantiate()
	root.add_child(mesa)
	await process_frame
	await process_frame
	var prefijo := "res://.godot/prueba_%d_" % Time.get_ticks_usec()
	mesa.archivos.base = prefijo
	mesa.refrescar_slots()
	mesa.editar(false,"iman")
	var primero = mesa.datos.mapa
	var otro = mesa.catalogo.maps.keys()[0]
	for id in mesa.catalogo.maps:
		verificar(load("res://assets/"+mesa.catalogo.maps[id].path)!=null, id)
	for id in mesa.iconos:
		verificar(mesa.iconos[id]!=null, id)
	var p := Vector2(mesa.tablero.size)/2
	mesa.seleccionar(2)
	clic(p)
	mesa.duplicar()
	mesa.modificar(-2)
	mesa.seleccionar(4)
	clic(p+Vector2(0,125))
	clic(p,MOUSE_BUTTON_WHEEL_UP)
	verificar(mesa.zoom > 1 and mesa.centro(mesa.escena.fichas[0]).is_equal_approx(p),"zoom")
	clic(p)
	var mover := InputEventMouseMotion.new()
	mover.position = p-Vector2(100,80)
	mover.button_mask = MOUSE_BUTTON_MASK_LEFT
	mesa.entrada(mover)
	verificar(mesa.centro(mesa.escena.fichas[0]).is_equal_approx(mover.position),"arrastre")
	mesa.grid.button_pressed = true
	if "--captura" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/mesa.png")
	mesa.abrir(otro)
	mesa.seleccionar(1)
	clic(p)
	mesa.guardar()
	mesa.nombre_partida.text = "Una aventura"
	mesa.dialogo_nombre.hide()
	mesa.aplicar_nombre()
	mesa.nueva()
	mesa.retomar()
	verificar(mesa.datos.mapa==otro and mesa.escena.fichas.size()==1,"restaurar mapa")
	mesa.abrir(primero)
	var fs = mesa.escena.fichas
	verificar(fs.size()==3 and fs[0].pg==fs[1].pg+2 and mesa.escena.rejilla,"copias independientes")
	verificar(mesa.centro(fs[0]).is_equal_approx(p-Vector2(100,80)/1.2),"posición recuperada")
	mesa.elegido = 0
	mesa.quitar()
	mesa.escribir(1)
	var path = mesa.archivos.ruta(1)
	verificar(not mesa.archivos.leer(path+".bak").is_empty(),"respaldo")
	for texto in ["{", "{\"version\":99}"]:
		var f := FileAccess.open(path,FileAccess.WRITE)
		f.store_string(texto)
		f.close()
		verificar(mesa.archivos.cargar(1).is_empty() and not mesa.archivos.guardar(1,mesa.datos) and FileAccess.get_file_as_string(path)==texto,"conservar archivo incompatible")
	for sufijo in ["",".tmp",".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+sufijo))
	print("MESA OK" if fallos==0 else "Fallos: %s" % fallos)
	quit(fallos)

