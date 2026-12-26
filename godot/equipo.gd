extends RefCounted

# Dados, tipo de daño, atributo, dados a dos manos (igual si son obligatorias).
const ARMAS := {
	"espada_larga":["Espada larga","1d8",10,"fue","1d10"],
	"hacha_gigante":["Hacha gigante","1d12",10,"fue","1d12"],
	"baston_arcano":["Bastón arcano","1d6",12,"fue","1d8"],
	"hacha":["Hacha","1d10",10,"fue",""],
	"maza":["Maza rectangular","1d10",12,"fue",""],
	"cadena":["Cadena pinchos","1d6",11,"fue",""],
	"daga":["Daga","1d4",11,"agil",""],
	"arco":["Arco largo","1d8",11,"dex","1d8"]
}
# CA y límite al modificador de destreza. -1 ignora la destreza.
const ARMADURAS := {
	"cuero":["Cuero",11,10],"tachonado":["Cuero tachonado",12,10],
	"escamas":["Cota de escamas",14,2],"coraza":["Coraza",14,2],
	"malla":["Cota de malla",16,-1],"placas":["Placas",18,-1]
}
const NOMBRES := {"arma":"Arma","proteccion":"Armadura","escudo":"Escudo"}
const T = preload("res://reliquias.gd")
const USOS := {
	"cristal_azul":["Cristal brillante de escarcha",6,"Estallido de hielo"],
	"amatista":["Amatista astral",1,"Proyectil mágico"],
	"sol":["Piedra solar",0,"Bola de fuego"],
	"esmeralda":["Cristal de savia",2,"Curar heridas"],
	"varita":["Varita de la tormenta",5,"Relámpago"],
	"pocion_luz":["Poción de luz lunar",2,"6d4+6 PG · luz"],
	"pocion_verde":["Elixir de luciérnagas",2,"4d4+4 PG · antídoto"],
	"pocion":["Poción de curación",2,"2d4+2 PG"],
	"pocion_mayor":["Poción de curación mayor",2,"4d4+4 PG"],
	"capa":["Capa de invisibilidad",-1,"1 hora · reutilizable"],
	"pergamino_fuego":["Pergamino de bola de fuego",0,"8d6 · área"],
	"pergamino_proyectil":["Pergamino de proyectil mágico",1,"3d4+3"],
	"pergamino_curar":["Pergamino de curar heridas",2,"1d8 PG"],
	"pergamino_manos":["Pergamino de manos ardientes",4,"3d6 · cono"],
	"pergamino_rayo":["Pergamino de relámpago",5,"8d6 · línea"],
	"pergamino_bendicion":["Pergamino de bendición",10,"Concentración"],
	"pergamino_acelerar":["Pergamino de acelerar",11,"Concentración"]
}

static func buscar(f: Dictionary,id: String) -> int:
	var items = f.get("hoja",{}).get("items",[])
	for i in items.size():
		if items[i].size()==3 and items[i][2]==id and items[i][1]>0: return i
	return -1

const Reglas = preload("res://reglas.gd")

# El inventario conserva la versión entregada aunque se modifique la plantilla.
static func plantilla(id: String) -> Dictionary:
	if id.left(4) not in Reglas.PIEZAS or id.length()>1024 or id.substr(36,1)!=":": return {}
	var lector := JSON.new()
	if lector.parse(id.substr(37))!=OK: return {}
	var d = lector.data
	if not Reglas.validar({id.left(36):d}): return {}
	return d

static func catalogo() -> Array:
	return ARMAS.keys()+ARMADURAS.keys()+["escudo"]+USOS.keys()+T.DATOS.keys().filter(func(id): return id not in USOS)

static func detalle(id: String) -> String:
	if id in T.DATOS: return T.detalle(id)
	var d := plantilla(id)
	if d.is_empty(): return ""
	match id.left(4):
		"arm_":
			var uso: String = ["Una mano","Dos manos","Versátil "+d.alternativo][int(d.manos)]
			return "%s · %s · %s · %s · bono +%d"%[d.dados,preload("res://recursos.gd").TIPOS[int(d.tipo)],uso,["FUE","DES","FUE o DES"][int(d.atributo)],d.bono]
		"pro_": return "CA %d"%d.ca+[" + DES"," + DES (máx. 2)"," sin DES"][int(d.destreza)]
		"esc_": return "Escudo · +%d CA"%d.defensa
	return ""

static func arma(id: String) -> Array:
	if id in ARMAS: return ARMAS[id]
	var d := plantilla(id)
	if d.is_empty() or not id.begins_with("arm_"): return ["Golpe desarmado","1d4",12,"fue","",0]
	var doble = d.dados if d.manos==1 else d.alternativo
	return [d.nombre,d.dados,int(d.tipo),["fue","dex","agil"][int(d.atributo)],doble,int(d.bono)]

static func tipo(id: String) -> String:
	if id in T.DATOS: return T.DATOS[id][4]
	if id in USOS or (id.begins_with("obj_") and id.length()==36 and id.substr(4).is_valid_hex_number()): return "uso"
	if not plantilla(id).is_empty():
		return {"arm_":"arma","pro_":"proteccion","esc_":"escudo"}[id.left(4)]
	if id in ARMAS: return "arma"
	if id in ARMADURAS: return "proteccion"
	return "escudo" if id=="escudo" else ""

static func nombre(id: String) -> String:
	if id in T.DATOS: return T.DATOS[id][0]
	if id in USOS: return USOS[id][0]
	if id in ARMAS: return ARMAS[id][0]
	if id in ARMADURAS: return ARMADURAS[id][0]
	return "Escudo" if id=="escudo" else plantilla(id).get("nombre","")

static func identificar(texto: String) -> String:
	for id in catalogo():
		if nombre(id).nocasecmp_to(texto.strip_edges())==0: return id
	return ""

static func obligatorio(id: String) -> bool:
	var a := arma(id)
	return a[1]==a[4]

static func inicial(h: Dictionary) -> Dictionary:
	var id := identificar(h.armadura)
	if not id in ARMADURAS: id = ""
	return {"arma":"","proteccion":id,"escudo":"","doble":false,"original":true,
		"manual":id=="" and not h.armadura.begins_with("Sin armadura"),"barbaro":h.armadura.contains("DEX + CON")}

static func valido(h: Dictionary) -> bool:
	var ids := []
	for a in h.items:
		if a.size()==3:
			if not a[2] is String or tipo(a[2])=="": return false
			ids.append(a[2])
	if not h.has("equipo"): return ids.all(func(id): return tipo(id)=="uso" or tipo(id) in T.RANURAS)
	var e = h.equipo
	if not e is Dictionary: return false
	for k in ["doble","original","manual","barbaro"]:
		if not e.get(k) is bool: return false
	for k in NOMBRES:
		if not e.get(k) is String: return false
		if e[k]!="" and (tipo(e[k])!=k or not e[k] in ids): return false
	for k in T.RANURAS:
		var id = e.get(k,"")
		if not id is String or (id!="" and (tipo(id)!=k or id not in ids)): return false
	if T.vinculados(e)>3: return false
	if e.arma!="" and e.original: return false
	if obligatorio(e.arma) and not e.doble: return false
	if e.doble and (e.escudo!="" or e.arma=="" or arma(e.arma)[4]==""): return false
	return not (e.manual and e.proteccion!="")

static func modif(n: float) -> int:
	return floori((n-10)/2.0)

static func ca(h: Dictionary) -> int:
	if not h.has("equipo"): return int(h.ac)
	var e = h.equipo
	var dex := modif(T.atributo(h,"dex"))
	var base := int(h.ac)
	if e.proteccion!="":
		var a = ARMADURAS.get(e.proteccion)
		if a==null:
			var d := plantilla(e.proteccion)
			a = [d.nombre,int(d.ca),[10,2,-1][int(d.destreza)]]
		base = int(a[1])+(0 if a[2]<0 else mini(dex,a[2]))
	elif not e.manual:
		base = 10+dex+(modif(T.atributo(h,"con")) if e.barbaro else 0)
	return base+T.bono(h,"ca")+(int(plantilla(e.escudo).get("defensa",2)) if e.escudo!="" else 0)

static func ataques(h: Dictionary, originales: Array) -> Array:
	if not h.has("equipo"): return originales
	var e = h.equipo
	if e.original:
		if e.escudo=="": return originales
		return originales.filter(func(a): return not obligatorio(identificar(a.nombre)))
	var a := arma(e.arma)
	var atributo := maxi(T.atributo(h,"fue"),T.atributo(h,"dex")) if a[3]=="agil" else T.atributo(h,a[3])
	var mod := modif(atributo)+(int(a[5]) if a.size()>5 else 0)
	var dado: String = a[4] if e.doble else a[1]
	var lista := [{"nombre":a[0],"bono":2+floori((h.nivel-1)/4.0)+mod,
		"dano":dado+("%+d"%mod if mod else ""),"tipo":a[2]}]
	for otro in originales:
		if otro.nombre=="Fire bolt": lista.append(otro)
	return lista
