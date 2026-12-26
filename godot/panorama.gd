extends RefCounted

const Niebla = preload("res://niebla.gd")
const Cuadricula = preload("res://cuadricula.gd")

# Las ampliaciones añaden terreno sin escalar el plano. Las partidas anteriores
# guardaban puntos normalizados y una cuadrícula en píxeles del mapa original.
static func adaptar(e: Dictionary,original: Vector2,tam: Vector2,anterior: bool) -> void:
	if e.get("panoramica",false) or original==Vector2.ZERO or tam==original: return
	e.panoramica = true
	if not anterior: return
	var margen := ((tam-original)*0.5).floor()
	var luz: Dictionary = e.get("luz",{})
	for grupo in [e.fichas,e.get("cofres",[]),e.get("entorno",[]),luz.get("luces",[])]:
		for p in grupo:
			var destino := (Vector2(p.x,p.y)*original+margen)/tam
			p.x = destino.x
			p.y = destino.y
	for muro in luz.get("muros",[]): trasladar(muro,original,margen,tam)
	for puerta in luz.get("puertas",[]): trasladar(puerta.tramo,original,margen,tam)
	for area in e.get("areas",[]):
		for punto in area.puntos: trasladar(punto,original,margen,tam)
	if not e.has("cuadricula"): e.cuadricula = Cuadricula.inicial(original.x,true)
	var c: Dictionary = e.cuadricula
	c.x = fposmod(c.x+margen.x,c.paso)
	c.y = fposmod(c.y+margen.y,c.paso)
	if e.has("niebla"):
		var n := Niebla.new()
		n.cargar(original,e.niebla)
		var lado := Vector2.ONE*Niebla.LADO
		var inicio := (margen/tam*lado).round()
		var fin := ((margen+original)/tam*lado).round()
		var medida := Vector2i(fin-inicio)
		n.imagen.resize(medida.x,medida.y,Image.INTERPOLATE_NEAREST)
		var mascara := Image.create_empty(Niebla.LADO,Niebla.LADO,false,Niebla.FORMATO)
		mascara.fill(Color.BLACK)
		mascara.blit_rect(n.imagen,Rect2i(Vector2i.ZERO,medida),Vector2i(inicio))
		e.niebla = n.codificar(mascara)

static func trasladar(p: Array,original: Vector2,margen: Vector2,tam: Vector2) -> void:
	for i in range(0,p.size(),2):
		p[i] = (p[i]*original.x+margen.x)/tam.x
		p[i+1] = (p[i+1]*original.y+margen.y)/tam.y
