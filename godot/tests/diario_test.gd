extends SceneTree

const Diario = preload("res://diario.gd")
var dir := "res://.godot/diario_%d" % Time.get_ticks_usec()
var m

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	m.biblioteca.base = dir
	root.add_child(m)
	for i in 5: await process_frame
	assert(not m.datos.has("diario"))
	assert(m.archivos.valida(m.datos))
	m.diario.abrir()
	assert(not m.datos.has("diario"))
	var d = m.diario
	d.dia.value = 29
	d.mes.value = 2
	d.anio.value = 2023
	d.fijar_fecha()
	assert(not m.datos.has("diario"))
	d.anio.value = 2024
	d.fijar_fecha()
	assert(m.datos.diario.fecha == {"dia":29,"mes":2,"anio":2024})
	d.titulo.text = "La torre"
	d.resumen.text = "Se abrió la puerta."
	d.guardar_sesion()
	d.avanzar()
	assert(m.datos.diario.fecha == {"dia":1,"mes":3,"anio":2024})
	d.nueva()
	d.titulo.text = "El regreso"
	d.resumen.text = "Volvimos al pueblo."
	d.guardar_sesion()
	assert(m.datos.diario.sesiones.size()==2 and d.ultimo.text.contains("El regreso"))
	d.elegir(0)
	d.resumen.text = "Se abrió la puerta antigua."
	d.guardar_sesion()
	assert(m.datos.diario.sesiones[0].resumen == "Se abrió la puerta antigua.")
	assert(not m.datos.diario.has("misiones") and m.archivos.valida(m.datos))
	var mis = d.misiones
	mis.nombre.text = "Recuperar la reliquia"
	mis.descripcion.text = "Un secreto del máster."
	mis.guardar_mision()
	mis.texto_objetivo.text = "Encontrar el templo"
	mis.guardar_objetivo()
	mis.nuevo_objetivo()
	mis.texto_objetivo.text = "Abrir el portal"
	mis.estado_objetivo.select(1)
	mis.guardar_objetivo()
	mis.nuevo_objetivo()
	mis.texto_objetivo.text = "Proteger la llave"
	mis.estado_objetivo.select(2)
	mis.guardar_objetivo()
	mis.nueva()
	mis.nombre.text = "Ayudar al herrero"
	mis.tipo.select(1)
	mis.estado.select(2)
	mis.guardar_mision()
	assert(m.datos.diario.misiones.size()==2)
	assert(m.datos.diario.misiones[0].objetivos[0].estado=="activa")
	assert(m.datos.diario.misiones[0].objetivos[1].estado=="completada")
	assert(m.datos.diario.misiones[0].objetivos[2].estado=="fallida")
	assert(m.datos.diario.misiones[1].tipo=="secundaria" and m.datos.diario.misiones[1].estado=="fallida")
	mis.elegir(0)
	mis.elegir_objetivo(0)
	mis.estado_objetivo.select(1)
	mis.guardar_objetivo()
	assert(m.datos.diario.misiones[0].objetivos[0].estado=="completada")
	var primer_mapa: String = m.datos.mapa
	var cambiado := false
	for id in m.catalogo.maps:
		if id != primer_mapa and m.catalogo.maps[id].get("historia","") == m.datos.historia:
			assert(m.abrir(id))
			assert(m.datos.diario.sesiones.size()==2)
			cambiado = true
			break
	assert(cambiado)
	assert(m.archivos.seleccionar(m.biblioteca.base,m.datos.historia))
	assert(m.archivos.guardar(1,m.datos))
	var guardada: Dictionary = m.archivos.cargar(1)
	assert(guardada.diario.fecha.dia == 1 and guardada.diario.fecha.mes == 3 and guardada.diario.fecha.anio == 2024)
	assert(guardada.diario.sesiones.size() == 2 and guardada.diario.sesiones[0].resumen == "Se abrió la puerta antigua.")
	assert(guardada.diario.misiones.size()==2 and guardada.diario.misiones[0].objetivos[2].estado=="fallida")
	var invalida := guardada.duplicate(true)
	invalida.diario.misiones[0].objetivos[0].estado = "desconocido"
	assert(not m.archivos.valida(invalida))
	invalida = guardada.duplicate(true)
	invalida.diario.fecha.dia = 32
	assert(not m.archivos.valida(invalida))
	invalida = guardada.duplicate(true)
	invalida.diario.sesiones[0].resumen = "x".repeat(Diario.MAX_RESUMEN+1)
	assert(not m.archivos.valida(invalida))
	assert(m.abrir(guardada.mapa,guardada))
	m.diario.abrir()
	assert(m.diario.ultimo.text.contains("El regreso"))
	m.diario.misiones.elegir(0)
	assert(m.diario.misiones.objetivos.item_count==3)
	m.diario.misiones.elegir_objetivo(1)
	m.diario.misiones.eliminar_objetivo()
	assert(m.datos.diario.misiones[0].objetivos.size()==2)
	m.diario.misiones.elegir(1)
	m.diario.misiones.eliminar_mision()
	assert(m.datos.diario.misiones.size()==1)
	m.diario.avanzar()
	assert(m.datos.diario.fecha.dia==2 and m.datos.diario.fecha.mes==3)
	m.diario.elegir(0)
	m.diario.eliminar()
	assert(m.datos.diario.sesiones.size()==1)
	print("DIARIO OK")
	quit()

func _finalize() -> void:
	preload("res://tests/limpieza_temporal.gd").limpiar(dir)
