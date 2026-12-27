extends VBoxContainer

const DISPARADORES := ["Manual", "Entrar al mapa", "Entrar en zona", "Abrir puerta", "Abrir cofre", "Ronda", "Derrotar jefe"]
const ACCIONES := ["Encender luces", "Apagar luces", "Alternar luces", "Reproducir efecto", "Revelar zona", "Mostrar ilustración", "Activar trampa", "Desplegar refuerzos", "Desbloquear puerta", "Desbloquear salida"]
var m
var nombre := LineEdit.new()
var disparador := preload("res://botones_opcion.gd").new()
var accion := preload("res://botones_opcion.gd").new()
var origen := OptionButton.new()
var destino := OptionButton.new()
var numero := SpinBox.new()
var valor := SpinBox.new()
var repetir := CheckBox.new()
var lista := VBoxContainer.new()
var area := []
var dibujando := false
var anterior := {}
var ultimo_mapa := ""
var ejecutando := false
var editando = null

static func valido(e: Dictionary) -> bool:
	var eventos = e.get("eventos",[])
	if not eventos is Array or eventos.size()>100: return false
	for v in eventos:
		if not v is Dictionary or not v.get("nombre") is String or v.nombre.strip_edges()=="" or v.nombre.length()>80: return false
		if v.get("disparador") not in DISPARADORES or v.get("accion") not in ACCIONES: return false
		for k in ["origen","destino"]:
			if not v.get(k) is String or v[k].length()>200: return false
		for k in ["repetir","suspendido","ejecutado"]:
			if not v.get(k) is bool: return false
		if not preload("res://combate.gd").entero(v.get("numero"),1,9999): return false
		if not preload("res://combate.gd").entero(v.get("valor",v.numero),1,9999): return false
		if not preload("res://combate.gd").entero(v.get("ultima_ronda",0),0,9999999): return false
		if not v.get("area") is Array or v.area.size()!=4: return false
		for p in v.area:
			if not (p is float or p is int) or not is_finite(p) or p<0 or p>1: return false
	return true

func construir(mesa) -> void:
	m = mesa
	hide()
	add_theme_constant_override("separation",6)
	m.ui.ayuda(self,"Configurá eventos de este mapa. Las zonas se definen con dos clics. Las trampas de puertas y cofres afectan a la ficha seleccionada.")
	nombre.placeholder_text = "Nombre del evento"
	nombre.max_length = 80
	add_child(nombre)
	for s in DISPARADORES: disparador.add_item(s)
	disparador.plegable(self,"Cuando suceda")
	disparador.item_selected.connect(func(_i): opciones())
	add_child(origen)
	var zona = m.ui.columnas(self,2)
	m.ui.etiqueta(zona,"Zona del mapa",14,m.ORO)
	var definir = m.boton(zona,"Definir",func(): dibujando=true; area.clear(); m.aviso.text="Marcá dos esquinas de la zona")
	m.expandir(definir)
	definir.tooltip_text = "Usada al entrar en una zona o revelar una zona"
	numero.min_value = 1
	numero.max_value = 9999
	numero.prefix = "Ronda"
	add_child(numero)
	valor.min_value = 1
	valor.max_value = 9999
	valor.prefix = "Daño"
	add_child(valor)
	for s in ACCIONES: accion.add_item(s)
	accion.plegable(self,"Ejecutar")
	accion.item_selected.connect(func(_i): opciones())
	add_child(destino)
	repetir.text = "Repetir cuando vuelva a ocurrir"
	add_child(repetir)
	var acciones = m.ui.columnas(self,2)
	var guardar_btn = m.boton(acciones,"Guardar",guardar)
	guardar_btn.tooltip_text = "Guardar evento"
	m.expandir(guardar_btn)
	var volver_btn = m.boton(acciones,"Volver",m.cancelar)
	volver_btn.tooltip_text = "Volver a la mesa"
	m.expandir(volver_btn)
	add_child(HSeparator.new())
	add_child(lista)

func abrir() -> void:
	m.cancelar()
	m.botin.colocar = false
	m.ui.activar(self,"eventos")
	opciones()
	refrescar()

func opciones() -> void:
	origen.clear()
	destino.clear()
	var d := disparador.selected
	if d==3: llenar_objetos(origen,m.escena.get("luz",{}).get("puertas",[]),"Puerta")
	if d==4: llenar_objetos(origen,m.escena.get("cofres",[]),"Cofre")
	if d==6: llenar_objetos(origen,m.escena.fichas,"Ficha")
	origen.visible = d in [3,4,6]
	numero.visible = d==5
	valor.visible = accion.selected==6
	match accion.selected:
		3:
			for id in m.mezcla.fuentes:
				var f = m.mezcla.fuentes[id]
				if f.categoria=="efectos" and not f.get("archivado",false): agregar(destino,f.nombre,id)
		5:
			for id in m.catalogo.arte:
				var item = m.catalogo.arte[id]
				if item.get("historia","")==m.datos.historia and item.has("uid") and not m.biblioteca.ocultos.has(id): agregar(destino,item.name,item.uid)
		8: llenar_objetos(destino,m.escena.get("luz",{}).get("puertas",[]),"Puerta")
		9:
			var conexiones: Array = m.viajes.conexiones()
			for i in conexiones.size(): agregar(destino,"Salida · "+m.catalogo.maps[conexiones[i].destino].name,str(i))
	destino.visible = accion.selected in [3,5,8,9]

func llenar_objetos(menu: OptionButton,objetos: Array,prefijo: String) -> void:
	for i in objetos.size():
		var obj: Dictionary = objetos[i]
		var titulo: String = m.combate.nombre(i) if prefijo=="Ficha" else obj.get("nombre",prefijo+" "+str(i+1))
		agregar(menu,titulo,str(i))

func agregar(menu: OptionButton,texto: String,id: String) -> void:
	menu.add_item(texto)
	menu.set_item_metadata(menu.item_count-1,id)

func identidad(obj: Dictionary) -> String:
	if not obj.has("evento_id"): obj.evento_id = Crypto.new().generate_random_bytes(16).hex_encode()
	return obj.evento_id

func guardar() -> void:
	if nombre.text.strip_edges()=="":
		m.aviso.text = "Escribí un nombre para el evento."
		return
	if origen.visible and origen.selected<0 or destino.visible and destino.selected<0:
		m.aviso.text = "Falta el elemento del evento."
		return
	if (disparador.selected==2 or accion.selected==4) and area.size()!=4:
		m.aviso.text = "Definí la zona con dos clics en el mapa."
		return
	if not m.escena.has("eventos"): m.escena.eventos = []
	if m.escena.eventos.size()>=100 and editando==null: return
	var fuente := ""
	if origen.visible:
		var objetos: Array = m.escena.fichas if disparador.selected==6 else m.escena.get("cofres",[]) if disparador.selected==4 else m.luz.datos.get("puertas",[])
		fuente = identidad(objetos[int(origen.get_selected_metadata())])
	var objetivo := ""
	if destino.visible:
		objetivo = str(destino.get_selected_metadata())
		if accion.selected==8: objetivo = identidad(m.luz.datos.puertas[int(objetivo)])
		if accion.selected==9: objetivo = identidad(m.viajes.conexiones()[int(objetivo)].paso)
	var v := {"nombre":nombre.text.strip_edges(),"disparador":DISPARADORES[disparador.selected],"accion":ACCIONES[accion.selected],"origen":fuente,"destino":objetivo,"numero":int(numero.value),"valor":int(valor.value),"area":area.duplicate() if area.size()==4 else [0.0,0.0,0.0,0.0],"repetir":repetir.button_pressed,"suspendido":false,"ejecutado":false}
	if editando!=null:
		var indice: int = m.escena.eventos.find(editando)
		if indice>=0: m.escena.eventos[indice] = v
	else: m.escena.eventos.append(v)
	editando = null
	anterior.clear()
	nombre.clear()
	area.clear()
	m.marcar()
	refrescar()

func refrescar() -> void:
	for c in lista.get_children():
		lista.remove_child(c)
		c.queue_free()
	for v in m.escena.get("eventos",[]):
		var acciones = m.ui.columnas(lista,2)
		var b: Button = m.boton(acciones,v.nombre,func(): ejecutar(v,m.elegido))
		m.expandir(b)
		b.clip_text = true
		b.tooltip_text = v.disparador+" → "+v.accion+(" · ejecutado" if v.ejecutado else "")
		m.expandir(m.boton(acciones,"Editar",editar.bind(v)))
		m.expandir(m.boton(acciones,"Reanudar" if v.suspendido else "Pausar",pausar.bind(v)))
		m.expandir(m.boton(acciones,"×",quitar.bind(v)))

func pausar(v: Dictionary) -> void:
	v.suspendido = not v.suspendido
	m.marcar()
	refrescar()

func editar(v: Dictionary) -> void:
	editando = v
	nombre.text = v.nombre
	disparador.select(DISPARADORES.find(v.disparador))
	accion.select(ACCIONES.find(v.accion))
	numero.value = v.numero
	valor.value = v.get("valor",v.numero)
	repetir.button_pressed = v.repetir
	area = v.area.duplicate()
	opciones()
	for i in origen.item_count:
		var objetos: Array = m.escena.fichas if disparador.selected==6 else m.escena.get("cofres",[]) if disparador.selected==4 else m.luz.datos.get("puertas",[])
		if objetos[int(origen.get_item_metadata(i))].get("evento_id","")==v.origen: origen.select(i)
	for i in destino.item_count:
		var id: String = str(destino.get_item_metadata(i))
		if accion.selected==8: id = m.luz.datos.puertas[int(id)].get("evento_id","")
		if accion.selected==9: id = m.viajes.conexiones()[int(id)].paso.get("evento_id","")
		if id==v.destino: destino.select(i)
	m.aviso.text = "Editando "+v.nombre+" · Guardar reemplaza el evento y reinicia su estado"

func quitar(v: Dictionary) -> void:
	m.preguntar("Eliminar el evento "+v.nombre,func():
		m.escena.eventos.erase(v)
		m.marcar()
		refrescar(),true)

func entrada(e: InputEvent) -> bool:
	if not dibujando: return false
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed and Rect2(m.origen,m.dimensiones()).has_point(e.position):
			var p: Vector2 = (e.position-m.origen)/m.dimensiones()
			area.append(p.x)
			area.append(p.y)
			if area.size()==4:
				dibujando = false
				m.aviso.text = "Zona definida"
			m.marcas.queue_redraw()
		return true
	return e is InputEventMouseMotion

func dibujar(t: Control) -> void:
	if area.size()<2: return
	var inicio: Vector2 = m.origen+Vector2(area[0],area[1])*m.dimensiones()
	if area.size()==2:
		t.draw_circle(inicio,5,m.ORO)
	else:
		var fin: Vector2 = m.origen+Vector2(area[2],area[3])*m.dimensiones()
		var rect := Rect2(inicio,fin-inicio).abs()
		t.draw_rect(rect,Color(m.VERDE,0.15))
		t.draw_rect(rect,m.VERDE,false,2)

func disparar(tipo: String,id := "",ficha := -1) -> void:
	if ejecutando: return
	for v in m.escena.get("eventos",[]):
		if v.disparador!=tipo: continue
		if tipo in ["Abrir puerta","Abrir cofre","Derrotar jefe"] and v.origen!=id: continue
		if tipo=="Ronda" and m.combate.datos.ronda!=v.numero: continue
		if tipo=="Ronda" and v.get("ultima_ronda",0)==m.combate.datos.ronda: continue
		ejecutar(v,ficha)

func ejecutar(v: Dictionary,ficha: int) -> void:
	if v.suspendido or (v.ejecutado and not v.repetir) or ejecutando: return
	ejecutando = true
	var ok := true
	match v.accion:
		"Encender luces", "Apagar luces", "Alternar luces":
			for l in m.luz.datos.luces:
				l.encendida = not l.encendida if v.accion=="Alternar luces" else v.accion=="Encender luces"
		"Reproducir efecto":
			if not m.mezcla.canales.efectos.disponible(v.destino): ok = false
			else: m.mezcla.canales.efectos.elegir(v.destino)
		"Revelar zona":
			var a: Array = v.area
			m.niebla.iniciar()
			m.niebla.rectangulo(Vector2(a[0],a[1])*m.mapa.get_size(),Vector2(a[2],a[3])*m.mapa.get_size(),false)
			m.niebla.confirmar()
			m.escena.niebla = m.niebla.estado
		"Mostrar ilustración":
			var ruta := ""
			for id in m.catalogo.arte:
				var item = m.catalogo.arte[id]
				if item.get("historia","")==m.datos.historia and item.get("uid","")==v.destino: ruta = id; break
			if ruta=="": ok = false
			else:
				var imagen: Image = m.biblioteca.imagen(m.catalogo.arte[ruta].path)
				if imagen==null: ok = false
				else:
					m.cronicas.publico = ""
					m.biblioteca.ilustracion = ImageTexture.create_from_image(imagen)
					m.biblioteca.archivo_activo = ruta
					if is_instance_valid(m.ventana): m.pantalla.queue_redraw()
		"Activar trampa":
			if ficha<0 or ficha>=m.escena.fichas.size(): ok = false
			else: m.combate.ultimo.clear(); m.combate.recibir(ficha,v.get("valor",v.numero),-1)
		"Desplegar refuerzos":
			if not m.escena.has("encuentro") or m.encuentros.siguiente()==0: ok = false
			else: m.encuentros.enviar(m.encuentros.siguiente())
		"Desbloquear puerta":
			ok = false
			for p in m.luz.datos.get("puertas",[]):
				if p.get("evento_id","")==v.destino: p.bloqueada = false; ok = true; break
		"Desbloquear salida":
			ok = false
			for r in m.viajes.conexiones():
				if r.paso.get("evento_id","")==v.destino: r.paso.bloqueada = false; ok = true; break
	if ok:
		v.ejecutado = true
		if v.disparador=="Ronda": v.ultima_ronda = m.combate.datos.ronda
		m.aviso.text = "Evento ejecutado · "+v.nombre
		m.marcar()
	else: m.aviso.text = "No se pudo ejecutar el evento · "+v.nombre
	ejecutando = false
	if visible: refrescar()

func observar() -> void:
	if m.escena.is_empty(): return
	if ultimo_mapa!=m.datos.mapa:
		ultimo_mapa = m.datos.mapa
		anterior.clear()
	for j in m.escena.fichas.size():
		var f = m.escena.fichas[j]
		for v in m.escena.get("eventos",[]):
			if v.disparador!="Entrar en zona": continue
			var a: Array = v.area
			var zona := Rect2(Vector2(a[0],a[1]),Vector2(a[2]-a[0],a[3]-a[1])).abs()
			var clave: String = str(j)+":"+str(m.escena.eventos.find(v))
			var dentro := zona.has_point(Vector2(f.x,f.y))
			if anterior.has(clave) and dentro and not anterior[clave]: ejecutar(v,j)
			anterior[clave] = dentro
