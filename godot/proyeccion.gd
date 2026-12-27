extends RefCounted

var m
var monitor := OptionButton.new()
var plano := Control.new()
var zoom := HSlider.new()
var lectura := Label.new()
var centro := Vector2(0.5,0.5)
var anterior := Vector2i(960,600)
var seguimiento := false
var interruptores: Array[CheckButton] = []
var estado := Label.new()
var rapidez := HSlider.new()
var destino := Vector2.ZERO
var velocidad := Vector2.ZERO
var en_movimiento := false
var automatica := CheckButton.new()
var accion := false
var tiempo := 0.0
var permanencia := HSlider.new()
var regreso := HSlider.new()
var maximo := HSlider.new()
var acercamiento := HSlider.new()
var ruta := ""
var ajustes := {}
var pendiente := false
var perfiles := {}
var activo := "Personal"
var selector := OptionButton.new()
var nombre_perfil := LineEdit.new()
var mensaje := Label.new()
var cargando := false
var bloqueado := false
var previo := ""
var en_combate := false
var cambio_iniciativa := CheckButton.new()
var selector_iniciativa := OptionButton.new()
var perfil_iniciativa := "Combate"

func salir_combate() -> void:
	en_combate = false
	if previo=="": return
	activo = previo if perfiles.has(previo) else perfiles.keys()[0]
	previo = ""
	listar()
	aplicar_perfil()
	programar_guardado()

func revisar_combate() -> void:
	var datos: Dictionary = m.combate.datos
	if m.combate.activo()<0:
		datos.erase("perfil_previo")
		salir_combate()
	elif not en_combate:
		en_combate = true
		if not cambio_iniciativa.button_pressed: return
		previo = datos.get("perfil_previo",activo)
		if not perfiles.has(previo): previo = activo
		datos.perfil_previo = previo
		activo = perfil_iniciativa
		listar()
		aplicar_perfil()
		programar_guardado()

func perfil(z: int, limite: int, entrada: float, pausa: float, vuelta: float, ritmo: float, seguir_turno: bool, encuadrar: bool) -> Dictionary:
	return {"zoom":z,"maximo":limite,"acercamiento":entrada,"permanencia":pausa,"regreso":vuelta,"seguimiento":ritmo,"seguir":seguir_turno,"automatica":encuadrar}

func capturar() -> Dictionary:
	var datos := {"seguir":seguimiento,"automatica":automatica.button_pressed}
	for k in ajustes: datos[k] = ajustes[k].value
	return datos

func valido(datos: Variant) -> bool:
	if not datos is Dictionary or not datos.get("seguir") is bool or not datos.get("automatica") is bool: return false
	for k in ajustes:
		var v = datos.get(k)
		if not (v is float or v is int) or not is_finite(v) or v<ajustes[k].min_value or v>ajustes[k].max_value: return false
	return true

func listar() -> void:
	selector.clear()
	selector_iniciativa.clear()
	if not perfiles.has(perfil_iniciativa):
		perfil_iniciativa = "Combate" if perfiles.has("Combate") else activo
		cambio_iniciativa.set_pressed_no_signal(false)
	for nombre in perfiles:
		selector.add_item(nombre)
		selector_iniciativa.add_item(nombre)
	selector_iniciativa.select(perfiles.keys().find(perfil_iniciativa))
	selector_iniciativa.disabled = not cambio_iniciativa.button_pressed
	selector.select(perfiles.keys().find(activo))
	nombre_perfil.clear()

func aplicar_perfil() -> void:
	cargando = true
	var datos: Dictionary = perfiles[activo]
	cancelar_accion()
	detener()
	for k in ajustes: ajustes[k].value = datos[k]
	automatica.button_pressed = datos.automatica
	seguimiento = datos.seguir
	for b in interruptores: b.set_pressed_no_signal(seguimiento)
	if m.mapa!=null: sincronizar()
	cargando = false

func elegir_perfil(i: int) -> void:
	activo = selector.get_item_text(i)
	aplicar_perfil()
	nombre_perfil.clear()
	programar_guardado()

func crear_perfil(renombrar := false) -> void:
	var nombre := nombre_perfil.text.strip_edges()
	if nombre.is_empty():
		mensaje.text = "Escribí un nombre para el perfil."
		return
	for k in perfiles:
		if k.nocasecmp_to(nombre)==0:
			mensaje.text = "Ya existe un perfil con ese nombre."
			return
	if renombrar:
		if perfil_iniciativa==activo: perfil_iniciativa = nombre
		if previo==activo: previo = nombre
		for escena in m.datos.escenas.values():
			if escena.get("combate",{}).get("perfil_previo","")==activo:
				escena.combate.perfil_previo = nombre
		perfiles.erase(activo)
	activo = nombre
	perfiles[activo] = capturar()
	listar()
	programar_guardado()

func borrar_perfil() -> void:
	if activo==previo:
		mensaje.text = "Este perfil se recuperará al terminar el combate."
		return
	if perfiles.size()==1:
		mensaje.text = "Conservá al menos un perfil."
		return
	var aviso := " y desactivar el cambio al tirar iniciativa" if activo==perfil_iniciativa and cambio_iniciativa.button_pressed else ""
	m.preguntar("Eliminar el perfil «%s»"%activo+aviso,func():
		perfiles.erase(activo)
		activo = perfiles.keys()[0]
		listar()
		elegir_perfil(0),true)

func controles_perfil(p: Control) -> void:
	m.ui.etiqueta(p,"PERFIL DE CÁMARA",12,m.ORO)
	selector.fit_to_longest_item = false
	p.add_child(selector)
	selector.item_selected.connect(elegir_perfil)
	cambio_iniciativa.text = "Cambiar perfil al tirar iniciativa"
	cambio_iniciativa.button_pressed = true
	selector_iniciativa.fit_to_longest_item = false
	selector_iniciativa.accessibility_name = "Perfil al tirar iniciativa"
	selector_iniciativa.tooltip_text = "Se aplica al próximo combate. Al finalizar vuelve el perfil anterior."
	cambio_iniciativa.toggled.connect(func(v):
		selector_iniciativa.disabled = not v
		programar_guardado())
	selector_iniciativa.item_selected.connect(func(i):
		perfil_iniciativa = selector_iniciativa.get_item_text(i)
		programar_guardado())
	var fila = m.fila(p)
	nombre_perfil.placeholder_text = "Nombre del perfil"
	nombre_perfil.max_length = 40
	m.expandir(nombre_perfil)
	fila.add_child(nombre_perfil)
	m.boton(fila,"Guardar copia",crear_perfil)
	fila = m.fila(p)
	m.expandir(m.boton(fila,"Renombrar",crear_perfil.bind(true)))
	m.expandir(m.boton(fila,"Eliminar",borrar_perfil))
	mensaje = m.ui.ayuda(p,"Los cambios se guardan en el perfil activo.")
	p.add_child(cambio_iniciativa)
	p.add_child(selector_iniciativa)

func cargar_ajustes() -> void:
	ajustes = {"maximo":maximo,"acercamiento":acercamiento,"permanencia":permanencia,"regreso":regreso,"seguimiento":rapidez,"zoom":zoom}
	perfiles = {"Personal":capturar(),
		"Exploración":perfil(125,250,0.75,1.0,0.75,0.75,false,false),
		"Combate":perfil(250,500,1.5,1.4,1.5,1.25,true,true),
		"Cinemática":perfil(200,600,0.5,3.0,0.5,0.5,true,true)}
	if not ruta.is_empty() and FileAccess.file_exists(ruta):
		var lector := JSON.new()
		bloqueado = true
		if lector.parse(FileAccess.get_file_as_string(ruta))==OK and lector.data is Dictionary:
			var d = lector.data
			if d.get("version")==1:
				var antiguo := capturar()
				for k in ajustes:
					if d.has(k): antiguo[k] = d[k]
				if valido(antiguo):
					perfiles.Personal = antiguo
					bloqueado = false
			elif d.get("version")==2 and d.get("perfiles") is Dictionary and d.get("activo") is String and d.perfiles.has(d.activo):
				if d.perfiles.values().all(valido) and d.perfiles.keys().all(func(k): return k.length()<=40 and k.strip_edges()!=""):
					perfiles = d.perfiles
					activo = d.activo
					if d.get("perfil_iniciativa") is String: perfil_iniciativa = d.perfil_iniciativa
					if d.get("cambio_iniciativa") is bool: cambio_iniciativa.set_pressed_no_signal(d.cambio_iniciativa)
					if not d.has("perfil_iniciativa") and not perfiles.has("Combate"):
						perfiles["Combate"] = perfil(250,500,1.5,1.4,1.5,1.25,true,true)
					bloqueado = false
	if bloqueado: mensaje.text = "Archivo incompatible. Cambios solo para esta sesión."
	listar()
	aplicar_perfil()
	for control in ajustes.values():
		control.value_changed.connect(programar_guardado)
	automatica.toggled.connect(programar_guardado)
	m.tree_exiting.connect(guardar_ajustes)

func programar_guardado(_v = null) -> void:
	if cargando or perfiles.is_empty(): return
	perfiles[activo] = capturar()
	if pendiente or bloqueado or ruta.is_empty(): return
	mensaje.text = "Guardando cambios…"
	pendiente = true
	m.get_tree().create_timer(0.3).timeout.connect(guardar_ajustes)

func guardar_ajustes() -> void:
	if not pendiente: return
	pendiente = false
	var datos := {"version":2,"activo":previo if previo!="" else activo,"perfiles":perfiles}
	datos.perfil_iniciativa = perfil_iniciativa
	datos.cambio_iniciativa = cambio_iniciativa.button_pressed
	var tmp := ruta+".tmp"
	var archivo := FileAccess.open(tmp,FileAccess.WRITE)
	if archivo:
		var contenido := JSON.stringify(datos)
		archivo.store_string(contenido)
		archivo.close()
		if FileAccess.get_file_as_string(tmp)==contenido and DirAccess.rename_absolute(tmp,ruta)==OK:
			mensaje.text = "Perfil guardado · Cambios automáticos"
			return
	mensaje.text = "No se pudo guardar el perfil."
	m.aviso.text = "No se pudieron guardar las preferencias de cámara."
var espera := 0.0
var retorno := 0.0
var inicio_accion := Rect2()
var limites := Rect2()
var turno := -1

func encuadrar_accion(emisor: int, objetivos: Array) -> void:
	if not automatica.button_pressed or m.pausa.button_pressed or emisor<0: return
	var fichas: Array = m.escena.fichas
	if not m.visible_en_visor(fichas[emisor]): return
	var area := Rect2(m.posicion(fichas[emisor]),Vector2.ZERO)
	var visibles := 0
	for i in objetivos:
		if not m.visible_en_visor(fichas[i]): continue
		area = area.expand(m.posicion(fichas[i]))
		visibles += 1
	if visibles==0: return
	var tam := medida()
	var actual := vista(tam)
	# Guardar el encuadre visible incluso si se interrumpe otra acción.
	inicio_accion = Rect2((tam*0.5-actual.position)/actual.size,actual.size/ajuste(tam))
	var radio: float = m.config.paso*0.43 if m.config.iman else 0.0
	if not m.config.iman:
		radio = minf(m.mapa.get_width(),m.mapa.get_height())*0.055
	limites = area.grow(radio*1.65)
	turno = m.combate.activo()
	tiempo = 0
	espera = 0
	retorno = 0
	accion = true
	actualizar()

func cancelar_accion() -> void:
	accion = false
	actualizar()

func vista_accion(tam: Vector2, normal: Rect2) -> Rect2:
	var rel := tam/limites.size
	var escala := clampf(minf(rel.x,rel.y),ajuste(tam),ajuste(tam)*maximo.value/100.0)
	var foco := encuadre(tam,limites.get_center()/m.mapa.get_size(),escala)
	if m.ui.reducido.button_pressed: return foco
	if tiempo<0.25:
		var t := smoothstep(0.0,0.25,tiempo)
		var medida_inicial := inicio_accion.size*ajuste(tam)
		var base := tam*0.5-inicio_accion.position*medida_inicial
		return Rect2(base.lerp(foco.position,t),medida_inicial.lerp(foco.size,t))
	var vuelta := smoothstep(0.0,1.0,retorno)
	return Rect2(foco.position.lerp(normal.position,vuelta),foco.size.lerp(normal.size,vuelta))

func detener() -> void:
	en_movimiento = false
	velocidad = Vector2.ZERO

func avanzar_accion(delta: float) -> void:
	# Cada fase consume solo su parte del fotograma.
	var instantaneo: bool = m.ui.reducido.button_pressed
	if instantaneo: tiempo = 0.25
	var ritmo := acercamiento.value
	var entrada := minf(delta,maxf(0,0.25-tiempo)/ritmo)
	tiempo += entrada*ritmo
	delta -= entrada
	if retorno==0:
		var pausa := minf(delta,maxf(0,permanencia.value-espera))
		espera += pausa
		delta -= pausa
	if delta>0: retorno += delta*regreso.value/0.5
	if retorno>=1 or (instantaneo and retorno>0) or m.pausa.button_pressed: accion = false
	actualizar()

func avanzar(delta: float) -> void:
	if accion: avanzar_accion(delta)
	if not en_movimiento: return
	# Amortiguación crítica. Al cambiar de objetivo se conserva la velocidad actual.
	var k := 14.0*rapidez.value
	var diferencia := centro-destino
	var impulso := velocidad+k*diferencia
	var factor := exp(-k*delta)
	var siguiente := destino+(diferencia+impulso*delta)*factor
	velocidad = (velocidad-impulso*k*delta)*factor
	if m.ui.reducido.button_pressed or siguiente.distance_squared_to(destino)<1.0e-11:
		centro = destino
		detener()
	else:
		centro = siguiente.clamp(Vector2.ZERO,Vector2.ONE)
	actualizar()

func control_seguimiento(panel: Control) -> void:
	var b := CheckButton.new()
	b.text = "Seguir turno en el visor"
	b.tooltip_text = "Mantiene el zoom. Si la ficha está oculta, conserva la última vista."
	panel.add_child(b)
	interruptores.append(b)
	b.toggled.connect(seguir)

func seguir(ver: bool) -> void:
	accion = false
	seguimiento = ver
	for b in interruptores: b.set_pressed_no_signal(ver)
	sincronizar()
	programar_guardado()

func sincronizar() -> void:
	if accion and turno!=m.combate.activo(): accion = false
	estado.visible = seguimiento
	var visible := false
	if seguimiento:
		var i: int = m.combate.activo()
		if i<0:
			estado.text = "Esperando el inicio del combate"
		elif not m.visible_en_visor(m.escena.fichas[i]):
			estado.text = "Ficha oculta · Se conserva la vista"
		else:
			visible = true
			destino = m.posicion(m.escena.fichas[i])/m.mapa.get_size()
			en_movimiento = centro!=destino
			if m.ui.reducido.button_pressed or not en_movimiento:
				centro = destino
				detener()
			estado.text = "Siguiendo a "+m.combate.nombre(i)
	if not visible: detener()
	actualizar()

func ajuste_accion(panel: Control, control: HSlider, nombre: String, minimo: float, maximo: float, paso: float, inicial: float, formato: String) -> void:
	var fila = m.fila(panel)
	m.ui.etiqueta(fila,nombre,14,m.ORO).custom_minimum_size.x = 100
	control.min_value = minimo
	control.max_value = maximo
	control.step = paso
	control.value = inicial
	control.accessibility_name = nombre
	m.expandir(control)
	fila.add_child(control)
	var valor: Label = m.ui.etiqueta(fila,formato%inicial,14,m.VERDE)
	valor.custom_minimum_size.x = 54
	control.value_changed.connect(func(v): valor.text = formato%v)

func construir(mesa,p: Control) -> void:
	m = mesa
	monitor.fit_to_longest_item = false
	p.add_child(monitor)
	p.visibility_changed.connect(monitores)
	monitor.item_selected.connect(func(_i): actualizar())
	monitores()
	var salida = m.ui.columnas(p,2)
	var monitor_btn = m.boton(salida,"Monitor",proyectar)
	monitor_btn.tooltip_text = "Pantalla completa en monitor"
	m.expandir(monitor_btn)
	var cast_btn = m.boton(salida,"Chromecast",chromecast)
	cast_btn.tooltip_text = "Abrir en Chrome · imagen y audio estéreo de la mesa"
	m.expandir(cast_btn)
	controles_perfil(p)
	m.ui.etiqueta(p,"CÁMARA DE JUGADORES",12,m.ORO)
	control_seguimiento(p)
	automatica.text = "Encuadrar ataques y hechizos"
	automatica.button_pressed = true
	automatica.toggled.connect(func(_v): cancelar_accion())
	p.add_child(automatica)
	ajuste_accion(p,maximo,"Zoom máx.",100,800,25,500,"%d %%")
	ajuste_accion(p,acercamiento,"Acercamiento",0.25,3.0,0.25,1.0,"%.2f×")
	maximo.tooltip_text = "Límite de zoom automático. Se aleja si hace falta para incluir a todos los objetivos visibles."
	acercamiento.tooltip_text = "Velocidad de entrada al encuadre · 1× tarda un cuarto de segundo"
	maximo.value_changed.connect(func(_v): actualizar())
	ajuste_accion(p,permanencia,"Mantener",0.0,10.0,0.1,1.4,"%.1f s")
	ajuste_accion(p,regreso,"Regreso",0.25,3.0,0.25,1.0,"%.2f×")
	permanencia.tooltip_text = "Tiempo con la acción encuadrada, sin contar los desplazamientos"
	regreso.tooltip_text = "Velocidad de regreso · 1× tarda medio segundo"
	estado.clip_text = true
	estado.modulate = m.VERDE
	estado.hide()
	p.add_child(estado)
	var controles = m.fila(p)
	m.ui.etiqueta(controles,"Seguimiento",14,m.ORO)
	rapidez.min_value = 0.25
	rapidez.max_value = 3.0
	rapidez.step = 0.25
	rapidez.value = 1.0
	m.expandir(rapidez)
	controles.add_child(rapidez)
	var valor: Label = m.ui.etiqueta(controles,"1.00×",14,m.VERDE)
	valor.custom_minimum_size.x = 50
	rapidez.value_changed.connect(func(v): valor.text = "%.2f×"%v)
	rapidez.tooltip_text = "Velocidad de seguimiento · 1× normal"
	m.ui.reducido.toggled.connect(func(v):
		rapidez.editable = not v
		acercamiento.editable = not v
		regreso.editable = not v
		if v: avanzar(0.0))
	plano.custom_minimum_size.y = 174
	plano.mouse_default_cursor_shape = Control.CURSOR_CROSS
	plano.draw.connect(dibujar)
	plano.gui_input.connect(entrada)
	p.add_child(plano)
	var fila = m.fila(p)
	m.boton(fila,"−",func(): zoom.value -= 25)
	zoom.min_value = 100
	zoom.max_value = 800
	zoom.step = 5
	zoom.value = 100
	zoom.value_changed.connect(func(_v): cancelar_accion())
	cargar_ajustes()
	m.expandir(zoom)
	fila.add_child(zoom)
	m.boton(fila,"+",func(): zoom.value += 25)
	fila.add_child(lectura)
	lectura.custom_minimum_size.x = 48
	fila = m.fila(p)
	m.expandir(m.boton(fila,"Mapa entero",func(): seguir(false); reiniciar()))
	m.expandir(m.boton(fila,"Copiar mi vista",copiar))
	m.ui.ayuda(p,"Clic o arrastre en la miniatura para centrar. Usá la rueda para acercar. Esc en el visor sale de pantalla completa.")
	actualizar()

func pagina_cast(acceso := "") -> String:
	var html := FileAccess.get_file_as_string("res://visor.html")
	if html.is_empty(): return ""
	html = html.replace("ACCESO_LOCAL",acceso)
	var ruta := OS.get_user_data_dir().path_join("visor.html")
	var archivo := FileAccess.open(ruta,FileAccess.WRITE)
	if archivo==null: return ""
	archivo.store_string(html)
	archivo.close()
	return ruta if FileAccess.get_file_as_string(ruta)==html else ""

func chromecast() -> void:
	if m.red.cliente!=null:
		m.aviso.text = "Iniciá la proyección desde el equipo del máster."
		return
	m.red.cerrar_emision()
	var acceso: String = m.red.emision.iniciar()
	var ruta := pagina_cast(acceso) if acceso!="" else ""
	if ruta=="":
		m.red.cerrar_emision()
		m.aviso.text = "No se pudo preparar la página del visor."
		return
	if not is_instance_valid(m.ventana): m.alternar_visor()
	m.centrar_visor()
	for variable in ["ProgramFiles","ProgramFiles(x86)","LOCALAPPDATA"]:
		var carpeta := OS.get_environment(variable)
		if carpeta.is_empty(): continue
		var chrome := carpeta.path_join("Google/Chrome/Application/chrome.exe")
		if FileAccess.file_exists(chrome) and OS.create_process(chrome,[ruta])>0:
			m.aviso.text = "En Chrome activá el audio y enviá solo la pestaña."
			return
	OS.shell_show_in_file_manager(ruta)
	m.aviso.text = "Abrí visor.html en Chrome antes de dos minutos y activá el audio."

func monitores() -> void:
	var elegido := monitor.selected
	monitor.clear()
	for i in DisplayServer.get_screen_count():
		var tam := DisplayServer.screen_get_size(i)
		var propio: bool = i==m.get_window().current_screen
		monitor.add_item("Monitor %d · %d × %d%s"%[i+1,tam.x,tam.y," · Mesa" if propio else ""])
		if not propio and elegido<0: elegido = i
	if monitor.item_count: monitor.select(clampi(elegido,0,monitor.item_count-1))

func proyectar() -> void:
	var i := monitor.selected
	if i<0 or i>=DisplayServer.get_screen_count():
		monitores()
		return
	if not is_instance_valid(m.ventana): m.alternar_visor()
	var v: Window = m.ventana
	if v.mode==Window.MODE_WINDOWED: anterior = v.size
	v.mode = Window.MODE_WINDOWED
	v.current_screen = i
	v.mode = Window.MODE_FULLSCREEN
	if i!=m.get_window().current_screen: m.get_window().grab_focus()
	actualizar()

func reiniciar() -> void:
	accion = false
	detener()
	centro = Vector2(0.5,0.5)
	zoom.value = 100
	actualizar()

func medida() -> Vector2:
	if is_instance_valid(m.pantalla) and m.pantalla.size.x>0 and m.pantalla.size.y>0: return m.pantalla.size
	var tam := DisplayServer.screen_get_size(monitor.selected) if monitor.selected>=0 else Vector2i.ZERO
	return Vector2(tam) if tam.x>0 and tam.y>0 else Vector2(anterior)

func ajuste(tam: Vector2) -> float:
	var rel: Vector2 = tam/m.mapa.get_size()
	return minf(rel.x,rel.y)

func vista(tam: Vector2) -> Rect2:
	var normal := encuadre(tam,centro,ajuste(tam)*zoom.value/100.0)
	return vista_accion(tam,normal) if accion else normal

func encuadre(tam: Vector2, punto: Vector2, escala: float) -> Rect2:
	var total: Vector2 = m.mapa.get_size()*escala
	var margen := (tam/total*0.5).min(Vector2.ONE*0.5)
	return Rect2(tam*0.5-punto.clamp(margen,Vector2.ONE-margen)*total,total)

func copiar() -> void:
	seguir(false)
	centro = ((m.tablero.size*0.5-m.origen)/m.dimensiones()).clamp(Vector2.ZERO,Vector2.ONE)
	var rel: Vector2 = medida()/m.tablero.size
	zoom.value = 100*m.factor()*minf(rel.x,rel.y)/ajuste(medida())
	actualizar()

func actualizar() -> void:
	lectura.text = "%d %%"%zoom.value
	plano.queue_redraw()
	if is_instance_valid(m.pantalla): m.pantalla.queue_redraw()

func miniatura() -> Rect2:
	var tam: Vector2 = m.mapa.get_size()*ajuste(plano.size)
	return Rect2((plano.size-tam)/2,tam)

func dibujar() -> void:
	if m.mapa==null or plano.size.x<=0: return
	var r := miniatura()
	plano.draw_rect(Rect2(Vector2.ZERO,plano.size),m.TINTA)
	plano.draw_texture_rect(m.mapa,r,false,Color("969ead"))
	var tam := medida()
	var v := vista(tam)
	var zona := Rect2(r.position-v.position/v.size*r.size,tam/v.size*r.size).intersection(r)
	plano.draw_texture_rect_region(m.mapa,zona,Rect2((zona.position-r.position)/r.size*m.mapa.get_size(),zona.size/r.size*m.mapa.get_size()))
	for f in m.escena.fichas:
		plano.draw_circle(r.position+m.posicion(f)/m.mapa.get_size()*r.size,3,m.ORO)
	plano.draw_rect(zona.grow(-1),m.VERDE,false,2)

func entrada(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: zoom.value += 25
		elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom.value -= 25
		elif e.button_index!=MOUSE_BUTTON_LEFT: return
	elif not (e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT): return
	if seguimiento:
		if e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			plano.accept_event()
			return
		seguir(false)
	var r := miniatura()
	centro = ((e.position-r.position)/r.size).clamp(Vector2.ZERO,Vector2.ONE)
	accion = false
	plano.accept_event()
	actualizar()
