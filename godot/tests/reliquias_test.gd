extends SceneTree

const Eq = preload("res://equipo.gd")
const T = preload("res://reliquias.gd")
const R = preload("res://recursos.gd")
const Libro = preload("res://conjuros.gd")
var m

func _initialize() -> void:
	call_deferred("probar")

func captura(nombre: String) -> void:
	if DisplayServer.get_name()=="headless": return
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	if nombre=="mercado": img = img.get_region(Rect2i(img.get_width()-360,0,360,min(920,img.get_height())))
	img.save_png("user://"+nombre+".png")

func probar() -> void:
	m = load("res://mesa.tscn").instantiate()
	var b = m.biblioteca
	b.base = "user://reliquias_"+Crypto.new().generate_random_bytes(8).hex_encode()
	root.add_child(m)
	for i in 5: await process_frame
	var f = b.instanciar(b.plantillas.keys()[0])
	f.tipo = "PC"
	f.x = 0.4
	f.y = 0.5
	f.hoja.hp = 60
	f.pg = 35
	f.hoja.oro = 4000
	f.hoja.items = []
	f.hoja.armadura = "Sin armadura"
	f.hoja.erase("equipo")
	f.recursos.defensas = {}
	m.escena.fichas.append(f)
	m.elegido = 0
	m.marcar()
	var tienda = m.mercado
	m.ui.botones.mercado.pressed.emit()
	assert(tienda.visible and tienda.ofertas.get_child_count()==9)
	var anterior = m.combate.ca(0)
	tienda.elegir("yelmo")
	tienda.operar(false)
	assert(Eq.buscar(f,"yelmo")>=0 and not f.hoja.has("equipo") and m.combate.ca(0)==anterior)
	tienda.revertir()
	f.hoja.equipo = Eq.inicial(f.hoja)
	tienda.elegir("pocion_luz")
	await captura("mercado")
	tienda.comprar.pressed.emit()
	assert(f.hoja.oro==3840 and Eq.buscar(f,"pocion_luz")>=0)
	tienda.vender.pressed.emit()
	assert(f.hoja.oro==3920 and Eq.buscar(f,"pocion_luz")==-1)
	tienda.revertir()
	assert(f.hoja.oro==3840 and Eq.buscar(f,"pocion_luz")==0)
	tienda.sortear()
	assert(m.escena.reserva.items.size()==1)
	tienda.revertir()
	assert(m.escena.reserva.items.is_empty())
	m.cancelar()
	m.elegido = 0
	var h = m.hoja
	var ca = m.combate.ca(0)
	h.abrir()
	h.tabs.current_tab = 2
	h.galeria.show()
	await captura("inventario")
	for id in T.DATOS:
		if id!="pocion_luz": h.agregar_id(id)
		if Eq.tipo(id) in T.RANURAS and id!="anillo_sangre": h.equipar(id)
	h.aplicar()
	assert(not h.visible and T.vinculados(f.hoja.equipo)==3)
	assert(m.combate.ca(0)==ca+3)
	var bot = m.botin
	bot.recargar()
	bot.origen.select(1)
	bot.destino.select(0)
	bot.actualizar()
	bot.objetos.select(Eq.buscar(f,"anillo_zafiro"))
	bot.transferir(false)
	assert(Eq.buscar(f,"anillo_zafiro")>=0 and bot.reserva().items.is_empty())
	assert(T.atributo(f.hoja,"fue")==f.hoja.fue+2)
	m.combate.recibir(0,10,0)
	assert(f.pg==30)
	m.combate.recibir(0,20,7)
	assert(f.pg==30)
	h.abrir()
	h.usar_objeto("pocion_luz")
	assert(m.magia.listo)
	m.magia.lanzar()
	assert(f.pg>30 and f.recursos.brillo==10 and m.luz.portatiles.size()==1)
	assert(Eq.buscar(f,"pocion_luz")==-1)
	m.magia.deshacer()
	assert(f.pg==30 and not f.recursos.has("brillo") and Eq.buscar(f,"pocion_luz")>=0)
	m.cancelar()
	f.estado.condiciones.poisoned = 3
	assert(Libro.lanzar(m.combate,0,[0],2,0,"",5,0,5,"pocion_verde")=="")
	assert(not f.estado.condiciones.has("poisoned") and f.recursos.brillo==5)
	for i in 2:
		f.pg = 5
		assert(Libro.lanzar(m.combate,0,[0],2,0,"",5,0,5,"esmeralda")=="")
	assert(T.cargas(f,"esmeralda")==0 and Eq.buscar(f,"esmeralda")>=0)
	assert(Libro.lanzar(m.combate,0,[0],2,0,"",5,0,5,"esmeralda")!="")
	m.combate.deshacer()
	assert(T.cargas(f,"esmeralda")==1)
	h.abrir()
	h.equipar("anillo_sangre")
	h.equipar("anillo_zafiro")
	assert(h.equipo.anillo=="anillo_sangre")
	h.aplicar()
	tienda.abrir()
	tienda.elegir("anillo_sangre")
	assert(tienda.vender.disabled and tienda.romper.visible)
	tienda.purificar()
	assert(f.hoja.equipo.anillo=="" and f.hoja.oro==3790)
	assert(m.archivos.guardar(1,m.datos))
	var d = m.archivos.cargar(1)
	assert(m.abrir(d.mapa,d))
	f = m.escena.fichas[0]
	assert(T.cargas(f,"esmeralda")==1 and f.recursos.brillo==5)
	m.viajes.abrir()
	m.viajes.seleccionar("PC")
	m.viajes.directo()
	f = m.escena.fichas[0]
	assert(f.hoja.equipo.botas=="botas_aladas" and T.cargas(f,"esmeralda")==1)
	R.descanso(f)
	assert(T.cargas(f,"esmeralda")==2 and not f.recursos.has("brillo"))
	assert(m.archivos.valida(m.datos))
	f.recursos.gastadas = {"esmeralda":4}
	assert(not m.archivos.valida(m.datos))
	print("RELIQUIAS OK")
	quit()
