extends RefCounted

# Los sólidos se construyen una vez y se comparten entre tiradas y visores.
static func crear(n: int,icosaedro: Array) -> Array:
	if n==20: return icosaedro
	var puntos: Array[Vector3] = []
	match n:
		4,6:
			for x in [-1,1]:
				for y in [-1,1]:
					for z in [-1,1]:
						if n==6 or x*y*z==1: puntos.append(Vector3(x,y,z).normalized())
		8:
			puntos.assign([Vector3.UP,Vector3.DOWN,Vector3.LEFT,Vector3.RIGHT,Vector3.BACK,Vector3.FORWARD])
		10:
			# Trapezoedro pentagonal con dos coronas alternadas.
			var h := (1.0-cos(PI/5))/(1.0+cos(PI/5))
			puntos.assign([Vector3.UP,Vector3.DOWN])
			for i in 10:
				var a := i*PI/5
				puntos.append(Vector3(.86*cos(a),h if i%2 else -h,.86*sin(a)))
		12:
			for cara in icosaedro: puntos.append(cara.base.z)
	var caras := []
	var vistas := {}
	for i in puntos.size():
		for j in range(i+1,puntos.size()):
			for k in range(j+1,puntos.size()):
				var normal := (puntos[j]-puntos[i]).cross(puntos[k]-puntos[i]).normalized()
				if normal.dot(puntos[i])<0: normal = -normal
				var distancia := normal.dot(puntos[i])
				if distancia<.001: continue
				var vertices: Array[Vector3] = []
				var clave := 0
				for p in puntos.size():
					var delta := normal.dot(puntos[p])-distancia
					if delta>.0001:
						vertices.clear()
						break
					if absf(delta)<.0001:
						vertices.append(puntos[p])
						clave |= 1<<p
				if vertices.is_empty() or vistas.has(clave): continue
				vistas[clave] = true
				var centro := Vector3.ZERO
				for v in vertices: centro += v
				centro /= vertices.size()
				var arriba := (vertices[0]-centro).normalized()
				if n==6: arriba = arriba.rotated(normal,PI/4)
				var base := Basis(arriba.cross(normal),arriba,normal)
				vertices.sort_custom(func(a,b): return atan2(a.dot(base.y),a.dot(base.x))<atan2(b.dot(base.y),b.dot(base.x)))
				caras.append({"vertices":vertices,"centro":centro,"base":base})
	assert(caras.size()==n)
	if n==4: return caras
	var orden := []
	orden.resize(n)
	var indice := 0
	for cara in caras:
		if cara.base.z.dot(Vector3(1,2.13,4.31))<=0: continue
		orden[indice] = cara
		for otra in caras:
			if otra.base.z.is_equal_approx(-cara.base.z):
				orden[n-1-indice] = otra
				break
		indice += 1
	return orden
