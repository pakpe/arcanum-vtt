extends SceneTree
var m
var errores := 0
var capturar := false

func _initialize() -> void:
	call_deferred("probar")

func verificar(ok: bool,nota: String) -> void:
	if not ok:
		errores += 1
		push_error(nota)

func foto(id: String) -> void:
	if not capturar: return
	await create_timer(0.29).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/ui_"+id+".png")

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	capturar = "--captura" in OS.get_cmdline_user_args()
	for i in 5: await process_frame
	await foto("inicio")
	verificar(m.ui.acceso_red.is_visible_in_tree(),"acceso a red desde el inicio")
	m.ui.acceso_red.pressed.emit()
	await create_timer(.35).timeout
	verificar(m.ui.partida.visible and m.panel_red.boton.is_visible_in_tree(),"panel de red")
	verificar(m.ui.scroll.get_global_rect().encloses(m.panel_red.boton.get_global_rect()),"acceso sin desplazar")
	m.cancelar()
	await create_timer(.35).timeout
	for i in [1,2]:
		m.ui.grupos.current_tab = i
		verificar(m.ui.filas.get_child_count()>0,"grupo con fichas")
		for fila in m.ui.filas.get_children():
			verificar(m.catalogo.actors[fila.get_meta("id")].type==("PC" if i==1 else "NPC"),"filtro de tipo")
	m.ui.grupos.current_tab = 0
	verificar(m.ui.foco.global_position.is_equal_approx(m.ui.botones[m.ui.activo].global_position),"indicador inicial")
	m.todo_niebla(false)
	for id in ["eirik","aren","orco_gritando","goblin_gracioso"]:
		var i: int = m.catalogo.actors.keys().find(id)
		m.ui.filas.get_child(i).pressed.emit()
		var e := InputEventMouseButton.new()
		e.pressed = true
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = m.origen + [Vector2(720,880),Vector2(560,1200),Vector2(1200,880),Vector2(1360,1200)][m.escena.fichas.size()]*m.factor()
		m.entrada(e)
	verificar(m.escena.fichas.size()==4,"colocar fichas")
	m.elegido = 0
	m.actualizar()
	m.ui.zoom(1.2)
	var tam = m.tablero.size
	await foto("mesa")
	for id in m.ui.botones:
		for pulsado in [true,false]:
			var clic := InputEventMouseButton.new()
			clic.position = m.ui.botones[id].get_global_rect().get_center()
			clic.button_index = MOUSE_BUTTON_LEFT
			clic.pressed = pulsado
			root.push_input(clic,true)
		if id=="combate": m.panel_combate.iniciar()
		for j in 3: await process_frame
		verificar(m.ui.activo==id,"activo "+id)
		verificar(m.tablero.size==tam and is_equal_approx(m.zoom,1.2),"encuadre "+id)
		verificar(m.ui.lateral.size.x<=m.ui.scroll.size.x+1,"ancho "+id)
		await foto(id)
	m.cambiar_tab("actors")
	m.filtro.text="Eirik"
	m.poblar()
	verificar(m.ui.filas.get_child_count()==1,"búsqueda")
	m.ui.reducido.button_pressed = true
	for i in 2:
		for id in m.ui.botones:
			m.ui.botones[id].pressed.emit()
			verificar(m.ui.activo==id,"cambio rápido "+id)
	m.cancelar()
	print("INTERFAZ OK" if errores==0 else "Fallos %d"%errores)
	quit(errores)
