extends VBoxContainer

const Canal = preload("res://canal_audio.gd")
const NOMBRES := {"musica":"Música","ambiente":"Ambiente","efectos":"Efectos"}
const INCLUIDOS := {
	"musica":{"senderos":"Senderos de Aureon","taberna":"Taberna","batalla":"Batalla","cripta":"Cripta"},
	"ambiente":{"lluvia":"Lluvia suave","noche":"Bosque nocturno","hogar":"Chimenea","mar":"Puerto","cueva":"Caverna"},
	"efectos":{"campana":"Campana","trueno":"Trueno","espada":"Espada","flecha":"Flecha","puerta":"Puerta","hechizo":"Hechizo","tirada_dado":"Tirada de dado","tirada_grupo":"Dados en grupo"}
}
var m
var canales := {}
var datos := {}
var fuentes := {}
var escena := Label.new()
var historia := ""

static func inicial() -> Dictionary:
	var mezcla := {}
	for k in NOMBRES:
		mezcla[k] = {"uid":"","volumen":100 if k=="efectos" else 55,"silencio":false,"bucle":k!="efectos","automatico":false,"fundido":0.0 if k=="efectos" else 1.5}
	return mezcla

static func valida(e: Dictionary) -> bool:
	if not e.has("mezcla"): return true
	if not e.mezcla is Dictionary: return false
	for k in NOMBRES:
		var d = e.mezcla.get(k)
		if not d is Dictionary or not d.get("uid") is String or d.uid.length()>100: return false
		for campo in ["silencio","bucle","automatico"]:
			if not d.get(campo) is bool: return false
		for campo in ["volumen","fundido"]:
			var v = d.get(campo)
			if not (v is int or v is float) or not is_finite(v) or v<0 or v>(100 if campo=="volumen" else 10): return false
	return true

func construir(mesa) -> void:
	m = mesa
	hide()
	add_theme_constant_override("separation",6)
	escena = m.ui.etiqueta(self,"",16,m.ORO)
	escena.clip_text = true
	m.ui.ayuda(self,"Pulsá cada sonido para reproducirlo o detenerlo. Podés combinar varios, incluso del mismo grupo.")
	var fila = m.fila(self)
	var biblioteca_btn = m.boton(fila,"Biblioteca",biblioteca)
	biblioteca_btn.tooltip_text = "Biblioteca de audio"
	m.expandir(biblioteca_btn)
	var detener_btn = m.boton(fila,"Detener",detener_todo)
	detener_btn.tooltip_text = "Detener todo"
	m.expandir(detener_btn)
	var volver = m.boton(fila,"Volver",m.cancelar)
	volver.tooltip_text = "Volver a la mesa"
	m.expandir(volver)
	for k in NOMBRES:
		var canal := Canal.new()
		canales[k] = canal
		add_child(canal)
		canal.construir(self,k,NOMBRES[k])
		add_child(HSeparator.new())
	m.magia.fx.sonido.bus = canales.efectos.bus
	m.biblioteca.visibility_changed.connect(actualizar_biblioteca)

func biblioteca() -> void:
	m.biblioteca.sincronizar_historia(m.datos.historia)
	m.biblioteca.abrir()
	m.biblioteca.cambiar("audio")

func actualizar_biblioteca() -> void:
	if datos.is_empty() or m.biblioteca.visible: return
	m.biblioteca.sonido.stop()
	listar()
	for c in canales.values():
		for id in c.pistas.keys():
			if not c.disponible(id) or c.fuentes_archivadas(id): c.quitar_pista(id)
		c.actualizar_lista()

func listar() -> void:
	fuentes.clear()
	for categoria in INCLUIDOS:
		for nombre in INCLUIDOS[categoria]:
			fuentes["incluido_"+nombre] = {"nombre":INCLUIDOS[categoria][nombre],"recurso":nombre,"categoria":categoria}
	for id in m.catalogo.audio:
		var item: Dictionary = m.catalogo.audio[id]
		if item.get("historia","")!=m.datos.historia or not item.has("uid"): continue
		fuentes[item.uid] = {"nombre":item.name,"ruta":item.path,"categoria":m.biblioteca.categoria_audio(item),"archivado":m.biblioteca.ocultos.has(id)}

func cargar(uid: String) -> AudioStream:
	if not fuentes.has(uid): return null
	var fuente: Dictionary = fuentes[uid]
	if fuente.has("recurso"):
		var sonido := load("res://assets/audio/"+fuente.recurso+".wav") as AudioStream
		return sonido.duplicate() if sonido else null
	if not FileAccess.file_exists(fuente.ruta): return null
	return m.biblioteca.audio(fuente.ruta)

func entrar(reiniciar: bool) -> void:
	var anterior := datos
	datos = m.escena.get("mezcla",inicial())
	m.biblioteca.sonido.stop()
	listar()
	for k in canales:
		canales[k].entrar(anterior.get(k,{}),reiniciar or historia!=m.datos.historia)
	historia = m.datos.historia

func guardar() -> void:
	m.escena.mezcla = datos
	m.marcar()

func abrir() -> void:
	m.cancelar()
	m.botin.colocar = false
	m.ui.activar(self,"mezcla")
	escena.text = m.catalogo.maps[m.datos.mapa].name
	escena.tooltip_text = escena.text
	actualizar_biblioteca()

func detener_todo() -> void:
	for c in canales.values(): c.detener(true)
	m.biblioteca.sonido.stop()
	m.magia.fx.sonido.stop()
	m.dado.sonido.stop()
