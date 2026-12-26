extends SceneTree

const Paquete = preload("res://paquete.gd")
var base := "res://.godot/zip_%d"%Time.get_ticks_usec()
var directorio_temporal := base

func crear(path: String,duplicado: bool,color: Color) -> void:
	var zip := ZIPPacker.new()
	assert(zip.open(path)==OK)
	assert(zip.start_file("Bosque/historia.json")==OK)
	assert(zip.write_file('{"arcanum":1}'.to_utf8_buffer())==OK)
	assert(zip.close_file()==OK)
	var img := Image.create_empty(16,16,false,Image.FORMAT_RGB8)
	img.fill(color)
	for n in (["Rio.png","rio.png"] if duplicado else ["Rio.png"]):
		assert(zip.start_file("Bosque/Mapas/"+n)==OK)
		assert(zip.write_file(img.save_png_to_buffer())==OK)
		assert(zip.close_file()==OK)
	assert(zip.close()==OK)

func _initialize() -> void:
	assert(Paquete.preparar(base+"/Bosque"))
	var path := base+"/viaje.zip"
	crear(path,false,Color.GREEN)
	var antes := DirAccess.get_directories_at(base)
	var info := Paquete.previsualizar(base,path)
	assert(info.sugerido=="Bosque (2)" and info.contenido.Mapas.size()==1)
	assert(info.contenido.Partidas.is_empty() and not info.meta.has("recursos"))
	assert(DirAccess.get_directories_at(base)==antes)
	assert(not Paquete.disponible(base,"../Otra") and not Paquete.disponible(base,"Mapas"))
	assert(Paquete.importar(base,path,"Bosque",info.firma)=="")
	crear(path,false,Color.BLUE)
	assert(Paquete.importar(base,path,"Cambio",info.firma)=="")
	assert(DirAccess.get_directories_at(base)==antes)
	info = Paquete.previsualizar(base,path)
	assert(Paquete.importar(base,path,"Otra historia",info.firma)=="Otra historia")
	assert(FileAccess.file_exists(base+"/Otra historia/Mapas/Rio.png"))
	assert(not FileAccess.file_exists(base+"/Bosque/Mapas/Rio.png"))
	crear(path,true,Color.GREEN)
	assert(Paquete.previsualizar(base,path).is_empty())
	assert(Paquete.importar(base,path)=="")
	print("ZIP OK")
	quit()
func _finalize() -> void:
	preload("res://tests/limpieza_temporal.gd").limpiar(directorio_temporal)
