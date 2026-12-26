extends AcceptDialog

const Etiquetas = preload("res://etiquetas.gd")
const GRUPOS := {"maps":"Mapa","actors":"Personaje","arte":"Ilustración","audio":"Audio"}
var m
var consulta := LineEdit.new()
var resultados := ItemList.new()
var estado: Label
var ejecutando := false

func construir(mesa,panel: Control) -> void:
	m = mesa
	hide()
	transient = true
	exclusive = true
	title = "Buscar recursos y acciones"
	ok_button_text = "Abrir"
	min_size = Vector2i(600,470)
	var contenido := VBoxContainer.new()
	add_child(contenido)
	consulta.placeholder_text = "Buscar acciones o recursos de la historia seleccionada…"
	consulta.clear_button_enabled = true
	consulta.text_changed.connect(func(_t): actualizar())
	consulta.text_submitted.connect(func(_t): ejecutar())
	contenido.add_child(consulta)
	var ayuda: Label = m.ui.ayuda(contenido,"Los recursos se abren en Biblioteca.")
	ayuda.autowrap_mode = TextServer.AUTOWRAP_OFF
	ayuda.clip_text = true
	resultados.size_flags_vertical = Control.SIZE_EXPAND_FILL
	resultados.custom_minimum_size.y = 280
	resultados.item_activated.connect(func(_i): ejecutar())
	contenido.add_child(resultados)
	estado = m.ui.ayuda(contenido,"")
	estado.autowrap_mode = TextServer.AUTOWRAP_OFF
	estado.clip_text = true
	estado.tooltip_text = "Los recursos se abren en Biblioteca sin reproducirlos ni publicarlos."
	confirmed.connect(ejecutar)
	m.boton(panel,"Buscar recursos y acciones…",abrir)

func abrir() -> void:
	ejecutando = false
	consulta.clear()
	actualizar()
	size = Vector2i(640,500)
	popup_centered(Vector2i(640,500))
	consulta.grab_focus()

func agregar(texto: String,metadata: Dictionary) -> void:
	resultados.add_item(texto)
	resultados.set_item_metadata(resultados.item_count-1,metadata)

func actualizar() -> void:
	resultados.clear()
	var q := Etiquetas.normalizar(consulta.text.strip_edges())
	for id in m.ui.ACCIONES:
		var nombre: String = m.ui.ACCIONES[id][0]
		if q=="" or q in Etiquetas.normalizar(nombre+" "+str(id)):
			agregar("Acción · "+nombre,{"tipo":"accion","id":id})
	for par in [["biblioteca","Abrir biblioteca"],["guardar","Guardar partida"],["encuadrar","Encuadrar mapa"],["dados","Combinar dados"],["d20","Tirar D20"],["botin","Botín y cofres"],["permisos","Permisos y fichas"],["red","Juego en red"],["atajos","Configurar atajos"]]:
		if q=="" or q in Etiquetas.normalizar(par[1]):
			agregar("Acción · "+par[1],{"tipo":"especial","id":par[0]})
	if q!="":
		for grupo in GRUPOS:
			for id in m.catalogo[grupo]:
				if not m.biblioteca.pertenece(grupo,id) or m.biblioteca.ocultos.has(id): continue
				var item: Dictionary = m.catalogo[grupo][id]
				var texto := str(item.name)+" "+str(item.get("path","")).get_file()+" "+", ".join(m.biblioteca.etiquetas_de(item))
				if q in Etiquetas.normalizar(texto):
					agregar(GRUPOS[grupo]+" · "+str(item.name),{"tipo":"recurso","grupo":grupo,"id":id})
	if resultados.item_count>0: resultados.select(0)
	get_ok_button().disabled = resultados.item_count==0
	var cantidad := "1 resultado" if resultados.item_count==1 else str(resultados.item_count)+" resultados"
	estado.text = cantidad+" · Historia: "+m.biblioteca.historia

func ejecutar() -> void:
	if ejecutando: return
	var seleccion := resultados.get_selected_items()
	if seleccion.is_empty(): return
	var dato: Dictionary = resultados.get_item_metadata(seleccion[0])
	ejecutando = true
	hide()
	if dato.tipo=="accion":
		m.ui.mostrar_panel(true)
		m.ui.acciones[dato.id].call()
	elif dato.tipo=="especial":
		match dato.id:
			"biblioteca": m.biblioteca.abrir()
			"guardar": m.guardar()
			"encuadrar": m.encuadrar()
			"dados": m.dado.abrir()
			"d20": m.dado.lanzar()
			"botin": m.botin.abrir_en(m.elegido+1)
			"permisos": m.panel_permisos.abrir()
			"red": m.panel_red.abrir()
			"atajos": m.atajos.abrir()
	elif dato.tipo=="recurso":
		if not m.catalogo[dato.grupo].has(dato.id) or not m.biblioteca.pertenece(dato.grupo,dato.id) or m.biblioteca.ocultos.has(dato.id):
			m.aviso.text = "El recurso ya no está disponible."
			return
		if dato.grupo=="actors": m.biblioteca.grupos.current_tab = 0
		m.biblioteca.cambiar(dato.grupo)
		m.biblioteca.refrescar(dato.id)
		m.biblioteca.popup_centered()
