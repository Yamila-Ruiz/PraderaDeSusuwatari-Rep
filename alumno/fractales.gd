const Matrices:= preload("res://alumno/matrices.gd")


# Genera los puntos de la curva fractal de Koch
static func koch(a: Vector2, b: Vector2, n: int) -> PackedVector2Array:
	if n == 0:
		return PackedVector2Array([a, b])
	var tercio:= (b - a) / 3.0
	var p1:= a + tercio
	var p3:= a + tercio * 2.0
	var punta:= p1 + tercio.rotated(-PI / 3.0)
	var resultado:= koch(a, p1, n - 1)

	for parte in [koch(p1, punta, n - 1), koch(punta, p3, n - 1), koch(p3, b, n - 1)]:
		resultado.append_array(parte.slice(1))
	return resultado


# Devuelve los vertices del triangulo equilatero base
static func triangulo_base() -> PackedVector2Array:
	return PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(0.5, -sqrt(3.0) / 2.0)])


# Crea las matrices de transformacion para el triangulo de Sierpinski
static func mapas_sierpinski() -> Array:
	var mapas:= []
	for vertice in triangulo_base():
		mapas.append(Matrices.componer([Matrices.escalar(Vector2(0.5, 0.5)), Matrices.trasladar(vertice * 0.5)]))
	return mapas


# Genera los triangulos del fractal de Sierpinski tras n iteraciones
static func sierpinski(n: int) -> Array:
	var triangulos:= [triangulo_base()]
	var mapas:= mapas_sierpinski()
	for _nivel in range(n):
		var siguientes:= []
		for triangulo in triangulos:
			for mapa in mapas:
				var nuevo:= PackedVector2Array()
				for punto in triangulo:
					nuevo.append(Matrices.aplicar(mapa, punto))
				siguientes.append(nuevo)
		triangulos = siguientes
	return triangulos


# Calcula la dimension fractal
static func dimension(n_copias: float, razon: float) -> float:
	return log(n_copias) / log(1.0 / razon)


# Calcula la longitud total de una polilinea
static func longitud(polilinea: PackedVector2Array) -> float:
	var total:= 0.0
	for i in range(1, polilinea.size()):
		total += polilinea[i].distance_to(polilinea[i - 1])
	return total
