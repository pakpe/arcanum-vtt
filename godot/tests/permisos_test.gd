extends SceneTree

var directorio_temporal := ""

const P = preload("res://paquete.gd")

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	var m = preload("res://mesa.tscn").instantiate()
	var b = m.biblioteca
	directorio_temporal = "res://.godot/permisos_%d"%Time.get_ticks_usec()
	b.base = directorio_temporal
	root.add_child(m)
	for i in 4: await process_frame
	var r = m.permisos
	var ui = m.panel_permisos
	var anterior = m.datos.duplicate(true)
	ui.abrir()
	ui.hide()
	assert(m.datos==anterior and not m.datos.has("participantes"))
	assert(r.vista("máster").is_empty() and r.agregar("Ana","máster")=="")
	var observador = r.agregar("Luis","observador")
	var jugador = r.agregar("Ana","jugador")
	assert(r.agregar(" ana ","jugador")=="" and r.grupo().size()==2)
	var f = b.instanciar(b.plantillas.keys()[0])
	f.x = 0.4
	f.y = 0.5
	f.tipo = "PC"
	f.hoja.notas = "SECRETO"
	m.escena.cronica = "SECRETO"
	m.escena.fichas.append(f)
	m.elegido = 0
	m.marcar()
	assert(not r.asignar(0,observador,true))
	assert(r.asignar(0,jugador,false))
	assert(r.vista(jugador).fichas.is_empty())
	m.todo_niebla(false)
	assert(not r.puede_mover(jugador,0))
	ui.abrir()
	ui.recargar(jugador,0)
	ui.movimiento.button_pressed = true
	ui.guardar()
	assert(r.puede_mover(jugador,0))
	var clave = f.control.id
	assert(not r.mover(observador,clave,Vector2i.RIGHT))
	assert(not r.mover("desconocido",clave,Vector2i.RIGHT))
	assert(not r.mover(jugador,clave,Vector2i(9,0)))
	var x = f.x
	ui.probar(Vector2i.RIGHT)
	assert(f.x>x)
	if "--captura" in OS.get_cmdline_user_args():
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		ui.get_texture().get_image().save_png("res://.godot/permisos.png")
	ui.hide()
	m.duplicar()
	var otra = m.escena.fichas[1]
	var otro = r.agregar("Juan","jugador")
	assert(not r.mover(otro,clave,Vector2i.DOWN))
	assert(r.asignar(0,otro,true) and not r.puede_mover(jugador,0))
	assert(not r.mover(jugador,clave,Vector2i.DOWN))
	assert(r.asignar(0,jugador,true))
	clave = f.control.id
	var muro = (m.posicion(f).x+m.config.paso*0.5)/m.mapa.get_size().x
	m.luz.datos.muros.append([muro,0.0,muro,1.0])
	m.actualizar()
	assert(not r.mover(jugador,clave,Vector2i.RIGHT))
	m.luz.datos.muros.clear()
	m.actualizar()
	r.cambiar(otro,"retirar")
	assert(not otra.has("control") and not r.puede_mover(jugador,1))
	var publica = r.vista(observador)
	assert(publica.fichas.size()==2)
	for dato in publica.fichas: assert(dato.size()==2 and dato.has("x") and dato.has("y"))
	var personal = r.vista(jugador)
	assert(personal.fichas[0].pg==f.pg and personal.fichas[1].size()==2)
	assert(not "SECRETO" in JSON.stringify(personal) and not jugador in JSON.stringify(personal))
	m.pausa.button_pressed = true
	assert(r.vista(jugador)=={"modo":"pausa"} and not r.mover(jugador,clave,Vector2i.UP))
	m.pausa.button_pressed = false
	m.cronicas.publico = "Solo esta pista"
	assert(not r.vista(jugador).has("fichas") and not r.puede_mover(jugador,0))
	m.cronicas.publico = ""
	f.estado.condiciones.invisible = 0
	assert(r.vista(jugador).fichas.size()==1 and not r.puede_mover(jugador,0))
	f.estado.condiciones.clear()
	f.estado.condiciones.restrained = 0
	assert(not r.puede_mover(jugador,0))
	f.estado.condiciones.clear()
	m.combate.iniciar()
	if m.combate.activo()==0: m.combate.avanzar(1)
	assert(not r.puede_mover(jugador,0))
	m.combate.terminar()
	assert(r.asignar(0,jugador,true) and not r.mover(jugador,clave,Vector2i.UP))
	clave = f.control.id
	var mapa = m.datos.mapa
	var segundo = m.catalogo.maps.keys().filter(func(k): return k!=mapa and b.pertenece("maps",k))[0]
	assert(m.abrir(segundo))
	var copia = otra.duplicate(true)
	m.escena.fichas.append(copia)
	m.marcar()
	assert(r.asignar(0,jugador,true))
	assert(not r.mover(jugador,clave,Vector2i.UP))
	assert(m.archivos.guardar(1,m.datos))
	var guardada = m.archivos.cargar(1)
	assert(guardada.escenas[mapa].fichas[0].control.id==clave)
	var invalida = guardada.duplicate(true)
	invalida.participantes[jugador].rol = "máster"
	assert(not m.archivos.valida(invalida))
	invalida.participantes[jugador].rol = "observador"
	assert(not m.archivos.valida(invalida))
	invalida.participantes[jugador].rol = "jugador"
	invalida.escenas[segundo].fichas[0].control.id = clave
	assert(not m.archivos.valida(invalida))
	m.restaurar(guardada)
	assert(r.grupo().size()==2 and m.escena.fichas[0].control.titular==jugador)
	var zip = b.base+"/permisos.zip"
	assert(P.exportar(b.base,b.historia,zip,true))
	assert(P.importar(b.base,zip,"Copia")=="Copia")
	r.cambiar(jugador,"observador")
	for escena in m.datos.escenas.values():
		for token in escena.fichas: assert(not token.has("control"))
	r.cambiar(jugador,"retirar")
	assert(r.vista(jugador).is_empty())
	b.cargar_historia("Copia")
	b.elegir_historia("Copia")
	var importada = m.archivos.cargar(1)
	assert(importada.participantes[jugador].rol=="jugador" and m.archivos.valida(importada))
	print("PERMISOS OK")
	quit()

func _finalize() -> void:
	if not directorio_temporal.is_empty():
		preload("res://tests/limpieza_temporal.gd").limpiar(directorio_temporal)
