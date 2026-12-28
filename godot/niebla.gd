extends RefCounted

# La máscara ocupa siempre el mismo espacio normalizado, sin depender del zoom.
const LADO := 768
const BYTES := LADO * LADO * 2
const FORMATO := Image.FORMAT_LA8
const LIMITE := Rect2i(0,0,LADO,LADO)
var imagen: Image
var textura: ImageTexture
var mapa: Vector2
var historial: Array[String] = []
var estado := ""
var borrador: Image
var preview: ImageTexture

static func decodificar(s: String) -> PackedByteArray:
	if s.is_empty() or s.length() > BYTES * 2: return PackedByteArray()
	var bytes := Marshalls.base64_to_raw(s)
	if bytes.is_empty(): return PackedByteArray()
	return bytes.decompress(BYTES,FileAccess.COMPRESSION_DEFLATE)

static func valida(s: Variant) -> bool:
	return s is String and decodificar(s).size() == BYTES

func cargar(tam: Vector2, s: String) -> void:
	mapa = tam
	historial.clear()
	restaurar(s)

func restaurar(s: String) -> void:
	descartar()
	estado = s
	var bytes := decodificar(s)
	if bytes.size() == BYTES:
		imagen = Image.create_from_data(LADO,LADO,false,FORMATO,bytes)
	else:
		imagen = Image.create_empty(LADO,LADO,false,FORMATO)
		imagen.fill(Color.BLACK)
		estado = codificar(imagen)
	textura = ImageTexture.create_from_image(imagen)

func codificar(img: Image) -> String:
	return Marshalls.raw_to_base64(img.get_data().compress(FileAccess.COMPRESSION_DEFLATE))

func pixel(p: Vector2) -> Vector2i:
	return Vector2i((p / mapa * LADO).floor()).clampi(0,LADO-1)

func oculta(p: Vector2) -> bool:
	return imagen.get_pixelv(pixel(p)).a > 0.0

func iniciar() -> void:
	borrador = imagen.duplicate()
	preview = ImageTexture.create_from_image(borrador)

func descartar() -> void:
	borrador = null
	preview = null

func confirmar() -> void:
	if borrador == null: return
	var s := codificar(borrador)
	if s != estado:
		historial.append(estado)
		if historial.size() > 20: historial.pop_front()
		estado = s
		imagen = borrador
		textura = preview
	descartar()

func deshacer() -> void:
	if not historial.is_empty(): restaurar(historial.pop_back())

func cubrir(todo: bool) -> void:
	iniciar()
	borrador.fill(Color.BLACK if todo else Color.TRANSPARENT)
	preview.update(borrador)
	confirmar()

# Revela las casillas recorridas y dos casillas a cada lado de cada una.
func revelar_recorridos(recorridos: Array, paso: float, origen: Vector2) -> bool:
	if recorridos.is_empty() or borrador != null or paso <= 0: return false
	iniciar()
	for recorrido in recorridos:
		var a: Vector2 = recorrido[0]
		var b: Vector2 = recorrido[1]
		var n := maxi(1,ceili(a.distance_to(b)/(paso*0.5)))
		for i in range(n+1):
			var celda := ((a.lerp(b,float(i)/n)-origen)/paso).floor()
			var inicio := origen+(celda-Vector2(2,2))*paso
			var fin := origen+(celda+Vector2(3,3))*paso
			var minimo := Vector2i((inicio/mapa*LADO).floor()).clampi(0,LADO)
			var maximo := Vector2i((fin/mapa*LADO).ceil()).clampi(0,LADO)
			var caja := Rect2i(minimo,maximo-minimo).intersection(LIMITE)
			if caja.has_area(): borrador.fill_rect(caja,Color.TRANSPARENT)
	var anterior := estado
	preview.update(borrador)
	confirmar()
	return estado != anterior

func rectangulo(a: Vector2, b: Vector2, ocultar: bool) -> void:
	var caja := Rect2i(pixel(a),pixel(b)-pixel(a)).abs()
	caja.size += Vector2i.ONE
	borrador.fill_rect(caja,Color.BLACK if ocultar else Color.TRANSPARENT)
	preview.update(borrador)

func pintar(a: Vector2, b: Vector2, radio: float, ocultar: bool) -> void:
	var n := maxi(1,ceili(a.distance_to(b)/maxf(1,radio*0.35)))
	var r := Vector2.ONE * radio / mapa * LADO
	var color := Color.BLACK if ocultar else Color.TRANSPARENT
	for i in n:
		var p := pixel(a.lerp(b,float(i+1)/n))
		for y in range(-floori(r.y),floori(r.y)+1):
			var dx := floori(r.x * sqrt(maxf(0,1.0-pow(y/r.y,2))))
			var linea := Rect2i(p.x-dx,p.y+y,dx*2+1,1).intersection(LIMITE)
			if linea.has_area(): borrador.fill_rect(linea,color)
	preview.update(borrador)
