extends SceneTree

var dir := "res://.godot/biblioteca_%d"%Time.get_ticks_usec()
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
	for i in 5: await process_frame
	var b = m.biblioteca
	assert(b.plantillas.size()==18 and b.incidencias==0)
	assert(m.catalogo.maps.size()==34 and m.catalogo.arte.size()==6)
	assert(m.catalogo.maps[m.datos.mapa].path.begins_with(dir))
	var ruta := dir+"/Prueba.png"
	var img := Image.create_empty(800,600,false,Image.FORMAT_RGB8)
	img.fill(Color.SEA_GREEN)
	assert(img.save_png(ruta)==OK)
	b.abrir()
	b.cambiar("maps")
	if DisplayServer.get_name()!="headless":
		b.seleccionar()
		await process_frame
		assert(b.selector.visible)
		b.selector.hide()
	b.importar([ruta])
	var id = b.lista.get_item_metadata(b.lista.get_selected_items()[0])
	assert(m.catalogo.maps[id].get("local",false))
	b.activar()
	assert(m.datos.mapa==id and m.mapa.get_size()==Vector2(800,600))
	b.abrir()
	b.cambiar("actors")
	for grupo in [1,2]:
		b.grupos.current_tab = grupo
		assert(b.lista.item_count>0)
		for indice in b.lista.item_count:
			assert(m.catalogo.actors[b.lista.get_item_metadata(indice)].type==("PC" if grupo==1 else "NPC"))
	b.grupos.current_tab = 0
	b.pj.button_pressed = true
	b.importar([ruta])
	var actor = b.lista.get_item_metadata(b.lista.get_selected_items()[0])
	assert(m.hoja.valida(m.hoja.bases[actor]) and m.catalogo.actors[actor].type=="PC")
	b.activar()
	var e := InputEventMouseButton.new()
	e.pressed = true
	e.position = m.tablero.size/2
	e.button_index = MOUSE_BUTTON_LEFT
	m.entrada(e)
	assert(m.escena.fichas[0].id==actor)
	b.abrir()
	b.refrescar(actor)
	b.archivar()
	assert(m.archivos.guardar(1,m.datos))
	b.cambiar("arte")
	var previas := int(b.lista.item_count)
	b.importar([ruta])
	assert(b.lista.item_count==previas+1)
	b.importar([ruta])
	assert(b.lista.item_count==previas+1)
	var wav := AudioStreamWAV.new()
	wav.data = PackedByteArray([128,128,128,128])
	assert(wav.save_to_wav(dir+"/silencio.wav")==OK)
	b.cambiar("audio")
	b.importar([dir+"/silencio.wav"])
	assert(b.lista.item_count==1)
	b.activar()
	assert(b.sonido.stream!=null)
	b.hide()
	m.queue_free()
	await process_frame
	m = mesa()
	for j in 5: await process_frame
	b = m.biblioteca
	m.restaurar(m.archivos.cargar(1))
	assert(m.datos.mapa==id and m.escena.fichas[0].id==actor and b.ocultos.has(actor))
	b.abrir()
	b.cambiar("actors")
	b.retirados.button_pressed = true
	b.refrescar(actor)
	b.archivar()
	assert(not b.ocultos.has(actor))
	b.retirados.button_pressed = false
	b.refrescar("eirik")
	b.activar()
	e.position = m.tablero.size/2+Vector2(120,0)
	m.entrada(e)
	assert(m.elegido==1 and m.escena.fichas[1].id=="eirik")
	var f = m.escena.fichas[m.elegido]
	f.pg = 2
	f.recursos.maximos[1] = 3
	f.personalizado = {"bono":4,"dano":"1d6+2","tipo":10}
	m.hoja.abrir()
	m.hoja.campos.name.text = "Guardián"
	m.hoja.objeto("Medalla de plata",2)
	m.hoja.guardar_plantilla()
	assert(b.plantillas.size()==19)
	var copia = b.instanciar(b.plantillas.keys().back())
	assert(copia.pg==12 and copia.hoja.name=="Guardián" and copia.hoja.items.back()[1]==2)
	assert(copia.recursos.actual[1]==3 and copia.personalizado.bono==4)
	copia.hoja.items.clear()
	assert(not f.hoja.items.is_empty())
	var paquete := preload("res://paquete.gd")
	var viejo = preload("res://partidas.gd").new(m.catalogo,dir+"/vieja_")
	assert(viejo.guardar(2,m.datos))
	m.migrar_partidas(dir+"/vieja_")
	assert(m.archivos.cargar(2).escenas[id].fichas.size()==2)
	assert(m.archivos.guardar(1,m.datos))
	m.refrescar_slots()
	m.ui.abrir_extra("partida")
	for i in range(3,8):
		m.pedir_nombre("Duplicar")
		m.nombre_partida.text = "Capítulo %d"%i
		m.dialogo_nombre.hide()
		m.aplicar_nombre()
		assert(m.seleccionada()==i and m.archivos.cargar(i).nombre=="Capítulo %d"%i)
	m.pedir_nombre("Renombrar")
	m.nombre_partida.text = "Capítulo 3"
	m.validar_nombre(m.nombre_partida.text)
	assert(m.dialogo_nombre.get_ok_button().disabled)
	m.nombre_partida.text = "El último portal"
	m.dialogo_nombre.hide()
	m.aplicar_nombre()
	assert(m.archivos.cargar(7).nombre=="El último portal")
	m.restaurar(m.archivos.cargar(1),1)
	m.slots.select(m.slots.get_item_index(7))
	m.escena.fichas[1].pg = 3
	m.guardar()
	assert(m.archivos.cargar(7).escenas[id].fichas[1].pg==2)
	assert(m.archivos.cargar(1).escenas[id].fichas[1].pg==3)
	m.escena.fichas[1].pg = 2
	m.guardar()
	m.slots.select(m.slots.get_item_index(2))
	m.pedir_eliminar()
	assert(m.confirmar.visible and not m.archivos.cargar(2).is_empty())
	m.confirmar.hide()
	m.confirmar.confirmed.emit()
	m.migrar_partidas(dir+"/vieja_")
	assert(m.archivos.cargar(2).is_empty() and m.archivos.listar().size()==6)
	m.papelera.button_pressed = true
	assert(m.eliminadas.item_count==1 and not m.recuperar_partida.disabled)
	m.recuperar_partida.pressed.emit()
	assert(m.eliminadas.item_count==0 and m.archivos.cargar(2).nombre=="Partida 2")
	m.eliminar_partida(2)
	m.eliminar_partida(7)
	assert(m.eliminadas.item_count==2)
	m.escribir(7,"El último portal")
	m.recuperar_partida.pressed.emit()
	assert(m.archivos.cargar(2).nombre=="El último portal (2)" and m.archivos.cargar(7).nombre=="El último portal")
	assert(FileAccess.file_exists(m.archivos.ruta(2)+".bak"))
	m.eliminar_partida(2)
	var archivo_borrado: String = m.eliminadas.get_selected_metadata().path
	m.borrar_definitivo.pressed.emit()
	assert(m.confirmar.visible and FileAccess.file_exists(archivo_borrado))
	m.confirmar.hide()
	m.confirmar.confirmed.emit()
	assert(not FileAccess.file_exists(archivo_borrado) and not FileAccess.file_exists(archivo_borrado+".bak"))
	assert(m.eliminadas.item_count==1 and not m.archivos.destruir(m.archivos.ruta(7)))
	m.seleccionar_campana()
	assert(m.slots.item_count==6)
	m.diario.abrir()
	m.diario.dia.value = 29
	m.diario.mes.value = 2
	m.diario.anio.value = 2024
	m.diario.fijar_fecha()
	m.diario.titulo.text = "La torre"
	m.diario.resumen.text = "Hallamos una entrada secreta."
	m.diario.guardar_sesion()
	var misiones = m.diario.misiones
	misiones.nombre.text = "El santuario"
	misiones.tipo.select(1)
	misiones.guardar_mision()
	for i in 3:
		misiones.nuevo_objetivo()
		misiones.texto_objetivo.text = "Objetivo %d" % i
		misiones.estado_objetivo.select(i)
		misiones.guardar_objetivo()
	var registro = m.diario.registro
	registro.nombre.text = "Aldara"
	registro.publico.text = "Guardiana"
	registro.privado.text = "Secreto del máster"
	registro.compartible.button_pressed = true
	registro.guardar()
	var aldara: String = registro.seleccionado
	registro.nuevo()
	registro.nombre.text = "Hermandad"
	registro.tipo.select(2)
	registro.compartible.button_pressed = true
	registro.guardar()
	registro.refrescar(aldara)
	registro.texto_publico.text = "Aliada"
	registro.texto_privado.text = "Espía"
	registro.compartir_relacion.button_pressed = true
	registro.guardar_relacion()
	assert(m.archivos.guardar(1,m.datos))
	b.abrir()
	assert(paquete.exportar(dir,b.historia,dir+"/completo.zip",true))
	assert(paquete.exportar(dir,b.historia,dir+"/viaje.zip"))
	var otra := paquete.importar(dir,dir+"/viaje.zip")
	assert(otra=="La voz de Aureon (2)")
	b.cargar_historia(otra)
	b.elegir_historia(otra)
	assert(b.plantillas.size()==38)
	assert(m.eliminadas.item_count==0 and m.borrar_definitivo.disabled)
	assert(m.archivos.cargar(1).is_empty() and m.archivos.cargar(2).is_empty())
	assert(not m.archivos.guardar(1,m.datos))
	b.dialogo_zip.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	b.procesar_zip(dir+"/completo.zip")
	var completa := "La voz de Aureon (3)"
	assert(b.previa.visible and b.historia==otra and b.destino_zip.text==completa)
	assert(b.previa.size.y<=540)
	assert(not DirAccess.dir_exists_absolute(dir+"/"+completa))
	assert(b.paquete_pendiente.contenido.Partidas.size()>0)
	b.destino_zip.text = otra
	b.validar_destino()
	assert(b.previa.get_ok_button().disabled)
	b.previa.get_cancel_button().pressed.emit()
	assert(not DirAccess.dir_exists_absolute(dir+"/"+completa) and b.paquete_pendiente.is_empty())
	b.procesar_zip(dir+"/completo.zip")
	b.previa.get_ok_button().pressed.emit()
	assert(b.historia==completa)
	b.elegir_historia(otra)
	m.ui.abrir_extra("partida")
	m.campanas.item_selected.emit(b.buscar_historia(completa))
	assert(m.ui.partida.visible and b.historia==completa)
	var guardada: Dictionary = m.archivos.cargar(1)
	assert(guardada.diario.fecha.dia==29 and guardada.diario.fecha.mes==2 and guardada.diario.fecha.anio==2024)
	assert(guardada.diario.sesiones.size()==1 and guardada.diario.sesiones[0].resumen=="Hallamos una entrada secreta.")
	assert(guardada.diario.misiones.size()==1 and guardada.diario.misiones[0].tipo=="secundaria")
	assert(guardada.diario.misiones[0].objetivos.size()==3)
	assert(guardada.diario.misiones[0].objetivos[0].estado=="activa")
	assert(guardada.diario.misiones[0].objetivos[1].estado=="completada")
	assert(guardada.diario.misiones[0].objetivos[2].estado=="fallida")
	assert(guardada.diario.registro.entidades.size()==2 and guardada.diario.registro.relaciones.size()==1)
	assert(guardada.diario.registro.entidades[0].privado=="Secreto del máster")
	assert(guardada.diario.registro.relaciones[0].privado=="Espía")
	assert(guardada.diario.registro.relaciones[0].origen==guardada.diario.registro.entidades[0].id)
	assert(guardada.diario.registro.relaciones[0].destino==guardada.diario.registro.entidades[1].id)
	assert(guardada.historia==completa and guardada.mapa!=id and m.archivos.cargar(7).mapa==guardada.mapa)
	assert(m.archivos.cargar(7).nombre=="El último portal" and m.archivos.cargar(2).is_empty())
	m.restaurar(guardada)
	assert(m.escena.fichas.size()==2 and m.escena.fichas[1].pg==2)
	for ficha in m.escena.fichas: assert(b.pertenece("actors",ficha.id))
	assert(m.archivos.guardar(1,m.datos))
	b.elegir_historia(otra)
	var plantilla := ""
	for clave in b.plantillas:
		if b.pertenece("actors",clave) and b.plantillas[clave].hoja.name=="Guardián": plantilla = clave
	assert(plantilla!="" and b.instanciar(plantilla).hoja.items.back()[1]==2)
	b.cambiar("actors")
	b.refrescar(plantilla)
	if DisplayServer.get_name()!="headless":
		for j in 8: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/ui_biblioteca.png")
		b.cambiar("arte")
		b.activar()
		assert(m.ventana!=null and b.ilustracion!=null)
		b.limpiar_arte()
		m.alternar_visor()
	print("BIBLIOTECA OK")
	quit()

func _finalize() -> void:
	preload("res://tests/limpieza_temporal.gd").limpiar(directorio_temporal)
