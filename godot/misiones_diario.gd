extends VBoxContainer

const MAX_MISIONES := 200
const MAX_OBJETIVOS := 50
const MAX_DESCRIPCION := 4000
const ESTADOS := ["activa","completada","fallida"]
const TIPOS := ["principal","secundaria"]
var m
var diario
var indice := -1
var objetivo := -1
var lista := OptionButton.new()
var nombre := LineEdit.new()
var tipo := OptionButton.new()
var estado := OptionButton.new()
var descripcion := TextEdit.new()
var objetivos := OptionButton.new()
var texto_objetivo := LineEdit.new()
var estado_objetivo := OptionButton.new()
var mensaje := Label.new()

static func valida(datos: Variant) -> bool:
	if not datos is Array or datos.size() > MAX_MISIONES: return false
	for mision in datos:
		if not mision is Dictionary: return false
		if not mision.get("nombre") is String or mision.nombre.strip_edges().is_empty() or mision.nombre.length()>80 or mision.nombre.contains("\n") or mision.nombre.contains("\r"): return false
		if not mision.get("tipo") is String or mision.tipo not in TIPOS: return false
		if not mision.get("estado") is String or mision.estado not in ESTADOS: return false
		if not mision.get("descripcion") is String or mision.descripcion.length()>MAX_DESCRIPCION: return false
		if not mision.get("objetivos") is Array or mision.objetivos.size()>MAX_OBJETIVOS: return false
		for obj in mision.objetivos:
			if not obj is Dictionary or not obj.get("texto") is String or obj.texto.strip_edges().is_empty() or obj.texto.length()>160 or obj.texto.contains("\n") or obj.texto.contains("\r"): return false
			if not obj.get("estado") is String or obj.estado not in ESTADOS: return false
	return true

func construir(mesa, panel_diario) -> void:
	m = mesa
	diario = panel_diario
	add_child(HSeparator.new())
	m.ui.etiqueta(self,"MISIONES · SOLO MÁSTER",12,m.ORO)
	lista.fit_to_longest_item = false
	lista.item_selected.connect(elegir)
	var seleccion_mision = m.ui.columnas(self,2)
	seleccion_mision.add_child(lista)
	m.expandir(lista)
	var nueva_btn = m.boton(seleccion_mision,"Nueva",nueva)
	nueva_btn.tooltip_text = "Nueva misión"
	nombre.placeholder_text = "Nombre de la misión"
	nombre.max_length = 80
	add_child(nombre)
	var fila = m.fila(self)
	for etiqueta in ["Principal","Secundaria"]: tipo.add_item(etiqueta)
	for etiqueta in ["Activa","Completada","Fallida"]: estado.add_item(etiqueta)
	m.expandir(tipo)
	m.expandir(estado)
	fila.add_child(tipo)
	fila.add_child(estado)
	descripcion.placeholder_text = "Notas privadas de la misión…"
	descripcion.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	descripcion.custom_minimum_size.y = 85
	add_child(descripcion)
	fila = m.fila(self)
	m.boton(fila,"Guardar misión",guardar_mision)
	m.boton(fila,"Eliminar misión",pedir_eliminar_mision)
	m.ui.etiqueta(self,"OBJETIVOS DE LA MISIÓN",12,m.ORO)
	objetivos.fit_to_longest_item = false
	objetivos.item_selected.connect(elegir_objetivo)
	var seleccion_objetivo = m.ui.columnas(self,2)
	seleccion_objetivo.add_child(objetivos)
	m.expandir(objetivos)
	var objetivo_btn = m.boton(seleccion_objetivo,"Nuevo",nuevo_objetivo)
	objetivo_btn.tooltip_text = "Nuevo objetivo"
	texto_objetivo.placeholder_text = "Descripción del objetivo"
	texto_objetivo.max_length = 160
	add_child(texto_objetivo)
	for etiqueta in ["Activo","Completado","Fallido"]: estado_objetivo.add_item(etiqueta)
	add_child(estado_objetivo)
	fila = m.fila(self)
	m.boton(fila,"Guardar objetivo",guardar_objetivo)
	m.boton(fila,"Eliminar objetivo",pedir_eliminar_objetivo)
	mensaje.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(mensaje)

func misiones() -> Array:
	return m.datos.get("diario",{}).get("misiones",[])

func abrir() -> void:
	refrescar(-1)

func refrescar(elegida: int) -> void:
	lista.clear()
	var todas := misiones()
	for item in todas:
		lista.add_item(("%s · %s · %s" % [item.tipo.capitalize(),item.nombre,item.estado.capitalize()]))
	if elegida >= 0 and elegida < todas.size():
		lista.select(elegida)
		elegir(elegida)
	else:
		nueva()

func nueva() -> void:
	indice = -1
	lista.select(-1)
	nombre.clear()
	tipo.select(0)
	estado.select(0)
	descripcion.clear()
	objetivos.clear()
	nuevo_objetivo()
	mensaje.text = "Guardá la misión antes de añadir objetivos."

func elegir(i: int) -> void:
	var todas := misiones()
	if i < 0 or i >= todas.size(): return
	indice = i
	var item: Dictionary = todas[i]
	nombre.text = item.nombre
	tipo.select(TIPOS.find(item.tipo))
	estado.select(ESTADOS.find(item.estado))
	descripcion.text = item.descripcion
	refrescar_objetivos(-1)
	mensaje.text = "Editando misión. Guardá los cambios de la misión antes de cambiar de selección."

func guardar_mision() -> void:
	var n := nombre.text.strip_edges()
	if n.is_empty() or n.length()>80 or n.contains("\n") or n.contains("\r") or descripcion.text.length()>MAX_DESCRIPCION:
		mensaje.text = "Indicá un nombre y una descripción de hasta 4 000 caracteres."
		return
	if indice < 0 and misiones().size() >= MAX_MISIONES:
		mensaje.text = "Se alcanzó el límite de 200 misiones."
		return
	var d: Dictionary = diario.diario()
	if not d.has("misiones"): d.misiones = []
	var todas: Array = d.misiones
	var item := {"nombre":n,"tipo":TIPOS[tipo.selected],"estado":ESTADOS[estado.selected],"descripcion":descripcion.text,"objetivos":[]}
	if indice < 0:
		todas.append(item)
		indice = todas.size()-1
	else:
		item.objetivos = todas[indice].objetivos
		todas[indice] = item
	m.marcar()
	refrescar(indice)
	mensaje.text = "Misión guardada en la mesa. Guardá la partida para conservarla."

func pedir_eliminar_mision() -> void:
	if indice >= 0: m.preguntar("Eliminar esta misión y sus objetivos",eliminar_mision,true)

func eliminar_mision() -> void:
	if indice < 0 or indice >= misiones().size(): return
	misiones().remove_at(indice)
	m.marcar()
	refrescar(-1)
	mensaje.text = "Misión eliminada. Guardá la partida para conservar el cambio."

func refrescar_objetivos(elegido: int) -> void:
	objetivos.clear()
	if indice >= 0 and indice < misiones().size():
		for obj in misiones()[indice].objetivos:
			objetivos.add_item(obj.estado.capitalize()+" · "+obj.texto)
	if elegido >= 0 and elegido < objetivos.item_count:
		objetivos.select(elegido)
		elegir_objetivo(elegido)
	else: nuevo_objetivo()

func nuevo_objetivo() -> void:
	objetivo = -1
	objetivos.select(-1)
	texto_objetivo.clear()
	estado_objetivo.select(0)

func elegir_objetivo(i: int) -> void:
	if indice < 0 or indice >= misiones().size(): return
	var items: Array = misiones()[indice].objetivos
	if i < 0 or i >= items.size(): return
	objetivo = i
	texto_objetivo.text = items[i].texto
	estado_objetivo.select(ESTADOS.find(items[i].estado))

func guardar_objetivo() -> void:
	if indice < 0 or indice >= misiones().size():
		mensaje.text = "Primero guardá y seleccioná una misión."
		return
	var texto := texto_objetivo.text.strip_edges()
	if texto.is_empty() or texto.length()>160 or texto.contains("\n") or texto.contains("\r"):
		mensaje.text = "Indicá un objetivo de hasta 160 caracteres."
		return
	var items: Array = misiones()[indice].objetivos
	if objetivo < 0 and items.size() >= MAX_OBJETIVOS:
		mensaje.text = "Se alcanzó el límite de 50 objetivos por misión."
		return
	var item := {"texto":texto,"estado":ESTADOS[estado_objetivo.selected]}
	if objetivo < 0:
		items.append(item)
		objetivo = items.size()-1
	else: items[objetivo] = item
	m.marcar()
	refrescar_objetivos(objetivo)
	mensaje.text = "Objetivo guardado en la mesa. Guardá la partida para conservarlo."

func pedir_eliminar_objetivo() -> void:
	if indice >= 0 and objetivo >= 0: m.preguntar("Eliminar este objetivo",eliminar_objetivo,true)

func eliminar_objetivo() -> void:
	if indice < 0 or indice >= misiones().size(): return
	var items: Array = misiones()[indice].objetivos
	if objetivo < 0 or objetivo >= items.size(): return
	items.remove_at(objetivo)
	m.marcar()
	refrescar_objetivos(-1)
	mensaje.text = "Objetivo eliminado. Guardá la partida para conservar el cambio."
