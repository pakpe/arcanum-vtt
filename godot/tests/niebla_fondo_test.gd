extends SceneTree

var m

func _initialize() -> void:
	call_deferred("probar")

func imagen() -> Image:
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	return m.ventana.get_texture().get_image()

func poblar() -> void:
	var ficha: Dictionary = m.biblioteca.instanciar("eirik")
	ficha.x = .75
	ficha.y = .5
	ficha.tipo = "NPC"
	ficha.efecto_visual = "Fuego"
	m.escena.fichas.append(ficha)
	m.escena.cofres = [{"nombre":"Cofre","x":.72,"y":.58,"items":[],"oro":0}]
	m.escena.entorno = [{"tipo":2,"x":.72,"y":.44,"capa":"Objetos","giro":0,"tam":2,"efecto_visual":"Escarcha"}]
	m.escena.areas = [{"forma":"Cuadrado","efecto_visual":"Fuego","puntos":[[.1,.2],[.9,.2],[.9,.8],[.1,.8]]}]
	m.luz.datos.puertas = [{"tramo":[.7,.3,.8,.3],"abierta":false,"bloqueada":false}]
	m.marcar()

func vaciar() -> void:
	m.escena.fichas.clear()
	m.escena.cofres = []
	m.escena.entorno = []
	m.escena.areas = []
	m.luz.datos.puertas = []
	m.marcar()

func diferencias(a: Image,b: Image,desde: Vector2,hasta: Vector2) -> int:
	var vista: Rect2 = m.proyeccion.vista(m.pantalla.size)
	var cantidad := 0
	for y in range(int(vista.position.y+vista.size.y*desde.y),int(vista.position.y+vista.size.y*hasta.y),3):
		for x in range(int(vista.position.x+vista.size.x*desde.x),int(vista.position.x+vista.size.x*hasta.x),3):
			if x<0 or y<0 or x>=a.get_width() or y>=a.get_height(): continue
			if a.get_pixel(x,y)!=b.get_pixel(x,y): cantidad += 1
	return cantidad

func brillo_medio(img: Image,desde: Vector2,hasta: Vector2) -> float:
	var vista: Rect2 = m.proyeccion.vista(m.pantalla.size)
	var suma := 0.0
	var muestras := 0
	for y in range(int(vista.position.y+vista.size.y*desde.y),int(vista.position.y+vista.size.y*hasta.y),3):
		for x in range(int(vista.position.x+vista.size.x*desde.x),int(vista.position.x+vista.size.x*hasta.x),3):
			if x<0 or y<0 or x>=img.get_width() or y>=img.get_height(): continue
			suma += img.get_pixel(x,y).v
			muestras += 1
	return suma/maxi(muestras,1)

func probar() -> void:
	if DisplayServer.get_name()=="headless":
		print("NIEBLA FONDO · requiere pantalla gráfica")
		quit()
		return
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 6: await process_frame
	m.ui.reducido.button_pressed = true
	m.escena.rejilla = false
	m.alternar_visor()
	for vision in [false,true]:
		vaciar()
		m.todo_niebla(true)
		m.luz.datos.activa = vision
		m.marcar()
		var cubierta := await imagen()
		poblar()
		var con_objetos := await imagen()
		assert(diferencias(cubierta,con_objetos,Vector2(.05,.05),Vector2(.95,.95))==0)
		m.niebla.iniciar()
		m.niebla.rectangulo(Vector2.ZERO,Vector2(m.mapa.get_width()*.5,m.mapa.get_height()),false)
		m.niebla.confirmar()
		m.aplicar_niebla()
		var revelada := await imagen()
		assert(diferencias(cubierta,revelada,Vector2(.1,.25),Vector2(.4,.75))>100)
		assert(diferencias(cubierta,revelada,Vector2(.65,.25),Vector2(.9,.75))==0)
		vaciar()
		var sin_objetos := await imagen()
		assert(diferencias(sin_objetos,revelada,Vector2(.1,.25),Vector2(.4,.75))>100)
		assert(diferencias(sin_objetos,revelada,Vector2(.65,.25),Vector2(.9,.75))==0)
		print("NIEBLA FONDO OK · visión dinámica ",vision)
	# La luz ambiental también afecta las zonas descubiertas de la vista pública.
	vaciar()
	m.luz.datos.luces.clear()
	m.todo_niebla(false)
	m.luz.datos.activa = false
	m.marcar()
	var brillo_normal := await imagen()
	m.luz.datos.ambiente = 0.0
	m.luz.datos.oscura = 4.0
	m.luz.datos.activa = true
	m.marcar()
	var brillo_con_vision := await imagen()
	var original := brillo_medio(brillo_normal,Vector2(.05,.05),Vector2(.95,.95))
	var atenuado := brillo_medio(brillo_con_vision,Vector2(.05,.05),Vector2(.95,.95))
	assert(atenuado > original*0.1 and atenuado < original*0.5)
	print("ILUMINACIÓN AMBIENTAL EN ZONA REVELADA OK")
	# Una luz dentro del alcance visual no debe atravesar la niebla.
	vaciar()
	var pj: Dictionary = m.biblioteca.instanciar("eirik")
	pj.tipo = "PC"
	pj.x = .25
	pj.y = .5
	m.escena.fichas.append(pj)
	m.marcar()
	m.todo_niebla(true)
	m.niebla.iniciar()
	m.niebla.rectangulo(Vector2.ZERO,Vector2(m.mapa.get_width()*.5,m.mapa.get_height()),false)
	m.niebla.confirmar()
	m.aplicar_niebla()
	m.luz.datos.activa = true
	m.luz.datos.animar = false
	m.luz.datos.ambiente = 100.0
	m.luz.datos.vista = 40.0
	m.luz.datos.luces = [{"x":.75,"y":.5,"tipo":0,"radio":4.0,"potencia":150.0,"encendida":false}]
	m.marcar()
	var sin_luz := await imagen()
	m.luz.datos.luces[0].encendida = true
	m.marcar()
	var con_luz := await imagen()
	assert(m.luz.visible(m.mapa.get_size()*Vector2(.75,.5)))
	assert(diferencias(sin_luz,con_luz,Vector2(.65,.35),Vector2(.85,.65))==0)
	var enemigo: Dictionary = m.biblioteca.instanciar("eirik")
	enemigo.tipo = "NPC"
	enemigo.x = .75
	enemigo.y = .5
	m.escena.fichas.append(enemigo)
	m.marcar()
	assert(not m.visible_en_visor(enemigo))
	var con_enemigo := await imagen()
	assert(diferencias(con_luz,con_enemigo,Vector2(.65,.35),Vector2(.85,.65))==0)
	var cofre := {"nombre":"Cofre","x":.68,"y":.60,"items":[],"oro":0}
	m.escena.cofres = [cofre]
	m.luz.datos.ambiente = 30.0
	for x in [.68,.72,.79]:
		m.luz.datos.luces.append({"x":x,"y":.50,"tipo":0,"radio":4.0,"potencia":100.0,"encendida":true})
	m.niebla.iniciar()
	m.niebla.rectangulo(m.mapa.get_size()*Vector2(.65,.35),m.mapa.get_size()*Vector2(.85,.65),false)
	m.niebla.confirmar()
	m.aplicar_niebla()
	assert(m.visible_en_visor(enemigo))
	var descubierta := await imagen()
	# Comparar las dos variantes del shader sobre los mismos píxeles revelados.
	var material: ShaderMaterial = m.capa_publica.material
	material.set_shader_parameter("fondo_atenuado",false)
	var referencia_master := await imagen()
	assert(not material.get_shader_parameter("fondo_atenuado"))
	assert(diferencias(descubierta,referencia_master,Vector2(.67,.37),Vector2(.83,.63))==0)
	material.set_shader_parameter("fondo_atenuado",true)
	if "--captura" in OS.get_cmdline_user_args():
		descubierta.save_png("res://.godot/niebla_luz_natural.png")
		root.get_texture().get_image().save_png("res://.godot/niebla_master_natural.png")
	assert(diferencias(con_enemigo,descubierta,Vector2(.65,.35),Vector2(.85,.65))>100)
	m.luz.datos.luces[0].encendida = false
	for i in range(1,m.luz.datos.luces.size()): m.luz.datos.luces[i].encendida = false
	m.marcar()
	var descubierta_sin_luz := await imagen()
	assert(diferencias(descubierta,descubierta_sin_luz,Vector2(.65,.35),Vector2(.85,.65))>100)
	assert(brillo_medio(descubierta,Vector2(.65,.35),Vector2(.85,.65)) > brillo_medio(descubierta_sin_luz,Vector2(.65,.35),Vector2(.85,.65))*1.1)
	# Las luces cambian el fondo, pero no los píxeles opacos de fichas y objetos.
	for elemento in [pj,enemigo,cofre]:
		var centro: Vector2 = m.posicion(elemento)/m.mapa.get_size()
		assert(diferencias(descubierta,descubierta_sin_luz,centro-Vector2(.006,.006),centro+Vector2(.006,.006))==0)
	print("LUCES Y FICHAS BAJO NIEBLA OK")
	m.luz.datos.luces.clear()
	vaciar()
	m.todo_niebla(true)
	m.capas.mostrar(false,"Fondo")
	var sin_fondo := await imagen()
	var vista: Rect2 = m.proyeccion.vista(m.pantalla.size)
	var p1 := Vector2i(vista.position+vista.size*Vector2(.25,.4))
	var p2 := Vector2i(vista.position+vista.size*Vector2(.75,.6))
	assert(sin_fondo.get_pixelv(p1)==sin_fondo.get_pixelv(p2))
	m.capas.mostrar(true,"Fondo")
	m.alternar_visor()
	quit()
