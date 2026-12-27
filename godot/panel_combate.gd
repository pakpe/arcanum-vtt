extends VBoxContainer

const E = preload("res://estados.gd")

var mesa
var c
var inicio: Button
var incluir: Button
var anterior: Button
var siguiente: Button
var turno := Label.new()
var orden := ItemList.new()
var armas := preload("res://botones_opcion.gd").new()
var tipo := preload("res://botones_opcion.gd").new()
var bono := SpinBox.new()
var dano := LineEdit.new()
var modo := preload("res://botones_opcion.gd").new()
var objetivo := Label.new()
var atacar: Button
var revertir: Button
var registro := RichTextLabel.new()
var atacante := -1
var bloque := VBoxContainer.new()

func construir(m) -> void:
	mesa = m
	c = m.combate
	hide()
	add_theme_constant_override("separation",2)
	bloque.add_theme_constant_override("separation",3)
	size_flags_vertical = SIZE_EXPAND_FILL
	var fila = m.ui.columnas(self,2)
	var encuentros = m.boton(fila,"Encuentros",m.encuentros.abrir)
	encuentros.tooltip_text = "Encuentros y refuerzos"
	m.expandir(encuentros)
	inicio = m.boton(fila,"Tirar iniciativa",iniciar)
	m.expandir(inicio)
	incluir = m.boton(fila,"Sumar",participar)
	incluir.tooltip_text = "Sumar o retirar la ficha seleccionada sin quitarla del mapa"
	turno.modulate = m.ORO
	turno.clip_text = true
	add_child(turno)
	orden.custom_minimum_size.y = 114
	orden.add_theme_constant_override("v_separation",2)
	orden.item_clicked.connect(func(i,_p,b):
		if b==MOUSE_BUTTON_LEFT:
			mesa.elegido = orden.get_item_metadata(i)
			mesa.actualizar.call_deferred())
	add_child(orden)
	m.proyeccion.control_seguimiento(self)
	add_child(bloque)
	fila = m.fila(bloque)
	anterior = m.boton(fila,"Anterior",avanzar.bind(-1))
	siguiente = m.boton(fila,"Siguiente turno",avanzar.bind(1))
	m.expandir(siguiente)
	objetivo.clip_text = true
	objetivo.modulate = m.VERDE
	bloque.add_child(objetivo)
	armas.item_selected.connect(cargar_arma)
	bloque.add_child(armas)
	tipo.columns = 3
	tipo.opciones(preload("res://recursos.gd").TIPOS)
	tipo.plegable(bloque,"Daño")
	fila = m.fila(bloque)
	bono.min_value = -30
	bono.max_value = 50
	bono.prefix = "Bono"
	bono.custom_minimum_size.x = 120
	fila.add_child(bono)
	dano.placeholder_text = "Daño 1d6+2"
	dano.tooltip_text = "Dados de daño (por ejemplo, 2d6+3)"
	dano.max_length = 16
	m.expandir(dano)
	fila.add_child(dano)
	modo.columns = 3
	modo.opciones(["Normal","Ventaja","Desventaja"])
	bloque.add_child(modo)
	atacar = m.boton(bloque,"Atacar",resolver)
	m.expandir(atacar)
	fila = m.fila(self)
	var rotulo := Label.new()
	rotulo.text = "Registro"
	fila.add_child(rotulo)
	revertir = m.boton(fila,"Deshacer acción",deshacer)
	m.expandir(revertir)
	var volver = m.boton(fila,"Volver",m.cancelar)
	volver.tooltip_text = "Volver a la mesa"
	registro.size_flags_vertical = SIZE_EXPAND_FILL
	registro.custom_minimum_size.y = 78
	registro.add_theme_font_size_override("normal_font_size",14)
	add_child(registro)

func abrir() -> void:
	if visible:
		mesa.cancelar()
		return
	mesa.cancelar()
	for control in [mesa.lista,mesa.filtro,mesa.detalle,mesa.acciones,mesa.ajustes]: control.hide()
	show()
	atacante = -1
	mesa.actualizar()
	mesa.aviso.text = "Elegí el objetivo en el mapa o en la lista de iniciativa"

func iniciar() -> void:
	if c.activo()>=0:
		mesa.preguntar("Terminar el combate y conservar los PG actuales",terminar,true)
		return
	for evento in mesa.escena.get("eventos",[]): evento.erase("ultima_ronda")
	c.iniciar()
	mesa.ejecutar_evento_luces()
	mesa.eventos.disparar("Ronda")
	if mesa.escena.has("encuentro"): mesa.escena.encuentro.inicio = 1
	mesa.elegido = -1
	mesa.marcar()

func terminar() -> void:
	c.terminar()
	mesa.elegido = -1
	mesa.marcar()

func participar() -> void:
	var i: int = mesa.elegido
	var actual: int = c.activo()
	if i<0 or actual<0: return
	if c.orden_de(i)>=0:
		c.retirar(i)
	else:
		c.agregar(i)
		c.ordenar(actual)
	mesa.marcar()

func avanzar(sentido: int) -> void:
	c.avanzar(sentido)
	if sentido>0: mesa.ejecutar_evento_luces()
	if sentido>0: mesa.eventos.disparar("Ronda")
	if sentido>0: mesa.encuentros.avanzar()
	mesa.elegido = -1
	mesa.marcar()

func ataques() -> Array:
	var f = mesa.escena.fichas[atacante]
	return preload("res://equipo.gd").ataques(c.perfil(f),mesa.catalogo.actors[f.id].ataques)

func cargar_arma(i: int) -> void:
	var opciones := ataques()
	tipo.select(preload("res://recursos.gd").ARMAS.get(armas.get_item_text(i),12))
	if i<opciones.size():
		if opciones[i].has("tipo"): tipo.select(opciones[i].tipo)
		bono.value = opciones[i].bono
		dano.text = opciones[i].dano
	else:
		var personalizado: Dictionary = mesa.escena.fichas[atacante].get("personalizado",{})
		bono.value = personalizado.get("bono",0)
		tipo.select(int(personalizado.get("tipo",12)))
		dano.text = personalizado.get("dano","1d6")
	dano.caret_column = 0

func refrescar() -> void:
	if not visible: return
	var i: int = c.activo()
	var objetivo_i: int = mesa.elegido
	var fs: Array = mesa.escena.fichas
	inicio.text = "Finalizar" if i>=0 else "Tirar iniciativa"
	inicio.disabled = i<0 and fs.all(func(f): return f.get("oculto_dm",false))
	incluir.visible = i>=0
	incluir.disabled = objetivo_i<0 or fs[objetivo_i].get("oculto_dm",false)
	incluir.text = "Retirar" if c.orden_de(objetivo_i)>=0 else "Sumar"
	bloque.visible = i>=0
	revertir.disabled = c.ultimo.is_empty()
	var lineas: String = "\n\n".join(c.datos.registro)
	if registro.text!=lineas:
		registro.text = lineas
		registro.scroll_to_line(0)
	turno.text = "Ronda %d  ·  %s" % [c.datos.ronda,c.nombre(i)] if i>=0 else "Colocá fichas para empezar" if fs.is_empty() else "Iniciativa de todas las fichas"
	if i<0 and fs.any(func(f): return f.get("oculto_dm",false)):
		turno.text = "Los PNJ ocultos no tiran iniciativa"
	turno.tooltip_text = turno.text
	var scroll := orden.get_v_scroll_bar().value
	orden.clear()
	for j in fs.size() if i<0 else c.datos.orden.size():
		var k: int = j if i<0 else c.datos.orden[j].i
		var prefijo := ""
		if i>=0:
			var p = c.datos.orden[j]
			prefijo = "%s%d  " % ["▶ " if i==k else "",p.dado+p.mod]
		if not fs[k].recursos.concentracion.is_empty(): prefijo = "◆ "+prefijo
		var estado := E.resumen(fs[k])
		if estado!="" and fs[k].pg>0: prefijo = "● "+prefijo
		var salud := estado if fs[k].pg==0 else "%d PG"%fs[k].pg
		var idx := orden.add_item("%s%s  ·  %s"%[prefijo,c.nombre(k),salud])
		orden.set_item_metadata(idx,k)
		if i>=0:
			var p = c.datos.orden[j]
			orden.set_item_tooltip(idx,"%s · d20: %d · DES %+d\n%s"%[c.nombre(k),p.dado,p.mod,estado])
		if k==i: orden.set_item_custom_fg_color(idx,mesa.ORO)
		elif fs[k].pg<=0: orden.set_item_custom_fg_color(idx,Color("ff887d"))
		if objetivo_i==k: orden.select(idx)
	orden.get_v_scroll_bar().value = scroll
	if i<0:
		atacante = -1
		return
	anterior.disabled = c.datos.turno==0 and c.datos.ronda==1
	if atacante!=i:
		atacante = i
		var nombres := []
		for a in ataques(): nombres.append(a.nombre)
		nombres.append("Ataque personalizado")
		armas.opciones(nombres)
		armas.columns = 1 if nombres.size()==1 else 2
		cargar_arma(0)
		modo.select(0)
		if objetivo_i<0:
			orden.select(c.datos.turno)
			orden.ensure_current_is_visible()
			orden.deselect_all()
	var valido := objetivo_i>=0 and objetivo_i!=i
	atacar.disabled = not valido
	objetivo.text = "Objetivo · %s  CA %d" % [c.nombre(objetivo_i),c.ca(objetivo_i)] if valido else "Seleccioná otra ficha como objetivo"
	if E.incapaz(fs[i]):
		atacar.disabled = true
		objetivo.text = "Sin acciones · "+E.resumen(fs[i])
	objetivo.tooltip_text = objetivo.text

func resolver() -> void:
	bono.apply()
	var error: String = c.atacar(mesa.elegido,armas.get_item_text(armas.selected),int(bono.value),dano.text,modo.selected,-1,tipo.selected)
	if not error.is_empty():
		mesa.aviso.text = error
		return
	if armas.selected==ataques().size():
		mesa.escena.fichas[atacante].personalizado = {"bono":int(bono.value),"dano":dano.text,"tipo":tipo.selected}
	mesa.aviso.text = c.datos.registro[0].split("\n")[1]
	mesa.marcar()
	mesa.proyeccion.encuadrar_accion(atacante,[mesa.elegido])

func deshacer() -> void:
	mesa.proyeccion.cancelar_accion()
	c.deshacer()
	mesa.marcar()
