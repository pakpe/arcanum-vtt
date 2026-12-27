extends VBoxContainer

const MAX_SESIONES := 500
const MAX_RESUMEN := 12000
var m
var cargando := false
var seleccion := -1
var lista := OptionButton.new()
var dia := SpinBox.new()
var mes := SpinBox.new()
var anio := SpinBox.new()
var titulo := LineEdit.new()
var resumen := TextEdit.new()
var ultimo := Label.new()
var estado := Label.new()
var misiones := preload("res://misiones_diario.gd").new()
var registro := preload("res://registro_diario.gd").new()

static func entero(v: Variant, minimo: int, maximo: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floor(float(v)) and v >= minimo and v <= maximo

static func dias_mes(a: int, mes_num: int) -> int:
	if mes_num == 2: return 29 if (a % 4 == 0 and (a % 100 != 0 or a % 400 == 0)) else 28
	return 30 if mes_num in [4, 6, 9, 11] else 31

static func fecha_valida(f: Variant) -> bool:
	if not f is Dictionary: return false
	if not entero(f.get("anio"),1,9999) or not entero(f.get("mes"),1,12): return false
	return entero(f.get("dia"),1,dias_mes(int(f.anio),int(f.mes)))

static func valida(d: Variant) -> bool:
	if not d is Dictionary or not fecha_valida(d.get("fecha")): return false
	if not preload("res://misiones_diario.gd").valida(d.get("misiones",[])): return false
	if d.has("registro") and not preload("res://registro_diario.gd").valida(d.registro): return false
	var sesiones = d.get("sesiones")
	if not sesiones is Array or sesiones.size() > MAX_SESIONES: return false
	var anterior := 0
	for s in sesiones:
		if not s is Dictionary or not fecha_valida(s.get("fecha")): return false
		var actual := clave(s.fecha)
		if actual < anterior: return false
		anterior = actual
		if not s.get("titulo") is String or s.titulo.strip_edges().is_empty() or s.titulo.length() > 80 or s.titulo.contains("\n") or s.titulo.contains("\r"): return false
		if not s.get("resumen") is String or s.resumen.length() > MAX_RESUMEN: return false
	return true

static func fecha_texto(f: Dictionary) -> String:
	return "%02d/%02d/%04d" % [int(f.dia),int(f.mes),int(f.anio)]

static func clave(f: Dictionary) -> int:
	return int(f.anio)*10000 + int(f.mes)*100 + int(f.dia)

func construir(mesa) -> void:
	m = mesa
	hide()
	m.ui.etiqueta(self,"SOLO MÁSTER · DIARIO DE CAMPAÑA",12,m.ORO)
	m.ui.ayuda(self,"Calendario gregoriano · día, mes y año de la campaña")
	var fila = m.fila(self)
	for par in [[dia,31,"Día"],[mes,12,"Mes"],[anio,9999,"Año"]]:
		var campo: SpinBox = par[0]
		campo.min_value = 1
		campo.max_value = par[1]
		campo.step = 1
		campo.tooltip_text = par[2]
		campo.custom_minimum_size.x = 76 if campo != anio else 92
		fila.add_child(campo)
	var fecha_botones = m.ui.columnas(self,3)
	var fijar = m.boton(fecha_botones,"Fijar",fijar_fecha)
	fijar.tooltip_text = "Fijar fecha"
	m.expandir(fijar)
	var avanzar_btn = m.boton(fecha_botones,"+1 día",avanzar)
	avanzar_btn.tooltip_text = "Avanzar un día"
	m.expandir(avanzar_btn)
	var cerrar_btn = m.boton(fecha_botones,"Cerrar",m.cancelar)
	cerrar_btn.tooltip_text = "Cerrar diario"
	m.expandir(cerrar_btn)
	ultimo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(ultimo)
	add_child(HSeparator.new())
	m.ui.etiqueta(self,"SESIONES",12,m.ORO)
	var seleccion_sesion = m.ui.columnas(self,2)
	seleccion_sesion.add_child(lista)
	m.expandir(lista)
	lista.item_selected.connect(elegir)
	var nueva_btn = m.boton(seleccion_sesion,"Nueva",nueva)
	nueva_btn.tooltip_text = "Nueva sesión"
	titulo.max_length = 80
	titulo.placeholder_text = "Título de la sesión"
	add_child(titulo)
	resumen.placeholder_text = "Resumen privado de la sesión…"
	resumen.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	resumen.custom_minimum_size.y = 120
	add_child(resumen)
	fila = m.fila(self)
	m.boton(fila,"Guardar sesión",guardar_sesion)
	m.boton(fila,"Eliminar",pedir_eliminar)
	estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(estado)
	add_child(misiones)
	misiones.construir(m,self)
	add_child(registro)
	registro.construir(m,self)

func abrir() -> void:
	m.cancelar()
	m.ui.activar(self,"diario")
	var d: Dictionary = m.datos.get("diario", {"fecha":{"dia":1,"mes":1,"anio":1},"sesiones":[]})
	cargando = true
	dia.value = d.fecha.dia
	mes.value = d.fecha.mes
	anio.value = d.fecha.anio
	cargando = false
	refrescar(-1)
	misiones.abrir()
	registro.abrir()

func fecha_formulario() -> Dictionary:
	return {"dia":int(dia.value),"mes":int(mes.value),"anio":int(anio.value)}

func diario() -> Dictionary:
	if not m.datos.has("diario"):
		m.datos.diario = {"fecha":{"dia":1,"mes":1,"anio":1},"sesiones":[]}
	return m.datos.diario

func fijar_fecha() -> void:
	var f := fecha_formulario()
	if not fecha_valida(f):
		estado.text = "La fecha no existe en el calendario gregoriano."
		return
	if diario().fecha != f:
		diario().fecha = f
		m.marcar()
	estado.text = "Fecha de campaña: " + fecha_texto(f)

func avanzar() -> void:
	var f: Dictionary = m.datos.get("diario", {"fecha":{"dia":1,"mes":1,"anio":1}}).fecha.duplicate()
	if f.anio == 9999 and f.mes == 12 and f.dia == 31:
		estado.text = "Se alcanzó la última fecha disponible."
		return
	f.dia += 1
	if f.dia > dias_mes(f.anio,f.mes):
		f.dia = 1
		f.mes += 1
		if f.mes > 12: f.mes = 1; f.anio += 1
	dia.value = f.dia
	mes.value = f.mes
	anio.value = f.anio
	fijar_fecha()

func refrescar(indice: int) -> void:
	var sesiones: Array = m.datos.get("diario",{}).get("sesiones",[])
	lista.clear()
	for i in sesiones.size():
		lista.add_item(fecha_texto(sesiones[i].fecha)+" · "+sesiones[i].titulo)
	if sesiones.is_empty():
		ultimo.text = "Todavía no hay sesiones registradas."
	else:
		var s: Dictionary = sesiones.back()
		var extracto: String = s.resumen.left(300)
		if s.resumen.length() > 300: extracto += "…"
		ultimo.text = "Última sesión: "+fecha_texto(s.fecha)+" · "+s.titulo+"\n"+extracto
	if indice >= 0 and indice < sesiones.size():
		lista.select(indice)
		elegir(indice)
	else: nueva()

func nueva() -> void:
	seleccion = -1
	lista.select(-1)
	titulo.clear()
	resumen.clear()
	estado.text = "Nueva sesión: se registrará con la fecha actual de campaña."

func elegir(i: int) -> void:
	var sesiones: Array = m.datos.get("diario",{}).get("sesiones",[])
	if i < 0 or i >= sesiones.size(): return
	seleccion = i
	titulo.text = sesiones[i].titulo
	resumen.text = sesiones[i].resumen
	estado.text = "Editando sesión del " + fecha_texto(sesiones[i].fecha)

func guardar_sesion() -> void:
	var nombre := titulo.text.strip_edges()
	if nombre.is_empty() or nombre.contains("\n") or nombre.contains("\r") or resumen.text.length() > MAX_RESUMEN:
		estado.text = "Indicá un título y un resumen de hasta 12 000 caracteres."
		return
	var sesiones: Array = diario().sesiones
	if seleccion < 0 and sesiones.size() >= MAX_SESIONES:
		estado.text = "Se alcanzó el límite de 500 sesiones."
		return
	var f: Dictionary = diario().fecha.duplicate() if seleccion < 0 else sesiones[seleccion].fecha
	var entrada := {"fecha":f,"titulo":nombre,"resumen":resumen.text}
	if seleccion >= 0: sesiones.remove_at(seleccion)
	var pos := 0
	while pos < sesiones.size() and clave(sesiones[pos].fecha) <= clave(f): pos += 1
	sesiones.insert(pos,entrada)
	m.marcar()
	refrescar(pos)
	estado.text = "Sesión guardada en la mesa. Guardá la partida para conservarla."

func pedir_eliminar() -> void:
	if seleccion >= 0: m.preguntar("Eliminar esta sesión del diario",eliminar,true)

func eliminar() -> void:
	if seleccion < 0: return
	diario().sesiones.remove_at(seleccion)
	m.marcar()
	refrescar(-1)
	estado.text = "Sesión eliminada. Guardá la partida para conservar el cambio."
