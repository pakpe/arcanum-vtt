extends VBoxContainer

const T = preload("res://reliquias.gd")
const Eq = preload("res://equipo.gd")
var m
var clientes := OptionButton.new()
var tiendas := preload("res://botones_opcion.gd").new()
var ofertas := GridContainer.new()
var saldo: Label
var titulo: Label
var descripcion: Label
var aviso: Label
var foto := TextureRect.new()
var comprar: Button
var vender: Button
var romper: Button
var deshacer: Button
var elegido := ""
var rng := RandomNumberGenerator.new()
var pulso: Tween

func construir(mesa) -> void:
	m = mesa
	hide()
	visibility_changed.connect(func():
		if not visible and pulso: pulso.kill())
	add_theme_constant_override("separation",6)
	clientes.fit_to_longest_item = false
	add_child(clientes)
	clientes.item_selected.connect(func(_i): actualizar())
	saldo = m.ui.ayuda(self,"")
	saldo.modulate = m.ORO
	tiendas.opciones(["Alquimista","Orfebre"])
	tiendas.item_selected.connect(cambiar)
	add_child(tiendas)
	ofertas.columns = 3
	add_child(ofertas)
	var fila = m.fila(self)
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	foto.custom_minimum_size = Vector2(90,90)
	fila.add_child(foto)
	var texto := VBoxContainer.new()
	m.expandir(texto)
	fila.add_child(texto)
	titulo = m.ui.ayuda(texto,"")
	titulo.add_theme_font_size_override("font_size",17)
	descripcion = m.ui.ayuda(texto,"")
	fila = m.fila(self)
	comprar = m.boton(fila,"Comprar",operar.bind(false))
	vender = m.boton(fila,"Vender",operar.bind(true))
	m.expandir(comprar)
	m.expandir(vender)
	var servicios = m.ui.columnas(self,2)
	romper = m.boton(servicios,"Purificar",purificar)
	romper.tooltip_text = "Romper maldición · 50 oro"
	m.expandir(romper)
	var botin = m.boton(servicios,"Botín",sortear)
	botin.tooltip_text = "Botín aleatorio a la reserva"
	m.expandir(botin)
	add_child(HSeparator.new())
	aviso = m.ui.ayuda(self,"")
	aviso.modulate = m.VERDE
	var navegacion = m.ui.columnas(self,2)
	deshacer = m.boton(navegacion,"Deshacer",revertir)
	deshacer.tooltip_text = "Deshacer operación"
	m.expandir(deshacer)
	var volver = m.boton(navegacion,"Volver",m.cancelar)
	volver.tooltip_text = "Volver a la mesa"
	m.expandir(volver)

func abrir() -> void:
	m.cancelar()
	m.botin.colocar = false
	m.ui.activar(self,"mercado")
	clientes.clear()
	for i in m.escena.fichas.size(): clientes.add_item(m.combate.nombre(i))
	if m.elegido>=0: clientes.select(m.elegido)
	clientes.disabled = clientes.item_count==0
	clientes.visible = not clientes.disabled
	aviso.text = ""
	cambiar(tiendas.selected)

func cambiar(i: int) -> void:
	for b in ofertas.get_children():
		ofertas.remove_child(b)
		b.queue_free()
	for id in T.DATOS:
		if (T.DATOS[id][4]=="uso")!=(i==0): continue
		var b: Button = m.boton(ofertas,"",elegir.bind(id))
		T.boton(b,id,60)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.toggle_mode = true
		b.set_meta("id",id)
		b.accessibility_name = Eq.nombre(id)
		m.expandir(b)
	elegir(ofertas.get_child(0).get_meta("id"))

func elegir(id: String) -> void:
	elegido = id
	for b in ofertas.get_children(): b.set_pressed_no_signal(b.get_meta("id")==id)
	var d = T.DATOS[id]
	foto.texture = T.icono(id)
	if pulso: pulso.kill()
	foto.self_modulate = Color.WHITE
	if id in T.CARGAS or id in ["pocion_luz","pocion_verde"]:
		pulso = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		pulso.tween_property(foto,"self_modulate",Color(1.35,1.35,1.35),1.2)
		pulso.tween_property(foto,"self_modulate",Color.WHITE,1.2)
	titulo.text = d[0]
	titulo.modulate = Color(T.COLORES[d[1]])
	descripcion.text = T.detalle(id)
	comprar.text = "Comprar · %d"%d[2]
	vender.text = "Vender · %d"%floori(d[2]*0.5)
	actualizar()

func cliente() -> Dictionary:
	if clientes.selected<0 or clientes.selected>=m.escena.fichas.size(): return {}
	return m.escena.fichas[clientes.selected]

func inventario(f: Dictionary) -> Dictionary:
	return f.get("hoja",m.hoja.bases[f.id])

func actualizar() -> void:
	var f := cliente()
	var h := inventario(f) if not f.is_empty() else {}
	var oro := int(h.get("oro",0))
	var n := 0
	for item in h.get("items",[]):
		if item.size()==3 and item[2]==elegido: n+=int(item[1])
	var precio: int = T.DATOS[elegido][2]
	var equipado: bool = h.get("equipo",{}).get(Eq.tipo(elegido),"")==elegido
	saldo.text = "%d oro · %d en inventario"%[oro,n] if not f.is_empty() else "Colocá una ficha para comerciar."
	if equipado: saldo.text+=" · Equipado"
	comprar.disabled = oro<precio or (n==0 and h.get("items",[]).size()>=200)
	vender.disabled = n<1 or (n==1 and equipado) or oro+floori(precio*0.5)>999999
	vender.tooltip_text = "Desequipá la última unidad antes de venderla." if equipado else "Venta por la mitad del valor."
	romper.visible = h.get("equipo",{}).get("anillo","")=="anillo_sangre"
	romper.disabled = oro<50
	deshacer.disabled = not m.combate.ultimo.has("mercado")

func operar(venta: bool) -> void:
	actualizar()
	if (venta and vender.disabled) or (not venta and comprar.disabled): return
	var f := cliente()
	var h := inventario(f).duplicate(true)
	var precio: int = T.DATOS[elegido][2]
	var pos := -1
	for j in h.items.size():
		var a = h.items[j]
		if a.size()==3 and a[2]==elegido and (venta or a[1]<9999):
			pos = j
			break
	if venta:
		if pos<0: return
		h.items[pos][1]-=1
		if h.items[pos][1]==0: h.items.remove_at(pos)
		h.oro = int(h.get("oro",0))+floori(precio*0.5)
	else:
		if pos>=0: h.items[pos][1]+=1
		elif h.items.size()<200: h.items.append([Eq.nombre(elegido),1,elegido])
		else: return
		h.oro = int(h.get("oro",0))-precio
	aplicar(f,h,("Venta · " if venta else "Compra · ")+Eq.nombre(elegido))

func purificar() -> void:
	actualizar()
	if not romper.visible or romper.disabled: return
	var f := cliente()
	var h := inventario(f).duplicate(true)
	h.oro-=50
	h.equipo.anillo = ""
	aplicar(f,h,"Vínculo roto · Anillo de sangre")

func aplicar(f: Dictionary,h: Dictionary,texto: String) -> void:
	if not m.hoja.valida(h):
		aviso.text = "Revisá el inventario de la ficha."
		return
	if not f.has("hoja"): f.hoja = inventario(f).duplicate(true)
	var cambio = m.botin.guardar_cambio(f,"hoja")
	f.hoja = h
	m.panel_combate.atacante = -1
	registrar([cambio],m.combate.nombre(clientes.selected)+" · "+texto)

func sortear() -> void:
	var reserva = m.botin.reserva()
	if reserva.items.size()>=200:
		aviso.text = "La reserva está llena."
		return
	var id := T.elegir(rng)
	var cambio = m.botin.guardar_cambio(reserva,"items")
	reserva.items.append([Eq.nombre(id),1,id])
	registrar([cambio],"Reserva · "+Eq.nombre(id))

func registrar(cambios: Array,texto: String) -> void:
	for c in cambios: c.despues = m.botin.copia(c.ref[c.clave])
	m.combate.ultimo = {"transferencia":texto,"cambios":cambios,"mercado":true}
	m.combate.anotar(texto)
	aviso.text = texto
	m.marcar()
	actualizar()

func revertir() -> void:
	if not m.combate.ultimo.has("mercado"): return
	m.combate.deshacer()
	m.panel_combate.atacante = -1
	aviso.text = m.combate.datos.registro[0]
	m.marcar()
	actualizar()
