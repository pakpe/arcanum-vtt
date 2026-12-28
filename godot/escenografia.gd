extends RefCounted

const TIPOS := ["Roble milenario","Arbusto frondoso","Mesa de roble","Silla de madera","Niebla mística"]
const ICONOS := ["arbol_antiguo","arbusto","mesa","silla","niebla_mistica"]
const TAM := [2.7,1.25,1.8,0.78,3.5]
const TABERNA := ["Mesa redonda", "Mesa cuadrada", "Mesa larga", "Taburete", "Silla de taberna", "Barril grande", "Barril pequeño", "Caja de madera", "Vela", "Jarra", "Botella", "Plato", "Chimenea", "Alfombra", "Barra", "Alambique"]
const TAM_TABERNA := [2.2,2.0,2.8,.8,.8,1.1,.8,1.0,.45,.45,.45,.45,2.0,2.4,3.0,2.0]
const NATURALEZA := ["Roble frondoso", "Árbol de copa ancha", "Árbol de copa abierta", "Árbol otoñal", "Árbol seco", "Tronco caído", "Tocón", "Arbusto denso", "Arbusto bajo", "Arbusto florido", "Pino", "Roca con musgo", "Grupo de rocas", "Muro de piedra", "Muro de madera", "Puerta de madera"]
const PUERTO := ["Tablones", "Maderas apiladas", "Tramo de muelle", "Plataforma de muelle", "Bote de remos", "Bote de pesca", "Barco de vela", "Red de pesca", "Ancla", "Cuerda enrollada", "Bolardo", "Carreta", "Pozo de piedra", "Cama", "Estantería", "Puerta doble"]
const TAM_NATURALEZA := [2.8,3.5,2.4,2.6,2.7,1.8,1.0,1.6,1.0,1.2,2.4,1.2,1.7,2.0,2.0,1.1]
const TAM_PUERTO := [1.5,1.5,2.1,2.1,2.1,2.4,4.5,1.5,1.0,.9,.9,1.8,1.8,1.8,1.5,1.6]

static func nombre(tipo: int) -> String:
	if tipo<5: return TIPOS[tipo]
	if tipo<22: return TABERNA[tipo-6]
	if tipo<38: return NATURALEZA[tipo-22]
	return PUERTO[tipo-38]

static func tamano(tipo: int) -> float:
	if tipo<5: return TAM[tipo]
	if tipo<22: return TAM_TABERNA[tipo-6]
	if tipo<38: return TAM_NATURALEZA[tipo-22]
	return TAM_PUERTO[tipo-38]
const BORDE := Color("301f18")

static func tabla(t: Control,rect: Rect2,tono: Color,semilla: int) -> void:
	t.draw_rect(rect,tono)
	t.draw_rect(rect,BORDE,false,1.2)
	for j in 3:
		var puntos := PackedVector2Array()
		for i in 11:
			var v := (j+1)*.25+.07*sin(semilla+i*.8+j*3.)
			puntos.append(rect.position+rect.size*Vector2(i*.1,v))
		t.draw_polyline(puntos,Color("542c1799"),.75,true)
	t.draw_line(rect.position+Vector2(1,1),rect.position+Vector2(rect.size.x-1,1),Color("ffca827a"),1,true)

static func mueble(t: Control,mesa: bool) -> void:
	var ancho := 94.0 if mesa else 66.0
	var marco := Rect2(-ancho/2,-29,ancho,58)
	t.draw_rect(marco.grow(4),BORDE)
	for i in 5:
		tabla(t,Rect2(-ancho/2,-29+i*11.6,ancho,11.6),Color("a25c2f").lightened(.045*(i%3)),i)
	for x in [-1,1]:
		var borde: float = ancho*.39*x
		if mesa:
			t.draw_rect(Rect2(borde-3,-32,6,64),Color("403a33"))
			t.draw_line(Vector2(borde-2,-31),Vector2(borde-2,31),Color("8f7960"),1.2)
		for y in [-24,24]:
			t.draw_circle(Vector2(borde,y),2.1,BORDE)
			t.draw_circle(Vector2(borde-.4,y-.6),1.1,Color("dbb77b"))
	if not mesa:
		for i in range(-2,3):
			t.draw_line(Vector2(i*14,-19),Vector2(i*14,-37),BORDE,6,true)
			t.draw_line(Vector2(i*14,-19),Vector2(i*14,-37),Color("dd9e52"),3,true)
		tabla(t,Rect2(-41,-42,82,15),Color("c58045"),3)
		for x in [-35,35]:
			t.draw_circle(Vector2(x,-34),7,BORDE)
			t.draw_circle(Vector2(x,-34),5,Color("d89752"))

static func follaje(t: Control,arbol: bool) -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 6141 if arbol else 293
	var sombra := Color("182c22") if arbol else Color("2a3916")
	var sol := Color("a7c459") if arbol else Color("c5cf69")
	for i in 12:
		var eje := Vector2.from_angle(i*TAU/12.)
		var fin := eje*azar.randf_range(39,50)
		if arbol:
			t.draw_line(Vector2.ZERO,fin,Color("493625"),6,true)
			t.draw_line(fin*.6,fin+eje.orthogonal()*7,Color("634b32"),2,true)
		t.draw_circle(fin*.57,azar.randf_range(14,22),sombra)
	for i in 26:
		var ang := i*2.4
		var centro := Vector2.from_angle(ang)*sqrt(1.-i/26.)*32.
		var radio := azar.randf_range(10,17)
		var tono := sombra.lerp(sol,clampf(.4-(centro.x+centro.y)*.005+azar.randf_range(-.12,.14),.1,.72))
		t.draw_circle(centro+Vector2(2,3),radio+1,Color("102015aa"))
		t.draw_circle(centro,radio,tono.darkened(.26))
		for j in 28:
			var hoja := Vector2.from_angle(azar.randf_range(0,TAU))*azar.randf_range(1,radio)
			var luz := clampf(.16-(hoja.x+hoja.y)*.019,0,.64)
			var punta := hoja.normalized()*azar.randf_range(2.4,4.1)
			var lado := punta.orthogonal()*.56
			var q := centro+hoja
			t.draw_colored_polygon(PackedVector2Array([q-punta,q+lado,q+punta,q-lado]),tono.lerp(sol,luz))
			t.draw_line(q-punta,q+punta,Color("10281655"),.38,true)
			if j%3==0: t.draw_line(centro+hoja,centro+hoja+Vector2(-2,-2),Color("e4ef9b88"),1.3,true)
		if not arbol and i%3==0: t.draw_circle(centro,2,Color("eb7653"))

static func pintar(t: Control,tipo: int) -> void:
	t.draw_set_transform(Vector2(256,256),0,Vector2.ONE*4.8)
	if tipo<2:
		t.draw_circle(Vector2(4,6),48,Color("0e14135e"))
		follaje(t,tipo==0)
	else:
		t.draw_rect(Rect2(-44,-25,98,66) if tipo==2 else Rect2(-32,-36,77,78),Color("120d1080"))
		mueble(t,tipo==2)
	t.draw_set_transform(Vector2.ZERO)
