extends RefCounted

const Partidas = preload("res://partidas.gd")
const INTERVALOS := [0,1,2,5,10]
var m
var minutos := 5
var pendiente := false
var nombres := {}
var transcurrido := 0.0
var ruta := ""
var frecuencia := OptionButton.new()
var lista := OptionButton.new()
var estado: Label
var recuperar: Button
var descartar: Button

func construir(mesa,panel: Control) -> void:
	m = mesa
	var fila = m.fila(panel)
	m.ui.etiqueta(fila,"Autoguardado",14,m.ORO)
	for n in INTERVALOS:
		frecuencia.add_item("Desactivado" if n==0 else "%d min"%n,n)
	fila.add_child(frecuencia)
	m.expandir(frecuencia)
	frecuencia.item_selected.connect(func(i): configurar(INTERVALOS[i]))
	estado = m.ui.ayuda(panel,"")
	lista.fit_to_longest_item = false
	panel.add_child(lista)
	var acciones = m.fila(panel)
	recuperar = m.boton(acciones,"Recuperar copia",solicitar)
	descartar = m.boton(acciones,"Descartar",pedir_descarte)
	lista.item_selected.connect(func(_i): botones())

func ajustes() -> String:
	return m.biblioteca.base.path_join("autoguardado.json")

func iniciar() -> void:
	if m.biblioteca.base!="":
		var lector := JSON.new()
		if FileAccess.file_exists(ajustes()) and lector.parse(FileAccess.get_file_as_string(ajustes()))==OK:
			if lector.data is Dictionary and preload("res://combate.gd").entero(lector.data.get("minutos"),0,10) and int(lector.data.minutos) in INTERVALOS:
				minutos = int(lector.data.minutos)
	frecuencia.select(INTERVALOS.find(minutos))
	refrescar()
	if m.biblioteca.base=="": return
	for i in m.campanas.item_count:
		var historia: String = m.campanas.get_item_text(i)
		if not copias(historia).is_empty():
			m.aviso.text = "Copia disponible en Partida · "+historia+" · Recuperar copia"
			break

func configurar(n: int) -> void:
	if n not in INTERVALOS: return
	if m.biblioteca.base!="" and not preload("res://paquete.gd").escribir_json(ajustes(),{"minutos":n}):
		frecuencia.select(INTERVALOS.find(minutos))
		estado.text = "No se pudo guardar la frecuencia."
		return
	minutos = n
	frecuencia.select(INTERVALOS.find(n))
	transcurrido = 0
	refrescar()

func reiniciar() -> void:
	ruta = ""
	transcurrido = 0
	pendiente = false
	refrescar()

func carpeta(historia: String) -> String:
	return m.biblioteca.base.path_join(historia).path_join("Partidas/.recuperacion")

func avanzar(delta: float) -> void:
	if not pendiente or minutos==0 or m.biblioteca.base=="" or m.red.cliente!=null: return
	transcurrido += delta
	if transcurrido<minutos*60 or m.arrastre or m.confirmar.visible: return
	transcurrido = 0
	# La biblioteca puede mostrar otra historia mientras la mesa sigue abierta.
	var historia: String = m.datos.get("historia","")
	if historia=="" or m.biblioteca.buscar_historia(historia)<0: return
	var archivos = Partidas.new(m.catalogo)
	var dir := carpeta(historia)
	if ruta=="": ruta = dir.path_join(Crypto.new().generate_random_bytes(16).hex_encode()+".json")
	if ruta.get_base_dir()!=dir or not archivos.seleccionar(m.biblioteca.base,historia) or DirAccess.make_dir_recursive_absolute(dir)!=OK or not archivos.escribir(ruta,m.datos,true):
		estado.text = "Falló la copia automática. Se volverá a intentar."
		m.aviso.text = estado.text
		return
	pendiente = false
	nombres[ruta] = m.datos.get("nombre","Sin nombre")
	if historia==m.biblioteca.historia: refrescar()
	estado.text = "Copia local · "+historia+" · "+Time.get_time_string_from_system()

func copias(historia: String) -> Array:
	var dir := carpeta(historia)
	var entradas := []
	if not DirAccess.dir_exists_absolute(dir): return entradas
	for archivo in DirAccess.get_files_at(dir):
		var base := archivo.trim_suffix(".bak")
		var clave := base.trim_suffix(".json")
		if not base.ends_with(".json") or clave.length()!=32 or not clave.is_valid_hex_number(): continue
		var path := dir.path_join(base)
		if archivo!=base and FileAccess.file_exists(path): continue
		entradas.append({"ruta":path,"fecha":FileAccess.get_modified_time(dir.path_join(archivo))})
	entradas.sort_custom(func(a,b): return a.fecha>b.fecha)
	return entradas

func leer(path: String) -> Dictionary:
	var d: Dictionary = m.archivos.leer(path)
	if d.is_empty(): d = m.archivos.leer(path+".bak")
	return d

func refrescar() -> void:
	if estado==null: return
	var anterior := seleccion()
	lista.clear()
	if m.biblioteca.base!="":
		for entrada in copias(m.biblioteca.historia):
			var fecha := Time.get_datetime_string_from_unix_time(entrada.fecha+Time.get_time_zone_from_system().bias*60,true)
			var nombre: String = nombres.get(entrada.ruta,"")
			if nombre=="":
				var d := leer(entrada.ruta)
				nombre = "No disponible" if d.is_empty() else d.get("nombre","Sin nombre")
				if not d.is_empty(): nombres[entrada.ruta] = nombre
			lista.add_item(fecha+" · "+nombre)
			lista.set_item_metadata(lista.item_count-1,entrada.ruta)
			if anterior==entrada.ruta: lista.select(lista.item_count-1)
	lista.visible = lista.item_count>0
	recuperar.get_parent().visible = lista.visible
	estado.text = "Recuperá una copia como partida nueva." if lista.visible else ("Copia local independiente del guardado manual." if minutos else "Solo guardado manual.")
	botones()

func seleccion() -> String:
	return lista.get_item_metadata(lista.selected) if lista.selected>=0 else ""

func botones() -> void:
	descartar.disabled = seleccion()==ruta or seleccion()==""
	recuperar.disabled = descartar.disabled

func solicitar() -> void:
	var path := seleccion()
	if path=="" or path==ruta: return
	var d := leer(path)
	if d.is_empty():
		estado.text = "No se pudo leer la copia. Revisá los recursos faltantes en Biblioteca."
		return
	m.preguntar("Descartar cambios y abrir la copia como partida nueva",restaurar.bind(path,d),m.cambios)

func restaurar(path: String,d: Dictionary) -> void:
	var respaldo: bool = m.archivos.leer(path).is_empty()
	if not m.abrir(d.mapa,d): return
	ruta = path
	m.cambios = true
	pendiente = false
	m.ui.info()
	botones()
	m.aviso.text = ("Respaldo anterior recuperado" if respaldo else "Copia recuperada")+" · Guardala con un nombre nuevo."

func pedir_descarte() -> void:
	var path := seleccion()
	if path!="" and path!=ruta:
		m.preguntar("Eliminar definitivamente esta copia automática y su respaldo",eliminar.bind(path),true)

func eliminar(path: String) -> void:
	nombres.erase(path)
	var error := false
	for sufijo in [".tmp",".bak",""]:
		if FileAccess.file_exists(path+sufijo) and DirAccess.remove_absolute(path+sufijo)!=OK: error = true
	refrescar()
	if error: estado.text = "No se pudo quitar toda la copia automática."

func completar() -> void:
	var anterior := ruta
	ruta = ""
	transcurrido = 0
	if anterior!="": eliminar(anterior)
