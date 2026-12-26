extends SceneTree

const Historial = preload("res://historial_archivos.gd")
const Paquete = preload("res://paquete.gd")
var dir := "res://.godot/historial_test_%d" % Time.get_ticks_usec()
var m

func _initialize() -> void:
	call_deferred("probar")

func probar() -> void:
	m = preload("res://mesa.tscn").instantiate()
	m.biblioteca.base = dir
	root.add_child(m)
	for i in 5: await process_frame
	var p = m.archivos
	assert(p.seleccionar(dir,m.datos.historia))
	var partida: Dictionary = m.datos.duplicate(true)
	partida.nombre = "Versión 0"
	assert(p.guardar(1,partida))
	assert(Historial.listar(p,1).is_empty())
	for i in range(1,23):
		partida.nombre = "Versión %d" % i
		assert(p.guardar(1,partida))
	var versiones := Historial.listar(p,1)
	assert(versiones.size()==20)
	assert(p.leer(versiones[0].ruta).nombre=="Versión 21")
	assert(p.leer(versiones.back().ruta).nombre=="Versión 2")
	assert(p.cargar(1).nombre=="Versión 22")
	var actual := FileAccess.get_sha256(p.ruta(1))
	var invalida := partida.duplicate(true)
	invalida.version = -1
	assert(not p.guardar(1,invalida))
	assert(Historial.listar(p,1).size()==20 and FileAccess.get_sha256(p.ruta(1))==actual)
	m.refrescar_slots()
	m.slots.select(m.slots.get_item_index(1))
	m.historial.refrescar()
	assert(m.historial.lista.item_count==20 and not m.historial.restaurar.disabled)
	var anterior: String = versiones[0].ruta
	m.historial.abrir(m.biblioteca.historia,1,anterior,FileAccess.get_sha256(anterior))
	assert(m.partida_activa==0 and m.cambios and m.datos.get("nombre","")=="")
	assert(FileAccess.get_sha256(p.ruta(1))==actual)
	assert(p.guardar(2,m.datos))
	assert(Historial.listar(p,2).is_empty())
	# Un índice huérfano reserva el espacio para que otra partida no herede su historia.
	var mapa_huerfano := Historial.mapa(p,3)
	var h := FileAccess.open(mapa_huerfano,FileAccess.WRITE)
	assert(h!=null)
	h.store_string("1234567890abcdef1234567890abcdef")
	h.close()
	assert(p.libre()==4 and not p.guardar(3,m.datos))
	assert(DirAccess.remove_absolute(mapa_huerfano)==OK and p.libre()==3)
	# Un índice corrupto impide sobrescribir la partida; no borra sus datos.
	var mapa_danado := Historial.mapa(p,2)
	var f := FileAccess.open(mapa_danado,FileAccess.WRITE)
	assert(f!=null)
	f.store_string("no-es-un-id")
	f.close()
	var hash_dos := FileAccess.get_sha256(p.ruta(2))
	assert(not p.guardar(2,m.datos))
	assert(FileAccess.get_sha256(p.ruta(2))==hash_dos)
	assert(DirAccess.remove_absolute(mapa_danado)==OK)
	# El historial acompaña a la papelera y no pasa al reutilizar el espacio.
	var id_anterior := Historial.id_archivo(Historial.mapa(p,1))
	assert(p.eliminar(1))
	var papelera: Array = p.papelera()
	assert(papelera.size()==1)
	var ruta_papelera: String = papelera[0].path
	assert(p.guardar(1,partida))
	assert(Historial.listar(p,1).is_empty())
	assert(p.guardar(1,partida))
	assert(Historial.id_archivo(Historial.mapa(p,1))!=id_anterior)
	assert(Historial.listar(p,1).size()==1)
	var n: int = p.restaurar(ruta_papelera,"Restaurada")
	assert(n==3 and Historial.id_archivo(Historial.mapa(p,n))==id_anterior)
	assert(Historial.listar(p,n).size()==20)
	# Las versiones dañadas se muestran como no disponibles y no se abren.
	versiones = Historial.listar(p,n)
	f = FileAccess.open(versiones[0].ruta,FileAccess.WRITE)
	assert(f!=null)
	f.store_string("{")
	f.close()
	m.refrescar_slots()
	m.slots.select(m.slots.get_item_index(n))
	m.historial.refrescar()
	assert(not m.historial.lista.get_item_metadata(0).valida and m.historial.restaurar.disabled)
	var mapa_antes: String = m.datos.mapa
	m.historial.abrir(m.biblioteca.historia,n,versiones[0].ruta,"hash-obsoleto")
	assert(m.datos.mapa==mapa_antes and m.historial.estado.text.contains("cambió"))
	assert(Paquete.exportar(dir,m.biblioteca.historia,dir+"/historial.zip",true))
	var zip := ZIPReader.new()
	assert(zip.open(dir+"/historial.zip")==OK)
	for nombre in zip.get_files(): assert(not nombre.contains(".historial"))
	zip.close()
	assert(p.eliminar(n))
	papelera = p.papelera()
	assert(papelera.size()==1)
	var id_dir := Historial.raiz(p).path_join(id_anterior)
	assert(DirAccess.dir_exists_absolute(id_dir))
	assert(p.destruir(papelera[0].path))
	assert(not DirAccess.dir_exists_absolute(id_dir))
	assert(Historial.listar(p,1).size()==1)
	print("HISTORIAL OK")
	quit()

func _finalize() -> void:
	preload("res://tests/limpieza_temporal.gd").limpiar(dir)
