extends RefCounted

# Coordenadas normalizadas sobre el mapa cenital. Solo se enlazan mapas identificados.
const MAPA := "pueblo_cenital"
const LUGARES := [
	{"nombre":"Posada El Amanecer Sanguíneo", "p":[.704,.300], "destino":"60c4792cf5a84aea", "llegada":[.50,.85]},
	{"nombre":"Herrería Puño Cerrado", "p":[.565,.259], "destino":"ac9cb5890d497d72", "llegada":[.50,.85]},
	{"nombre":"Torre de Dresden", "p":[.641,.141], "destino":"9c177646dc7607f5", "llegada":[.50,.85]},
	{"nombre":"Entrada a la Montaña", "p":[.914,.142], "destino":"", "llegada":[.50,.85]},
	{"nombre":"Molino de Joadak", "p":[.158,.200], "destino":"c70e8db8ef45c209", "llegada":[.50,.85]},
	{"nombre":"Casa del hermano mayor", "p":[.333,.233], "destino":"4139e3c4cda9b9a3", "llegada":[.50,.85]},
	{"nombre":"Casa del hermano menor", "p":[.426,.770], "destino":"2475f42df374a6be", "llegada":[.50,.85]},
	{"nombre":"Plaza del Mercado", "p":[.468,.540], "destino":"135af1a2f8907c46", "llegada":[.50,.85]},
	{"nombre":"Tienda de Renée", "p":[.461,.390], "destino":"", "llegada":[.50,.85]},
	{"nombre":"Cervecería Barbas y Barriles", "p":[.724,.700], "destino":"86bb5d6846dbc3d1", "llegada":[.50,.85]},
	{"nombre":"Muelle", "p":[.155,.620], "destino":"a07a93027ee190ad", "llegada":[.50,.20]},
	{"nombre":"Cabaña de la Boticaria", "p":[.255,.817], "destino":"630ee1aea3cac766", "llegada":[.50,.85]},
	{"nombre":"Puesto Comercial Brújula Rota", "p":[.708,.890], "destino":"", "llegada":[.50,.85]},
	{"nombre":"Guarnición Eastwatch", "p":[.939,.610], "destino":"", "llegada":[.50,.85]}
]

static func lista(m) -> Array:
	var escena: Dictionary = m.datos.get("escenas",{}).get(MAPA,{})
	if escena.has("lugares"): return escena.lugares
	var resultado := []
	for i in LUGARES.size():
		var lugar: Dictionary = LUGARES[i].duplicate(true)
		lugar.numero = i+1
		resultado.append(lugar)
	return resultado

static func editable(m) -> Array:
	var escena: Dictionary = m.datos.escenas[MAPA]
	if not escena.has("lugares"): escena.lugares = lista(m)
	return escena.lugares

static func rutas(m) -> Array:
	if m.datos.get("historia","")!=m.biblioteca.INICIAL or not m.catalogo.maps.has(MAPA): return []
	var resultado := []
	for lugar in lista(m):
		var id: String = lugar.destino
		if id=="" or not m.catalogo.maps.has(id): continue
		if m.datos.mapa!=MAPA and m.datos.mapa!=id: continue
		var ida: bool = m.datos.mapa==MAPA
		var paso := {"tipo":"Puerta","destino":id,"a":lugar.p,"b":lugar.llegada,"nombre":lugar.nombre}
		resultado.append({"paso":paso,"origen":MAPA,"destino":id if ida else MAPA,"lado":"a" if ida else "b","fijo":true,"numero":lugar.numero})
	return resultado

static func dibujar(m,t: Control,base: Vector2,escala: float,publico: bool) -> void:
	if m.datos.get("historia","")!=m.biblioteca.INICIAL: return
	var entradas := []
	if m.datos.mapa==MAPA:
		for l in lista(m):
			entradas.append({"p":l.p,"nombre":l.nombre,"numero":l.numero,"destino":l.destino})
	else:
		for ruta in rutas(m):
			entradas.append({"p":ruta.paso.b,"nombre":"Volver al pueblo","numero":0,"destino":MAPA})
	var fuente := ThemeDB.fallback_font
	for entrada in entradas:
		var p: Vector2 = base+Vector2(entrada.p[0],entrada.p[1])*m.mapa.get_size()*escala
		if publico and m.niebla.oculta(Vector2(entrada.p[0],entrada.p[1])*m.mapa.get_size()): continue
		var disponible: bool = entrada.destino!="" and m.viajes.disponible(entrada.destino)
		var color: Color = m.ORO if disponible else Color("a9a199")
		t.draw_circle(p,10,Color("17212be8"))
		t.draw_arc(p,10,0,TAU,32,color,2,true)
		var numero := str(int(entrada.numero)) if entrada.numero>0 else "↶"
		t.draw_string(fuente,p+Vector2(-10,4),numero,HORIZONTAL_ALIGNMENT_CENTER,20,11,color)
		var nombre: String = entrada.nombre
		var ancho := fuente.get_string_size(nombre,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x+12
		var rect := Rect2(p+Vector2(-ancho*.5,12),Vector2(ancho,17))
		t.draw_rect(rect,Color("111925db"))
		t.draw_string(fuente,rect.position+Vector2(6,12),nombre,HORIZONTAL_ALIGNMENT_LEFT,-1,11,color)

static func activar(m,pos: Vector2,grupo: bool) -> bool:
	if m.datos.get("historia","")!=m.biblioteca.INICIAL: return false
	var opciones := []
	if m.datos.mapa==MAPA:
		for lugar in lista(m): opciones.append({"p":lugar.p,"destino":lugar.destino,"llegada":lugar.llegada,"nombre":lugar.nombre})
	else:
		for ruta in rutas(m): opciones.append({"p":ruta.paso.b,"destino":MAPA,"llegada":ruta.paso.a,"nombre":"Volver al pueblo"})
	for opcion in opciones:
		var punto: Vector2 = m.origen+Vector2(opcion.p[0],opcion.p[1])*m.dimensiones()
		var ancho := ThemeDB.fallback_font.get_string_size(opcion.nombre,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x+12
		var etiqueta := Rect2(punto+Vector2(-ancho*.5,12),Vector2(ancho,17))
		if punto.distance_to(pos)>12 and not etiqueta.has_point(pos): continue
		if opcion.destino=="":
			m.aviso.text = opcion.nombre+" · Todavía no tiene un mapa vinculado."
			return true
		if not m.viajes.disponible(opcion.destino):
			m.aviso.text = opcion.nombre+" · El mapa no está disponible o está archivado."
			return true
		if not grupo:
			m.viajes.indices.clear()
			if m.elegido>=0: m.viajes.indices.append(m.elegido)
		if m.viajes.indices.is_empty():
			m.abrir(opcion.destino)
			return true
		m.viajes.viajar(opcion.destino,opcion.llegada)
		return true
	return false
