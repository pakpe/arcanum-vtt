extends SceneTree

const Paquete = preload("res://paquete.gd")
var dir := "res://.godot/recuperacion_%d"%Time.get_ticks_usec()
var directorio_temporal := dir

func _initialize() -> void:
	call_deferred("probar")

func mesa():
	var m = preload("res://mesa.tscn").instantiate()
	m.biblioteca.base = dir
	root.add_child(m)
	return m

func probar() -> void:
	# Opcionalmente validar una copia desechable de la biblioteca anterior.
	var args := OS.get_cmdline_user_args()
	if args.size()>0:
		assert(args[0].ends_with("/copia-prueba") and FileAccess.file_exists(args[0]+"/.prueba"))
		dir = args[0]
	var m = mesa()
	var b = m.biblioteca
	assert(b.incidencias==0)
	var comprobadas := 0
	for historia in b.registros.keys():
		b.elegir_historia(historia)
		for slot in m.archivos.listar():
			var anterior: Dictionary = m.archivos.cargar(slot)
			assert(not anterior.is_empty())
			var original: String = m.archivos.ruta(slot)
			var antes := FileAccess.get_sha256(original)
			var libre: int = m.archivos.libre()
			assert(m.archivos.guardar(libre,anterior))
			assert(m.archivos.cargar(libre)==anterior and FileAccess.get_sha256(original)==antes)
			comprobadas += 1
		if args.size()>0 and not m.archivos.listar().is_empty():
			var viaje := dir+"/prueba.zip"
			assert(Paquete.exportar(dir,historia,viaje,true))
			var info := Paquete.previsualizar(dir,viaje)
			assert(info.original==historia and info.contenido.Partidas.size()==m.archivos.listar().size())
			var slots: Array = Array(m.archivos.listar())
			var copia := Paquete.importar(dir,viaje,"Traslado "+str(comprobadas),info.firma)
			assert(copia!="")
			b.cargar_historia(copia)
			b.elegir_historia(copia)
			for slot in slots:
				var guardada: Dictionary = m.archivos.cargar(slot)
				assert(guardada.historia==copia and b.pertenece("maps",guardada.mapa))
				for escena in guardada.escenas.values():
					for ficha in escena.fichas: assert(b.pertenece("actors",ficha.id))
	if args.size()>0:
		assert(comprobadas>0)
		print("PARTIDAS ANTERIORES OK ",comprobadas)
		quit()
		return
	b.nueva.text = "Viaje"
	b.crear_historia()
	b.cambiar("maps")
	var ruta := dir+"/Costa.png"
	var img := Image.create_empty(400,300,false,Image.FORMAT_RGB8)
	img.fill(Color.SEA_GREEN)
	assert(img.save_png(ruta)==OK)
	b.importar([ruta])
	var id: String = b.lista.get_item_metadata(0)
	assert(m.abrir(id,{"version":1,"escenas":{}}))
	b.cambiar("actors")
	b.importar([ruta])
	var actor: String = b.lista.get_item_metadata(0)
	b.cambiar("arte")
	b.importar([ruta])
	var arte: String = b.lista.get_item_metadata(0)
	var onda := AudioStreamWAV.new()
	onda.data = PackedByteArray([128,128,128,128])
	assert(onda.save_to_wav(dir+"/muestra.wav")==OK)
	b.cambiar("audio")
	b.importar([dir+"/muestra.wav"])
	var audio: String = b.lista.get_item_metadata(0)
	m.escena.mezcla = m.mezcla.inicial()
	m.escena.mezcla.ambiente.uid = m.catalogo.audio[audio].uid
	m.escena.mezcla.ambiente.volumen = 41
	m.escena.mezcla.musica.uid = "incluido_senderos"
	m.escena.cronica = "El sello es falso. Solo máster."
	m.escena.pistas = [{"titulo":"Referencia privada","texto":"Hay un sello azul.","arte":m.catalogo.arte[arte].uid}]
	m.escena.fichas.append(b.instanciar(actor))
	var f = m.escena.fichas[0]
	f.x = 0.4
	f.y = 0.6
	f.pg = 4
	f.efecto_visual = "Fuego"
	m.escena.entorno = [{"tipo":2,"x":.7,"y":.5,"capa":"Objetos","giro":20,"tam":2,"efecto_visual":"Escarcha"},{"tipo":5,"x":.3,"y":.2,"texto":"Solo máster","capa":"Notas privadas"}]
	m.escena.areas = [{"forma":"Mano alzada","efecto_visual":"Fuego","puntos":[[.2,.3],[.4,.5],[.6,.3]]}]
	m.escena.capas_ocultas = ["Superior"]
	m.escena.luz.puertas = [{"tramo":[0.6,0.2,0.6,0.5],"abierta":true,"bloqueada":false,"efecto_visual":"Escarcha"}]
	m.actualizar()
	assert(m.archivos.guardar(1,m.datos))
	var path: String = m.archivos.ruta(1)
	var datos = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(datos.mapa.begins_with("r_") and datos.escenas[datos.mapa].fichas[0].id.begins_with("r_"))
	var mapa: String = m.catalogo.maps[id].path
	var retrato: String = m.catalogo.actors[actor].path
	var renombrado := dir+"/Otra costa.png"
	assert(DirAccess.rename_absolute(mapa,renombrado)==OK)
	assert(DirAccess.remove_absolute(retrato)==OK)
	var hash_original := FileAccess.get_sha256(path)
	m.queue_free()
	await process_frame
	m = mesa()
	b = m.biblioteca
	b.elegir_historia("Viaje")
	assert(m.slots.get_item_text(0).contains("Falta Costa.png"))
	m.retomar()
	assert(b.faltantes.get_selected_metadata()==["maps","Costa.png"])
	assert(b.visible and b.faltantes.item_count==2 and m.archivos.cargar(1).is_empty())
	b.cambiar("maps")
	b.importar([ruta])
	assert(not FileAccess.file_exists(mapa))
	b.vincular(path)
	assert(b.faltantes.item_count==2)
	while b.faltantes.item_count:
		var cantidad: int = b.faltantes.item_count
		b.vincular(renombrado if b.faltantes.get_selected_metadata()[0]=="maps" else ruta)
		assert(b.faltantes.item_count==cantidad-1)
	assert(FileAccess.file_exists(renombrado) and FileAccess.get_sha256(path)==hash_original)
	var restaurada: Dictionary = m.archivos.cargar(1)
	assert(restaurada.mapa==id and restaurada.escenas[id].fichas[0].id==actor and restaurada.escenas[id].fichas[0].pg==4)
	assert(Paquete.exportar(dir,"Viaje",dir+"/viaje.zip",true))
	var nombre := Paquete.importar(dir,dir+"/viaje.zip")
	assert(nombre=="Viaje (2)")
	b.cargar_historia(nombre)
	b.elegir_historia(nombre)
	var importada: Dictionary = m.archivos.cargar(1)
	assert(importada.mapa!=id)
	assert(importada.escenas[importada.mapa].luz.puertas==restaurada.escenas[id].luz.puertas)
	assert(importada.escenas[importada.mapa].fichas[0].efecto_visual=="Fuego")
	for campo in ["areas","entorno","capas_ocultas","cronica","pistas","mezcla"]:
		assert(importada.escenas[importada.mapa][campo]==restaurada.escenas[id][campo])
	m.restaurar(importada)
	var uid_audio: String = m.escena.mezcla.ambiente.uid
	assert(m.mezcla.fuentes[uid_audio].ruta.begins_with(dir+"/"+nombre+"/Audio/"))
	assert(m.mezcla.cargar(uid_audio)!=null and m.mezcla.canales.ambiente.volumen.value==41)
	m.cronicas.abrir()
	var copia_arte: String = m.cronicas.imagen.get_selected_metadata()
	assert(copia_arte!=arte and m.catalogo.arte[copia_arte].historia==nombre)
	assert(m.cronicas.publico=="" and b.ilustracion==null)
	m.cancelar()
	# Simular un guardado por nombres que perdió el mapa antes de migrar.
	var escena = datos.escenas[datos.mapa]
	datos.mapa = mapa.get_file()
	datos.escenas = {datos.mapa:escena}
	escena.fichas[0].id = retrato.get_file()
	assert(Paquete.escribir_json(path,datos))
	assert(DirAccess.remove_absolute(dir+"/Viaje/recursos.json")==OK)
	assert(DirAccess.remove_absolute(mapa)==OK)
	m.queue_free()
	await process_frame
	m = mesa()
	b = m.biblioteca
	b.elegir_historia("Viaje")
	assert(b.faltantes.item_count==1)
	b.vincular(renombrado)
	assert(not m.archivos.cargar(1).is_empty())
	assert(m.archivos.guardar(1,m.archivos.cargar(1)))
	assert(JSON.parse_string(FileAccess.get_file_as_string(path)).mapa.begins_with("m_"))
	assert(not m.archivos.leer(path+".bak").is_empty())
	print("RECUPERACION OK")
	quit()
func _finalize() -> void:
	preload("res://tests/limpieza_temporal.gd").limpiar(directorio_temporal)
