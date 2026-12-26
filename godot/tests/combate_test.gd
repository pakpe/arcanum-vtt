extends SceneTree

var m
var c
var panel
var fallos := 0

func _initialize() -> void:
	call_deferred("probar")

func verificar(ok: bool, caso: String) -> void:
	if not ok:
		fallos += 1
		push_error(caso)

func clic(p: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	m.entrada(e)
	e.pressed = false
	m.entrada(e)

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	await process_frame
	await process_frame
	m.archivos.base = "res://.godot/combate_%d_" % Time.get_ticks_usec()
	m.refrescar_slots()
	c = m.combate
	panel = m.panel_combate
	m.todo_niebla(false)
	m.editar(230.0,"paso")
	for i in [2,4,4,3]:
		m.seleccionar(i)
		var punto: Vector2 = [Vector2(805,805),Vector2(1035,805),Vector2(1265,1035),Vector2(805,1265)][m.escena.fichas.size()]
		clic(m.origen+punto*m.factor())
	verificar(c.nombre(1)!=c.nombre(2),"duplicados")
	panel.abrir()
	c.rng.seed = 37
	panel.iniciar()
	verificar(c.datos.orden.size()==4 and c.datos.ronda==1,"iniciativa")
	for i in 4:
		var p = c.datos.orden[i]
		verificar(p.mod==(1 if p.i==0 else 0),"modificador")
		if i>0:
			var a = c.datos.orden[i-1]
			verificar(a.dado+a.mod>=p.dado+p.mod,"orden")
	var primero = c.activo()
	for i in 4: panel.avanzar(1)
	verificar(c.datos.ronda==2 and c.activo()==primero,"nueva ronda")
	panel.avanzar(-1)
	verificar(c.datos.ronda==1,"anterior")
	for i in 4:
		if c.activo()==0: break
		panel.avanzar(1)
	verificar(panel.armas.get_child_count()==5 and panel.dano.text=="1d8+3" and panel.bono.value==5,"espada de Eirik")
	clic(m.centro(m.escena.fichas[1]))
	verificar(not panel.atacar.disabled and m.elegido==1,"objetivo")
	var pg = m.escena.fichas[1].pg
	verificar(not c.atacar(0,"Espada",5,"1d8",0).is_empty(),"ataque a sí mismo")
	verificar(not c.atacar(1,"Espada",5,"999d300",0).is_empty(),"fórmula")
	var critico := false
	var pifia := false
	for i in 400:
		c.atacar(1,"Prueba",50,"1d2+2",0)
		if "Pifia" in c.datos.registro[0]:
			pifia = true
			verificar(m.escena.fichas[1].pg==pg,"pifia automática")
		if "Crítico" in c.datos.registro[0]:
			critico = true
			verificar(int(pg)-m.escena.fichas[1].pg in [4,5,6],"crítico sin duplicar bono")
		c.deshacer()
		if critico and pifia: break
	verificar(critico and pifia,"tiradas naturales")
	c.datos.registro.clear()
	c.rng.seed = 14
	panel.modo.get_child(1).pressed.emit()
	panel.resolver()
	verificar("Ventaja" in c.datos.registro[0] and m.escena.fichas[1].pg<pg,"daño")
	if "--captura" in OS.get_cmdline_user_args():
		for j in 4: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/combate.png")
	var actual = m.escena.fichas[1].pg
	m.escribir(1)
	panel.deshacer()
	verificar(m.escena.fichas[1].pg==pg,"deshacer")
	m.nueva()
	m.retomar()
	verificar(c.activo()==0 and m.escena.fichas[1].pg==actual and not c.datos.registro.is_empty(),"recuperar turno y daño")
	panel.abrir()
	m.elegido = 1
	panel.participar()
	verificar(c.orden_de(1)==-1 and c.activo()==0,"retirar")
	panel.participar()
	verificar(c.orden_de(1)>=0 and c.activo()==0,"sumar")
	panel.avanzar(1)
	var siguiente = c.activo()
	m.elegido = 0
	m.quitar()
	verificar(c.activo()==siguiente-1 and m.archivos.valida(m.datos),"quitar ficha anterior")
	m.elegido = (c.activo()+1)%3
	m.actualizar()
	if m.escena.fichas[c.activo()].pg==0:
		verificar(panel.atacar.disabled,"un PNJ a cero no puede atacar")
		m.elegido = c.activo()
		m.modificar(1)
		m.elegido = (c.activo()+1)%3
		m.actualizar()
	panel.bono.value = 4
	panel.dano.text = "2d6+2"
	panel.resolver()
	m.escribir(1)
	m.nueva()
	m.retomar()
	panel.abrir()
	verificar(panel.bono.value==4 and panel.dano.text=="2d6+2","ataque de PNJ guardado")
	panel.terminar()
	verificar(c.activo()==-1 and m.archivos.valida(m.datos),"fin")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.archivos.ruta(1)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.archivos.ruta(1)+".bak"))
	print("COMBATE OK" if fallos==0 else "Fallos %d"%fallos)
	quit(fallos)


