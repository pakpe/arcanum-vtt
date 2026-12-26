extends RefCounted

const NOMBRES := {
	"blinded":"Cegado", "charmed":"Hechizado", "deafened":"Ensordecido",
	"frightened":"Asustado", "grappled":"Agarrado", "incapacitated":"Incapacitado",
	"invisible":"Invisible", "paralyzed":"Paralizado", "petrified":"Petrificado",
	"poisoned":"Envenenado", "prone":"Derribado", "restrained":"Apresado",
	"stunned":"Aturdido", "unconscious":"Inconsciente"
}
const R = preload("res://recursos.gd")

static func revelar_capa(f: Dictionary) -> void:
	if f.estado.erase("capa"): f.estado.condiciones.erase("invisible")

static func nuevo() -> Dictionary:
	return {"condiciones":{},"agotamiento":0,"exitos":0,"fallos":0,"ultima":0,"fin":0,"origen":-1}

static func valido(e: Variant, pg: int, cantidad: int) -> bool:
	if not e is Dictionary or not e.get("condiciones") is Dictionary: return false
	if e.has("capa") and (e.capa!=true or not e.condiciones.has("invisible")): return false
	for k in e.condiciones:
		if not NOMBRES.has(k) or not R.entero(e.condiciones[k],999): return false
	for k in ["exitos","fallos"]:
		if not R.entero(e.get(k),3) or (pg>0 and e[k]!=0): return false
	if e.exitos==3 and e.fallos!=0 or e.fallos==3 and e.exitos!=0: return false
	if not R.entero(e.get("agotamiento"),6) or not R.entero(e.get("ultima"),9999999): return false
	if not R.entero(e.get("fin"),9999999): return false
	if e.agotamiento==6 and e.fallos!=3: return false
	return e.get("origen")==-1 or R.entero(e.get("origen"),cantidad-1)

static func tiene(f: Dictionary,k: String) -> bool:
	return f.estado.condiciones.has(k) or (k=="unconscious" and f.pg==0)

static func alguno(f: Dictionary,claves: Array) -> bool:
	for k in claves:
		if tiene(f,k): return true
	return false

static func incapaz(f: Dictionary) -> bool:
	return alguno(f,["incapacitated","paralyzed","petrified","stunned","unconscious"])

static func inmovil(f: Dictionary) -> bool:
	return alguno(f,["grappled","restrained","paralyzed","petrified","stunned","unconscious"]) or f.estado.agotamiento>=5

static func muerto(f: Dictionary) -> bool:
	return f.estado.fallos==3

static func resumen(f: Dictionary) -> String:
	if muerto(f): return "Muerto"
	if f.pg==0:
		if f.estado.exitos==3: return "Estable"
		return "0 PG · %d éx. / %d fall."%[f.estado.exitos,f.estado.fallos]
	var etiquetas := PackedStringArray()
	for k in f.estado.condiciones: etiquetas.append(NOMBRES[k])
	if f.estado.agotamiento>0: etiquetas.append("Agotamiento %d"%f.estado.agotamiento)
	return ", ".join(etiquetas)

static func maximo(f: Dictionary,hp: int) -> int:
	return maxi(1,floori(hp/2.0)) if f.estado.agotamiento>=4 else hp

static func curar(f: Dictionary,cantidad: int,limite: int) -> void:
	if muerto(f) or cantidad<=0: return
	f.pg = maxi(int(f.pg),mini(maximo(f,limite),int(f.pg)+cantidad))
	if f.pg>0:
		f.estado.exitos = 0
		f.estado.fallos = 0

static func marcar(f: Dictionary,exito: bool,n := 1) -> void:
	if f.pg>0 or muerto(f): return
	var e = f.estado
	if exito:
		e.exitos = mini(3,int(e.exitos)+n)
		if e.exitos==3: e.fallos = 0
	else:
		if e.exitos==3: e.exitos = 0
		e.fallos = mini(3,int(e.fallos)+n)
		if e.fallos==3: e.exitos = 0

static func salvacion(f: Dictionary,dado: int,bono: int) -> void:
	if f.pg>0 or muerto(f) or f.estado.exitos==3: return
	if dado==20: curar(f,1,1)
	elif dado==1: marcar(f,false,2)
	else: marcar(f,dado+bono>=10)

static func fin_turno(c) -> void:
	var i: int = c.activo()
	if i<0: return
	var e = c.escena.fichas[i].estado
	if e.fin>=c.datos.ronda: return
	e.fin = c.datos.ronda
	var recursos = c.escena.fichas[i].recursos
	if recursos.get("brillo",0)>0: recursos.brillo-=1
	for k in e.condiciones.keys():
		if e.condiciones[k]==0: continue
		e.condiciones[k]-=1
		if e.condiciones[k]==0:
			e.condiciones.erase(k)
			if k=="invisible": e.erase("capa")
			if k=="charmed": e.origen = -1
			c.anotar(c.nombre(i)+" · Termina "+NOMBRES[k])

static func turno(c) -> void:
	var i: int = c.activo()
	if i<0: return
	var f = c.escena.fichas[i]
	var e = f.estado
	# Retroceder o recargar nunca repite el inicio de un turno ya procesado.
	if e.ultima>=c.datos.ronda: return
	e.ultima = c.datos.ronda
	if f.pg>0 or muerto(f) or e.exitos==3: return
	var dado: int = c.rng.randi_range(1,20)
	var texto := str(dado)
	if e.agotamiento>=3:
		var otro: int = c.rng.randi_range(1,20)
		texto += "/%d"%otro
		dado = mini(dado,otro)
	var bono: int = c.bendicion(i)+preload("res://reliquias.gd").bono(f.get("hoja",{}),"salva")
	salvacion(f,dado,bono)
	var resultado := "20 natural · recupera 1 PG" if dado==20 else resumen(f)
	c.anotar("%s · Salvación de muerte\nd20: %s %+d vs 10 · %s"%[c.nombre(i),texto,bono,resultado])

static func modo_ataque(a: Dictionary,b: Dictionary,modo: int,cerca: bool) -> int:
	var ventaja := modo==1 or tiene(a,"invisible") or alguno(b,["blinded","paralyzed","petrified","restrained","stunned","unconscious"]) or (cerca and tiene(b,"prone"))
	var desventaja: bool = modo==2 or a.estado.agotamiento>=3 or alguno(a,["blinded","frightened","poisoned","prone","restrained"]) or tiene(b,"invisible") or (not cerca and tiene(b,"prone"))
	return 0 if ventaja==desventaja else 1 if ventaja else 2

static func falla_salvacion(f: Dictionary,regla: int) -> bool:
	return regla in [2,4] and alguno(f,["paralyzed","petrified","stunned","unconscious"])

