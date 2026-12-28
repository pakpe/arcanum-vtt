extends SceneTree

var directorio_temporal := ""

var m
func _initialize() -> void:
	call_deferred("probar")

func clic(p: Vector2,abajo: bool,ctrl := false) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = abajo
	e.ctrl_pressed = ctrl
	m.entrada(e)

func probar() -> void:
	m = load("res://mesa.tscn").instantiate()
	directorio_temporal = "res://.godot/viajes_%d"%Time.get_ticks_usec()
	m.biblioteca.base = directorio_temporal
	root.add_child(m)
	for i in 5: await process_frame
	assert(m.abrir("bf78a34e8994df52"))
	var v = m.viajes
	var origen = m.datos.mapa
	m.config.iman = false
	for i in 3:
		var f = m.biblioteca.instanciar(m.biblioteca.plantillas.keys()[i])
		f.tipo = "NPC" if i==1 else "PC"
		f.x = 0.2+0.2*i
		f.y = 0.4
		m.escena.fichas.append(f)
	m.actualizar()
	var id = m.permisos.agregar("Ana","jugador")
	assert(m.permisos.asignar(0,id,true))
	var control = m.escena.fichas[0].control.duplicate()
	m.escena.fichas[0].recursos.concentracion = {"nombre":"Bendición","objetivos":[2],"fin":10}
	m.escena.fichas[2].estado.origen = 0
	m.escena.fichas[0].hoja = m.hoja.bases[m.escena.fichas[0].id].duplicate(true)
	var hoja = m.escena.fichas[0].hoja.duplicate(true)
	m.ui.botones.grupo.pressed.emit()
	assert(v.visible and v.destinos.item_count>0)
	for i in v.destinos.item_count:
		if v.destinos.get_item_metadata(i)=="f95a185767d137b2": v.destinos.select(i)
	clic(m.origen+m.dimensiones()*Vector2(0.1,0.2),true)
	clic(m.origen+m.dimensiones()*Vector2(0.8,0.6),false)
	assert(v.indices==[0,1,2])
	clic(m.centro(m.escena.fichas[1]),true,true)
	assert(v.indices==[0,2])
	var p = m.centro(m.escena.fichas[0])
	clic(p,true)
	var mov := InputEventMouseMotion.new()
	mov.button_mask = MOUSE_BUTTON_MASK_LEFT
	mov.position = p+Vector2(24,15)
	m.entrada(mov)
	clic(mov.position,false)
	assert(m.escena.fichas[0].x>0.2 and is_equal_approx(m.escena.fichas[2].x-m.escena.fichas[0].x,0.4))
	v.revertir(false)
	assert(is_equal_approx(m.escena.fichas[0].x,0.2))
	v.revertir(true)
	v.copiar()
	v.pegar()
	clic(m.origen+m.dimensiones()*Vector2(0.5,0.7),true)
	assert(v.indices==[3,4] and not m.escena.fichas[3].has("control"))
	assert(m.escena.fichas[3].recursos.concentracion.objetivos==[4])
	var ficha_copiada: Dictionary = m.escena.fichas[3]
	v.revertir(false)
	assert(m.escena.fichas.size()==3 and v.indices.is_empty())
	v.revertir(true)
	assert(m.escena.fichas.size()==5 and is_same(m.escena.fichas[3],ficha_copiada))
	assert(m.escena.fichas[3].recursos.concentracion.objetivos==[4])
	var pg_copia = ficha_copiada.pg
	ficha_copiada.pg = 0
	v.revertir(false)
	assert(m.escena.fichas.size()==5 and m.aviso.text.contains("cambiaron"))
	ficha_copiada.pg = pg_copia
	v.indices = [3,4]
	v.actualizar()
	v.duplicar()
	assert(m.escena.fichas.size()==7)
	v.revertir(false)
	assert(m.escena.fichas.size()==5)
	v.revertir(true)
	assert(m.escena.fichas.size()==7)
	v.revertir(false)
	assert(m.escena.fichas.size()==5)
	m.combate.iniciar()
	v.indices = [0,2]
	v.actualizar()
	var destino = v.destinos.get_selected_metadata()
	v.tipo.elegir(2)
	v.crear.pressed.emit()
	clic(m.origen+m.dimensiones()*Vector2(0.3,0.3),true)
	assert(v.conexiones().size()==1)
	v.rutas.get_child(1).get_child(0).pressed.emit()
	assert(m.datos.mapa==destino and m.escena.fichas.size()==2)
	assert(m.datos.escenas[origen].fichas.size()==3)
	assert(m.escena.fichas[0].control==control and m.escena.fichas[0].hoja==hoja)
	assert(m.escena.fichas[0].recursos.concentracion.objetivos==[1] and m.escena.fichas[1].estado.origen==0)
	assert(m.archivos.valida(m.datos))
	v.reubicar(v.conexiones()[0])
	v.colocar(Vector2(0.25,0.4))
	assert(m.archivos.seleccionar(m.biblioteca.base,m.datos.historia))
	assert(m.archivos.guardar(1,m.datos))
	var d = m.archivos.cargar(1)
	assert(d.mapa==destino and d.escenas[origen].pasos[0].destino==destino)
	assert(m.abrir(destino,d))
	v.abrir()
	v.seleccionar("PC")
	v.rutas.get_child(1).get_child(0).pressed.emit()
	assert(m.datos.mapa==origen and m.escena.fichas.size()==5)
	assert(m.escena.fichas[3].control==control and m.escena.fichas[4].estado.origen==3)
	assert(m.archivos.valida(m.datos))
	v.viajar(destino,[0.25,0.4])
	assert(m.escena.fichas.size()==2)
	for j in v.destinos.item_count:
		if v.destinos.get_item_metadata(j)==origen: v.destinos.select(j)
	v.ir.pressed.emit()
	assert(m.datos.mapa==origen and m.archivos.valida(m.datos))
	m.escena.pasos[0].a = [2,0]
	assert(not m.archivos.valida(m.datos))
	print("VIAJES OK")
	quit()

func _finalize() -> void:
	if not directorio_temporal.is_empty():
		preload("res://tests/limpieza_temporal.gd").limpiar(directorio_temporal)
