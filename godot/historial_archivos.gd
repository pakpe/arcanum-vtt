extends RefCounted

const LIMITE := 20

static func raiz(p) -> String:
	return p.base.get_base_dir().path_join(".historial")

static func mapa(p,n: int) -> String:
	return raiz(p).path_join("slot_"+str(n)+".id")

static func raiz_segura(p) -> bool:
	var d := DirAccess.open(p.base.get_base_dir())
	return d!=null and not d.is_link(".historial")

static func id_valido(id: String) -> bool:
	return id.length()==32 and id==id.to_lower() and id.is_valid_hex_number()

static func id_archivo(path: String) -> String:
	if not FileAccess.file_exists(path): return ""
	var dir := DirAccess.open(path.get_base_dir())
	if dir==null or dir.is_link(path.get_file()): return ""
	var id := FileAccess.get_file_as_string(path)
	return id if id_valido(id) else ""

static func crear_mapa(p,n: int) -> String:
	if not raiz_segura(p): return ""
	var archivo := mapa(p,n)
	if FileAccess.file_exists(archivo): return id_archivo(archivo)
	var dir := raiz(p)
	if DirAccess.make_dir_recursive_absolute(dir)!=OK: return ""
	var id := Crypto.new().generate_random_bytes(16).hex_encode()
	while DirAccess.dir_exists_absolute(dir.path_join(id)): id = Crypto.new().generate_random_bytes(16).hex_encode()
	var tmp := archivo+".tmp"
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if f==null: return ""
	f.store_string(id)
	f.close()
	if FileAccess.get_file_as_string(tmp)!=id or DirAccess.rename_absolute(tmp,archivo)!=OK: return ""
	return id

static func nombre_valido(nombre: String) -> bool:
	if not nombre.ends_with(".json"): return false
	var partes := nombre.trim_suffix(".json").split("_")
	return partes.size()==2 and partes[0].length()==20 and partes[0].is_valid_int() and id_valido(partes[1])

static func capturar(p,n: int) -> bool:
	var origen: String = p.ruta(n)
	if not FileAccess.file_exists(origen):
		origen += ".bak"
		if not FileAccess.file_exists(origen): return not FileAccess.file_exists(mapa(p,n))
	if p.leer(origen).is_empty(): return false
	var hash := FileAccess.get_sha256(origen)
	var bytes := FileAccess.get_file_as_bytes(origen)
	if hash=="" or bytes.is_empty() or FileAccess.get_sha256(origen)!=hash: return false
	var id := crear_mapa(p,n)
	if id=="": return false
	var dir := raiz(p).path_join(id)
	var raiz_dir := DirAccess.open(raiz(p))
	if raiz_dir==null or raiz_dir.is_link(id): return false
	if DirAccess.make_dir_recursive_absolute(dir)!=OK: return false
	var nombre := "%020d_%s.json" % [int(Time.get_unix_time_from_system()*1000000.0),Crypto.new().generate_random_bytes(16).hex_encode()]
	var path := dir.path_join(nombre)
	var tmp := path+".tmp"
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if f==null: return false
	f.store_buffer(bytes)
	f.close()
	if FileAccess.get_sha256(tmp)!=hash or p.leer(tmp).is_empty() or FileAccess.get_sha256(origen)!=hash: return false
	return DirAccess.rename_absolute(tmp,path)==OK

static func listar(p,n: int) -> Array[Dictionary]:
	var resultado: Array[Dictionary] = []
	if not raiz_segura(p): return resultado
	var id := id_archivo(mapa(p,n))
	if id=="": return resultado
	var dir := raiz(p).path_join(id)
	var raiz_dir := DirAccess.open(raiz(p))
	if raiz_dir==null or raiz_dir.is_link(id): return resultado
	if not DirAccess.dir_exists_absolute(dir): return resultado
	var carpeta := DirAccess.open(dir)
	if carpeta==null: return resultado
	for archivo in DirAccess.get_files_at(dir):
		if not nombre_valido(archivo) or carpeta.is_link(archivo): continue
		resultado.append({"ruta":dir.path_join(archivo),"fecha":archivo.get_slice("_",0).to_int()/1000000.0})
	resultado.sort_custom(func(a,b): return a.ruta>b.ruta)
	return resultado

static func podar(p,n: int) -> void:
	var entradas := listar(p,n)
	for i in range(LIMITE,entradas.size()):
		if DirAccess.remove_absolute(entradas[i].ruta)!=OK:
			push_warning("No se pudo retirar una versión antigua del historial.")

static func mover_mapa(origen: String,destino: String) -> bool:
	if FileAccess.file_exists(destino): return false
	if not FileAccess.file_exists(origen): return true
	if id_archivo(origen)=="": return false
	return DirAccess.rename_absolute(origen,destino)==OK

static func borrar_papelera(p,path: String) -> bool:
	var archivo := path+".historial"
	if not FileAccess.file_exists(archivo): return true
	var id := id_archivo(archivo)
	if id=="": return false
	if not raiz_segura(p): return false
	var root := raiz(p)
	var parent := DirAccess.open(root)
	if parent==null or parent.is_link(id): return false
	var dir := root.path_join(id)
	if DirAccess.dir_exists_absolute(dir):
		var d := DirAccess.open(dir)
		if d==null or not DirAccess.get_directories_at(dir).is_empty(): return false
		for nombre in DirAccess.get_files_at(dir):
			if d.is_link(nombre) or not nombre_valido(nombre.trim_suffix(".tmp")): return false
		for nombre in DirAccess.get_files_at(dir):
			if DirAccess.remove_absolute(dir.path_join(nombre))!=OK: return false
		if DirAccess.remove_absolute(dir)!=OK: return false
	return DirAccess.remove_absolute(archivo)==OK
