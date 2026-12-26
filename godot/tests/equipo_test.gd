extends SceneTree
var errores := 0

func _initialize() -> void:
	call_deferred("probar")

func verificar(ok: bool,msg: String) -> void:
	if not ok:
		push_error(msg)
		errores += 1

func poner(h,id: String) -> void:
	for i in h.biblioteca.item_count:
		if h.biblioteca.get_item_metadata(i)==id:
			h.biblioteca.select(i)
			h.agregar_equipo()
			h.objetos.get_child(0).get_child(2).pressed.emit()
			return

func probar() -> void:
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 4: await process_frame
	var h = m.hoja
	m.archivos.base = "res://.godot/equipo_%d_"%Time.get_ticks_usec()
	m.seleccionar(m.catalogo.actors.keys().find("eirik"))
	var e := InputEventMouseButton.new()
	e.pressed = true
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = m.tablero.size/2
	m.entrada(e)
	m.duplicar()
	var p = m.panel_combate
	p.abrir()
	p.iniciar()
	var i: int = m.combate.activo()
	m.elegido = i
	h.abrir()
	h.tabs.current_tab = 2
	poner(h,"espada_larga")
	poner(h,"escudo")
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/ui_equipo.png")
	h.aplicar()
	verificar(m.combate.ca(i)==18 and m.combate.ca(1-i)==16,"CA propia")
	verificar(p.dano.text=="1d8+3" and p.bono.value==5 and p.tipo.selected==10,"espada")
	h.abrir()
	h.doble.button_pressed = true
	h.campos.nivel.value = 5
	h.campos.fue.value = 18
	h.aplicar()
	verificar(m.combate.ca(i)==16 and p.dano.text=="1d10+4" and p.bono.value==7,"versátil")
	h.abrir()
	poner(h,"escamas")
	poner(h,"arco")
	h.campos.dex.value = 18
	h.aplicar()
	verificar(m.combate.ca(i)==16 and p.dano.text=="1d8+4" and p.tipo.selected==11,"arco y armadura media")
	verificar(m.archivos.guardar(1,m.datos),"guardado")
	var partida = m.archivos.cargar(1)
	m.restaurar(partida)
	m.elegido = i
	h.abrir()
	verificar(h.equipo.arma=="arco" and h.equipo.doble,"restaurar")
	h.equipar("escudo")
	verificar(h.equipo.arma=="" and not h.equipo.doble,"incompatibilidad")
	h.cerrar()
	var hoja = m.escena.fichas[i].hoja
	verificar(hoja.equipo.arma=="arco","cancelación")
	hoja.equipo.escudo = "escudo"
	verificar(not h.valida(hoja),"rechazar conflicto")
	print("EQUIPO OK" if not errores else "Fallos %d"%errores)
	quit(errores)
