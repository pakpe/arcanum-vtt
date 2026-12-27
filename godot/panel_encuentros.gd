extends VBoxContainer

const Plan = preload("res://encuentro.gd")
const Paquete = preload("res://paquete.gd")
const Eq = preload("res://equipo.gd")
var m
var libro := {}
var dir := ""
var actores := {}
var borrador := {}
var historia := ""
var marcado := -1
var preparando := false
var nombre := LineEdit.new()
var lista := VBoxContainer.new()
var filas := VBoxContainer.new()
var actor := OptionButton.new()
var ronda := SpinBox.new()
var secreto := CheckBox.new()
var oro := SpinBox.new()
var objetos := OptionButton.new()
var cantidad := SpinBox.new()
var premios := VBoxContainer.new()
var editor := VBoxContainer.new()
var partida := VBoxContainer.new()
var dificultad: Label
var mensaje: Label
var plantilla: Button
var grabar: Button
var eliminar: Button
var biblioteca: Button
var botin: Button

func construir(mesa) -> void:
	m = mesa
	hide()
	add_theme_constant_override("separation",6)
	mensaje = m.ui.ayuda(self,"")
	mensaje.modulate = m.ORO
	add_child(partida)
	add_child(editor)
	editor.add_theme_constant_override("separation",6)
	var secciones = m.ui.columnas(editor,2)
	biblioteca = m.boton(secciones,"Biblioteca",alternar.bind(lista))
	m.expandir(biblioteca)
	botin = m.boton(secciones,"Recompensas",alternar.bind(premios))
	botin.clip_text = true
	botin.tooltip_text = "Recompensas del encuentro"
	m.expandir(botin)
	editor.add_child(lista)
	lista.hide()
	editor.add_child(premios)
	nombre.placeholder_text = "Nombre del encuentro"
	nombre.max_length = 60
	nombre.text_changed.connect(func(t): borrador.nombre = t.strip_edges())
	editor.add_child(nombre)
	dificultad = m.ui.ayuda(editor,"")
	actor.fit_to_longest_item = false
	editor.add_child(actor)
	var fila = m.fila(editor)
	ronda.min_value = 1
	ronda.max_value = 99
	ronda.prefix = "Ronda"
	m.expandir(ronda)
	fila.add_child(ronda)
	secreto.text = "Oculto"
	secreto.tooltip_text = "Solo lo verá el máster. Entrará en la iniciativa cuando pulses Revelar."
	fila.add_child(secreto)
	var acciones_editor = m.ui.columnas(editor,2)
	plantilla = m.boton(acciones_editor,"Colocar PNJ",colocar)
	plantilla.tooltip_text = "Colocar PNJ en el mapa"
	m.expandir(plantilla)
	var desplegar_btn = m.boton(acciones_editor,"Desplegar",desplegar)
	desplegar_btn.tooltip_text = "Desplegar encuentro"
	m.expandir(desplegar_btn)
	m.ui.ayuda(editor,"Pulsá el mapa para añadir PNJ. Elegí un nombre para moverlo o cambiar su ronda.")
	editor.add_child(filas)
	oro.prefix = "Oro"
	oro.max_value = 999999
	oro.value_changed.connect(func(n): borrador.oro = int(n))
	premios.add_child(oro)
	contador_botin()
	editor.add_child(HSeparator.new())
	fila = m.fila(editor)
	grabar = m.boton(fila,"Guardar plantilla",guardar)
	m.expandir(grabar)
	eliminar = m.boton(fila,"Eliminar",borrar)
	var navegacion = m.ui.columnas(self,2)
	var combate = m.boton(navegacion,"Combate",m.panel_combate.abrir)
	combate.tooltip_text = "Volver al combate"
	m.expandir(combate)
	var mesa_btn = m.boton(navegacion,"Mesa",m.cancelar)
	mesa_btn.tooltip_text = "Volver a la mesa"
	m.expandir(mesa_btn)

func contador_botin() -> void:
	objetos.fit_to_longest_item = false
	premios.add_child(objetos)
	for id in Eq.catalogo():
		objetos.add_item(Eq.nombre(id))
		objetos.set_item_metadata(objetos.item_count-1,id)
	var fila = m.fila(premios)
	cantidad.min_value = 1
	cantidad.max_value = 9999
	cantidad.prefix = "Cant."
	m.expandir(cantidad)
	fila.add_child(cantidad)
	m.boton(fila,"Añadir al botín",premiar)
	premios.hide()

func alternar(panel: Control) -> void:
	panel.visible = not panel.visible
	if panel==lista: biblioteca.text = "Biblioteca · %d %s"%[libro.size(),"▾" if lista.visible else "▸"]
	else: rotulo_botin()

func limpiar(panel: Control,desde := 0) -> void:
	while panel.get_child_count()>desde:
		var b := panel.get_child(-1)
		panel.remove_child(b)
		b.queue_free()

func cerrar() -> void:
	hide()
	preparando = false
	marcado = -1

func abrir() -> void:
	m.cancelar()
	m.biblioteca.sincronizar_historia(m.datos.historia)
	m.botin.colocar = false
	m.ui.activar(self,"encuentros")
	var ruta: String = m.biblioteca.base.path_join(m.datos.historia)
	if ruta!=dir or historia!=m.datos.historia:
		borrador.clear()
		dir = ruta
		historia = m.datos.historia
	var datos = Plan.leer(dir)
	libro = datos if datos!=null else {}
	grabar.disabled = datos==null or m.biblioteca.base==""
	actor.clear()
	indexar()
	for uid in actores:
		var id: String = actores[uid]
		if m.catalogo.actors[id].type!="NPC" or m.biblioteca.ocultos.has(id): continue
		actor.add_item(m.catalogo.actors[id].name)
		actor.set_item_metadata(actor.item_count-1,uid)
	plantilla.disabled = actor.item_count==0
	m.biblioteca.actualizar_catalogo(objetos)
	if borrador.is_empty(): nuevo()
	refrescar_libro()
	actualizar()
	if datos==null: mensaje.text = "No se pudo leer encuentros.json. Se desactivó el guardado para proteger la biblioteca."

func indexar() -> void:
	actores.clear()
	for id in m.catalogo.actors:
		var a = m.catalogo.actors[id]
		if a.get("historia","")==m.datos.historia and a.has("uid"): actores[a.uid] = id

func nuevo() -> void:
	cargar({"nombre":"","enemigos":[],"oro":0,"items":[]})

func cargar(plan: Dictionary) -> void:
	borrador = plan.duplicate(true)
	preparando = false
	marcado = -1
	lista.hide()
	premios.hide()
	nombre.text = borrador.nombre
	oro.set_value_no_signal(borrador.oro)
	ronda.value = 1
	secreto.button_pressed = false
	actualizar()

func refrescar_libro() -> void:
	limpiar(lista)
	var opciones = m.ui.columnas(lista,2)
	m.expandir(m.boton(opciones,"Nuevo",nuevo))
	for k in libro:
		var b: Button = m.boton(opciones,k,cargar.bind(libro[k]))
		m.expandir(b)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func guardar() -> void:
	if grabar.disabled: return
	if not Plan.valido(borrador):
		mensaje.text = "Escribí un nombre y colocá al menos un PNJ."
		return
	m.preguntar("Reemplazar la plantilla "+borrador.nombre,persistir.bind(false),libro.has(borrador.nombre))

func borrar() -> void:
	if libro.has(borrador.nombre):
		m.preguntar("Eliminar la plantilla "+borrador.nombre+" de la biblioteca",persistir.bind(true),true)

func persistir(quitar: bool) -> void:
	var copia := libro.duplicate()
	if quitar: copia.erase(borrador.nombre)
	else: copia[borrador.nombre] = borrador.duplicate(true)
	if not Plan.biblioteca(copia) or not Paquete.escribir_json(dir.path_join(Plan.ARCHIVO),copia):
		mensaje.text = "No se pudo guardar la biblioteca de encuentros."
		return
	libro = copia
	refrescar_libro()
	if quitar: nuevo()
	actualizar()
	mensaje.text = "Plantilla eliminada." if quitar else "Plantilla guardada en esta historia."

func colocar() -> void:
	marcado = -1
	preparando = not preparando
	actualizar()

func editar(i: int) -> void:
	marcado = i
	preparando = false
	ronda.value = borrador.enemigos[i].ronda
	actualizar()

func cambiar_visibilidad(i: int) -> void:
	var f = borrador.enemigos[i]
	f.oculto = not f.oculto
	actualizar()

func quitar(i: int) -> void:
	borrador.enemigos.remove_at(i)
	marcado = -1
	actualizar()

func entrada(e: InputEvent) -> bool:
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT: return false
	if not e.pressed or not editor.visible: return true
	if not Rect2(m.origen,m.dimensiones()).has_point(e.position): return true
	if marcado>=0:
		var f = borrador.enemigos[marcado]
		m.situar(f,e.position)
		f.ronda = int(ronda.value)
		marcado = -1
	elif preparando and actor.selected>=0:
		if borrador.enemigos.size()>=Plan.MAXIMO:
			mensaje.text = "Máximo de 60 enemigos por encuentro."
			return true
		var f := {"uid":actor.get_selected_metadata(),"ronda":int(ronda.value),"oculto":secreto.button_pressed}
		m.situar(f,e.position)
		borrador.enemigos.append(f)
	actualizar()
	return true

func dibujar(t: Control) -> void:
	if not editor.visible or borrador.is_empty(): return
	for i in borrador.enemigos.size():
		var f = borrador.enemigos[i]
		var p: Vector2 = m.centro(f)
		var r: float = clampf(m.radio(),14,40)
		var color: Color = m.ORO if i==marcado else Color("c6a0ed") if f.oculto else m.VERDE
		t.draw_circle(p,r+2,color)
		t.draw_circle(p,r,m.TINTA)
		if actores.has(f.uid):
			t.draw_texture_rect(m.iconos[actores[f.uid]],Rect2(p-Vector2.ONE*r*0.7,Vector2.ONE*r*1.4),false)
		t.draw_rect(Rect2(p+Vector2(-28,r),Vector2(56,19)),m.TINTA)
		t.draw_string(ThemeDB.fallback_font,p+Vector2(-28,r+14),"%d · R%d"%[i+1,f.ronda],HORIZONTAL_ALIGNMENT_CENTER,56,13,color)

func premiar() -> void:
	if objetos.selected<0 or borrador.items.size()>=30: return
	var k := objetos.selected
	borrador.items.append([objetos.get_item_text(k).left(60),int(cantidad.value),objetos.get_item_metadata(k)])
	actualizar()

func quitar_premio(i: int) -> void:
	borrador.items.remove_at(i)
	actualizar()

func rotulo_botin() -> void:
	var n: int = borrador.items.size()
	botin.text = "Recompensas · %d oro · %d %s %s"%[borrador.oro,n,"lote" if n==1 else "lotes","▾" if premios.visible else "▸"]

func estimar(plan: Dictionary) -> String:
	var aliados := 0
	var rivales := 0
	var n := 0
	for f in m.escena.fichas:
		if f.tipo=="PC" and f.pg>0:
			n+=1
			aliados+=int(f.pg)
	for f in plan.enemigos:
		if not actores.has(f.uid): return "Falta un PNJ en la biblioteca de esta historia."
		rivales+=int(m.catalogo.actors[actores[f.uid]].hp)
	if aliados==0: return "Sin PJ conscientes · %d PG enemigos"%rivales
	var ratio := float(rivales)/aliados
	var nivel := "Baja" if ratio<0.6 else "Media" if ratio<1.1 else "Alta" if ratio<1.6 else "Muy alta"
	return "%s · %d PJ (%d PG) frente a %d PNJ (%d PG)"%[nivel,n,aliados,plan.enemigos.size(),rivales]

func actualizar() -> void:
	m.marcas.queue_redraw()
	partida.visible = m.escena.has("encuentro")
	editor.visible = not partida.visible
	if partida.visible:
		ver_activo()
		return
	biblioteca.text = "Biblioteca · %d %s"%[libro.size(),"▾" if lista.visible else "▸"]
	eliminar.disabled = not libro.has(borrador.nombre)
	plantilla.text = "Finalizar" if preparando else "Colocar PNJ"
	mensaje.text = "Preparación privada"
	if marcado>=0: mensaje.text = "Ajustá la ronda y pulsá el mapa para mover el PNJ."
	elif preparando: mensaje.text = "Pulsá el mapa para añadir enemigos."
	elif actor.item_count==0: mensaje.text = "Agregá un PNJ en la biblioteca de esta historia."
	dificultad.text = estimar(borrador) if not borrador.enemigos.is_empty() else "Elegí un PNJ para empezar."
	dificultad.tooltip_text = "Estimación por PG actuales de los PJ y PG totales de todas las oleadas. No incluye habilidades ni defensas."
	limpiar(filas)
	for i in borrador.enemigos.size():
		var f = borrador.enemigos[i]
		var a: String = m.catalogo.actors[actores[f.uid]].name if actores.has(f.uid) else "Faltante"
		var fila = m.fila(filas)
		var b: Button = m.boton(fila,"%d · %s · R%d"%[i+1,a,f.ronda],editar.bind(i))
		m.expandir(b)
		b.clip_text = true
		b.tooltip_text = a+" · Mover o cambiar ronda"
		var estado: Button = m.boton(fila,"Oculto" if f.oculto else "Visible",cambiar_visibilidad.bind(i))
		estado.tooltip_text = "Aparecerá solo para el máster hasta pulsar Revelar." if f.oculto else "Aparecerá según la niebla y la iluminación."
		if f.oculto: estado.add_theme_color_override("font_color",Color("d7aeff"))
		m.boton(fila,"×",quitar.bind(i))
	rotulo_botin()
	limpiar(premios,3)
	var recompensas = m.ui.columnas(premios,2)
	for i in borrador.items.size():
		var a = borrador.items[i]
		var quitar_btn = m.boton(recompensas,"%s × %d  ·  Quitar"%[a[0],a[1]],quitar_premio.bind(i))
		quitar_btn.clip_text = true
		m.expandir(quitar_btn)

func ver_activo() -> void:
	limpiar(partida)
	var a = m.escena.encuentro
	mensaje.text = "En curso · "+a.plan.nombre
	m.ui.ayuda(partida,estimar(a.plan)+" · Estimación por PG de todas las oleadas")
	var r := siguiente()
	var texto := "Sin más refuerzos" if r==0 else "Adelantar oleada · Ronda %d"%(r+a.inicio-1)
	var oleadas = m.ui.columnas(partida,2)
	m.boton(oleadas,texto,enviar.bind(r)).disabled = r==0
	if m.escena.fichas.any(func(f): return f.get("oculto_dm",false)):
		m.ui.ayuda(partida,"Los PNJ ocultos no entran en la iniciativa hasta que los reveles.")
	for i in m.escena.fichas.size():
		var f = m.escena.fichas[i]
		if f.get("oculto_dm",false):
			m.boton(oleadas,"Revelar · "+m.combate.nombre(i),revelar.bind(i)).clip_text = true
	partida.add_child(HSeparator.new())
	m.ui.etiqueta(partida,"Recompensas · %d oro"%a.plan.oro,15,m.ORO)
	for item in a.plan.items: m.ui.ayuda(partida,"%s × %d"%[item[0],item[1]])
	var acciones = m.ui.columnas(partida,2)
	m.boton(acciones,"Entregado" if a.entregado else "Entregar",entregar).disabled = a.entregado
	m.boton(acciones,"Reiniciar",func(): m.preguntar("Reponer solo los enemigos y sus oleadas sin tocar a los PJ ni el botín entregado",reiniciar,true))
	m.boton(acciones,"Cerrar",func(): m.preguntar("Retirar los enemigos y cerrar el encuentro sin entregar recompensas pendientes",finalizar,true))

func disponibles(plan: Dictionary) -> bool:
	indexar()
	for f in plan.enemigos:
		if not actores.has(f.uid):
			m.aviso.text = "Falta un PNJ del encuentro en la biblioteca."
			return false
	return true

func desplegar() -> void:
	if m.escena.has("encuentro"): return
	if not Plan.valido(borrador):
		mensaje.text = "Escribí un nombre y colocá al menos un PNJ."
		return
	if not disponibles(borrador): return
	if not borrador.enemigos.any(func(f): return f.ronda==1):
		mensaje.text = "Colocá al menos un enemigo en la primera ronda."
		return
	preparando = false
	marcado = -1
	m.escena.encuentro = {"plan":borrador.duplicate(true),"entregado":false,"hasta":0,"inicio":maxi(1,m.combate.datos.ronda)}
	enviar(1)

func siguiente() -> int:
	var a = m.escena.encuentro
	var proxima := 100
	for f in a.plan.enemigos:
		if f.ronda>a.hasta: proxima = mini(proxima,int(f.ronda))
	return 0 if proxima==100 else proxima

func avanzar() -> void:
	if not m.escena.has("encuentro"): return
	var a = m.escena.encuentro
	var r := siguiente()
	if r>0 and m.combate.datos.ronda>=r+a.inicio-1: enviar(r)

func enviar(r: int) -> void:
	var a = m.escena.encuentro
	if r<=a.hasta or r!=siguiente() or not disponibles(a.plan): return
	var turno: int = m.combate.activo()
	m.combate.ultimo.clear()
	var n := 0
	for i in a.plan.enemigos.size():
		var e = a.plan.enemigos[i]
		if e.ronda!=r: continue
		var f: Dictionary = m.biblioteca.instanciar(actores[e.uid])
		f.tipo = "NPC"
		f.enemigo = i
		f.oculto_dm = e.oculto
		f.x = e.x
		f.y = e.y
		m.combate.preparar(f)
		m.escena.fichas.append(f)
		if turno>=0 and not f.oculto_dm: m.combate.agregar(m.escena.fichas.size()-1)
		n+=1
	if turno>=0: m.combate.ordenar(turno)
	a.hasta = r
	m.aviso.text = "%s · %d PNJ %s"%[a.plan.nombre,n,"desplegado" if n==1 else "desplegados"]
	m.marcar()
	if visible: actualizar()

func revelar(i: int) -> void:
	var f = m.escena.fichas[i]
	if not f.get("oculto_dm",false): return
	f.oculto_dm = false
	m.combate.ultimo.clear()
	var turno: int = m.combate.activo()
	if turno>=0:
		m.combate.agregar(i)
		m.combate.ordenar(turno)
	m.marcar()
	actualizar()

func entregar() -> void:
	var a = m.escena.encuentro
	if a.entregado: return
	var reserva = m.escena.get("reserva",{"oro":0,"items":[]})
	if reserva.oro+a.plan.oro>999999 or reserva.items.size()+a.plan.items.size()>200:
		m.aviso.text = "No hay espacio en la reserva para toda la recompensa."
		return
	m.combate.ultimo.clear()
	m.escena.reserva = reserva
	reserva.oro+=int(a.plan.oro)
	reserva.items.append_array(a.plan.items.duplicate(true))
	a.entregado = true
	m.marcar()
	actualizar()

func retirar() -> void:
	var quedan := []
	for i in m.escena.fichas.size():
		if not m.escena.fichas[i].has("enemigo"): quedan.append(i)
	m.viajes.conservar(m.escena,quedan)
	m.elegido = -1
	m.panel_combate.atacante = -1
	m.combate.ultimo.clear()

func reiniciar() -> void:
	var a = m.escena.encuentro
	if not disponibles(a.plan): return
	retirar()
	a.hasta = 0
	a.inicio = maxi(1,m.combate.datos.ronda)
	enviar(1)

func finalizar() -> void:
	retirar()
	m.escena.erase("encuentro")
	m.marcar()
	actualizar()
