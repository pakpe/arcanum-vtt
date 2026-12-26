extends SceneTree

var dir := "res://.godot/registro_%d" % Time.get_ticks_usec()
var m

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	m.biblioteca.base = dir
	root.add_child(m)
	for i in 5: await process_frame
	assert(m.archivos.valida(m.datos))
	m.diario.abrir()
	assert(not m.datos.has("diario"))
	var r = m.diario.registro
	r.nombre.text = "Aldara"
	r.publico.text = "Guardián del puerto."
	r.privado.text = "SECRETO: es la traidora."
	r.compartible.button_pressed = true
	r.guardar()
	var aldara: String = r.seleccionado
	r.nuevo()
	r.nombre.text = "Hermandad"
	r.tipo.select(2)
	r.publico.text = "Gremio de navegantes."
	r.compartible.button_pressed = true
	r.guardar()
	var gremio: String = r.seleccionado
	r.nuevo()
	r.nombre.text = "Identidad oculta"
	r.tipo.select(1)
	r.publico.text = "No revelar."
	r.guardar()
	var oculto: String = r.seleccionado
	assert(m.datos.diario.registro.entidades.size()==3 and m.archivos.valida(m.datos))
	r.refrescar(aldara)
	for i in r.destino.item_count:
		if r.destino.get_item_metadata(i)==gremio: r.destino.select(i)
	r.texto_publico.text = "Aliada"
	r.texto_privado.text = "SECRETO: espía"
	r.compartir_relacion.button_pressed = true
	r.guardar_relacion()
	r.nueva_relacion()
	for i in r.destino.item_count:
		if r.destino.get_item_metadata(i)==oculto: r.destino.select(i)
	r.texto_publico.text = "Hermano"
	r.compartir_relacion.button_pressed = true
	r.guardar_relacion()
	r.nueva_relacion()
	for i in r.destino.item_count:
		if r.destino.get_item_metadata(i)==gremio: r.destino.select(i)
	r.texto_publico.text = "Relación oculta"
	r.texto_privado.text = "SECRETO: pacto"
	r.guardar_relacion()
	var texto: String = r.texto_para_publicar()
	assert(texto.contains("Aldara") and texto.contains("Hermandad") and texto.contains("Aliada"))
	assert(not texto.contains("SECRETO") and not texto.contains("Identidad oculta") and not texto.contains("Hermano"))
	assert(not texto.contains("Relación oculta"))
	assert(m.cronicas.publico=="")
	m.ventana = Window.new()
	m.pantalla = Control.new()
	var jugador = m.permisos.agregar("Ana","jugador")
	r.publicar()
	assert(m.cronicas.publico==texto)
	var vista: Dictionary = m.permisos.vista(jugador)
	assert(vista.modo=="publicación" and vista.texto==texto)
	assert(not JSON.stringify(vista).contains("SECRETO") and not JSON.stringify(vista).contains("Identidad oculta"))
	r.privado.text = "SECRETO NUEVO"
	r.guardar()
	assert(m.cronicas.publico==texto)
	r.retirar()
	assert(m.cronicas.publico=="")
	assert(m.archivos.seleccionar(m.biblioteca.base,m.datos.historia))
	assert(m.archivos.guardar(1,m.datos))
	var guardada: Dictionary = m.archivos.cargar(1)
	assert(guardada.diario.registro.entidades.size()==3 and guardada.diario.registro.relaciones.size()==3)
	var invalida := guardada.duplicate(true)
	invalida.diario.registro.relaciones[0].destino = "inexistente"
	assert(not m.archivos.valida(invalida))
	invalida = guardada.duplicate(true)
	invalida.diario.registro.entidades[1].id = invalida.diario.registro.entidades[0].id
	assert(not m.archivos.valida(invalida))
	assert(m.abrir(guardada.mapa,guardada))
	m.diario.abrir()
	r.refrescar(gremio)
	assert(r.entrantes.item_count==2)
	r.ir_origen(0)
	assert(r.seleccionado==aldara)
	r.refrescar(gremio)
	r.nombre.text = "Gremio del mar"
	r.guardar()
	r.refrescar(aldara)
	assert(r.texto_para_publicar().contains("Gremio del mar"))
	r.refrescar(gremio)
	r.eliminar()
	assert(m.datos.diario.registro.relaciones.size()==1)
	assert(m.archivos.valida(m.datos))
	m.ventana.free()
	m.pantalla.free()
	print("REGISTRO OK")
	quit()

func _finalize() -> void:
	preload("res://tests/limpieza_temporal.gd").limpiar(dir)
