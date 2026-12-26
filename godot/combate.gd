extends RefCounted

const R = preload("res://recursos.gd")
const E = preload("res://estados.gd")
const T = preload("res://reliquias.gd")
var distancia: Callable
var al_derrotar: Callable

var escena: Dictionary
var actores: Dictionary
var datos: Dictionary
var rng := RandomNumberGenerator.new()
var ultimo := {}

static func entero(n: Variant, minimo: int, maximo: int) -> bool:
	return (n is float or n is int) and n>=minimo and n<=maximo and n==int(n)

static func valido(d: Variant, cantidad: int) -> bool:
	if not d is Dictionary or not d.get("orden") is Array or not d.get("registro") is Array: return false
	if not d.get("perfil_previo","") is String or d.get("perfil_previo","").length()>40: return false
	if not entero(d.get("ronda"),0,9999999) or not entero(d.get("turno"),0,maxi(0,d.orden.size()-1)): return false
	if d.orden.is_empty() != (d.ronda==0) or d.registro.size()>80: return false
	var vistos := {}
	for p in d.orden:
		if not p is Dictionary or not entero(p.get("i"),0,cantidad-1) or vistos.has(int(p.i)): return false
		if not entero(p.get("dado"),1,20) or not entero(p.get("mod"),-20,40): return false
		vistos[int(p.i)] = true
	for linea in d.registro:
		if not linea is String or linea.length()>1024: return false
	return true

func conectar(e: Dictionary, catalogo: Dictionary) -> void:
	escena = e
	actores = catalogo
	if not e.has("combate"):
		e.combate = {"orden":[],"ronda":0,"turno":0,"registro":[]}
	datos = e.combate
	datos.turno = int(datos.turno)
	datos.ronda = int(datos.ronda)
	for p in datos.orden: p.i = int(p.i)
	for f in escena.fichas: preparar(f)
	ultimo.clear()

func perfil(f: Dictionary) -> Dictionary:
	return f.get("hoja",actores[f.id])

func preparar(f: Dictionary) -> void:
	if not f.has("estado"): f.estado = E.nuevo()
	if not f.has("recursos") or not f.recursos.concentracion.is_empty():
		R.preparar(f,actores[f.id])
	if E.incapaz(f): f.recursos.concentracion.clear()

func ca(i: int) -> int:
	return preload("res://equipo.gd").ca(perfil(escena.fichas[i]))+(2 if R.efecto(escena.fichas,i,"Acelerar") else 0)

func bendicion(i: int) -> int:
	return rng.randi_range(1,4) if R.efecto(escena.fichas,i,"Bendición") else 0

func instantanea() -> Dictionary:
	var estados := []
	for f in escena.fichas:
		estados.append({"pg":f.pg,"recursos":f.recursos.duplicate(true),"estado":f.estado.duplicate(true)})
	return {"estados":estados}

func recibir(i: int, bruto: int, tipo: int, critico := false) -> String:
	var f = escena.fichas[i]
	var elemento: String = R.TIPOS[tipo] if tipo>=0 else "Directo"
	var defensa := int(f.recursos.defensas.get(elemento,0))
	var magia := T.bono(perfil(f),elemento)
	if magia>=2: defensa = 2
	elif magia==1 and defensa!=2: defensa = 0 if defensa==3 else 1
	if E.tiene(f,"petrified") and defensa!=2:
		defensa = 2 if elemento=="Veneno" else 1
	var neto := R.ajuste(bruto,defensa)
	var previo := int(f.pg)
	f.pg = maxi(0,int(f.pg)-neto)
	var texto := "%s%s · %d daño"%[elemento," · "+R.DEFENSAS[defensa] if defensa else "",neto]
	if neto>0 and f.pg==0 and not E.muerto(f):
		if previo==0:
			E.marcar(f,false,2 if critico else 1)
		else:
			f.estado.exitos = 0
			f.estado.fallos = 0
		texto += " · "+E.resumen(f)
		anotar(nombre(i)+" · "+E.resumen(f))
	var conc = f.recursos.concentracion
	if not conc.is_empty() and neto>0:
		if f.pg==0:
			texto += " · Pierde "+conc.nombre+" (0 PG)"
			conc.clear()
		else:
			var cd := maxi(10,floori(neto/2.0))
			var d20 := rng.randi_range(1,20)
			if f.estado.agotamiento>=3: d20 = mini(d20,rng.randi_range(1,20))
			var total := d20+floori((T.atributo(perfil(f),"con")-10)/2.0)+bendicion(i)+T.bono(perfil(f),"salva")
			texto += " · CON %d vs CD %d · %s %s"%[total,cd,"Mantiene" if total>=cd else "Pierde",conc.nombre]
			if total<cd: conc.clear()
		anotar(nombre(i)+" · "+texto)
	if previo>0 and f.pg==0 and al_derrotar.is_valid(): al_derrotar.call(f.get("evento_id",""),i)
	return texto

func caducar() -> void:
	for i in escena.fichas.size():
		var conc = escena.fichas[i].recursos.concentracion
		if not conc.is_empty() and datos.ronda>=conc.fin and (activo()==i or orden_de(i)<0):
			anotar(nombre(i)+" · Finaliza "+conc.nombre)
			conc.clear()

func activo() -> int:
	return -1 if datos.orden.is_empty() else int(datos.orden[datos.turno].i)

func nombre(i: int) -> String:
	var nombre_base = perfil(escena.fichas[i]).name
	var n := 0
	var cual := 0
	for j in escena.fichas.size():
		if perfil(escena.fichas[j]).name == nombre_base:
			n += 1
			if i==j: cual=n
	return nombre_base + (" #%d"%cual if n>1 else "")

func anotar(texto: String) -> void:
	datos.registro.push_front(texto)
	if datos.registro.size()>80: datos.registro.pop_back()

func orden_de(i: int) -> int:
	for j in datos.orden.size():
		if datos.orden[j].i==i: return j
	return -1

func agregar(i: int) -> void:
	if orden_de(i)>=0 or escena.fichas[i].get("oculto_dm",false): return
	var h := perfil(escena.fichas[i])
	var mod_dex := floori((T.atributo(h,"dex")-10)/2.0)+T.bono(h,"iniciativa")
	var dado := rng.randi_range(1,20)
	var f = escena.fichas[i]
	if f.estado.agotamiento>0 or E.alguno(f,["poisoned","frightened"]): dado = mini(dado,rng.randi_range(1,20))
	datos.orden.append({"i":i,"dado":dado,"mod":mod_dex})

func ordenar(anterior: int) -> void:
	datos.orden.sort_custom(func(a,b):
		var ta = a.dado+a.mod
		var tb = b.dado+b.mod
		return a.i<b.i if ta==tb else ta>tb)
	datos.turno = maxi(0,orden_de(anterior))

func iniciar() -> void:
	if escena.fichas.all(func(f): return f.get("oculto_dm",false)): return
	ultimo.clear()
	datos.orden.clear()
	datos.registro.clear()
	datos.ronda = 1
	for f in escena.fichas:
		f.estado.ultima = 0
		f.estado.fin = 0
		if not f.recursos.concentracion.is_empty(): f.recursos.concentracion.fin = 1+int(f.recursos.concentracion.get("duracion",10))
	for i in escena.fichas.size(): agregar(i)
	ordenar(-1)
	anotar("Ronda 1 · Empieza " + nombre(activo()))
	E.turno(self)

func terminar() -> void:
	for f in escena.fichas: f.recursos.concentracion.clear()
	ultimo.clear()
	datos.orden.clear()
	datos.ronda = 0
	datos.turno = 0
	anotar("Combate finalizado")

func avanzar(sentido: int) -> void:
	if activo()<0: return
	if datos.ronda==1 and datos.turno==0 and sentido<0: return
	if sentido>0: E.fin_turno(self)
	datos.turno += sentido
	if datos.turno>=datos.orden.size():
		datos.turno = 0
		datos.ronda += 1
	elif datos.turno<0:
		datos.turno = datos.orden.size()-1
		datos.ronda -= 1
	ultimo.clear()
	if sentido>0: caducar()
	anotar("Ronda %d · Turno de %s" % [datos.ronda,nombre(activo())])
	if sentido>0: E.turno(self)

func retirar(i: int, eliminar := false) -> void:
	ultimo.clear()
	var j := orden_de(i)
	var era_activo: bool = j>=0 and j==datos.turno
	if j>=0:
		datos.orden.remove_at(j)
		if datos.orden.is_empty(): terminar()
		elif j<datos.turno: datos.turno -= 1
		elif datos.turno>=datos.orden.size():
			datos.turno = 0
			datos.ronda += 1
	if era_activo and activo()>=0:
		caducar()
		E.turno(self)
	if eliminar:
		for f in escena.fichas:
			if f.estado.origen==i:
				f.estado.origen = -1
				f.estado.condiciones.erase("charmed")
			elif f.estado.origen>i: f.estado.origen -= 1
			var conc = f.recursos.concentracion
			if conc.is_empty(): continue
			conc.objetivos.erase(i)
			for k in conc.objetivos.size():
				if conc.objetivos[k]>i: conc.objetivos[k]-=1
			if conc.objetivos.is_empty(): conc.clear()
		for p in datos.orden:
			if p.i>i: p.i -= 1

static func formula(texto: String) -> Array:
	var re := RegEx.new()
	re.compile("^([0-9]{1,2})d([0-9]{1,3})([+-][0-9]{1,3})?$")
	var r := re.search(texto.strip_edges().to_lower().replace(" ",""))
	if r==null: return []
	var n := int(r.get_string(1))
	var caras := int(r.get_string(2))
	if n<1 or n>30 or caras<2 or caras>100: return []
	return [n,caras,int(r.get_string(3))]

func atacar(objetivo: int, arma: String, bono: int, dano: String, modo: int, lanzador := -1, tipo := -1) -> String:
	var i := activo() if lanzador<0 else lanzador
	if i<0 or objetivo==i or objetivo<0 or objetivo>=escena.fichas.size(): return "Elegí otra ficha como objetivo."
	var atacante = escena.fichas[i]
	if E.incapaz(atacante): return "Esta ficha no puede actuar."
	if E.tiene(atacante,"charmed") and atacante.estado.origen==objetivo: return "No puede atacar a quien la hechizó."
	var dados := formula(dano)
	if dados.is_empty(): return "Daño inválido. Usá 1d8+3, 2d6 o 1d4-1."
	var f = escena.fichas[objetivo]
	if E.muerto(f): return "La ficha objetivo ya murió."
	var cerca: bool = distancia.is_valid() and distancia.call(i,objetivo)<=5.01
	modo = E.modo_ataque(atacante,f,modo,cerca)
	var defensa := ca(objetivo)
	var natural := rng.randi_range(1,20)
	var tirada := str(natural)
	if modo!=0:
		var otra := rng.randi_range(1,20)
		tirada = ("Ventaja " if modo==1 else "Desventaja ") + "%d/%d"%[natural,otra]
		natural = maxi(natural,otra) if modo==1 else mini(natural,otra)
	var extra := bendicion(i)
	var total := natural+bono+extra
	if extra: tirada += " +%d Bendición"%extra
	var acierto := natural==20 or (natural!=1 and total>=defensa)
	var resultado := "Impacto" if acierto else "Fallo"
	var critico := natural==20 or (acierto and cerca and E.alguno(f,["paralyzed","unconscious"]))
	if critico: resultado = "¡Crítico!"
	if natural==1: resultado = "Pifia"
	var linea := "%s → %s · %s\nd20: %s %+d = %d vs CA %d · %s" % [nombre(i),nombre(objetivo),arma,tirada,bono,total,defensa,resultado]
	ultimo = instantanea() if acierto or atacante.estado.has("capa") else {}
	E.revelar_capa(atacante)
	if acierto:
		var suma := int(dados[2])
		var valores := PackedStringArray()
		for j in int(dados[0])*(2 if critico else 1):
			var valor := rng.randi_range(1,dados[1])
			suma += valor
			valores.append(str(valor))
		suma = maxi(0,suma)
		var previo := int(f.pg)
		var detalle := recibir(objetivo,suma,tipo if tipo>=0 else R.ARMAS.get(arma,12),critico)
		linea += "\n[%s] %+d = %d · %s · PG %d → %d" % [", ".join(valores),dados[2],suma,detalle,previo,f.pg]
	anotar(linea)
	return ""

func deshacer() -> void:
	if ultimo.is_empty(): return
	if ultimo.has("transferencia"):
		# Comprobar ambos extremos antes de modificar cualquiera de ellos.
		for cambio in ultimo.cambios:
			if cambio.ref.get(cambio.clave) != cambio.despues:
				anotar("No se pudo revertir la transferencia porque cambió el inventario o el oro.")
				ultimo.clear()
				return
		for cambio in ultimo.cambios:
			cambio.ref[cambio.clave] = cambio.antes
		anotar("Transferencia revertida · "+ultimo.transferencia)
		ultimo.clear()
		return
	if ultimo.has("inventario"):
		escena.fichas[ultimo.usuario].hoja.items = ultimo.inventario
	for i in ultimo.estados.size():
		escena.fichas[i].pg = ultimo.estados[i].pg
		escena.fichas[i].recursos = ultimo.estados[i].recursos
		escena.fichas[i].estado = ultimo.estados[i].estado
	anotar("Acción revertida · Objeto y efectos restaurados" if ultimo.has("inventario") else "Acción revertida · PG y recursos restaurados")
	ultimo.clear()

