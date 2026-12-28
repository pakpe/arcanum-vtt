extends VBoxContainer

const TIPOS := ["Puerta","Escalera","Portal"]
const E = preload("res://estados.gd")
var m
var indices := []
var copia := []
var resumen := Label.new()
var destinos := OptionButton.new()
var tipo := preload("res://botones_opcion.gd").new()
var rutas := VBoxContainer.new()
var ir: Button
var crear: Button
var pegar_btn: Button
var accion := ""
var extremo := {}
var inicio := Vector2.ZERO
var fin := Vector2.ZERO
var posiciones := []
var historial := []
var futuros := []
var deshacer: Button
var rehacer: Button
var editor_lugares := VBoxContainer.new()
var lugares_lista := OptionButton.new()
var lugar_destino := OptionButton.new()
var lugar_numero := SpinBox.new()
var lugar_nombre := LineEdit.new()
var lugar_espera := {}

static func punto(v: Variant) -> bool:
	if not v is Array or v.size()!=2: return false
	for n in v:
		if not (n is float or n is int) or not is_finite(n) or n<0 or n>1: return false
	return true

static func valida(e: Dictionary,id: String,mapas: Dictionary) -> bool:
	if e.has("regreso") and not punto(e.regreso): return false
	if e.has("lugares"):
		if not e.lugares is Array or e.lugares.size()>100: return false
		for l in e.lugares:
			if not l is Dictionary or not l.get("nombre") is String or l.nombre.strip_edges()=="" or l.nombre.length()>80 or "\n" in l.nombre or "\r" in l.nombre: return false
			if not l.get("numero") is int and not l.get("numero") is float: return false
			if not is_finite(l.numero) or l.numero!=int(l.numero) or l.numero<1 or l.numero>999: return false
			if not punto(l.get("p")) or not punto(l.get("llegada")): return false
			if not l.get("destino") is String or (l.destino!="" and (l.destino==id or not mapas.has(l.destino))): return false
	var pasos = e.get("pasos",[])
	if not pasos is Array or pasos.size()>100: return false
	for p in pasos:
		if not p is Dictionary or p.get("tipo") not in TIPOS: return false
		if not p.get("destino") is String or p.destino==id or not mapas.has(p.destino): return false
		if not punto(p.get("a")) or not punto(p.get("b")): return false
		if p.has("bloqueada") and not p.bloqueada is bool: return false
	return true

func construir(mesa) -> void:
	m = mesa
	hide()
	add_theme_constant_override("separation",6)
	resumen.modulate = m.ORO
	add_child(resumen)
	var grupos := GridContainer.new()
	grupos.columns = 2
	add_child(grupos)
	for par in [["Todos los PJ","PC"],["Todos los PNJ","NPC"],["Todas las fichas","*"],["Limpiar selección",""]]:
		m.expandir(m.boton(grupos,par[0],seleccionar.bind(par[1])))
	m.ui.ayuda(self,"Arrastrá un marco o usá Ctrl + clic. Arrastrá una ficha seleccionada para mover el grupo.")
	var fila = m.ui.columnas(self,3)
	m.expandir(m.boton(fila,"Copiar",copiar))
	pegar_btn = m.boton(fila,"Pegar",pegar)
	m.expandir(pegar_btn)
	m.expandir(m.boton(fila,"Duplicar",duplicar))
	fila = m.fila(self)
	deshacer = m.boton(fila,"Deshacer",revertir.bind(false))
	rehacer = m.boton(fila,"Rehacer",revertir.bind(true))
	for b in [deshacer,rehacer]:
		m.expandir(b)
		b.tooltip_text = "Movimientos y copias del grupo en este mapa"
	add_child(HSeparator.new())
	m.ui.etiqueta(editor_lugares,"LUGARES DEL MAPA PRINCIPAL",14,m.ORO)
	add_child(editor_lugares)
	lugares_lista.fit_to_longest_item = false
	editor_lugares.add_child(lugares_lista)
	lugares_lista.item_selected.connect(cargar_lugar)
	var elegir_fila = m.fila(editor_lugares)
	m.expandir(m.boton(elegir_fila,"Elegir en mapa",elegir_lugar_en_mapa))
	lugar_nombre.placeholder_text = "Etiqueta del lugar"
	lugar_nombre.max_length = 80
	editor_lugares.add_child(lugar_nombre)
	var datos_lugar = m.fila(editor_lugares)
	m.ui.etiqueta(datos_lugar,"Número",14)
	lugar_numero.min_value = 1
	lugar_numero.max_value = 999
	lugar_numero.step = 1
	datos_lugar.add_child(lugar_numero)
	lugar_destino.fit_to_longest_item = false
	datos_lugar.add_child(lugar_destino)
	m.expandir(lugar_destino)
	var botones_lugar = m.ui.columnas(editor_lugares,2)
	m.expandir(m.boton(botones_lugar,"Ubicar en mapa",ubicar_lugar))
	m.expandir(m.boton(botones_lugar,"Guardar cambios",guardar_lugar))
	m.expandir(m.boton(botones_lugar,"Quitar lugar",quitar_lugar))
	m.ui.ayuda(editor_lugares,"Elegí Nuevo o un lugar existente, completá los datos y ubicalo en el mapa. Las imágenes se importan en Biblioteca → Mapas.")
	add_child(HSeparator.new())
	m.ui.etiqueta(self,"Destino del grupo",15,m.ORO)
	destinos.fit_to_longest_item = false
	add_child(destinos)
	m.ui.etiqueta(self,"Conexiones de ida y vuelta",15,m.ORO)
	tipo.columns = 3
	tipo.opciones(TIPOS)
	add_child(tipo)
	var viaje_botones = m.ui.columnas(self,3)
	ir = m.boton(viaje_botones,"Trasladar",directo)
	ir.tooltip_text = "Trasladar la selección al mapa elegido"
	m.expandir(ir)
	crear = m.boton(viaje_botones,"Conectar",preparar)
	crear.tooltip_text = "Colocar una conexión entre mapas"
	m.expandir(crear)
	var volver = m.boton(viaje_botones,"Volver",m.cancelar)
	volver.tooltip_text = "Volver a la mesa"
	m.expandir(volver)
	m.ui.ayuda(self,"Elegí el destino y marcá la salida en el mapa. En el otro mapa, usá Mover para ajustar la llegada.")
	add_child(rutas)

func cerrar() -> void:
	hide()
	accion = ""
	lugar_espera = {}
	indices.clear()
	historial.clear()
	futuros.clear()
	extremo = {}

func abrir() -> void:
	m.cancelar()
	m.biblioteca.sincronizar_historia(m.datos.historia)
	m.botin.colocar = false
	m.ui.activar(self,"grupo")
	destinos.clear()
	for id in m.catalogo.maps:
		if id==m.datos.mapa or not disponible(id): continue
		destinos.add_item(m.catalogo.maps[id].name)
		destinos.set_item_metadata(destinos.item_count-1,id)
	if m.elegido>=0: indices.append(m.elegido)
	editor_lugares.visible = m.datos.mapa==preload("res://pueblo_lugares.gd").MAPA and m.datos.historia==m.biblioteca.INICIAL
	if editor_lugares.visible: refrescar_lugares()
	refrescar_rutas()
	actualizar()

func disponible(id: String) -> bool:
	return m.catalogo.maps.has(id) and m.biblioteca.pertenece("maps",id) and not m.biblioteca.ocultos.has(id)

func refrescar_lugares(seleccion := 0) -> void:
	lugares_lista.clear()
	lugares_lista.add_item("+ Nuevo lugar")
	var sitios: Array = preload("res://pueblo_lugares.gd").lista(m)
	for sitio in sitios: lugares_lista.add_item("%s · %s" % [sitio.numero,sitio.nombre])
	lugar_destino.clear()
	lugar_destino.add_item("Sin mapa vinculado")
	lugar_destino.set_item_metadata(0,"")
	for id in m.biblioteca.ordenados("maps"):
		if id==m.datos.mapa or not disponible(id): continue
		lugar_destino.add_item(m.catalogo.maps[id].name)
		lugar_destino.set_item_metadata(lugar_destino.item_count-1,id)
	lugares_lista.select(clampi(seleccion,0,lugares_lista.item_count-1))
	cargar_lugar(lugares_lista.selected)

func cargar_lugar(indice: int) -> void:
	var sitios: Array = preload("res://pueblo_lugares.gd").lista(m)
	if indice<=0 or indice>sitios.size():
		lugar_nombre.clear()
		var maximo := 0
		for sitio in sitios: maximo = maxi(maximo,int(sitio.numero))
		lugar_numero.value = mini(999,maximo+1)
		lugar_destino.select(0)
		return
	var sitio: Dictionary = sitios[indice-1]
	lugar_nombre.text = sitio.nombre
	lugar_numero.value = sitio.numero
	var seleccionado := 0
	for i in lugar_destino.item_count:
		if lugar_destino.get_item_metadata(i)==sitio.destino: seleccionado = i; break
	if seleccionado==0 and sitio.destino!="" and m.catalogo.maps.has(sitio.destino):
		lugar_destino.add_item(m.catalogo.maps[sitio.destino].name+" (archivado)")
		seleccionado = lugar_destino.item_count-1
		lugar_destino.set_item_metadata(seleccionado,sitio.destino)
	lugar_destino.select(seleccionado)

func datos_lugar() -> Dictionary:
	var nombre := lugar_nombre.text.strip_edges()
	if nombre=="" or "\n" in nombre or "\r" in nombre:
		m.aviso.text = "Escribí una etiqueta para el lugar."
		return {}
	var numero := int(lugar_numero.value)
	var sitios: Array = preload("res://pueblo_lugares.gd").lista(m)
	var indice := lugares_lista.selected-1
	for i in sitios.size():
		if i!=indice and int(sitios[i].numero)==numero:
			m.aviso.text = "Ese número ya corresponde a otro lugar."
			return {}
	if indice<0 and sitios.size()>=100:
		m.aviso.text = "Máximo de 100 lugares por mapa."
		return {}
	var destino: String = lugar_destino.get_selected_metadata() if lugar_destino.selected>=0 else ""
	if destino!="" and not m.catalogo.maps.has(destino): return {}
	return {"numero":numero,"nombre":nombre,"destino":destino}

func elegir_lugar_en_mapa() -> void:
	accion = "lugar_elegir"
	m.aviso.text = "Hacé clic en un marcador para editarlo."

func ubicar_lugar() -> void:
	lugar_espera = datos_lugar()
	if lugar_espera.is_empty(): return
	accion = "lugar_pos"
	m.aviso.text = "Hacé clic en el mapa principal para colocar el lugar."

func guardar_lugar() -> void:
	var indice := lugares_lista.selected-1
	if indice<0:
		m.aviso.text = "Para un lugar nuevo, elegí Ubicar en mapa."
		return
	var datos := datos_lugar()
	if datos.is_empty(): return
	var sitios: Array = preload("res://pueblo_lugares.gd").editable(m)
	if indice>=sitios.size(): return
	sitios[indice].merge(datos,true)
	refrescar_lugares(indice+1)
	refrescar_rutas()
	m.marcar()
	m.aviso.text = "Lugar actualizado. Guardá la partida para conservarlo."

func guardar_lugar_en(uv: Vector2) -> void:
	if lugar_espera.is_empty() or m.datos.mapa!=preload("res://pueblo_lugares.gd").MAPA: return
	var indice := lugares_lista.selected-1
	var sitios: Array = preload("res://pueblo_lugares.gd").editable(m)
	if indice>=0 and indice<sitios.size():
		sitios[indice].merge(lugar_espera,true)
		sitios[indice].p = [uv.x,uv.y]
	else:
		var nuevo := lugar_espera.duplicate()
		nuevo.p = [uv.x,uv.y]
		nuevo.llegada = [0.5,0.85]
		sitios.append(nuevo)
		indice = sitios.size()-1
	lugar_espera = {}
	accion = ""
	refrescar_lugares(indice+1)
	refrescar_rutas()
	m.marcar()
	m.aviso.text = "Lugar ubicado. Guardá la partida para conservarlo."

func quitar_lugar() -> void:
	var indice := lugares_lista.selected-1
	var sitios: Array = preload("res://pueblo_lugares.gd").lista(m)
	if indice<0 or indice>=sitios.size(): return
	var nombre: String = sitios[indice].nombre
	m.preguntar("Quitar el marcador «%s» de esta partida?" % nombre,func():
		if m.datos.mapa!=preload("res://pueblo_lugares.gd").MAPA: return
		var editables: Array = preload("res://pueblo_lugares.gd").editable(m)
		if indice>=editables.size() or editables[indice].nombre!=nombre: return
		editables.remove_at(indice)
		refrescar_lugares()
		refrescar_rutas()
		m.marcar(),true)

func seleccionar(clase: String) -> void:
	indices.clear()
	for i in m.escena.fichas.size():
		if clase=="*" or m.escena.fichas[i].tipo==clase: indices.append(i)
	actualizar()

func actualizar() -> void:
	accion = ""
	m.elegido = -1 if indices.is_empty() else indices.back()
	resumen.text = "Selección · %d de %d fichas"%[indices.size(),m.escena.fichas.size()]
	ir.disabled = indices.is_empty() or destinos.selected<0
	crear.disabled = destinos.selected<0
	pegar_btn.disabled = copia.is_empty()
	deshacer.disabled = historial.is_empty()
	rehacer.disabled = futuros.is_empty()
	m.actualizar()

func tecla(e: InputEventKey) -> bool:
	if e.keycode==KEY_DELETE: return true
	var atajos := ["copiar","pegar","duplicar","deshacer","rehacer"]
	var seleccionado := ""
	for id in atajos:
		if m.atajos.coincide(id,e): seleccionado = id; break
	if seleccionado=="": return false
	if accion in ["arrastre","marco"]:
		m.aviso.text = "Terminá el arrastre antes de editar el grupo."
		return true
	match seleccionado:
		"copiar": copiar()
		"pegar": pegar()
		"duplicar": duplicar()
		"deshacer": revertir(false)
		"rehacer": revertir(true)
	return true

func entrada(e: InputEvent) -> bool:
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed and accion=="":
		var sobre_ficha := false
		for f in m.escena.fichas:
			if m.centro(f).distance_to(e.position)<=m.radio(): sobre_ficha = true; break
		if (not sobre_ficha or e.double_click) and preload("res://pueblo_lugares.gd").activar(m,e.position,true): return true
	if e is InputEventMouseMotion:
		if not e.button_mask & MOUSE_BUTTON_MASK_LEFT: return false
		fin = e.position
		if accion=="marco": m.marcas.queue_redraw()
		if accion=="arrastre": mover(fin-inicio)
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT: return false
	if not e.pressed:
		if accion=="marco":
			var rect := Rect2(inicio,e.position-inicio).abs()
			for i in m.escena.fichas.size():
				if rect.has_point(m.centro(m.escena.fichas[i])) and i not in indices: indices.append(i)
			actualizar()
		elif accion=="arrastre":
			var final := puntos()
			if final!=posiciones:
				historial.append([indices.duplicate(),posiciones,final])
				if historial.size()>30: historial.pop_front()
				futuros.clear()
				m.marcar()
			actualizar()
		return true
	inicio = e.position
	fin = inicio
	if not Rect2(m.origen,m.dimensiones()).has_point(inicio): return true
	if accion=="lugar_pos":
		guardar_lugar_en((inicio-m.origen)/m.dimensiones())
		return true
	if accion=="lugar_elegir":
		var sitios: Array = preload("res://pueblo_lugares.gd").lista(m)
		for i in sitios.size():
			var posicion: Vector2 = m.origen+Vector2(sitios[i].p[0],sitios[i].p[1])*m.dimensiones()
			var ancho := ThemeDB.fallback_font.get_string_size(sitios[i].nombre,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x+12
			var etiqueta := Rect2(posicion+Vector2(-ancho*.5,12),Vector2(ancho,17))
			if posicion.distance_to(inicio)<=14 or etiqueta.has_point(inicio):
				lugares_lista.select(i+1)
				cargar_lugar(i+1)
				accion = ""
				m.aviso.text = "Lugar seleccionado. Editá sus datos o elegí otra posición."
				return true
		m.aviso.text = "No hay un marcador en ese punto."
		return true
	if accion in ["crear","extremo","pegar"]:
		var uv: Vector2 = (inicio-m.origen)/m.dimensiones()
		if accion=="pegar": insertar(copia.duplicate(true),uv)
		else: colocar(uv)
		return true
	if not m.capas.activa("Fichas"):
		m.aviso.text = "Activá Fichas en Capas para seleccionar sobre el mapa."
		return true
	for i in range(m.escena.fichas.size()-1,-1,-1):
		if m.centro(m.escena.fichas[i]).distance_to(inicio)>m.radio(): continue
		if e.ctrl_pressed:
			if i in indices: indices.erase(i)
			else: indices.append(i)
			actualizar()
			return true
		if i not in indices: indices = [i]
		actualizar()
		for j in indices:
			if E.inmovil(m.escena.fichas[j]) and not e.shift_pressed:
				m.aviso.text = "Grupo inmovilizado · Mayús + arrastre para mover como máster"
				return true
		posiciones = puntos()
		accion = "arrastre"
		return true
	if not e.ctrl_pressed: indices.clear()
	actualizar()
	accion = "marco"
	return true

func puntos() -> Array:
	var resultado := []
	for i in indices:
		var f = m.escena.fichas[i]
		resultado.append(Vector2(f.x,f.y))
	return resultado

func mover(delta: Vector2) -> void:
	if m.config.iman:
		var paso: float = m.config.paso*m.factor()
		delta = (delta/paso).round()*paso
	var cambio: Vector2 = delta/m.dimensiones()
	for p in posiciones: cambio = cambio.clamp(-p,Vector2.ONE-p)
	for j in indices.size():
		var f = m.escena.fichas[indices[j]]
		f.x = posiciones[j].x+cambio.x
		f.y = posiciones[j].y+cambio.y
	m.cambios = true
	m.tablero.queue_redraw()

func revertir(redo: bool) -> void:
	var pila := futuros if redo else historial
	if pila.is_empty(): return
	var paso = pila.back()
	if paso is Dictionary:
		revertir_insercion(paso,redo)
		return
	for i in paso[0]:
		if i<0 or i>=m.escena.fichas.size():
			m.aviso.text = "Las fichas cambiaron desde el movimiento."
			return
	var actuales := indices
	indices = paso[0].duplicate()
	if puntos()!=paso[1 if redo else 2]:
		indices = actuales
		m.aviso.text = "Las fichas cambiaron desde el movimiento."
		return
	pila.pop_back()
	if redo: historial.append(paso)
	else: futuros.append(paso)
	posiciones = paso[2 if redo else 1]
	mover(Vector2.ZERO)
	actualizar()
	m.marcar()

func revertir_insercion(paso: Dictionary,redo: bool) -> void:
	var esperado: String = paso.antes if redo else paso.despues
	if JSON.stringify(m.escena.fichas)!=esperado or JSON.stringify(m.escena.combate)!=paso.combate:
		m.aviso.text = "Las fichas o el combate cambiaron desde la copia."
		return
	if not redo:
		for i in paso.objetos.size():
			if not is_same(m.escena.fichas[paso.base+i],paso.objetos[i]):
				m.aviso.text = "Las fichas cambiaron desde la copia."
				return
	var pila := futuros if redo else historial
	pila.pop_back()
	if redo:
		for f in paso.objetos: m.escena.fichas.append(f)
		indices = range(paso.base,paso.base+paso.objetos.size())
		historial.append(paso)
	else:
		m.escena.fichas.resize(paso.base)
		indices.clear()
		futuros.append(paso)
	actualizar()
	m.marcar()

func extraer(clonar: bool) -> Array:
	var grupo := []
	for i in indices:
		var f: Dictionary = m.escena.fichas[i].duplicate(true)
		if clonar: f.erase("control")
		if clonar: f.erase("evento_id")
		f.erase("enemigo")
		f.erase("oculto_dm")
		grupo.append(f)
	remapear(grupo,indices,0)
	return grupo

# Los vínculos de combate son índices locales, nunca identificadores de personaje.
func remapear(grupo: Array,anteriores: Array,base: int) -> void:
	for f in grupo:
		var origen := anteriores.find(int(f.estado.origen))
		f.estado.origen = origen+base if origen>=0 else -1
		var conc: Dictionary = f.recursos.concentracion
		if conc.is_empty(): continue
		var objetivos := []
		for j in conc.objetivos:
			var nuevo := anteriores.find(int(j))
			if nuevo>=0: objetivos.append(nuevo+base)
		if objetivos.is_empty(): conc.clear()
		else: conc.objetivos = objetivos

func ocultos() -> bool:
	for i in indices:
		if m.escena.fichas[i].get("oculto_dm",false):
			m.aviso.text = "Revelá los enemigos ocultos en Encuentros antes de copiarlos o trasladarlos."
			return true
	return false

func copiar() -> void:
	if indices.is_empty() or ocultos(): return
	copia = extraer(true)
	pegar_btn.disabled = false
	m.aviso.text = "Copiadas %d fichas · Usá Pegar para colocarlas"%copia.size()

func pegar() -> void:
	if copia.is_empty(): return
	accion = "pegar"
	m.aviso.text = "Hacé clic en el mapa para pegar el grupo"

func centro(grupo: Array) -> Vector2:
	var suma := Vector2.ZERO
	for f in grupo: suma += Vector2(f.x,f.y)
	return suma/grupo.size()

func duplicar() -> void:
	if indices.is_empty() or ocultos(): return
	var grupo := extraer(true)
	var p := centro(grupo)
	var paso: float = m.config.paso/m.mapa.get_width() if m.config.iman else 2.3*m.radio()/m.dimensiones().x
	insertar(grupo,p+Vector2.RIGHT*paso*signf(0.50001-p.x))

func insertar(grupo: Array,llegada: Vector2,registrar := true) -> void:
	var base: int = m.escena.fichas.size()
	var antes := JSON.stringify(m.escena.fichas)
	var combate := JSON.stringify(m.escena.combate)
	remapear(grupo,range(grupo.size()),base)
	var ocupadas := {}
	for otra in m.escena.fichas:
		ocupadas[Vector2i(m.posicion(otra).round())] = true
	var d := llegada-centro(grupo)
	for f in grupo:
		var p := Vector2(f.x,f.y)
		d = d.clamp(-p,Vector2.ONE-p)
	indices = range(base,base+grupo.size())
	for f in grupo:
		var uv := Vector2(f.x,f.y)+d
		m.situar(f,m.origen+uv*m.dimensiones())
		var lugar: Vector2 = m.posicion(f)
		if ocupadas.has(Vector2i(lugar.round())):
			buscar_hueco(f,lugar,ocupadas)
		ocupadas[Vector2i(m.posicion(f).round())] = true
		m.escena.fichas.append(f)
	futuros.clear()
	actualizar()
	m.marcar()
	if registrar:
		historial.append({"base":base,"objetos":grupo.duplicate(),"antes":antes,"despues":JSON.stringify(m.escena.fichas),"combate":combate})
		if historial.size()>30: historial.pop_front()
		actualizar()

func buscar_hueco(f: Dictionary,lugar: Vector2,ocupadas: Dictionary) -> void:
	var paso: float = m.config.paso if m.config.iman else 2.2*m.radio()/m.factor()
	var tam: Vector2 = m.mapa.get_size()
	var prueba := {}
	for radio in range(1,mini(ocupadas.size()+1,ceili(maxf(tam.x,tam.y)/paso))+1):
		for j in range(-radio,radio):
			for delta in [Vector2(radio,j),Vector2(-j,radio),Vector2(-radio,-j),Vector2(j,-radio)]:
				var candidato: Vector2 = lugar+delta*paso
				if not Rect2(Vector2.ZERO,tam).has_point(candidato): continue
				m.situar(prueba,m.origen+candidato*m.factor())
				if not ocupadas.has(Vector2i(m.posicion(prueba).round())):
					f.x = prueba.x
					f.y = prueba.y
					return

func directo() -> void:
	if destinos.selected<0: return
	var id: String = destinos.get_selected_metadata()
	viajar(id,m.datos.escenas.get(id,{}).get("regreso",[0.5,0.5]))

func viajar(id: String,punto_destino: Array) -> void:
	if indices.is_empty():
		m.aviso.text = "Seleccioná las fichas que van a viajar."
		return
	if not disponible(id) or id==m.datos.mapa or ocultos(): return
	var origen: Dictionary = m.escena
	var grupo := extraer(false)
	var restantes := []
	for i in origen.fichas.size():
		if i not in indices: restantes.append(i)
	# Comprobar que el destino abre antes de retirar a nadie del origen.
	if not m.abrir(id): return
	var p := centro(grupo)
	origen.regreso = [p.x,p.y]
	conservar(origen,restantes)
	m.panel_combate.atacante = -1
	abrir()
	insertar(grupo,Vector2(punto_destino[0],punto_destino[1]),false)
	m.aviso.text = "Traslado completado · %d fichas"%grupo.size()

func conservar(origen: Dictionary,restantes: Array) -> void:
	var quedan := []
	for i in restantes: quedan.append(origen.fichas[i])
	origen.fichas = quedan
	remapear(quedan,restantes,0)
	var c: Dictionary = origen.combate
	var orden := []
	var turno := 0
	for j in c.orden.size():
		var i := restantes.find(int(c.orden[j].i))
		if i<0: continue
		c.orden[j].i = i
		orden.append(c.orden[j])
		if j<c.turno: turno+=1
	c.orden = orden
	c.turno = turno if turno<orden.size() else 0
	if orden.is_empty(): c.ronda = 0

func preparar() -> void:
	if m.escena.get("pasos",[]).size()>=100:
		m.aviso.text = "Máximo de 100 conexiones por mapa."
		return
	accion = "crear"
	m.aviso.text = "Hacé clic en el mapa para colocar la salida"

func colocar(uv: Vector2) -> void:
	if accion=="crear":
		var id: String = destinos.get_selected_metadata()
		if not m.escena.has("pasos"): m.escena.pasos = []
		var llegada: Array = m.datos.escenas.get(id,{}).get("regreso",[0.5,0.5])
		m.escena.pasos.append({"tipo":TIPOS[tipo.selected],"destino":id,"a":[uv.x,uv.y],"b":llegada.duplicate()})
	else:
		extremo.paso[extremo.lado] = [uv.x,uv.y]
	actualizar()
	refrescar_rutas()
	m.marcar()

func conexiones() -> Array:
	var resultado := []
	resultado.append_array(preload("res://pueblo_lugares.gd").rutas(m))
	for id in m.datos.escenas:
		for paso in m.datos.escenas[id].get("pasos",[]):
			if id==m.datos.mapa or paso.destino==m.datos.mapa:
				var ida: bool = id==m.datos.mapa
				resultado.append({"paso":paso,"origen":id,"destino":paso.destino if ida else id,"lado":"a" if ida else "b"})
	return resultado

func refrescar_rutas() -> void:
	for b in rutas.get_children():
		rutas.remove_child(b)
		b.queue_free()
	var n := 0
	for r in conexiones():
		n+=1
		var p: Dictionary = r.paso
		var nombre: String = p.get("nombre",m.catalogo.maps.get(r.destino,{}).get("name","Mapa ausente"))
		if r.get("fijo",false) and r.lado=="b": nombre = "Pueblo · mapa principal"
		m.ui.ayuda(rutas,"%d · %s → %s"%[n,p.tipo,nombre])
		var fila = m.ui.columnas(rutas,2)
		var b: Button = m.boton(fila,"Viajar",viajar.bind(r.destino,p.b if r.lado=="a" else p.a))
		m.expandir(b)
		b.disabled = not disponible(r.destino) or p.get("bloqueada",false)
		if p.get("bloqueada",false): b.tooltip_text = "Conexión bloqueada"
		if r.get("fijo",false):
			b.tooltip_text = "Seleccioná las fichas y viajá al destino"
			continue
		m.expandir(m.boton(fila,"Mover",reubicar.bind(r)))
		m.expandir(m.boton(fila,"Desbloquear" if p.get("bloqueada",false) else "Bloquear",bloquear.bind(p)))
		m.expandir(m.boton(fila,"Quitar",confirmar.bind(r)))

func bloquear(p: Dictionary) -> void:
	p.bloqueada = not p.get("bloqueada",false)
	m.marcar()
	refrescar_rutas()

func reubicar(r: Dictionary) -> void:
	extremo = r
	accion = "extremo"
	m.aviso.text = "Hacé clic para cambiar la posición de la conexión"

func confirmar(r: Dictionary) -> void:
	m.preguntar("Quitar la conexión en ambos mapas",func():
		var pasos: Array = m.datos.escenas[r.origen].pasos
		for i in pasos.size():
			if is_same(pasos[i],r.paso):
				pasos.remove_at(i)
				break
		actualizar()
		refrescar_rutas()
		m.marcar(),true)

func dibujar(t: Control) -> void:
	if accion=="marco":
		var rect := Rect2(inicio,fin-inicio).abs()
		t.draw_rect(rect,Color(m.VERDE,0.15))
		t.draw_rect(rect,m.VERDE,false,2)
	var n := 0
	for r in conexiones():
		if r.get("fijo",false): continue
		n+=1
		var uv: Array = r.paso[r.lado]
		var p: Vector2 = m.origen+Vector2(uv[0],uv[1])*m.dimensiones()
		t.draw_circle(p,15,m.TINTA)
		t.draw_arc(p,15,0,TAU,36,m.ORO,2,true)
		t.draw_string(ThemeDB.fallback_font,p+Vector2(-15,5),str(n),HORIZONTAL_ALIGNMENT_CENTER,30,14,m.ORO)
