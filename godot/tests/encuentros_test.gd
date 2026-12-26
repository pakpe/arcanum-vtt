extends SceneTree

const P = preload("res://paquete.gd")
const Plan = preload("res://encuentro.gd")
var m
var panel

func _initialize() -> void:
	call_deferred("probar")

func colocar(x: float,ronda: int,oculto: bool) -> void:
	panel.ronda.value = ronda
	panel.secreto.button_pressed = oculto
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = m.origen+m.dimensiones()*Vector2(x,0.45)
	m.entrada(e)

func probar() -> void:
	m = load("res://mesa.tscn").instantiate()
	var b = m.biblioteca
	b.base = "user://encuentros_"+Crypto.new().generate_random_bytes(8).hex_encode()
	root.add_child(m)
	for i in 5: await process_frame
	m.todo_niebla(false)
	m.config.iman = false
	var aliado = b.instanciar(b.plantillas.keys()[0])
	aliado.merge({"x":0.12,"y":0.3,"tipo":"PC","pg":23},true)
	m.escena.fichas.append(aliado)
	m.escena.cronica = "Secreto del grupo"
	m.marcar()
	panel = m.encuentros
	m.ui.botones.encuentros.pressed.emit()
	assert(panel.visible and panel.actor.item_count>0)
	panel.nombre.text = "Emboscada"
	panel.nombre.text_changed.emit(panel.nombre.text)
	panel.plantilla.pressed.emit()
	colocar(0.3,1,false)
	colocar(0.5,1,true)
	colocar(0.7,2,false)
	colocar(0.85,4,false)
	assert(m.escena.fichas.size()==1 and panel.borrador.enemigos.size()==4)
	panel.oro.value = 17
	panel.cantidad.value = 3
	panel.premiar()
	panel.guardar()
	assert(panel.libro.has("Emboscada"))
	panel.nuevo()
	panel.cargar(panel.libro["Emboscada"])
	assert(panel.borrador.items.size()==1)
	if DisplayServer.get_name()!="headless":
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		var img = root.get_texture().get_image()
		img.get_region(Rect2i(img.get_width()-360,0,360,min(920,img.get_height()))).save_png("user://encuentros.png")
	panel.desplegar()
	assert(m.escena.fichas.size()==3 and m.archivos.valida(m.datos))
	assert(m.visible_en_visor(m.escena.fichas[1]) and not m.visible_en_visor(m.escena.fichas[2]))
	m.elegido = 2
	m.duplicar()
	assert(m.escena.fichas.size()==3)
	m.panel_combate.abrir()
	m.panel_combate.iniciar()
	assert(m.combate.datos.orden.size()==2 and m.combate.orden_de(2)<0)
	m.panel_combate.avanzar(1)
	m.panel_combate.avanzar(1)
	assert(m.escena.fichas.size()==4 and m.combate.datos.orden.size()==3)
	m.panel_combate.avanzar(-1)
	m.panel_combate.avanzar(1)
	assert(m.escena.fichas.size()==4)
	panel.abrir()
	panel.revelar(2)
	assert(m.visible_en_visor(m.escena.fichas[2]) and m.combate.orden_de(2)>=0)
	panel.enviar(panel.siguiente())
	assert(m.escena.fichas.size()==5)
	panel.entregar()
	panel.entregar()
	assert(m.escena.reserva.oro==17 and m.escena.reserva.items.size()==1)
	aliado.pg = 9
	m.escena.fichas[1].pg = 0
	assert(m.archivos.guardar(1,m.datos))
	var zip = b.base+"/encuentros.zip"
	assert(P.exportar(b.base,b.historia,zip,true))
	assert(P.importar(b.base,zip,"Copia")=="Copia")
	b.cargar_historia("Copia")
	b.elegir_historia("Copia")
	var d = m.archivos.cargar(1)
	assert(not d.is_empty() and m.abrir(d.mapa,d))
	panel.abrir()
	assert(panel.libro.has("Emboscada") and panel.siguiente()==0)
	panel.reiniciar()
	assert(m.escena.fichas.size()==3 and m.escena.fichas[1].pg>0)
	assert(m.escena.fichas[0].pg==9 and m.escena.cronica=="Secreto del grupo")
	assert(m.escena.fichas[2].oculto_dm and panel.siguiente()==2)
	panel.entregar()
	assert(m.escena.reserva.oro==17 and m.escena.reserva.items.size()==1)
	assert(m.archivos.valida(m.datos))
	var malo = m.datos.duplicate(true)
	malo.escenas[d.mapa].encuentro.plan.enemigos[0].ronda = -5
	assert(not m.archivos.valida(malo))
	panel.finalizar()
	assert(m.escena.fichas.size()==1 and m.archivos.valida(m.datos))
	print("ENCUENTROS OK")
	quit()
