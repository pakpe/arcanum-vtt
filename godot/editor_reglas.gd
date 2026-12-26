extends ConfirmationDialog

const Reglas = preload("res://reglas.gd")
const Libro = preload("res://conjuros.gd")
const P = preload("res://paquete.gd")
const INICIALES = {"nombre":"","nivel":0,"alcance":60,"forma":0,"tam":10,"regla":0,"valor":13,"dados":"1d6","tipo":0,"concentracion":0,"rondas":10,"fx":0,
	"atributo":0,"manos":0,"alternativo":"1d8","bono":0,"ca":12,"destreza":0,"defensa":2}
const MAXIMOS = {"bono":10,"ca":30,"defensa":10}
var b
var lista := OptionButton.new()
var clase := OptionButton.new()
var campos := {}
var aviso := Label.new()
var datos := {}
var actual := ""
var grid := GridContainer.new()

func construir(biblioteca) -> void:
	b = biblioteca
	title = "Objetos y conjuros de la historia"
	exclusive = true
	dialog_hide_on_ok = false
	ok_button_text = "Guardar en biblioteca"
	cancel_button_text = "Cerrar"
	confirmed.connect(guardar)
	var v := VBoxContainer.new()
	add_child(v)
	v.add_theme_constant_override("separation",10)
	var fila = b.m.fila(v)
	lista.fit_to_longest_item = false
	fila.add_child(lista)
	b.m.expandir(lista)
	lista.item_selected.connect(func(i): cargar(lista.get_item_metadata(i)))
	b.m.boton(fila,"Nuevo",func(): cargar(""))
	b.m.boton(fila,"Duplicar",func():
		actual = ""
		lista.select(-1)
		clase.disabled = false
		campos.nombre.text += " · copia"
		aviso.text = "La copia se guardará con otro identificador.")
	grid.columns = 4
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",8)
	v.add_child(grid)
	b.m.ui.etiqueta(grid,"Categoría",14,b.m.ORO)
	grid.add_child(clase)
	clase.add_item("Conjuro")
	clase.add_item("Objeto consumible")
	for categoria in ["Arma","Armadura","Escudo"]: clase.add_item(categoria)
	clase.item_selected.connect(func(_i): ajustar())
	campo("nombre","Nombre")
	campo("nivel","Nivel")
	campo("alcance","Alcance (pies)")
	campo("forma","Objetivo",Libro.FORMAS)
	campo("tam","Tamaño (pies)")
	campo("regla","Resolución",Libro.REGLAS)
	campo("valor","Bono / CD")
	campo("dados","Dados")
	campo("tipo","Daño",preload("res://recursos.gd").TIPOS)
	campo("concentracion","Concentración",Reglas.BENEFICIOS)
	campo("rondas","Rondas")
	campo("fx","Animación",["Fuego","Arcano","Sanación","Relámpago","Hielo"])
	campo("atributo","Atributo",["Fuerza","Destreza","Mejor FUE o DES"])
	campo("manos","Empuñadura",["Una mano","Dos manos","Versátil"])
	campo("alternativo","A dos manos")
	campo("bono","Bono mágico")
	campo("ca","CA base")
	campo("destreza","Destreza",["Completa","Máximo +2","Ignorar"])
	campo("defensa","Bono de CA")
	for k in ["regla","forma","concentracion","manos"]:
		campos[k].item_selected.connect(func(_i): ajustar())
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.custom_minimum_size = Vector2(540,52)
	v.add_child(aviso)

func campo(k: String, texto: String, opciones := []) -> void:
	b.m.ui.etiqueta(grid,texto,14,b.m.ORO)
	var control
	if not opciones.is_empty():
		control = OptionButton.new()
		for opcion in opciones: control.add_item(opcion)
	elif k in ["nombre","dados","alternativo"]:
		control = LineEdit.new()
		control.max_length = 64 if k=="nombre" else 16
	else:
		control = SpinBox.new()
		control.min_value = 1 if k in ["tam","rondas","ca","defensa"] else -20 if k=="valor" else 0
		control.max_value = MAXIMOS[k] if k in MAXIMOS else Reglas.LIMITES[k]
	control.custom_minimum_size.x = 170
	b.m.expandir(control)
	grid.add_child(control)
	campos[k] = control

func activos() -> Array:
	return Reglas.PIEZAS.get(Reglas.PREFIJOS[clase.selected],Reglas.LIMITES.keys()+["nombre","dados"])

func ajustar() -> void:
	var claves := activos()
	for k in campos:
		var visible_campo: bool = k in claves and (k!="alternativo" or campos.manos.selected==2)
		campos[k].visible = visible_campo
		grid.get_child(campos[k].get_index()-1).visible = visible_campo
	if clase.selected>=2:
		campos.tipo.disabled = false
		aviso.text = ["Dados sin modificador (ej. 1d8). El bono mágico se suma al ataque y al daño. Un arma versátil requiere otros dados a dos manos.",
			"La CA base se combina con el modificador de Destreza según la opción elegida.",
			"El escudo suma su bono a la CA y requiere una mano libre."][clase.selected-2]
		return
	campos.nivel.editable = clase.selected==0
	if clase.selected==1: campos.nivel.value = 0
	campos.tam.editable = campos.forma.selected!=0
	campos.alcance.editable = campos.forma.selected not in [2,3]
	campos.valor.editable = campos.regla.selected in [1,2,3,4]
	campos.valor.min_value = -20 if campos.regla.selected==1 else 1
	campos.tipo.disabled = campos.regla.selected==5
	campos.rondas.editable = campos.concentracion.selected!=0
	aviso.text = "Nivel 0 no gasta espacios. Los conos y líneas parten del lanzador. La concentración otorga el beneficio a los objetivos además de la tirada."

func abrir() -> void:
	var lectura = Reglas.leer(b.base.path_join(b.historia))
	if lectura==null:
		b.m.aviso.text = "No se pudo leer reglas.json. Se conserva el archivo original."
		return
	datos = lectura
	title = "Objetos y conjuros · "+b.historia
	cargar("")
	popup_centered()

func cargar(id: String) -> void:
	actual = id
	lista.clear()
	lista.add_item("Nueva entrada")
	lista.set_item_metadata(0,"")
	for k in datos:
		lista.add_item(clase.get_item_text(Reglas.PREFIJOS.find(k.left(4)))+" · "+datos[k].nombre)
		lista.set_item_metadata(lista.item_count-1,k)
		if k==id: lista.select(lista.item_count-1)
	clase.disabled = id!=""
	clase.select(0 if id=="" else Reglas.PREFIJOS.find(id.left(4)))
	var d := INICIALES.duplicate()
	d.merge(datos.get(id,{}),true)
	if d.alternativo=="": d.alternativo = "1d8"
	campos.valor.min_value = -20
	for k in campos:
		var control = campos[k]
		if control is SpinBox: control.value = d[k]
		elif control is OptionButton: control.select(d[k])
		else: control.text = d[k]
	ajustar()

func guardar() -> void:
	var d := {}
	for k in activos():
		var control = campos[k]
		if control is SpinBox:
			if control.get_line_edit().has_focus(): control.apply()
			d[k] = int(control.value)
		elif control is OptionButton: d[k] = control.selected
		else: d[k] = control.text.strip_edges()
	if clase.selected==2 and d.manos!=2: d.alternativo = ""
	if clase.selected==1: d.nivel = 0
	var id := actual
	if id=="": id = Reglas.PREFIJOS[clase.selected]+Crypto.new().generate_random_bytes(16).hex_encode()
	var copia := datos.duplicate(true)
	for k in datos:
		if k!=id and k.left(4)==id.left(4) and datos[k].nombre.nocasecmp_to(d.nombre)==0:
			aviso.text = "Ya existe una entrada con ese nombre."
			return
	copia[id] = d
	if clase.selected==2 and not Reglas.pieza("arm_",d):
		aviso.text = "Usá dados como 1d8 o 2d6, hasta 30d100. Para armas versátiles indicá dados distintos a dos manos."
		return
	if not Reglas.validar(copia):
		if clase.selected>=2:
			aviso.text = "Revisá el nombre y los valores. El catálogo admite hasta 200 entradas."
			return
		aviso.text = "Comprobá nombre y dados (ej. 2d6+3, máximo 30d100). El ataque contra CA requiere una ficha. Límite de 200 entradas."
		return
	if not P.escribir_json(b.base.path_join(b.historia).path_join(Reglas.ARCHIVO),copia):
		aviso.text = "No se pudo guardar el catálogo."
		return
	datos = copia
	cargar(id)
	aviso.text = "Guardado · "+("Disponible en la ficha y en Botín. Las piezas entregadas conservan sus valores." if clase.selected>=1 else "Disponible en Magia.")
