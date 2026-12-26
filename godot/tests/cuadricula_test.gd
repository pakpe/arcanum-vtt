extends SceneTree
const C = preload("res://cuadricula.gd")
var errores := 0
var mesa

func _initialize() -> void:
	call_deferred("probar")

func validar(ok: bool, caso: String) -> void:
	if not ok:
		push_error(caso)
		errores += 1

func pulsar(p: Vector2, presionado: bool) -> void:
	var evento := InputEventMouseButton.new()
	evento.button_index = MOUSE_BUTTON_LEFT
	evento.pressed = presionado
	evento.position = p
	mesa.entrada(evento)

func probar() -> void:
	mesa = preload("res://mesa.tscn").instantiate()
	root.add_child(mesa)
	await process_frame
	await process_frame
	mesa.archivos.base = "res://.godot/grid_%s_" % Time.get_ticks_usec()
	mesa.refrescar_slots()
	var id = mesa.datos.mapa
	var vieja = mesa.datos.duplicate(true)
	vieja.escenas[id].erase("cuadricula")
	validar(mesa.archivos.valida(vieja),"carga anterior")
	mesa.restaurar(vieja)
	validar(not mesa.config.iman and mesa.config.paso == 80,"sin mover fichas anteriores")
	mesa.restablecer()
	mesa.controles.paso.value = 120
	mesa.controles.x.value = 15
	mesa.controles.y.value = -10
	var c: Dictionary = mesa.config
	validar(C.ajustar(Vector2.ZERO,Vector2(1920,1920),c)==Vector2(75,170),"origen desplazado")
	validar(C.ajustar(Vector2(1920,1920),Vector2(1920,1920),c)==Vector2(1755,1850),"borde")
	var delta := Vector2(360,480)
	validar(C.resultado(1,delta,c).begins_with("25.0 pies"),"pitágoras")
	mesa.controles.diagonal.button_pressed = true
	validar(C.resultado(1,delta,c).begins_with("20.0 pies"),"diagonal")
	validar(C.resultado(2,delta,c).contains("1963.5 pies²"),"círculo")
	validar(C.resultado(3,delta,c).contains("300.0 pies²"),"rectángulo")
	validar(C.resultado(4,delta,c).contains("312.5 pies²"),"cono")
	var centro: Vector2 = mesa.origen + Vector2(795,890)*mesa.factor()
	mesa.seleccionar(2)
	pulsar(centro+Vector2(4,4),true)
	validar(mesa.centro(mesa.escena.fichas[0]).is_equal_approx(centro),"colocación")
	mesa.duplicar()
	validar(is_equal_approx(mesa.centro(mesa.escena.fichas[1]).distance_to(centro),120*mesa.factor()),"duplicar")
	mesa.mostrar_ajustes(true)
	mesa.elegir_herramienta(2)
	pulsar(centro,true)
	pulsar(centro+delta*mesa.factor(),false)
	validar((mesa.fin_medida-mesa.inicio_medida).is_equal_approx(delta),"medición")
	validar(mesa.centro(mesa.escena.fichas[0]).is_equal_approx(centro),"medir sin mover")
	if "--captura" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/cuadricula.png")
	mesa.zoom = 2.0
	validar(mesa.punto_medida(mesa.centro(mesa.escena.fichas[0]),false).is_equal_approx(Vector2(795,890)),"zoom")
	mesa.abrir(mesa.catalogo.maps.keys()[0])
	validar(mesa.config.x == 0 and not mesa.trazo,"cambio de mapa")
	mesa.editar("m","unidad")
	mesa.editar(1.5,"escala")
	mesa.escribir(1)
	mesa.nueva()
	mesa.retomar()
	validar(mesa.config.unidad=="m" and mesa.config.escala==1.5,"escala guardada")
	mesa.abrir(id)
	validar(c.keys().all(func(k): return mesa.config[k]==c[k]) and mesa.escena.fichas.size()==2,"ajustes independientes")
	mesa.iniciar_calibracion()
	pulsar(mesa.origen+Vector2(310,215)*mesa.factor(),true)
	pulsar(mesa.origen+Vector2(610,216)*mesa.factor(),false)
	validar(mesa.config.paso==100 and mesa.config.x==10 and mesa.config.y==15,"calibrar tres casillas")
	var ficha = mesa.escena.fichas[0]
	pulsar(mesa.centro(ficha),true)
	var mover := InputEventMouseMotion.new()
	mover.position = mesa.origen+Vector2(420,330)*mesa.factor()
	mover.button_mask = MOUSE_BUTTON_MASK_LEFT
	mesa.entrada(mover)
	pulsar(mover.position,false)
	validar(mesa.posicion(ficha).is_equal_approx(Vector2(460,365)),"arrastre con imán")
	mesa.config.paso = 0
	validar(not mesa.archivos.valida(mesa.datos),"rechazar paso cero")
	mesa.config.paso = 120
	DirAccess.remove_absolute(ProjectSettings.globalize_path(mesa.archivos.ruta(1)))
	print("CUADRICULA OK" if errores==0 else "Fallos %s" % errores)
	quit(errores)

