extends RefCounted

const C = preload("res://combate.gd")
const Eq = preload("res://equipo.gd")
const ARCHIVO := "encuentros.json"
const MAXIMO := 60

static func nombre(s: Variant) -> bool:
	return s is String and s==s.strip_edges() and not s.is_empty() and s.length()<=60 and not s.contains("\n")

static func valido(plan: Variant) -> bool:
	if not plan is Dictionary or not nombre(plan.get("nombre")): return false
	if not plan.get("enemigos") is Array or plan.enemigos.is_empty() or plan.enemigos.size()>MAXIMO: return false
	for enemigo in plan.enemigos:
		if not enemigo is Dictionary or not enemigo.get("oculto") is bool: return false
		var uid = enemigo.get("uid")
		if not uid is String or uid.length()!=34 or uid.left(2) not in ["r_","m_"] or not uid.substr(2).is_valid_hex_number(false): return false
		if not C.entero(enemigo.get("ronda"),1,99): return false
		for k in ["x","y"]:
			var v = enemigo.get(k)
			if not (v is float or v is int) or not is_finite(v) or v<0 or v>1: return false
	if not C.entero(plan.get("oro"),0,999999) or not plan.get("items") is Array or plan.items.size()>30: return false
	for item in plan.items:
		if not item is Array or item.size() not in [2,3] or not nombre(item[0]) or not C.entero(item[1],1,9999): return false
		if item.size()==3 and (not item[2] is String or Eq.tipo(item[2])==""): return false
	return true

static func valida_escena(e: Dictionary) -> bool:
	var activo = e.get("encuentro")
	if e.has("encuentro"):
		if not activo is Dictionary or not valido(activo.get("plan")): return false
		if not C.entero(activo.get("hasta"),1,99) or not C.entero(activo.get("inicio"),1,9999999): return false
		if not activo.get("entregado") is bool: return false
	var usados := {}
	for f in e.fichas:
		if not f is Dictionary: return false
		if not f.has("enemigo"):
			if f.has("oculto_dm"): return false
			continue
		if activo==null or not C.entero(f.enemigo,0,activo.plan.enemigos.size()-1): return false
		var i := int(f.enemigo)
		if usados.has(i) or f.get("tipo")!="NPC" or not f.get("oculto_dm") is bool: return false
		if activo.plan.enemigos[i].ronda>activo.hasta: return false
		usados[i] = true
	return true

static func biblioteca(datos: Variant) -> bool:
	if not datos is Dictionary or datos.size()>200: return false
	for k in datos:
		if not valido(datos[k]) or k!=datos[k].nombre: return false
	return true

static func leer(dir: String) -> Variant:
	var path := dir.path_join(ARCHIVO)
	if not FileAccess.file_exists(path): return {}
	var libro = JSON.parse_string(FileAccess.get_file_as_string(path))
	return libro if biblioteca(libro) else null
