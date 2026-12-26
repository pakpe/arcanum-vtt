extends SceneTree
# Instrumentación de una copia temporal del HTML exportado. No requiere televisor.
func _initialize() -> void:
	call_deferred("prueba")

func prueba() -> void:
	var dir := OS.get_cmdline_user_args()[-1]
	assert(OS.get_user_data_dir().begins_with(dir+"/"))
	AudioServer.set_bus_mute(0,true)
	var m = load("res://mesa.tscn").instantiate()
	root.add_child(m)
	m.alternar_visor()
	m.todo_niebla(false)
	var c = m.mezcla.canales.musica
	c.config().uid = "incluido_senderos"
	c.reproducir()
	var ruta = m.proyeccion.pagina_cast(m.red.emision.iniciar())
	var control := TCPServer.new()
	assert(control.listen(0,"127.0.0.1")==OK)
	var html := FileAccess.get_file_as_string(ruta)
	html = html.replace("fuente.connect(audio.destination)","fuente.connect(analizador)")
	html += """
<script>
const resultado=new WebSocket('ws://127.0.0.1:%d/')
resultado.onopen=async()=>{
  await inicio.onclick()
  if(!audio){resultado.send('Sin audio'); return}
  window.analizador=audio.createAnalyser()
  analizador.connect(audio.destination)
  const v=new Float32Array(analizador.fftSize)
  const id=setInterval(()=>{
    analizador.getFloatTimeDomainData(v)
    const pico=Math.max(...v)
    if(!lienzo.hidden && pico>.001 && dibujo.getImageData(0,0,lienzo.width,lienzo.height).data.some((n,i)=>i%%4!==3 && n>15)){
      clearInterval(id)
      resultado.send('OK '+lienzo.width+'x'+lienzo.height+' pico '+pico)
      cerrar()
    }
  },100)
}
</script>"""%control.get_local_port()
	var f := FileAccess.open(dir+"/control.html",FileAccess.WRITE)
	f.store_string(html)
	f.close()
	var ws: WebSocketPeer
	var fin := Time.get_ticks_msec()+65000
	while Time.get_ticks_msec()<fin:
		if ws==null and control.is_connection_available():
			ws = WebSocketPeer.new()
			assert(ws.accept_stream(control.take_connection())==OK)
		if ws!=null:
			ws.poll()
			if ws.get_available_packet_count()>0:
				var texto := ws.get_packet().get_string_from_utf8()
				print("NAVEGADOR ",texto)
				m.alternar_visor()
				quit(0 if texto.begins_with("OK ") else 1)
				return
		await process_frame
	print("Tiempo agotado · control ",ws!=null," · emisión ",m.red.emision.activo)
	quit(1)
