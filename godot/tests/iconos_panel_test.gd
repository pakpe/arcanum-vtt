extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	if DisplayServer.get_name()=="headless": root.size = Vector2i(1280,720)
	var mesa = preload("res://mesa.tscn").instantiate()
	root.add_child(mesa)
	for i in 8: await process_frame
	mesa.ui.abrir_extra("partida")
	for i in 8: await process_frame
	assert(mesa.panel_red.boton.icon!=null)
	assert(mesa.panel_red.boton.get_parent() is GridContainer)
	assert(mesa.panel_red.boton.get_parent().columns==2)
	for b in mesa.acciones_partida: assert(b.icon!=null and b.get_parent().columns==2)
	for tabla in mesa.ui.partida.find_children("*","GridContainer",true,false):
		if not tabla.is_visible_in_tree(): continue
		for boton in tabla.get_children():
			if boton is Button:
				assert(boton.get_rect().end.x<=tabla.size.x+1.0)
	mesa.ui.abrir_medidas()
	for i in 4: await process_frame
	assert(mesa.medir_limpio.icon!=null and mesa.medir_limpio.get_parent().columns==2)
	print("ICONOS PANEL OK")
	quit()
