extends VBoxContainer

const Eq = preload("res://equipo.gd")
var objeto := ""

const Libro = preload("res://conjuros.gd")
const R = preload("res://recursos.gd")
var nivel := OptionButton.new()
var tipo_dano := preload("res://botones_opcion.gd").new()
var m
var emisor := OptionButton.new()
var poder := preload("res://botones_opcion.gd").new()
var forma := preload("res://botones_opcion.gd").new()
var regla := preload("res://botones_opcion.gd").new()
var tam := SpinBox.new()
var valor := SpinBox.new()
var dados := LineEdit.new()
var descripcion := Label.new()
var afectados := ItemList.new()
var lanzar_btn: Button
var deshacer_btn: Button
var volumen := HSlider.new()
var suave := CheckBox.new()
var registro := RichTextLabel.new()
var punto := Vector2.ZERO
var inicio := Vector2.ZERO
var poligono := PackedVector2Array()
var candidatos := []
var incluidos := []
var listo := false
var arrastrando := false
var fx := preload("res://efecto_magico.gd").new()

func construir(mesa) -> void:
	m = mesa
	hide()
	add_theme_constant_override("separation",2)
	size_flags_vertical = SIZE_EXPAND_FILL
	fx.mesa = m
	add_child(fx)
	emisor.fit_to_longest_item = false
	add_child(emisor)
	if FileAccess.file_exists(ARCHIVO): preferencias.load(ARCHIVO)
	add_child(favoritos)
	favoritos.item_selected.connect(func(i): poder.elegir(indices[i]))
	var cabecera = m.fila(self)
	var libro := VBoxContainer.new()
	m.expandir(libro)
	cabecera.add_child(libro)
	poder.plegable(libro,"Magia")
	poder.resumen.clip_text = true
	estrella = m.boton(cabecera,"☆",alternar_favorito)
	estrella.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	estrella.tooltip_text = "Agregar o quitar el conjuro de favoritos"
	emisor.item_selected.connect(func(_i): repertorio(); limpiar(); espacios())
	for a in Libro.LIBRO: poder.add_item(a[0])
	poder.item_selected.connect(configurar)
	var h = m.fila(self)
	m.expandir(nivel)
	h.add_child(nivel)
	nivel.item_selected.connect(func(_i): actualizar_dados())
	tipo_dano.columns = 3
	tipo_dano.opciones(R.TIPOS)
	tipo_dano.plegable(self,"Daño")
	var plantilla := VBoxContainer.new()
	add_child(plantilla)
	forma.columns = 3
	forma.opciones(Libro.FORMAS)
	plantilla.add_child(forma)
	forma.item_selected.connect(func(_i): limpiar())
	tam.prefix = "Pies"
	tam.min_value = 1
	tam.max_value = 300
	tam.custom_minimum_size.x = 122
	plantilla.add_child(tam)
	tam.value_changed.connect(func(_v): limpiar())
	var resolucion := VBoxContainer.new()
	add_child(resolucion)
	regla.opciones(Libro.REGLAS)
	regla.plegable(resolucion,"Regla")
	regla.item_selected.connect(func(_i): ajustar_regla())
	valor.custom_minimum_size.x = 122
	resolucion.add_child(valor)
	h = m.fila(self)
	var etiqueta := Label.new()
	etiqueta.text = "Dados"
	h.add_child(etiqueta)
	dados.max_length = 16
	m.expandir(dados)
	h.add_child(dados)
	descripcion.modulate = m.ORO
	descripcion.clip_text = true
	add_child(descripcion)
	afectados.custom_minimum_size.y = 83
	afectados.add_theme_constant_override("v_separation",1)
	afectados.item_clicked.connect(func(i,_pos,btn):
		if btn==MOUSE_BUTTON_LEFT: alternar.call_deferred(i))
	add_child(afectados)
	h = m.fila(self)
	lanzar_btn = m.boton(h,"Lanzar",lanzar)
	m.expandir(lanzar_btn)
	deshacer_btn = m.boton(h,"Deshacer",deshacer)
	registro.size_flags_vertical = SIZE_EXPAND_FILL
	registro.custom_minimum_size.y = 65
	registro.add_theme_font_size_override("normal_font_size",14)
	add_child(registro)
	h = m.fila(self)
	var audio := Label.new()
	audio.text = "Sonido"
	h.add_child(audio)
	volumen.value = 55
	volumen.tooltip_text = "Volumen de magia · 0 para silenciar"
	m.expandir(volumen)
	h.add_child(volumen)
	volumen.value_changed.connect(func(v):
		if v==0: fx.sonido.stop()
		else: fx.sonido.volume_db = linear_to_db(v/100.0))
	suave.text = "FX suaves"
	h.add_child(suave)
	h = m.fila(self)
	m.expandir(m.boton(h,"Combate",m.panel_combate.abrir))
	m.expandir(m.boton(h,"Volver",m.cancelar))

var propias := {}
var favoritos := preload("res://botones_opcion.gd").new()
var indices := []
var estrella: Button
var preferencias := ConfigFile.new()
const ARCHIVO := "user://favoritos_magia.cfg"

func ficha_poder(i: int) -> Array:
	if not propias.has(i): return Libro.LIBRO[i]
	var d = propias[i]
	return [d.nombre,d.forma,d.tam,d.alcance,d.dados,d.regla,d.fx]

func coste() -> int:
	return propias[poder.selected].nivel if propias.has(poder.selected) else R.NIVELES[poder.selected]

func abrir(uso := "") -> void:
	if visible:
		m.cancelar()
		return
	m.cancelar()
	if poder.selected>=Libro.LIBRO.size(): poder.select(9)
	while poder.item_count>Libro.LIBRO.size(): poder.remove_item(poder.item_count-1)
	propias.clear()
	var reglas = m.biblioteca.reglas()
	if uso.begins_with("obj_") and not reglas.has(uso):
		m.aviso.text = "El objeto falta en el catálogo de esta historia."
		return
	for id in reglas:
		if id.begins_with("con_") or id==uso:
			propias[poder.item_count] = reglas[id]
			poder.add_item("◆ "+reglas[id].nombre)
			poder.get_child(-1).set_meta("clave",id)
			if id==uso: poder.select(poder.item_count-1)
	objeto = uso
	poder.hide()
	poder.actualizar_resumen()
	estrella.get_parent().visible = objeto==""
	for c in [m.lista,m.filtro,m.detalle,m.acciones,m.ajustes]: c.hide()
	show()
	emisor.clear()
	for i in m.escena.fichas.size():
		emisor.add_item("Lanza · "+m.combate.nombre(i))
	var actual: int = m.combate.activo()
	emisor.disabled = actual>=0 or emisor.item_count==0
	if emisor.item_count>0: emisor.select(actual if actual>=0 else maxi(0,m.elegido))
	repertorio()
	if objeto!="":
		emisor.disabled = true
		var indice: int = poder.selected if objeto.begins_with("obj_") else Eq.USOS[objeto][1]
		poder.set_item_disabled(indice,false)
		poder.select(indice)
	configurar(poder.selected)
	if objeto!="":
		m.aviso.text = (propias[poder.selected].nombre if propias.has(poder.selected) else Eq.nombre(objeto))+" · Elegí el objetivo en el mapa y confirmá el uso"
		if objeto.begins_with("pocion"):
			punto = inicio
			candidatos.append(emisor.selected)
			incluidos.append(emisor.selected)
			listo = true
			refrescar()
			m.aviso.text = "Beber o elegir otra ficha a 5 pies · Confirmá con Usar"
	m.tablero.mouse_default_cursor_shape = CURSOR_CROSS
	actualizar_registro()

func repertorio() -> void:
	var hoja = m.escena.fichas[emisor.selected].get("hoja",{}) if emisor.selected>=0 else {}
	for i in poder.item_count:
		poder.set_item_disabled(i,not propias.has(i) and i!=9 and hoja.has("hechizos") and not Libro.LIBRO[i][0] in hoja.hechizos)
	actualizar_favoritos()
	if poder.is_item_disabled(poder.selected):
		poder.select(9)
		configurar(9)

func clave_favorito(i: int) -> String:
	return poder.get_child(i).get_meta("clave",poder.get_item_text(i))

func alternar_favorito() -> void:
	var clave := clave_favorito(poder.selected)
	preferencias.set_value("magia",clave,not preferencias.get_value("magia",clave,false))
	if preferencias.save(ARCHIVO)!=OK: m.aviso.text = "No se pudieron guardar los favoritos."
	actualizar_favoritos()

func actualizar_favoritos() -> void:
	indices.clear()
	var nombres := []
	if objeto=="":
		for i in poder.item_count:
			if preferencias.get_value("magia",clave_favorito(i),false) and not poder.is_item_disabled(i):
				indices.append(i)
				nombres.append(poder.get_item_text(i))
	favoritos.opciones(nombres)
	favoritos.select(indices.find(poder.selected))
	estrella.text = "★" if poder.selected in indices else "☆"

func configurar(i: int) -> void:
	actualizar_favoritos()
	var a = ficha_poder(i)
	forma.select(a[1])
	tam.set_value_no_signal(maxi(1,a[2]))
	dados.text = a[4]
	regla.select(a[5])
	tipo_dano.select(propias[i].tipo if propias.has(i) else R.ELEMENTOS[i])
	for campo in [forma.get_parent(),regla.get_parent(),dados.get_parent()]:
		campo.visible = i<10 and objeto==""
	ajustar_regla()
	if propias.has(i): valor.value = propias[i].valor
	limpiar()
	espacios()

func espacios() -> void:
	if m.aviso.text.begins_with("Sin espacios"):
		m.aviso.text = "Apuntá en el mapa · Revisá las fichas antes de lanzar"
	nivel.clear()
	var minimo: int = coste()
	var en_combate: bool = m.combate.activo()>=0
	if objeto!="":
		nivel.add_item((propias[poder.selected].nombre if propias.has(poder.selected) else Eq.nombre(objeto)),minimo)
	elif en_combate and minimo>0 and emisor.selected>=0:
		var r = m.escena.fichas[emisor.selected].recursos
		for j in range(minimo-1,9):
			if r.actual[j]>0: nivel.add_item("N%d · %d/%d espacios"%[j+1,r.actual[j],r.maximos[j]],j+1)
		if nivel.item_count==0: nivel.add_item("Sin espacios",0)
	else:
		nivel.add_item("Fuera de combate" if minimo>0 else "Sin coste",0)
	nivel.select(0)
	nivel.disabled = nivel.item_count<=1
	actualizar_dados()

func actualizar_dados() -> void:
	dados.text = propias[poder.selected].dados if propias.has(poder.selected) else R.formula_nivel(poder.selected,nivel.get_selected_id(),ficha_poder(poder.selected)[4])
	refrescar()

func ajustar_regla() -> void:
	var ataque := regla.selected==1
	valor.editable = regla.selected in [1,2,3,4]
	valor.prefix = "Bono" if ataque else "CD"
	valor.min_value = -20 if ataque else 1
	valor.max_value = 40
	valor.value = 5 if ataque else 13
	valor.visible = valor.editable
	tipo_dano.hide()
	tipo_dano.actualizar_resumen()
	tipo_dano.resumen.visible = objeto=="" and poder.selected<10 and regla.selected!=5

func limpiar() -> void:
	limpiar_seleccion()
	tam.editable = forma.selected!=0
	var notas := ["Clic en una ficha","Radio","Largo del cono","Largo · ancho 5 pies","Lado"]
	var alcance: int = ficha_poder(poder.selected)[3]
	descripcion.text = notas[forma.selected] + (" · Alcance %d pies"%alcance if alcance>0 else " · Desde el lanzador")
	if propias.has(poder.selected):
		var d = propias[poder.selected]
		descripcion.text = "%s · %s · %d pies"%[d.dados,"Curación" if d.regla==5 else R.TIPOS[d.tipo],d.tam if d.forma in [2,3] else alcance]
		if d.concentracion: descripcion.text += "\n%s · %d rondas"%[preload("res://reglas.gd").BENEFICIOS[d.concentracion],d.rondas]
	elif poder.selected>=10: descripcion.text = "Concentración · 10 rondas · 30 pies"
	m.aviso.text = "Colocá fichas en la mesa" if emisor.item_count==0 else "Apuntá en el mapa · Clic en la lista para excluir o incluir"
	if emisor.item_count>0:
		inicio = m.posicion(m.escena.fichas[emisor.selected])
		if poder.selected==10: m.aviso.text = "Bendición · Seleccioná hasta 3 fichas, más una por nivel adicional"

func limpiar_seleccion() -> void:
	listo = false
	arrastrando = false
	candidatos.clear()
	incluidos.clear()
	poligono.clear()
	refrescar()
	m.marcas.queue_redraw()

func pies(n: float) -> float:
	return n*m.config.paso*(0.3 if m.config.unidad=="m" else 1.0)/m.config.escala

func entrada(e: InputEvent) -> bool:
	if emisor.item_count==0: return e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed:
			arrastrando = poder.selected!=10
			apuntar(e.position)
		elif arrastrando:
			apuntar(e.position)
			arrastrando = false
		return true
	if e is InputEventMouseMotion and arrastrando and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		apuntar(e.position)
		return true
	return false

func apuntar(pos: Vector2) -> void:
	if poder.selected==10:
		for j in m.escena.fichas.size():
			if m.centro(m.escena.fichas[j]).distance_to(pos)>m.radio(): continue
			punto = m.posicion(m.escena.fichas[j])
			if inicio.distance_to(punto)>pies(30)+0.01:
				m.aviso.text = "Fuera de alcance"
				return
			if j in candidatos:
				alternar(candidatos.find(j))
				return
			candidatos.append(j)
			incluidos.append(j)
			listo = true
			refrescar()
			return
		return
	candidatos.clear()
	incluidos.clear()
	poligono.clear()
	listo = false
	punto = (pos-m.origen)/m.factor()
	var tipo := forma.selected
	if not Rect2(Vector2.ZERO,m.mapa.get_size()).has_point(punto):
		refrescar()
		return
	if tipo==0:
		for j in range(m.escena.fichas.size()-1,-1,-1):
			if m.centro(m.escena.fichas[j]).distance_to(pos)<=m.radio():
				punto = m.posicion(m.escena.fichas[j])
				candidatos.append(j)
				break
	else:
		poligono = Libro.poligono(tipo,inicio,punto,pies(tam.value),pies(5))
		if not poligono.is_empty():
			for j in m.escena.fichas.size():
				if tipo in [2,3] and j==emisor.selected: continue
				var p: Vector2 = m.posicion(m.escena.fichas[j])
				var dentro := p.distance_to(punto)<=pies(tam.value)+0.001 if tipo==1 else Geometry2D.is_point_in_polygon(p,poligono)
				if dentro: candidatos.append(j)
	var alcance: float = pies(ficha_poder(poder.selected)[3])
	var fuera := tipo not in [2,3] and inicio.distance_to(punto)>alcance+0.01
	listo = not fuera and not candidatos.is_empty()
	incluidos = candidatos.duplicate()
	m.aviso.text = "Fuera de alcance" if fuera else "Clic en la lista para excluir o incluir fichas" if listo else "Sin objetivos · apuntá de nuevo"
	refrescar()

func alternar(i: int) -> void:
	if i>=candidatos.size(): return
	var j = candidatos[i]
	if j in incluidos: incluidos.erase(j)
	else: incluidos.append(j)
	refrescar()

func refrescar() -> void:
	afectados.clear()
	for j in candidatos:
		var texto := "✓  " if j in incluidos else "—  "
		var idx := afectados.add_item(texto+m.combate.nombre(j)+" · %d PG"%m.escena.fichas[j].pg)
		if j not in incluidos: afectados.set_item_custom_fg_color(idx,Color.GRAY)
	lanzar_btn.text = "Lanzar (%d)"%incluidos.size()
	lanzar_btn.disabled = not listo or incluidos.is_empty()
	if objeto!="":
		var f = m.escena.fichas[emisor.selected]
		var pos := Eq.buscar(f,objeto)
		lanzar_btn.text = "Usar · quedan %d"%int(f.hoja.items[pos][1]) if pos>=0 else "Agotado"
		if objeto in Eq.T.CARGAS and pos>=0:
			var disponibles := Eq.T.cargas(f,objeto)
			lanzar_btn.text = "Usar · %d cargas"%disponibles
			if disponibles==0: lanzar_btn.disabled = true
		if pos<0: lanzar_btn.disabled = true
	elif m.combate.activo()>=0 and coste()>0 and nivel.get_selected_id()<=0:
		lanzar_btn.disabled = true
		m.aviso.text = "Sin espacios suficientes · revisá Recursos"
	m.marcas.queue_redraw()

func actualizar_registro() -> void:
	registro.text = "\n\n".join(m.combate.datos.registro)
	registro.scroll_to_line(0)
	deshacer_btn.disabled = m.combate.ultimo.is_empty()

func lanzar() -> void:
	if lanzar_btn.disabled: return
	valor.apply()
	var a = ficha_poder(poder.selected)
	var compartir: bool = m.permisos.en_tablero() and m.visible_en_visor(m.escena.fichas[emisor.selected])
	for j in incluidos:
		if not m.visible_en_visor(m.escena.fichas[j]): compartir = false
	var error := Libro.lanzar(m.combate,emisor.selected,incluidos,poder.selected,nivel.get_selected_id(),dados.text,regla.selected,int(valor.value),tipo_dano.selected,objeto,propias.get(poder.selected,{}))
	if not error.is_empty():
		m.aviso.text = error
		return
	var destinos := PackedVector2Array()
	for j in incluidos: destinos.append(m.posicion(m.escena.fichas[j]))
	var destino := punto
	var r: float = m.config.paso*0.85
	if forma.selected==1: r = pies(tam.value)
	elif forma.selected==4: r = pies(tam.value)/2
	elif forma.selected in [2,3]:
		destino = inicio+inicio.direction_to(punto)*minf(pies(tam.value),inicio.distance_to(punto))
		if forma.selected==2: r = pies(tam.value)*0.5
	fx.plantilla = forma.selected
	fx.contorno = poligono.duplicate()
	fx.sonido.stop()
	fx.sonido.bus = m.red.audio.privado if m.red.audio.captura!=null and not compartir else m.mezcla.canales.efectos.bus
	fx.lanzar(inicio,destino,r,2 if regla.selected==5 and not propias.has(poder.selected) else a[6],destinos,volumen.value,suave.button_pressed)
	m.aviso.text = "%s · %d objetivo(s)"%[a[0],incluidos.size()]
	if objeto!="": m.aviso.text = m.combate.datos.registro[0]
	var objetivos := incluidos.duplicate()
	limpiar_seleccion()
	espacios()
	actualizar_registro()
	m.marcar()
	if not objeto.begins_with("pocion"): m.proyeccion.encuadrar_accion(emisor.selected,objetivos)

func deshacer() -> void:
	m.proyeccion.cancelar_accion()
	m.combate.deshacer()
	espacios()
	fx.detener()
	actualizar_registro()
	refrescar()
	m.marcar()

func dibujar(t: Control) -> void:
	if not visible or emisor.item_count==0: return
	var a: Vector2 = m.origen+inicio*m.factor()
	t.draw_arc(a,m.radio()+7,0,TAU,60,m.VERDE,3,true)
	var color: Color = Libro.TONOS[ficha_poder(poder.selected)[6]] if listo else Color("ff7060")
	if not poligono.is_empty():
		var vertices := PackedVector2Array()
		for p in poligono: vertices.append(m.origen+p*m.factor())
		t.draw_colored_polygon(vertices,Color(color,0.25))
		vertices.append(vertices[0])
		t.draw_polyline(vertices,color,2,true)
	for j in incluidos:
		t.draw_arc(m.centro(m.escena.fichas[j]),m.radio()+5,0,TAU,48,color,3,true)
