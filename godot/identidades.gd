extends RefCounted

const ARCHIVO := "recursos.json"
const GRUPOS := {"maps":"Mapas","actors":"Personajes","arte":"Ilustraciones","audio":"Audio"}

static func valido(k: String,n: String) -> bool:
	if not n.is_valid_filename() or n.begins_with(".") or n!=n.strip_edges(): return false
	return n.get_extension().to_lower() in (["mp3","wav","ogg"] if k=="audio" else ["png","jpg","jpeg","webp"])

static func validar(datos: Variant) -> bool:
	if not datos is Dictionary: return false
	var vistos := {}
	for k in datos:
		if not GRUPOS.has(k) or not datos[k] is Dictionary: return false
		var nombres := {}
		for n in datos[k]:
			var uid = datos[k][n]
			if not valido(k,n) or nombres.has(n.to_lower()): return false
			if not uid is String or uid.length()!=34 or uid.left(2) not in ["r_","m_"] or not uid.substr(2).is_valid_hex_number(false) or vistos.has(uid): return false
			vistos[uid] = true
			nombres[n.to_lower()] = true
	return true

static func leer(dir: String) -> Variant:
	var path := dir.path_join(ARCHIVO)
	if not FileAccess.file_exists(path): return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK or not validar(parser.data): return null
	return parser.data

# Windows conserva las mayúsculas en el listado aunque el archivo sea el mismo.
static func nombre_registrado(indice: Dictionary,k: String,n: String) -> String:
	var entradas: Dictionary = indice.get(k,{})
	if not entradas.has(n):
		for previo in entradas:
			if previo.to_lower()==n.to_lower(): return previo
	return n

static func migrar_nombre(indice: Dictionary,k: String,n: String) -> void:
	asignar(indice,k,nombre_registrado(indice,k,n),true)

# Las referencias m_ conservan las claves internas usadas por las primeras mesas.
static func asignar(indice: Dictionary,k: String,n: String,migrar: bool) -> String:
	if not indice.has(k): indice[k] = {}
	if not indice[k].has(n):
		indice[k][n] = ("m_" if migrar else "r_")+Crypto.new().generate_random_bytes(16).hex_encode()
	return indice[k][n]

# Solo se consideran nombres simples de recursos. Nunca usar rutas de una partida.
static func anteriores(dir: String) -> Dictionary:
	var nombres := {"maps":{}, "actors":{}}
	var partidas := dir.path_join("Partidas")
	var carpetas := [partidas]
	var papelera := partidas.path_join(".papelera")
	if DirAccess.dir_exists_absolute(papelera):
		for slot in DirAccess.get_directories_at(papelera):
			if slot.is_valid_int(): carpetas.append(papelera.path_join(slot))
	for ruta in carpetas:
		for archivo in DirAccess.get_files_at(ruta):
			if not archivo.trim_suffix(".bak").ends_with(".json"): continue
			var parser := JSON.new()
			if parser.parse(FileAccess.get_file_as_string(ruta.path_join(archivo)))!=OK: continue
			var d = parser.data
			if not d is Dictionary or not d.get("escenas") is Dictionary: continue
			for mapa in d.escenas:
				if valido("maps",mapa): nombres.maps[mapa] = true
				var e = d.escenas[mapa]
				if not e is Dictionary or not e.get("fichas") is Array: continue
				for f in e.fichas:
					if f is Dictionary and f.get("id") is String and valido("actors",f.id): nombres.actors[f.id] = true
	return nombres