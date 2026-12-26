extends SceneTree
const Eq = preload("res://equipo.gd")
var errores := 0

func _initialize() -> void:
	call_deferred("probar")

func verificar(ok: bool,msg: String) -> void:
	if not ok:
		push_error(msg)
		errores += 1

func agregar(h,id: String) -> void:
	for i in h.biblioteca.item_count:
		if h.biblioteca.get_item_metadata(i)==id:
			h.biblioteca.select(i)
			h.agregar_equipo()
			return

func probar() -> void:
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for j in 4: await process_frame
	m.archivos.base = "res://.godot/consumibles_%d_"%Time.get_ticks_usec()
	m.seleccionar(m.catalogo.actors.keys().find("eirik"))
	var e := InputEventMouseButton.new()
	e.pressed = true
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = m.tablero.size/2
	m.entrada(e)
	m.duplicar()
	m.panel_combate.abrir()
	m.panel_combate.iniciar()
	var i: int = m.combate.activo()
	m.elegido = i
	var f = m.escena.fichas[i]
	var otro = m.escena.fichas[1-i]
	var h = m.hoja
	var p = m.magia
	h.abrir()
	h.tabs.current_tab = 2
	for id in ["capa","pergamino_acelerar","pergamino_proyectil","pocion","pocion"]: agregar(h,id)
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/ui_consumibles.png")
	h.objetos.get_child(0).get_child(2).pressed.emit()
	verificar(p.visible and p.objeto=="pocion" and p.listo,"preparar poción")
	p.lanzar()
	verificar(f.hoja.items[0][1]==2,"PG completos")
	f.pg = 1
	p.lanzar()
	verificar(f.pg>=5 and f.pg<=11 and f.hoja.items[0][1]==1,"curar una vez")
	p.deshacer()
	verificar(f.pg==1 and f.hoja.items[0][1]==2,"devolver poción")
	otro.pg = 0
	p.apuntar(m.centro(otro))
	p.lanzar()
	verificar(otro.pg>=4 and f.hoja.items[0][1]==1,"administrar a otra ficha")
	m.cancelar()
	h.abrir()
	h.usar_objeto("capa")
	verificar(f.estado.condiciones.get("invisible")==600,"activar capa")
	h.abrir()
	h.usar_objeto("pergamino_proyectil")
	m.cancelar()
	verificar(Eq.buscar(f,"pergamino_proyectil")>=0,"cancelación")
	h.abrir()
	h.usar_objeto("pergamino_proyectil")
	p.apuntar(m.centro(otro))
	var pg = otro.pg
	p.lanzar()
	verificar(otro.pg<pg and Eq.buscar(f,"pergamino_proyectil")==-1 and not f.estado.has("capa"),"consumir pergamino")
	p.deshacer()
	verificar(otro.pg==pg and f.estado.has("capa") and Eq.buscar(f,"pergamino_proyectil")>=0,"revertir")
	m.cancelar()
	h.abrir()
	h.usar_objeto("pergamino_acelerar")
	p.apuntar(m.centro(f))
	p.lanzar()
	verificar(m.combate.ca(i)==18 and f.recursos.actual[2]==0 and Eq.buscar(f,"pergamino_acelerar")==-1,"concentración sin espacios")
	verificar(m.archivos.guardar(1,m.datos),"guardar")
	m.restaurar(m.archivos.cargar(1))
	verificar(m.combate.ca(i)==18 and Eq.buscar(m.escena.fichas[i],"pergamino_acelerar")==-1,"restaurar")
	m.elegido = i
	h.abrir()
	agregar(h,"pergamino_fuego")
	h.usar_objeto("pergamino_fuego")
	p.apuntar(m.centro(m.escena.fichas[i]))
	verificar(p.incluidos.size()==2,"área del pergamino")
	p.lanzar()
	verificar(Eq.buscar(m.escena.fichas[i],"pergamino_fuego")==-1,"un solo gasto")
	p.deshacer()
	m.cancelar()
	h.abrir()
	h.usar_objeto("capa")
	m.combate.atacar(1-i,"Espada",5,"1d8+3",0)
	verificar(not m.escena.fichas[i].estado.condiciones.has("invisible"),"atacar revela")
	m.magia.abrir()
	verificar(p.objeto=="" and p.poder.resumen.is_visible_in_tree(),"volver a magia")
	print("CONSUMIBLES OK" if not errores else "Fallos %d"%errores)
	quit(errores)
