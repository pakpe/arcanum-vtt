extends RefCounted

# Un archivo por recurso. El encabezado identifica la fuente y el recorte.
const VERSION := "1"
var aciertos := 0

func obtener(dir: String,uid: String,path: String,lado: int,marco: Dictionary,img: Image,cargar: Callable) -> Image:
	var carpeta := dir.path_join(".miniaturas")
	var ruta := carpeta.path_join(uid+".bin")
	var hash_fuente := FileAccess.get_sha256(path)
	var clave := (VERSION+":"+hash_fuente+":"+str(lado)+":"+JSON.stringify(marco)).sha256_text()
	if hash_fuente!="" and FileAccess.file_exists(ruta):
		var almacenada := leer(ruta,clave,lado)
		if almacenada!=null:
			aciertos += 1
			return almacenada
	if img==null: img = cargar.call(path)
	if img==null: return null
	if not marco.is_empty(): img = preload("res://retrato.gd").recortar(img,marco)
	var escala := minf(1.0,float(lado)/maxi(img.get_width(),img.get_height()))
	img.resize(maxi(1,roundi(img.get_width()*escala)),maxi(1,roundi(img.get_height()*escala)))
	if hash_fuente!="" and DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(carpeta))==OK:
		guardar(ruta,clave,img)
	return img

func leer(ruta: String,clave: String,lado: int) -> Image:
	var f := FileAccess.open(ruta,FileAccess.READ)
	if not f or f.get_length()<=128 or f.get_length()>2097152: return null
	if f.get_buffer(64).get_string_from_ascii()!=clave: return null
	var firma := f.get_buffer(64).get_string_from_ascii()
	var png := f.get_buffer(f.get_length()-128)
	if firma!=huella(png): return null
	var img := Image.new()
	if img.load_png_from_buffer(png)!=OK or maxi(img.get_width(),img.get_height())>lado: return null
	return img

func huella(bytes: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish().hex_encode()

func guardar(ruta: String,clave: String,img: Image) -> void:
	var png := img.save_png_to_buffer()
	if png.is_empty(): return
	var tmp := ruta+".tmp"
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if not f: return
	f.store_string(clave+huella(png))
	f.store_buffer(png)
	f.close()
	DirAccess.rename_absolute(tmp,ruta)