extends VBoxContainer

const Arte = preload("res://escenografia.gd")
const NOMBRES := ["Fondo","Objetos","Fichas","Superior","Notas privadas","Áreas"]
const DESTINOS := ["Fondo","Objetos","Superior"]
var m
var tipo := preload("res://botones_opcion.gd").new()
var controles := {}
var lista := OptionButton.new()
var capa := preload("res://botones_opcion.gd").new()
var tam := HSlider.new()
var giro := HSlider.new()
var texto := LineEdit.new()
var ajustes := VBoxContainer.new()
var ayuda := Label.new()
var seleccionado := {}
var texturas := {}
var pendiente := -1
var arrastre := false
var offset := Vector2.ZERO
var paso_arrastre := {}

static func numero(v: Variant,a: float,b: float) -> bool:
	return (v is float or v is int) and v>=a and v<=b

static func valida(e: Dictionary) -> bool:
	var objetos = e.get("entorno",[])
	if not objetos is Array or objetos.size()>120: return false
	var ocultas = e.get("capas_ocultas",[])
	if not ocultas is Array or ocultas.size()>NOMBRES.size(): return false
	for k in ocultas:
		if k not in NOMBRES: return false
	for obj in objetos:
		if not obj is Dictionary or not numero(obj.get("x"),0,1) or not numero(obj.get("y"),0,1): return false
		if not numero(obj.get("tipo"),0,5) or obj.tipo!=int(obj.tipo): return false
		if obj.tipo==5:
			if obj.has("efecto_visual") or obj.get("capa")!="Notas privadas" or not obj.get("texto") is String or obj.texto.length()>160: return false
		else:
			if obj.get("capa") not in DESTINOS or not numero(obj.get("tam"),.4,6) or not numero(obj.get("giro"),0,360): return false
			if not preload("res://efectos.gd").valido(obj): return false
	return true

func construir(mesa) -> void:
	m = mesa
	hide()
	add_theme_constant_override("separation",7)
	m.ui.etiqueta(self,"CAPAS VISIBLES",12,m.ORO)
	var rejilla := GridContainer.new()
	rejilla.columns = 2
	add_child(rejilla)
	for k in NOMBRES:
		var c := CheckBox.new()
		c.text = k
		c.toggled.connect(mostrar.bind(k))
		rejilla.add_child(c)
		controles[k] = c
	add_child(HSeparator.new())
	m.ui.etiqueta(self,"ENTORNO",12,m.ORO)
	tipo.opciones(["Roble","Arbusto","Mesa","Silla","Niebla"])
	tipo.item_selected.connect(iniciar)
	for i in Arte.TIPOS.size():
		var b := tipo.get_child(i) as Button
		b.icon = load("res://assets/entorno/"+Arte.ICONOS[i]+".jpg")
		b.expand_icon = true
		b.custom_minimum_size.y = 48
		b.add_theme_constant_override("icon_max_width",36)
		b.tooltip_text = Arte.TIPOS[i]
	add_child(tipo)
	var fila = m.fila(self)
	tipo.select(-1)
	var nota = m.boton(fila,"+ Nota privada",iniciar.bind(5))
	m.expandir(nota)
	var volver = m.boton(fila,"Volver",m.cancelar)
	volver.tooltip_text = "Volver a la mesa"
	m.expandir(volver)
	ayuda = m.ui.ayuda(self,"")
	lista.fit_to_longest_item = false
	lista.item_selected.connect(func(i): elegir(objetos()[i]))
	add_child(lista)
	add_child(ajustes)
	texto.placeholder_text = "Solo para el máster"
	texto.max_length = 160
	ajustes.add_child(texto)
	texto.text_changed.connect(func(v):
		if seleccionado.get("tipo")!=5: return
		if seleccionado.get("texto","")==v: return
		var paso: Dictionary = m.edicion.preparar("entorno",seleccionado)
		seleccionado.texto = v
		m.edicion.registrar(paso)
		m.marcar())
	capa.columns = 3
	capa.opciones(DESTINOS)
	capa.item_selected.connect(func(i):
		var paso: Dictionary = m.edicion.preparar("entorno",seleccionado)
		seleccionado.capa = DESTINOS[i]
		mostrar(true,seleccionado.capa)
		elegir(seleccionado)
		m.edicion.registrar(paso))
	ajustes.add_child(capa)
	for par in [[tam,"Tamaño",.4,6.,.1],[giro,"Giro",0.,360.,5.]]:
		var h = m.fila(ajustes)
		m.ui.etiqueta(h,par[1],14).custom_minimum_size.x = 75
		var slider: HSlider = par[0]
		slider.min_value = par[2]
		slider.max_value = par[3]
		slider.step = par[4]
		h.add_child(slider)
		m.expandir(slider)
		slider.value_changed.connect(modificar.bind("tam" if slider==tam else "giro"))
	var orden = m.fila(ajustes)
	m.expandir(m.boton(orden,"Al frente",ordenar.bind(true)))
	m.expandir(m.boton(orden,"Al fondo",ordenar.bind(false)))
	var acciones = m.ui.columnas(ajustes,2)
	m.expandir(m.boton(acciones,"Aplicar efectos",efecto))
	m.expandir(m.boton(acciones,"Retirar",retirar))
	m.edicion.construir(self)

func objetos() -> Array:
	return m.escena.get("entorno",[])

func activa(k: String) -> bool:
	return k not in m.escena.get("capas_ocultas",[])

func mostrar(ver: bool,k: String) -> void:
	if not m.escena.has("capas_ocultas"): m.escena.capas_ocultas = []
	var ocultas: Array = m.escena.capas_ocultas
	if ver: ocultas.erase(k)
	elif not ocultas.has(k): ocultas.append(k)
	controles[k].set_pressed_no_signal(ver)
	if not ver and seleccionado.get("capa")==k: elegir({})
	if not ver and k=="Fichas": m.elegido = -1
	m.marcar()

func abrir() -> void:
	m.cancelar()
	m.botin.colocar = false
	m.ui.activar(self,"capas")
	for k in NOMBRES: controles[k].set_pressed_no_signal(activa(k))
	elegir({})

func cancelar() -> void:
	hide()
	pendiente = -1
	arrastre = false
	paso_arrastre = {}
	seleccionado = {}

func elegir(obj: Dictionary) -> void:
	pendiente = -1
	tipo.select(-1)
	seleccionado = obj
	ayuda.text = "Elegí o arrastrá un objeto del mapa."
	lista.clear()
	for i in objetos().size():
		var o: Dictionary = objetos()[i]
		var titulo: String = "Nota privada" if o.tipo==5 else Arte.TIPOS[int(o.tipo)]
		lista.add_item("%d · %s · %s"%[i+1,titulo,o.capa])
		if is_same(o,obj): lista.select(i)
	if obj.is_empty(): lista.select(-1)
	lista.disabled = objetos().is_empty()
	if obj.is_empty(): lista.text = "Seleccionar objeto…"
	ajustes.visible = not obj.is_empty()
	m.marcas.queue_redraw()
	m.edicion.actualizar()
	if obj.is_empty(): return
	var nota: bool = obj.tipo==5
	for c in ajustes.get_children(): c.visible = not nota
	texto.visible = nota
	ajustes.get_child(-1).show()
	if nota: texto.text = obj.texto
	else:
		capa.select(DESTINOS.find(obj.capa))
		tam.set_value_no_signal(obj.tam)
		giro.set_value_no_signal(obj.giro)

func iniciar(i: int) -> void:
	elegir({})
	if objetos().size()>=120:
		ayuda.text = "Máximo de 120 elementos por mapa."
		return
	pendiente = i
	if i<Arte.TIPOS.size(): tipo.select(i)
	ayuda.text = "Clic en el mapa para colocar. Esc cancela."

func modificar(v: float,k: String) -> void:
	if seleccionado.is_empty(): return
	var paso: Dictionary = m.edicion.preparar("entorno",seleccionado)
	seleccionado[k] = v
	m.edicion.registrar(paso)
	m.marcar()

func quitar_seleccion() -> void:
	for i in objetos().size():
		if is_same(objetos()[i],seleccionado):
			objetos().remove_at(i)
			return

func ordenar(frente: bool) -> void:
	if seleccionado.is_empty(): return
	var paso: Dictionary = m.edicion.preparar("entorno",seleccionado)
	quitar_seleccion()
	if frente: objetos().append(seleccionado)
	else: objetos().push_front(seleccionado)
	elegir(seleccionado)
	m.edicion.registrar(paso)
	m.marcar()

func retirar() -> void:
	if seleccionado.is_empty(): return
	var paso: Dictionary = m.edicion.preparar("entorno",seleccionado)
	quitar_seleccion()
	elegir({})
	m.edicion.registrar(paso)
	m.marcar()

func efecto() -> void:
	var obj := seleccionado
	if obj.is_empty() or obj.tipo==5: return
	m.efectos.abrir()
	m.efectos.seleccionar("entorno",obj)

func posicion(obj: Dictionary) -> Vector2:
	return Vector2(obj.x,obj.y)*m.mapa.get_size()

func buscar(pos: Vector2,orden: Array) -> Dictionary:
	for k in orden:
		if not activa(k): continue
		for i in range(objetos().size()-1,-1,-1):
			var o: Dictionary = objetos()[i]
			if o.capa!=k: continue
			var delta: Vector2 = pos-m.origen-posicion(o)*m.factor()
			if o.tipo==5:
				if delta.length()<16: return o
			else:
				var lado: float = o.tam*m.config.paso*m.factor()
				var q := delta.rotated(-deg_to_rad(o.giro))
				if o.tipo in [2,3]:
					if absf(q.x)<=lado*.5 and absf(q.y)<=lado*.38: return o
				elif q.length()<=lado*.5: return o
	return {}

func entrada(e: InputEvent) -> bool:
	if e is InputEventMouseMotion and arrastre and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var uv: Vector2 = ((e.position+offset-m.origen)/m.dimensiones()).clamp(Vector2.ZERO,Vector2.ONE)
		seleccionado.x = uv.x
		seleccionado.y = uv.y
		m.marcar()
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT: return false
	if not e.pressed:
		if arrastre and not paso_arrastre.is_empty(): m.edicion.registrar(paso_arrastre)
		arrastre = false
		paso_arrastre = {}
		return true
	arrastre = false
	texto.release_focus()
	var uv: Vector2 = (e.position-m.origen)/m.dimensiones()
	if not Rect2(Vector2.ZERO,Vector2.ONE).has_point(uv): return true
	if pendiente>=0:
		var obj := {"tipo":pendiente,"x":uv.x,"y":uv.y}
		if pendiente==5: obj.merge({"capa":"Notas privadas","texto":""})
		else: obj.merge({"capa":"Superior" if pendiente==4 else "Objetos","tam":Arte.TAM[pendiente],"giro":0.0})
		var paso: Dictionary = m.edicion.preparar("entorno",obj)
		if not m.escena.has("entorno"): m.escena.entorno = []
		objetos().append(obj)
		mostrar(true,obj.capa)
		m.edicion.registrar(paso)
		elegir(obj)
		if obj.tipo==5: texto.grab_focus()
	else:
		elegir(buscar(e.position,["Notas privadas","Superior","Objetos","Fondo"]))
		if not seleccionado.is_empty():
			arrastre = true
			paso_arrastre = m.edicion.preparar("entorno",seleccionado)
			offset = m.origen+posicion(seleccionado)*m.factor()-e.position
	return true

# Componer la madera y el follaje una sola vez, incluso en escenas animadas.
func preparar() -> void:
	for o in objetos():
		var i := int(o.tipo)
		if i>=4 or texturas.has(i): continue
		var vista := SubViewport.new()
		vista.size = Vector2i(512,512)
		vista.transparent_bg = true
		vista.disable_3d = true
		vista.gui_disable_input = true
		vista.render_target_update_mode = SubViewport.UPDATE_ONCE
		var arte := Control.new()
		arte.size = vista.size
		arte.draw.connect(dibujar_modelo.bind(arte,i))
		vista.add_child(arte)
		m.add_child(vista)
		texturas[i] = vista.get_texture()

func dibujar_modelo(t: Control,i: int) -> void:
	Arte.pintar(t,i)

func dibujar(t: Control,base: Vector2,escala: float,publico: bool,k: String) -> void:
	if not activa(k): return
	for o in objetos():
		if o.capa!=k or o.tipo==5: continue
		var pos := posicion(o)
		if publico and m.niebla.oculta(pos) and not m.luz.visible(pos): continue
		var p := base+pos*escala
		var lado: float = o.tam*m.config.paso*escala
		var imagen: Texture2D = m.efectos.animaciones.textura(5) if o.tipo==4 else texturas.get(int(o.tipo))
		if imagen:
			t.draw_set_transform(p,deg_to_rad(o.giro))
			t.draw_texture_rect(imagen,Rect2(-Vector2.ONE*lado*.5,Vector2.ONE*lado),false)
			t.draw_set_transform(Vector2.ZERO)
		m.efectos.dibujar(t,o,p,lado*.45,publico)

func guia(t: Control) -> void:
	if activa("Notas privadas"):
		for o in objetos():
			if o.tipo!=5: continue
			var p: Vector2 = m.origen+posicion(o)*m.factor()
			t.draw_circle(p,10,m.ORO)
			t.draw_circle(p,4,m.TINTA)
			var fuente := ThemeDB.fallback_font
			var s: String = o.texto if o.texto!="" else "Nota privada"
			var ancho := minf(240,fuente.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+16)
			var h := fuente.get_multiline_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,ancho-12,14).y
			var q := Vector2(clampf(p.x+12,0,maxf(m.tablero.size.x-ancho,0)),clampf(p.y-12,0,maxf(m.tablero.size.y-h-8,0)))
			t.draw_rect(Rect2(q,Vector2(ancho,h+8)),Color("141725ef"))
			t.draw_multiline_string(fuente,q+Vector2(6,16),s,HORIZONTAL_ALIGNMENT_LEFT,ancho-12,14,-1,m.ORO)
	if visible and not seleccionado.is_empty() and activa(seleccionado.capa):
		var p: Vector2 = m.origen+posicion(seleccionado)*m.factor()
		var r: float = 14 if seleccionado.tipo==5 else seleccionado.tam*m.config.paso*m.factor()*.52
		t.draw_arc(p,r,0,TAU,64,m.VERDE,2,true)
