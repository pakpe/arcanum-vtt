extends VBoxContainer

const MAX_ENTIDADES := 200
const MAX_RELACIONES := 500
const MAX_NOTAS := 4000
const MAX_PUBLICO := 280
const TIPOS := ["pnj","personaje","faccion"]
var m
var diario
var seleccionado := ""
var relacion := -1
var lista := OptionButton.new()
var nombre := LineEdit.new()
var tipo := OptionButton.new()
var compartible := CheckBox.new()
var publico := TextEdit.new()
var privado := TextEdit.new()
var relaciones := OptionButton.new()
var entrantes := OptionButton.new()
var destino := OptionButton.new()
var texto_publico := LineEdit.new()
var texto_privado := LineEdit.new()
var compartir_relacion := CheckBox.new()
var mensaje := Label.new()

static func texto_corto(t: Variant, limite: int, requerido := false) -> bool:
	return t is String and t.length()<=limite and (not requerido or not t.strip_edges().is_empty()) and not t.contains("\n") and not t.contains("\r")

static func id_valido(id: Variant) -> bool:
	return id is String and id.length()==32 and id==id.to_lower() and id.is_valid_hex_number()

static func valida(d: Variant) -> bool:
	if not d is Dictionary or not d.get("entidades") is Array or not d.get("relaciones") is Array: return false
	if d.entidades.size()>MAX_ENTIDADES or d.relaciones.size()>MAX_RELACIONES: return false
	var ids := {}
	for e in d.entidades:
		if not e is Dictionary or not id_valido(e.get("id")) or ids.has(e.id): return false
		if not texto_corto(e.get("nombre"),80,true) or not e.get("tipo") is String or e.tipo not in TIPOS: return false
		if not e.get("compartible") is bool or not e.get("publico") is String or e.publico.length()>MAX_PUBLICO: return false
		if not e.get("privado") is String or e.privado.length()>MAX_NOTAS: return false
		ids[e.id] = true
	for r in d.relaciones:
		if not r is Dictionary or not r.get("origen") is String or not r.get("destino") is String: return false
		if not ids.has(r.origen) or not ids.has(r.destino) or r.origen==r.destino: return false
		if not r.get("compartible") is bool or not texto_corto(r.get("publico"),160) or not texto_corto(r.get("privado"),160): return false
		if r.publico.strip_edges().is_empty() and r.privado.strip_edges().is_empty(): return false
	return true

func construir(mesa, panel_diario) -> void:
	m = mesa
	diario = panel_diario
	add_child(HSeparator.new())
	m.ui.etiqueta(self,"PERSONAJES Y FACCIONES",12,m.ORO)
	m.ui.ayuda(self,"Los datos son privados hasta publicar en el visor.")
	lista.fit_to_longest_item = false
	lista.item_selected.connect(elegir)
	var seleccion_registro = m.ui.columnas(self,2)
	seleccion_registro.add_child(lista)
	m.expandir(lista)
	var nuevo_btn = m.boton(seleccion_registro,"Nuevo",nuevo)
	nuevo_btn.tooltip_text = "Nuevo registro"
	nombre.placeholder_text = "Nombre del PNJ, personaje o facción"
	nombre.max_length = 80
	add_child(nombre)
	for t in ["PNJ","Personaje","Facción"]: tipo.add_item(t)
	add_child(tipo)
	compartible.text = "Autorizar información pública"
	add_child(compartible)
	m.ui.etiqueta(self,"TEXTO PÚBLICO",12,m.ORO)
	publico.placeholder_text = "Información pública · hasta 280 caracteres"
	publico.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	publico.custom_minimum_size.y = 70
	add_child(publico)
	m.ui.etiqueta(self,"NOTAS PRIVADAS · SOLO MÁSTER",12,m.ORO)
	privado.placeholder_text = "Notas privadas del máster"
	privado.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	privado.custom_minimum_size.y = 80
	add_child(privado)
	var fila = m.fila(self)
	m.boton(fila,"Guardar registro",guardar)
	m.boton(fila,"Eliminar",pedir_eliminar)
	var publicacion = m.ui.columnas(self,2)
	var mostrar = m.boton(publicacion,"Mostrar",publicar)
	mostrar.tooltip_text = "Mostrar información pública en visor"
	m.expandir(mostrar)
	var ocultar = m.boton(publicacion,"Retirar",retirar)
	ocultar.tooltip_text = "Retirar publicación"
	m.expandir(ocultar)
	m.ui.etiqueta(self,"RELACIONES HACIA ESTE REGISTRO",12,m.ORO)
	entrantes.fit_to_longest_item = false
	entrantes.item_selected.connect(ir_origen)
	add_child(entrantes)
	m.ui.etiqueta(self,"RELACIONES DESDE ESTE REGISTRO",12,m.ORO)
	relaciones.fit_to_longest_item = false
	relaciones.item_selected.connect(elegir_relacion)
	var seleccion_relacion = m.ui.columnas(self,2)
	seleccion_relacion.add_child(relaciones)
	m.expandir(relaciones)
	var relacion_btn = m.boton(seleccion_relacion,"Nueva",nueva_relacion)
	relacion_btn.tooltip_text = "Nueva relación"
	destino.fit_to_longest_item = false
	add_child(destino)
	m.ui.etiqueta(self,"RELACIÓN PÚBLICA",12,m.ORO)
	texto_publico.placeholder_text = "Relación pública (opcional)"
	texto_publico.max_length = 160
	add_child(texto_publico)
	m.ui.etiqueta(self,"RELACIÓN PRIVADA · SOLO MÁSTER",12,m.ORO)
	texto_privado.placeholder_text = "Relación privada (opcional)"
	texto_privado.max_length = 160
	add_child(texto_privado)
	compartir_relacion.text = "Permitir compartir esta relación"
	add_child(compartir_relacion)
	fila = m.fila(self)
	m.boton(fila,"Guardar relación",guardar_relacion)
	m.boton(fila,"Eliminar relación",pedir_eliminar_relacion)
	mensaje.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(mensaje)

func datos() -> Dictionary:
	return m.datos.get("diario",{}).get("registro",{"entidades":[],"relaciones":[]})

func guardar_datos() -> Dictionary:
	var d: Dictionary = diario.diario()
	if not d.has("registro"): d.registro = {"entidades":[],"relaciones":[]}
	return d.registro

func entidad(id: String) -> Dictionary:
	for e in datos().entidades:
		if e.id == id: return e
	return {}

func abrir() -> void:
	refrescar("")

func refrescar(id: String) -> void:
	lista.clear()
	for e in datos().entidades:
		lista.add_item("%s · %s" % [TIPOS_TEXTO(e.tipo),e.nombre])
		lista.set_item_metadata(lista.item_count-1,e.id)
	for i in lista.item_count:
		if lista.get_item_metadata(i)==id:
			lista.select(i)
			elegir(i)
			return
	nuevo()

static func TIPOS_TEXTO(t: String) -> String:
	return {"pnj":"PNJ","personaje":"Personaje","faccion":"Facción"}.get(t,t)

func nuevo() -> void:
	seleccionado = ""
	lista.select(-1)
	nombre.clear()
	tipo.select(0)
	compartible.button_pressed = false
	publico.clear()
	privado.clear()
	relaciones.clear()
	entrantes.clear()
	destino.clear()
	nueva_relacion()
	mensaje.text = "Guardá el registro antes de añadir relaciones."

func elegir(i: int) -> void:
	if i<0 or i>=lista.item_count: return
	var e := entidad(lista.get_item_metadata(i))
	if e.is_empty(): return
	seleccionado = e.id
	nombre.text = e.nombre
	tipo.select(TIPOS.find(e.tipo))
	compartible.button_pressed = e.compartible
	publico.text = e.publico
	privado.text = e.privado
	refrescar_relaciones(-1)
	mensaje.text = "Guardá los cambios antes de cambiar de registro. La publicación no se actualiza sola."

func guardar() -> void:
	var n := nombre.text.strip_edges()
	if not texto_corto(n,80,true) or publico.text.length()>MAX_PUBLICO or privado.text.length()>MAX_NOTAS:
		mensaje.text = "Indicá un nombre, hasta 280 caracteres públicos y 4 000 privados."
		return
	if seleccionado=="" and datos().entidades.size()>=MAX_ENTIDADES:
		mensaje.text = "Se alcanzó el límite de 200 registros."
		return
	var d := guardar_datos()
	if seleccionado=="":
		seleccionado = m.permisos.nuevo_id()
		while not entidad(seleccionado).is_empty(): seleccionado = m.permisos.nuevo_id()
		d.entidades.append({"id":seleccionado})
	var e := entidad(seleccionado)
	e.nombre = n
	e.tipo = TIPOS[tipo.selected]
	e.compartible = compartible.button_pressed
	e.publico = publico.text
	e.privado = privado.text
	m.marcar()
	refrescar(seleccionado)
	mensaje.text = "Registro guardado en la mesa. Guardá la partida para conservarlo."

func pedir_eliminar() -> void:
	if seleccionado!="": m.preguntar("Eliminar este registro y todas sus relaciones",eliminar,true)

func eliminar() -> void:
	if seleccionado=="": return
	var d := datos()
	for i in range(d.relaciones.size()-1,-1,-1):
		if d.relaciones[i].origen==seleccionado or d.relaciones[i].destino==seleccionado: d.relaciones.remove_at(i)
	for i in range(d.entidades.size()-1,-1,-1):
		if d.entidades[i].id==seleccionado: d.entidades.remove_at(i)
	m.marcar()
	refrescar("")
	mensaje.text = "Registro y relaciones eliminados. La publicación anterior permanece hasta retirarla."

func refrescar_relaciones(indice: int) -> void:
	relaciones.clear()
	entrantes.clear()
	destino.clear()
	for e in datos().entidades:
		if e.id!=seleccionado:
			destino.add_item(TIPOS_TEXTO(e.tipo)+" · "+e.nombre)
			destino.set_item_metadata(destino.item_count-1,e.id)
	for i in datos().relaciones.size():
		var r: Dictionary = datos().relaciones[i]
		if r.destino==seleccionado:
			var origen := entidad(r.origen)
			entrantes.add_item(origen.get("nombre","")+" · "+(r.publico if r.publico!="" else r.privado))
			entrantes.set_item_metadata(entrantes.item_count-1,r.origen)
		if r.origen!=seleccionado: continue
		var otra := entidad(r.destino)
		relaciones.add_item(otra.get("nombre","") + " · " + (r.publico if r.publico!="" else r.privado))
		relaciones.set_item_metadata(relaciones.item_count-1,i)
	entrantes.select(-1)
	entrantes.disabled = entrantes.item_count==0
	for i in relaciones.item_count:
		if relaciones.get_item_metadata(i)==indice:
			relaciones.select(i)
			elegir_relacion(i)
			return
	nueva_relacion()

func ir_origen(i: int) -> void:
	if i>=0 and i<entrantes.item_count:
		refrescar(entrantes.get_item_metadata(i))

func nueva_relacion() -> void:
	relacion = -1
	relaciones.select(-1)
	if destino.item_count>0: destino.select(0)
	texto_publico.clear()
	texto_privado.clear()
	compartir_relacion.button_pressed = false

func elegir_relacion(i: int) -> void:
	if i<0 or i>=relaciones.item_count: return
	relacion = int(relaciones.get_item_metadata(i))
	var r: Dictionary = datos().relaciones[relacion]
	for j in destino.item_count:
		if destino.get_item_metadata(j)==r.destino: destino.select(j)
	texto_publico.text = r.publico
	texto_privado.text = r.privado
	compartir_relacion.button_pressed = r.compartible

func guardar_relacion() -> void:
	if seleccionado=="" or destino.selected<0:
		mensaje.text = "Guardá dos registros diferentes para relacionarlos."
		return
	var pub := texto_publico.text.strip_edges()
	var priv := texto_privado.text.strip_edges()
	if not texto_corto(pub,160) or not texto_corto(priv,160) or (pub=="" and priv==""):
		mensaje.text = "Escribí una descripción pública o privada de la relación."
		return
	if relacion<0 and datos().relaciones.size()>=MAX_RELACIONES:
		mensaje.text = "Se alcanzó el límite de 500 relaciones."
		return
	var item := {"origen":seleccionado,"destino":destino.get_selected_metadata(),"publico":pub,"privado":priv,"compartible":compartir_relacion.button_pressed}
	var items: Array = guardar_datos().relaciones
	if relacion<0:
		items.append(item)
		relacion = items.size()-1
	else: items[relacion] = item
	m.marcar()
	refrescar_relaciones(relacion)
	mensaje.text = "Relación guardada en la mesa. Guardá la partida para conservarla."

func pedir_eliminar_relacion() -> void:
	if relacion>=0: m.preguntar("Eliminar esta relación",eliminar_relacion,true)

func eliminar_relacion() -> void:
	if relacion<0 or relacion>=datos().relaciones.size(): return
	datos().relaciones.remove_at(relacion)
	m.marcar()
	refrescar_relaciones(-1)
	mensaje.text = "Relación eliminada. Guardá la partida para conservar el cambio."

func texto_para_publicar() -> String:
	var e := entidad(seleccionado)
	if e.is_empty() or not e.compartible: return ""
	var resultado: String = e.nombre + ("\n"+e.publico.strip_edges() if e.publico.strip_edges()!="" else "")
	for r in datos().relaciones:
		if r.origen!=seleccionado or not r.compartible or r.publico.strip_edges()=="": continue
		var otra := entidad(r.destino)
		if otra.is_empty() or not otra.compartible: continue
		var linea: String = "\n"+otra.nombre+": "+r.publico
		if resultado.length()+linea.length()<=480: resultado += linea
	return resultado

func publicar() -> void:
	var texto := texto_para_publicar()
	if texto=="":
		mensaje.text = "Guardá y autorizá el registro antes de publicarlo."
		return
	m.biblioteca.limpiar_arte()
	m.cronicas.publico = texto
	if not is_instance_valid(m.ventana): m.alternar_visor()
	if is_instance_valid(m.pantalla): m.pantalla.queue_redraw()
	mensaje.text = "Publicado: solo nombre, texto público y relaciones autorizadas. Los cambios requieren volver a publicar."

func retirar() -> void:
	m.biblioteca.limpiar_arte()
	mensaje.text = "Publicación retirada del visor."
