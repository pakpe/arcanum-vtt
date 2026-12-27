extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	var mesa = preload("res://mesa.tscn").instantiate()
	root.add_child(mesa)
	for i in 6: await process_frame
	mesa.ui.reducido.button_pressed = true
	mesa.seleccionar(mesa.catalogo.actors.keys().find("eirik"))
	var clic := InputEventMouseButton.new()
	clic.position = mesa.origen+Vector2(720,880)*mesa.factor()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	mesa.entrada(clic)
	clic.pressed = false
	mesa.entrada(clic)
	mesa.elegido = 0
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.godot/revision_paneles"))
	var elegidos := OS.get_cmdline_user_args()
	for id in mesa.ui.acciones:
		if not elegidos.is_empty() and id not in elegidos: continue
		mesa.ui.acciones[id].call()
		for i in 4: await process_frame
		for tramo in 3:
			var barra: VScrollBar = mesa.ui.scroll.get_v_scroll_bar()
			mesa.ui.scroll.scroll_vertical = roundi((barra.max_value-barra.page)*tramo/2.0)
			for i in 2: await process_frame
			await RenderingServer.frame_post_draw
			var foto := root.get_texture().get_image()
			if foto!=null: foto.save_png("res://.godot/revision_paneles/"+id+"_"+str(tramo)+".png")
	print("REVISION VISUAL GUARDADA")
	quit()
