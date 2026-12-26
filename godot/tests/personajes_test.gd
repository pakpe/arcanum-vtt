extends SceneTree

var dir := "res://.godot/personajes_%d"%Time.get_ticks_usec()
var directorio_temporal := dir

func _initialize() -> void:
	call_deferred("probar")

func mesa():
	var m = preload("res://mesa.tscn").instantiate()
	m.biblioteca.base = dir
	root.add_child(m)
	return m

func probar() -> void:
	var m = mesa()
	await process_frame
	var b = m.biblioteca
	var h = m.hoja
	b.abrir()
	b.cambiar("actors")
	var total: int = b.lista.item_count
	var antes := JSON.stringify(m.datos)
	b.personaje("Crear")
	assert(h.visible and not b.visible and h.tipo.visible)
	h.campos.name.text = "Luz del norte"
	h.campos.hp.value = 23
	h.objeto("Corona",1)
	h.aplicar()
	assert(b.visible and not h.visible and b.grupos.current_tab==1)
	var id: String = b.lista.get_item_metadata(b.lista.get_selected_items()[0])
	var previa: Dictionary = b.instanciar(id)
	assert(previa.hoja.name=="Luz del norte" and previa.pg==23 and previa.tipo=="PC")
	b.editar.pressed.emit()
	h.campos.name.text = "Descartado"
	var ruta: String = m.catalogo.actors[id].path
	var firma := FileAccess.get_md5(ruta)
	h.cargar_retrato(m.catalogo.actors.eirik.path)
	h.cerrar()
	assert(firma==FileAccess.get_md5(ruta))
	assert(b.instanciar(id).hoja.name=="Luz del norte")
	b.editar.pressed.emit()
	h.campos.name.text = "La guardiana"
	h.cambiar_retrato.pressed.emit()
	assert(h.tabs.current_tab==4 and h.recorte.visible)
	h.cargar_retrato(m.catalogo.actors.eirik.path)
	h.recorte.zoom.value = 1.6
	h.recorte.mover(h.recorte.fuente.get_size()*Vector2(0.48,0.31))
	var marco: Dictionary = h.recorte.marco.duplicate()
	if DisplayServer.get_name()!="headless":
		for j in 5: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/ui_retrato.png")
	h.campos.hp.value = 7
	h.tipo.select(1)
	h.aplicar()
	assert(b.visible and b.grupos.current_tab==2 and b.instanciar(id).tipo=="NPC")
	assert(previa.tipo=="PC" and previa.pg==23 and previa.hoja.name=="Luz del norte")
	assert(b.instanciar(id).hoja.name=="La guardiana" and b.instanciar(id).pg==7)
	assert(FileAccess.get_md5(ruta)!=firma and FileAccess.get_md5(ruta+".bak")==firma)
	assert(m.iconos[id].get_width()==m.iconos[id].get_height())
	b.duplicar.pressed.emit()
	h.tipo.select(0)
	h.cargar_retrato(m.catalogo.actors.eirik.path)
	h.aplicar()
	var copia: String = b.lista.get_item_metadata(b.lista.get_selected_items()[0])
	assert(copia!=id and b.instanciar(copia).hoja.items[0][0]=="Corona")
	assert(b.instanciar(copia).tipo=="PC" and b.instanciar(id).tipo=="NPC")
	b.quitar.pressed.emit()
	assert(b.ocultos.has(copia) and JSON.stringify(m.datos)==antes)
	b.hide()
	m.queue_free()
	await process_frame
	m = mesa()
	await process_frame
	b = m.biblioteca
	b.abrir()
	b.cambiar("actors")
	assert(b.ocultos.has(copia) and b.instanciar(id).hoja.name=="La guardiana")
	for k in marco: assert(is_equal_approx(marco[k],b.plantillas[id].encuadre[k]))
	b.retirados.button_pressed = true
	b.refrescar(copia)
	b.quitar.pressed.emit()
	b.retirados.button_pressed = false
	assert(not b.ocultos.has(copia) and b.lista.item_count==total+2)
	assert(m.escena.fichas.is_empty())
	b.refrescar("eirik")
	b.editar.pressed.emit()
	h = m.hoja
	h.tipo.select(1)
	h.aplicar()
	assert(b.visible and b.instanciar("eirik").tipo=="NPC")
	if DisplayServer.get_name()!="headless":
		for j in 5: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/ui_personajes.png")
	print("PERSONAJES OK")
	quit()

func _finalize() -> void:
	preload("res://tests/limpieza_temporal.gd").limpiar(directorio_temporal)
