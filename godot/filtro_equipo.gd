extends "res://botones_opcion.gd"

const Eq = preload("res://equipo.gd")
const GRUPOS := ["","arma","proteccion","escudo","uso","magia"]
var catalogo: OptionButton
var originales := []
var entradas := []

func construir(padre: Control,menu: OptionButton) -> void:
	catalogo = menu
	columns = 6
	opciones(["Todo","Armas","Armaduras","Escudos","Objetos","Magia"])
	item_selected.connect(filtrar)
	padre.add_child(self)

func leer() -> Array:
	var items := []
	for i in catalogo.item_count:
		var id: String = catalogo.get_item_metadata(i)
		items.append([catalogo.get_item_text(i),id,Eq.tipo(id),catalogo.get_popup().get_item_tooltip(i)])
	return items

func actualizar(biblioteca) -> Dictionary:
	var anterior = catalogo.get_selected_metadata()
	if originales.is_empty(): originales = leer()
	entradas = originales
	filtrar(0)
	var reglas: Dictionary = biblioteca.actualizar_catalogo(catalogo)
	entradas = leer()
	filtrar(selected,anterior)
	return reglas

func filtrar(i: int,anterior = null) -> void:
	if anterior==null: anterior = catalogo.get_selected_metadata()
	catalogo.clear()
	for item in entradas:
		if GRUPOS[i]=="magia":
			if item[1] not in Eq.T.DATOS: continue
		elif i!=0 and item[2]!=GRUPOS[i]: continue
		var j := catalogo.item_count
		catalogo.add_item(item[0])
		catalogo.set_item_metadata(j,item[1])
		catalogo.get_popup().set_item_tooltip(j,item[3])
		if item[1] in Eq.T.DATOS:
			catalogo.set_item_icon(j,Eq.T.icono(item[1]))
			catalogo.get_popup().set_item_icon_max_width(j,32)
			catalogo.add_theme_constant_override("icon_max_width",28)
			catalogo.get_popup().set_item_tooltip(j,Eq.detalle(item[1]))
		if item[1]==anterior: catalogo.select(j)
