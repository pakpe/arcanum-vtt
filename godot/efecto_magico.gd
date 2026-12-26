extends Node

var mesa
var edad := 2.0
var desde := Vector2.ZERO
var impacto := Vector2.ZERO
var radio := 0.0
var puntos := PackedVector2Array()
var contorno := PackedVector2Array()
var plantilla := 0
var tono: Color
var tipo := 0
var sonido := AudioStreamPlayer2D.new()
var muestras := {}
var halo := GradientTexture2D.new()
var reducido := false

func _ready() -> void:
	set_process(false)
	var gradiente := Gradient.new()
	gradiente.offsets = PackedFloat32Array([0.0,0.2,0.55,1.0])
	gradiente.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0.78),Color(1,1,1,0.22),Color.TRANSPARENT])
	halo.gradient = gradiente
	halo.width = 192
	halo.height = 192
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(0.5,0.5)
	halo.fill_to = Vector2(1,0.5)
	add_child(sonido)
	sonido.max_distance = 2400
	sonido.attenuation = 0.6

func sintetizar(clase: int) -> AudioStreamWAV:
	var onda := AudioStreamWAV.new()
	onda.format = AudioStreamWAV.FORMAT_16_BITS
	onda.mix_rate = 22050
	var pcm := PackedByteArray()
	pcm.resize(onda.mix_rate*3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 178+clase
	var ruido := 0.0
	for i in int(pcm.size()/2):
		var t := i/22050.0
		var soplo := rng.randf_range(-1,1)
		ruido = lerpf(ruido,soplo,0.12)
		var y := sin(TAU*(190*t+680*t*t))*sin(PI*minf(t/0.26,1))*0.24
		var u := t-0.26
		if u>=0:
			var env := (1.0-exp(-u*120))*exp(-u*4.5)
			match clase:
				0: y += (ruido*1.5+0.43*sin(TAU*(48*u+1.8*(1-exp(-u*30)))))*env
				1,2,4:
					var f := float([0,392,523,0,740][clase])
					for k in 3:
						var v := u-0.095*k
						if v>0: y += 0.29*sin(TAU*f*pow(2.0,k/3.0)*v)*(1-exp(-v*80))*exp(-v*4)
				3: y += env*(soplo*0.48+sin(380*u)*0.32)*absf(sin(u*77))
		pcm.encode_s16(i*2,int(clampf(y,-0.89,0.89)*30000*minf(1,(1.5-t)*15)))
	onda.data = pcm
	return onda

func lanzar(a: Vector2,b: Vector2,r: float,clase: int,destinos: PackedVector2Array,volumen: float,suave: bool) -> void:
	desde = a
	impacto = b
	radio = r
	puntos = destinos
	tipo = clase
	reducido = suave
	tono = preload("res://conjuros.gd").TONOS[tipo]
	sonido.stop()
	if volumen>0:
		if not muestras.has(tipo): muestras[tipo] = sintetizar(tipo)
		sonido.stream = muestras[tipo]
		var local: Vector2 = mesa.origen + impacto*mesa.factor()
		sonido.global_position = mesa.tablero.global_position + local.clamp(Vector2.ZERO,mesa.tablero.size)
		sonido.volume_db = linear_to_db(volumen/100.0)
		sonido.play()
	edad = 0
	set_process(true)

func detener() -> void:
	sonido.stop()
	edad = 2
	set_process(false)

func _process(delta: float) -> void:
	edad += delta
	mesa.tablero.queue_redraw()
	if is_instance_valid(mesa.pantalla): mesa.pantalla.queue_redraw()
	if edad>=1.6: set_process(false)

func resplandor(t: Control, p: Vector2,r: float,color: Color) -> void:
	t.draw_texture_rect(halo,Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r),false,color)

func dibujar(t: Control,base: Vector2,escala: float,publico: bool) -> void:
	if edad>=1.6: return
	var a := base+desde*escala
	var b := base+impacto*escala
	var r := radio*escala
	if edad<0.26:
		if reducido or (publico and mesa.niebla.oculta(desde) and not mesa.luz.visible(desde)): return
		for j in 16:
			var p := a.lerp(b,maxf(0,edad/0.26-j*0.016))
			resplandor(t,p,18-j*0.7,Color(tono,1-j/16.0))
		return
	var u := (edad-0.26)/1.34
	var avance := 1-pow(1-u,4)
	var alfa := (1-u)*(0.45 if reducido else 1.0)
	var centro := b
	var angular := plantilla in [2,3,4] and contorno.size()>=3
	if angular:
		var vertices := PackedVector2Array()
		var raiz := b if plantilla==4 else a
		for v in contorno:
			vertices.append(raiz.lerp(base+v*escala,maxf(0.001,avance)))
		t.draw_colored_polygon(vertices,Color(tono,alfa*0.32))
		vertices.append(vertices[0])
		t.draw_polyline(vertices,Color(tono,alfa),2,true)
	else:
		resplandor(t,centro,r*(0.45+avance),Color(tono,alfa*0.72))
		t.draw_arc(centro,maxf(1,r*avance),0,TAU,90,Color(tono,alfa),2,true)
	if not reducido:
		for i in 64:
			var dir := Vector2.from_angle(i*2.39996)
			var lejos := r*(0.22+fposmod(i*0.618,0.8))
			var p := centro+dir*lejos*avance
			p += dir.orthogonal()*sin(u*PI)*r*.12*sin(float(i))
			if angular:
				var inicio := a if plantilla!=4 else b
				var borde := contorno[i%contorno.size()].lerp(contorno[(i+1)%contorno.size()],fposmod(i*0.618,1.0))
				var final := base+borde*escala
				dir = inicio.direction_to(final)
				p = inicio.lerp(final,avance*(0.52+0.48*fposmod(i*0.47,1.0)))
			if tipo==0:
				var fuego := Color("ff4b18").lerp(Color("ffe374"),fposmod(i*0.39,1.0))
				resplandor(t,p-dir*u*r*0.16,r*(0.12+0.18*fposmod(i*0.33,1.0)),Color(fuego,alfa*alfa*0.64))
			resplandor(t,p,5+float(i%9),Color(tono,alfa))
			t.draw_line(p,p-dir*(1-u)*7,Color(Color.WHITE,alfa),1.7,true)
	for punto in puntos:
		if publico and mesa.niebla.oculta(punto) and not mesa.luz.visible(punto): continue
		var p := base+punto*escala
		var h: float = mesa.config.paso*escala*0.5
		t.draw_arc(p,h*(0.9+u*0.5),0,TAU,48,Color(tono,alfa),3,true)
		if tipo==2:
			t.draw_line(p-Vector2(0,h/2),p+Vector2(0,h/2),Color(tono,alfa),4)
			t.draw_line(p-Vector2(h/2,0),p+Vector2(h/2,0),Color(tono,alfa),4)
		if tipo==3 and not reducido:
			var previo := a
			for j in range(1,17):
				var q := a.lerp(p,j/16.0)
				if j<16: q += Vector2.from_angle(j*7.5+floorf(u*13))*8
				t.draw_line(previo,q,Color(tono,alfa),3,true)
				previo=q
