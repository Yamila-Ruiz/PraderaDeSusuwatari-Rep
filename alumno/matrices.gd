extends Node

class Matriz3:
	var v: Array = [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0]

	# Inicializa una matriz 3x3
	func _init(valores: Array = []) -> void:
		if valores.size() == 9:
			v = valores.duplicate()


# Devuelve una matriz identidad 3x3
static func identidad() -> Matriz3:
	return Matriz3.new()


# Crea una matriz de traslacion 2D
static func trasladar(d: Vector2) -> Matriz3:
	return Matriz3.new([1.0, 0.0, d.x, 0.0, 1.0, d.y, 0.0, 0.0, 1.0])


# Crea una matriz de escalado 2D
static func escalar(s: Vector2) -> Matriz3:
	return Matriz3.new([s.x, 0.0, 0.0, 0.0, s.y, 0.0, 0.0, 0.0, 1.0])


# Crea una matriz de rotacion 2D
static func rotar(angulo: float) -> Matriz3:
	var c:= cos(angulo)
	var s:= sin(angulo)
	return Matriz3.new([c, -s, 0.0, s, c, 0.0, 0.0, 0.0, 1.0])


# Crea una matriz de sesgado horizontal 2D
static func sesgar(k: float) -> Matriz3:
	return Matriz3.new([1.0, k, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0])


# Multiplica dos matrices 3x3
static func multiplicar(a: Matriz3, b: Matriz3) -> Matriz3:
	var resultado:= []
	for fila in 3:
		for columna in 3:
			var suma:= 0.0
			for i in 3:
				suma += a.v[fila * 3 + i] * b.v[i * 3 + columna]
			resultado.append(suma)
	return Matriz3.new(resultado)


# Aplica una matriz 3x3 a un punto 2D
static func aplicar(m: Matriz3, p: Vector2) -> Vector2:
	return Vector2(m.v[0] * p.x + m.v[1] * p.y + m.v[2], m.v[3] * p.x + m.v[4] * p.y + m.v[5])


# Compone una lista de transformaciones matriciales 3x3
static func componer(lista: Array) -> Matriz3:
	var resultado:= identidad()
	for m in lista:
		resultado = multiplicar(m, resultado)
	return resultado


# Crea una matriz de rotacion alrededor de un punto c
static func rotar_alrededor(c: Vector2, angulo: float) -> Matriz3:
	return componer([trasladar(-c), rotar(angulo), trasladar(c)])


# Convierte una Matriz3 a Transform2D de Godot
static func a_transform2d(m: Matriz3) -> Transform2D:
	return Transform2D(Vector2(m.v[0], m.v[3]), Vector2(m.v[1], m.v[4]), Vector2(m.v[2], m.v[5]))
