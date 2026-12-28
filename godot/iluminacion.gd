extends RefCounted

const TIPOS := ["Antorcha", "Farol", "Fuego azul", "Orbe arcano", "Luz lunar", "Luz sagrada", "Fuego verde", "Resplandor rojo"]
const COLORES := [Color("ff9b32"), Color("fff1b9"), Color("4bcaff"), Color("c682ff"), Color("c8ddff"), Color("ffdd72"), Color("87ec75"), Color("ff6464")]
const MAX_LUCES := 24
const MAX_MUROS := 48
const MAX_PUERTAS := 16
const MAX_OJOS := 24
var datos: Dictionary:
	set(valor):
		datos = valor
		barreras = []
var barreras := []
var portatiles := []
var tam: Vector2
var paso: float
var ojos := PackedVector2Array()

static func inicial() -> Dictionary:
	return {"activa":false,"animar":true,"ambiente":30.0,"vista":8.0,"oscura":2.0,"luces":[],"muros":[]}

static func rango(v: Variant, a: float, b: float) -> bool:
	return (v is int or v is float) and v>=a and v<=b

static func valida(d: Variant) -> bool:
	if not d is Dictionary or not d.get("activa") is bool or not d.get("animar") is bool: return false
	if not rango(d.get("ambiente"),0,100) or not rango(d.get("vista"),1,40) or not rango(d.get("oscura"),0,40): return false
	if not d.get("luces") is Array or d.luces.size()>MAX_LUCES: return false
	if not d.get("muros") is Array or d.muros.size()>MAX_MUROS: return false
	for l in d.luces:
		if not l is Dictionary or not rango(l.get("x"),0,1) or not rango(l.get("y"),0,1): return false
		if not rango(l.get("tipo"),0,TIPOS.size()-1) or l.tipo!=int(l.tipo) or not rango(l.get("radio"),0.5,20) or not rango(l.get("potencia"),10,200): return false
		if not l.get("encendida") is bool: return false
	for m in d.muros:
		if not tramo_valido(m): return false
	var puertas = d.get("puertas",[])
	if not puertas is Array or puertas.size()>MAX_PUERTAS: return false
	for p in puertas:
		if not p is Dictionary or not tramo_valido(p.get("tramo")): return false
		if not p.get("abierta") is bool or not p.get("bloqueada") is bool: return false
		if p.abierta and p.bloqueada: return false
		if p.tramo[0]==p.tramo[2] and p.tramo[1]==p.tramo[3]: return false
		if not preload("res://efectos.gd").valido(p): return false
	return true

static func tramo_valido(t: Variant) -> bool:
	if not t is Array or t.size()!=4: return false
	for v in t:
		if not rango(v,0,1): return false
	return true

func punto(l: Dictionary) -> Vector2:
	return Vector2(l.x,l.y)*tam

func muro(m: Array) -> Vector4:
	return Vector4(m[0]*tam.x,m[1]*tam.y,m[2]*tam.x,m[3]*tam.y)

# Los muros guardados permanecen intactos. Una hoja abierta recorta solo su vano.
func actualizar_barreras() -> void:
	barreras = datos.muros.duplicate()
	for puerta in datos.get("puertas",[]):
		if not puerta.abierta: continue
		var tramo := muro(puerta.tramo)
		var a := Vector2(tramo.x,tramo.y)
		var b := Vector2(tramo.z,tramo.w)
		for i in barreras.size():
			var v := muro(barreras[i])
			var inicio := Vector2(v.x,v.y)
			var fin := Vector2(v.z,v.w)
			if inicio==fin: continue
			if Geometry2D.get_closest_point_to_segment(a,inicio,fin).distance_to(a)>0.01: continue
			if Geometry2D.get_closest_point_to_segment(b,inicio,fin).distance_to(b)>0.01: continue
			var desde := a if a.distance_squared_to(inicio)<b.distance_squared_to(inicio) else b
			var hasta := b if desde==a else a
			barreras.remove_at(i)
			if inicio.distance_to(desde)>0.01: barreras.append([inicio.x/tam.x,inicio.y/tam.y,desde.x/tam.x,desde.y/tam.y])
			if fin.distance_to(hasta)>0.01: barreras.append([hasta.x/tam.x,hasta.y/tam.y,fin.x/tam.x,fin.y/tam.y])
			break
	for puerta in datos.get("puertas",[]):
		if not puerta.abierta: barreras.append(puerta.tramo)

func obstaculos() -> Array:
	return datos.muros if datos.get("puertas",[]).is_empty() else barreras

func libre(a: Vector2,b: Vector2) -> bool:
	for m in obstaculos():
		var v := muro(m)
		var c := Vector2(v.x,v.y)
		var s := Vector2(v.z,v.w)-c
		var den := (b-a).cross(s)
		if absf(den)<0.00001: continue
		var t := (c-a).cross(s)/den
		var u := (c-a).cross(b-a)/den
		if t>0.0001 and t<1 and u>=0 and u<=1: return false
	return true

# Misma condición que el shader, para omitir las fichas ocultas por completo.
func visible(p: Vector2) -> bool:
	if not datos.activa: return false
	var cerca := INF
	for o in ojos:
		var d := o.distance_to(p)/paso
		if d<datos.vista and d<cerca and libre(o,p): cerca=d
	if cerca==INF: return false
	if cerca<maxf(datos.oscura,0.55) or datos.ambiente>=75: return true
	for l in datos.luces+portatiles:
		if l.encendida and punto(l).distance_to(p)<l.radio*paso and libre(punto(l),p): return true
	return false

func preparar(capa: TextureRect, mascara: Texture2D, origen: Vector2, medida: Vector2, opacidad: float, fondo: Texture2D = null, mostrar_fondo := true) -> void:
	capa.position = origen
	capa.size = medida
	capa.texture = mascara
	var mat := capa.material as ShaderMaterial
	mat.set_shader_parameter("fondo_atenuado",fondo!=null)
	mat.set_shader_parameter("fondo_visible",mostrar_fondo)
	mat.set_shader_parameter("vision_dinamica",datos.activa)
	if fondo!=null: mat.set_shader_parameter("mapa_fondo",fondo)
	var fuentes := PackedVector4Array()
	var tonos := PackedVector4Array()
	var paredes := PackedVector4Array()
	for l in datos.luces+portatiles:
		if not l.encendida: continue
		var pos := punto(l)
		var color: Color = COLORES[int(l.tipo)]
		fuentes.append(Vector4(pos.x,pos.y,l.radio*paso,l.potencia/100.0))
		tonos.append(Vector4(color.r,color.g,color.b,l.tipo))
	for m in obstaculos(): paredes.append(muro(m))
	mat.set_shader_parameter("n_luces",fuentes.size())
	mat.set_shader_parameter("n_ojos",ojos.size())
	mat.set_shader_parameter("n_muros",paredes.size())
	var vista := ojos.duplicate()
	fuentes.resize(MAX_LUCES)
	tonos.resize(MAX_LUCES)
	paredes.resize(MAX_MUROS+MAX_PUERTAS)
	vista.resize(MAX_OJOS)
	for par in [["luces",fuentes],["tonos",tonos],["muros",paredes],["ojos",vista],["tam",tam],["paso",paso],["vista",datos.vista],["oscura",maxf(datos.oscura,0.55)],["ambiente",datos.ambiente/100.0],["animar",datos.animar],["opacidad",opacidad]]:
		mat.set_shader_parameter(par[0],par[1])
	capa.show()

static func capa_en(padre: Control) -> TextureRect:
	var capa := TextureRect.new()
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	capa.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	capa.material = ShaderMaterial.new()
	capa.material.shader = preload("res://luz.gdshader")
	capa.hide()
	padre.add_child(capa)
	return capa
