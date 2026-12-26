extends Window

const Eq = preload("res://equipo.gd")
const T = preload("res://reliquias.gd")
var galeria := GridContainer.new()
var puestos := Label.new()
var equipo := {}
var resumen := Label.new()
var biblioteca := OptionButton.new()
var filtros := preload("res://filtro_equipo.gd").new()
var doble := CheckBox.new()
var manual := CheckBox.new()
var originales := CheckBox.new()
var total_ca := Label.new()
var cargando := false

const C = preload("res://combate.gd")
const E = preload("res://estados.gd")
const Libro = preload("res://conjuros.gd")
const R = preload("res://recursos.gd")
const ATR = {"fue":"Fuerza","dex":"Destreza","con":"Constitución","int":"Inteligencia","sab":"Sabiduría","car":"Carisma"}
const COMP = {"Acrobacias":"dex","Arcanos":"int","Atletismo":"fue","Engaño":"car","Historia":"int","Interpretación":"car","Intimidación":"car","Investigación":"int","Juego de manos":"dex","Medicina":"sab","Naturaleza":"int","Percepción":"sab","Perspicacia":"sab","Persuasión":"car","Religión":"int","Sigilo":"dex","Supervivencia":"sab","Trato con animales":"sab"}
const TRAD = {"Arcana":"Arcanos","Investigation":"Investigación","Perception":"Percepción","Survival":"Supervivencia"}
var m
var bases: Dictionary
var campos := {}
var competencias := {}
var poderes := {}
var notas := TextEdit.new()
var revision := Label.new()
var objetos := VBoxContainer.new()
var retrato := TextureRect.new()
var titulo := Label.new()
var aviso := Label.new()
var tabs := TabContainer.new()
var previo: Control
var ficha: Dictionary
var borrador := {}
var tipo := OptionButton.new()
var elegir_retrato := FileDialog.new()
var cambiar_retrato: Button
var recorte := preload("res://retrato.gd").new()
var plantilla_btn: Button
var aplicar_btn: Button
var ataques_base := []

static func valida(h: Variant) -> bool:
	if not h is Dictionary: return false
	if h.has("oro") and not C.entero(h.oro,0,999999): return false
	for k in ["name","clase","raza","armadura","notas"]:
		if not h.get(k) is String or h[k].length()>(8000 if k=="notas" else 120): return false
	if h.name.strip_edges()=="" or not C.entero(h.get("nivel"),1,20) or not C.entero(h.get("hp"),1,9999) or not C.entero(h.get("ac"),0,99): return false
	for k in ATR:
		if not C.entero(h.get(k),1,30): return false
	if not h.get("items") is Array or h.items.size()>200: return false
	for a in h.items:
		if not a is Array or a.size() not in [2,3] or not a[0] is String or a[0].length()>120 or not C.entero(a[1],1,9999): return false
	if not Eq.valido(h): return false
	for k in ["competencias","hechizos"]:
		if not h.get(k) is Array or h[k].size()>32: return false
		for s in h[k]:
			if not s is String or s.length()>100: return false
	return true

func construir(mesa) -> void:
	m = mesa
	hide()
	transient = true
	exclusive = true
	borderless = true
	theme = m.theme
	size = Vector2i(824,596)
	close_requested.connect(cerrar)
	window_input.connect(func(e):
		if e.is_action_pressed("ui_cancel"): cerrar())
	bases = JSON.parse_string(FileAccess.get_file_as_string("res://assets/hojas.json"))
	for h in bases.values():
		h.competencias = []
		var otros := []
		for k in ATR:
			if not C.entero(h[k],1,30):
				otros.append("%s en legacy: %s (revisar, se usó 10)"%[ATR[k],str(h[k])])
				h[k] = 10
		for s in h.rasgos:
			var nombre = TRAD.get(s,s)
			if nombre in COMP: h.competencias.append(nombre)
			else: otros.append(s)
		h.notas = "\n".join(otros)
		h.erase("rasgos")
		h.hechizos = []
		for a in Libro.LIBRO: h.hechizos.append(a[0])
	var panel := PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel",m.ui.caja(Color("181d30"),Color("947552"),12,18))
	var v := VBoxContainer.new()
	panel.add_child(v)
	v.add_theme_constant_override("separation",12)
	var fila = m.fila(v)
	retrato.custom_minimum_size = Vector2(64,64)
	retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fila.add_child(retrato)
	var cab := VBoxContainer.new()
	m.expandir(cab)
	fila.add_child(cab)
	m.ui.etiqueta(cab,"ARCANUM     /     HOJA DE PERSONAJE",12,m.ORO)
	titulo = m.ui.etiqueta(cab,"",23)
	titulo.clip_text = true
	fila.add_child(tipo)
	tipo.add_item("PJ · Jugable")
	tipo.add_item("NPC · No jugable")
	tipo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(elegir_retrato)
	elegir_retrato.access = FileDialog.ACCESS_FILESYSTEM
	elegir_retrato.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	elegir_retrato.filters = PackedStringArray(["*.png,*.jpg,*.jpeg,*.webp ; Retratos"])
	elegir_retrato.file_selected.connect(cargar_retrato)
	cambiar_retrato = m.boton(fila,"Editar retrato",func(): tabs.current_tab = tabs.get_tab_count()-1)
	cambiar_retrato.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	m.boton(fila,"Cerrar  ×",cerrar).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_child(tabs)
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var p := pagina("Características")
	var g := rejilla(p,3)
	for par in [["name","Nombre"],["raza","Raza"],["clase","Clase"]]: texto(g,par[0],par[1])
	g = rejilla(p,4)
	for a in [["nivel","Nivel",20],["ac","CA base",99],["pg","PG actuales",9999],["hp","PG máximos",9999]]:
		numero(g,a[0],a[1],a[2])
	p.add_child(HSeparator.new())
	g = rejilla(p,3)
	for k in ATR: numero(g,k,ATR[k],30)
	total_ca = m.ui.etiqueta(p,"",15,m.VERDE)
	revision.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	revision.modulate = m.ORO
	p.add_child(revision)
	notas.text_changed.connect(actualizar_revision)
	p = pagina("Habilidades")
	m.ui.ayuda(p,"Marcá las competencias. El bono incluye el modificador de característica y la competencia por nivel.")
	g = rejilla(p,3)
	for k in COMP:
		var b := CheckBox.new()
		g.add_child(b)
		m.expandir(b)
		competencias[k] = b
		b.toggled.connect(func(_v): recalcular())
	m.ui.etiqueta(p,"Rasgos y habilidades especiales",14,m.ORO)
	p.add_child(notas)
	notas.custom_minimum_size.y = 106
	notas.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	notas.add_theme_stylebox_override("normal",m.ui.caja(Color("101424")))
	p = pagina("Inventario")
	resumen = m.ui.etiqueta(p,"",16,m.VERDE)
	resumen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fila = m.fila(p)
	for b in [manual,originales,doble]: fila.add_child(b)
	manual.text = "Usar CA base"
	originales.text = "Ataques originales"
	doble.text = "Dos manos"
	manual.toggled.connect(func(v):
		equipo.manual = v
		if v: equipo.proteccion = ""
		actualizar_equipo())
	originales.toggled.connect(func(v):
		equipo.original = v
		equipo.arma = ""
		equipo.doble = false
		actualizar_equipo())
	doble.toggled.connect(func(v):
		equipo.doble = v
		if v: equipo.escudo = ""
		actualizar_equipo())
	puestos = m.ui.ayuda(p,"")
	var ver_magia = m.boton(p,"Cristales, pociones y reliquias  ▸",func(): galeria.visible = not galeria.visible)
	galeria.columns = 4
	galeria.hide()
	p.add_child(galeria)
	galeria.visibility_changed.connect(func(): ver_magia.text = "Cristales, pociones y reliquias  "+("▾" if galeria.visible else "▸"))
	for id in T.DATOS:
		var b: Button = m.boton(galeria,Eq.nombre(id),agregar_id.bind(id))
		m.expandir(b)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		T.boton(b,id,48)
		b.tooltip_text += "\nPulsá para añadir al inventario."
	filtros.construir(p,biblioteca)
	fila = m.fila(p)
	fila.add_child(biblioteca)
	m.expandir(biblioteca)
	for id in Eq.catalogo():
		var detalle: String
		match Eq.tipo(id):
			"arma":
				var arma = Eq.ARMAS[id]
				detalle = arma[1]+"  ·  "+R.TIPOS[arma[2]]
				if Eq.obligatorio(id): detalle += "  ·  Dos manos"
				elif arma[4]!="": detalle += "  ·  Versátil "+arma[4]
			"proteccion":
				var a = Eq.ARMADURAS[id]
				detalle = "CA %d"%a[1]+(" + DES (máx. 2)" if a[2]==2 else " + DES" if a[2]>0 else "")
			"escudo": detalle = "+2 CA"
			"uso": detalle = Eq.USOS[id][2]
			_: detalle = T.DATOS[id][5]
		biblioteca.add_item(Eq.nombre(id)+"  ·  "+detalle)
		biblioteca.set_item_metadata(biblioteca.item_count-1,id)
	m.boton(fila,"+ Añadir al inventario",agregar_equipo)
	fila = m.fila(p)
	m.expandir(m.ui.etiqueta(fila,"Equipo y cantidades",16,m.ORO))
	m.boton(fila,"+ Agregar objeto",func():
		var nuevo := objeto("",1)
		nuevo.grab_focus()
		p.get_parent().get_parent().ensure_control_visible.call_deferred(nuevo))
	p.add_child(objetos)
	p = pagina("Hechizos")
	m.ui.ayuda(p,"Elegí qué puede lanzar esta ficha en Magia. Los espacios se administran en Recursos. Habilidad personalizada siempre está disponible.")
	g = rejilla(p,2)
	for i in Libro.LIBRO.size():
		if i==9: continue
		var b := CheckBox.new()
		var nombre: String = Libro.LIBRO[i][0]
		b.text = nombre+"   ·   "+("Nivel %d"%R.NIVELES[i] if R.NIVELES[i] else "Habilidad" if i in [7,8] else "Truco")
		g.add_child(b)
		m.expandir(b)
		poderes[nombre] = b
	recorte.construir(pagina("Retrato"),self)
	fila = m.fila(v)
	fila.add_child(aviso)
	m.expandir(aviso)
	aviso.modulate = m.ORO
	plantilla_btn = m.boton(fila,"Guardar plantilla",guardar_plantilla)
	m.boton(fila,"Cancelar",cerrar)
	aplicar_btn = m.boton(fila,"Aplicar cambios",aplicar)
	m.ui.acento(aplicar_btn)

func pagina(nombre: String) -> VBoxContainer:
	var s := ScrollContainer.new()
	s.name = nombre
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.follow_focus = true
	tabs.add_child(s)
	var panel = m.ui.superficie(s,Color("1e2539"),14)
	m.expandir(panel)
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation",10)
	panel.add_child(v)
	return v

func rejilla(p: Control,n: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = n
	g.add_theme_constant_override("h_separation",12)
	g.add_theme_constant_override("v_separation",8)
	p.add_child(g)
	return g

func campo(p: Control,k: String,t: String,c: Control) -> Label:
	var v := VBoxContainer.new()
	p.add_child(v)
	m.expandir(v)
	var l: Label = m.ui.etiqueta(v,t,14,m.ORO)
	v.add_child(c)
	campos[k] = c
	return l

func texto(p: Control,k: String,t: String) -> void:
	var c := LineEdit.new()
	c.max_length = 120
	campo(p,k,t,c)

func numero(p: Control,k: String,t: String,tope: int) -> void:
	var c := SpinBox.new()
	c.min_value = 0 if k in ["pg","ac"] else 1
	c.max_value = tope
	var l := campo(p,k,t,c)
	c.value_changed.connect(func(n):
		if k=="ac" and not cargando and not equipo.is_empty():
			equipo.manual = true
			equipo.proteccion = ""
		if k in ATR:
			l.text = "%s    %+d"%[t,floori((n-10)/2.0)]
			if not cargando: actualizar_revision()
		recalcular())

# Las notas antiguas son la referencia. La advertencia no modifica la hoja.
func actualizar_revision() -> void:
	var pendientes := PackedStringArray()
	for linea in notas.text.split("\n"):
		if not linea.ends_with(" (revisar, se usó 10)"): continue
		for k in ATR:
			var prefijo: String = ATR[k]+" en legacy: "
			if not linea.begins_with(prefijo): continue
			var valor := linea.trim_prefix(prefijo).get_slice(" ",0)
			if valor.is_valid_float() and campos[k].value==10:
				pendientes.append("%s %s"%[ATR[k],valor.trim_suffix(".0")])
	revision.visible = not pendientes.is_empty()
	revision.text = "Por revisar · Original: %s. Se usa 10 provisionalmente. Ver Habilidades."%", ".join(pendientes) if revision.visible else ""

func recalcular() -> void:
	if not cargando and not equipo.is_empty(): actualizar_equipo()
	for k in competencias:
		var mod := floori((campos[COMP[k]].value+T.bono({"equipo":equipo},COMP[k])-10)/2.0)
		if competencias[k].button_pressed: mod += 2+floori((campos.nivel.value-1)/4.0)
		competencias[k].text = "%s   %+d"%[k,mod]

func agregar_equipo() -> void:
	agregar_id(biblioteca.get_item_metadata(biblioteca.selected))

func agregar_id(id: String) -> void:
	for fila in objetos.get_children():
		if not fila.is_queued_for_deletion() and fila.get_meta("id")==id:
			fila.get_child(1).value += 1
			objetos.get_parent().get_parent().get_parent().ensure_control_visible(fila)
			return
	var n := objeto(biblioteca.get_item_text(biblioteca.selected) if id.begins_with("obj_") else Eq.nombre(id),1,id)
	objetos.move_child(n.get_parent(),0)
	actualizar_equipo()

func equipar(id: String) -> void:
	var k := Eq.tipo(id)
	if equipo.get(k,"")=="anillo_sangre":
		aviso.text = "Anillo maldito. Visitá el mercado para romper el vínculo."
		return
	var poner: bool = equipo.get(k,"")!=id
	if poner and id in T.VINCULO and equipo.get(k,"") not in T.VINCULO and T.vinculados(equipo)>=3:
		aviso.text = "Ya hay tres vínculos. Desequipá otra reliquia primero."
		return
	equipo[k] = id if poner else ""
	match k:
		"proteccion": equipo.manual = false
		"arma":
			equipo.original = false
			equipo.doble = poner and Eq.obligatorio(id)
			if equipo.doble: equipo.escudo = ""
		"escudo":
			if poner:
				if Eq.obligatorio(equipo.arma): equipo.arma = ""
				equipo.doble = false
	recalcular()

func actualizar_equipo() -> void:
	var h := {"equipo":equipo}
	for k in ["fue","dex","con","nivel","ac"]: h[k] = int(campos[k].value)
	var ataques := Eq.ataques(h,ataques_base)
	var ca := Eq.ca(h)
	var defensa: String = Eq.nombre(equipo.proteccion)
	if defensa=="": defensa = "CA base" if equipo.manual else "Sin armadura"
	if equipo.escudo!="": defensa += " + "+Eq.nombre(equipo.escudo)
	total_ca.text = "CA %d  ·  %s     /     Editar la CA base retira la armadura."%[ca,defensa]
	var ataque := "Ataque personalizado"
	if not ataques.is_empty():
		var a = ataques[0]
		ataque = "%s  %+d  ·  %s"%[a.nombre,a.bono,a.dano]
	resumen.text = "CA %d  ·  %s     /     %s"%[ca,defensa,ataque]
	var nombres := PackedStringArray()
	for k in T.RANURAS:
		if equipo.get(k,"")!="": nombres.append(Eq.nombre(equipo[k]))
	puestos.text = "Vínculos %d/3 · FUE %d · DES %d · CON %d · Iniciativa %+d · Salvaciones %+d"%[T.vinculados(equipo),T.atributo(h,"fue"),T.atributo(h,"dex"),T.atributo(h,"con"),Eq.modif(T.atributo(h,"dex"))+T.bono(h,"iniciativa"),T.bono(h,"salva")]
	if not nombres.is_empty(): puestos.text+="\n"+", ".join(nombres)
	manual.set_pressed_no_signal(equipo.manual)
	originales.set_pressed_no_signal(equipo.original)
	doble.set_pressed_no_signal(equipo.doble)
	doble.disabled = equipo.arma=="" or Eq.obligatorio(equipo.arma) or Eq.arma(equipo.arma)[4]==""
	for fila in objetos.get_children():
		var id: String = fila.get_meta("id")
		if id=="" or Eq.tipo(id)=="uso": continue
		var activo: bool = equipo.get(Eq.tipo(id),"")==id
		var b: Button = fila.get_child(2)
		b.text = "Desequipar" if activo else "Vincular" if id in T.VINCULO else "Equipar"
		if activo and id=="anillo_sangre": b.text = "Maldito"
		b.modulate = m.VERDE if activo else Color.WHITE

func objeto(nombre: String,cantidad: int,id := "") -> LineEdit:
	var fila = m.fila(objetos)
	var n := LineEdit.new()
	fila.add_child(n)
	m.expandir(n)
	n.placeholder_text = "Nombre del objeto"
	n.max_length = 120
	n.text = nombre
	var q := SpinBox.new()
	q.min_value = 1
	q.max_value = 9999
	q.value = cantidad
	fila.add_child(q)
	fila.set_meta("id",id)
	if id!="":
		n.editable = false
		n.tooltip_text = Eq.detalle(id)
		n.add_theme_color_override("font_uneditable_color",Color("dee6f4"))
		if Eq.tipo(id)=="uso":
			var usar = m.boton(fila,"Usar",usar_objeto.bind(id))
			usar.visible = borrador.is_empty()
			usar.tooltip_text = "Aplica la hoja y prepara el objeto · "+(Eq.USOS[id][2] if id in Eq.USOS else "Consumible de la historia")
			usar.modulate = m.VERDE
		else: m.boton(fila,"Equipar",equipar.bind(id))
		if id in T.DATOS:
			var accion: Button = fila.get_child(2)
			T.boton(accion,id,34)
			n.tooltip_text = T.detalle(id)
			if id in T.CARGAS: accion.text = "Usar · %d/%d"%[T.cargas(ficha,id),T.CARGAS[id]]
	m.boton(fila,"Quitar",func():
		if id=="anillo_sangre" and equipo.get("anillo","")==id:
			aviso.text = "Primero rompé la maldición en el mercado."
			return
		fila.queue_free()
		if id!="" and Eq.tipo(id)!="uso" and equipo.get(Eq.tipo(id),"")==id: equipar(id))
	return n

func abrir() -> void:
	if m.elegido<0 or visible: return
	previo = m.get_viewport().gui_get_focus_owner()
	ficha = m.escena.fichas[m.elegido]
	ataques_base = m.catalogo.actors[ficha.id].ataques
	retrato.texture = m.iconos[ficha.id]
	titulo.text = m.combate.nombre(m.elegido)
	mostrar(ficha.get("hoja",bases[ficha.id]))

func editar_personaje(datos: Dictionary) -> void:
	borrador = datos
	ficha = {"hoja":datos.hoja,"pg":datos.hoja.hp}
	ataques_base = datos.ataques
	tipo.select(0 if datos.tipo=="PC" else 1)
	recorte.iniciar(ImageTexture.create_from_image(datos.imagen),datos.get("encuadre",recorte.INICIAL))
	titulo.text = datos.accion+" · "+m.biblioteca.historia
	mostrar(datos.hoja)
	campos.name.select_all()

func cargar_retrato(path: String) -> void:
	var img: Image = m.biblioteca.imagen(path)
	if img==null:
		aviso.text = "Retrato inválido. Usá imágenes de hasta 8192 px por lado."
		return
	borrador.imagen = img
	borrador.reemplazar = true
	recorte.iniciar(ImageTexture.create_from_image(img),recorte.INICIAL)
	aviso.text = "Retrato seleccionado"

func mostrar(h: Dictionary) -> void:
	var reglas = filtros.actualizar(m.biblioteca)
	var editor := not borrador.is_empty()
	tipo.visible = editor
	retrato.stretch_mode = TextureRect.STRETCH_SCALE if editor else TextureRect.STRETCH_KEEP_ASPECT_COVERED
	cambiar_retrato.visible = editor
	tabs.current_tab = 0
	tabs.set_tab_hidden(tabs.get_tab_count()-1,not editor)
	plantilla_btn.visible = not editor
	aplicar_btn.text = "Guardar personaje" if editor else "Aplicar cambios"
	campos.pg.get_parent().visible = not editor
	cargando = true
	equipo = h.equipo.duplicate() if h.has("equipo") else Eq.inicial(h)
	for k in campos:
		var c = campos[k]
		if c is LineEdit: c.text = h[k]
		else:
			c.value = ficha.pg if k=="pg" else maxi(ficha.pg,h.hp) if k=="hp" else h[k]
			c.value_changed.emit(c.value)
	for k in competencias: competencias[k].button_pressed = k in h.competencias
	for k in poderes: poderes[k].button_pressed = k in h.hechizos
	notas.text = h.notas
	actualizar_revision()
	for f in objetos.get_children():
		objetos.remove_child(f)
		f.queue_free()
	var ids := []
	for a in h.items:
		var id: String = a[2] if a.size()==3 else Eq.identificar(a[0])
		ids.append(id)
		objeto(reglas[id].nombre if reglas.has(id) else a[0],int(a[1]),id)
	if equipo.proteccion!="" and not equipo.proteccion in ids:
		objeto(Eq.nombre(equipo.proteccion),1,equipo.proteccion)
	cargando = false
	recalcular()
	aviso.text = "Biblioteca · La hoja y el tipo se aplican a las nuevas fichas" if editor else "Solo se modifica esta ficha"
	tabs.current_tab = 0
	for s in tabs.get_children():
		if s is ScrollContainer: s.scroll_vertical = 0
	var espacio := Vector2i(m.size)-Vector2i(48,48)
	popup_centered(espacio.min(Vector2i(1080,940)))
	campos.name.grab_focus()

func cerrar() -> void:
	hide()
	if not borrador.is_empty():
		borrador = {}
		recorte.fuente = null
		retrato.texture = null
		m.biblioteca.popup_centered()
		return
	if is_instance_valid(previo) and previo.is_visible_in_tree(): previo.grab_focus()

func usar_objeto(id: String) -> void:
	if m.combate.activo()>=0 and m.combate.activo()!=m.elegido:
		aviso.text = "Esperá el turno de esta ficha."
		return
	if E.incapaz(ficha):
		aviso.text = "Esta ficha no puede usar objetos."
		return
	if id in T.CARGAS and T.cargas(ficha,id)<=0:
		aviso.text = "Sin cargas. Recuperalas con un descanso largo."
		return
	if id=="capa" and E.tiene(ficha,"invisible"):
		aviso.text = "La ficha ya es invisible."
		return
	aplicar()
	if visible or Eq.buscar(ficha,id)<0: return
	if E.incapaz(ficha):
		m.aviso.text = "La ficha no puede actuar."
		return
	if id=="capa":
		m.combate.ultimo = m.combate.instantanea()
		ficha.estado.condiciones.invisible = 600
		ficha.estado.capa = true
		m.aviso.text = m.combate.nombre(m.elegido)+" · Capa de invisibilidad activada"
		m.combate.anotar(m.aviso.text)
		m.marcar()
	else:
		m.magia.abrir(id)

func guardar_plantilla() -> void:
	aplicar()
	if not visible: m.biblioteca.guardar_plantilla(ficha)

func aplicar() -> void:
	var h := {"items":[],"notas":notas.text,"competencias":[],"hechizos":[]}
	h.oro = int(ficha.get("hoja",{}).get("oro",0))
	h.equipo = equipo.duplicate()
	h.armadura = Eq.nombre(equipo.proteccion)
	if equipo.proteccion=="" and equipo.manual:
		var anterior: String = ficha.hoja.armadura if ficha.has("hoja") else bases[ficha.id].armadura
		if Eq.identificar(anterior)=="": h.armadura = anterior
	for k in campos:
		var c = campos[k]
		if c is SpinBox and c.get_line_edit().has_focus(): c.apply()
		if k!="pg": h[k] = int(c.value) if c is SpinBox else c.text.strip_edges()
	for k in competencias:
		if competencias[k].button_pressed: h.competencias.append(k)
	for k in poderes:
		if poderes[k].button_pressed: h.hechizos.append(k)
	for fila in objetos.get_children():
		if fila.is_queued_for_deletion(): continue
		var n: String = fila.get_child(0).text.strip_edges()
		if fila.get_child(1).get_line_edit().has_focus(): fila.get_child(1).apply()
		if n!="":
			var item := [n,int(fila.get_child(1).value)]
			if fila.get_meta("id")!="": item.append(fila.get_meta("id"))
			h.items.append(item)
	if not valida(h):
		aviso.text = "Revisá nombre, equipo (200) y notas (8000 caracteres)"
		return
	if not borrador.is_empty():
		borrador.hoja = h
		borrador.encuadre = recorte.marco.duplicate()
		borrador.tipo = "PC" if tipo.selected==0 else "NPC"
		if m.biblioteca.guardar_personaje(borrador): cerrar()
		else: aviso.text = "No se pudo guardar. Revisá los permisos de la historia."
		return
	var pg := int(campos.pg.value)
	if pg>E.maximo(ficha,h.hp) or (E.muerto(ficha) and pg>0):
		aviso.text = "Revisá los PG máximos, el agotamiento o la muerte en Estados"
		return
	ficha.hoja = h
	if Eq.buscar(ficha,"capa")<0: E.revelar_capa(ficha)
	if m.panel_combate.atacante==m.elegido: m.panel_combate.atacante = -1
	if pg<ficha.pg: m.combate.recibir(m.elegido,int(ficha.pg)-pg,-1)
	elif pg>ficha.pg: E.curar(ficha,pg-int(ficha.pg),h.hp)
	m.combate.ultimo.clear()
	cerrar()
	if m.estados.visible or m.recursos.visible: m.cancelar()
	m.marcar()
	m.aviso.text = "Hoja actualizada · Ctrl+S para guardar la partida"
