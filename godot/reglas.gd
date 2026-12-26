extends RefCounted

const ARCHIVO = "reglas.json"
const C = preload("res://combate.gd")
const LIMITES = {"nivel":9,"forma":4,"tam":300,"alcance":600,"regla":5,"valor":40,"tipo":12,"fx":4,"concentracion":2,"rondas":100}
const PREFIJOS := ["con_","obj_","arm_","pro_","esc_"]
const PIEZAS := {
	"arm_":["nombre","dados","tipo","atributo","manos","alternativo","bono"],
	"pro_":["nombre","ca","destreza"],
	"esc_":["nombre","defensa"]
}
const BENEFICIOS = ["Sin concentración","Bendición","Acelerar"]

static func dados_arma(valor: Variant) -> bool:
	if not valor is String or valor.length()>6: return false
	var dados := C.formula(valor)
	return not dados.is_empty() and valor=="%dd%d"%[dados[0],dados[1]]

static func pieza(prefijo: String,d: Dictionary) -> bool:
	if d.size()!=PIEZAS[prefijo].size(): return false
	for k in PIEZAS[prefijo]:
		if not d.has(k): return false
	match prefijo:
		"pro_": return C.entero(d.ca,1,30) and C.entero(d.destreza,0,2)
		"esc_": return C.entero(d.defensa,1,10)
		"arm_":
			if not dados_arma(d.dados) or not C.entero(d.tipo,0,12) or not C.entero(d.atributo,0,2): return false
			if not C.entero(d.manos,0,2) or not C.entero(d.bono,0,10): return false
			if d.manos==2: return dados_arma(d.alternativo) and d.alternativo!=d.dados
			return d.alternativo==""
	return false

static func validar(datos: Variant) -> bool:
	if not datos is Dictionary or datos.size()>200: return false
	for id in datos:
		if not id is String or id.length()!=36 or id.left(4) not in PREFIJOS or not id.substr(4).is_valid_hex_number(): return false
		var d = datos[id]
		if not d is Dictionary: return false
		if not d.get("nombre") is String or d.nombre.strip_edges()=="" or d.nombre.length()>64 or "\n" in d.nombre: return false
		if id.left(4) in PIEZAS:
			if not pieza(id.left(4),d): return false
			continue
		if d.size()!=LIMITES.size()+2: return false
		if not d.get("dados") is String or d.dados.length()>16 or C.formula(d.dados).is_empty(): return false
		for k in LIMITES:
			if not C.entero(d.get(k),-20 if k=="valor" else 0,LIMITES[k]): return false
		if d.tam<1 or d.rondas<1 or (d.regla in [2,3,4] and d.valor<1): return false
		if d.regla==1 and d.forma!=0: return false
		if id.begins_with("obj_") and d.nivel!=0: return false
	return true

static func leer(dir: String) -> Variant:
	var path := dir.path_join(ARCHIVO)
	if not FileAccess.file_exists(path): return {}
	var datos = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not validar(datos): return null
	for d in datos.values():
		for k in d:
			if d[k] is float: d[k] = int(d[k])
	return datos
