extends RefCounted

const Efectos = preload("res://efectos.gd")
const Identidades = preload("res://identidades.gd")
const Historial = preload("res://historial_archivos.gd")
var catalogo: Dictionary
var base: String
var historia := ""

func seleccionar(raiz: String,nombre: String) -> bool:
	historia = nombre
	var dir := raiz.path_join(nombre).path_join("Partidas")
	base = dir.path_join("mesa_")
	return DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))==OK

# Los identificadores del catálogo cambian al importar una historia con otro nombre.
func convertir(d: Dictionary, guardar_en_disco: bool) -> Dictionary:
	var claves := {"maps":{}, "actors":{}}
	for grupo in claves:
		for id in catalogo[grupo]:
			var item = catalogo[grupo][id]
			if item.get("historia","")!=historia: continue
			var archivo: String = item.path.get_file()
			var uid: String = item.get("uid",archivo)
			if guardar_en_disco: claves[grupo][id] = uid
			else:
				claves[grupo][archivo] = id
				claves[grupo][uid] = id
	var copia := d.duplicate()
	copia.historia = historia
	copia.mapa = claves.maps.get(d.mapa,"")
	copia.escenas = {}
	for id in d.escenas:
		if not claves.maps.has(id) or copia.escenas.has(claves.maps[id]): return {}
		var e: Dictionary = d.escenas[id].duplicate(true)
		for f in e.fichas:
			if not claves.actors.has(f.id): return {}
			f.id = claves.actors[f.id]
		for paso in e.get("pasos",[]):
			if not claves.maps.has(paso.destino): return {}
			paso.destino = claves.maps[paso.destino]
		for lugar in e.get("lugares",[]):
			if lugar.destino=="": continue
			if not claves.maps.has(lugar.destino): return {}
			lugar.destino = claves.maps[lugar.destino]
		copia.escenas[claves.maps[id]] = e
	return copia

static func validar_portatil(d: Variant,nombre: String,dir: String) -> bool:
	if not d is Dictionary or d.get("historia")!=nombre: return false
	var registro = Identidades.leer(dir)
	if registro==null: return false
	var indice := {"maps":{}, "actors":{}}
	for grupo in indice:
		for archivo in DirAccess.get_files_at(dir.path_join("Mapas" if grupo=="maps" else "Personajes")):
			if not Identidades.valido(grupo,archivo): continue
			var canonico := Identidades.nombre_registrado(registro,grupo,archivo)
			indice[grupo][canonico] = true
			var uid: String = registro.get(grupo,{}).get(canonico,"")
			if uid!="": indice[grupo][uid] = true
	return load("res://partidas.gd").new(indice).valida(d)

func _init(datos: Dictionary, ruta := "user://mesa_") -> void:
	catalogo = datos
	base = ruta

func numero(n: Variant, maximo: float) -> bool:
	return (n is float or n is int) and n >= 0 and n <= maximo

func valida(d: Variant) -> bool:
	if not d is Dictionary or d.get("version") != 1 or not d.get("escenas") is Dictionary:
		return false
	if not preload("res://permisos.gd").valida(d): return false
	if d.has("diario") and not preload("res://diario.gd").valida(d.diario): return false
	if d.has("nombre") and (not d.nombre is String or d.nombre.strip_edges()=="" or d.nombre.length()>80 or d.nombre.contains("\n") or d.nombre.contains("\r")): return false
	if not d.get("mapa") is String or not d.escenas.has(d.mapa):
		return false
	for id in d.escenas:
		var e = d.escenas[id]
		if not catalogo.maps.has(id) or not e is Dictionary or not e.get("fichas") is Array:
			return false
		if not preload("res://viajes.gd").valida(e,id,catalogo.maps): return false
		if not preload("res://encuentro.gd").valida_escena(e): return false
		if not preload("res://eventos.gd").valido(e): return false
		if e.has("evento_luces"):
			var evento = e.evento_luces
			if not evento is Dictionary or not preload("res://combate.gd").entero(evento.get("ronda"),1,9999): return false
			if not evento.get("ejecutado") is bool or not evento.get("suspendido") is bool: return false
		if not preload("res://mezcla.gd").valida(e): return false
		if not preload("res://cronicas.gd").valida(e): return false
		if not preload("res://capas.gd").valida(e) or not preload("res://areas.gd").valida(e): return false
		if not e.get("rejilla") is bool:
			return false
		if e.has("cofres"):
			if not e.cofres is Array or e.cofres.size()>200: return false
			for c in e.cofres:
				if not contenedor(c) or not c.get("nombre") is String or c.nombre.length()>80: return false
				if not Efectos.valido(c): return false
				if not numero(c.get("x"),1) or not numero(c.get("y"),1): return false
		if e.has("reserva") and not contenedor(e.reserva): return false
		if e.has("cuadricula") and not preload("res://cuadricula.gd").valida(e.cuadricula):
			return false
		if e.has("niebla") and not preload("res://niebla.gd").valida(e.niebla):
			return false
		if e.has("luz") and not preload("res://iluminacion.gd").valida(e.luz):
			return false
		if e.has("combate") and not preload("res://combate.gd").valido(e.combate,e.fichas.size()):
			return false
		for f in e.fichas:
			if f is Dictionary and f.has("hoja") and not preload("res://hoja.gd").valida(f.hoja): return false
			if not f is Dictionary or not f.get("id") is String or not catalogo.actors.has(f.id):
				return false
			if not Efectos.valido(f): return false
			if f.has("tipo") and f.tipo not in ["PC","NPC"]: return false
			if f.has("recursos") and not preload("res://recursos.gd").valido(f.recursos,e.fichas.size()):
				return false
			if not numero(f.get("x"), 1) or not numero(f.get("y"), 1) or not numero(f.get("pg"), 9999):
				return false
			if f.has("estado") and not preload("res://estados.gd").valido(f.estado,int(f.pg),e.fichas.size()): return false
			if f.get("estado",{}).has("capa") and preload("res://equipo.gd").buscar(f,"capa")<0: return false
			if f.has("personalizado"):
				var a = f.personalizado
				if not a is Dictionary or not preload("res://combate.gd").entero(a.get("bono"),-30,50): return false
				if not preload("res://combate.gd").entero(a.get("tipo",12),0,12): return false
				if not a.get("dano") is String or a.dano.length()>16 or preload("res://combate.gd").formula(a.dano).is_empty(): return false
	return true

func contenedor(c: Variant) -> bool:
	if not c is Dictionary or not preload("res://combate.gd").entero(c.get("oro"),0,999999): return false
	if not c.get("items") is Array or c.items.size()>200: return false
	for a in c.items:
		if not a is Array or a.size() not in [2,3] or not a[0] is String or a[0].length()>120: return false
		if not preload("res://combate.gd").entero(a[1],1,9999): return false
		if a.size()==3 and (not a[2] is String or preload("res://equipo.gd").tipo(a[2])==""): return false
	return true

func leer(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK:
		return {}
	if historia.is_empty(): return parser.data if valida(parser.data) else {}
	if not validar_portatil(parser.data,historia,base.get_base_dir().get_base_dir()): return {}
	var d := convertir(parser.data,false)
	return d if valida(d) else {}

# Diagnóstico de solo lectura. Una partida corrupta no se presenta como recuperable.
func faltante(path: String,registro: Dictionary) -> Dictionary:
	if historia=="" or registro.is_empty(): return {}
	if not FileAccess.file_exists(path): path += ".bak"
	if not FileAccess.file_exists(path): return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK: return {}
	var d = parser.data
	if not d is Dictionary or d.get("historia")!=historia: return {}
	var indice := {"maps":{}, "actors":{}}
	for k in indice:
		for n in registro.get(k,{}):
			indice[k][n] = n
			indice[k][registro[k][n]] = n
	if not load("res://partidas.gd").new(indice).valida(d): return {}
	var dir := base.get_base_dir().get_base_dir()
	for mapa in d.escenas:
		var n: String = indice.maps[mapa]
		if not FileAccess.file_exists(dir.path_join("Mapas").path_join(n)):
			return {"nombre":d.get("nombre",""),"recurso":["maps",n]}
		for lugar in d.escenas[mapa].get("lugares",[]):
			if lugar.destino=="": continue
			var archivo: String = indice.maps[lugar.destino]
			if not FileAccess.file_exists(dir.path_join("Mapas").path_join(archivo)):
				return {"nombre":d.get("nombre",""),"recurso":["maps",archivo]}
		for f in d.escenas[mapa].fichas:
			n = indice.actors[f.id]
			if not FileAccess.file_exists(dir.path_join("Personajes").path_join(n)):
				return {"nombre":d.get("nombre",""),"recurso":["actors",n]}
	return {}

func ruta(slot: int) -> String:
	return base + str(slot) + ".json"

static func identificador(archivo: String,prefijo := "mesa_") -> int:
	var s := archivo.trim_prefix(prefijo).trim_suffix(".json")
	if not s.is_valid_int(): return 0
	var n := s.to_int()
	return n if n>0 and archivo==prefijo+str(n)+".json" else 0

func listar() -> Array[int]:
	var ids: Array[int] = []
	var dir := base.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir): return ids
	for archivo in DirAccess.get_files_at(dir):
		var n := identificador(archivo.trim_suffix(".bak"),base.get_file())
		if n and (not archivo.ends_with(".bak") or not FileAccess.file_exists(ruta(n))): ids.append(n)
	ids.sort()
	return ids

func libre() -> int:
	var n := 1
	var ocupados := listar()
	while n in ocupados or (historia!="" and FileAccess.file_exists(Historial.mapa(self,n))):
		n += 1
	return n

func eliminar(n: int) -> bool:
	if n<=0: return false
	if not Historial.raiz_segura(self): return false
	var path := ruta(n)
	var bak := path+".bak"
	if not FileAccess.file_exists(path) and not FileAccess.file_exists(bak): return false
	var dir := base.get_base_dir().path_join(".papelera").path_join(str(n))
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))!=OK: return false
	var destino := dir.path_join(str(Time.get_unix_time_from_system())+".json")
	if FileAccess.file_exists(destino) or FileAccess.file_exists(destino+".bak") or FileAccess.file_exists(destino+".historial"): return false
	if not Historial.mover_mapa(Historial.mapa(self,n),destino+".historial"): return false
	if FileAccess.file_exists(bak) and DirAccess.rename_absolute(bak,destino+".bak")!=OK:
		Historial.mover_mapa(destino+".historial",Historial.mapa(self,n))
		return false
	if FileAccess.file_exists(path) and DirAccess.rename_absolute(path,destino)!=OK:
		if FileAccess.file_exists(destino+".bak"): DirAccess.rename_absolute(destino+".bak",bak)
		Historial.mover_mapa(destino+".historial",Historial.mapa(self,n))
		return false
	return true

func cargar(slot: int) -> Dictionary:
	var path := ruta(slot)
	return leer_con_respaldo(path)

func leer_con_respaldo(path: String) -> Dictionary:
	var d := leer(path)
	if d.is_empty() and not FileAccess.file_exists(path):
		return leer(path + ".bak")
	return d

func papelera() -> Array[Dictionary]:
	var raiz := base.get_base_dir().path_join(".papelera")
	var entradas: Array[Dictionary] = []
	if not DirAccess.dir_exists_absolute(raiz): return entradas
	for carpeta in DirAccess.get_directories_at(raiz):
		if not carpeta.is_valid_int() or carpeta.to_int()<=0: continue
		var dir := raiz.path_join(carpeta)
		for archivo in DirAccess.get_files_at(dir):
			var path := dir.path_join(archivo.trim_suffix(".bak"))
			if not path.ends_with(".json"): continue
			if archivo.ends_with(".bak") and FileAccess.file_exists(path): continue
			var instante := path.get_file().trim_suffix(".json")
			if not instante.is_valid_float(): continue
			var d := leer_con_respaldo(path)
			entradas.append({"path":path,"fecha":instante.to_float(),"nombre":d.get("nombre","Partida "+carpeta),"valida":not d.is_empty()})
	entradas.sort_custom(func(a,b): return a.fecha>b.fecha)
	return entradas

func en_papelera(path: String) -> bool:
	for entrada in papelera():
		if entrada.path==path: return true
	return false

func destruir(path: String) -> bool:
	if not en_papelera(path): return false
	if not Historial.borrar_papelera(self,path): return false
	for archivo in [path+".bak",path]:
		if FileAccess.file_exists(archivo) and DirAccess.remove_absolute(archivo)!=OK: return false
	return true

func restaurar(path: String,nombre: String) -> int:
	if not en_papelera(path): return 0
	if not Historial.raiz_segura(self): return 0
	var d := leer_con_respaldo(path)
	if d.is_empty(): return 0
	var n := libre()
	var destino := ruta(n)
	d.nombre = nombre
	if not guardar(n,d): return 0
	if not Historial.mover_mapa(path+".historial",Historial.mapa(self,n)):
		DirAccess.remove_absolute(destino)
		return 0
	var original := path if FileAccess.file_exists(path) else path+".bak"
	var respaldo := original==path and FileAccess.file_exists(path+".bak")
	if respaldo and DirAccess.rename_absolute(path+".bak",destino+".bak")!=OK:
		Historial.mover_mapa(Historial.mapa(self,n),path+".historial")
		DirAccess.remove_absolute(destino)
		return 0
	if DirAccess.remove_absolute(original)!=OK:
		if respaldo: DirAccess.rename_absolute(destino+".bak",path+".bak")
		Historial.mover_mapa(Historial.mapa(self,n),path+".historial")
		DirAccess.remove_absolute(destino)
		return 0
	return n

func guardar(slot: int, datos: Dictionary) -> bool:
	if historia=="":
		return escribir(ruta(slot),datos)
	if slot<=0 or not valida(datos) or datos.get("historia",historia)!=historia: return false
	if not Historial.capturar(self,slot): return false
	if not escribir(ruta(slot),datos): return false
	Historial.podar(self,slot)
	return true

func escribir(path: String,datos: Dictionary,recuperacion := false) -> bool:
	var tmp := path + ".tmp"
	var bak := path + ".bak"
	if not valida(datos):
		return false
	if historia!="":
		if datos.get("historia",historia)!=historia: return false
		datos = convertir(datos,true)
		if datos.is_empty(): return false
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(datos))
	file.close()
	if leer(tmp).is_empty():
		return false
	if FileAccess.file_exists(path):
		if leer(path).is_empty():
			# Solo sustituir una copia automática dañada si el respaldo sigue legible.
			if not recuperacion or leer(bak).is_empty(): return false
			return DirAccess.rename_absolute(tmp,path)==OK
		if FileAccess.file_exists(bak) and DirAccess.remove_absolute(bak) != OK:
			return false
		if DirAccess.rename_absolute(path, bak) != OK:
			return false
	if DirAccess.rename_absolute(tmp, path) == OK:
		return true
	if FileAccess.file_exists(bak) and DirAccess.rename_absolute(bak, path) != OK:
		push_error("No se pudo restaurar " + bak)
	return false
