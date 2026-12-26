extends SceneTree

const Libro = preload("res://conjuros.gd")
const R = preload("res://recursos.gd")
var m
var c
var p
var errores := 0

func _initialize() -> void:
	call_deferred("probar")

func prueba(v: bool, texto: String) -> void:
	if not v:
		push_error(texto)
		errores += 1

func clic(pos: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.position = pos
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	m.entrada(e)
	e.pressed = false
	m.entrada(e)

func elegir(i: int) -> void:
	p.poder.select(i)
	p.configurar(i)

func captura(nombre: String) -> void:
	for j in 3: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+nombre+".png")

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	await process_frame
	await process_frame
	m.archivos.base = "res://.godot/prueba_recursos_%d_"%Time.get_ticks_usec()
	m.refrescar_slots()
	c = m.combate
	p = m.magia
	p.volumen.value = 0
	m.todo_niebla(false)
	for id in ["aren","eirik","velkarith"]:
		m.seleccionar(m.catalogo.actors.keys().find(id))
		clic(m.origen+Vector2(560+m.escena.fichas.size()*320,880)*m.factor())
	var fs = m.escena.fichas
	var mago = fs[0]
	var blanco = fs[2]
	prueba(mago.recursos.actual[0]==2 and blanco.recursos.defensas["Necrótico"]==1,"importación")
	var original = blanco.pg
	c.recibir(2,9,4)
	prueba(blanco.pg==original-4,"resistencia necrótica")
	blanco.pg = original
	c.iniciar()
	while c.activo()!=0: c.avanzar(1)
	p.abrir()
	m.recursos.abrir()
	var panel = m.recursos
	panel.maximos[2].value=2
	prueba(mago.recursos.actual[2]==2,"espacios configurables")
	if "--captura" in OS.get_cmdline_user_args(): await captura("recursos")
	p.abrir()
	elegir(10)
	clic(m.centro(mago))
	clic(m.centro(fs[1]))
	p.lanzar()
	prueba(c.bendicion(1)>0 and mago.recursos.actual[0]==1,"Bendición y gasto")
	elegir(11)
	clic(m.centro(fs[1]))
	p.lanzar()
	prueba(c.bendicion(1)==0 and c.ca(1)==m.catalogo.actors.eirik.ac+2 and mago.recursos.actual[2]==1,"reemplazo y CA")
	p.deshacer()
	prueba(c.bendicion(1)>0 and mago.recursos.actual[2]==2,"revertir concentración y espacio")
	elegir(1)
	clic(m.centro(blanco))
	p.lanzar()
	prueba(mago.recursos.actual[0]==0 and p.nivel.get_selected_id()==3 and p.dados.text=="5d4+5","lanzamiento superior")
	var pg = blanco.pg
	prueba(not Libro.lanzar(c,0,[2],1,1,"3d4+3",0,0,3).is_empty() and blanco.pg==pg,"agotamiento sin efecto")
	prueba(not Libro.lanzar(c,0,[2],1,3,"abc",0,0,3).is_empty() and mago.recursos.actual[2]==2,"inválido sin gasto")
	elegir(0)
	clic(m.centro(blanco))
	if "--captura" in OS.get_cmdline_user_args(): await captura("magia_recursos")
	m.escribir(1)
	m.nueva()
	m.retomar()
	fs = m.escena.fichas
	mago = fs[0]
	blanco = fs[2]
	prueba(mago.recursos.actual[0]==0 and c.bendicion(1)>0,"recuperar")
	blanco.recursos.defensas.Fuego=2
	var anterior = blanco.pg
	c.atacar(2,"Fire bolt",30,"1d10",0,0)
	prueba(blanco.pg==anterior,"inmunidad al ataque")
	blanco.recursos.defensas.Fuego=1
	Libro.resolver(c,0,[2],"Prueba","1d2+10",2,1,0)
	prueba(anterior-blanco.pg==2 or anterior-blanco.pg==3,"salvación y resistencia acumuladas")
	c.deshacer()
	prueba(blanco.pg==anterior,"revertir daño reducido")
	mago.pg = 150
	mago.recursos.defensas.Fuego=2
	c.recibir(0,90,0)
	prueba(mago.pg==150 and c.bendicion(1)>0,"inmune")
	mago.recursos.defensas.Fuego=3
	c.recibir(0,30,0)
	prueba(mago.pg==90 and c.bendicion(1)==0,"vulnerabilidad y concentración CD 30")
	Libro.lanzar(c,0,[1],11,3,"",0,0,3)
	for j in 30: c.avanzar(1)
	prueba(mago.recursos.concentracion.is_empty(),"caducidad")
	Libro.lanzar(c,0,[1],11,3,"",0,0,3)
	c.recibir(0,100,1)
	prueba(mago.pg==0 and mago.recursos.concentracion.is_empty(),"caer a cero")
	c.terminar()
	mago.estado.agotamiento = 2
	mago.recursos.actual[0] = 0
	m.elegido = 0
	panel.abrir()
	panel.fichas.select(0)
	panel.cargar(0)
	var previo = c.instantanea()
	panel.descansar()
	prueba(mago.estado.agotamiento==1 and mago.recursos.actual==mago.recursos.maximos,"descansar desde panel")
	c.deshacer()
	prueba(c.instantanea()==previo,"recuperar agotamiento y espacios")
	R.descanso(mago)
	prueba(mago.recursos.actual==mago.recursos.maximos,"descanso")
	mago.recursos.actual[0]=99
	prueba(not m.archivos.valida(m.datos),"rechazo de recursos corruptos")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.archivos.ruta(1)))
	print("RECURSOS OK" if errores==0 else "Fallos %d"%errores)
	quit(errores)

