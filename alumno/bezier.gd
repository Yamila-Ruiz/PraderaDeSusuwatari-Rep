# M8 · Curvas de Bézier: de Casteljau, muestreo, largo y punto a una distancia.
# Recuperada del rally.pck (Jefe de Mundo 2): sin cambios de lógica; los comentarios
# originales no venían en el archivo compilado.

static func _siguiente_nivel(nivel: Array, t: float) -> Array:
	var resultado:= []
	for i in range(nivel.size() - 1):
		resultado.append(nivel[i] * (1.0 - t) + nivel[i + 1] * t)
	return resultado

static func bezier(puntos: Array, t: float) -> Vector2:
	if puntos.is_empty():
		return Vector2.ZERO
	var nivel:= puntos.duplicate()
	for _paso in range(puntos.size() - 1):
		nivel = _siguiente_nivel(nivel, t)
	return nivel[0]

static func muestrear(puntos: Array, n: int) -> PackedVector2Array:
	var polilinea:= PackedVector2Array()
	for i in range(n + 1):
		polilinea.append(bezier(puntos, float(i) / n))
	return polilinea

static func largo(polilinea: PackedVector2Array) -> float:
	var total:= 0.0
	for i in range(1, polilinea.size()):
		total += polilinea[i].distance_to(polilinea[i - 1])
	return total

static func punto_a_distancia(polilinea: PackedVector2Array, d: float) -> Vector2:
	if polilinea.is_empty():
		return Vector2.ZERO
	if d <= 0.0:
		return polilinea[0]
	var recorrido:= 0.0
	for i in range(1, polilinea.size()):
		var tramo:= polilinea[i].distance_to(polilinea[i - 1])
		if tramo > 0.0 and recorrido + tramo >= d:
			var fraccion:= (d - recorrido) / tramo
			return polilinea[i - 1] + (polilinea[i] - polilinea[i - 1]) * fraccion
		recorrido += tramo
	return polilinea[polilinea.size() - 1]

static func tangente(puntos: Array, t: float) -> Vector2:
	if puntos.size() < 2:
		return Vector2.ZERO
	var nivel:= puntos.duplicate()
	for _paso in range(puntos.size() - 2):
		nivel = _siguiente_nivel(nivel, t)
	return (nivel[1] - nivel[0]).normalized()

