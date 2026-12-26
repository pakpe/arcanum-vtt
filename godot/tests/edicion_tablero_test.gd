extends SceneTree

var dir := "res://.godot/edicion_tablero_%d" % Time.get_ticks_usec()
var m

func _initialize() -> void:
	call_deferred("probar")

func raton(uv: Vector2,pulsado := true) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = m.origen+uv*m.dimensiones()
	e.pressed = pulsado
	m.entrada(e)

func mover(uv: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = m.origen+uv*m.dimensiones()
	m.entrada(e)

func tecla(codigo: int) -> void:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.ctrl_pressed = true
	e.pressed = true
	m._unhandled_key_input(e)

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	m.biblioteca.base = dir
	root.add_child(m)
	for i in 5: await process_frame
	var c = m.capas
	var fx = m.efectos
	var h = m.edicion
	c.abrir()
	c.mostrar(false,"Objetos")
	c.iniciar(2)
	raton(Vector2(.2,.2))
	raton(Vector2(.2,.2),false)
	assert(c.objetos().size()==1 and h.historial.size()==1 and c.activa("Objetos"))
	var original: Dictionary = c.objetos()[0]
	h.revertir(false)
	assert(c.objetos().is_empty() and h.futuros.size()==1 and not c.activa("Objetos"))
	h.revertir(true)
	assert(c.objetos().size()==1 and is_same(c.objetos()[0],original) and c.activa("Objetos"))
	var tam_anterior: float = original.tam
	c.modificar(2.0,"tam")
	h.revertir(false)
	assert(original.tam==tam_anterior)
	h.revertir(true)
	assert(original.tam==2.0)
	var y_anterior: float = original.y
	raton(Vector2(original.x,original.y))
	h.revertir(false)
	assert(original.tam==2.0 and m.aviso.text.contains("Terminá"))
	mover(Vector2(.2,.3))
	raton(Vector2(.2,.3),false)
	assert(original.y>y_anterior)
	h.revertir(false)
	assert(is_equal_approx(original.y,y_anterior))
	h.revertir(true)
	assert(original.y>y_anterior)
	original.evento_id = "origen"
	tecla(KEY_C)
	tecla(KEY_V)
	assert(h.pendiente)
	raton(Vector2(.75,.75))
	raton(Vector2(.75,.75),false)
	assert(c.objetos().size()==2 and original.evento_id=="origen")
	var copia: Dictionary = c.objetos()[1]
	assert(not copia.has("evento_id") and not is_same(original,copia) and copia.tam==2.0)
	tecla(KEY_Z)
	assert(c.objetos().size()==1)
	tecla(KEY_Y)
	assert(c.objetos().size()==2 and is_same(c.objetos()[1],copia))
	# No deshacer sobre un estado alterado fuera del historial.
	copia.giro = 45.0
	h.revertir(false)
	assert(c.objetos().size()==2 and m.aviso.text.contains("cambiaron"))
	copia.giro = 0.0
	h.revertir(false)
	assert(c.objetos().size()==1)
	c.elegir(original)
	c.retirar()
	assert(c.objetos().is_empty())
	h.revertir(false)
	assert(c.objetos().size()==1 and is_same(c.objetos()[0],original))
	c.iniciar(5)
	raton(Vector2(.4,.4))
	raton(Vector2(.4,.4),false)
	assert(h.futuros.is_empty())
	c.texto.text = "Nota privada"
	c.texto.text_changed.emit(c.texto.text)
	h.copiar()
	h.pegar()
	raton(Vector2(.7,.4))
	raton(Vector2(.7,.4),false)
	assert(c.objetos().back().tipo==5 and c.objetos().back().texto=="Nota privada")
	assert(c.objetos().back().capa=="Notas privadas")
	assert(c.valida(m.escena))
	fx.abrir()
	# Las notas privadas también se pueden pegar desde el panel de efectos.
	h.pegar()
	raton(Vector2(.9,.4))
	raton(Vector2(.9,.4),false)
	assert(c.objetos().back().tipo==5 and fx.clase=="")
	h.revertir(false)
	h.revertir(true)
	assert(c.objetos().back().tipo==5 and fx.clase=="")
	var a = fx.areas
	a.herramienta.get_child(2).pressed.emit()
	raton(Vector2(.5,.5))
	raton(Vector2(.62,.5),false)
	assert(a.datos().size()==1)
	var area: Dictionary = a.datos()[0]
	fx.aplicar("Escarcha")
	h.revertir(false)
	assert(area.efecto_visual=="Fuego")
	h.revertir(true)
	assert(area.efecto_visual=="Escarcha")
	h.copiar()
	h.pegar()
	raton(Vector2(.98,.98))
	raton(Vector2(.98,.98),false)
	assert(a.datos().size()==2 and a.valida(m.escena))
	for par in a.datos()[1].puntos: assert(par[0]>=0 and par[0]<=1 and par[1]>=0 and par[1]<=1)
	h.revertir(false)
	assert(a.datos().size()==1)
	h.revertir(true)
	assert(a.datos().size()==2)
	a.retirar(a.datos()[1])
	assert(a.datos().size()==1)
	h.revertir(false)
	assert(a.datos().size()==2)
	fx.nueva_puerta()
	raton(Vector2(.3,.6))
	raton(Vector2(.4,.6),false)
	assert(fx.puertas().size()==1)
	var puerta: Dictionary = fx.puertas()[0]
	fx.bloquear()
	assert(not puerta.bloqueada)
	h.revertir(false)
	assert(puerta.bloqueada)
	fx.bloquear()
	fx.alternar()
	h.revertir(false)
	assert(puerta.abierta and m.aviso.text.contains("cambiaron"))
	fx.alternar()
	h.revertir(false)
	assert(puerta.bloqueada and not puerta.abierta)
	puerta.evento_id = "puerta-original"
	h.copiar()
	h.pegar()
	raton(Vector2(.8,.8))
	raton(Vector2(.8,.8),false)
	assert(fx.puertas().size()==2 and not fx.puertas()[1].has("evento_id"))
	h.revertir(false)
	assert(fx.puertas().size()==1)
	h.revertir(true)
	assert(fx.puertas().size()==2 and m.archivos.valida(m.datos))
	fx.retirar()
	assert(fx.puertas().size()==1)
	h.revertir(false)
	assert(fx.puertas().size()==2)
	m.escena.cofres = [{"nombre":"Cofre","items":[["Soga",1]],"oro":5,"x":.2,"y":.8,"evento_id":"cofre-original"}]
	var cofre: Dictionary = m.escena.cofres[0]
	fx.seleccionar("cofres",cofre)
	h.copiar()
	h.pegar()
	raton(Vector2(.6,.8))
	raton(Vector2(.6,.8),false)
	assert(m.escena.cofres.size()==2 and m.escena.cofres[1].oro==5)
	assert(not m.escena.cofres[1].has("evento_id") and not is_same(m.escena.cofres[1].items,cofre.items))
	h.revertir(false)
	assert(m.escena.cofres.size()==1)
	h.revertir(true)
	assert(m.escena.cofres.size()==2 and m.archivos.valida(m.datos))
	for i in 35:
		var paso: Dictionary = h.preparar("cofres",cofre)
		cofre.oro = i+10
		h.registrar(paso)
	assert(h.historial.size()==30)
	h.revertir(false)
	assert(cofre.oro==43)
	h.revertir(true)
	assert(cofre.oro==44)
	var mapa: String = m.datos.mapa
	var otro := ""
	for id in m.catalogo.maps:
		if id!=mapa and m.catalogo.maps[id].get("historia","")==m.datos.historia:
			otro = id
			break
	assert(otro!="" and m.abrir(otro))
	assert(h.historial.is_empty() and h.futuros.is_empty() and not h.portapapeles.is_empty())
	fx.abrir()
	h.pegar()
	raton(Vector2(.5,.5))
	raton(Vector2(.5,.5),false)
	assert(m.escena.cofres.size()==1 and m.escena.cofres[0].oro==5)
	assert(m.abrir(otro,m.datos.duplicate(true)))
	assert(h.portapapeles.is_empty())
	print("EDICION TABLERO OK")
	quit()

func _finalize() -> void:
	preload("res://tests/limpieza_temporal.gd").limpiar(dir)
