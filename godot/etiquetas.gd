extends RefCounted

const ARCHIVO := "etiquetas.json"

static func normalizar(texto: String) -> String:
	return texto.to_lower().replace("á","a").replace("é","e").replace("í","i").replace("ó","o").replace("ú","u").replace("ü","u")

static func separar(texto: String) -> Array:
	var resultado := []
	var vistas := {}
	for parte in texto.split(",",false):
		var etiqueta := parte.strip_edges()
		var clave := normalizar(etiqueta)
		if clave=="" or vistas.has(clave): continue
		vistas[clave] = true
		resultado.append(etiqueta)
	return resultado

static func validar(datos: Variant,registro: Dictionary) -> bool:
	if not datos is Dictionary: return false
	var ids := {}
	for grupo in registro.values():
		for uid in grupo.values(): ids[uid] = true
	for uid in datos:
		if not ids.has(uid) or not datos[uid] is Array or datos[uid].size()>20: return false
		for valor in datos[uid]:
			if not valor is String or valor.strip_edges()=="" or valor.length()>40 or "," in valor or "\n" in valor or "\r" in valor: return false
	return true

static func leer(dir: String,registro: Dictionary) -> Variant:
	var ruta := dir.path_join(ARCHIVO)
	if not FileAccess.file_exists(ruta): return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(ruta))!=OK or not validar(parser.data,registro): return null
	return parser.data