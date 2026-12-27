extends VBoxContainer

const COLORES := {"Fuego":Color("ff853e"),"Escarcha":Color("80eaff"),"Veneno":Color("a0ed69"),"Aura arcana":Color("ce94ff"),"Marca dorada":Color("ffdb82")}
const CAMPO := "efecto_visual"
var m
var objetivo := {}
var clase := ""
var nombre := Label.new()
var instrucciones := Label.new()
var botones := {}
var controles := VBoxContainer.new()
var abrir_btn: Button
var llave: Button
var colocar := false
var trazando := false
var inicio := Vector2.ZERO
var fin := Vector2.ZERO
var hay_efectos := false
var animaciones := preload("res://animaciones.gd").new()
var areas := preload("res://areas.gd").new()

static func valido(objeto: Dictionary) -> bool:
	return not objeto.has(CAMPO) or (objeto[CAMPO] is String and COLORES.has(objeto[CAMPO]))

func construir(mesa) -> void:
	m = mesa
	hide()
	add_theme_constant_override("separation",7)
	nombre = m.ui.etiqueta(self,"",16,m.ORO)
	nombre.clip_text = true
	instrucciones = m.ui.ayuda(self,"")
	areas.construir(m,self)
	m.ui.etiqueta(self,"Efecto visual",14,m.ORO)
	var paleta := GridContainer.new()
	paleta.columns = 2
	add_child(paleta)
	for efecto in COLORES:
		var b: Button = m.boton(paleta,"",aplicar.bind(efecto))
		m.expandir(b)
		b.text = efecto
		m.ui.decorar_boton(b)
		b.toggle_mode = true
		b.add_theme_color_override("font_color",COLORES[efecto])
		botones[efecto] = b
	botones[""] = m.boton(paleta,"Quitar efecto",aplicar.bind(""))
	m.expandir(botones[""])
	areas.construir_lista(self)
	add_child(HSeparator.new())
	var puertas = m.ui.columnas(self,2)
	var nueva: Button = m.boton(puertas,"Puerta",nueva_puerta)
	nueva.tooltip_text = "Colocar puerta de roble"
	m.expandir(nueva)
	nueva.icon = preload("res://assets/entorno/puerta_roble.jpg")
	nueva.add_theme_constant_override("icon_max_width",32)
	nueva.expand_icon = true
	var volver = m.boton(puertas,"Volver",m.cancelar)
	volver.tooltip_text = "Volver a la mesa"
	m.expandir(volver)
	add_child(controles)
	var fila = m.ui.columnas(controles,3)
	abrir_btn = m.boton(fila,"Abrir",alternar)
	llave = m.boton(fila,"Desbloquear",bloquear)
	m.expandir(abrir_btn)
	m.expandir(llave)
	var quitar = m.boton(fila,"Retirar",retirar)
	quitar.tooltip_text = "Retirar puerta"
	m.expandir(quitar)
	m.ui.ayuda(self,"Las puertas cerradas bloquean la luz y la visión dinámica. La niebla manual se conserva.")
	m.edicion.construir(self)

func abrir() -> void:
	m.cancelar()
	m.botin.colocar = false
	m.ui.activar(self,"efectos")
	if m.elegido>=0: seleccionar("fichas",m.escena.fichas[m.elegido])
	else: seleccionar("",{})

func cancelar() -> void:
	areas.cancelar()
	hide()
	colocar = false
	trazando = false
	objetivo = {}
	clase = ""

func puertas() -> Array:
	return m.luz.datos.get("puertas",[])

func seleccionar(tipo: String,obj: Dictionary) -> void:
	areas.cancelar()
	clase = tipo
	objetivo = obj
	colocar = false
	trazando = false
	refrescar()
	m.tablero.queue_redraw()
	m.marcas.queue_redraw()

func refrescar() -> void:
	areas.refrescar()
	nombre.text = "Elegí un objeto o dibujá un área"
	instrucciones.text = "Seleccioná en el mapa o elegí una forma para dibujar."
	match clase:
		"fichas": nombre.text = objetivo.get("hoja",{}).get("name",m.catalogo.actors[objetivo.id].name)
		"cofres": nombre.text = objetivo.nombre
		"entorno": nombre.text = m.capas.Arte.TIPOS[int(objetivo.tipo)]
		"areas": nombre.text = "Área · "+objetivo.forma
		"puertas":
			nombre.text = "Puerta de roble · "+("abierta" if objetivo.abierta else ("con llave" if objetivo.bloqueada else "cerrada"))
			abrir_btn.text = "Cerrar" if objetivo.abierta else "Abrir"
			abrir_btn.disabled = objetivo.bloqueada
			llave.text = "Desbloquear" if objetivo.bloqueada else "Bloquear"
			llave.disabled = objetivo.abierta
	if clase!="": instrucciones.text = "Efecto visual · "+objetivo.get(CAMPO,"Ninguno")
	if colocar:
		nombre.text = "Puerta de roble"
		instrucciones.text = "Arrastrá entre las jambas, en un hueco o sobre un muro. Esc cancela."
	var pintar := areas.herramienta.selected>0
	if pintar:
		nombre.text = "Dibujar · "+areas.pincel
		instrucciones.text = "Elegí el efecto y arrastrá en el mapa. El círculo parte del centro. Esc cancela."
	controles.visible = clase=="puertas"
	botones[""].text = "Eliminar área" if clase=="areas" else "Quitar efecto"
	for k in botones:
		botones[k].disabled = (clase=="" and not pintar) or (k=="" and not objetivo.has(CAMPO))
		if k!="": botones[k].set_pressed_no_signal((areas.pincel if pintar else objetivo.get(CAMPO,""))==k)
	m.edicion.actualizar()

func actualizar() -> void:
	hay_efectos = false
	var encontrado := false
	var activos := {}
	for grupo in [m.escena.fichas,m.escena.get("cofres",[]),puertas(),m.capas.objetos(),areas.datos()]:
		for obj in grupo:
			if obj.has(CAMPO): activos[COLORES.keys().find(obj[CAMPO])] = true
			if obj.has("capa") and obj.get("tipo")==4: activos[5] = true
			if is_same(obj,objetivo): encontrado = true
	hay_efectos = not activos.is_empty()
	animaciones.preparar(m,activos)
	if visible and clase!="" and not encontrado: seleccionar("",{})

func aplicar(efecto: String) -> void:
	if areas.herramienta.selected>0 and COLORES.has(efecto):
		areas.pincel = efecto
		refrescar()
		return
	if clase=="": return
	if clase=="areas" and efecto=="":
		areas.retirar(objetivo)
		return
	var paso: Dictionary = m.edicion.preparar(clase,objetivo) if clase in ["entorno","areas","puertas","cofres"] else {}
	if efecto=="": objetivo.erase(CAMPO)
	elif COLORES.has(efecto): objetivo[CAMPO] = efecto
	else: return
	m.edicion.registrar(paso)
	refrescar()
	m.marcar()

func nueva_puerta() -> void:
	if not visible: abrir()
	seleccionar("",{})
	if puertas().size()>=m.Luz.MAX_PUERTAS:
		m.aviso.text = "Máximo de 16 puertas por mapa."
		return
	colocar = true
	refrescar()

func alternar() -> void:
	if clase!="puertas": return
	if objetivo.bloqueada:
		m.aviso.text = "Puerta con llave. Desbloqueala en Efectos."
		return
	objetivo.abierta = not objetivo.abierta
	if objetivo.abierta: m.eventos.disparar("Abrir puerta",objetivo.get("evento_id",""),m.elegido)
	refrescar()
	m.marcar()

func bloquear() -> void:
	if clase!="puertas" or objetivo.abierta: return
	var paso: Dictionary = m.edicion.preparar("puertas",objetivo)
	objetivo.bloqueada = not objetivo.bloqueada
	m.edicion.registrar(paso)
	refrescar()
	m.marcar()

func retirar() -> void:
	if clase!="puertas": return
	var paso: Dictionary = m.edicion.preparar("puertas",objetivo)
	for i in puertas().size():
		if is_same(puertas()[i],objetivo):
			puertas().remove_at(i)
			break
	m.edicion.registrar(paso)
	seleccionar("",{})
	m.marcar()

func extremos(p: Dictionary) -> PackedVector2Array:
	var t: Vector4 = m.luz.muro(p.tramo)
	return PackedVector2Array([Vector2(t.x,t.y),Vector2(t.z,t.w)])

func buscar_puerta(pos: Vector2) -> Dictionary:
	for i in range(puertas().size()-1,-1,-1):
		var p: Dictionary = puertas()[i]
		var ab := extremos(p)
		var a: Vector2 = m.origen+ab[0]*m.factor()
		var b: Vector2 = m.origen+ab[1]*m.factor()
		if Geometry2D.get_closest_point_to_segment(pos,a,b).distance_to(pos)<=12: return p
		if p.abierta and Geometry2D.get_closest_point_to_segment(pos,a,a+(b-a).orthogonal()).distance_to(pos)<=10: return p
	return {}

func interactuar(pos: Vector2) -> bool:
	var p := buscar_puerta(pos)
	if p.is_empty(): return false
	if not visible: abrir()
	seleccionar("puertas",p)
	alternar()
	return true

func ajustar_al_muro() -> void:
	var tam: Vector2 = m.dimensiones()
	var a := inicio*tam
	var b := fin*tam
	var mejor := 10.0
	for segmento in m.luz.datos.muros:
		var c := Vector2(segmento[0],segmento[1])*tam
		var d := Vector2(segmento[2],segmento[3])*tam
		if c==d: continue
		var u := Geometry2D.get_closest_point_to_segment(a,c,d)
		var v := Geometry2D.get_closest_point_to_segment(b,c,d)
		var distancia := maxf(a.distance_to(u),b.distance_to(v))
		if distancia<mejor and u.distance_to(v)>=10:
			mejor = distancia
			inicio = u/tam
			fin = v/tam

func entrada(e: InputEvent) -> bool:
	if areas.entrada(e): return true
	if e is InputEventMouseMotion and trazando:
		fin = ((e.position-m.origen)/m.dimensiones()).clamp(Vector2.ZERO,Vector2.ONE)
		m.marcas.queue_redraw()
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT: return false
	var uv: Vector2 = (e.position-m.origen)/m.dimensiones()
	if not e.pressed:
		if trazando:
			trazando = false
			fin = uv.clamp(Vector2.ZERO,Vector2.ONE)
			m.marcas.queue_redraw()
			if ((fin-inicio)*m.dimensiones()).length()<10:
				m.aviso.text = "Arrastrá para definir el ancho de la puerta."
				return true
			ajustar_al_muro()
			var p := {"tramo":[inicio.x,inicio.y,fin.x,fin.y],"abierta":false,"bloqueada":true}
			var paso: Dictionary = m.edicion.preparar("puertas",p)
			if not m.luz.datos.has("puertas"): m.luz.datos.puertas = []
			puertas().append(p)
			m.edicion.registrar(paso)
			seleccionar("puertas",p)
			m.marcar()
		return true
	if not Rect2(Vector2.ZERO,Vector2.ONE).has_point(uv): return true
	if colocar:
		inicio = uv
		fin = uv
		trazando = true
		return true
	if m.capas.activa("Objetos") and e.double_click and interactuar(e.position): return true
	var superior: Dictionary = m.capas.buscar(e.position,["Superior"])
	if not superior.is_empty():
		seleccionar("entorno",superior)
		return true
	for k in ["fichas","cofres"]:
		if not m.capas.activa("Fichas" if k=="fichas" else "Objetos"): continue
		var objetos: Array = m.escena.get(k,[])
		for i in range(objetos.size()-1,-1,-1):
			if m.centro(objetos[i]).distance_to(e.position)<=m.radio():
				seleccionar(k,objetos[i])
				return true
	var p := buscar_puerta(e.position)
	if not p.is_empty() and m.capas.activa("Objetos"): seleccionar("puertas",p)
	else:
		var obj: Dictionary = m.capas.buscar(e.position,["Objetos","Fondo"])
		if not obj.is_empty(): seleccionar("entorno",obj)
		else:
			var zona := areas.buscar(e.position)
			seleccionar("areas" if not zona.is_empty() else "",zona)
	return true

func guia(lienzo: Control) -> void:
	areas.guia(lienzo)
	if not trazando: return
	var a: Vector2 = m.origen+inicio*m.dimensiones()
	var b: Vector2 = m.origen+fin*m.dimensiones()
	lienzo.draw_line(a,b,m.ORO,6,true)
	for punto in [a,b]: lienzo.draw_circle(punto,5,m.VERDE)

func dibujar_puertas(t: Control,base: Vector2,escala: float,publico: bool) -> void:
	for p in puertas():
		var ab := extremos(p)
		var centro := (ab[0]+ab[1])*0.5
		if publico and m.niebla.oculta(centro) and not m.luz.visible(centro): continue
		var a := base+ab[0]*escala
		var b := base+ab[1]*escala
		var extremo := a+(b-a).orthogonal() if p.abierta else b
		var ancho := clampf(a.distance_to(b)*0.17,6,18)
		var normal := (extremo-a).normalized().orthogonal()
		if p.abierta and not publico: t.draw_dashed_line(a,b,m.VERDE,2,5)
		t.draw_line(a,extremo,m.TINTA,ancho+4,true)
		t.draw_line(a,extremo,Color("945229"),ancho,true)
		t.draw_line(a+normal*ancho*0.32,extremo+normal*ancho*0.32,Color("e4ad67"),1.6,true)
		for u in [0.14,0.84]:
			var bisagra := a.lerp(extremo,u)
			t.draw_line(bisagra-normal*ancho*0.5,bisagra+normal*ancho*0.5,Color("343340"),3,true)
		for punto in [a,b]:
			t.draw_circle(punto,ancho*0.66,m.TINTA)
			t.draw_circle(punto,ancho*0.38,m.ORO)
		var medio := (a+extremo)*0.5
		if p.bloqueada and not publico:
			t.draw_circle(medio,7,m.ORO)
			t.draw_circle(medio,2.5,m.TINTA)
			t.draw_line(medio,medio+Vector2(0,4),m.TINTA,2)
		dibujar(t,p,medio,maxf(ancho,medio.distance_to(a)*0.65),publico)

func animar(delta: float) -> void:
	if not hay_efectos or m.ui.reducido.button_pressed or not animaciones.avanzar(delta): return
	m.tablero.queue_redraw()
	if is_instance_valid(m.pantalla) and not m.pausa.button_pressed: m.pantalla.queue_redraw()

func textura(efecto: String) -> Texture2D:
	return animaciones.textura(COLORES.keys().find(efecto))

func dibujar(t: Control,obj: Dictionary,p: Vector2,r: float,publico: bool) -> void:
	if not publico and visible and is_same(obj,objetivo):
		t.draw_arc(p,r+12,0,TAU,52,m.VERDE,2,true)
	if not obj.has(CAMPO): return
	var efecto: String = obj[CAMPO]
	var tex := textura(efecto)
	if not tex: return
	var alcance := maxf(18,r*1.65+5)
	var medida := Vector2.ONE*alcance
	var opacidad := .66 if obj.has("capa") else .96
	t.draw_texture_rect(tex,Rect2(p-medida,medida*2),false,Color(1,1,1,opacidad))
