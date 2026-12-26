extends RefCounted

# El máster es siempre local. Los identificadores guardados no son credenciales.
const E = preload("res://estados.gd")
const MAXIMO = 32
var m

func _init(mesa) -> void:
	m = mesa

static func id_valido(id: Variant) -> bool:
	return id is String and id.length()==32 and id==id.to_lower() and id.is_valid_hex_number() and not id.contains("-") and not id.contains("+")

static func nombre_valido(nombre: Variant) -> bool:
	if not nombre is String or nombre.length()<1 or nombre.length()>40 or nombre.strip_edges()!=nombre: return false
	if nombre.to_lower() in ["máster","master","solo máster"]: return false
	for i in nombre.length():
		if nombre.unicode_at(i)<32: return false
	return true

static func valida(d: Dictionary) -> bool:
	var grupo = d.get("participantes",{})
	if not grupo is Dictionary or grupo.size()>MAXIMO: return false
	var nombres := {}
	for id in grupo:
		var p = grupo[id]
		if not id_valido(id) or not p is Dictionary or p.size()!=2: return false
		if p.get("rol") not in ["jugador","observador"] or not nombre_valido(p.get("nombre")): return false
		var clave: String = p.nombre.to_lower()
		if nombres.has(clave): return false
		nombres[clave] = true
	var usadas := {}
	for escena in d.escenas.values():
		if not escena is Dictionary or not escena.get("fichas") is Array: return false
		for f in escena.fichas:
			if not f is Dictionary: return false
			if not f.has("control"): continue
			var c = f.control
			if not c is Dictionary or c.size()!=3 or not c.get("mover") is bool: return false
			if not id_valido(c.get("id")) or usadas.has(c.id): return false
			if not id_valido(c.get("titular")) or grupo.get(c.titular,{}).get("rol")!="jugador": return false
			usadas[c.id] = true
	return true

func grupo() -> Dictionary:
	return m.datos.get("participantes",{})

func nuevo_id() -> String:
	return Crypto.new().generate_random_bytes(16).hex_encode()

func agregar(nombre: String,rol: String) -> String:
	nombre = nombre.strip_edges()
	if not nombre_valido(nombre) or rol not in ["jugador","observador"] or grupo().size()>=MAXIMO: return ""
	for p in grupo().values():
		if p.nombre.nocasecmp_to(nombre)==0: return ""
	var id := nuevo_id()
	if not m.datos.has("participantes"): m.datos.participantes = {}
	m.datos.participantes[id] = {"nombre":nombre,"rol":rol}
	m.marcar()
	return id

func cambiar(id: String,rol: String) -> void:
	if not grupo().has(id) or rol not in ["jugador","observador","retirar"]: return
	m.red.revocar(id)
	if rol!="jugador":
		for escena in m.datos.escenas.values():
			for f in escena.fichas:
				if f.get("control",{}).get("titular")==id: f.erase("control")
	if rol=="retirar":
		grupo().erase(id)
	else:
		grupo()[id].rol = rol
	m.marcar()

func asignar(i: int,id: String,movimiento: bool) -> bool:
	if i<0 or i>=m.escena.fichas.size(): return false
	var f = m.escena.fichas[i]
	if id=="":
		f.erase("control")
	elif grupo().get(id,{}).get("rol")=="jugador":
		f.control = {"id":nuevo_id(),"titular":id,"mover":movimiento}
	else: return false
	m.marcar()
	return true

func en_tablero() -> bool:
	return not m.pausa.button_pressed and m.biblioteca.ilustracion==null and m.cronicas.publico==""

func propia(id: String,f: Dictionary) -> bool:
	return grupo().get(id,{}).get("rol")=="jugador" and f.get("control",{}).get("titular")==id

func puede_mover(id: String,i: int) -> bool:
	if not en_tablero() or i<0 or i>=m.escena.fichas.size(): return false
	var f = m.escena.fichas[i]
	if not propia(id,f) or not f.control.mover or not m.visible_en_visor(f): return false
	if f.pg<=0 or E.inmovil(f) or E.incapaz(f): return false
	return m.combate.activo() in [-1,i]

# Solo datos públicos y atributos propios expresamente permitidos. Nunca copiar la escena.
func vista(id: String) -> Dictionary:
	if not grupo().has(id): return {}
	if m.pausa.button_pressed: return {"modo":"pausa"}
	if not en_tablero(): return {"modo":"publicación","texto":m.cronicas.publico}
	var resultado := {"modo":"tablero","fichas":[]}
	for i in m.escena.fichas.size():
		var f = m.escena.fichas[i]
		if not m.visible_en_visor(f): continue
		var uv: Vector2 = m.posicion(f)/m.mapa.get_size()
		var dato := {"x":uv.x,"y":uv.y}
		if propia(id,f):
			dato.id = f.control.id
			dato.nombre = m.combate.perfil(f).name
			dato.pg = f.pg
			dato.mover = puede_mover(id,i)
		resultado.fichas.append(dato)
	return resultado

# Resolver acciones locales y remotas contra la escena y los permisos vigentes.
func mover(id: String,ficha: String,paso: Vector2i) -> bool:
	if paso not in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]: return false
	for i in m.escena.fichas.size():
		var f = m.escena.fichas[i]
		if f.get("control",{}).get("id")!=ficha: continue
		if not puede_mover(id,i): return false
		var a: Vector2 = m.posicion(f)
		var b: Vector2 = a+Vector2(paso)*m.config.paso
		var tam: Vector2 = m.mapa.get_size()
		if not Rect2(Vector2.ZERO,tam).has_point(b) or not m.luz.libre(a,b): return false
		var propuesta := {"x":b.x/tam.x,"y":b.y/tam.y}
		b = m.posicion(propuesta)
		if b.is_equal_approx(a) or not m.luz.libre(a,b): return false
		var muestras := maxi(1,ceili(a.distance_to(b)))
		for j in range(1,muestras+1):
			var p := a.lerp(b,float(j)/muestras)
			if m.niebla.oculta(p) and not m.luz.visible(p): return false
		f.x = propuesta.x
		f.y = propuesta.y
		m.marcar()
		return true
	return false
