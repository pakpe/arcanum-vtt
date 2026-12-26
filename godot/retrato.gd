extends Control

const INICIAL := {"zoom":1.0,"x":0.5,"y":0.0}
var fuente: Texture2D
var marco := INICIAL.duplicate()
var zoom := HSlider.new()
var porcentaje := Label.new()
var miniatura: TextureRect

static func valido(d: Variant) -> bool:
	if not d is Dictionary: return false
	for k in INICIAL:
		if not (d.get(k) is float or d.get(k) is int) or not is_finite(d[k]): return false
	return d.zoom>=1 and d.zoom<=8 and d.x>=0 and d.x<=1 and d.y>=0 and d.y<=1

static func region(tam: Vector2,d: Dictionary) -> Rect2:
	var lado := minf(tam.x,tam.y)/float(d.zoom)
	var cuadro := Vector2.ONE*lado
	return Rect2((tam-cuadro)*Vector2(d.x,d.y),cuadro)

static func recortar(img: Image,d: Dictionary) -> Image:
	var r := region(img.get_size(),d)
	var lado := maxi(1,roundi(r.size.x))
	var origen := Vector2i(r.position.round()).min(img.get_size()-Vector2i.ONE*lado)
	return img.get_region(Rect2i(origen,Vector2i.ONE*lado))

func construir(p: Control,hoja) -> void:
	miniatura = hoja.retrato
	var m = hoja.m
	var fila = m.fila(p)
	fila.size_flags_vertical = SIZE_EXPAND_FILL
	fila.add_theme_constant_override("separation",24)
	custom_minimum_size = Vector2(360,360)
	size_flags_vertical = SIZE_SHRINK_CENTER
	mouse_default_cursor_shape = CURSOR_DRAG
	mouse_force_pass_scroll_events = false
	fila.add_child(self)
	var controles := VBoxContainer.new()
	controles.size_flags_vertical = SIZE_SHRINK_CENTER
	controles.add_theme_constant_override("separation",14)
	m.expandir(controles)
	fila.add_child(controles)
	m.ui.etiqueta(controles,"Encuadre de la ficha",20,m.ORO)
	m.ui.ayuda(controles,"Arrastrá la imagen para encuadrar. Usá la rueda o el deslizador para acercar. El círculo muestra cómo se verá en el mapa.")
	m.ui.acento(m.boton(controles,"Cambiar imagen",func(): hoja.elegir_retrato.popup_centered_ratio(0.85)))
	controles.add_child(porcentaje)
	zoom.min_value = 1
	zoom.max_value = 8
	zoom.step = 0.01
	controles.add_child(zoom)
	zoom.value_changed.connect(acercar)
	m.boton(controles,"Centrar",func(): mover(fuente.get_size()/2))
	m.boton(controles,"Restablecer",func(): iniciar(fuente,INICIAL))
	m.ui.ayuda(controles,"Al guardar, el retrato se actualiza también en las fichas de este personaje que ya están en el tablero.")

func iniciar(textura: Texture2D,d: Dictionary) -> void:
	fuente = textura
	marco = d.duplicate()
	zoom.set_value_no_signal(marco.zoom)
	actualizar()

func acercar(valor: float) -> void:
	var centro := region(fuente.get_size(),marco).get_center()
	marco.zoom = valor
	mover(centro)

func mover(centro: Vector2) -> void:
	var tam := fuente.get_size()
	var cuadro := region(tam,marco).size
	var pos := centro-cuadro/2
	marco.x = clampf(pos.x/maxf(0.0001,tam.x-cuadro.x),0,1)
	marco.y = clampf(pos.y/maxf(0.0001,tam.y-cuadro.y),0,1)
	actualizar()

func actualizar() -> void:
	porcentaje.text = "Zoom   %d %%"%roundi(marco.zoom*100)
	var vista := AtlasTexture.new()
	vista.atlas = fuente
	vista.region = region(fuente.get_size(),marco)
	miniatura.texture = vista
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if fuente==null: return
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var r := region(fuente.get_size(),marco)
		mover(r.get_center()-e.relative*r.size.x/size.x)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: zoom.value *= 1.12
		elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom.value /= 1.12
	accept_event()

func _draw() -> void:
	if fuente==null: return
	var centro := size/2
	var radio := size.x/2
	draw_rect(Rect2(Vector2.ZERO,size),Color("101424"))
	draw_texture_rect_region(fuente,Rect2(Vector2.ZERO,size),region(fuente.get_size(),marco))
	for i in 4:
		var esquina := PackedVector2Array([centro+Vector2(radio,radio).rotated(i*PI/2)])
		for j in 33: esquina.append(centro+Vector2.from_angle((i+j/32.0)*PI/2)*radio)
		draw_colored_polygon(esquina,Color("101424c9"))
	draw_arc(centro,radio-2,0,TAU,128,Color("e6bd7a"),3,true)
