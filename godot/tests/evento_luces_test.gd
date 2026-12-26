extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	var m = load("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 4: await process_frame
	m.luz.datos.luces.append({"x":0.5,"y":0.5,"tipo":0,"radio":3.0,"potencia":100.0,"encendida":false})
	m.escena.evento_luces = {"ronda":2,"ejecutado":false,"suspendido":false}
	m.combate.datos.ronda = 1
	m.ejecutar_evento_luces()
	assert(not m.luz.datos.luces[0].encendida)
	m.combate.datos.ronda = 2
	m.escena.evento_luces.suspendido = true
	m.ejecutar_evento_luces()
	assert(not m.luz.datos.luces[0].encendida)
	m.escena.evento_luces.suspendido = false
	m.ejecutar_evento_luces()
	assert(m.luz.datos.luces[0].encendida and m.escena.evento_luces.ejecutado)
	m.luz.datos.luces[0].encendida = false
	m.ejecutar_evento_luces()
	assert(not m.luz.datos.luces[0].encendida)
	print("EVENTO LUCES OK")
	quit()
