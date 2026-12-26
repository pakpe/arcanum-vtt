extends SceneTree

const E = preload("res://estados.gd")
var m
var c
var errores := 0

func _initialize() -> void:
	call_deferred("probar")

func verificar(ok: bool, texto: String) -> void:
	if not ok:
		errores += 1
		push_error(texto)

func captura(nombre: String) -> void:
	for j in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+nombre+".png")

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	await process_frame
	await process_frame
	m.archivos.base = "res://.godot/estados_%s_"%Time.get_ticks_usec()
	m.refrescar_slots()
	c = m.combate
	c.rng.seed = 37
	m.todo_niebla(false)
	for id in ["eirik","goblin_gracioso","aren"]:
		m.seleccionar(m.catalogo.actors.keys().find(id))
		var evento := InputEventMouseButton.new()
		evento.position = m.origen+Vector2(720+m.escena.fichas.size()*320,880)*m.factor()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.pressed = true
		m.entrada(evento)
		evento.pressed = false
		m.entrada(evento)
	var fs = m.escena.fichas
	var f = fs[0]
	var g = fs[1]
	c.recibir(0,12,0)
	verificar(f.pg==0 and E.incapaz(f),"caída")
	E.salvacion(f,1,0)
	verificar(f.estado.fallos==2,"uno natural")
	E.salvacion(f,20,0)
	verificar(f.pg==1 and f.estado.fallos==0,"veinte natural")
	c.recibir(0,1,-1)
	for j in 3: E.salvacion(f,10,0)
	verificar(f.estado.exitos==3 and f.estado.fallos==0,"estabilizar")
	c.recibir(0,1,-1,true)
	verificar(f.estado.exitos==0 and f.estado.fallos==2,"crítico sobre estable")
	c.recibir(0,1,-1)
	E.curar(f,1,12)
	verificar(E.muerto(f) and f.pg==0,"sin curación ordinaria tras morir")
	m.elegido = 0
	m.estados.abrir()
	m.estados.manual("revivir")
	m.estados.cambiar(true,"poisoned")
	m.estados.duracion(2,"poisoned")
	m.cancelar()
	verificar(f.pg==1 and E.modo_ataque(f,g,0,false)==2,"desventaja")
	g.estado.condiciones.restrained = 0
	verificar(E.modo_ataque(f,g,0,false)==0,"cancelar ventaja")
	g.estado.condiciones.clear()
	verificar(c.atacar(0,"Espada",10,"1d4",0,1).is_empty(),"ataque")
	c.deshacer()
	verificar(f.pg==1 and f.estado.fallos==0,"deshacer")
	c.recibir(0,1,-1)
	m.panel_combate.abrir()
	c.rng.seed = 334
	m.panel_combate.iniciar()
	while c.activo()!=0: m.panel_combate.avanzar(1)
	verificar(f.estado.ultima==1 and f.estado.condiciones.poisoned==2,"inicio del turno")
	var marcas = [f.estado.exitos,f.estado.fallos,f.pg]
	verificar(marcas!=[0,0,0],"salvación automática")
	E.turno(c)
	verificar(marcas==[f.estado.exitos,f.estado.fallos,f.pg],"no duplicar")
	if "--captura" in OS.get_cmdline_user_args():
		await captura("muerte")
		m.estados.abrir()
		await captura("estados")
		m.cancelar()
	m.escribir(1)
	m.nueva()
	m.retomar()
	fs = m.escena.fichas
	f = fs[0]
	verificar(c.activo()==0 and f.estado.exitos==marcas[0] and f.estado.fallos==marcas[1],"restaurar contadores")
	c.avanzar(1)
	c.avanzar(-1)
	verificar(f.estado.condiciones.poisoned==1 and f.estado.exitos==marcas[0] and f.estado.fallos==marcas[1],"retroceso sin repetir")
	for i in 3: c.avanzar(1)
	verificar(f.estado.condiciones.poisoned==1,"sin adelantar duración")
	c.avanzar(1)
	verificar(not E.tiene(f,"poisoned"),"caducar")
	var mago = fs[2]
	mago.recursos.concentracion = {"nombre":"Bendición","fin":11,"objetivos":[2]}
	m.elegido = 2
	m.estados.abrir()
	m.estados.fichas.select(2)
	m.estados.cargar(2)
	var antes_estado = c.instantanea()
	m.estados.cambiar(true,"stunned")
	m.actualizar()
	verificar(mago.recursos.concentracion.is_empty(),"aturdimiento manual rompe concentración")
	c.deshacer()
	verificar(c.instantanea()==antes_estado,"restaurar concentración y condición")
	m.estados.agotar(6)
	verificar(mago.pg==0 and mago.estado.fallos==3,"agotamiento mortal")
	c.deshacer()
	verificar(c.instantanea()==antes_estado,"restaurar PG y salvaciones")
	mago.estado.condiciones.stunned = 0
	m.actualizar()
	verificar(mago.recursos.concentracion.is_empty() and E.falla_salvacion(mago,2),"aturdimiento")
	verificar(not c.atacar(1,"Baston",4,"1d6",0,2).is_empty(),"bloqueo")
	mago.estado.condiciones.clear()
	mago.estado.condiciones.blinded = 0
	m.actualizar()
	verificar(not m.posicion(mago) in m.luz.ojos,"ceguera")
	mago.estado.fallos = 4
	verificar(not m.archivos.valida(m.datos),"estado inválido")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.archivos.ruta(1)))
	print("ESTADOS OK" if errores==0 else "Fallos %d"%errores)
	quit(errores)

