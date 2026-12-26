extends RefCounted

const Reglas = preload("res://reglas.gd")
const Encuentro = preload("res://encuentro.gd")
const Etiquetas = preload("res://etiquetas.gd")
const Identidades = preload("res://identidades.gd")
const CARPETAS := ["Mapas","Personajes","Ilustraciones","Audio","Partidas"]
const Partidas = preload("res://partidas.gd")
const C = preload("res://combate.gd")
const R = preload("res://recursos.gd")
const MAX_BYTES := 536870912

static func nombre_valido(s: String) -> bool:
	if s.is_empty() or s.length()>64 or s.begins_with(".") or s.ends_with(".") or s.strip_edges()!=s or not s.is_valid_filename(): return false
	return s.to_upper().get_slice(".",0) not in ["CON","NUL","PRN","AUX","COM1","LPT1"]

static func preparar(dir: String) -> bool:
	for categoria in CARPETAS:
		if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir.path_join(categoria)))!=OK: return false
	return true

static func escribir_json(path: String,datos: Dictionary) -> bool:
	var tmp := path+".tmp"
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if not f: return false
	var texto := JSON.stringify(datos,"  ")
	f.store_string(texto)
	f.close()
	return FileAccess.get_file_as_string(tmp)==texto and DirAccess.rename_absolute(tmp,path)==OK

static func ataque_valido(a: Variant) -> bool:
	return a is Dictionary and C.entero(a.get("bono"),-30,50) and C.entero(a.get("tipo",12),0,12) and a.get("dano") is String and a.dano.length()<=16 and not C.formula(a.dano).is_empty()

static func leer_plantilla(path: String) -> Dictionary:
	var lector := JSON.new()
	if lector.parse(FileAccess.get_file_as_string(path))!=OK: return {}
	return validar_plantilla(lector.data)

static func validar_plantilla(t: Variant) -> Dictionary:
	if not t is Dictionary or t.get("version")!=1 or t.get("tipo") not in ["PC","NPC"]: return {}
	if t.has("tipo_anterior") and t.tipo_anterior not in ["PC","NPC"]: return {}
	if t.has("encuadre") and not preload("res://retrato.gd").valido(t.encuadre): return {}
	if t.has("hoja_anterior") and not preload("res://hoja.gd").valida(t.hoja_anterior): return {}
	if not preload("res://hoja.gd").valida(t.get("hoja")) or not R.valido(t.get("recursos"),0): return {}
	if t.has("personalizado") and not ataque_valido(t.personalizado): return {}
	if not t.get("ataques") is Array or t.ataques.size()>100: return {}
	for a in t.ataques:
		if not ataque_valido(a) or not a.get("nombre") is String or a.nombre.length()>120: return {}
	return t

static func permitido(k: String,n: String) -> bool:
	if k=="Partidas": return Partidas.identificador(n)>0
	if not n.is_valid_filename() or n.begins_with(".") or n.ends_with(".") or n.length()>200: return false
	var archivo := n.trim_suffix(".archivado")
	if k in ["Personajes","Mapas"]: archivo = archivo.trim_suffix(".json")
	return archivo.get_extension().to_lower() in (["mp3","wav","ogg"] if k=="Audio" else ["png","jpg","jpeg","webp"])

static func exportar(base: String,historia: String,path: String,incluir := false) -> bool:
	var registro = Identidades.leer(base.path_join(historia))
	if registro==null: return false
	var etiquetas = Etiquetas.leer(base.path_join(historia),registro)
	if etiquetas==null: return false
	var reglas = Reglas.leer(base.path_join(historia))
	if reglas==null: return false
	var encuentros = Encuentro.leer(base.path_join(historia))
	if encuentros==null: return false
	var manifiesto := JSON.stringify({"reglas":reglas,"arcanum":1,"recursos":registro,"etiquetas":etiquetas,"encuentros":encuentros}).to_utf8_buffer()
	var z := ZIPPacker.new()
	var tmp := path+".tmp"
	if z.open(tmp)!=OK: return false
	var total := 0
	var cantidad := 0
	for k in CARPETAS:
		if k=="Partidas" and not incluir: continue
		var dir := base.path_join(historia).path_join(k)
		for n in DirAccess.get_files_at(dir):
			if not permitido(k,n): continue
			var f := FileAccess.open(dir.path_join(n),FileAccess.READ)
			if not f: return false
			total += f.get_length()
			cantidad += 1
			if total>MAX_BYTES or cantidad>2000: return false
			if z.start_file(historia+"/"+k+"/"+n)!=OK: return false
			var bytes := f.get_buffer(f.get_length())
			if k=="Partidas" and not Partidas.validar_portatil(JSON.parse_string(bytes.get_string_from_utf8()),historia,base.path_join(historia)): return false
			if bytes.size()!=f.get_length() or z.write_file(bytes)!=OK or z.close_file()!=OK: return false
	if z.start_file(historia+"/historia.json")!=OK: return false
	if manifiesto.size()+total>MAX_BYTES or z.write_file(manifiesto)!=OK or z.close_file()!=OK or z.close()!=OK: return false
	return DirAccess.rename_absolute(tmp,path)==OK

# ZIPReader carga una entrada completa. Comprobar sus tamaños antes de extraer.
static func tamanos(path: String) -> bool:
	var f := FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()<22 or f.get_length()>MAX_BYTES+4194304: return false
	f.seek_end(-22)
	if f.get_32()!=0x06054b50: return false
	f.seek_end(-12)
	var n := f.get_16()
	if n<1 or n>2007: return false
	f.get_32()
	var pos := f.get_32()
	var total := 0
	for i in n:
		if pos+46>f.get_length(): return false
		f.seek(pos)
		if f.get_32()!=0x02014b50: return false
		f.seek(pos+24)
		total += f.get_32()
		if total>MAX_BYTES: return false
		pos += 46+f.get_16()+f.get_16()+f.get_16()
	return pos==f.get_length()-22

static func disponible(base: String,nombre: String) -> bool:
	if not nombre_valido(nombre): return false
	for carpeta in CARPETAS:
		if nombre.nocasecmp_to(carpeta)==0: return false
	var destino := base.path_join(nombre)
	return not DirAccess.dir_exists_absolute(destino) and not FileAccess.file_exists(destino)

# Analizar el contenido sin crear carpetas ni extraer archivos.
static func revisar(base: String,z: ZIPReader) -> Dictionary:
	var archivos := z.get_files()
	if archivos.is_empty(): return {}
	var original := archivos[0].get_slice("/",0)
	if not nombre_valido(original) or original in CARPETAS: return {}
	var indice := original+"/historia.json"
	if archivos.count(indice)!=1: return {}
	var meta = JSON.parse_string(z.read_file(indice).get_string_from_utf8())
	if not meta is Dictionary or meta.get("arcanum")!=1 or not Identidades.validar(meta.get("recursos",{})): return {}
	if not Reglas.validar(meta.get("reglas",{})): return {}
	if not Encuentro.biblioteca(meta.get("encuentros",{})): return {}
	var registro: Dictionary = meta.get("recursos",{})
	if not Etiquetas.validar(meta.get("etiquetas",{}),registro): return {}
	var vistos := {}
	var contenido := {}
	for k in CARPETAS: contenido[k] = PackedStringArray()
	var catalogo := {"maps":{},"actors":{}}
	var partidas := []
	for ruta in archivos:
		if ruta==indice or ruta.ends_with("/"): continue
		var partes := ruta.split("/")
		if partes.size()!=3 or partes[0]!=original or partes[1] not in CARPETAS or not permitido(partes[1],partes[2]): return {}
		if vistos.has(ruta.to_lower()) or vistos.size()>=2000: return {}
		vistos[ruta.to_lower()] = true
		var categoria := partes[1]
		var archivo := partes[2]
		if archivo.ends_with(".archivado"): continue
		if archivo.ends_with(".json"):
			if categoria=="Mapas": continue
			var lector := JSON.new()
			if lector.parse(z.read_file(ruta).get_string_from_utf8())!=OK: return {}
			if categoria=="Personajes":
				if validar_plantilla(lector.data).is_empty(): return {}
				continue
			var d = lector.data
			if not d is Dictionary or d.get("historia")!=original: return {}
			partidas.append(d)
			contenido[categoria].append(str(d.get("nombre","Partida"))+" · "+archivo)
			continue
		contenido[categoria].append(archivo)
		if categoria in ["Mapas","Personajes"]:
			var k := "maps" if categoria=="Mapas" else "actors"
			var canonico := Identidades.nombre_registrado(registro,k,archivo)
			catalogo[k][canonico] = true
			if registro.get(k,{}).has(canonico): catalogo[k][registro[k][canonico]] = true
	var validador = Partidas.new(catalogo)
	for d in partidas:
		if not validador.valida(d): return {}
	var sugerido := original
	var n := 1
	while not disponible(base,sugerido):
		n += 1
		sugerido = original.left(55)+" (%d)"%n
	return {"original":original,"sugerido":sugerido,"contenido":contenido,"meta":meta}

static func previsualizar(base: String,path: String) -> Dictionary:
	if not tamanos(path): return {}
	var z := ZIPReader.new()
	if z.open(path)!=OK: return {}
	var firma := FileAccess.get_sha256(path)
	var info := revisar(base,z)
	z.close()
	if info.is_empty() or firma=="" or firma!=FileAccess.get_sha256(path): return {}
	info.firma = firma
	info.path = path
	return info

static func importar(base: String,path: String,elegido := "",firma := "") -> String:
	if not tamanos(path) or (firma!="" and firma!=FileAccess.get_sha256(path)): return ""
	var z := ZIPReader.new()
	if z.open(path)!=OK: return ""
	var info := revisar(base,z)
	if info.is_empty(): return ""
	var nombre: String = info.sugerido if elegido=="" else elegido
	if not disponible(base,nombre): return ""
	var original: String = info.original
	var indice := original+"/historia.json"
	var meta: Dictionary = info.meta
	var archivos := z.get_files()
	var tmp := base.path_join(".importando_"+str(Time.get_ticks_usec()))
	if not preparar(tmp): return ""
	if meta.has("reglas") and not escribir_json(tmp.path_join(Reglas.ARCHIVO),meta.reglas): return ""
	if meta.has("encuentros") and not escribir_json(tmp.path_join(Encuentro.ARCHIVO),meta.encuentros): return ""
	if meta.has("recursos") and not escribir_json(tmp.path_join(Identidades.ARCHIVO),meta.recursos): return ""
	if meta.has("etiquetas") and not escribir_json(tmp.path_join(Etiquetas.ARCHIVO),meta.etiquetas): return ""
	for ruta in archivos:
		if ruta==indice or ruta.ends_with("/"): continue
		var salida := tmp.path_join(ruta.trim_prefix(original+"/"))
		var bytes := z.read_file(ruta)
		if bytes.is_empty() and not salida.ends_with(".archivado"): return ""
		var f := FileAccess.open(salida,FileAccess.WRITE)
		if not f: return ""
		f.store_buffer(bytes)
		f.close()
		if ruta.get_slice("/",1)=="Personajes" and salida.ends_with(".json") and leer_plantilla(salida).is_empty(): return ""
	z.close()
	for archivo in DirAccess.get_files_at(tmp.path_join("Partidas")):
		var ruta := tmp.path_join("Partidas").path_join(archivo)
		var d = JSON.parse_string(FileAccess.get_file_as_string(ruta))
		if not Partidas.validar_portatil(d,original,tmp): return ""
		if nombre!=original:
			d.historia = nombre
			if not escribir_json(ruta,d): return ""
	var origen := ProjectSettings.globalize_path(tmp)
	var destino := ProjectSettings.globalize_path(base.path_join(nombre))
	for intento in 5:
		if not disponible(base,nombre): return ""
		if DirAccess.rename_absolute(origen,destino)==OK: return nombre
		OS.delay_msec(80)
	return ""
