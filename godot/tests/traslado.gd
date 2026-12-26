extends SceneTree
# Ejecutar con ProbarTraslado.ps1. Cada fase usa un proceso nuevo.
const HISTORIA = "Costa de sal"
var m
var b

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	var args := OS.get_cmdline_user_args()
	assert(args.size()==2 and OS.is_debug_build())
	var fase := args[0]
	var dir := OS.get_user_data_dir()
	assert(dir.begins_with(args[1]+"/") and FileAccess.file_exists(args[1]+"/.simulacion"))
	var base := dir+"/Biblioteca"
	var zip := args[1]+"/viaje.zip"
	if fase in ["crear","importar"]: assert(not DirAccess.dir_exists_absolute(base))
	m = load("res://mesa.tscn").instantiate()
	b = m.biblioteca
	b.base = base
	root.add_child(m)
	await process_frame
	assert(b.incidencias==0)
	match fase:
		"crear":
			b.abrir()
			b.nueva.text = HISTORIA
			b.crear_historia()
			b.cambiar("maps")
			var img := Image.create_empty(640,320,false,Image.FORMAT_RGB8)
			img.fill(Color.TEAL)
			assert(img.save_png(dir+"/Puerto.png")==OK)
			b.importar([dir+"/Puerto.png"])
			var mapa = b.lista.get_item_metadata(0)
			assert(m.abrir(mapa,{"version":1,"escenas":{}}))
			b.cambiar("actors")
			b.grupos.current_tab = 2
			b.personaje("Crear")
			m.hoja.campos.name.text = "Vigia"
			m.hoja.campos.hp.value = 20
			m.hoja.aplicar()
			var id = b.lista.get_item_metadata(b.lista.get_selected_items()[0])
			var plantilla = b.instanciar(id)
			assert(plantilla.tipo=="NPC")
			for i in 2:
				var ficha = b.instanciar(id)
				ficha.hoja.name = "Vigia "+str(i+1)
				ficha.pg = 12+i
				ficha.x = 0.25+i*0.5
				ficha.y = 0.5
				m.escena.fichas.append(ficha)
			assert(b.instanciar(id)==plantilla)
			b.cambiar("arte")
			b.importar([dir+"/Puerto.png"])
			var arte = b.lista.get_item_metadata(0)
			m.escena.pistas = [{"titulo":"Puerto","texto":"Marea baja","arte":m.catalogo.arte[arte].uid}]
			m.escena.cronica = "Entrada bajo el muelle"
			var onda := AudioStreamWAV.new()
			onda.data = PackedByteArray([128,129,130,128])
			assert(onda.save_to_wav(dir+"/Agua.wav")==OK)
			b.cambiar("audio")
			b.importar([dir+"/Agua.wav"])
			m.escena.mezcla = m.mezcla.inicial()
			m.escena.mezcla.ambiente.uid = m.catalogo.audio[b.lista.get_item_metadata(0)].uid
			m.actualizar()
			m.escribir(1,"Marea")
			assert(m.archivos.cargar(1).nombre=="Marea")
			assert(DirAccess.rename_absolute(m.catalogo.maps[mapa].path,dir+"/Bahia.png")==OK)
		"recuperar":
			b.elegir_historia(HISTORIA)
			assert(b.faltantes.item_count==1 and m.archivos.cargar(1).is_empty())
			b.vincular(dir+"/Bahia.png")
			verificar(1)
			b.incluir.button_pressed = true
			b.dialogo_zip.file_mode = FileDialog.FILE_MODE_SAVE_FILE
			b.procesar_zip(zip)
			assert(FileAccess.file_exists(zip))
		"importar":
			assert(not b.registros.has(HISTORIA))
			b.abrir()
			b.dialogo_zip.file_mode = FileDialog.FILE_MODE_OPEN_FILE
			b.procesar_zip(zip)
			assert(b.previa.visible and b.destino_zip.text==HISTORIA)
			b.previa.get_ok_button().pressed.emit()
			assert(b.historia==HISTORIA)
			b.hide()
			verificar(1)
			m.escena.fichas[0].pg = 5
			m.escribir(2,"Marea siguiente")
			assert(m.archivos.cargar(2).nombre=="Marea siguiente")
		"reiniciar":
			assert(not FileAccess.file_exists(zip))
			b.elegir_historia(HISTORIA)
			verificar(2)
			verificar(1)
		_: assert(false)
	print("TRASLADO OK ",fase)
	quit()

func verificar(slot: int) -> void:
	b.revisar_faltantes()
	assert(b.faltantes.item_count==0)
	var datos = m.archivos.cargar(slot)
	assert(datos.historia==HISTORIA)
	m.restaurar(datos,slot)
	assert(m.partida_activa==slot and m.escena.cronica=="Entrada bajo el muelle")
	assert(m.escena.fichas.size()==2)
	var a = m.escena.fichas[0]
	var c = m.escena.fichas[1]
	assert(a.hoja.name=="Vigia 1" and c.hoja.name=="Vigia 2")
	assert(a.pg==(12 if slot==1 else 5) and c.pg==13)
	assert(a.id==c.id and b.instanciar(a.id).pg==20 and b.instanciar(a.id).hoja.name=="Vigia")
	var raiz = b.base+"/"+HISTORIA+"/"
	for recurso in [m.catalogo.maps[datos.mapa],m.catalogo.actors[a.id]]:
		assert(recurso.path.begins_with(raiz) and b.imagen(recurso.path)!=null)
	var uid = m.escena.mezcla.ambiente.uid
	assert(m.mezcla.fuentes[uid].ruta.begins_with(raiz) and m.mezcla.cargar(uid)!=null)
	var imagen = m.escena.pistas[0].arte
	assert(m.catalogo.arte.values().any(func(item): return item.get("uid")==imagen and item.path.begins_with(raiz) and b.imagen(item.path)!=null))
