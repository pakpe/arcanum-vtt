extends SceneTree

var m
var fallos := 0

func _initialize() -> void:
	call_deferred("probar")

func comprobar(condicion: bool, mensaje: String) -> void:
	if not condicion:
		fallos += 1
		push_error(mensaje)

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 3: await process_frame
	m.archivos.base = "res://.godot/niebla_jugadores_%d_" % Time.get_ticks_usec()
	m.config.iman = true
	var paso: float = m.config.paso
	var tam: Vector2 = m.mapa.get_size()
	var primero = m.biblioteca.instanciar("eirik")
	primero.tipo = "PC"
	primero.x = 0.25
	primero.y = 0.25
	var segundo = m.biblioteca.instanciar("eirik")
	segundo.tipo = "PC"
	segundo.x = 0.75
	segundo.y = 0.75
	var npc = m.biblioteca.instanciar("eirik")
	npc.tipo = "NPC"
	npc.x = 0.75
	npc.y = 0.25
	m.escena.fichas.append_array([primero,segundo,npc])
	m.marcar()
	var a: Vector2 = m.posicion(primero)
	var b: Vector2 = m.posicion(segundo)
	comprobar(not m.niebla.oculta(a) and not m.niebla.oculta(b),"cada jugador revela su zona")
	comprobar(not m.niebla.oculta(a+Vector2(2,2)*paso),"dos casillas en cada dirección")
	comprobar(m.niebla.oculta(a+Vector2(3,0)*paso),"no revelar más de dos casillas")
	comprobar(m.niebla.oculta(m.posicion(npc)),"un personaje no jugador no revela")
	primero.x += paso*4/tam.x
	m.marcar()
	comprobar(not m.niebla.oculta(a) and not m.niebla.oculta(m.posicion(primero)+Vector2(2,0)*paso),"el recorrido permanece descubierto")
	var zona_segundo: Vector2 = m.posicion(segundo)
	segundo.y -= paso*3/tam.y
	m.marcar()
	comprobar(not m.niebla.oculta(zona_segundo) and not m.niebla.oculta(m.posicion(segundo)),"el segundo jugador también revela al moverse")
	var jugador: String = m.permisos.agregar("Ana","jugador")
	comprobar(m.permisos.asignar(0,jugador,true),"asignar personaje para movimiento remoto")
	var borde_remoto: Vector2 = m.posicion(primero)+Vector2(3,0)*paso
	comprobar(m.niebla.oculta(borde_remoto),"el borde remoto empieza cubierto")
	comprobar(m.permisos.mover(jugador,primero.control.id,Vector2i.RIGHT),"mover desde el visor de jugador")
	comprobar(not m.niebla.oculta(borde_remoto),"el movimiento remoto revela niebla")
	m.todo_niebla(true)
	m.marcar()
	comprobar(m.niebla.oculta(m.posicion(primero)),"cubrir manualmente no se revierte sin movimiento")
	primero.x += paso/tam.x
	m.marcar()
	comprobar(not m.niebla.oculta(m.posicion(primero)),"volver a revelar después de cubrir")
	var posicion_guardada: Vector2 = m.posicion(primero)
	m.escribir(1)
	m.nueva()
	m.retomar()
	comprobar(not m.niebla.oculta(posicion_guardada) and m.niebla.oculta(Vector2(10,10)),"el recorrido se guarda y recupera")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.archivos.ruta(1)))
	print("NIEBLA JUGADORES OK" if fallos==0 else "Fallos %s" % fallos)
	quit(fallos)
