extends RefCounted

const LIMITE := 30
var m
var historial := []
var futuros := []
var portapapeles := {}
var pendiente := false
var controles := []

func _init(mesa) -> void:
	m = mesa

func grupo(tipo: String) -> Array:
	match tipo:
		"entorno": return m.escena.get("entorno",[])
		"areas": return m.escena.get("areas",[])
		"puertas": return m.luz.datos.get("puertas",[])
		"cofres": return m.escena.get("cofres",[])
	return []

func indice(arr: Array,obj: Dictionary) -> int:
	for i in arr.size():
		if is_same(arr[i],obj): return i
	return -1

func preparar(tipo: String,obj: Dictionary) -> Dictionary:
	var arr := grupo(tipo)
	return {"tipo":tipo,"obj":obj,"antes":obj.duplicate(true),"indice_antes":indice(arr,obj),"grupo_antes":JSON.stringify(arr),"capas_antes":m.escena.get("capas_ocultas",[]).duplicate()}

func registrar(paso: Dictionary) -> void:
	if paso.is_empty(): return
	var arr := grupo(paso.tipo)
	paso.despues = paso.obj.duplicate(true)
	paso.indice_despues = indice(arr,paso.obj)
	paso.grupo_despues = JSON.stringify(arr)
	paso.capas_despues = m.escena.get("capas_ocultas",[]).duplicate()
	if paso.grupo_antes==paso.grupo_despues and paso.capas_antes==paso.capas_despues: return
	historial.append(paso)
	if historial.size()>LIMITE: historial.pop_front()
	futuros.clear()
	actualizar()

func limpiar(cambiar_partida: bool) -> void:
	historial.clear()
	futuros.clear()
	pendiente = false
	if cambiar_partida: portapapeles.clear()
	actualizar()

func seleccion() -> Dictionary:
	if m.capas.visible and not m.capas.seleccionado.is_empty():
		return {"tipo":"entorno","obj":m.capas.seleccionado}
	if m.efectos.visible and m.efectos.clase in ["entorno","areas","puertas","cofres"] and not m.efectos.objetivo.is_empty():
		return {"tipo":m.efectos.clase,"obj":m.efectos.objetivo}
	return {}

func construir(panel: Control) -> void:
	panel.add_child(HSeparator.new())
	m.ui.etiqueta(panel,"EDICIÓN DEL TABLERO",12,m.ORO)
	var fila = m.fila(panel)
	var copiar_btn: Button = m.boton(fila,"Copiar",copiar)
	var pegar_btn: Button = m.boton(fila,"Pegar",pegar)
	fila = m.fila(panel)
	var deshacer_btn: Button = m.boton(fila,"Deshacer",revertir.bind(false))
	var rehacer_btn: Button = m.boton(fila,"Rehacer",revertir.bind(true))
	for b in [copiar_btn,pegar_btn,deshacer_btn,rehacer_btn]: m.expandir(b)
	controles.append({"panel":panel,"copiar":copiar_btn,"pegar":pegar_btn,"deshacer":deshacer_btn,"rehacer":rehacer_btn})
	m.ui.ayuda(panel,"Objetos, notas, áreas, puertas y cofres · atajos configurables en Partida")
	actualizar()

func actualizar() -> void:
	for c in controles:
		if not is_instance_valid(c.panel): continue
		c.copiar.disabled = seleccion().is_empty() if c.panel.visible else true
		c.pegar.disabled = portapapeles.is_empty()
		c.deshacer.disabled = historial.is_empty()
		c.rehacer.disabled = futuros.is_empty()

func ocupado() -> bool:
	return m.capas.arrastre or m.efectos.trazando or m.efectos.areas.dibujando

func copiar() -> void:
	if ocupado():
		m.aviso.text = "Terminá el arrastre o dibujo antes de copiar."
		return
	var s := seleccion()
	if s.is_empty():
		m.aviso.text = "Seleccioná un objeto, nota, área, puerta o cofre."
		return
	portapapeles = {"tipo":s.tipo,"obj":s.obj.duplicate(true)}
	portapapeles.obj.erase("evento_id")
	pendiente = false
	m.aviso.text = ("Cofre y contenido copiados." if s.tipo=="cofres" else "Elemento copiado.")+" Elegí Pegar y hacé clic en el mapa."
	actualizar()

func pegar() -> void:
	if ocupado():
		m.aviso.text = "Terminá el arrastre o dibujo antes de pegar."
		return
	if portapapeles.is_empty(): return
	pendiente = true
	m.aviso.text = "Hacé clic en el mapa para pegar. Esc cancela."

func tecla(e: InputEventKey) -> bool:
	if m.atajos.coincide("copiar",e): copiar()
	elif m.atajos.coincide("pegar",e): pegar()
	elif m.atajos.coincide("deshacer",e): revertir(false)
	elif m.atajos.coincide("rehacer",e): revertir(true)
	else: return false
	return true

func entrada(e: InputEvent) -> bool:
	if not pendiente: return false
	if e is InputEventMouseMotion: return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT: return false
	if not e.pressed: return true
	var uv: Vector2 = (e.position-m.origen)/m.dimensiones()
	if not Rect2(Vector2.ZERO,Vector2.ONE).has_point(uv): return true
	insertar(uv)
	return true

func insertar(uv: Vector2) -> void:
	if portapapeles.is_empty(): return
	var tipo: String = portapapeles.tipo
	var obj: Dictionary = portapapeles.obj.duplicate(true)
	var arr := grupo(tipo)
	var maximo: int = 120 if tipo=="entorno" else (40 if tipo=="areas" else (200 if tipo=="cofres" else m.Luz.MAX_PUERTAS))
	if arr.size()>=maximo:
		m.aviso.text = "Se alcanzó el límite de elementos para este mapa."
		return
	var puntos := []
	if tipo in ["entorno","cofres"]: puntos.append(Vector2(obj.x,obj.y))
	elif tipo=="areas":
		for p in obj.puntos: puntos.append(Vector2(p[0],p[1]))
	else: puntos = [Vector2(obj.tramo[0],obj.tramo[1]),Vector2(obj.tramo[2],obj.tramo[3])]
	var minimo: Vector2 = puntos[0]
	var maximo_p: Vector2 = puntos[0]
	for p in puntos:
		minimo = minimo.min(p)
		maximo_p = maximo_p.max(p)
	var delta := (uv-(minimo+maximo_p)*.5).clamp(-minimo,Vector2.ONE-maximo_p)
	if tipo in ["entorno","cofres"]:
		obj.x = puntos[0].x+delta.x
		obj.y = puntos[0].y+delta.y
	elif tipo=="areas":
		for i in puntos.size(): obj.puntos[i] = [puntos[i].x+delta.x,puntos[i].y+delta.y]
	else:
		obj.tramo = [puntos[0].x+delta.x,puntos[0].y+delta.y,puntos[1].x+delta.x,puntos[1].y+delta.y]
	var paso := preparar(tipo,obj)
	if tipo=="entorno" and not m.escena.has("entorno"): m.escena.entorno = []
	if tipo=="areas" and not m.escena.has("areas"): m.escena.areas = []
	if tipo=="puertas" and not m.luz.datos.has("puertas"): m.luz.datos.puertas = []
	if tipo=="cofres" and not m.escena.has("cofres"): m.escena.cofres = []
	grupo(tipo).append(obj)
	pendiente = false
	if tipo=="entorno": m.capas.mostrar(true,obj.capa)
	elif tipo=="areas": m.capas.mostrar(true,"Áreas")
	else: m.capas.mostrar(true,"Objetos")
	registrar(paso)
	seleccionar_resultado(tipo,obj,true)
	m.marcar()
	m.aviso.text = "Elemento pegado."

func revertir(redo: bool) -> void:
	if ocupado():
		m.aviso.text = "Terminá el arrastre o dibujo antes de deshacer o rehacer."
		return
	var pila := futuros if redo else historial
	if pila.is_empty(): return
	var paso: Dictionary = pila.back()
	var arr := grupo(paso.tipo)
	var esperado: String = paso.grupo_antes if redo else paso.grupo_despues
	var desde: int = paso.indice_antes if redo else paso.indice_despues
	var hacia: int = paso.indice_despues if redo else paso.indice_antes
	var capas_cambiaron: bool = paso.capas_antes!=paso.capas_despues
	var capas_esperadas: Array = paso.capas_antes if redo else paso.capas_despues
	if JSON.stringify(arr)!=esperado or indice(arr,paso.obj)!=desde or hacia>arr.size() or (capas_cambiaron and m.escena.get("capas_ocultas",[])!=capas_esperadas):
		m.aviso.text = "Los elementos cambiaron desde esta acción; no se aplicó."
		return
	var estado: Dictionary = paso.despues if redo else paso.antes
	if desde>=0: arr.remove_at(desde)
	if hacia>=0:
		paso.obj.clear()
		paso.obj.merge(estado.duplicate(true),true)
		arr.insert(hacia,paso.obj)
	if capas_cambiaron:
		m.escena.capas_ocultas = (paso.capas_despues if redo else paso.capas_antes).duplicate()
		for capa in m.capas.NOMBRES: m.capas.controles[capa].set_pressed_no_signal(m.capas.activa(capa))
	pila.pop_back()
	if redo: historial.append(paso)
	else: futuros.append(paso)
	pendiente = false
	seleccionar_resultado(paso.tipo,paso.obj,hacia>=0)
	actualizar()
	m.marcar()
	m.aviso.text = "Acción rehecha." if redo else "Acción deshecha."

func seleccionar_resultado(tipo: String,obj: Dictionary,existe: bool) -> void:
	if m.capas.visible:
		m.capas.elegir(obj if existe and tipo=="entorno" else {})
	elif m.efectos.visible:
		var admite: bool = existe and not (tipo=="entorno" and obj.get("tipo")==5)
		m.efectos.seleccionar(tipo if admite else "",obj if admite else {})
	m.tablero.queue_redraw()
	m.marcas.queue_redraw()
