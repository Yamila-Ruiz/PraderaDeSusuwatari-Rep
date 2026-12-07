# M9 · B-spline cúbica uniforme: abierta, cerrada, tangente y tramos afectados.
# Recuperada del rally.pck (Jefe de Mundo 2): sin cambios de lógica; los comentarios
# originales no venían en el archivo compilado.

static func base(t: float) -> Array:
	var u:= 1.0 - t
	return [
		u * u * u / 6.0,
		(3.0 * t * t * t - 6.0 * t * t + 4.0) / 6.0,
		(-3.0 * t * t * t + 3.0 * t * t + 3.0 * t + 1.0) / 6.0,
		t * t * t / 6.0,
	]

static func bspline(P: Array, i: int, t: float) -> Vector2:
	var b:= base(t)
	var punto:= Vector2.ZERO
	for k in range(4):
		punto += P[(i + k) % P.size()] * b[k]
	return punto

static func numero_de_tramos(P: Array, cerrada: bool = false) -> int:
	if cerrada:
		return P.size()
	return maxi(P.size() - 3, 0)

static func _polilinea(P: Array, tramos: int, n: int) -> PackedVector2Array:
	var polilinea:= PackedVector2Array()
	if tramos < 1:
		return polilinea
	for i in range(tramos):
		for k in range(n):
			polilinea.append(bspline(P, i, float(k) / n))
	polilinea.append(bspline(P, tramos - 1, 1.0))
	return polilinea

static func bspline_abierta(P: Array, n: int) -> PackedVector2Array:
	return _polilinea(P, numero_de_tramos(P, false), n)

static func bspline_cerrada(P: Array, n: int) -> PackedVector2Array:
	return _polilinea(P, numero_de_tramos(P, true), n)

static func tangente_bspline(P: Array, i: int, t: float) -> Vector2:
	var d:= [
		-(1.0 - t) * (1.0 - t) / 2.0,
		(3.0 * t * t - 4.0 * t) / 2.0,
		(-3.0 * t * t + 2.0 * t + 1.0) / 2.0,
		t * t / 2.0,
	]
	var v:= Vector2.ZERO
	for k in range(4):
		v += P[(i + k) % P.size()] * d[k]
	return v.normalized()

static func tramos_afectados(P: Array, indice: int, desplazamiento: Vector2, cerrada: bool = false) -> Array:
	var movidos:= P.duplicate()
	movidos[indice] = P[indice] + desplazamiento
	var afectados:= []
	for i in range(numero_de_tramos(P, cerrada)):
		var cambia:= false
		for paso in range(5):
			var t:= paso / 4.0
			if bspline(P, i, t).distance_to(bspline(movidos, i, t)) > 1e-06:
				cambia = true
		if cambia:
			afectados.append(i)
	return afectados

