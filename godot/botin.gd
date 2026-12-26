extends Window

const Eq = preload("res://equipo.gd")
var m
var origen := OptionButton.new()
var destino := OptionButton.new()
var objetos := OptionButton.new()
var cantidad := SpinBox.new()
var monedas := SpinBox.new()
var estado := Label.new()
var nombre := LineEdit.new()
var lista := Label.new()
var catalogo := OptionButton.new()
var filtros := preload("res://filtro_equipo.gd").new()
var revertir: Button
var colocar := false
var referencias := []

func construir(mesa) -> void:
	m = mesa
	hide()
	transient = true
	exclusive = true
	borderless = true
	theme = m.theme
	size = Vector2i(720,520)
	close_requested.connect(cerrar)
	window_input.connect(func(e):
		if e.is_action_pressed("ui_cancel"): cerrar())
	var panel := PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel",m.ui.caja(Color("181d30"),Color("947552"),12,18))
	var v := VBoxContainer.new()
	panel.add_child(v)
	m.ui.etiqueta(v,"ARCANUM    /    BOTÍN Y TRANSFERENCIAS",17,m.ORO)
	var fila = m.fila(v)
	m.expandir(nombre)
	nombre.placeholder_text = "Nombre del cofre"
	nombre.max_length = 80
	nombre.text = "Cofre"
	fila.add_child(nombre)
	m.boton(fila,"Colocar cofre",func():
		colocar = true
		hide()
		m.cancelar()
		m.aviso.text = "Clic en el mapa para colocar el cofre · Esc cancela")
	m.ui.etiqueta(v,"Origen y destino",14,m.ORO)
	fila = m.fila(v)
	for o in [origen,destino]:
		fila.add_child(o)
		m.expandir(o)
		o.fit_to_longest_item = false
	origen.item_selected.connect(func(_i): actualizar())
	destino.item_selected.connect(func(_i): actualizar())
	lista.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lista.custom_minimum_size.y = 55
	v.add_child(lista)
	fila = m.fila(v)
	fila.add_child(objetos)
	m.expandir(objetos)
	cantidad.min_value = 1
	cantidad.max_value = 9999
	fila.add_child(cantidad)
	m.boton(fila,"Transferir objeto",transferir.bind(false))
	fila = m.fila(v)
	monedas.min_value = 1
	monedas.max_value = 999999
	fila.add_child(monedas)
	m.boton(fila,"Transferir monedas",transferir.bind(true))
	fila = m.fila(v)
	var item := LineEdit.new()
	item.placeholder_text = "Objeto nuevo para reserva del máster"
	item.max_length = 120
	fila.add_child(item)
	m.expandir(item)
	m.boton(fila,"Crear objeto",func():
		if item.text.strip_edges()!="" and reserva().items.size()<200:
			m.combate.ultimo.clear()
			reserva().items.append([item.text.strip_edges(),1])
			item.clear()
			m.marcar()
			recargar())
	m.boton(fila,"Añadir monedas",func():
		m.combate.ultimo.clear()
		reserva().oro = mini(999999,int(reserva().oro)+int(monedas.value))
		m.marcar()
		recargar())
	filtros.construir(v,catalogo)
	fila = m.fila(v)
	catalogo.fit_to_longest_item = false
	m.expandir(catalogo)
	fila.add_child(catalogo)
	for id in Eq.catalogo():
		catalogo.add_item(Eq.nombre(id))
		catalogo.set_item_metadata(catalogo.item_count-1,id)
	m.boton(fila,"Añadir del catálogo",func():
		var id: String = catalogo.get_item_metadata(catalogo.selected)
		if reserva().items.size()>=200: return
		reserva().items.append([catalogo.get_item_text(catalogo.selected),1,id])
		m.combate.ultimo.clear()
		m.marcar()
		recargar())
	estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	estado.max_lines_visible = 2
	estado.modulate = m.ORO
	v.add_child(estado)
	fila = m.fila(v)
	revertir = m.boton(fila,"Deshacer transferencia",deshacer)
	m.expandir(revertir)
	m.boton(fila,"Cerrar",cerrar)

func deshacer() -> void:
	if not m.combate.ultimo.has("transferencia"): return
	m.combate.deshacer()
	m.marcar()
	actualizar()
	estado.text = m.combate.datos.registro[0]

func reserva() -> Dictionary:
	if not m.escena.has("reserva"): m.escena.reserva = {"items":[],"oro":0}
	return m.escena.reserva

func abrir() -> void:
	recargar()
	popup_centered()

func abrir_en(indice: int) -> void:
	recargar()
	if indice>=0 and indice<referencias.size(): origen.select(indice)
	actualizar()
	popup_centered()

func cerrar() -> void:
	hide()

func colocar_en(pos: Vector2) -> void:
	if not Rect2(m.origen,m.dimensiones()).has_point(pos): return
	if not m.escena.has("cofres"): m.escena.cofres = []
	if m.escena.cofres.size()>=200:
		colocar = false
		m.aviso.text = "Se alcanzó el límite de cofres."
		return
	var c := {"nombre":nombre.text.strip_edges() if nombre.text.strip_edges()!="" else "Cofre","items":[],"oro":0}
	m.situar(c,pos)
	m.escena.cofres.append(c)
	colocar = false
	m.marcar()
	m.aviso.text = "Cofre colocado · Abrí Botín para llenarlo"

func recargar() -> void:
	filtros.actualizar(m.biblioteca)
	referencias = [reserva()]
	var nombres := ["Reserva del máster"]
	for i in m.escena.fichas.size():
		var f = m.escena.fichas[i]
		# El inventario se materializa una sola vez por ficha.
		if not f.has("hoja"):
			var h = m.hoja.bases[f.id].duplicate(true)
			h.items = h.items.duplicate(true)
			h.equipo = Eq.inicial(h)
			if h.equipo.proteccion!="":
				var id: String = h.equipo.proteccion
				var encontrado := false
				for a in h.items:
					if Eq.identificar(a[0])==id: encontrado = true
				if not encontrado: h.items.append([Eq.nombre(id),1,id])
			for a in h.items:
				var id := Eq.identificar(a[0])
				if a.size()==2 and id!="": a.append(id)
			f.hoja = h
		if not f.hoja.has("oro"): f.hoja.oro = 0
		referencias.append(f.hoja)
		nombres.append(m.combate.nombre(i)+(" · caído" if f.pg<=0 else ""))
	for c in m.escena.get("cofres",[]):
		referencias.append(c)
		nombres.append(c.nombre)
	origen.clear()
	destino.clear()
	for n in nombres:
		origen.add_item(n)
		destino.add_item(n)
	if nombres.size()>1: destino.select(1)
	actualizar()

func actualizar() -> void:
	revertir.disabled = not m.combate.ultimo.has("transferencia")
	revertir.tooltip_text = m.combate.ultimo.get("transferencia","")
	objetos.clear()
	if origen.selected<0: return
	var a = referencias[origen.selected]
	lista.text = "Monedas de oro · %d"%a.get("oro",0)
	for item in a.items:
		objetos.add_item("%s × %d"%[item[0],item[1]])
	estado.text = "Elegí origen, destino y cantidad. La reserva permite preparar el botín."

func transferir(es_oro: bool) -> void:
	if origen.selected==destino.selected or destino.selected<0 or origen.selected<0:
		estado.text = "Elegí dos contenedores diferentes."
		return
	var a: Dictionary = referencias[origen.selected]
	var b: Dictionary = referencias[destino.selected]
	var n := int(monedas.value if es_oro else cantidad.value)
	var detalle := "%d monedas de oro"%n
	var cambios := []
	if es_oro:
		if int(a.get("oro",0))<n or int(b.get("oro",0))+n>999999:
			estado.text = "Monedas insuficientes o destino lleno."
			return
		cambios = [guardar_cambio(a,"oro"),guardar_cambio(b,"oro")]
		a.oro -= n
		b.oro = int(b.get("oro",0))+n
	else:
		var i := objetos.selected
		if i<0 or i>=a.items.size() or a.items[i][1]<n or b.items.size()>=200:
			estado.text = "Cantidad insuficiente o inventario lleno."
			return
		var item: Array = a.items[i].duplicate()
		detalle = "%s × %d"%[item[0],n]
		cambios = [guardar_cambio(a,"items"),guardar_cambio(b,"items")]
		if item.size()==2:
			var id := Eq.identificar(item[0])
			if id!="": item.append(id)
		# Desequipar antes de retirar el último ejemplar.
		if a.has("equipo") and item.size()==3 and a.items[i][1]==n:
			var id: String = item[2]
			var k := Eq.tipo(id)
			var queda := false
			for j in a.items.size():
				if j!=i and a.items[j].size()==3 and a.items[j][2]==id:
					queda = true
					break
			if not queda and k!="uso" and a.equipo.get(k,"")==id:
				if id in Eq.T.VINCULO:
					estado.text = "Desvinculá la reliquia antes de transferirla."
					return
				cambios.append(guardar_cambio(a,"equipo"))
				a.equipo[k] = ""
				if k=="arma": a.equipo.doble = false
		item[1] = n
		b.items.append(item)
		a.items[i][1] -= n
		if a.items[i][1]==0: a.items.remove_at(i)
	for cambio in cambios:
		cambio.despues = copia(cambio.ref[cambio.clave])
	var ruta := "%s → %s"%[origen.get_item_text(origen.selected),destino.get_item_text(destino.selected)]
	var resumen := "%s · %s"%[detalle,ruta]
	m.combate.ultimo = {"transferencia":resumen,"cambios":cambios}
	m.combate.anotar("Transferencia · "+resumen)
	m.marcar()
	actualizar()
	estado.text = resumen

func copia(valor: Variant) -> Variant:
	return valor.duplicate(true) if valor is Array or valor is Dictionary else valor

func guardar_cambio(ref: Dictionary, clave: String) -> Dictionary:
	return {"ref":ref,"clave":clave,"antes":copia(ref.get(clave,0))}
