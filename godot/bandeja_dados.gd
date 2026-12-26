extends ConfirmationDialog

const TIPOS := [4,6,8,10,12,20,100]
const LIMITE := 20
var cantidades := {}
var ajuste := SpinBox.new()
var resumen := Label.new()
var dado

func construir(d) -> void:
	dado = d
	var m = d.m
	title = "Tirada de dados"
	exclusive = true
	theme = m.theme
	ok_button_text = "Tirar"
	cancel_button_text = "Cerrar"
	var panel := VBoxContainer.new()
	add_child(panel)
	panel.add_theme_constant_override("separation",10)
	var fila = m.fila(panel)
	for n in TIPOS:
		var col := VBoxContainer.new()
		fila.add_child(col)
		var etiqueta: Label = m.ui.etiqueta(col,"D%" if n==100 else "D"+str(n),18,d.colores[n].lightened(.38))
		etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		m.boton(col,"+",cambiar.bind(n,1))
		var cantidad := Label.new()
		cantidad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cantidad.custom_minimum_size.x = 64
		cantidad.add_theme_font_size_override("font_size",21)
		col.add_child(cantidad)
		cantidades[n] = cantidad
		m.boton(col,"−",cambiar.bind(n,-1))
	fila = m.fila(panel)
	m.boton(fila,"Limpiar",limpiar)
	m.boton(fila,"D100",percentil)
	m.expandir(m.ui.etiqueta(fila,"  Modificador",15,m.ORO))
	ajuste.min_value = -99
	ajuste.max_value = 99
	fila.add_child(ajuste)
	ajuste.value_changed.connect(func(_v): actualizar())
	panel.add_child(HSeparator.new())
	panel.add_child(resumen)
	resumen.add_theme_color_override("font_color",m.ORO)
	resumen.add_theme_font_size_override("font_size",18)
	resumen.clip_text = true
	resumen.custom_minimum_size = Vector2(480,28)
	m.ui.etiqueta(panel,"Hasta 20 dados · Tirada visible para los jugadores.\nD% marca decenas. D100 usa D% y D10 como unidades.",14,m.ui.HUMO)
	confirmed.connect(tirar)
	limpiar()
	cambiar(20,1)

func limpiar() -> void:
	for n in TIPOS: cantidades[n].text = "0"
	ajuste.value = 0
	actualizar()

func cambiar(n: int,paso: int) -> void:
	if paso>0 and seleccion().size()>=LIMITE: return
	cantidades[n].text = str(maxi(0,int(cantidades[n].text)+paso))
	actualizar()

func percentil() -> void:
	limpiar()
	cambiar(100,1)
	cambiar(10,1)

func seleccion() -> Array:
	var tipos := []
	for n in TIPOS:
		for i in int(cantidades[n].text): tipos.append(n)
	return tipos

func actualizar() -> void:
	var tipos := seleccion()
	get_ok_button().disabled = tipos.is_empty()
	resumen.text = "Elegí los dados con +" if tipos.is_empty() else dado.formula(tipos,int(ajuste.value))

func tirar() -> void:
	if ajuste.get_line_edit().has_focus(): ajuste.apply()
	dado.lanzar(seleccion(),int(ajuste.value))
