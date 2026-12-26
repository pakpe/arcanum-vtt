extends RefCounted

const RANURAS := {"anillo":"Anillo","amuleto":"Amuleto","botas":"Botas","guantes":"Guantes","casco":"Casco","manto":"Capa"}
const CALIDADES := ["Común","Poco común","Raro","Muy raro","Legendario"]
const COLORES := ["dde3ec","80e3af","85c8ff","d1a1ff","ffcb73"]
const CURAS := {"pocion":"2d4+2","pocion_mayor":"4d4+4","pocion_luz":"6d4+6","pocion_verde":"4d4+4"}
const CARGAS := {"cristal_azul":3,"amatista":2,"sol":1,"esmeralda":2,"varita":3}
const VINCULO := ["anillo_zafiro","rubi","manto_violeta","anillo_sangre"]
# Cada registro corresponde a una celda del atlas, de izquierda a derecha.
# Nombre, rareza, oro, kilogramos, ranura, descripción y modificadores.
const DATOS := {
	"cristal_azul":["Cristal brillante de escarcha",2,180,0.2,"uso","Estallido de hielo · 3d8 de frío en un cuadrado.",{}],
	"amatista":["Amatista astral",2,240,0.15,"uso","Proyectil mágico · 3d4+3 de fuerza.",{}],
	"sol":["Piedra solar",3,480,0.2,"uso","Bola de fuego · 8d6 de fuego en un círculo.",{}],
	"esmeralda":["Cristal de savia",1,140,0.1,"uso","Curar heridas · recupera 1d8 PG.",{}],
	"pocion":["Poción de curación",0,50,0.25,"uso","Frasco carmesí · recupera 2d4+2 PG.",{}],
	"pocion_mayor":["Poción de curación mayor",1,100,0.25,"uso","Frasco de pétalos · recupera 4d4+4 PG.",{}],
	"pocion_luz":["Poción de luz lunar",2,160,0.25,"uso","Recupera 6d4+6 PG y emite luz azul durante 10 turnos.",{}],
	"pocion_verde":["Elixir de luciérnagas",2,135,0.25,"uso","Recupera 4d4+4 PG, elimina Envenenado y brilla 5 turnos.",{}],
	"anillo_zafiro":["Anillo de las mareas",2,350,0.01,"anillo","+1 CA y resistencia al frío.",{"ca":1,"Frío":1}],
	"rubi":["Amuleto del corazón ígneo",3,650,0.1,"amuleto","+2 Constitución y resistencia al fuego.",{"con":2,"Fuego":1}],
	"botas_aladas":["Botas del alba",2,320,1.0,"botas","+2 Destreza y +2 iniciativa.",{"dex":2,"iniciativa":2}],
	"guantes_titan":["Guantes de titán",2,340,1.5,"guantes","+2 Fuerza.",{"fue":2}],
	"yelmo":["Yelmo del centinela",3,520,2.0,"casco","+1 CA y +1 a las salvaciones.",{"ca":1,"salva":1}],
	"manto_violeta":["Capa de la aurora",4,1200,0.8,"manto","Inmunidad al veneno y +1 a las salvaciones.",{"Veneno":2,"salva":1}],
	"anillo_sangre":["Anillo de sangre",3,400,0.01,"anillo","Maldito · +2 CA y −2 a las salvaciones. El mercader rompe el vínculo por 50 oro.",{"ca":2,"salva":-2}],
	"varita":["Varita de la tormenta",3,750,0.5,"uso","Relámpago · 8d6 en línea.",{}]
}

static func detalle(id: String) -> String:
	var d = DATOS[id]
	var extra := ""
	if id in CARGAS: extra = " · %d cargas por portador y descanso largo"%CARGAS[id]
	elif id in VINCULO: extra = " · Vinculación al equipar"
	elif d[4]=="uso": extra = " · Consumible"
	return "%s · %s · %d oro · %s kg%s\n%s"%[CALIDADES[d[1]],RANURAS.get(d[4],"Uso"),d[2],str(d[3]),extra,d[5]]

static func icono(id: String) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = load("res://assets/reliquias.png")
	var i := DATOS.keys().find(id)
	var lado := atlas.atlas.get_width()/4.0
	atlas.region = Rect2((i%4)*lado,floori(i/4.0)*lado,lado,lado)
	atlas.filter_clip = true
	return atlas

static func boton(b: Button,id: String,lado: int) -> void:
	b.icon = icono(id)
	b.expand_icon = true
	b.custom_minimum_size.y = lado+12
	b.add_theme_constant_override("icon_max_width",lado)
	b.add_theme_color_override("font_color",Color(COLORES[DATOS[id][1]]))
	b.tooltip_text = DATOS[id][0]+"\n"+detalle(id)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

static func bono(h: Dictionary,clave: String) -> int:
	var e: Dictionary = h.get("equipo",{})
	var suma := 0
	for k in RANURAS:
		var id: String = e.get(k,"")
		if id in DATOS: suma+=int(DATOS[id][6].get(clave,0))
	return suma

static func atributo(h: Dictionary,k: String) -> int:
	return int(h[k])+bono(h,k)

static func vinculados(e: Dictionary) -> int:
	var n := 0
	for k in RANURAS:
		if e.get(k,"") in VINCULO: n+=1
	return n

static func cargas(f: Dictionary,id: String) -> int:
	return CARGAS[id]-int(f.get("recursos",{}).get("gastadas",{}).get(id,0))

static func elegir(rng: RandomNumberGenerator) -> String:
	var bolsa := []
	for id in DATOS:
		for j in [30,15,7,3,1][DATOS[id][1]]: bolsa.append(id)
	return bolsa[rng.randi_range(0,bolsa.size()-1)]
