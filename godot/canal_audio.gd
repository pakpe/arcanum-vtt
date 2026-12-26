extends VBoxContainer

# Dos reproductores por canal para que la pista saliente termine el fundido.
var mezcla
var clave: String
var bus: String
var rejilla := GridContainer.new()
var botones := {}
var volumen := HSlider.new()
var nivel := Label.new()
var silencio := CheckBox.new()
var bucle := CheckBox.new()
var automatico := CheckBox.new()
var fundido := SpinBox.new()
var parar: Button
var estado := Label.new()
var voces: Array[AudioStreamPlayer] = []
var transiciones := {}
var activo: AudioStreamPlayer
var uid := ""
var historia := ""

func construir(panel,k: String,titulo: String) -> void:
	mezcla = panel
	clave = k
	bus = "Arcanum_%d_%s"%[get_instance_id(),k]
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
	for i in 2:
		var voz := AudioStreamPlayer.new()
		add_child(voz)
		voz.bus = bus
		voz.finished.connect(termino.bind(voz))
		voces.append(voz)
	var m = mezcla.m
	add_theme_constant_override("separation",4)
	var fila = m.fila(self)
	m.ui.etiqueta(fila,titulo,15,m.ORO)
	estado = m.ui.etiqueta(fila,"",12,m.VERDE)
	estado.clip_text = true
	m.expandir(estado)
	silencio.text = "Silenciar"
	fila.add_child(silencio)
	silencio.toggled.connect(editar.bind("silencio"))
	rejilla.columns = 2
	add_child(rejilla)
	fila = m.fila(self)
	volumen.max_value = 100
	volumen.step = 1
	fila.add_child(volumen)
	m.expandir(volumen)
	nivel = m.ui.etiqueta(fila,"",13)
	nivel.custom_minimum_size.x = 48
	volumen.value_changed.connect(editar.bind("volumen"))
	fila = m.fila(self)
	bucle.text = "Bucle"
	automatico.text = "Al entrar"
	automatico.tooltip_text = "Iniciar al abrir este mapa o retomar la partida"
	bucle.toggled.connect(editar.bind("bucle"))
	automatico.toggled.connect(editar.bind("automatico"))
	parar = m.boton(fila,"Detener",detener)
	var ajustes := VBoxContainer.new()
	add_child(ajustes)
	ajustes.hide()
	var opciones := Button.new()
	fila.add_child(opciones)
	m.expandir(opciones)
	opciones.text = "Opciones ▸"
	opciones.pressed.connect(func():
		ajustes.visible = not ajustes.visible
		opciones.text = "Opciones ▾" if ajustes.visible else "Opciones ▸")
	fila = m.fila(ajustes)
	fila.add_child(bucle)
	fila.add_child(automatico)
	fila = m.fila(ajustes)
	m.boton(fila,"Quitar",elegir.bind("")).tooltip_text = "Dejar el canal sin pista asignada"
	m.ui.etiqueta(fila,"Fundido",12)
	fundido.min_value = 0
	fundido.max_value = 10
	fundido.step = .1
	fundido.suffix = "s"
	fundido.tooltip_text = "Duración de entrada, salida y transición entre pistas"
	fundido.value_changed.connect(editar.bind("fundido"))
	fila.add_child(fundido)

func _exit_tree() -> void:
	var i := AudioServer.get_bus_index(bus)
	if i>0: AudioServer.remove_bus(i)

func config() -> Dictionary:
	return mezcla.datos[clave]

func disponible(id: String) -> bool:
	return mezcla.fuentes.has(id) and mezcla.fuentes[id].get("categoria","")==clave

func actualizar_lista() -> void:
	var d := config()
	for boton in botones.values():
		rejilla.remove_child(boton)
		boton.queue_free()
	botones.clear()
	for id in mezcla.fuentes:
		var item: Dictionary = mezcla.fuentes[id]
		if not disponible(id) or (item.get("archivado",false) and id!=d.uid): continue
		var boton: Button = mezcla.m.boton(rejilla,item.nombre,elegir.bind(id))
		boton.clip_text = true
		boton.tooltip_text = "Reproducir · "+item.nombre
		boton.toggle_mode = true
		mezcla.m.expandir(boton)
		botones[id] = boton
	volumen.set_value_no_signal(d.volumen)
	silencio.set_pressed_no_signal(d.silencio)
	bucle.set_pressed_no_signal(d.bucle)
	automatico.set_pressed_no_signal(d.automatico)
	fundido.set_value_no_signal(d.fundido)
	ajustar_nivel()
	indicar()

func ajustar_nivel() -> void:
	var d := config()
	nivel.text = "%d %%"%d.volumen
	var i := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(i,linear_to_db(maxf(.0001,d.volumen/100.)))
	AudioServer.set_bus_mute(i,d.silencio or d.volumen==0)
	if clave=="efectos": mezcla.m.red.audio.ajustar_privado(bus)

func indicar() -> void:
	for id in botones:
		botones[id].set_pressed_no_signal(id==config().uid)
		botones[id].modulate = mezcla.m.VERDE if activo!=null and uid==id else Color.WHITE
	parar.disabled = activo==null and transiciones.is_empty()
	estado.text = "Sonando" if activo!=null else ("Fundido" if not transiciones.is_empty() else "")
	if config().uid!="" and not disponible(config().uid): estado.text = "Revisar pista"
	if activo!=null and (config().silencio or config().volumen==0): estado.text = "Silenciado"

func editar(valor: Variant,campo: String) -> void:
	config()[campo] = valor
	if campo in ["volumen","silencio"]: ajustar_nivel()
	if campo=="bucle" and activo!=null: configurar_bucle(activo.stream,valor)
	indicar()
	mezcla.guardar()

func elegir(id: String) -> void:
	if id!="" and not disponible(id): return
	if id!=config().uid:
		config().uid = id
		mezcla.guardar()
	if id=="": detener()
	else: reproducir()
	indicar()

func configurar_bucle(fuente: AudioStream,repetir: bool) -> void:
	if fuente is AudioStreamWAV:
		fuente.loop_mode = AudioStreamWAV.LOOP_FORWARD if repetir else AudioStreamWAV.LOOP_DISABLED
		if repetir:
			fuente.loop_begin = 0
			fuente.loop_end = maxi(1,roundi(fuente.get_length()*fuente.mix_rate))
	elif fuente is AudioStreamMP3 or fuente is AudioStreamOggVorbis:
		fuente.loop = repetir

func cancelar_transicion(voz: AudioStreamPlayer) -> void:
	if transiciones.has(voz):
		transiciones[voz].kill()
		transiciones.erase(voz)

func liberar(voz: AudioStreamPlayer) -> void:
	voz.stop()
	voz.stream = null
	if activo==voz: activo = null

func finalizar(voz: AudioStreamPlayer,salida: bool) -> void:
	transiciones.erase(voz)
	if salida: liberar(voz)
	indicar()

func fundir(voz: AudioStreamPlayer,salida: bool,segundos: float) -> void:
	cancelar_transicion(voz)
	var meta := 0.0 if salida else 1.0
	if segundos<=0 or (salida and not voz.playing):
		voz.volume_linear = meta
		finalizar(voz,salida)
		return
	var tween := create_tween()
	transiciones[voz] = tween
	tween.tween_property(voz,"volume_linear",meta,segundos).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(finalizar.bind(voz,salida))

func termino(voz: AudioStreamPlayer) -> void:
	cancelar_transicion(voz)
	liberar(voz)
	indicar()

func reproducir() -> void:
	var d := config()
	var fuente: AudioStream = mezcla.cargar(d.uid) if disponible(d.uid) else null
	if not fuente:
		detener()
		mezcla.m.aviso.text = "No se pudo abrir el audio. Revisá Biblioteca → Audio."
		return
	mezcla.m.biblioteca.sonido.stop()
	configurar_bucle(fuente,d.bucle)
	var anterior := activo
	var voz := voces[1] if anterior==voces[0] or (anterior==null and voces[0].playing) else voces[0]
	cancelar_transicion(voz)
	liberar(voz)
	activo = voz
	historia = mezcla.m.datos.historia
	uid = d.uid
	voz.stream = fuente
	voz.volume_linear = 0.0 if d.fundido>0 else 1.0
	voz.play()
	if anterior!=null: fundir(anterior,true,d.fundido)
	fundir(voz,false,d.fundido)
	indicar()

func detener(inmediato := false,duracion := -1.0) -> void:
	activo = null
	for voz in voces:
		if inmediato:
			cancelar_transicion(voz)
			liberar(voz)
		elif voz.playing: fundir(voz,true,config().fundido if duracion<0 else duracion)
	indicar()

func entrar(anterior: Dictionary,corte: bool) -> void:
	var d := config()
	var continua: bool = activo!=null and uid==d.uid and historia==mezcla.m.datos.historia and d.automatico and not corte
	# Evitar que el volumen de destino amplifique una pista saliente o la desmute.
	if corte or anterior.get("silencio",false) or anterior.get("volumen",0)==0 or d.silencio or d.volumen==0:
		if not continua: detener(true)
		else:
			for voz in voces:
				if voz!=activo:
					cancelar_transicion(voz)
					liberar(voz)
	else:
		for voz in voces:
			if voz.playing and (voz!=activo or not continua):
				voz.volume_linear *= float(anterior.volumen)/d.volumen
	actualizar_lista()
	if not d.automatico or not disponible(d.uid):
		if activo!=null: detener(false,anterior.get("fundido",0.))
	elif continua:
		configurar_bucle(activo.stream,d.bucle)
	else: reproducir()
