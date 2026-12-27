extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func captura(nombre: String,control) -> void:
	if DisplayServer.get_name()=="headless": return
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	assert(control.get_texture().get_image().save_png("user://"+nombre+".png")==OK)

func probar() -> void:
	AudioServer.set_bus_mute(0,true)
	var m = preload("res://mesa.tscn").instantiate()
	root.add_child(m)
	for i in 5: await process_frame
	for id in m.catalogo.maps:
		if m.catalogo.maps[id].name=="11 muelle plano": m.abrir(id)
	m.todo_niebla(false)
	m.escena.rejilla = false
	m.cambiar_tab("maps")
	m.actualizar()
	await captura("muelle_wide",root)
	var d = m.dado
	var b = d.bandeja
	for n in b.TIPOS:
		assert(d.formas[n].size()==(10 if n==100 else n))
		for cara in d.formas[n]:
			assert(is_equal_approx(cara.base.determinant(),1))
			for punto in cara.vertices:
				assert(absf((punto-cara.centro).dot(cara.base.z))<.001)
	d.selector.pressed.emit()
	assert(b.visible and b.seleccion()==[20])
	b.limpiar()
	assert(b.get_ok_button().disabled)
	for n in b.TIPOS: b.cambiar(n,1)
	b.ajuste.value = 3
	await captura("selector_dados",b)
	assert(b.size.y<=430)
	b.hide()
	b.tirar()
	assert(d.girando and d.tirada.size()==7)
	var total := 3
	for dado in d.tirada:
		total += int(dado.valor)
		if dado.tipo==100: assert(dado.valor%10==0 and dado.valor<=90)
		else: assert(dado.valor>=1 and dado.valor<=dado.tipo)
	assert(d.resultado==total)
	await create_timer(d.duracion+0.15).timeout
	assert(not d.girando)
	await captura("siete_dados",root)
	m.ui.reducido.button_pressed = true
	b.percentil()
	b.tirar()
	assert(d.expresion=="D100" and d.resultado in range(1,101),d.detalle)
	assert(d.sumar_percentil(0,10)==100 and d.sumar_percentil(90,10)==90 and d.sumar_percentil(0,1)==1)
	b.limpiar()
	for i in 22: b.cambiar(6,1)
	assert(b.seleccion().size()==20)
	b.ajuste.value = -4
	b.tirar()
	assert(d.resultado>=16 and d.resultado<=116 and d.expresion=="20D6 -4")
	await captura("veinte_dados",root)
	d.lanzar([4],-2)
	assert(d.resultado in range(-1,3))
	print("DADOS MIXTOS OK")
	quit()
