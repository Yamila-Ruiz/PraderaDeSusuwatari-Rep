# M7 · Matrices homogéneas 3×3 para el plano (escalar, rotar, trasladar, sesgar y componer).
# Recuperada del rally.pck (Jefe de Mundo 2): sin cambios de lógica; los comentarios
# originales no venían en el archivo compilado.
extends Node

class Matriz3:
	var v: Array = [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0]

	func _init(valores: Array = []) -> void:
		if valores.size() == 9:
			v = valores.duplicate()

static func identidad() -> Matriz3:
	return Matriz3.new()

static func trasladar(d: Vector2) -> Matriz3:
	return Matriz3.new([1.0, 0.0, d.x, 0.0, 1.0, d.y, 0.0, 0.0, 1.0])

static func escalar(s: Vector2) -> Matriz3:
	return Matriz3.new([s.x, 0.0, 0.0, 0.0, s.y, 0.0, 0.0, 0.0, 1.0])

static func rotar(angulo: float) -> Matriz3:
	var c:= cos(angulo)
	var s:= sin(angulo)
	return Matriz3.new([c, -s, 0.0, s, c, 0.0, 0.0, 0.0, 1.0])

static func sesgar(k: float) -> Matriz3:
	return Matriz3.new([1.0, k, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0])

static func multiplicar(a: Matriz3, b: Matriz3) -> Matriz3:
	var resultado:= []
	for fila in 3:
		for columna in 3:
			var suma:= 0.0
			for i in 3:
				suma += a.v[fila * 3 + i] * b.v[i * 3 + columna]
			resultado.append(suma)
	return Matriz3.new(resultado)

static func aplicar(m: Matriz3, p: Vector2) -> Vector2:
	return Vector2(m.v[0] * p.x + m.v[1] * p.y + m.v[2], m.v[3] * p.x + m.v[4] * p.y + m.v[5])

static func componer(lista: Array) -> Matriz3:
	var resultado:= identidad()
	for m in lista:
		resultado = multiplicar(m, resultado)
	return resultado

static func rotar_alrededor(c: Vector2, angulo: float) -> Matriz3:
	return componer([trasladar(-c), rotar(angulo), trasladar(c)])

static func a_transform2d(m: Matriz3) -> Transform2D:
	return Transform2D(Vector2(m.v[0], m.v[3]), Vector2(m.v[1], m.v[4]), Vector2(m.v[2], m.v[5]))

