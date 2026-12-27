extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	var mesa = preload("res://mesa.tscn").instantiate()
	root.add_child(mesa)
	for i in 4: await process_frame
	var panel = mesa.panel_red
	panel.abrir()
	assert(not panel.opciones_red.visible)
	assert(panel.direcciones.item_count>0)
	assert(mesa.red.iniciar("127.0.0.1",0))
	panel.refrescar()
	assert(panel.host.visible and not panel.unirse.visible)
	panel.nuevo_nombre.text = "Invitada"
	panel.agregar_persona()
	assert(panel.personas.item_count==1)
	var id: String = panel.personas.get_item_metadata(panel.personas.selected)
	assert(mesa.permisos.grupo()[id].rol=="jugador")
	panel.invitar()
	assert(mesa.red.claves.has(id))
	panel.anular()
	assert(not mesa.red.claves.has(id))
	mesa.red.detener()
	panel.codigo.text = "invitación incompleta"
	panel.entrar()
	assert("invitación" in panel.aviso.text.to_lower())
	panel.cerrar()
	print("PANEL RED SIMPLE OK")
	quit()
