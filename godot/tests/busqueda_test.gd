extends SceneTree

const Paquete = preload("res://paquete.gd")
var dir := "res://.godot/busqueda_%d"%Time.get_ticks_usec()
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
	var b = m.biblioteca
	b.abrir()
	b.nueva.text = "Costa"
	b.crear_historia()
	b.cambiar("maps")
	var ruta := dir+"/Río.png"
	var img := Image.create_empty(640,320,false,Image.FORMAT_RGB8)
	img.fill(Color.RED)
	assert(img.save_png(ruta)==OK and img.save_jpg(dir+"/Puerto.jpg")==OK)
	b.importar([ruta,dir+"/Puerto.jpg"])
	assert(b.lista.item_count==2)
	b.busqueda.text = "RIO"
	b.busqueda.text_changed.emit("RIO")
	assert(b.lista.item_count==1 and b.lista.get_item_icon(0).get_width()==240)
	var id: String = b.lista.get_item_metadata(0)
	var item: Dictionary = m.catalogo.maps[id]
	b.boton_tags.pressed.emit()
	b.campo_tags.text = " Bosque, CAPÍTULO 2, bosque, , "
	b.editar_tags.get_ok_button().pressed.emit()
	assert(b.etiquetas_de(item)==["Bosque","CAPÍTULO 2"])
	b.filtro_tags.text = "capitulo 2, BOSQ"
	b.formato.select(1)
	b.formato.item_selected.emit(1)
	assert(b.lista.item_count==1)
	b.formato.select(2)
	b.formato.item_selected.emit(2)
	assert(b.lista.item_count==0 and b.usar.disabled and b.boton_tags.disabled)
	b.limpiar_filtros()
	b.filtro_tags.text = "bosque, desierto"
	b.filtrar()
	assert(b.lista.item_count==0)
	b.filtro_tags.text = "bosque"
	b.filtrar()
	assert(b.lista.item_count==1)
	b.cambiar("actors")
	b.pj.button_pressed = true
	b.importar([ruta])
	b.grupos.current_tab = 2
	assert(b.lista.item_count==0)
	b.grupos.current_tab = 1
	assert(b.lista.item_count==1 and b.rotulo_tags.text=="Sin etiquetas")
	b.size = Vector2i(940,660)
	for i in 6: await process_frame
	print("Ventana ",b.size," · lista ",b.lista.size)
	assert(b.lista.size.y>60)
	b.hide()
	var cache := dir+"/Costa/.miniaturas/"+str(item.uid)+".bin"
	assert(FileAccess.file_exists(cache))
	m.queue_free()
	await process_frame
	m = mesa()
	b = m.biblioteca
	b.elegir_historia("Costa")
	assert(b.miniaturas.aciertos>=61 and b.etiquetas_de(m.catalogo.maps[id])==["Bosque","CAPÍTULO 2"])
	var aciertos: int = b.miniaturas.aciertos
	img.fill(Color.BLUE)
	assert(img.save_png(item.path)==OK)
	assert(b.registrar("maps",item.path)==id and b.miniaturas.aciertos==aciertos)
	assert(m.iconos[id].get_image().get_pixel(0,0).b>0.9)
	var f := FileAccess.open(cache,FileAccess.WRITE)
	f.store_string("incompleta")
	f.close()
	assert(b.registrar("maps",item.path)==id and b.miniaturas.aciertos==aciertos)
	assert(b.registrar("maps",item.path)==id and b.miniaturas.aciertos==aciertos+1)
	var zip := dir+"/viaje.zip"
	assert(Paquete.exportar(dir,"Costa",zip))
	var z := ZIPReader.new()
	assert(z.open(zip)==OK)
	for archivo in z.get_files(): assert(".miniaturas" not in archivo)
	z.close()
	var copia := Paquete.importar(dir,zip)
	assert(copia=="Costa (2)")
	b.cargar_historia(copia)
	b.elegir_historia(copia)
	b.cambiar("maps")
	b.filtro_tags.text = "bosque"
	b.filtrar()
	assert(b.lista.item_count==1 and b.lista.get_item_metadata(0)!=id)
	b.abrir_etiquetas()
	b.campo_tags.text = ""
	b.editar_tags.get_ok_button().pressed.emit()
	assert(b.lista.item_count==0)
	b.elegir_historia("Costa")
	assert(b.etiquetas_de(item).size()==2)
	b.hide()
	m.cambiar_tab("maps")
	assert(m.abrir(id,{"version":1,"escenas":{}}))
	m.escena.cronica = "Conservar"
	m.poblar()
	for fila in m.ui.filas.get_children():
		if fila.get_meta("id")==id:
			fila.get_child(0).get_child(-1).pressed.emit()
	assert(m.confirmar.visible and not b.ocultos.has(id))
	m.confirmar.get_ok_button().pressed.emit()
	assert(b.ocultos.has(id) and m.ui.filas.get_child_count()==1)
	assert(m.datos.mapa==id and m.escena.cronica=="Conservar" and FileAccess.file_exists(item.path))
	var otro = m.ui.filas.get_child(0).get_meta("id")
	b.quitar_mapa(otro)
	assert(not b.ocultos.has(otro))
	b.abrir()
	b.retirados.button_pressed = true
	assert(b.lista.item_count==1 and b.lista.get_item_metadata(0)==id)
	b.quitar.pressed.emit()
	assert(not b.ocultos.has(id) and m.ui.filas.get_child_count()==2)
	print("BUSQUEDA OK")
	quit()
func _finalize() -> void:
	preload("res://tests/limpieza_temporal.gd").limpiar(directorio_temporal)
