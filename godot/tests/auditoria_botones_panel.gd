extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	if DisplayServer.get_name()=="headless": root.size = Vector2i(1280,720)
	var mesa = preload("res://mesa.tscn").instantiate()
	root.add_child(mesa)
	for i in 8: await process_frame
	mesa.seleccionar(mesa.catalogo.actors.keys().find("eirik"))
	var clic := InputEventMouseButton.new()
	clic.position = mesa.origen+Vector2(720,880)*mesa.factor()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	mesa.entrada(clic)
	clic.pressed = false
	mesa.entrada(clic)
	mesa.elegido = 0
	mesa.ui.reducido.button_pressed = true
	var errores := 0
	for id in mesa.ui.acciones:
		mesa.ui.acciones[id].call()
		for i in 3: await process_frame
		for b in mesa.ui.lateral.find_children("*","Button",true,false):
			if b is OptionButton or b is CheckBox or b is CheckButton or not b.is_visible_in_tree(): continue
			if b.get_parent() is VBoxContainer and not b.text.is_empty():
				print("ACCION VERTICAL: ",id," · ",b.text)
				errores += 1
			var limite: Rect2 = mesa.ui.scroll.get_global_rect()
			var area: Rect2 = b.get_global_rect()
			if area.position.x<limite.position.x-1 or area.end.x>limite.end.x+1:
				print("FUERA DE ANCHO: ",id," · ",b.text," · ",area," / ",limite)
				errores += 1
	for b in mesa.ui.lateral.find_children("*","Button",true,false):
		if b is OptionButton or b is CheckBox or b is CheckButton: continue
		if not b.text.is_empty() and b.icon==null:
			print("SIN ICONO: ",b.text," · ",b.get_path())
			errores += 1
	print("AUDITORIA TERMINADA · ",errores," errores")
	quit(1 if errores else 0)
