extends RefCounted

# Borra exclusivamente la carpeta temporal creada por esta ejecución.
static func limpiar(ruta: String) -> void:
	if not ruta.begins_with("res://.godot/") or ruta.trim_prefix("res://.godot/").contains("/"):
		push_error("Ruta temporal no válida: " + ruta)
		return
	if not DirAccess.dir_exists_absolute(ruta):
		return
	_borrar(ruta)

static func _borrar(ruta: String) -> void:
	var dir := DirAccess.open(ruta)
	if dir == null:
		push_error("No se pudo abrir " + ruta)
		return
	dir.include_hidden = true
	dir.list_dir_begin()
	var nombre := dir.get_next()
	while nombre != "":
		var hijo := ruta.path_join(nombre)
		if dir.current_is_dir() and not dir.is_link(nombre):
			_borrar(hijo)
		elif DirAccess.remove_absolute(hijo) != OK:
			push_error("No se pudo eliminar " + hijo)
		nombre = dir.get_next()
	dir.list_dir_end()
	if DirAccess.remove_absolute(ruta) != OK:
		push_error("No se pudo eliminar " + ruta)
