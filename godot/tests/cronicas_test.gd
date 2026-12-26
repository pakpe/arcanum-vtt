extends SceneTree
var m

func _initialize() -> void:
	call_deferred("probar")

func foto() -> Image:
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	return m.ventana.get_texture().get_image()

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 5: await process_frame
	var c = m.cronicas
	var b = m.biblioteca
	var inicial: String = m.datos.mapa
	var anterior: Dictionary = m.datos.duplicate(true)
	m.archivos.base = "res://.godot/cronicas_%d_"%Time.get_ticks_usec()
	var ruta: String = m.archivos.base+"imagen.png"
	var imagen: Image = load("res://assets/entorno/arbol_antiguo.jpg").get_image()
	if imagen.is_compressed(): imagen.decompress()
	assert(imagen.save_png(ruta)==OK)
	m.catalogo.arte.arbol = {"name":"Roble milenario","historia":m.datos.historia,"uid":"r_123","path":ruta}
	m.catalogo.arte.otra = {"name":"Otro mundo","historia":"Ajena","uid":"r_456","path":ruta}
	m.iconos.arbol = ImageTexture.create_from_image(imagen)
	m.ui.botones.cronicas.pressed.emit()
	assert(c.visible and m.ui.activo=="cronicas" and not m.escena.has("cronica"))
	c.cargar_fuente(0)
	assert("Ostenwold" in m.escena.cronica)
	c.cargar_fuente(1)
	c.cargar_fuente(2)
	assert("SISTEMA DE JUEGO" in m.escena.cronica and "Ostenwold" in m.escena.cronica)
	c.nueva.pressed.emit()
	assert(c.imagen.item_count==2 and c.publicar.disabled)
	c.titulo.text = "El guardián miente"
	c.editar_titulo(c.titulo.text)
	c.texto.text = "En las raíces del roble hay un sello de cera azul."
	c.editar_texto()
	c.ilustraciones.get_child(1).pressed.emit()
	assert(c.publico=="" and b.ilustracion==null and m.escena.pistas[0].arte=="r_123")
	assert(m.archivos.guardar(1,m.datos))
	var guardada: Dictionary = m.archivos.cargar(1)
	assert(guardada.escenas[inicial].pistas==m.escena.pistas and guardada.escenas[inicial].cronica==m.escena.cronica)
	var invalida := guardada.duplicate(true)
	invalida.escenas[inicial].pistas[0].texto = "x".repeat(481)
	assert(not m.archivos.valida(invalida))
	var capturar := "--captura" in OS.get_cmdline_user_args()
	if not capturar: m.pantalla = Control.new()
	if not capturar: m.ventana = Window.new()
	c.publicar.pressed.emit()
	assert(c.publico==c.texto.text and b.ilustracion!=null)
	var publicada: String = c.publico
	var previa: Image
	if capturar:
		previa = await foto()
		previa.save_png("res://.godot/pista_visor.png")
		root.get_texture().get_image().save_png("res://.godot/master_cronicas.png")
	c.privado.text = "Texto secreto"
	c.editar_privado()
	c.texto.text = "Borrador sin publicar"
	c.editar_texto()
	c.agregar()
	c.texto.text = "Segunda pista"
	c.editar_texto()
	assert(c.publico==publicada)
	if capturar:
		var despues: Image = await foto()
		assert(previa.get_data()==despues.get_data())
		m.pausa.button_pressed = true
		var pausa: Image = await foto()
		assert(pausa.get_pixel(480,300).v<.01)
		m.pausa.button_pressed = false
	c.mostrar()
	assert(c.publico=="Segunda pista" and b.ilustracion==null)
	c.volver.pressed.emit()
	assert(c.publico=="" and b.ilustracion==null)
	c.elegir(0)
	c.texto.text = ""
	c.editar_texto()
	c.mostrar()
	assert(b.ilustracion!=null and c.publico=="")
	var otro: String = m.catalogo.maps.keys().filter(func(k): return k!=inicial)[0]
	assert(m.abrir(otro))
	c.abrir()
	assert(c.publico=="" and b.ilustracion==null and c.privado.text=="" and c.pistas().is_empty())
	assert(m.abrir(inicial))
	c.abrir()
	assert(c.pistas().size()==2 and c.privado.text=="Texto secreto")
	c.eliminar()
	assert(c.pistas().size()==1)
	if not capturar:
		m.pantalla.free()
		m.ventana.free()
	else: m.alternar_visor()
	m.restaurar(anterior)
	c.abrir()
	assert(c.pistas().is_empty() and c.privado.text=="")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.archivos.ruta(1)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	print("CRONICAS OK")
	quit()
