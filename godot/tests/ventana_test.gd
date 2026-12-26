extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	root.mode = Window.MODE_WINDOWED
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	var errores := 0
	for tam in [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(1600,900),Vector2i(1280,960),Vector2i(1024,600)]:
		root.size = tam
		for i in 10: await process_frame
		var filas := floori(m.lista.size.y/61)
		print(root.size," / ",m.size," / ",m.tablero.size," / ",filas)
		if m.size.x<1099 or m.size.y<719 or absf(m.size.aspect()-Vector2(root.size).aspect())>0.01: errores+=1
		if root.size==Vector2i(1920,1080) and (filas<13 or m.tablero.size.x<1480): errores+=1
		if tam.x==1280 and tam.y==720: m.ui.zoom(1.2)
		if not is_equal_approx(m.zoom,1.2): errores+=1
		m.elegido = -1
	print("VENTANA OK" if not errores else "Fallos %d"%errores)
	quit(errores)
