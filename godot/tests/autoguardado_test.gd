extends SceneTree

const Paquete = preload("res://paquete.gd")
var dir := "user://ensayo_"+Crypto.new().generate_random_bytes(8).hex_encode()

func _initialize() -> void:
	call_deferred("probar")

func mesa():
	var m = load("res://mesa.tscn").instantiate()
	m.biblioteca.base = dir
	root.add_child(m)
	return m

func probar() -> void:
	var fase := ""
	var args := OS.get_cmdline_user_args()
	if args.size()==2:
		fase = args[0]
		assert(args[1].length()==16 and args[1].is_valid_hex_number())
		dir = "user://ensayo_"+args[1]
	if fase!="recuperar":
		assert(not DirAccess.dir_exists_absolute(dir))
		var m = mesa()
		await process_frame
		var a = m.auto_guardado
		assert(a.minutos==5 and a.lista.item_count==0)
		a.configurar(0)
		m.marcar()
		a.avanzar(700)
		assert(a.ruta=="")
		a.configurar(1)
		m.escena.rejilla = true
		m.escribir(1,"Puente")
		assert(not m.cambios)
		m.escena.rejilla = false
		m.marcar()
		a.avanzar(59)
		assert(a.ruta=="")
		var historia = m.biblioteca.historia
		m.biblioteca.nueva.text = "Otra mesa"
		m.biblioteca.crear_historia()
		assert(m.biblioteca.historia!=historia)
		a.avanzar(1)
		assert(m.cambios and not a.pendiente and a.copias(historia).size()==1)
		assert(a.copias(m.biblioteca.historia).is_empty())
		m.biblioteca.elegir_historia(historia)
		assert(m.archivos.listar().size()==1 and a.lista.item_count==1)
		var path = a.ruta
		a.avanzar(120)
		assert(not FileAccess.file_exists(path+".bak"))
		m.escena.rejilla = true
		m.marcar()
		a.avanzar(60)
		assert(FileAccess.file_exists(path+".bak"))
		assert(a.leer(path).escenas[m.datos.mapa].rejilla)
		var f := FileAccess.open(path,FileAccess.WRITE)
		f.store_string("{")
		f.close()
		assert(not a.leer(path).escenas[m.datos.mapa].rejilla)
		assert(Paquete.exportar(dir,historia,dir+"/viaje.zip",true))
		var zip := ZIPReader.new()
		assert(zip.open(dir+"/viaje.zip")==OK)
		for nombre in zip.get_files(): assert(not nombre.contains(".recuperacion"))
		zip.close()
		print("COPIA LISTA")
		if fase=="crear":
			quit()
			return
		m.queue_free()
		await process_frame
	var otra = mesa()
	await process_frame
	var auto = otra.auto_guardado
	assert(auto.minutos==1,"Frecuencia: "+str(auto.minutos))
	assert(auto.lista.item_count==1,"Copias: "+str(auto.lista.item_count))
	assert(otra.archivos.listar().size()==1)
	var original := FileAccess.get_sha256(otra.archivos.ruta(1))
	auto.solicitar()
	assert(otra.cambios and otra.partida_activa==0 and not otra.escena.rejilla)
	assert(otra.aviso.text.contains("Respaldo anterior"))
	otra.marcar()
	auto.avanzar(60)
	assert(not auto.pendiente and not otra.archivos.leer(auto.ruta).is_empty())
	# Un guardado fallido no debe retirar la única copia recuperable.
	var version = otra.datos.version
	otra.datos.version = -1
	otra.escribir(2,"Inválida")
	assert(otra.cambios and FileAccess.file_exists(auto.ruta))
	otra.datos.version = version
	otra.escribir(2,"Puente recuperado")
	assert(not otra.cambios and auto.lista.item_count==0)
	assert(FileAccess.get_sha256(otra.archivos.ruta(1))==original)
	assert(not otra.archivos.cargar(2).escenas[otra.datos.mapa].rejilla)
	otra.nueva()
	otra.marcar()
	auto.avanzar(60)
	assert(auto.lista.item_count==1 and otra.archivos.listar().size()==2)
	otra.nueva()
	auto.pedir_descarte()
	assert(otra.confirmar.visible and auto.lista.item_count==1)
	otra.siguiente.call()
	assert(auto.lista.item_count==0)
	print("AUTOGUARDADO OK")
	quit()
