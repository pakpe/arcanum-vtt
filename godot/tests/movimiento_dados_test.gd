extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	root.size = Vector2i(1280,720)
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 5: await process_frame
	var d = m.dado
	d.azar.seed = 1843
	d.lanzar([20])
	var camino: PackedVector2Array = d.tirada[0].recorrido
	assert(camino.size()==roundi(d.duracion*d.PASOS)+1)
	var extremo := 0.0
	var longitud := 0.0
	for i in range(1,camino.size()):
		extremo = maxf(extremo,camino[i].x)
		longitud += camino[i].distance_to(camino[i-1])
	assert(extremo>1100 and camino[-1].x<extremo-20)
	assert(longitud>1200)
	var resultado: int = d.resultado
	d.tiempo = d.duracion
	d._process(0)
	assert(not d.girando and d.resultado==resultado)
	d.azar.seed = 2026
	d.lanzar([4,6,8,10,12,20,100])
	var contacto := false
	for paso in range(1,d.tirada[0].recorrido.size()-1):
		for i in d.tirada.size():
			for j in range(i+1,d.tirada.size()):
				var a: PackedVector2Array = d.tirada[i].recorrido
				var b: PackedVector2Array = d.tirada[j].recorrido
				var normal := (b[paso]-a[paso]).normalized()
				var antes := ((b[paso]-b[paso-1])-(a[paso]-a[paso-1])).dot(normal)
				var despues := ((b[paso+1]-b[paso])-(a[paso+1]-a[paso])).dot(normal)
				if a[paso].distance_to(b[paso])<d.radio_simulado*2.08 and antes<-.01 and despues>.01:
					contacto = true
	assert(contacto)
	d.tiempo = d.duracion
	d._process(0)
	d.azar.seed = 321
	var tipos := []
	for i in 20: tipos.append(6)
	d.lanzar(tipos)
	assert(d.tirada.size()==20)
	var minimo: Vector2 = Vector2.ONE*(d.radio_simulado+8)
	var maximo: Vector2 = d.SUPERFICIE-Vector2(d.radio_simulado+8,d.radio_simulado+65)
	for dado in d.tirada:
		var recorrido: PackedVector2Array = dado.recorrido
		assert(recorrido.size()==roundi(d.duracion*d.PASOS)+1)
		for posicion in recorrido:
			assert(posicion.x>=minimo.x-.01 and posicion.x<=maximo.x+.01)
			assert(posicion.y>=minimo.y-.01 and posicion.y<=maximo.y+.01)
	d.tiempo = .8
	var muestra: Vector2 = d.posicion_dado(d.tirada[0])
	d.tiempo = .5
	d._process(.3)
	assert(d.posicion_dado(d.tirada[0]).distance_to(muestra)<.01)
	print("MOVIMIENTO DADOS OK · recorrido ",roundi(longitud)," · choque ",contacto)
	m.queue_free()
	await process_frame
	quit()
