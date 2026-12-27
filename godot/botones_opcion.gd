extends GridContainer

signal item_selected(indice: int)
var selected := -1
var resumen: Button
var titulo := ""

func plegable(padre: Control,nombre: String) -> void:
	titulo = nombre
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation",6)
	padre.add_child(fila)
	var etiqueta := Label.new()
	etiqueta.text = nombre
	etiqueta.custom_minimum_size.x = 72
	fila.add_child(etiqueta)
	resumen = Button.new()
	resumen.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	resumen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resumen.clip_text = true
	resumen.pressed.connect(func(): visible = not visible; actualizar_resumen())
	fila.add_child(resumen)
	resumen.visibility_changed.connect(func(): fila.visible = resumen.visible)
	padre.add_child(self)
	hide()
	actualizar_resumen()

func actualizar_resumen() -> void:
	if resumen:
		resumen.text = get_item_text(selected)+(" ▾" if visible else " ▸")
		resumen.tooltip_text = titulo+" · "+get_item_text(selected)

func get_item_text(i: int) -> String:
	return (get_child(i) as Button).text if i>=0 else ""

func _init() -> void:
	columns = 2

var item_count: int:
	get: return get_child_count()

func add_item(texto: String) -> void:
	var i := item_count
	var nuevo := Button.new()
	nuevo.toggle_mode = true
	nuevo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nuevo.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	nuevo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nuevo.pressed.connect(elegir.bind(i))
	add_child(nuevo)
	set_item_text(i,texto)
	if i==0: select(0)

func set_item_text(i: int,texto: String) -> void:
	var b := get_child(i) as Button
	b.text = texto
	b.tooltip_text = texto
	if is_inside_tree():
		var mesa = get_tree().current_scene
		if mesa!=null and "ui" in mesa: mesa.ui.decorar_boton(b)
	if selected==i: actualizar_resumen()

func set_item_disabled(i: int,valor: bool) -> void:
	get_child(i).disabled = valor

func is_item_disabled(i: int) -> bool:
	return get_child(i).disabled

func remove_item(i: int) -> void:
	assert(i==item_count-1)
	var ultimo := get_child(i)
	remove_child(ultimo)
	ultimo.queue_free()
	if selected==i: select(-1)

func opciones(textos: Array) -> void:
	while get_child_count()>textos.size():
		remove_item(item_count-1)
	for i in textos.size():
		if i==item_count: add_item(textos[i])
		else: set_item_text(i,textos[i])
	visible = not textos.is_empty()
	select(0 if visible else -1)

func select(indice: int) -> void:
	selected = indice
	actualizar_resumen()
	for b in get_children():
		b.set_pressed_no_signal(b.get_index()==indice)

func elegir(indice: int) -> void:
	if resumen and resumen.visible: hide()
	select(indice)
	item_selected.emit(indice)
