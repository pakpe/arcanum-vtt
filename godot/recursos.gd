extends RefCounted

const TIPOS := ["Fuego","Frío","Relámpago","Fuerza","Necrótico","Radiante","Ácido","Veneno","Psíquico","Trueno","Cortante","Perforante","Contundente"]
const DEFENSAS := ["Normal","Resistencia","Inmunidad","Vulnerabilidad"]
const NIVELES := [3,1,1,0,1,3,2,0,0,0,1,3]
const ELEMENTOS := [0,3,5,0,0,2,1,0,5,3,5,3]
const ARMAS := {"Espada":10,"Hacha":10,"Maza rectangular":12,"Cadena pinchos":11,"Hacha gigante":10,"Golpe desarmado":12,"Baston":12,"Fire bolt":0}

static func inicial(actor: Dictionary) -> Dictionary:
	var maximos := [0,0,0,0,0,0,0,0,0]
	maximos[0] = int(actor.get("espacios_n1",0))
	return {"maximos":maximos,"actual":maximos.duplicate(),"defensas":actor.get("defensas",{}).duplicate(),"concentracion":{}}

static func entero(v: Variant, tope: int) -> bool:
	return (v is int or v is float) and v>=0 and v<=tope and int(v)==v

static func valido(r: Variant, n: int) -> bool:
	if not r is Dictionary or not r.get("gastadas",{}) is Dictionary: return false
	const MAXIMOS = preload("res://reliquias.gd").CARGAS
	for k in r.get("gastadas",{}):
		if k not in MAXIMOS or not entero(r.gastadas[k],MAXIMOS[k]): return false
	if not entero(r.get("brillo",0),10): return false
	if not r is Dictionary or not r.get("defensas") is Dictionary or not r.get("concentracion") is Dictionary: return false
	for k in ["maximos","actual"]:
		if not r.get(k) is Array or r[k].size()!=9: return false
	for j in 9:
		if not entero(r.maximos[j],99) or not entero(r.actual[j],int(r.maximos[j])): return false
	for k in r.defensas:
		if not k in TIPOS or not entero(r.defensas[k],3): return false
	var conc = r.concentracion
	if conc.is_empty(): return true
	if not conc.get("nombre") in ["Bendición","Acelerar"] or not entero(conc.get("fin"),10000099): return false
	if conc.has("duracion") and (not entero(conc.duracion,100) or conc.duracion<1): return false
	if not conc.get("objetivos") is Array or conc.objetivos.is_empty(): return false
	for j in conc.objetivos:
		if not entero(j,n-1): return false
	return true

static func preparar(f: Dictionary,actor: Dictionary) -> void:
	if not f.has("recursos"): f.recursos = inicial(actor)
	var conc = f.recursos.concentracion
	if not conc.is_empty():
		for j in conc.objetivos.size(): conc.objetivos[j] = int(conc.objetivos[j])

static func efecto(fs: Array,i: int,tipo: String) -> bool:
	for f in fs:
		var conc = f.recursos.concentracion
		if conc.get("nombre","")==tipo and i in conc.objetivos: return true
	return false

static func ajuste(dano: int, defensa: int) -> int:
	match defensa:
		1: return floori(dano/2.0)
		2: return 0
		3: return dano*2
	return dano

static func formula_nivel(indice: int,nivel: int,base: String) -> String:
	var extra := maxi(0,nivel-NIVELES[indice])
	if extra==0: return base
	match indice:
		0,5: return "%dd6"%(8+extra)
		1: return "%dd4+%d"%[3+extra,3+extra]
		2: return "%dd8"%(1+extra)
		4: return "%dd6"%(3+extra)
		6: return "%dd8"%(3+extra)
	return base

static func descanso(f: Dictionary) -> void:
	f.recursos.erase("gastadas")
	f.recursos.erase("brillo")
	f.recursos.actual = f.recursos.maximos.duplicate()
	f.recursos.concentracion.clear()
	if f.has("estado") and f.estado.agotamiento in [1,2,3,4,5]:
		f.estado.agotamiento -= 1
