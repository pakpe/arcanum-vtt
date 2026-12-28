extends "res://niebla.gd"

# Una pincelada conserva la cobertura y el estilo por píxel en los canales LA8.
func pincelar(a: Vector2,b: Vector2,radio: float,borrar: bool,estilo: int) -> void:
	if borrador==null or radio<=0 or mapa.x<=0 or mapa.y<=0: return
	var escala := Vector2(LADO,LADO)/mapa
	var inicio := a*escala
	var fin := b*escala
	var radios := Vector2.ONE*radio*escala
	var minimo := Vector2i((inicio.min(fin)-radios-Vector2.ONE).floor()).clampi(0,LADO-1)
	var maximo := Vector2i((inicio.max(fin)+radios+Vector2.ONE).ceil()).clampi(0,LADO-1)
	var segmento := (fin-inicio)/radios
	var longitud := segmento.length_squared()
	var tinta := float(clampi(estilo,0,3))/3.0
	for y in range(minimo.y,maximo.y+1):
		for x in range(minimo.x,maximo.x+1):
			var relativo := (Vector2(x,y)+Vector2(.5,.5)-inicio)/radios
			var t := clampf(relativo.dot(segmento)/longitud,0.0,1.0) if longitud>0.000001 else 0.0
			var distancia := (relativo-segmento*t).length()
			if distancia>=1.0: continue
			var cobertura := 1.0-smoothstep(0.65,1.0,distancia)
			var previo := borrador.get_pixel(x,y)
			var alpha := minf(previo.a,1.0-cobertura) if borrar else maxf(previo.a,cobertura)
			var tono := previo.r if borrar or cobertura<0.5 else tinta
			borrador.set_pixel(x,y,Color(tono,tono,tono,alpha))
	preview.update(borrador)
