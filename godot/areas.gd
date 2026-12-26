extends RefCounted

const FORMAS := ["Mano alzada","Círculo","Cuadrado"]
var m
var herramienta := preload("res://botones_opcion.gd").new()
var lista := preload("res://botones_opcion.gd").new()
var titulo: Label
var puntos := PackedVector2Array()
var inicio := Vector2.ZERO
var dibujando := false
var pincel := "Fuego"

func construir(mesa,panel: Control) -> void:
	m = mesa
	m.ui.etiqueta(panel,"Herramienta",14,m.ORO)
	herramienta.opciones(["Seleccionar"]+FORMAS)
	panel.add_child(herramienta)
	herramienta.item_selected.connect(cambiar)

func construir_lista(panel: Control) -> void:
	titulo = m.ui.etiqueta(panel,"Áreas del mapa",14,m.ORO)
	panel.add_child(lista)
	lista.item_selected.connect(func(i): m.efectos.seleccionar("areas",datos()[i]))

func datos() -> Array:
	return m.escena.get("areas",[])

func cancelar() -> void:
	dibujando = false
	puntos.clear()
	herramienta.select(0)

func cambiar(i: int) -> void:
	m.efectos.seleccionar("",{})
	herramienta.select(i)
	m.efectos.refrescar()

func refrescar() -> void:
	var nombres := []
	var elegido := -1
	for i in datos().size():
		var a: Dictionary = datos()[i]
		nombres.append("%d · %s"%[i+1,a.efecto_visual])
		if is_same(m.efectos.objetivo,a): elegido = i
	titulo.visible = not nombres.is_empty()
	lista.opciones(nombres)
	for i in nombres.size():
		lista.get_child(i).tooltip_text = datos()[i].forma+" · "+nombres[i]
	lista.select(elegido)

func retirar(obj: Dictionary) -> void:
	var paso: Dictionary = m.edicion.preparar("areas",obj)
	for i in datos().size():
		if is_same(obj,datos()[i]):
			datos().remove_at(i)
			break
	m.edicion.registrar(paso)
	m.efectos.seleccionar("",{})
	m.marcar()

static func poligono(a: Dictionary) -> PackedVector2Array:
	var resultado := PackedVector2Array()
	for par in a.puntos: resultado.append(Vector2(par[0],par[1]))
	return resultado

static func valida(e: Dictionary) -> bool:
	var areas = e.get("areas",[])
	if not areas is Array or areas.size()>40: return false
	for a in areas:
		if not a is Dictionary or a.get("forma") not in FORMAS or not a.has("efecto_visual"): return false
		if not load("res://efectos.gd").valido(a): return false
		if not a.get("puntos") is Array or a.puntos.size()<3 or a.puntos.size()>256: return false
		for par in a.puntos:
			if not par is Array or par.size()!=2: return false
			for v in par:
				if not (v is int or v is float) or not is_finite(v) or v<0 or v>1: return false
		if Geometry2D.triangulate_polygon(poligono(a)).is_empty(): return false
	return true

func buscar(pos: Vector2) -> Dictionary:
	if not m.capas.activa("Áreas"): return {}
	var uv: Vector2 = (pos-m.origen)/m.dimensiones()
	for i in range(datos().size()-1,-1,-1):
		if Geometry2D.is_point_in_polygon(uv,poligono(datos()[i])): return datos()[i]
	return {}

func trazar(uv: Vector2) -> void:
	var tam: Vector2 = m.mapa.get_size()
	var delta := (uv-inicio)*tam
	match herramienta.selected:
		1:
			if puntos.is_empty() or ((uv-puntos[-1])*m.dimensiones()).length()>=4:
				if puntos.size()>=256:
					var reducidos := PackedVector2Array()
					for i in range(0,256,2): reducidos.append(puntos[i])
					puntos = reducidos
				puntos.append(uv)
		2:
			var margen := inicio.min(Vector2.ONE-inicio)*tam
			var radio := minf(delta.length(),minf(margen.x,margen.y))
			puntos.clear()
			for j in 64: puntos.append((inicio+Vector2.from_angle(TAU*j/64.)*radio/tam).clamp(Vector2.ZERO,Vector2.ONE))
		3:
			var lado := minf(absf(delta.x),absf(delta.y))
			var fin := (inicio+delta.sign()*lado/tam).clamp(Vector2.ZERO,Vector2.ONE)
			puntos = PackedVector2Array([inicio,Vector2(fin.x,inicio.y),fin,Vector2(inicio.x,fin.y)])
	m.marcas.queue_redraw()

func entrada(e: InputEvent) -> bool:
	if herramienta.selected<=0: return false
	if e is InputEventMouseMotion and dibujando:
		trazar(((e.position-m.origen)/m.dimensiones()).clamp(Vector2.ZERO,Vector2.ONE))
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT: return false
	var uv: Vector2 = (e.position-m.origen)/m.dimensiones()
	if e.pressed:
		if datos().size()>=40:
			m.aviso.text = "Máximo de 40 áreas por mapa."
			return true
		if not Rect2(Vector2.ZERO,Vector2.ONE).has_point(uv): return true
		inicio = uv
		dibujando = true
		puntos.clear()
		trazar(uv)
	elif dibujando:
		dibujando = false
		trazar(uv.clamp(Vector2.ZERO,Vector2.ONE))
		if puntos.size()>3 and ((puntos[0]-puntos[-1])*m.dimensiones()).length()<4 and herramienta.selected==1:
			puntos.remove_at(puntos.size()-1)
		var a := {"forma":FORMAS[herramienta.selected-1],"efecto_visual":pincel,"puntos":[]}
		for p in puntos: a.puntos.append([p.x,p.y])
		if not valida({"areas":[a]}):
			m.aviso.text = "Dibujá un área más amplia sin cruzar el trazo."
			return true
		var paso: Dictionary = m.edicion.preparar("areas",a)
		if not m.escena.has("areas"): m.escena.areas = []
		datos().append(a)
		m.capas.mostrar(true,"Áreas")
		m.edicion.registrar(paso)
		m.efectos.seleccionar("areas",a)
	return true

func guia(t: Control) -> void:
	if not dibujando or puntos.size()<2: return
	var contorno := PackedVector2Array()
	for p in puntos: contorno.append(m.origen+p*m.dimensiones())
	t.draw_polyline(contorno,m.ORO,2,true)
	t.draw_dashed_line(contorno[-1],contorno[0],m.VERDE,2,6)

func dibujar(t: Control,base: Vector2,tam: Vector2,publico: bool) -> void:
	if not m.capas.activa("Áreas"): return
	for a in datos():
		var vertices := PackedVector2Array()
		for p in poligono(a): vertices.append(base+p*tam)
		var rect := Rect2(vertices[0],Vector2.ZERO)
		for v in vertices: rect = rect.expand(v)
		if rect.size.x<1 or rect.size.y<1: continue
		var uv := PackedVector2Array()
		for v in vertices: uv.append(Vector2.ONE*.17+.66*(v-rect.position)/rect.size)
		var color: Color = m.efectos.COLORES[a.efecto_visual]
		var textura: Texture2D = m.efectos.textura(a.efecto_visual)
		t.draw_polygon(vertices,PackedColorArray([Color(1,1,1,.85)]),uv,textura)
		vertices.append(vertices[0])
		t.draw_polyline(vertices,Color(color,.24),6,true)
		t.draw_polyline(vertices,Color(color,.85),1.5,true)
		if not publico and is_same(a,m.efectos.objetivo):
			for p in vertices:
				if vertices.size()<=6: t.draw_circle(p,4,m.VERDE)
