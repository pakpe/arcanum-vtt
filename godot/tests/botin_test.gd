extends SceneTree
var errores := 0
func _initialize() -> void:
	call_deferred("probar")
func verificar(ok: bool,s: String) -> void:
	if not ok:
		errores += 1
		push_error(s)
func probar() -> void:
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 4: await process_frame
	m.archivos.base = "res://.godot/botin_%d_"%Time.get_ticks_usec()
	m.seleccionar(m.catalogo.actors.keys().find("eirik"))
	var e := InputEventMouseButton.new()
	e.pressed = true
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = m.tablero.size/2
	m.entrada(e)
	var b = m.botin
	b.colocar = true
	b.colocar_en(e.position+Vector2(100,0))
	verificar(m.escena.cofres.size()==1,"colocar")
	b.recargar()
	b.monedas.value = 50
	b.reserva().oro = 100
	b.origen.select(0)
	b.destino.select(2)
	b.transferir(true)
	verificar(m.escena.cofres[0].oro==50 and b.reserva().oro==50,"oro")
	var c = m.combate
	verificar("50 monedas" in c.datos.registro[0] and "Reserva" in c.datos.registro[0],"registro de oro")
	b.monedas.value = 51
	b.transferir(true)
	b.deshacer()
	verificar(b.reserva().oro==100 and m.escena.cofres[0].oro==0 and b.revertir.disabled,"rechazo conserva deshacer")
	b.monedas.value = 50
	b.transferir(true)
	var f = m.escena.fichas[0]
	f.pg = 0
	var original = f.hoja.duplicate(true)
	f.hoja.items = [["Espada larga",1,"espada_larga"]]
	f.hoja.equipo.original = false
	f.hoja.equipo.arma = "espada_larga"
	f.hoja.equipo.escudo = ""
	f.hoja.equipo.doble = true
	var equipada = f.hoja.duplicate(true)
	b.origen.select(1)
	b.destino.select(2)
	b.actualizar()
	b.objetos.select(f.hoja.items.size()-1)
	b.transferir(false)
	verificar(f.hoja.equipo.arma=="" and not f.hoja.equipo.doble,"desequipar")
	b.deshacer()
	verificar(f.hoja==equipada and m.escena.cofres[0].items.is_empty(),"restaurar arma y empuñadura")
	f.hoja.items.append(["Espada larga",1,"espada_larga"])
	b.transferir(false)
	verificar(f.hoja.equipo.arma=="espada_larga" and f.hoja.items.size()==1,"conservar otra copia equipada")
	b.deshacer()
	f.hoja = original
	var total = f.hoja.items.size()
	b.recargar()
	b.origen.select(1)
	b.destino.select(2)
	b.actualizar()
	b.objetos.select(0)
	b.cantidad.value = 1
	b.transferir(false)
	verificar(f.hoja.items.size()==total-1 and m.escena.cofres[0].items.size()==1,"saquear")
	b.origen.select(2)
	b.destino.select(1)
	b.actualizar()
	b.objetos.select(0)
	b.transferir(false)
	verificar(f.hoja.items.size()==total,"devolver")
	b.reserva().items.append(["Gema",8])
	b.origen.select(0)
	b.destino.select(1)
	b.actualizar()
	b.cantidad.value = 3
	b.transferir(false)
	verificar(b.reserva().items[0][1]==5 and f.hoja.items.back()[1]==3,"pila parcial")
	c.deshacer()
	verificar(b.reserva().items[0][1]==8 and f.hoja.items.size()==total,"deshacer desde combate")
	var registro = c.datos.registro.duplicate()
	verificar(m.archivos.guardar(1,m.datos),"guardar")
	m.restaurar(m.archivos.cargar(1))
	verificar(m.escena.cofres[0].oro==50 and m.escena.reserva.oro==50,"restaurar")
	verificar(c.datos.registro==registro and c.ultimo.is_empty(),"historial persistente sin deshacer obsoleto")
	m.escena.cofres[0].oro = -1
	verificar(not m.archivos.valida(m.datos),"validación")
	print("BOTIN OK" if errores==0 else "Fallos %d"%errores)
	quit(errores)
