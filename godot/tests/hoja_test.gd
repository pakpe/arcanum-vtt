extends SceneTree

var errores := 0

func _initialize() -> void:
	call_deferred("probar")

func verificar(ok: bool,t: String) -> void:
	if not ok:
		push_error(t)
		errores += 1

func probar() -> void:
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 4: await process_frame
	var h = m.hoja
	for id in m.catalogo.actors: verificar(h.valida(h.bases[id]),id)
	var casos := {"brok":{"con":-1,"sab":-1},"skritch_juntahuesos":{"fue":108},"velkarith":{"sab":1618},"xar___vekh":{"fue":1014}}
	var originales = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fichas_originales.json"))
	for id in casos:
		var fuente = originales[id]
		var base = h.bases[id]
		var atributos := {"fue":"strength","dex":"dexterity","con":"constitution","int":"intelligence","sab":"wisdom","car":"charisma"}
		verificar(base.hp==fuente.hit_points and fuente.max_hit_points==10 and base.ac==fuente.armor_class,id+" PG y CA")
		for k in atributos:
			var original = fuente.attributes[atributos[k]]
			if casos[id].has(k):
				verificar(original==casos[id][k] and base[k]==10 and (h.ATR[k]+" en legacy: "+str(original)) in base.notas,id+" nota "+k)
			else: verificar(base[k]==original,id+" "+k)
		m.escena.fichas.append(m.biblioteca.instanciar(id))
		m.elegido = 0
		h.abrir()
		if id=="brok" and "--captura" in OS.get_cmdline_user_args():
			for i in 4: await process_frame
			await RenderingServer.frame_post_draw
			h.get_texture().get_image().save_png("res://.godot/revision_brok.png")
		for k in casos[id]:
			verificar((h.ATR[k]+" "+str(casos[id][k])) in h.revision.text,id+" aviso "+k)
			h.campos[k].value = 12
		verificar(not h.revision.visible and h.notas.text==base.notas,id+" edición conserva notas")
		h.cerrar()
		m.escena.fichas.clear()
		m.elegido = -1
	m.archivos.base = "res://.godot/test_hojas_%d_"%Time.get_ticks_usec()
	m.seleccionar(m.catalogo.actors.keys().find("eirik"))
	var e := InputEventMouseButton.new()
	e.pressed = true
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = m.tablero.size/2
	m.entrada(e)
	m.duplicar()
	e.position = m.centro(m.escena.fichas[0])
	e.double_click = true
	m.entrada(e)
	verificar(h.visible and m.elegido==0 and not m.arrastre,"doble clic")
	verificar(not h.revision.visible,"sin aviso en Eirik")
	verificar(h.competencias.Atletismo.button_pressed and h.objetos.get_child_count()>0,"competencias y equipo de Eirik")
	if "--captura" in OS.get_cmdline_user_args():
		for i in 4:
			h.tabs.current_tab = i
			await create_timer(0.3).timeout
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://.godot/ui_hoja%d.png"%i)
	h.campos.name.text = "Prueba"
	h.cerrar()
	m.entrada(e)
	verificar(h.campos.name.text=="Eirik","cancelar")
	h.campos.name.text = "Eirik II"
	h.campos.ac.value = 19
	h.campos.pg.value = 8
	h.competencias.Arcanos.button_pressed = true
	h.tabs.current_tab = 2
	h.objetos.get_parent().get_child(1).get_child(1).pressed.emit()
	await process_frame
	var fila = h.objetos.get_child(-1)
	fila.get_child(0).text = "Llave"
	fila.get_child(1).value = 2
	await process_frame
	h.poderes["Bola de fuego"].button_pressed = false
	h.aplicar()
	verificar(not h.visible and m.combate.ca(0)==19 and m.combate.ca(1)==16,"CA individual")
	verificar(m.archivos.guardar(1,m.datos),"guardar")
	m.restaurar(m.archivos.cargar(1))
	var f = m.escena.fichas[0]
	verificar(f.pg==8 and f.hoja.name=="Eirik II" and f.hoja.items.back()[1]==2 and "Arcanos" in f.hoja.competencias,"restaurar")
	m.elegido = 0
	m.magia.abrir()
	verificar(m.magia.poder.is_item_disabled(0),"repertorio")
	m.magia.emisor.select(1)
	m.magia.repertorio()
	verificar(not m.magia.poder.is_item_disabled(0),"otro lanzador")
	f.hoja.items = [[1,-1]]
	verificar(not m.archivos.valida(m.datos),"validación")
	print("HOJAS OK" if not errores else "Fallos %d"%errores)
	quit(errores)
