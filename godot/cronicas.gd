extends VBoxContainer

const FUENTES := {"La Voz de Aureon":"aureon","Guía de PNJ":"guia_pnj","Mecánicas de Ostenwold":"mecanicas"}
const MAX_TEXTO := 100000
const MAX_PISTA := 480
var m
var escena := Label.new()
var privado := TextEdit.new()
var importar := MenuButton.new()
var archivo := FileDialog.new()
var lista := preload("res://botones_opcion.gd").new()
var titulo := LineEdit.new()
var texto := TextEdit.new()
var imagen := OptionButton.new()
var ilustraciones := preload("res://botones_opcion.gd").new()
var mini := TextureRect.new()
var editor := VBoxContainer.new()
var nueva: Button
var publicar: Button
var volver: Button
var estado := Label.new()
var cargando := false
# Solo se comparte una copia del mensaje confirmado, nunca el editor.
var publico := ""

static func valida(e: Dictionary) -> bool:
	var notas = e.get("cronica","")
	if not notas is String or notas.length()>MAX_TEXTO: return false
	var entradas = e.get("pistas",[])
	if not entradas is Array or entradas.size()>80: return false
	for p in entradas:
		if not p is Dictionary or not p.get("titulo") is String or p.titulo.length()>80: return false
		if not p.get("texto") is String or p.texto.length()>MAX_PISTA: return false
		if not p.get("arte") is String or p.arte.length()>100: return false
	return true

func construir(mesa) -> void:
	m = mesa
	hide()
	add_theme_constant_override("separation",7)
	escena = m.ui.etiqueta(self,"",16,m.ORO)
	escena.clip_text = true
	var fila = m.fila(self)
	m.expandir(m.ui.etiqueta(fila,"SOLO MÁSTER",12,m.ORO))
	importar.text = "Añadir texto…"
	fila.add_child(importar)
	var menu := importar.get_popup()
	for k in FUENTES: menu.add_item(k)
	menu.add_separator()
	menu.add_item("Archivo MD o TXT",100)
	menu.id_pressed.connect(cargar_fuente)
	m.add_child(archivo)
	archivo.access = FileDialog.ACCESS_FILESYSTEM
	archivo.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	archivo.title = "Añadir a la crónica privada"
	archivo.filters = PackedStringArray(["*.md,*.txt ; Texto UTF-8"])
	archivo.file_selected.connect(importar_texto)
	privado.placeholder_text = "Crónica, secretos y notas de esta escena…"
	privado.custom_minimum_size.y = 148
	privado.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	privado.text_changed.connect(editar_privado)
	add_child(privado)
	add_child(HSeparator.new())
	fila = m.fila(self)
	m.expandir(m.ui.etiqueta(fila,"PISTAS E ILUSTRACIONES",12,m.ORO))
	nueva = m.boton(fila,"+ Nueva",agregar)
	var cerrar_btn = m.boton(fila,"Cerrar",m.cancelar)
	cerrar_btn.tooltip_text = "Cerrar crónicas"
	lista.plegable(self,"Pista")
	lista.resumen.clip_text = true
	lista.item_selected.connect(elegir)
	lista.resumen.tooltip_text = "Elegí una pista de esta escena"
	add_child(editor)
	editor.add_theme_constant_override("separation",6)
	titulo.max_length = 80
	titulo.placeholder_text = "Referencia privada del máster"
	titulo.text_changed.connect(editar_titulo)
	editor.add_child(titulo)
	titulo.tooltip_text = "Referencia privada. No se proyecta."
	m.ui.etiqueta(editor,"PARA MOSTRAR A LOS JUGADORES",12,m.VERDE)
	texto.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	texto.custom_minimum_size.y = 90
	texto.placeholder_text = "Texto público opcional · hasta 480 caracteres"
	texto.text_changed.connect(editar_texto)
	editor.add_child(texto)
	imagen.fit_to_longest_item = false
	imagen.item_selected.connect(vincular)
	editor.add_child(imagen)
	editor.add_child(ilustraciones)
	ilustraciones.item_selected.connect(func(i): imagen.select(i); vincular(i))
	mini.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mini.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mini.custom_minimum_size.y = 88
	editor.add_child(mini)
	fila = m.fila(editor)
	publicar = m.boton(fila,"Mostrar en visor",mostrar)
	m.expandir(publicar)
	m.ui.acento(publicar)
	m.boton(fila,"Eliminar",func(): m.preguntar("Eliminar esta pista de la escena",eliminar,true))
	volver = m.boton(self,"Volver al mapa",m.biblioteca.limpiar_arte)
	estado = m.ui.ayuda(self,"")
	m.biblioteca.visibility_changed.connect(actualizar_imagenes)

func actualizar_imagenes() -> void:
	if visible and not m.biblioteca.visible and lista.selected>=0:
		elegir(lista.selected)

func abrir() -> void:
	m.cancelar()
	m.botin.colocar = false
	m.ui.activar(self,"cronicas")
	escena.text = m.catalogo.maps[m.datos.mapa].name
	escena.tooltip_text = escena.text
	cargando = true
	privado.text = m.escena.get("cronica","")
	privado.clear_undo_history()
	cargando = false
	refrescar(0)

func pistas() -> Array:
	return m.escena.get("pistas",[])

func cargar_fuente(i: int) -> void:
	if i==100:
		archivo.popup_centered_ratio(.8)
		return
	importar_texto("res://assets/"+FUENTES.values()[i]+".md")

func importar_texto(path: String) -> void:
	var f := FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>MAX_TEXTO*4 or path.get_extension().to_lower() not in ["md","txt"]:
		estado.text = "No se pudo leer el texto. Elegí un MD o TXT de hasta 100 000 caracteres."
		return
	var contenido := f.get_as_text().strip_edges()
	var total := privado.text+("\n\n" if not privado.text.is_empty() else "")+contenido
	if contenido=="" or total.length()>MAX_TEXTO:
		estado.text = "Texto vacío o demasiado largo. Se conservó la crónica."
		return
	privado.set_caret_line(privado.get_line_count()-1)
	privado.set_caret_column(privado.get_line(privado.get_caret_line()).length())
	privado.deselect()
	privado.insert_text_at_caret(total.substr(privado.text.length()))
	editar_privado()
	estado.text = "Texto añadido a la crónica privada. Guardá la partida."

func editar_privado() -> void:
	if cargando or not visible: return
	if privado.text.length()>MAX_TEXTO:
		privado.text = m.escena.get("cronica","")
		estado.text = "La crónica admite hasta 100 000 caracteres."
		return
	if m.escena.get("cronica","")==privado.text: return
	m.escena.cronica = privado.text
	m.marcar()

func referencia(i: int) -> String:
	var s: String = pistas()[i].titulo.strip_edges()
	return s if s!="" else "Pista %d"%(i+1)

func refrescar(i: int) -> void:
	var nombres := []
	for j in pistas().size(): nombres.append(referencia(j))
	lista.opciones(nombres)
	nueva.disabled = pistas().size()>=80
	editor.visible = not pistas().is_empty()
	lista.resumen.visible = nombres.size()>6
	lista.visible = nombres.size()<=6 and editor.visible
	lista.actualizar_resumen()
	if editor.visible: elegir(clampi(i,0,pistas().size()-1))
	else: indicar()

func agregar() -> void:
	if pistas().size()>=80: return
	if not m.escena.has("pistas"): m.escena.pistas = []
	pistas().append({"titulo":"","texto":"","arte":""})
	refrescar(pistas().size()-1)
	m.marcar()
	titulo.grab_focus()

func eliminar() -> void:
	if lista.selected<0: return
	var i := lista.selected
	pistas().remove_at(i)
	m.biblioteca.limpiar_arte()
	refrescar(i)
	m.marcar()

func elegir(i: int) -> void:
	lista.select(i)
	cargando = true
	var p: Dictionary = pistas()[i]
	titulo.text = p.titulo
	texto.text = p.texto
	texto.clear_undo_history()
	imagen.clear()
	imagen.add_item("Sin ilustración")
	imagen.set_item_metadata(0,"")
	for id in m.catalogo.arte:
		var item: Dictionary = m.catalogo.arte[id]
		if item.get("historia","")!=m.datos.historia or not item.has("uid"): continue
		if m.biblioteca.ocultos.has(id) and p.arte!=item.uid: continue
		var j := imagen.item_count
		imagen.add_item(item.name)
		imagen.set_item_metadata(j,id)
		if item.uid==p.arte: imagen.select(j)
	if p.arte!="" and imagen.selected==0:
		imagen.add_item("Ilustración faltante")
		imagen.select(imagen.item_count-1)
	var nombres := []
	imagen.visible = imagen.item_count>6
	if not imagen.visible:
		for j in imagen.item_count: nombres.append(imagen.get_item_text(j))
	ilustraciones.opciones(nombres)
	ilustraciones.visible = nombres.size()>1
	if not imagen.visible:
		ilustraciones.select(imagen.selected)
		for j in imagen.item_count:
			var b := ilustraciones.get_child(j) as Button
			var id = imagen.get_item_metadata(j)
			b.disabled = id==null
			b.icon = m.iconos.get(id)
			b.expand_icon = true
			b.add_theme_constant_override("icon_max_width",34)
	cargando = false
	indicar()

func editar_titulo(v: String) -> void:
	if cargando or lista.selected<0: return
	pistas()[lista.selected].titulo = v
	lista.set_item_text(lista.selected,referencia(lista.selected))
	m.marcar()

func editar_texto() -> void:
	if cargando or not visible or lista.selected<0: return
	var p: Dictionary = pistas()[lista.selected]
	if texto.text.length()>MAX_PISTA:
		texto.text = p.texto
		estado.text = "La pista admite hasta 480 caracteres."
		return
	if p.texto==texto.text: return
	p.texto = texto.text
	indicar()
	m.marcar()

func vincular(i: int) -> void:
	var id = imagen.get_item_metadata(i)
	if id==null: return
	pistas()[lista.selected].arte = "" if id=="" else m.catalogo.arte[id].uid
	indicar()
	m.marcar()

func indicar() -> void:
	if not visible: return
	volver.visible = publico!="" or m.biblioteca.ilustracion!=null
	estado.text = "El visor conserva la última publicación hasta que vuelvas a mostrar o retires la pista." if volver.visible else "Solo se publica al pulsar Mostrar en visor. La crónica y la referencia son privadas."
	if lista.selected<0: return
	var id = imagen.get_selected_metadata()
	mini.texture = m.iconos.get(id)
	mini.visible = mini.texture!=null
	publicar.disabled = id==null or (id=="" and texto.text.strip_edges()=="")
	if id==null: estado.text = "Recuperá la ilustración en Biblioteca o elegí otra."
	elif imagen.item_count==1: estado.text += " Importá imágenes en Biblioteca → Ilustraciones."

func mostrar() -> void:
	if lista.selected<0 or publicar.disabled: return
	var id = imagen.get_selected_metadata()
	if id==null: return
	var foto: Texture2D
	if id!="":
		var item: Dictionary = m.catalogo.arte[id]
		if item.historia!=m.datos.historia: return
		var img: Image = m.biblioteca.imagen(item.path)
		if img==null:
			estado.text = "No se pudo cargar la imagen. Revisá la Biblioteca."
			return
		foto = ImageTexture.create_from_image(img)
	publico = texto.text.strip_edges()
	m.biblioteca.ilustracion = foto
	m.biblioteca.archivo_activo = id
	if not is_instance_valid(m.ventana): m.alternar_visor()
	m.pantalla.queue_redraw()
	indicar()

func dibujar(t: Control,foto: Texture2D) -> void:
	# No consultar los campos de la escena ni el borrador al dibujar el visor.
	var zona := Rect2(Vector2.ZERO,t.size)
	if publico!="":
		var fuente := ThemeDB.fallback_font
		var mensaje := publico
		if mensaje.count("\n")>8: mensaje = mensaje.replace("\n"," ")
		var ancho := t.size.x*.86
		var px := clampi(roundi(t.size.y*.053),14,52)
		var alto := t.size.y*(.43 if foto else .86)
		var lineas := fuente.get_multiline_string_size(mensaje,HORIZONTAL_ALIGNMENT_CENTER,ancho,px)
		while (lineas.y>alto or lineas.x>ancho+1) and px>6:
			px -= 1
			lineas = fuente.get_multiline_string_size(mensaje,HORIZONTAL_ALIGNMENT_CENTER,ancho,px)
		var y := t.size.y-lineas.y-t.size.y*.06 if foto else (t.size.y-lineas.y)*.5
		zona.size.y = maxf(1,y-t.size.y*.05)
		t.draw_rect(Rect2(Vector2(0,y-10),Vector2(t.size.x,lineas.y+20)),Color("151724"))
		t.draw_multiline_string(fuente,Vector2((t.size.x-ancho)*.5,y+fuente.get_ascent(px)),mensaje,HORIZONTAL_ALIGNMENT_CENTER,ancho,px,-1,Color("fff0d6"))
	if foto:
		var ajuste := zona.size/foto.get_size()
		var medida := foto.get_size()*minf(ajuste.x,ajuste.y)
		t.draw_texture_rect(foto,Rect2((zona.size-medida)*.5,medida),false)
