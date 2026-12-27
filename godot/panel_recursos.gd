extends VBoxContainer

const R = preload("res://recursos.gd")
var m
var fichas := OptionButton.new()
var disponibles := []
var maximos := []
var defensas := {}
var concentracion := Label.new()
var cortar: Button
var descanso: Button
var revisando := false

func construir(mesa) -> void:
	m = mesa
	hide()
	size_flags_vertical = SIZE_EXPAND_FILL
	var base := VBoxContainer.new()
	add_child(base)
	base.add_child(fichas)
	fichas.item_selected.connect(func(i):
		m.elegido = i
		cargar(i)
		m.actualizar())
	base.size_flags_vertical = SIZE_EXPAND_FILL
	fichas.fit_to_longest_item = false
	var h := TabContainer.new()
	h.size_flags_vertical = SIZE_EXPAND_FILL
	base.add_child(h)
	var izq := GridContainer.new()
	izq.columns = 3
	izq.name = "Espacios"
	h.add_child(izq)
	for texto in ["Nivel","Quedan","Máximo"]: rotulo(izq,texto)
	for j in 9:
		rotulo(izq,"N%d"%(j+1))
		for destino in [disponibles,maximos]:
			var n := SpinBox.new()
			n.max_value = 99
			n.custom_minimum_size.x = 92
			m.expandir(n)
			izq.add_child(n)
			destino.append(n)
			n.value_changed.connect(cambiar.bind(j,n))

	var der := VBoxContainer.new()
	der.name = "Defensas"
	h.add_child(der)
	rotulo(der,"Defensas por tipo de daño")
	var lista := ScrollContainer.new()
	lista.custom_minimum_size = Vector2(270,140)
	lista.size_flags_vertical = SIZE_EXPAND_FILL
	der.add_child(lista)
	var tabla := GridContainer.new()
	tabla.columns = 2
	lista.add_child(tabla)
	for nombre in R.TIPOS:
		rotulo(tabla,nombre)
		var opcion := OptionButton.new()
		for texto in R.DEFENSAS: opcion.add_item(texto)
		tabla.add_child(opcion)
		defensas[nombre] = opcion
		opcion.item_selected.connect(defender.bind(nombre))
	base.add_child(concentracion)
	concentracion.modulate = m.ORO
	var acciones = m.ui.columnas(base,2)
	cortar = m.boton(acciones,"Cortar concentración",interrumpir)
	descanso = m.boton(acciones,"Descanso largo",descansar)
	m.expandir(cortar)
	m.expandir(descanso)
	descanso.tooltip_text = "Fuera del combate. También termina la concentración."


func rotulo(padre: Control,texto: String) -> void:
	var l := Label.new()
	l.text = texto
	padre.add_child(l)

func abrir() -> void:
	if m.escena.fichas.is_empty():
		m.cancelar()
		m.ui.activar(m.ui.vacio,"recursos")
		m.aviso.text = "Primero colocá una ficha."
		return
	fichas.clear()
	for i in m.escena.fichas.size(): fichas.add_item(m.combate.nombre(i))
	var indice: int = m.magia.emisor.selected if m.magia.visible else m.elegido
	if indice<0: indice = maxi(0,m.combate.activo())
	fichas.select(indice)
	cargar(indice)
	m.cancelar()
	m.elegido = indice
	m.ui.activar(self,"recursos")
	m.actualizar()
	m.aviso.text = "Los cambios se aplican al instante · Guardá la partida"

func cargar(i: int) -> void:
	revisando = true
	var r = m.escena.fichas[i].recursos
	for j in 9:
		maximos[j].set_value_no_signal(r.maximos[j])
		disponibles[j].max_value = r.maximos[j]
		disponibles[j].set_value_no_signal(r.actual[j])
	for nombre in defensas: defensas[nombre].select(int(r.defensas.get(nombre,0)))
	concentracion.text = "Concentración · "+r.concentracion.get("nombre","Ninguna")
	cortar.disabled = r.concentracion.is_empty()
	descanso.disabled = m.combate.activo()>=0
	revisando = false

func cambiar(v: float,j: int,control: SpinBox) -> void:
	if revisando: return
	var r = m.escena.fichas[fichas.selected].recursos
	m.combate.ultimo = m.combate.instantanea()
	if control==maximos[j]:
		var usados: int = r.maximos[j]-r.actual[j]
		r.maximos[j] = int(v)
		r.actual[j] = maxi(0,int(v)-usados)
		cargar(fichas.selected)
	else:
		r.actual[j] = int(v)
	aplicar()

func defender(i: int,nombre: String) -> void:
	m.combate.ultimo = m.combate.instantanea()
	m.escena.fichas[fichas.selected].recursos.defensas[nombre] = i
	aplicar()

func interrumpir() -> void:
	m.combate.ultimo = m.combate.instantanea()
	m.escena.fichas[fichas.selected].recursos.concentracion.clear()
	m.combate.anotar(m.combate.nombre(fichas.selected)+" termina la concentración")
	cargar(fichas.selected)
	aplicar()

func descansar() -> void:
	if m.combate.activo()>=0: return
	m.combate.ultimo = m.combate.instantanea()
	R.descanso(m.escena.fichas[fichas.selected])
	cargar(fichas.selected)
	aplicar()

func aplicar() -> void:
	m.marcar()
	if m.magia.visible:
		m.magia.espacios()
		m.magia.actualizar_registro()

