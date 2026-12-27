extends RefCounted

const Historial = preload("res://historial_archivos.gd")
var m
var lista := OptionButton.new()
var estado: Label
var restaurar: Button

func construir(mesa,panel: Control) -> void:
	m = mesa
	m.ui.etiqueta(panel,"HISTORIAL DE LA PARTIDA SELECCIONADA",12,m.ORO)
	m.ui.ayuda(panel,"Hasta 20 versiones locales, de la más reciente a la más antigua. Abrir crea una copia nueva.")
	lista.fit_to_longest_item = false
	var fila = m.ui.columnas(panel,2)
	fila.add_child(lista)
	m.expandir(lista)
	lista.item_selected.connect(func(_i): actualizar_boton())
	restaurar = m.boton(fila,"Abrir",solicitar)
	restaurar.tooltip_text = "Abrir versión anterior"
	estado = m.ui.ayuda(panel,"")
	m.slots.item_selected.connect(func(_i): refrescar())

func refrescar() -> void:
	if estado==null: return
	lista.clear()
	var n: int = m.seleccionada()
	if n>0:
		for entrada in Historial.listar(m.archivos,n):
			var fecha := Time.get_datetime_string_from_unix_time(int(entrada.fecha)+Time.get_time_zone_from_system().bias*60,true)
			var partida: Dictionary = m.archivos.leer(entrada.ruta)
			var valida := not partida.is_empty()
			var mapa: String = m.catalogo.maps[partida.mapa].name if valida else "No disponible"
			var descripcion := "%d · %s · %s" % [lista.item_count+1,fecha,mapa]
			lista.add_item(descripcion)
			lista.set_item_tooltip(lista.item_count-1,descripcion)
			lista.set_item_metadata(lista.item_count-1,{"ruta":entrada.ruta,"valida":valida})
	lista.disabled = lista.item_count==0
	if lista.disabled: lista.text = "Sin versiones anteriores"
	estado.text = "Las versiones locales no se incluyen en el ZIP."
	actualizar_boton()

func actualizar_boton() -> void:
	if restaurar==null: return
	restaurar.disabled = lista.selected<0 or not lista.get_selected_metadata().valida

func solicitar() -> void:
	if lista.selected<0: return
	var entrada: Dictionary = lista.get_selected_metadata()
	if not entrada.valida: return
	var ruta: String = entrada.ruta
	var hash := FileAccess.get_sha256(ruta)
	if hash=="": return
	var historia: String = m.biblioteca.historia
	var n: int = m.seleccionada()
	m.preguntar("Abrir esta versión como partida nueva? Se descartarán los cambios no guardados de la mesa",abrir.bind(historia,n,ruta,hash),true)

func abrir(historia: String,n: int,ruta: String,hash: String) -> void:
	if historia!=m.biblioteca.historia or FileAccess.get_sha256(ruta)!=hash:
		estado.text = "La versión cambió. Volvé a seleccionarla."
		return
	var encontrada := false
	for entrada in Historial.listar(m.archivos,n):
		if entrada.ruta==ruta: encontrada = true
	if not encontrada:
		estado.text = "La versión ya no está disponible para esta partida."
		return
	var datos: Dictionary = m.archivos.leer(ruta)
	if datos.is_empty() or not m.abrir(datos.mapa,datos):
		estado.text = "No se pudo abrir la versión. Revisá los recursos de la historia."
		return
	m.datos.erase("nombre")
	m.marcar()
	m.ui.info()
	m.aviso.text = "Versión abierta como partida nueva. Guardala con un nombre."
