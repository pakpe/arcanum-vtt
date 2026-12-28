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
var botones_taberna := []
var botones_objetos := {}
var grupos_objetos := {}
var agua := preload("res://agua_mascara.gd").new()
var agua_vista := SubViewport.new()
var agua_material := ShaderMaterial.new()
var pintar_agua := false
var borrando_agua := false
var trazo_agua := false
var ultimo_agua := Vector2.ZERO
var radio_agua := HSlider.new()
var estilo_agua := 0
var botones_agua := []
var pendiente := -1
var arrastre := false
var transformacion := ""
var angulo_inicial := 0.0
var giro_inicial := 0.0
var offset := Vector2.ZERO
var paso_arrastre := {}

static func numero(v: Variant,a: float,b: float) -> bool:
	return (v is float or v is int) and v>=a and v<=b

static func valida(e: Dictionary) -> bool:
	if e.has("agua") and not preload("res://niebla.gd").valida(e.agua): return false
	var objetos = e.get("entorno",[])
	if not objetos is Array or objetos.size()>120: return false
	var ocultas = e.get("capas_ocultas",[])
	if not ocultas is Array or ocultas.size()>NOMBRES.size(): return false
	for k in ocultas:
		if k not in NOMBRES: return false
	for obj in objetos:
		if not obj is Dictionary or not numero(obj.get("x"),0,1) or not numero(obj.get("y"),0,1): return false
		if not numero(obj.get("tipo"),0,53) or obj.tipo!=int(obj.tipo): return false
		if obj.tipo==5:
			if obj.has("efecto_visual") or obj.get("capa")!="Notas privadas" or not obj.get("texto") is String or obj.texto.length()>160: return false
		else:
			if obj.get("capa") not in DESTINOS or not numero(obj.get("tam"),.4,6) or not numero(obj.get("giro"),0,360): return false
			if not preload("res://efectos.gd").valido(obj): return false
	return true

func construir(mesa) -> void:
	m = mesa
	agua_vista.size = Vector2i(512,512)
	agua_vista.transparent_bg = true
	agua_vista.disable_3d = true
	agua_vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	agua_material.shader = preload("res://agua.gdshader")
	agua_material.set_shader_parameter("superficies",load("res://assets/entorno/agua_atlas.png"))
	var superficie := ColorRect.new()
	superficie.size = agua_vista.size
	superficie.color = Color.WHITE
	superficie.material = agua_material
	agua_vista.add_child(superficie)
	m.add_child(agua_vista)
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
	tipo.hide()
	var atlas: Texture2D = load("res://assets/entorno/taberna_atlas.png")
	for indice in 16:
		var miniatura := AtlasTexture.new()
		miniatura.atlas = atlas
		miniatura.region = Rect2(float(indice%4)*atlas.get_width()/4.0,float(floori(indice/4.0))*atlas.get_height()/4.0,atlas.get_width()/4.0,atlas.get_height()/4.0)
		texturas[indice+6] = miniatura
	for hoja in 2:
		var nueva_hoja: Texture2D = load("res://assets/entorno/"+("naturaleza_atlas.png" if hoja==0 else "puerto_atlas.png"))
		for indice in 16:
			var miniatura := AtlasTexture.new()
			miniatura.atlas = nueva_hoja
			miniatura.region = Rect2(float(indice%4)*nueva_hoja.get_width()/4.0,float(floori(indice/4.0))*nueva_hoja.get_height()/4.0,nueva_hoja.get_width()/4.0,nueva_hoja.get_height()/4.0)
			texturas[22+hoja*16+indice] = miniatura
	var grupos := {"Muros y estructuras": [18,20,35,36,37,50,53], "Muebles": [2,3,6,7,8,9,10,19,51,52], "Rocas": [33,34], "Agua": [], "Árboles y arbustos": [0,1,22,23,24,25,26,27,28,29,30,31,32], "Clima": [4], "Elementos navales y marinos": [38,39,40,41,42,43,44,45,46,47,48,49], "Contenedores": [11,12,13], "Vajilla e iluminación": [14,15,16,17], "Oficios": [21]}
	for nombre in grupos:
		var encabezado := Button.new()
		encabezado.text = nombre+" ▸"
		encabezado.tooltip_text = "Mostrar u ocultar objetos"
		add_child(encabezado)
		var objetos_grupo := GridContainer.new()
		objetos_grupo.columns = 4
		add_child(objetos_grupo)
		objetos_grupo.resized.connect(ajustar_botones.bind(objetos_grupo))
		objetos_grupo.hide()
		grupos_objetos[nombre] = objetos_grupo
		encabezado.pressed.connect(func():
			objetos_grupo.visible = not objetos_grupo.visible
			encabezado.text = nombre+(" ▾" if objetos_grupo.visible else " ▸"))
		if grupos[nombre].is_empty() and nombre!="Agua":
			var vacio := Label.new()
			vacio.text = "Sin objetos disponibles"
			objetos_grupo.add_child(vacio)
		if nombre=="Agua":
			var imagen_agua: Texture2D = load("res://assets/entorno/agua_atlas.png")
			for i in 4:
				var boton := Button.new()
				boton.custom_minimum_size = Vector2(56,56)
				boton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				boton.expand_icon = true
				var miniatura := AtlasTexture.new()
				miniatura.atlas = imagen_agua
				miniatura.region = Rect2(36+i*541,104,476,480)
				boton.icon = miniatura
				boton.add_theme_constant_override("icon_max_width",56)
				boton.toggle_mode = true
				boton.tooltip_text = ["Agua calma", "Corriente suave", "Corriente rápida", "Mar agitado"][i]
				boton.pressed.connect(elegir_agua.bind(i))
				objetos_grupo.add_child(boton)
				botones_agua.append(boton)
		for id in grupos[nombre]:
			var boton := Button.new()
			boton.custom_minimum_size = Vector2(56,56)
			boton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			boton.icon = texturas[id] if id>=6 else load("res://assets/entorno/"+Arte.ICONOS[id]+".jpg")
			boton.expand_icon = true
			boton.add_theme_constant_override("icon_max_width",48)
			boton.tooltip_text = Arte.nombre(id)
			boton.toggle_mode = true
			boton.pressed.connect(iniciar.bind(id))
			boton.set_drag_forwarding(datos_arrastre.bind(id,boton),Callable(),Callable())
			objetos_grupo.add_child(boton)
			botones_objetos[id] = boton
	for id in range(6,22): botones_taberna.append(botones_objetos[id])
	var herramientas_agua := VBoxContainer.new()
	add_child(herramientas_agua)
	var fila_agua = m.fila(herramientas_agua)
	var goma_agua = m.boton(fila_agua,"Borrar agua",func(): activar_agua(true))
	m.expandir(goma_agua)
	var opciones_agua = m.fila(herramientas_agua)
	m.ui.etiqueta(opciones_agua,"Pincel",14)
	radio_agua.min_value = 0.25
	radio_agua.max_value = 5.0
	radio_agua.step = 0.25
	radio_agua.value = 1.0
	opciones_agua.add_child(radio_agua)
	m.expandir(radio_agua)
	m.boton(opciones_agua,"Deshacer agua",deshacer_agua)
	herramientas_agua.visible = false
	var grilla_agua: GridContainer = grupos_objetos["Agua"]
	grilla_agua.visibility_changed.connect(func(): herramientas_agua.visible = grilla_agua.visible)
	var fila = m.fila(self)
	tipo.select(-1)
	for boton in botones_taberna: boton.set_pressed_no_signal(false)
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
		h.set_meta("solo_directo",true)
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

func cargar_agua() -> void:
	var guardada: String = m.escena.get("agua","")
	agua_material.set_shader_parameter("aspecto",m.mapa.get_width()/float(m.mapa.get_height()))
	agua.cargar(m.mapa.get_size(),guardada)
	if guardada.is_empty(): agua.cubrir(false)
	agua.historial.clear()
	agua_material.set_shader_parameter("mascara",agua.textura)
	pintar_agua = false
	trazo_agua = false

func activar_agua(borrar: bool) -> void:
	elegir({})
	pintar_agua = true
	borrando_agua = borrar
	for i in botones_agua.size(): botones_agua[i].set_pressed_no_signal(not borrar and i==estilo_agua)
	ayuda.text = "Arrastrá sobre el mapa para "+("borrar" if borrar else "pintar")+" agua. El tamaño se ajusta en Agua."

func elegir_agua(indice: int) -> void:
	estilo_agua = clampi(indice,0,3)
	activar_agua(false)

func deshacer_agua() -> void:
	if agua.historial.is_empty() or trazo_agua: return
	agua.deshacer()
	m.escena.agua = agua.estado
	agua_material.set_shader_parameter("mascara",agua.textura)
	m.marcar()

func dibujar_agua(t: Control,base: Vector2,escala: float) -> void:
	if agua.textura!=null:
		t.draw_texture_rect(agua_vista.get_texture(),Rect2(base,m.mapa.get_size()*escala),false)

func ajustar_botones(grilla: GridContainer) -> void:
	var lado := maxf(1.0,floorf((grilla.size.x-3*grilla.get_theme_constant("h_separation"))/4.0))
	for b in grilla.get_children():
		if b is Button: b.custom_minimum_size = Vector2(0,lado)

func datos_arrastre(_pos: Vector2,id: int,b: Button) -> Variant:
	if not visible or objetos().size()>=120: return null
	var vista := TextureRect.new()
	vista.texture = b.icon
	vista.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vista.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vista.custom_minimum_size = Vector2(64,64)
	b.set_drag_preview(vista)
	return {"arcanum_objeto":m.get_instance_id(),"tipo":id}

func puede_soltar(pos: Vector2,datos: Variant) -> bool:
	return visible and datos is Dictionary and datos.get("arcanum_objeto")==m.get_instance_id() and datos.get("tipo") is int and botones_objetos.has(datos.tipo) and objetos().size()<120 and Rect2(m.origen,m.dimensiones()).has_point(pos)

func soltar(pos: Vector2,datos: Variant) -> void:
	if not puede_soltar(pos,datos): return
	pendiente = datos.tipo
	colocar((pos-m.origen)/m.dimensiones())

func colocar(uv: Vector2) -> void:
	if pendiente<0 or objetos().size()>=120: return
	var obj := {"tipo":pendiente,"x":uv.x,"y":uv.y}
	if pendiente==5: obj.merge({"capa":"Notas privadas","texto":""})
	else: obj.merge({"capa":"Superior" if pendiente==4 else "Objetos","tam":Arte.tamano(pendiente),"giro":0.0})
	var paso: Dictionary = m.edicion.preparar("entorno",obj)
	if not m.escena.has("entorno"): m.escena.entorno = []
	objetos().append(obj)
	preparar()
	mostrar(true,obj.capa)
	m.edicion.registrar(paso)
	elegir(obj)
	if obj.tipo==5: texto.grab_focus()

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
	if trazo_agua:
		agua.descartar()
		agua_material.set_shader_parameter("mascara",agua.textura)
	trazo_agua = false
	pintar_agua = false
	pendiente = -1
	arrastre = false
	transformacion = ""
	paso_arrastre = {}
	seleccionado = {}

func elegir(obj: Dictionary) -> void:
	pintar_agua = false
	for boton in botones_agua: boton.set_pressed_no_signal(false)
	pendiente = -1
	tipo.select(-1)
	for boton in botones_objetos.values(): boton.set_pressed_no_signal(false)
	seleccionado = obj
	ayuda.text = "Arrastrá objetos al mapa. Al seleccionarlos, arrastrá ↔ para cambiar el tamaño o ↻ para girar."
	lista.clear()
	for i in objetos().size():
		var o: Dictionary = objetos()[i]
		var titulo: String = "Nota privada" if o.tipo==5 else Arte.nombre(int(o.tipo))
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
	for c in ajustes.get_children(): c.visible = not nota and not c.has_meta("solo_directo")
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
	if botones_objetos.has(i): botones_objetos[i].set_pressed_no_signal(true)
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
	if pintar_agua:
		if e is InputEventMouseMotion:
			m.marcas.queue_redraw()
			if trazo_agua and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
				var punto: Vector2 = ((e.position-m.origen)/m.factor()).clamp(Vector2.ZERO,m.mapa.get_size())
				agua.pincelar(ultimo_agua,punto,m.config.paso*radio_agua.value,borrando_agua,estilo_agua)
				ultimo_agua = punto
				m.tablero.queue_redraw()
			return true
		if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
			if e.pressed and Rect2(m.origen,m.dimensiones()).has_point(e.position):
				agua.iniciar()
				agua_material.set_shader_parameter("mascara",agua.preview)
				ultimo_agua = (e.position-m.origen)/m.factor()
				agua.pincelar(ultimo_agua,ultimo_agua,m.config.paso*radio_agua.value,borrando_agua,estilo_agua)
				trazo_agua = true
				m.tablero.queue_redraw()
			elif not e.pressed and trazo_agua:
				agua.confirmar()
				agua_material.set_shader_parameter("mascara",agua.textura)
				trazo_agua = false
				m.escena.agua = agua.estado
				m.marcar()
			return true
		return false
	if e is InputEventMouseMotion and arrastre and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var centro: Vector2 = m.origen+posicion(seleccionado)*m.factor()
		if transformacion=="tam":
			seleccionado.tam = clampf(e.position.distance_to(centro)*2.0/(m.config.paso*m.factor()),.4,6.0)
		elif transformacion=="giro":
			seleccionado.giro = fposmod(giro_inicial+rad_to_deg((e.position-centro).angle()-angulo_inicial),360.0)
		else:
			var uv: Vector2 = ((e.position+offset-m.origen)/m.dimensiones()).clamp(Vector2.ZERO,Vector2.ONE)
			seleccionado.x = uv.x
			seleccionado.y = uv.y
		m.marcar()
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT: return false
	if not e.pressed:
		if arrastre and not paso_arrastre.is_empty(): m.edicion.registrar(paso_arrastre)
		arrastre = false
		transformacion = ""
		paso_arrastre = {}
		return true
	arrastre = false
	texto.release_focus()
	if pendiente<0 and not seleccionado.is_empty() and seleccionado.tipo!=5 and activa(seleccionado.capa):
		var centro: Vector2 = m.origen+posicion(seleccionado)*m.factor()
		var radio: float = seleccionado.tam*m.config.paso*m.factor()*.5
		if e.position.distance_to(centro+Vector2(radio,0))<=12: transformacion = "tam"
		elif e.position.distance_to(centro+Vector2(0,-radio-24))<=12: transformacion = "giro"
		if transformacion!="":
			arrastre = true
			paso_arrastre = m.edicion.preparar("entorno",seleccionado)
			angulo_inicial = (e.position-centro).angle()
			giro_inicial = seleccionado.giro
			return true
	var uv: Vector2 = (e.position-m.origen)/m.dimensiones()
	if not Rect2(Vector2.ZERO,Vector2.ONE).has_point(uv): return true
	if pendiente>=0:
		colocar(uv)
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
		if publico and m.niebla.oculta(pos): continue
		var p := base+pos*escala
		var lado: float = o.tam*m.config.paso*escala
		var imagen: Texture2D = m.efectos.animaciones.textura(5) if o.tipo==4 else texturas.get(int(o.tipo))
		if imagen:
			t.draw_set_transform(p,deg_to_rad(o.giro))
			t.draw_texture_rect(imagen,Rect2(-Vector2.ONE*lado*.5,Vector2.ONE*lado),false)
			t.draw_set_transform(Vector2.ZERO)
		m.efectos.dibujar(t,o,p,lado*.45,publico)

func guia(t: Control) -> void:
	if visible and pintar_agua:
		var cursor: Vector2 = m.tablero.get_local_mouse_position()
		if Rect2(m.origen,m.dimensiones()).has_point(cursor):
			t.draw_arc(cursor,m.config.paso*radio_agua.value*m.factor(),0,TAU,64,m.ORO if not borrando_agua else Color("ed8c78"),2,true)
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
		if seleccionado.tipo!=5:
			var radio: float = seleccionado.tam*m.config.paso*m.factor()*.5
			var escala := p+Vector2(radio,0)
			var rotacion := p+Vector2(0,-radio-24)
			t.draw_line(p+Vector2(0,-radio),rotacion,m.VERDE,2,true)
			for punto in [escala,rotacion]:
				t.draw_circle(punto,9,m.TINTA)
				t.draw_arc(punto,9,0,TAU,32,m.VERDE,2,true)
			t.draw_string(ThemeDB.fallback_font,escala+Vector2(-5,5),"↔",HORIZONTAL_ALIGNMENT_LEFT,-1,14,m.ORO)
			t.draw_string(ThemeDB.fallback_font,rotacion+Vector2(-5,5),"↻",HORIZONTAL_ALIGNMENT_LEFT,-1,14,m.ORO)
