extends RefCounted

const R = preload("res://recursos.gd")
const T = preload("res://reliquias.gd")
const E = preload("res://estados.gd")

# Nombre, plantilla, tamaño en pies, alcance, dados, resolución, efecto.
const LIBRO := [
	["Bola de fuego",1,20,150,"8d6",2,0],
	["Proyectil mágico",0,0,120,"3d4+3",0,1],
	["Curar heridas",0,0,5,"1d8",5,2],
	["Descarga de fuego",0,0,120,"1d10",1,0],
	["Manos ardientes",2,15,0,"3d6",2,0],
	["Relámpago",3,100,0,"8d6",2,3],
	["Estallido de hielo",4,15,60,"3d8",3,4],
	["Aliento de fuego",2,15,0,"2d6",2,0],
	["Segundo aliento",0,0,0,"1d10+1",5,2],
	["Habilidad personalizada",0,0,120,"1d6",0,1],
	["Bendición",0,0,30,"",0,2],
	["Acelerar",0,0,30,"",0,3]
]
const FORMAS := ["Ficha","Círculo","Cono","Línea","Cuadrado"]
const REGLAS := ["Daño directo","Ataque vs CA","DES · mitad","CON · mitad","FUE · mitad","Curación"]
const ATRIBUTOS := ["","","dex","con","fue",""]
const TONOS := [Color("ff812e"),Color("c187ff"),Color("54ffb6"),Color("76bbff"),Color("a5f6ff")]

static func poligono(forma: int, desde: Vector2, punto: Vector2, tam: float, ancho: float) -> PackedVector2Array:
	var eje := desde.direction_to(punto)
	var lado := eje.orthogonal()
	var fin := desde+eje*tam
	var vertices := PackedVector2Array()
	match forma:
		1:
			for j in 80: vertices.append(punto+Vector2.from_angle(j*TAU/80)*tam)
		2:
			if eje!=Vector2.ZERO: vertices = PackedVector2Array([desde,fin+lado*tam/2,fin-lado*tam/2])
		3:
			var h := lado*ancho/2
			if eje!=Vector2.ZERO: vertices = PackedVector2Array([desde+h,fin+h,fin-h,desde-h])
		4:
			for v in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
				vertices.append(punto+v*tam/2)
	return vertices

static func lanzar(c, emisor: int, objetivos: Array, indice: int, nivel: int, formula: String, regla: int, valor: int, tipo: int, objeto := "", personalizada := {}) -> String:
	if emisor<0 or objetivos.is_empty(): return "Faltan objetivos."
	var propia := not personalizada.is_empty()
	if propia:
		formula = personalizada.dados
		regla = personalizada.regla
		tipo = personalizada.tipo
		valor = personalizada.valor
		if personalizada.forma==0 and objetivos.size()!=1: return "Elegí una ficha."
	var combate: bool = c.activo()>=0
	if combate and c.activo()!=emisor: return "No es el turno de esa ficha."
	var f = c.escena.fichas[emisor]
	if f.pg<=0: return "El lanzador está a 0 PG."
	if E.incapaz(f): return "El lanzador está incapacitado."
	if E.tiene(f,"charmed") and f.estado.origen in objetivos and regla!=5 and (propia or indice<10):
		return "Excluí a quien hechizó al lanzador."
	for j in objetivos:
		if E.muerto(c.escena.fichas[j]): return "Excluí las fichas muertas del lanzamiento."
	var minimo: int = personalizada.nivel if propia else R.NIVELES[indice]
	var gastar := combate and minimo>0 and objeto==""
	var pos := -1
	var pocion := objeto.begins_with("pocion")
	if objeto!="" and propia:
		pos = preload("res://equipo.gd").buscar(f,objeto)
		if pos<0: return "Objeto no disponible."
		if regla==5 and objetivos.all(func(j):
			var t = c.escena.fichas[j]
			return t.pg>=E.maximo(t,int(c.perfil(t).hp))):
			return "Los objetivos ya tienen todos sus PG."
	elif objeto!="":
		const Eq = preload("res://equipo.gd")
		pos = Eq.buscar(f,objeto)
		if pos<0 or not objeto in Eq.USOS or Eq.USOS[objeto][1]!=indice: return "Objeto no disponible."
		if objeto in T.CARGAS and T.cargas(f,objeto)<=0: return "Sin cargas. Requiere descanso largo."
		nivel = minimo
		formula = LIBRO[indice][4]
		regla = LIBRO[indice][5]
		valor = 13
		tipo = R.ELEMENTOS[indice]
		if LIBRO[indice][1]==0 and indice!=10 and objetivos.size()!=1: return "Elegí una ficha."
		if regla==5:
			var destino = c.escena.fichas[objetivos[0]]
			if destino.pg>=E.maximo(destino,int(c.perfil(destino).hp)) and objeto not in ["pocion_luz","pocion_verde"]: return "La ficha ya tiene todos sus PG."
		if pocion: formula = T.CURAS[objeto]
	if gastar and (nivel<minimo or nivel>9 or f.recursos.actual[nivel-1]<1):
		return "No quedan espacios válidos. Revisá Recursos."
	var nombre: String = personalizada.nombre if propia else LIBRO[indice][0]
	var antes: Dictionary = c.instantanea()
	if pocion: nombre = preload("res://equipo.gd").nombre(objeto)
	if not propia and indice>=10:
		var limite := 2+maxi(1,nivel) if indice==10 else 1
		if objetivos.size()>limite: return "Máximo de %d objetivos."%limite
		var previa: String = f.recursos.concentracion.get("nombre","")
		f.recursos.concentracion = {"nombre":nombre,"objetivos":objetivos.duplicate(),"fin":maxi(1,c.datos.ronda)+10}
		var nombres := PackedStringArray()
		for j in objetivos: nombres.append(c.nombre(j))
		if previa!="": c.anotar("Termina la concentración en "+previa)
		c.anotar("%s · %s → %s · Concentración 10 rondas"%[c.nombre(emisor),nombre,", ".join(nombres)])
	else:
		var error := resolver(c,emisor,objetivos,nombre,formula,regla,valor,tipo)
		if error!="": return error
	if propia and personalizada.concentracion and not E.incapaz(f) and f.pg>0:
		var efecto: String = preload("res://reglas.gd").BENEFICIOS[personalizada.concentracion]
		f.recursos.concentracion = {"nombre":efecto,"objetivos":objetivos.duplicate(),"duracion":personalizada.rondas,"fin":maxi(1,c.datos.ronda)+personalizada.rondas}
		c.anotar("%s · %s · Concentración en %s durante %d rondas"%[c.nombre(emisor),nombre,efecto,personalizada.rondas])
	if gastar:
		f.recursos.actual[nivel-1] -= 1
		c.anotar("%s · Espacio N%d · quedan %d/%d"%[c.nombre(emisor),nivel,f.recursos.actual[nivel-1],f.recursos.maximos[nivel-1]])
	if not pocion: E.revelar_capa(f)
	if objeto in ["pocion_luz","pocion_verde"]:
		var receptor = c.escena.fichas[objetivos[0]]
		receptor.recursos.brillo = maxi(receptor.recursos.get("brillo",0),10 if objeto=="pocion_luz" else 5)
		if objeto=="pocion_verde": receptor.estado.condiciones.erase("poisoned")
	if objeto in T.CARGAS:
		if not f.recursos.has("gastadas"): f.recursos.gastadas = {}
		f.recursos.gastadas[objeto] = f.recursos.gastadas.get(objeto,0)+1
		c.anotar("%s · %s · Cargas %d/%d"%[c.nombre(emisor),T.DATOS[objeto][0],T.cargas(f,objeto),T.CARGAS[objeto]])
	elif pos>=0:
		antes.usuario = emisor
		antes.inventario = f.hoja.items.duplicate(true)
		f.hoja.items[pos][1] -= 1
		var quedan := int(f.hoja.items[pos][1])
		if quedan==0: f.hoja.items.remove_at(pos)
		c.anotar("%s · %s · Quedan %d"%[c.nombre(emisor),nombre if propia else preload("res://equipo.gd").nombre(objeto),quedan])
	c.ultimo = antes
	return ""

static func resolver(c, emisor: int, objetivos: Array, nombre: String, formula: String, regla: int, valor: int, tipo := 3) -> String:
	if objetivos.is_empty() or emisor<0: return "Seleccioná lanzador y objetivo."
	if regla==1:
		if objetivos.size()!=1: return "Elegí una sola ficha para un ataque contra CA."
		return c.atacar(objetivos[0],nombre,valor,formula,0,emisor,tipo)
	var dados := preload("res://combate.gd").formula(formula)
	if dados.is_empty(): return "Dados inválidos. Probá 2d6+1."
	var total := int(dados[2])
	var tiradas := PackedStringArray()
	for j in int(dados[0]):
		var dado: int = c.rng.randi_range(1,dados[1])
		total += dado
		tiradas.append(str(dado))
	total = maxi(0,total)
	var antes_accion: Dictionary = c.instantanea()
	var pendientes := []
	var registro := PackedStringArray()
	for i in objetivos:
		var f = c.escena.fichas[i]
		var actor = c.perfil(f)
		var antes := int(f.pg)
		var cantidad := total
		var detalle := ""
		if regla in [2,3,4]:
			var mod_atr := floori((T.atributo(actor,ATRIBUTOS[regla])-10)/2.0)+T.bono(actor,"salva")
			var d20: int = c.rng.randi_range(1,20)
			var ventaja := regla==2 and R.efecto(c.escena.fichas,i,"Acelerar")
			var desventaja: bool = f.estado.agotamiento>=3 or (regla==2 and E.tiene(f,"restrained"))
			if ventaja!=desventaja:
				var segundo: int = c.rng.randi_range(1,20)
				d20 = maxi(d20,segundo) if ventaja else mini(d20,segundo)
			mod_atr += c.bendicion(i)
			var salva := not E.falla_salvacion(f,regla) and d20+mod_atr>=valor
			if salva: cantidad = floori(total*0.5)
			detalle = " · %s %d%+d vs CD %d %s" % [ATRIBUTOS[regla].to_upper(),d20,mod_atr,valor,"½" if salva else "✗"]
			if E.falla_salvacion(f,regla): detalle = " · Fallo automático por condición"
		pendientes.append([i,antes,cantidad,detalle])
	# Resolver todas las salvaciones antes de retirar beneficios por daño simultáneo.
	for p in pendientes:
		var i: int = p[0]
		var antes: int = p[1]
		var cantidad: int = p[2]
		var detalle: String = p[3]
		var f = c.escena.fichas[i]
		if regla==5:
			var actor = c.perfil(f)
			E.curar(f,cantidad,int(actor.hp))
		else:
			detalle += " · "+c.recibir(i,cantidad,tipo)
		registro.append("%s%s · PG %d → %d"%[c.nombre(i),detalle,antes,f.pg])
	c.ultimo = antes_accion
	for j in range(registro.size()-1,-1,-1): c.anotar(registro[j])
	c.anotar("%s · %s\n%s [%s] = %d" % [c.nombre(emisor),nombre,formula,", ".join(tiradas),total])
	return ""
