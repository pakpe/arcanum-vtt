extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	var m = load("res://mesa.tscn").instantiate()
	var args = OS.get_cmdline_user_args()
	if not args.is_empty():
		assert(args[0].ends_with("/prueba-panoramas"))
		m.biblioteca.base = args[0]
	root.add_child(m)
	for i in 5: await process_frame
	var b = m.biblioteca
	assert(m.abrir("bf78a34e8994df52"))
	var poblado = m.datos.mapa
	var visibles := 0
	var antiguas := 0
	for id in m.catalogo.maps:
		if id=="pueblo_cenital": continue
		if not b.pertenece("maps",id): continue
		if m.catalogo.maps[id].has("panoramica"): antiguas += 1
		assert(m.abrir(id))
		var tam = m.mapa.get_size()
		assert(tam.x*9==tam.y*16,id)
		var icono = m.iconos[id].get_size()
		assert(icono.x*9==icono.y*16,id)
		assert(is_equal_approx(m.dimensiones().aspect(),16.0/9))
		assert(m.proyeccion.vista(Vector2(1920,1080)).size.is_equal_approx(Vector2(1920,1080)))
		visibles += 1
	assert(visibles==18,str(visibles))
	if args.size()>1: assert(antiguas==18,str(antiguas))
	m.cambiar_tab("maps")
	assert(m.ui.filas.get_child_count()==19)
	var n = load("res://niebla.gd").new()
	n.cargar(Vector2(1920,1920),"")
	n.cubrir(false)
	var e = {"fichas":[],"rejilla":true,"niebla":n.estado,"cofres":[{"x":.25,"y":.5,"items":[],"oro":0,"nombre":"Oro"}]}
	e.luz = load("res://iluminacion.gd").inicial()
	e.luz.muros.append([0,.1,1,.8])
	e.luz.puertas = [{"tramo":[.1,.1,.2,.2],"abierta":false,"bloqueada":false}]
	e.areas = [{"forma":"Cuadrado","efecto_visual":"Fuego","puntos":[[0,0],[.5,0],[.5,.5],[0,.5]]}]
	e.fichas.append(b.instanciar("eirik"))
	e.fichas[0].x = .25
	e.fichas[0].y = .5
	var partida = {"version":1,"mapa":poblado,"escenas":{poblado:e}}
	m.restaurar(partida)
	var tam = m.mapa.get_size()
	var margen = ((tam-Vector2(1920,1920))*.5).floor()
	assert(m.posicion(e.fichas[0]).is_equal_approx(margen+Vector2(480,960)))
	assert(e.cofres[0].x==e.fichas[0].x)
	assert(is_equal_approx(e.luz.muros[0][0]*tam.x,margen.x))
	assert(is_equal_approx(e.luz.puertas[0].tramo[2]*tam.x,margen.x+384))
	assert(is_equal_approx(e.areas[0].puntos[0][0]*tam.x,margen.x))
	assert(m.niebla.oculta(Vector2(40,960)) and not m.niebla.oculta(tam*.5))
	assert(m.archivos.valida(m.datos))
	var x = e.fichas[0].x
	m.abrir(poblado)
	assert(e.fichas[0].x==x)
	print("PANORAMAS OK · ",visibles," mapas, ",antiguas," versiones anteriores")
	quit()
