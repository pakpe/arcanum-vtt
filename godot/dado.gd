extends Control

const DURACION := 1.42
const ORO := Color("ffda91")
var caras: Array[Dictionary] = []
var resultado := 0
var tiempo := 0.0
var girando := false
const Bandeja = preload("res://bandeja_dados.gd")
const colores := {4:Color("e17848"),6:Color("4d92db"),8:Color("b581d4"),10:Color("c05f89"),12:Color("e2a137"),20:Color("27af9c"),100:Color("5fc3cf")}
var bandeja := Bandeja.new()
var selector: Button
var formas := {}
var tirada := []
var expresion := ""
var detalle := ""
var duracion := DURACION
var permanencia := 5.0
var sonido := AudioStreamPlayer.new()
const INDIVIDUAL = preload("res://assets/audio/tirada_dado.wav")
const GRUPO = preload("res://assets/audio/tirada_grupo.wav")
var publico: Control
var m
var boton: Button
var azar := RandomNumberGenerator.new()


# Icosaedro regular. Cada cara tiene una base local para proyectar también su número.
func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	z_index = 20
	var phi := (1.0+sqrt(5.0))/2
	var puntos: Array[Vector3] = []
	for i in [-1,1]:
		for j in [-1,1]:
			puntos.append(Vector3(0,i,j*phi).normalized())
			puntos.append(Vector3(i,j*phi,0).normalized())
			puntos.append(Vector3(j*phi,0,i).normalized())
	for a in puntos.size():
		for b in range(a+1,puntos.size()):
			if puntos[a].dot(puntos[b])<0: continue
			for c in range(b+1,puntos.size()):
				if puntos[a].dot(puntos[c])<0 or puntos[b].dot(puntos[c])<0: continue
				var centro := (puntos[a]+puntos[b]+puntos[c])/3
				var normal := centro.normalized()
				var arriba := (puntos[a]-centro).normalized()
				var base := Basis(arriba.cross(normal),arriba,normal)
				var cara := {"vertices":[puntos[a],puntos[b],puntos[c]],"centro":centro,"base":base}
				if normal.dot(Vector3(1,2,4))>0: caras.append(cara)
	for i in range(9,-1,-1):
		var original := caras[i]
		var opuesta: Basis = original.base
		opuesta.y = -opuesta.y
		opuesta.z = -opuesta.z
		var v: Array = original.vertices
		caras.append({"vertices":[-v[0],-v[1],-v[2]],"centro":-original.centro,"base":opuesta})

func _ready() -> void:
	add_child(sonido)
	for n in [4,6,8,10,12,20]:
		formas[n] = preload("res://poliedros.gd").crear(n,caras)
	formas[100] = formas[10]
	m.add_child.call_deferred(bandeja)
	bandeja.construir(self)
	set_process(false)

func conectar_visor(pantalla: Control) -> void:
	publico = Control.new()
	publico.mouse_filter = MOUSE_FILTER_IGNORE
	publico.z_index = 20
	pantalla.add_child(publico)
	publico.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	publico.draw.connect(func():
		if not m.pausa.button_pressed: pintar(publico))

func abrir() -> void:
	if not girando: bandeja.popup_centered(Vector2i(538,364))

func formula(tipos: Array,modificador: int) -> String:
	var partes := PackedStringArray()
	if tipos.size()==2 and 100 in tipos and 10 in tipos:
		partes.append("D100")
	else:
		for n in Bandeja.TIPOS:
			var cantidad := tipos.count(n)
			if cantidad>0: partes.append(("" if cantidad==1 else str(cantidad))+("D%" if n==100 else "D"+str(n)))
	return " + ".join(partes)+(" %+d"%modificador if modificador else "")

static func sumar_percentil(decenas: int,unidades: int) -> int:
	var total := decenas+unidades%10
	return total if total else 100

func lanzar(tipos: Array = [20],modificador := 0) -> void:
	if girando or tipos.is_empty() or tipos.size()>Bandeja.LIMITE: return
	for n in tipos:
		if not formas.has(n): return
	tirada.clear()
	resultado = modificador
	expresion = formula(tipos,modificador)
	var percentil := tipos.size()==2 and 100 in tipos and 10 in tipos
	var valores := PackedStringArray()
	for n in tipos:
		var indice := azar.randi_range(0,formas[n].size()-1)
		var valor := indice*10 if n==100 else indice+1
		var unidad: bool = percentil and n==10
		var texto := "%02d"%valor if n==100 else str(valor%10 if unidad else valor)
		valores.append(texto)
		resultado += valor
		var eje := Vector3(azar.randf_range(-.8,.8),1,azar.randf_range(-.45,.45)).normalized()
		tirada.append({"tipo":n,"valor":valor,"texto":texto,"indice":indice,"unidad":unidad,
			"destino":formas[n][indice].base.transposed(),"eje":eje,"vueltas":azar.randf_range(1.45,2.1),
			"demora":azar.randf_range(0,.18) if tipos.size()>1 else 0.0})
	if percentil:
		resultado = modificador+sumar_percentil(tirada[tipos.find(100)].valor,tirada[tipos.find(10)].valor)
	detalle = expresion+"  ·  "
	if percentil:
		detalle += valores[tipos.find(100)]+" y "+valores[tipos.find(10)]+(" %+d"%modificador if modificador else "")+" = "
	elif tipos.size()>1 or modificador:
		detalle += " + ".join(valores)+(" %+d"%modificador if modificador else "")+" = "
	detalle += str(resultado)
	duracion = DURACION+(.18 if tipos.size()>1 else 0)
	permanencia = 7.0 if tipos.size()>1 else 5.0
	tiempo = duracion if m.ui.reducido.button_pressed else 0.0
	sonido.stop()
	if tiempo<duracion:
		sonido.bus = m.mezcla.canales.efectos.bus
		sonido.stream = GRUPO if tipos.size()>1 else INDIVIDUAL
		sonido.play()
	girando = true
	boton.disabled = true
	selector.disabled = true
	m.aviso.text = "Tirando "+expresion+"…"
	set_process(true)
	_process(0)

func _process(delta: float) -> void:
	tiempo += delta
	if girando and tiempo>=duracion:
		girando = false
		boton.disabled = false
		selector.disabled = false
		m.aviso.text = detalle
		boton.tooltip_text = "Tirar D20 · Última tirada: "+detalle
		selector.tooltip_text = "Elegir dados · Última tirada: "+detalle
	if tiempo>=duracion+permanencia: set_process(false)
	if delta>0 and not girando and tiempo-delta>=duracion and tiempo<duracion+permanencia-.4: return
	queue_redraw()
	if is_instance_valid(publico): publico.queue_redraw()

func _draw() -> void:
	pintar(self)

func plano(p: Vector3) -> Vector2:
	return Vector2(p.x,-p.y)

func pintar(l: Control) -> void:
	if tirada.is_empty() or tiempo>=duracion+permanencia or l.size.x<20 or l.size.y<20: return
	var cantidad := tirada.size()
	var columnas := mini(cantidad,ceili(sqrt(cantidad*clampf(l.size.aspect(),1,2))))
	var filas := ceili(float(cantidad)/columnas)
	var radio := minf(102,minf(l.size.x/(columnas*2.55),l.size.y/(filas*2.9+1.5)))
	var alfa := smoothstep(0.0,.4,duracion+permanencia-tiempo)
	var centro := l.size*.5-Vector2(0,radio*.28)
	for i in cantidad:
		var fila := floori(float(i)/columnas)
		var ancho := mini(columnas,cantidad-fila*columnas)
		var pos := centro+Vector2((i%columnas-(ancho-1)*.5)*2.38,(fila-(filas-1)*.5)*2.58)*radio
		pintar_dado(l,tirada[i],pos,radio,alfa)
	if not girando:
		var titulo := expresion+"   ·   "+str(resultado)
		var font := ThemeDB.fallback_font
		var px := 21
		while px>12 and font.get_string_size(titulo,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>l.size.x-30: px -= 1
		var ancho := minf(l.size.x-8,font.get_string_size(titulo,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+36)
		var y := minf(l.size.y-14,centro.y+((filas-1)*1.29+1)*radio+36)
		var esquina := Vector2((l.size.x-ancho)*.5,y)
		l.draw_rect(Rect2(esquina-Vector2(0,26),Vector2(ancho,38)),Color(Color("0e1422"),.96*alfa))
		l.draw_string(font,esquina,titulo,HORIZONTAL_ALIGNMENT_CENTER,ancho,px,Color(ORO,alfa))

func pintar_dado(l: Control,d: Dictionary,fin: Vector2,radio: float,alfa: float) -> void:
	var t := clampf((tiempo-d.demora)/DURACION,0,1)
	var resto := 1-t
	var giro: Basis = Basis(d.eje,TAU*d.vueltas*resto*resto)*Basis(Vector3.BACK,2.3*resto*resto)*d.destino
	# Tres arcos parabólicos con pérdida de altura e impulso en cada impacto.
	if d.tipo in [4,6]:
		giro = Basis(Vector3.UP,.35)*Basis(Vector3.RIGHT,-.27)*giro
	var inicio := 0.0 if t<.52 else .52 if t<.83 else .83
	var final := .52 if t<.52 else .83 if t<.83 else 1.0
	var altura := (t-inicio)*(final-t)*10.0
	var recorrido := minf(1.4*radio,maxf(0,fin.x-radio))
	var suelo := fin+Vector2(-recorrido,.42*radio)*resto*resto
	var centro := suelo-Vector2(0,minf(radio*altura,maxf(0,suelo.y-radio)))
	l.draw_set_transform(suelo+Vector2(0,radio*.8),0,Vector2(1,.25))
	l.draw_circle(Vector2.ZERO,radio*(.9-altura*.2),Color(0,0,0,.55*alfa*(1-altura)))
	l.draw_set_transform(Vector2.ZERO)
	var font := ThemeDB.fallback_font
	var modelo: Array = formas[d.tipo]
	for i in modelo.size():
		var cara: Dictionary = modelo[i]
		var base: Basis = giro*cara.base
		if base.z.z<=.003: continue
		var vertices := PackedVector2Array()
		for p in cara.vertices: vertices.append(centro+plano(giro*p)*radio)
		var luz := clampf(base.z.dot(Vector3(-.36,.58,.73).normalized()),0,1)
		var tinta: Color = colores[d.tipo]
		var color := Color("101329").lerp(tinta,luz*.82)
		var elegida: bool = i==d.indice and t>=1
		if elegida: color = tinta.darkened(.42)
		var tonos := PackedColorArray()
		for v in vertices:
			var p := (v-centro)/radio
			var brillo := clampf(.08-.10*p.x-.14*p.y,0,.28)
			tonos.append(Color(color.lightened(brillo*.58),alfa))
		l.draw_polygon(vertices,tonos)
		vertices.append(vertices[0])
		l.draw_polyline(vertices,Color(ORO,.9*alfa),1.9 if elegida else 1.0,true)
		if base.z.z<.24 or (radio<46 and not elegida): continue
		var pos := centro+plano(giro*cara.centro)*radio
		var escala := radio/100.0
		l.draw_set_transform_matrix(Transform2D(plano(base.x)*escala,-plano(base.y)*escala,pos))
		var numero := "%02d"%(i*10) if d.tipo==100 else str((i+1)%10 if d.unidad else i+1)
		var px := 36 if d.tipo in [20,100] else 42 if d.tipo in [10,12] else 56
		if not elegida: px = roundi(px*.74)
		var medida := font.get_string_size(numero,HORIZONTAL_ALIGNMENT_LEFT,-1,px)
		l.draw_string(font,Vector2(-medida.x*.5,px*.33),numero,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color(Color.WHITE if elegida else ORO,alfa))
		if numero in ["6","9"]: l.draw_line(Vector2(-7,px*.44),Vector2(7,px*.44),Color(ORO,alfa),1.6)
		l.draw_set_transform(Vector2.ZERO)
