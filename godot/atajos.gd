extends AcceptDialog

const ACCIONES := {"buscar":"Buscador global","guardar":"Guardar partida","encuadrar":"Encuadrar mapa","pantalla":"Pantalla completa","biblioteca":"Abrir biblioteca","diario":"Abrir diario","copiar":"Copiar selección","pegar":"Pegar selección","duplicar":"Duplicar fichas","deshacer":"Deshacer","rehacer":"Rehacer"}
const PREDETERMINADOS := {
	"buscar":{"tecla":KEY_K,"ctrl":true,"shift":false},
	"guardar":{"tecla":KEY_S,"ctrl":true,"shift":false},
	"encuadrar":{"tecla":KEY_F,"ctrl":false,"shift":false},
	"pantalla":{"tecla":KEY_F11,"ctrl":false,"shift":false},
	"biblioteca":{"tecla":KEY_B,"ctrl":true,"shift":false},
	"diario":{"tecla":KEY_J,"ctrl":true,"shift":false},
	"copiar":{"tecla":KEY_C,"ctrl":true,"shift":false},
	"pegar":{"tecla":KEY_V,"ctrl":true,"shift":false},
	"duplicar":{"tecla":KEY_D,"ctrl":true,"shift":false},
	"deshacer":{"tecla":KEY_Z,"ctrl":true,"shift":false},
	"rehacer":{"tecla":KEY_Y,"ctrl":true,"shift":false}
}
const RESERVADAS := [KEY_A,KEY_X]
var m
var asignaciones := PREDETERMINADOS.duplicate(true)
var esperando := ""
var botones := {}
var mensaje: Label

func construir(mesa,panel: Control) -> void:
	m = mesa
	hide()
	transient = true
	exclusive = true
	title = "Configurar atajos"
	ok_button_text = "Cerrar"
	min_size = Vector2i(540,420)
	close_requested.connect(cancelar_captura)
	visibility_changed.connect(func():
		if not visible: cancelar_captura())
	var contenido := VBoxContainer.new()
	add_child(contenido)
	var ayuda: Label = m.ui.ayuda(contenido,"Elegí una acción y pulsá Ctrl+letra o una tecla F.\nEsc cancela; Ctrl+Mayús+Z también rehace.")
	ayuda.autowrap_mode = TextServer.AUTOWRAP_OFF
	ayuda.clip_text = true
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 300
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	contenido.add_child(scroll)
	var filas := VBoxContainer.new()
	scroll.add_child(filas)
	m.expandir(filas)
	for id in ACCIONES:
		var fila = m.fila(filas)
		m.expandir(m.ui.etiqueta(fila,ACCIONES[id],14))
		var boton: Button = m.boton(fila,"",esperar.bind(id))
		boton.custom_minimum_size.x = 150
		botones[id] = boton
	m.boton(contenido,"Restablecer valores iniciales",restablecer)
	mensaje = m.ui.ayuda(contenido,"")
	mensaje.autowrap_mode = TextServer.AUTOWRAP_OFF
	mensaje.clip_text = true
	m.boton(panel,"Configurar atajos…",abrir)
	actualizar()

func ruta() -> String:
	return m.biblioteca.base.path_join("atajos.json") if m.biblioteca.base!="" else ""

static func permitido(a: Dictionary,id := "") -> bool:
	if not a.get("tecla") is int and not a.get("tecla") is float: return false
	if not a.get("ctrl") is bool or not a.get("shift") is bool: return false
	if not is_finite(float(a.tecla)): return false
	var k := int(a.tecla)
	if float(a.tecla)!=float(k): return false
	if a.ctrl: return k>=KEY_A and k<=KEY_Z and k not in RESERVADAS and not (a.shift and k==KEY_Z)
	return not a.shift and ((k==KEY_F and id=="encuadrar") or (k>=KEY_F1 and k<=KEY_F12))

static func validar(d: Variant) -> bool:
	if not d is Dictionary or d.get("version")!=1 or not d.get("atajos") is Dictionary: return false
	if d.atajos.size()!=ACCIONES.size(): return false
	var usadas := {}
	for id in ACCIONES:
		var a = d.atajos.get(id)
		if not a is Dictionary or not permitido(a,id): return false
		var clave := "%s:%s:%s" % [int(a.tecla),a.ctrl,a.shift]
		if usadas.has(clave): return false
		usadas[clave] = true
	return true

func iniciar() -> void:
	var path := ruta()
	if path=="" or not FileAccess.file_exists(path): return
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK or not validar(parser.data):
		m.aviso.text = "No se pudieron leer los atajos; se usan los valores iniciales."
		return
	asignaciones = parser.data.atajos.duplicate(true)
	actualizar()

func guardar(datos: Dictionary) -> bool:
	var path := ruta()
	if path=="": return true
	if DirAccess.make_dir_recursive_absolute(path.get_base_dir())!=OK: return false
	var tmp := path+".tmp"
	var bak := path+".bak"
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if f==null: return false
	var contenido := JSON.stringify({"version":1,"atajos":datos})
	f.store_string(contenido)
	f.close()
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(tmp))!=OK or not validar(parser.data): return false
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(bak) and DirAccess.remove_absolute(bak)!=OK: return false
		if DirAccess.rename_absolute(path,bak)!=OK: return false
	if DirAccess.rename_absolute(tmp,path)==OK: return true
	if FileAccess.file_exists(bak): DirAccess.rename_absolute(bak,path)
	return false

func descripcion(a: Dictionary) -> String:
	var prefijo := ("Ctrl+" if a.ctrl else "") + ("Mayús+" if a.shift else "")
	return prefijo+OS.get_keycode_string(int(a.tecla))

func actualizar() -> void:
	for id in botones:
		botones[id].text = "Pulsá una tecla…" if id==esperando else descripcion(asignaciones[id])

func abrir() -> void:
	cancelar_captura()
	mensaje.text = "Los atajos se guardan en este equipo."
	size = Vector2i(600,560)
	popup_centered(Vector2i(600,560))

func esperar(id: String) -> void:
	esperando = id
	mensaje.text = "Pulsá la nueva combinación. Esc cancela."
	actualizar()

func cancelar_captura() -> void:
	esperando = ""
	actualizar()

func _input(e: InputEvent) -> void:
	if not visible or esperando=="" or not e is InputEventKey or not e.pressed or e.echo: return
	get_viewport().set_input_as_handled()
	if e.keycode in [KEY_CTRL,KEY_SHIFT,KEY_ALT,KEY_META]: return
	if e.keycode==KEY_ESCAPE:
		cancelar_captura()
		mensaje.text = "Cambio cancelado."
		return
	asignar(esperando,e)

func asignar(id: String,e: InputEventKey) -> bool:
	if not ACCIONES.has(id) or e.alt_pressed or e.meta_pressed:
		mensaje.text = "Combinación no disponible."
		return false
	var nueva := {"tecla":int(e.keycode),"ctrl":e.ctrl_pressed,"shift":e.shift_pressed}
	if not permitido(nueva,id):
		mensaje.text = "Usá Ctrl+letra o una tecla F; esa combinación está reservada."
		return false
	for otra in ACCIONES:
		var existente: Dictionary = asignaciones[otra]
		if otra!=id and int(existente.tecla)==nueva.tecla and existente.ctrl==nueva.ctrl and existente.shift==nueva.shift:
			mensaje.text = "Ya se usa para "+ACCIONES[otra]+"."
			return false
	var copia := asignaciones.duplicate(true)
	copia[id] = nueva
	if not guardar(copia):
		mensaje.text = "No se pudo guardar el atajo; no se aplicó el cambio."
		return false
	asignaciones = copia
	esperando = ""
	actualizar()
	mensaje.text = "Atajo guardado en este equipo."
	return true

func restablecer() -> void:
	var copia := PREDETERMINADOS.duplicate(true)
	if not guardar(copia):
		mensaje.text = "No se pudieron guardar los valores iniciales."
		return
	asignaciones = copia
	cancelar_captura()
	mensaje.text = "Atajos iniciales restaurados."

func coincide(id: String,e: InputEventKey) -> bool:
	if not asignaciones.has(id) or not e.pressed or e.echo or e.alt_pressed or e.meta_pressed: return false
	if id=="rehacer" and e.ctrl_pressed and e.shift_pressed and e.keycode==KEY_Z: return true
	var a: Dictionary = asignaciones[id]
	return int(a.tecla)==e.keycode and a.ctrl==e.ctrl_pressed and a.shift==e.shift_pressed
