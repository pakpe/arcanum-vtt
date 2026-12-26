extends RefCounted

const CAMPOS := {
	"paso": ["Casilla (px)", 8, 400, 0.1],
	"x": ["Origen X (px)", -400, 400, 0.1],
	"y": ["Origen Y (px)", -400, 400, 0.1],
	"escala": ["Por casilla", 0.1, 1000, 0.1],
	"opacidad": ["Opacidad (%)", 5, 100, 1]
}

static func inicial(ancho: float, anterior: bool) -> Dictionary:
	return {"paso":ancho / (24 if anterior else 12), "x":0.0, "y":0.0,
		"escala":5.0, "unidad":"pies", "opacidad":35, "oscura":false,
		"iman":not anterior, "diagonal":false}

static func valida(c: Variant) -> bool:
	if not c is Dictionary or not c.get("unidad") in ["pies","m"]:
		return false
	for campo in ["iman","oscura","diagonal"]:
		if not c.get(campo) is bool: return false
	for k in CAMPOS:
		var v = c.get(k)
		if not (v is int or v is float) or not is_finite(v) or v < CAMPOS[k][1] or v > CAMPOS[k][2]:
			return false
	return true

static func origen(c: Dictionary) -> Vector2:
	return Vector2(c.x,c.y).posmod(c.paso)

# Coordenadas en píxeles de la imagen original, independientes de la cámara.
static func ajustar(p: Vector2, tam: Vector2, c: Dictionary, vertice := false) -> Vector2:
	var base := origen(c)
	var paso: float = c.paso
	var margen := 0.0 if vertice else paso * 0.5
	base += Vector2.ONE * margen
	var ultimo := ((tam - base - Vector2.ONE * margen) / paso).floor().max(Vector2.ZERO)
	var indice := ((p-base)/paso).round().clamp(Vector2.ZERO,ultimo)
	return base + indice * paso

static func resultado(tipo: int, delta: Vector2, c: Dictionary) -> String:
	var lados: Vector2 = delta.abs() / c.paso * c.escala
	var d := lados.length()
	var u: String = c.unidad
	var u2 := "pies²" if u == "pies" else "m²"
	match tipo:
		1:
			if c.diagonal: d = maxf(lados.x,lados.y)
			return "%.1f %s  ·  %.1f casillas" % [d,u,d/c.escala]
		2: return "Radio %.1f %s  ·  %.1f %s" % [d,u,PI*d*d,u2]
		3: return "%.1f × %.1f %s  ·  %.1f %s" % [lados.x,lados.y,u,lados.x*lados.y,u2]
		4: return "Largo %.1f %s  ·  %.1f %s" % [d,u,d*d/2,u2]
	return ""

static func lineas(t: Control, inicio: Vector2, tam: Vector2, factor: float, c: Dictionary) -> void:
	var base := origen(c) * factor
	var paso: float = c.paso * factor
	var color := Color(Color.BLACK if c.oscura else Color.WHITE, c.opacidad/100.0)
	for eje in 2:
		var p := inicio
		p[eje] += base[eje]
		var lado := Vector2.ZERO
		lado[1-eje] = tam[1-eje]
		while p[eje] <= inicio[eje]+tam[eje]:
			t.draw_line(p,p+lado,color,1.0)
			p[eje] += paso

static func medir(t: Control, tipo: int, a: Vector2, b: Vector2, texto: String) -> void:
	var tinta := Color("ffe097")
	var fondo := Color(1.0,0.65,0.1,0.26)
	var delta := b-a
	if tipo == 2 and delta.length() > 0:
		t.draw_circle(a,delta.length(),fondo)
		t.draw_arc(a,delta.length(),0,TAU,128,tinta,2,true)
	elif tipo == 3:
		var caja := Rect2(a,delta).abs()
		t.draw_rect(caja,fondo)
		t.draw_rect(caja,tinta,false,2)
	elif tipo == 4 and delta.length() > 0.1:
		var normal := delta.orthogonal()/2
		var puntos := PackedVector2Array([a,b+normal,b-normal])
		t.draw_colored_polygon(puntos,fondo)
		puntos.append(a)
		t.draw_polyline(puntos,tinta,2,true)
	t.draw_line(a,b,Color("182233"),5,true)
	t.draw_line(a,b,tinta,2,true)
	for punto in [a,b]:
		t.draw_circle(punto,5,tinta)
	var fuente := ThemeDB.fallback_font
	var tam := Vector2(fuente.get_string_size(texto,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+24,34)
	var pos := (b + Vector2(12,-46)).clamp(Vector2.ZERO,(t.size-tam).max(Vector2.ZERO))
	t.draw_rect(Rect2(pos,tam),Color("101923"))
	t.draw_string(fuente,pos+Vector2(12,23),texto,HORIZONTAL_ALIGNMENT_LEFT,-1,16,tinta)
