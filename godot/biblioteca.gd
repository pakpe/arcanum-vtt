extends Window

const Identidades = preload("res://identidades.gd")
const CARPETAS = Identidades.GRUPOS
var registros := {}
const Etiquetas = preload("res://etiquetas.gd")
var miniaturas := preload("res://miniaturas.gd").new()
var etiquetas := {}
var busqueda := LineEdit.new()
var filtro_tags := LineEdit.new()
var formato := OptionButton.new()
var rotulo_tags := Label.new()
var boton_tags: Button
var editar_tags := ConfirmationDialog.new()
var campo_tags := LineEdit.new()
var aviso_tags := Label.new()
var faltantes := OptionButton.new()
var fila_faltantes: HBoxContainer
var vinculo := FileDialog.new()
const IMAGEN := ["png","jpg","jpeg","webp"]
const AUDIO := ["mp3","ogg","wav"]
var base := ""
var m
var tipo := OptionButton.new()
var pj := CheckBox.new()
var grupos := TabBar.new()
var gestion := HBoxContainer.new()
var editar: Button
var duplicar: Button
var retirados := CheckBox.new()
var lista := ItemList.new()
var mensaje := Label.new()
var vista := TextureRect.new()
var usar: Button
var quitar: Button
var eliminar_mapa: Button
var selector := FileDialog.new()
var sonido := AudioStreamPlayer.new()
var ilustracion: Texture2D
var archivo_activo := ""
var ocultos := {}
var grupo := "maps"
const INICIAL := "La voz de Aureon"
const Paquete = preload("res://paquete.gd")
var historia := INICIAL
var historias := OptionButton.new()
var nueva := LineEdit.new()
var dialogo_zip := FileDialog.new()
var previa := ConfirmationDialog.new()
var paquete_pendiente := {}
var resumen_zip := Label.new()
var contenido_zip := ItemList.new()
var destino_zip := LineEdit.new()
var estado_zip := Label.new()
var incluir := CheckBox.new()
var origenes := {}
var categorias_audio := HBoxContainer.new()
var botones_audio := {}
var panoramas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/panoramas.json"))
var plantillas := {}
var incidencias := 0

var editor = preload("res://editor_reglas.gd").new()

func actualizar_catalogo(menu: OptionButton) -> Dictionary:
	while menu.item_count>0 and str(menu.get_item_metadata(menu.item_count-1)).left(4) in preload("res://reglas.gd").PREFIJOS:
		menu.remove_item(menu.item_count-1)
	var datos := reglas()
	for id in datos:
		if not id.begins_with("con_"):
			menu.add_item(datos[id].nombre)
			var clave: String = id if id.begins_with("obj_") else id+":"+JSON.stringify(datos[id])
			menu.set_item_metadata(menu.item_count-1,clave)
			menu.get_popup().set_item_tooltip(menu.item_count-1,preload("res://equipo.gd").detalle(clave))
	if menu.selected<0: menu.select(0)
	return datos

func reglas() -> Dictionary:
	var datos = preload("res://reglas.gd").leer(base.path_join(historia))
	return datos if datos!=null else {}

func construir(mesa) -> void:
	m = mesa
	hide()
	transient = true
	exclusive = true
	borderless = true
	theme = m.theme
	size = Vector2i(940,660)
	close_requested.connect(hide)
	window_input.connect(func(e):
		if e.is_action_pressed("ui_cancel"): hide())
	add_child(sonido)
	add_child(selector)
	selector.access = FileDialog.ACCESS_FILESYSTEM
	selector.file_mode = FileDialog.FILE_MODE_OPEN_FILES
	selector.title = "Importar a la biblioteca"
	selector.files_selected.connect(importar)
	var panel := PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel",m.ui.caja(Color("181d30"),Color("947552"),12,18))
	var v := VBoxContainer.new()
	panel.add_child(v)
	v.add_theme_constant_override("separation",10)
	var fila = m.fila(v)
	m.expandir(m.ui.etiqueta(fila,"Biblioteca de Arcanum",23,m.ORO))
	incluir.text = "Incluir partidas en ZIP"
	incluir.tooltip_text = "Todas las partidas guardadas de esta historia. Guardá los cambios de la mesa antes de exportar."
	fila.add_child(incluir)
	add_child(editor)
	editor.construir(self)
	m.boton(fila,"Objetos y conjuros",editor.abrir)
	m.boton(fila,"Abrir carpeta",func(): OS.shell_open(ProjectSettings.globalize_path(carpeta())))
	m.boton(fila,"Cerrar  ×",hide)
	fila = m.fila(v)
	m.ui.etiqueta(fila,"Historia",14,m.ORO)
	historias.fit_to_longest_item = false
	fila.add_child(historias)
	m.expandir(historias)
	historias.item_selected.connect(func(i): elegir_historia(historias.get_item_text(i)))
	fila.add_child(nueva)
	nueva.placeholder_text = "Nueva historia"
	nueva.max_length = 64
	nueva.custom_minimum_size.x = 165
	m.boton(fila,"Crear",crear_historia)
	m.boton(fila,"Importar ZIP",zip.bind(false))
	m.boton(fila,"Exportar ZIP",zip.bind(true))
	add_child(dialogo_zip)
	dialogo_zip.access = FileDialog.ACCESS_FILESYSTEM
	dialogo_zip.filters = PackedStringArray(["*.zip ; Historia de Arcanum"])
	dialogo_zip.file_selected.connect(procesar_zip)
	preparar_previa()
	fila = m.fila(v)
	for k in CARPETAS: tipo.add_item(CARPETAS[k])
	fila.add_child(tipo)
	m.expandir(tipo)
	tipo.item_selected.connect(func(i): cambiar(CARPETAS.keys()[i]))
	pj.text = "Importar como PJ"
	pj.tooltip_text = "Desmarcado importa PNJ"
	fila.add_child(pj)
	retirados.text = "Archivados"
	fila.add_child(retirados)
	retirados.toggled.connect(func(_v): refrescar())
	m.ui.acento(m.boton(fila,"Importar archivos",seleccionar))
	preparar_busqueda(v)
	fila_faltantes = m.fila(v)
	fila_faltantes.hide()
	fila_faltantes.add_child(faltantes)
	faltantes.fit_to_longest_item = false
	m.expandir(faltantes)
	m.boton(fila_faltantes,"Volver a vincular",elegir_recurso)
	add_child(vinculo)
	vinculo.access = FileDialog.ACCESS_FILESYSTEM
	vinculo.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	vinculo.file_selected.connect(vincular)
	v.add_child(grupos)
	preparar_grupos(grupos)
	grupos.hide()
	grupos.tab_changed.connect(func(_i): refrescar())
	v.add_child(gestion)
	gestion.hide()
	gestion.add_theme_constant_override("separation",8)
	m.ui.acento(m.boton(gestion,"+ Crear personaje",personaje.bind("Crear")))
	editar = m.boton(gestion,"Editar",personaje.bind("Editar"))
	duplicar = m.boton(gestion,"Duplicar",personaje.bind("Duplicar"))
	for boton in gestion.get_children(): m.expandir(boton)
	fila = m.fila(v)
	fila.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista.custom_minimum_size.x = 395
	lista.fixed_icon_size = Vector2i(38,38)
	lista.item_selected.connect(previsualizar)
	fila.add_child(lista)
	vista.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vista.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var detalle := VBoxContainer.new()
	m.expandir(detalle)
	fila.add_child(detalle)
	vista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detalle.add_child(vista)
	rotulo_tags.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rotulo_tags.max_lines_visible = 2
	rotulo_tags.clip_text = true
	detalle.add_child(rotulo_tags)
	detalle.add_child(categorias_audio)
	categorias_audio.hide()
	for k in m.mezcla.NOMBRES:
		var boton = m.boton(categorias_audio,m.mezcla.NOMBRES[k],clasificar_audio.bind(k))
		boton.toggle_mode = true
		boton.tooltip_text = "Asignar esta pista al canal "+m.mezcla.NOMBRES[k]
		m.expandir(boton)
		botones_audio[k] = boton
	fila = m.fila(v)
	usar = m.boton(fila,"Usar",activar)
	m.expandir(usar)
	quitar = m.boton(fila,"Archivar",archivar)
	eliminar_mapa = m.boton(fila,"Eliminar definitivamente",pedir_eliminar_mapa)
	m.boton(fila,"Detener audio",sonido.stop)
	m.boton(fila,"Volver al mapa",limpiar_arte)
	mensaje = m.ui.ayuda(v,"")
	mensaje.custom_minimum_size.y = 44
	for k in CARPETAS:
		if not m.catalogo.has(k): m.catalogo[k] = {}
	if base.is_empty():
		for item in m.catalogo.maps.values():
			var ficha: Dictionary = panoramas.get(item.path,{})
			if not ficha.is_empty():
				item.compatibilidad = not ficha.visible
				if ficha.visible: item.original = ficha.original
		return
	if not Paquete.preparar(base.path_join(INICIAL)):
		incidencias += 1
		return
	instalar_inicial()
	for nombre in DirAccess.get_directories_at(base):
		if nombre in CARPETAS.values() or not Paquete.nombre_valido(nombre): continue
		if not DirAccess.dir_exists_absolute(base.path_join(nombre).path_join("Mapas")): continue
		cargar_historia(nombre)
	historia = INICIAL
	historias.select(buscar_historia(historia))
	m.poblar()

func carpeta() -> String:
	return base.path_join(historia).path_join(CARPETAS[grupo])

func marca(k: String,id: String) -> String:
	return base.path_join(historia).path_join(CARPETAS[k]).path_join(m.catalogo[k][id].path.get_file()+".archivado")

func imagen(path: String) -> Image:
	var img := Image.new()
	if img.load(path)!=OK or img.is_empty() or maxi(img.get_width(),img.get_height())>8192: return null
	return img

func hoja_nueva(nombre: String) -> Dictionary:
	var h := {"name":nombre,"nivel":1,"clase":"","raza":"","hp":10,"ac":10,"armadura":"","notas":"","items":[],"competencias":[],"hechizos":[]}
	for a in m.hoja.ATR: h[a] = 10
	for poder in m.hoja.Libro.LIBRO: h.hechizos.append(poder[0])
	return h

func registrar(k: String,path: String,img: Image = null) -> String:
	var nombre := path.get_file().get_basename()
	var uid := identidad(k,path.get_file())
	if uid=="": return ""
	var clave := ("" if historia==INICIAL else historia+"/")+k+"/"+path.get_file()
	if uid.begins_with("r_"): clave = historia+"/"+k+"/"+uid
	var id := "local_"+clave.to_lower().sha256_text().left(24)
	if historia==INICIAL: id = origenes.get(k+"/"+path.get_file(),id)
	var marco := {}
	var item := {"uid":uid,"name":nombre.left(100),"path":path,"local":true,"historia":historia}
	if k=="maps":
		if m.catalogo.maps.has(id): item.name = m.catalogo.maps[id].name
		var ficha: Dictionary = panoramas.get(path.get_file(),{})
		if not ficha.is_empty():
			var anterior: bool = FileAccess.get_sha256(path) in ficha.firmas
			if anterior and not ficha.visible: item.compatibilidad = true
			if ficha.visible:
				item.original = ficha.original
				if anterior: item.panoramica = "res://assets/"+path.get_file()
		var meta := JSON.new()
		if FileAccess.file_exists(path+".json") and meta.parse(FileAccess.get_file_as_string(path+".json"))==OK and meta.data is Dictionary and meta.data.get("name") is String:
			item.name = meta.data.name.left(100)
	if k=="actors":
		item.name = nombre.trim_prefix("PJ_").trim_prefix("PNJ_").left(100)
		item.merge({"type":"PC" if nombre.begins_with("PJ_") else "NPC","hp":10,"ac":10,"fue":10,"dex":10,"con":10,"ataques":[]})
		m.hoja.bases[id] = hoja_nueva(item.name)
		var json := path+".json"
		if FileAccess.file_exists(json):
			var plantilla := Paquete.leer_plantilla(json)
			if plantilla.is_empty():
				incidencias += 1
				return ""
			plantillas[id] = plantilla
			m.hoja.bases[id] = plantilla.hoja
			for campo in ["hp","name","ac","fue","dex","con"]: item[campo] = plantilla.hoja[campo]
			item.type = plantilla.tipo
			item.ataques = plantilla.ataques
			if plantilla.has("encuadre"):
				marco = plantilla.encuadre
	if k!="audio":
		var lado := 512 if k=="actors" else 240
		if item.has("panoramica"):
			var miniatura: Texture2D = load("res://assets/"+panoramas[path.get_file()].icon)
			img = miniatura.get_image()
		else:
			img = miniaturas.obtener(base.path_join(historia),uid,path,lado,marco,img,imagen)
		if img==null: return ""
		m.iconos[id] = ImageTexture.create_from_image(img)
	m.catalogo[k][id] = item
	return id

func abrir() -> void:
	cambiar(m.modo)
	popup_centered()

func preparar_grupos(barra: TabBar) -> void:
	barra.tab_alignment = TabBar.ALIGNMENT_CENTER
	for titulo in ["Todos","PJ","NPC"]: barra.add_tab(titulo)
	barra.set_tab_tooltip(1,"Personajes jugables")
	barra.set_tab_tooltip(2,"Personajes no jugables")

func coincide(barra: TabBar,item: Dictionary) -> bool:
	return barra.current_tab==0 or item.type==("PC" if barra.current_tab==1 else "NPC")

func cambiar(k: String) -> void:
	grupo = k
	formato.clear()
	formato.add_item("Todos los formatos")
	for ext in (AUDIO if k=="audio" else IMAGEN): formato.add_item(ext.to_upper())
	limpiar_filtros()
	grupos.visible = k=="actors"
	gestion.visible = k=="actors"
	tipo.select(CARPETAS.keys().find(k))
	pj.visible = k=="actors"
	retirados.set_pressed_no_signal(false)
	refrescar()

func refrescar(id_actual := "") -> void:
	revisar_faltantes()
	filtrar(id_actual)

func ordenados(k: String) -> Array:
	var ids: Array = m.catalogo[k].keys()
	if k=="maps" and historia==INICIAL and ids.has("pueblo_cenital"):
		ids.erase("pueblo_cenital")
		ids.push_front("pueblo_cenital")
	return ids

func filtrar(id_actual := "") -> void:
	var nombre := Etiquetas.normalizar(busqueda.text.strip_edges())
	var requeridas := Etiquetas.separar(Etiquetas.normalizar(filtro_tags.text))
	var extension := formato.get_item_text(formato.selected).to_lower() if formato.selected>0 else ""
	rotulo_tags.text = ""
	lista.clear()
	vista.texture = null
	var indice := 0
	for id in ordenados(grupo):
		if not pertenece(grupo,id,retirados.button_pressed): continue
		if ocultos.has(id)!=retirados.button_pressed: continue
		var item = m.catalogo[grupo][id]
		if grupo=="actors" and not coincide(grupos,item): continue
		if extension!="" and item.path.get_extension().to_lower()!=extension: continue
		if nombre!="" and nombre not in Etiquetas.normalizar(item.name+" "+item.path.get_file()): continue
		var tags := etiquetas_de(item)
		if not requeridas.is_empty():
			var texto := Etiquetas.normalizar(", ".join(tags))
			if not requeridas.all(func(tag): return tag in texto): continue
		var sufijo := ""
		if grupo=="actors": sufijo = "   ·   PJ" if item.type=="PC" else "   ·   NPC"
		var i := lista.add_item(item.name+sufijo,m.iconos.get(id))
		lista.set_item_tooltip(i,item.path.get_file()+("\n"+", ".join(tags) if not tags.is_empty() else ""))
		lista.set_item_metadata(i,id)
		if id==id_actual: indice = i
	usar.text = {"actors":"Colocar ficha","maps":"Abrir mapa","arte":"Mostrar en el visor","audio":"Reproducir"}[grupo]
	usar.disabled = retirados.button_pressed or lista.item_count==0
	boton_tags.disabled = lista.item_count==0 or not etiquetas.has(historia)
	editar.disabled = usar.disabled
	duplicar.disabled = lista.item_count==0
	quitar.text = "Restaurar" if retirados.button_pressed else "Archivar"
	if grupo in ["actors","maps"] and not retirados.button_pressed: quitar.text = "Quitar"
	quitar.tooltip_text = "Mover a Archivados sin afectar partidas existentes" if not retirados.button_pressed else "Volver a mostrar en la biblioteca"
	quitar.disabled = lista.item_count==0
	if lista.item_count>0 and retirados.button_pressed:
		var seleccionado: String = lista.get_item_metadata(indice)
		if m.catalogo[grupo][seleccionado].get("compatibilidad",false):
			quitar.disabled = true
			quitar.tooltip_text = "Esta versión antigua se conserva para partidas anteriores y no se puede restaurar a la lista activa."
	eliminar_mapa.visible = grupo=="maps" and retirados.button_pressed
	eliminar_mapa.disabled = lista.item_count==0
	categorias_audio.visible = grupo=="audio" and lista.item_count>0
	mensaje.text = "Importá MP3, WAV u Ogg Vorbis." if grupo=="audio" else "Importá PNG, JPG o WebP de hasta 8192 px por lado."
	if grupo=="actors": mensaje.text = "Creá o editá personajes sin colocarlos en el mapa. Quitar los mueve a Archivados."
	if lista.item_count:
		lista.select(indice)
		lista.ensure_current_is_visible()
		previsualizar(indice)
	if lista.item_count==0 and (nombre!="" or extension!="" or not requeridas.is_empty()): mensaje.text = "Sin coincidencias. Probá quitar algún filtro."
	if incidencias: mensaje.text = "Hay archivos que no pudieron cargarse. Revisá las carpetas de la historia."

func previsualizar(i: int) -> void:
	var id = lista.get_item_metadata(i)
	if retirados.button_pressed:
		quitar.disabled = m.catalogo[grupo][id].get("compatibilidad",false)
		quitar.tooltip_text = "Esta versión antigua se conserva para partidas anteriores y no se puede restaurar a la lista activa." if quitar.disabled else "Volver a mostrar en la biblioteca"
	vista.texture = m.iconos.get(id)
	if grupo=="audio":
		var categoria := categoria_audio(m.catalogo.audio[id])
		for k in botones_audio: botones_audio[k].set_pressed_no_signal(k==categoria)
	var tags := etiquetas_de(m.catalogo[grupo][id])
	rotulo_tags.text = ", ".join(tags) if not tags.is_empty() else "Sin etiquetas"
	rotulo_tags.tooltip_text = rotulo_tags.text

func seleccionar() -> void:
	selector.filters = PackedStringArray(["*.mp3,*.ogg,*.wav ; Audio"] if grupo=="audio" else ["*.png,*.jpg,*.jpeg,*.webp ; Imágenes"])
	selector.popup_centered_ratio(0.85)

func audio(path: String) -> AudioStream:
	match path.get_extension().to_lower():
		"wav": return AudioStreamWAV.load_from_file(path)
		"mp3": return AudioStreamMP3.load_from_file(path)
		"ogg": return AudioStreamOggVorbis.load_from_file(path)
	return null

func importar(paths: PackedStringArray) -> void:
	var ultimo := ""
	var total := 0
	for path in paths:
		var ext := path.get_extension().to_lower()
		if not ext in (AUDIO if grupo=="audio" else IMAGEN): continue
		var prefijo := ("PJ_" if pj.button_pressed else "PNJ_") if grupo=="actors" else ""
		var destino := carpeta().path_join(prefijo+path.get_file())
		if FileAccess.file_exists(destino) or reservado(grupo,destino) or path.get_file().get_basename().strip_edges()=="": continue
		var img: Image
		if grupo=="audio":
			if audio(path)==null: continue
		else:
			img = imagen(path)
			if img==null: continue
		var tmp := destino+".tmp"
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path(tmp))!=OK or DirAccess.rename_absolute(tmp,destino)!=OK: continue
		if grupo=="maps" and FileAccess.file_exists(destino+".eliminado"): DirAccess.remove_absolute(destino+".eliminado")
		ultimo = registrar(grupo,destino,img)
		if ultimo!="": total += 1
	m.refrescar_slots()
	retirados.set_pressed_no_signal(false)
	if ultimo!="": limpiar_filtros()
	if grupo=="actors" and ultimo!="" and grupos.current_tab!=0: grupos.current_tab = 1 if pj.button_pressed else 2
	refrescar(ultimo)
	m.poblar()
	mensaje.text = "Importados %d de %d. Se omiten duplicados, formatos inválidos y archivos que no se pudieron copiar."%[total,paths.size()]

func archivar() -> void:
	if lista.get_selected_items().is_empty(): return
	var id: String = lista.get_item_metadata(lista.get_selected_items()[0])
	cambiar_archivo(grupo,id)

func pedir_quitar_mapa(id: String) -> void:
	if not pertenece("maps",id) or ocultos.has(id): return
	var nombre: String = m.catalogo.maps[id].name
	m.preguntar("Quitar «%s» de la lista de mapas y conservarlo en Biblioteca → Mapas → Archivados" % nombre,quitar_mapa.bind(id),true)

func quitar_mapa(id: String) -> void:
	if not pertenece("maps",id) or ocultos.has(id): return
	cambiar_archivo("maps",id)
	m.aviso.text = mensaje.text

func pedir_eliminar_mapa() -> void:
	if grupo!="maps" or not retirados.button_pressed or lista.get_selected_items().is_empty(): return
	var id: String = lista.get_item_metadata(lista.get_selected_items()[0])
	if not ocultos.has(id) or not pertenece("maps",id,true): return
	m.preguntar("Eliminar definitivamente «%s» y sus archivos de esta historia?\n\nNo se puede deshacer. Las partidas que usen este mapa podrían dejar de abrirse hasta volver a vincularlo." % m.catalogo.maps[id].name,destruir_mapa.bind(id,historia),true)

func destruir_mapa(id: String,nombre_historia: String) -> void:
	if historia!=nombre_historia or not m.catalogo.maps.has(id) or not ocultos.has(id) or not pertenece("maps",id,true): return
	var item: Dictionary = m.catalogo.maps[id]
	var path: String = item.path
	# Evita que los mapas incluidos se copien nuevamente al reiniciar.
	var sello := FileAccess.open(path+".eliminado",FileAccess.WRITE)
	if sello==null:
		mensaje.text = "No se pudo preparar la eliminación del mapa."
		return
	sello.close()
	if FileAccess.file_exists(path) and DirAccess.remove_absolute(path)!=OK:
		DirAccess.remove_absolute(path+".eliminado")
		mensaje.text = "No se pudo eliminar el archivo del mapa."
		return
	var fallo := false
	for archivo in [path+".json",path+".archivado",base.path_join(historia).path_join(".miniaturas").path_join(item.uid+".bin")]:
		if FileAccess.file_exists(archivo) and DirAccess.remove_absolute(archivo)!=OK: fallo = true
	ocultos.erase(id)
	m.catalogo.maps.erase(id)
	m.iconos.erase(id)
	m.poblar()
	refrescar()
	mensaje.text = "Mapa eliminado, pero no se pudieron borrar todos sus archivos auxiliares." if fallo else "Mapa eliminado definitivamente."

func cambiar_archivo(tipo: String,id: String) -> void:
	var path := marca(tipo,id)
	if ocultos.has(id):
		if DirAccess.remove_absolute(path)!=OK:
			mensaje.text = "No se pudo restaurar el recurso."
			return
		ocultos.erase(id)
	else:
		if tipo=="maps" and not m.catalogo.maps.keys().any(func(k): return k!=id and pertenece("maps",k) and not ocultos.has(k)):
			mensaje.text = "Conservá al menos un mapa disponible."
			return
		var f := FileAccess.open(path,FileAccess.WRITE)
		if f==null:
			mensaje.text = "No se pudo guardar el cambio."
			return
		f.close()
		ocultos[id] = true
		if id==archivo_activo: limpiar_arte()
		if tipo=="audio": sonido.stop()
		if id==m.pendiente: m.cancelar()
	m.poblar()
	if visible: refrescar()
	mensaje.text = "Archivado. Las partidas guardadas conservan el recurso." if ocultos.has(id) else "Recurso restaurado."

func limpiar_arte() -> void:
	ilustracion = null
	archivo_activo = ""
	m.cronicas.publico = ""
	m.cronicas.indicar()
	if is_instance_valid(m.pantalla): m.pantalla.queue_redraw()

func activar() -> void:
	if usar.disabled or lista.get_selected_items().is_empty(): return
	var id: String = lista.get_item_metadata(lista.get_selected_items()[0])
	var item = m.catalogo[grupo][id]
	if grupo=="audio":
		sonido.stream = audio(item.path)
		if sonido.stream!=null: sonido.play()
		mensaje.text = "Reproduciendo "+item.name if sonido.playing else "No se pudo reproducir el audio."
	elif grupo=="arte":
		var img := imagen(item.path)
		if img==null:
			mensaje.text = "No se pudo abrir la ilustración."
			return
		m.cronicas.publico = ""
		ilustracion = ImageTexture.create_from_image(img)
		archivo_activo = id
		m.cronicas.indicar()
		if not is_instance_valid(m.ventana): m.alternar_visor()
		m.pantalla.queue_redraw()
		mensaje.text = "Ilustración seleccionada. Usá Volver al mapa para terminar."
	else:
		hide()
		if grupo=="actors": m.ui.grupos.current_tab = 1 if item.type=="PC" else 2
		m.cambiar_tab(grupo)
		for b in m.ui.filas.get_children():
			if b.get_meta("id")==id:
				m.seleccionar(b.get_index())
				break

func pertenece(k: String,id: String,incluir_compatibilidad := false) -> bool:
	return (incluir_compatibilidad or not m.catalogo[k][id].get("compatibilidad",false)) and m.catalogo[k][id].get("historia",INICIAL)==historia

func buscar_historia(nombre: String) -> int:
	for i in historias.item_count:
		if historias.get_item_text(i)==nombre: return i
	return -1

func sincronizar_historia(nombre: String) -> void:
	if historia!=nombre and buscar_historia(nombre)>=0: elegir_historia(nombre)

func elegir_historia(nombre: String) -> void:
	historia = nombre
	incluir.button_pressed = false
	m.seleccionar_campana()
	historias.select(buscar_historia(nombre))
	sonido.stop()
	limpiar_arte()
	m.cancelar()
	m.filtro.clear()
	m.poblar()
	cambiar(grupo)

func crear_historia() -> void:
	var nombre := nueva.text.strip_edges()
	if not Paquete.nombre_valido(nombre) or nombre in CARPETAS.values() or DirAccess.dir_exists_absolute(base.path_join(nombre)):
		mensaje.text = "Elegí un nombre válido y sin repetir."
		return
	if not Paquete.preparar(base.path_join(nombre)):
		mensaje.text = "No se pudo crear la historia."
		return
	registros[nombre] = {}
	etiquetas[nombre] = {}
	historias.add_item(nombre)
	nueva.clear()
	elegir_historia(nombre)

func cargar_historia(nombre: String) -> void:
	if not Paquete.preparar(base.path_join(nombre)): incidencias += 1
	historia = nombre
	historias.add_item(nombre)
	var raiz := base.path_join(nombre)
	var indice = Identidades.leer(raiz)
	if indice==null:
		incidencias += 1
		return
	var previo: Dictionary = indice.duplicate(true)
	var antiguos := Identidades.anteriores(raiz)
	for k in CARPETAS:
		for archivo in DirAccess.get_files_at(raiz.path_join(CARPETAS[k])):
			if Identidades.valido(k,archivo): Identidades.migrar_nombre(indice,k,archivo)
		for archivo in antiguos.get(k,{}): Identidades.migrar_nombre(indice,k,archivo)
	if previo!=indice and not guardar_indice(indice):
		incidencias += 1
		return
	registros[nombre] = indice
	var tags = Etiquetas.leer(raiz,indice)
	if tags==null: incidencias += 1
	else: etiquetas[nombre] = tags
	for k in CARPETAS:
		var dir := base.path_join(nombre).path_join(CARPETAS[k])
		for archivo in DirAccess.get_files_at(dir):
			if not Identidades.valido(k,archivo): continue
			var canonico := Identidades.nombre_registrado(indice,k,archivo)
			var id := registrar(k,dir.path_join(canonico))
			if id=="": incidencias += 1
			elif FileAccess.file_exists(marca(k,id)): ocultos[id] = true

func instalar_inicial() -> void:
	var raiz := base.path_join(INICIAL)
	# La versión anterior solo guardaba los archivos importados en estas carpetas.
	var sello := raiz.path_join(".migrado")
	for k in CARPETAS:
		var dir := raiz.path_join(CARPETAS[k])
		var viejo := base.path_join(CARPETAS[k])
		if k in ["maps","actors"]:
			for id in m.catalogo[k]:
				var a = m.catalogo[k][id]
				var archivo: String = a.path if k=="maps" else a.icon
				origenes[k+"/"+archivo] = id
				var path := dir.path_join(archivo)
				if k=="maps" and FileAccess.file_exists(path+".eliminado"): continue
				if not FileAccess.file_exists(path):
					var textura: Texture2D = load("res://assets/"+archivo)
					var img := textura.get_image()
					if img.is_compressed(): img.decompress()
					var err := img.save_png(path) if path.get_extension().to_lower()=="png" else img.save_jpg(path,0.97)
					if err!=OK: incidencias += 1
				if k=="maps" and not FileAccess.file_exists(path+".json"):
					if not Paquete.escribir_json(path+".json",{"name":a.name}): incidencias += 1
				if k=="actors" and not FileAccess.file_exists(path+".json"):
					var datos := {"version":1,"hoja":m.hoja.bases[id],"tipo":a.type,"ataques":a.ataques,"recursos":preload("res://recursos.gd").inicial(a)}
					if not Paquete.escribir_json(path+".json",datos): incidencias += 1
				if FileAccess.file_exists(viejo.path_join(id+".archivado")) and not FileAccess.file_exists(sello):
					Paquete.escribir_json(path+".archivado",{})
		if k=="arte":
			for archivo in ResourceLoader.list_directory("res://assets/entorno"):
				if archivo.get_extension()!="jpg": continue
				var path := dir.path_join(archivo)
				if FileAccess.file_exists(path): continue
				var img: Image = load("res://assets/entorno/"+archivo).get_image()
				if img.is_compressed(): img.decompress()
				if img.save_jpg(path,0.97)!=OK: incidencias += 1
		if FileAccess.file_exists(sello) or not DirAccess.dir_exists_absolute(viejo): continue
		for archivo in DirAccess.get_files_at(viejo):
			if not archivo.get_extension().to_lower() in (AUDIO if k=="audio" else IMAGEN): continue
			var path := dir.path_join(archivo)
			if not FileAccess.file_exists(path) and DirAccess.copy_absolute(viejo.path_join(archivo),path)!=OK:
				incidencias += 1
				continue
			var id: String = "local_"+(k+"/"+archivo).to_lower().sha256_text().left(24)
			if FileAccess.file_exists(viejo.path_join(id+".archivado")): Paquete.escribir_json(path+".archivado",{})
	if incidencias==0 and not FileAccess.file_exists(sello): Paquete.escribir_json(sello,{})

func instanciar(id: String) -> Dictionary:
	var f := {"id":id,"pg":m.catalogo.actors[id].hp,"tipo":m.catalogo.actors[id].type}
	if m.catalogo.actors[id].get("local",false): f.hoja = m.hoja.bases[id].duplicate(true)
	if plantillas.has(id):
		var t = plantillas[id]
		f.recursos = t.recursos.duplicate(true)
		if t.has("personalizado"): f.personalizado = t.personalizado.duplicate(true)
	return f

func personaje(accion: String) -> void:
	if grupo!="actors" or m.hoja.visible: return
	var datos := {"accion":accion,"destino":"","tipo":"NPC" if grupos.current_tab==2 else "PC","ataques":[],"recursos":preload("res://recursos.gd").inicial({})}
	if accion=="Crear":
		datos.hoja = hoja_nueva("Nuevo personaje")
		datos.imagen = m.ui.simbolo("actors",256).get_image()
	else:
		if lista.get_selected_items().is_empty(): return
		var id: String = lista.get_item_metadata(lista.get_selected_items()[0])
		var a = m.catalogo.actors[id]
		datos.imagen = imagen(a.path)
		if datos.imagen==null:
			mensaje.text = "No se pudo abrir el retrato."
			return
		datos.tipo = a.type
		datos.hoja = m.hoja.bases[id].duplicate(true)
		datos.ataques = a.ataques.duplicate(true)
		var t: Dictionary = plantillas.get(id,{})
		if t.has("encuadre"): datos.encuadre = t.encuadre.duplicate()
		if t.has("recursos"): datos.recursos = t.recursos.duplicate(true)
		if t.has("personalizado"): datos.personalizado = t.personalizado.duplicate(true)
		if accion=="Editar":
			datos.destino = a.path
			datos.tipo_anterior = t.get("tipo_anterior",a.type)
			datos.hoja_anterior = t.get("hoja_anterior",m.hoja.bases[id])
		else: datos.hoja.name = datos.hoja.name.left(110)+" · copia"
	hide()
	m.hoja.editar_personaje(datos)

func guardar_personaje(d: Dictionary) -> bool:
	var datos := {"version":1,"tipo":d.tipo,"hoja":d.hoja,"ataques":d.ataques,"recursos":d.recursos}
	for campo in ["personalizado","tipo_anterior","hoja_anterior","encuadre"]:
		if d.has(campo): datos[campo] = d[campo]
	var id := escribir_personaje(datos,d.imagen,d.destino,d.get("reemplazar",false))
	if id=="": return false
	m.tablero.queue_redraw()
	if is_instance_valid(m.pantalla): m.pantalla.queue_redraw()
	retirados.set_pressed_no_signal(false)
	limpiar_filtros()
	grupos.current_tab = 1 if d.tipo=="PC" else 2
	refrescar(id)
	mensaje.text = "Personaje guardado · "+d.hoja.name
	return true

func guardar_plantilla(f: Dictionary) -> void:
	var a = m.catalogo.actors[f.id]
	var datos := {"version":1,"tipo":f.get("tipo",a.type),"hoja":f.hoja,"ataques":a.ataques,"recursos":f.recursos.duplicate(true)}
	datos.recursos.concentracion = {}
	datos.recursos.actual = datos.recursos.maximos.duplicate()
	if f.has("personalizado"): datos.personalizado = f.personalizado
	if plantillas.get(f.id,{}).has("encuadre"): datos.encuadre = plantillas[f.id].encuadre
	var img: Image = imagen(a.path) if a.get("local",false) else m.iconos[f.id].get_image()
	var id := escribir_personaje(datos,img)
	m.aviso.text = "No se pudo guardar la plantilla." if id=="" else "Plantilla guardada en "+historia+" · "+m.catalogo.actors[id].path.get_file()

func escribir_personaje(datos: Dictionary,img: Image,path := "",reemplazar := false) -> String:
	if img==null or Paquete.validar_plantilla(datos).is_empty(): return ""
	var nuevo := path==""
	if nuevo:
		var dir := base.path_join(historia).path_join("Personajes")
		var nombre := "Ficha_"+str(datos.hoja.name).validate_filename().left(50)
		path = dir.path_join(nombre+".png")
		var n := 1
		while FileAccess.file_exists(path) or FileAccess.file_exists(path+".json") or reservado("actors",path):
			n += 1
			path = dir.path_join(nombre+"_"+str(n)+".png")
		if img.save_png(path)!=OK: return ""
	elif reemplazar:
		var tmp := path+".tmp"
		var err: Error
		match path.get_extension().to_lower():
			"jpg","jpeg": err = img.save_jpg(tmp,0.97)
			"webp": err = img.save_webp(tmp,true)
			_: err = img.save_png(tmp)
		if err!=OK or DirAccess.copy_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path(path+".bak"))!=OK: return ""
		if DirAccess.rename_absolute(tmp,path)!=OK: return ""
		img = imagen(path)
	if not Paquete.escribir_json(path+".json",datos):
		if nuevo: DirAccess.remove_absolute(path)
		elif reemplazar: DirAccess.rename_absolute(path+".bak",path)
		return ""
	var id := registrar("actors",path,img)
	m.poblar()
	return id

func zip(exportar: bool) -> void:
	dialogo_zip.file_mode = FileDialog.FILE_MODE_SAVE_FILE if exportar else FileDialog.FILE_MODE_OPEN_FILE
	dialogo_zip.title = "Exportar historia" if exportar else "Importar historia"
	dialogo_zip.current_file = historia+".zip" if exportar else ""
	dialogo_zip.popup_centered_ratio(0.85)

func procesar_zip(path: String) -> void:
	if dialogo_zip.file_mode==FileDialog.FILE_MODE_SAVE_FILE:
		if path.get_extension().to_lower()!="zip": path += ".zip"
		if Paquete.exportar(base,historia,path,incluir.button_pressed):
			mensaje.text = ("Historia y partidas guardadas" if incluir.button_pressed else "Solo recursos")+" · "+path
			incluir.button_pressed = false
		else: mensaje.text = "No se pudo exportar. Revisá las partidas, los recursos y los permisos."
	else:
		paquete_pendiente = Paquete.previsualizar(base,path)
		if paquete_pendiente.is_empty():
			mensaje.text = "ZIP inválido o incompleto. Revisá archivos repetidos, partidas y recursos."
			return
		var info := paquete_pendiente
		resumen_zip.text = "Historia · "+info.original
		if info.sugerido!=info.original:
			resumen_zip.text += "\nYa existe esa historia. Usá la copia numerada, elegí otro nombre o cancelá."
		contenido_zip.clear()
		var totales := PackedStringArray()
		for k in Paquete.CARPETAS:
			var elementos: PackedStringArray = info.contenido[k]
			totales.append("%s %d"%[k,elementos.size()])
			for elemento in elementos:
				var fila := contenido_zip.add_item(k+"  ·  "+elemento)
				contenido_zip.set_item_tooltip(fila,elemento)
		resumen_zip.text += "\n"+"   |   ".join(totales)
		destino_zip.text = info.sugerido
		validar_destino()
		previa.popup_centered(Vector2i(730,480))

func preparar_previa() -> void:
	add_child(previa)
	previa.title = "Vista previa de importación"
	previa.ok_button_text = "Importar historia"
	previa.cancel_button_text = "Cancelar"
	previa.confirmed.connect(confirmar_importacion)
	previa.canceled.connect(func(): paquete_pendiente.clear())
	var v := VBoxContainer.new()
	previa.add_child(v)
	v.add_theme_constant_override("separation",10)
	# El diálogo mide el texto antes de distribuir el ancho de la columna.
	resumen_zip.custom_minimum_size.x = 680
	resumen_zip.size.x = 680
	resumen_zip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resumen_zip.max_lines_visible = 6
	v.add_child(resumen_zip)
	contenido_zip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(contenido_zip)
	var fila = m.fila(v)
	m.ui.etiqueta(fila,"Nombre de destino",15,m.ORO)
	fila.add_child(destino_zip)
	m.expandir(destino_zip)
	destino_zip.max_length = 64
	destino_zip.text_changed.connect(func(_s): validar_destino())
	m.boton(fila,"Usar sugerido",func():
		destino_zip.text = paquete_pendiente.sugerido
		validar_destino())
	v.add_child(estado_zip)

func validar_destino() -> void:
	var valido := Paquete.disponible(base,destino_zip.text)
	previa.get_ok_button().disabled = not valido
	estado_zip.text = "Se creará una historia independiente. Las existentes se conservan." if valido else "Nombre ocupado o inválido. Elegí otro nombre."

func confirmar_importacion() -> void:
	if paquete_pendiente.is_empty(): return
	var info := paquete_pendiente
	paquete_pendiente = {}
	var destino := destino_zip.text
	if not Paquete.disponible(base,destino):
		mensaje.text = "El destino ya no está disponible. Volvé a seleccionar el ZIP."
		return
	var nombre := Paquete.importar(base,info.path,destino,info.firma)
	if nombre=="":
		mensaje.text = "No se importó la historia. Revisá si cambió el ZIP o si hay problemas de permisos."
		return
	cargar_historia(nombre)
	elegir_historia(nombre)
	mensaje.text = "Historia importada · "+nombre

func guardar_indice(indice: Dictionary) -> bool:
	var path := base.path_join(historia).path_join(Identidades.ARCHIVO)
	return Identidades.validar(indice) and Paquete.escribir_json(path,indice)

func reservado(k: String,path: String) -> bool:
	var nombre := path.get_file().to_lower()
	for n in registros.get(historia,{}).get(k,{}):
		if n.to_lower()==nombre: return true
	return false

func identidad(k: String,n: String) -> String:
	if not registros.has(historia): return ""
	var indice: Dictionary = registros[historia]
	if indice.get(k,{}).has(n): return indice[k][n]
	var uid := Identidades.asignar(indice,k,n,false)
	if guardar_indice(indice): return uid
	indice[k].erase(n)
	incidencias += 1
	return ""

func revisar_faltantes() -> void:
	faltantes.clear()
	var indice: Dictionary = registros.get(historia,{})
	for k in indice:
		var dir := base.path_join(historia).path_join(CARPETAS[k])
		for n in indice[k]:
			if FileAccess.file_exists(dir.path_join(n)): continue
			var i := faltantes.item_count
			faltantes.add_item("Falta · "+CARPETAS[k]+" / "+n)
			faltantes.set_item_metadata(i,[k,n])
	fila_faltantes.visible = faltantes.item_count>0

func elegir_recurso() -> void:
	if faltantes.selected<0: return
	var datos: Array = faltantes.get_selected_metadata()
	var ext: String = datos[1].get_extension()
	vinculo.title = "Volver a vincular · "+datos[1]
	vinculo.filters = PackedStringArray(["*."+ext+" ; Recurso original"])
	vinculo.popup_centered_ratio(0.85)

func vincular(origen: String) -> void:
	if faltantes.selected<0: return
	var datos: Array = faltantes.get_selected_metadata()
	var k: String = datos[0]
	var n: String = datos[1]
	var destino := base.path_join(historia).path_join(CARPETAS[k]).path_join(n)
	mensaje.text = "Elegí un archivo válido del mismo formato (."+n.get_extension()+")."
	if origen.get_extension().to_lower()!=n.get_extension().to_lower(): return
	var img: Image
	if k=="audio":
		if audio(origen)==null: return
	else:
		img = imagen(origen)
		if img==null: return
	var tmp := destino+".recuperar-"+str(Time.get_ticks_usec())
	var copiar := ProjectSettings.globalize_path(origen)!=ProjectSettings.globalize_path(destino)
	mensaje.text = "No se pudo recuperar el archivo. Revisá el destino y los permisos."
	if copiar:
		if FileAccess.file_exists(destino): return
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(origen),ProjectSettings.globalize_path(tmp))!=OK: return
		if FileAccess.file_exists(destino) or DirAccess.rename_absolute(tmp,destino)!=OK:
			DirAccess.remove_absolute(tmp)
			return
	var id := registrar(k,destino,img)
	if id=="":
		if copiar: DirAccess.remove_absolute(destino)
		mensaje.text = "No se pudo leer la ficha asociada. Revisá su archivo JSON."
		return
	if FileAccess.file_exists(marca(k,id)): ocultos[id] = true
	var slot: int = m.seleccionada()
	m.refrescar_slots()
	if slot>0 and m.slots.get_item_index(slot)>=0: m.slots.select(m.slots.get_item_index(slot))
	m.poblar()
	cambiar(k)
	mensaje.text = "Recurso recuperado · "+n+". Ya podés volver a intentar retomar la partida."
func preparar_busqueda(v: VBoxContainer) -> void:
	var fila = m.fila(v)
	busqueda.placeholder_text = "Nombre o archivo"
	filtro_tags.placeholder_text = "Etiquetas, separadas por comas"
	for campo in [busqueda,filtro_tags]:
		fila.add_child(campo)
		m.expandir(campo)
		campo.clear_button_enabled = true
		campo.text_changed.connect(func(_s): filtrar())
	fila.add_child(formato)
	formato.item_selected.connect(func(_i): filtrar())
	m.boton(fila,"Limpiar",func():
		limpiar_filtros()
		grupos.current_tab = 0
		filtrar())
	boton_tags = m.boton(fila,"Etiquetas…",abrir_etiquetas)
	add_child(editar_tags)
	editar_tags.ok_button_text = "Guardar"
	editar_tags.cancel_button_text = "Cancelar"
	editar_tags.confirmed.connect(guardar_etiquetas)
	var caja := VBoxContainer.new()
	editar_tags.add_child(caja)
	campo_tags.placeholder_text = "Ej. bosque, capítulo 2, secreto"
	campo_tags.text_changed.connect(func(_s): validar_etiquetas())
	caja.add_child(campo_tags)
	caja.add_child(aviso_tags)

func limpiar_filtros() -> void:
	busqueda.text = ""
	filtro_tags.text = ""
	if formato.item_count: formato.select(0)

func etiquetas_de(item: Dictionary) -> Array:
	return etiquetas.get(historia,{}).get(item.get("uid",""),[])

func abrir_etiquetas() -> void:
	if lista.get_selected_items().is_empty(): return
	var id = lista.get_item_metadata(lista.get_selected_items()[0])
	var item: Dictionary = m.catalogo[grupo][id]
	editar_tags.title = "Etiquetas · "+item.name
	campo_tags.text = ", ".join(etiquetas_de(item))
	validar_etiquetas()
	editar_tags.popup_centered(Vector2i(540,150))
	campo_tags.grab_focus()

func validar_etiquetas() -> bool:
	var tags := Etiquetas.separar(campo_tags.text)
	var valido := tags.size()<=20 and tags.all(func(t): return t.length()<=40)
	editar_tags.get_ok_button().disabled = not valido
	aviso_tags.text = "Separá con comas. Dejá vacío para borrar todas." if valido else "Máximo 20 etiquetas de hasta 40 caracteres cada una."
	return valido

func guardar_etiquetas() -> void:
	if lista.get_selected_items().is_empty() or not validar_etiquetas(): return
	var id: String = lista.get_item_metadata(lista.get_selected_items()[0])
	var uid: String = m.catalogo[grupo][id].uid
	var datos: Dictionary = etiquetas[historia].duplicate()
	var tags := Etiquetas.separar(campo_tags.text)
	if tags.is_empty(): datos.erase(uid)
	else: datos[uid] = tags
	if not Paquete.escribir_json(base.path_join(historia).path_join(Etiquetas.ARCHIVO),datos):
		mensaje.text = "No se pudieron guardar las etiquetas."
		return
	etiquetas[historia] = datos
	filtrar(id)
func categoria_audio(item: Dictionary) -> String:
	var tags: Array = etiquetas.get(item.historia,{}).get(item.uid,[])
	for tag in tags:
		var clave := Etiquetas.normalizar(tag)
		if clave in m.mezcla.NOMBRES: return clave
	# Respetar el canal de uso anterior si la pista aún no tiene categoría.
	for k in m.mezcla.NOMBRES:
		for escena in m.datos.get("escenas",{}).values():
			if escena.get("mezcla",{}).get(k,{}).get("uid","")==item.uid: return k
	var nombre := " "+Etiquetas.normalizar(item.name).get_basename().replace("_"," ").replace("-"," ")+" "
	for pista in ["ambiente","ambient","lluvia","viento","bosque","olas","rio","rain","forest"]:
		if (" "+pista+" ") in nombre: return "ambiente"
	for pista in ["musica","music","tema","banda sonora","soundtrack","melodia","cancion"]:
		if (" "+pista+" ") in nombre: return "musica"
	return "efectos"

func clasificar_audio(categoria: String) -> void:
	if grupo!="audio" or lista.get_selected_items().is_empty(): return
	var id = lista.get_item_metadata(lista.get_selected_items()[0])
	var item: Dictionary = m.catalogo.audio[id]
	var tags := etiquetas_de(item).filter(func(t): return Etiquetas.normalizar(t) not in m.mezcla.NOMBRES)
	if not etiquetas.has(historia) or tags.size()>=20:
		mensaje.text = "Revisá las etiquetas. Se necesita una libre para la categoría."
		previsualizar(lista.get_selected_items()[0])
		return
	tags.append(m.mezcla.NOMBRES[categoria])
	var datos: Dictionary = etiquetas[historia].duplicate()
	datos[item.uid] = tags
	if not Paquete.escribir_json(base.path_join(historia).path_join(Etiquetas.ARCHIVO),datos):
		mensaje.text = "No se pudo guardar la categoría."
		previsualizar(lista.get_selected_items()[0])
		return
	etiquetas[historia] = datos
	filtrar(id)
	mensaje.text = item.name+" · "+m.mezcla.NOMBRES[categoria]
