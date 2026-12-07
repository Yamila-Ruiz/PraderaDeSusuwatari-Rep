const PREDICCIONES := [Vector3(0, 0, -1), Vector3(0, 0, 1), Vector3(0, 1, 0)]


class Matriz4:
	var v: Array = [1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0]

	# Inicializa una matriz 4x4
	func _init(valores: Array = []) -> void:
		if valores.size() == 16:
			v = valores.duplicate()


# Devuelve una matriz identidad 4x4
static func identidad() -> Matriz4:
	return Matriz4.new()


# Crea una matriz de traslacion 3D
static func trasladar(d: Vector3) -> Matriz4:
	return Matriz4.new([1.0, 0.0, 0.0, d.x, 0.0, 1.0, 0.0, d.y, 0.0, 0.0, 1.0, d.z, 0.0, 0.0, 0.0, 1.0])


# Crea una matriz de escalado 3D
static func escalar(s: Vector3) -> Matriz4:
	return Matriz4.new([s.x, 0.0, 0.0, 0.0, 0.0, s.y, 0.0, 0.0, 0.0, 0.0, s.z, 0.0, 0.0, 0.0, 0.0, 1.0])


# Crea una matriz de rotacion alrededor del eje X
static func rotar_x(angulo: float) -> Matriz4:
	var c := cos(angulo)
	var s := sin(angulo)
	return Matriz4.new([1.0, 0.0, 0.0, 0.0, 0.0, c, -s, 0.0, 0.0, s, c, 0.0, 0.0, 0.0, 0.0, 1.0])


# Crea una matriz de rotacion alrededor del eje Y
static func rotar_y(angulo: float) -> Matriz4:
	var c := cos(angulo)
	var s := sin(angulo)
	return Matriz4.new([c, 0.0, s, 0.0, 0.0, 1.0, 0.0, 0.0, -s, 0.0, c, 0.0, 0.0, 0.0, 0.0, 1.0])


# Crea una matriz de rotacion alrededor del eje Z
static func rotar_z(angulo: float) -> Matriz4:
	var c := cos(angulo)
	var s := sin(angulo)
	return Matriz4.new([c, -s, 0.0, 0.0, s, c, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0])


# Crea una matriz de sesgado 3D
static func sesgar(k: float) -> Matriz4:
	return Matriz4.new([1.0, k, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0])


# Multiplica dos matrices 4x4
static func multiplicar(a: Matriz4, b: Matriz4) -> Matriz4:
	var r := []
	for fila in 4:
		for columna in 4:
			var suma := 0.0
			for i in 4:
				suma += a.v[fila * 4 + i] * b.v[i * 4 + columna]
			r.append(suma)
	return Matriz4.new(r)


# Aplica una matriz 4x4 a un punto 3D
static func aplicar(m: Matriz4, p: Vector3) -> Vector3:
	return Vector3(
		m.v[0] * p.x + m.v[1] * p.y + m.v[2] * p.z + m.v[3],
		m.v[4] * p.x + m.v[5] * p.y + m.v[6] * p.z + m.v[7],
		m.v[8] * p.x + m.v[9] * p.y + m.v[10] * p.z + m.v[11])


# Compone una lista de transformaciones matriciales 4x4
static func componer(lista: Array) -> Matriz4:
	var resultado := identidad()
	for m in lista:
		resultado = multiplicar(m, resultado)
	return resultado


# Rota alrededor de un eje vertical que pasa por el punto c
static func rotar_alrededor_y(c: Vector3, angulo: float) -> Matriz4:
	return componer([trasladar(-c), rotar_y(angulo), trasladar(c)])


# Crea una matriz de rotacion a partir de angulos de Euler
static func desde_euler(r: Vector3) -> Matriz4:
	return componer([rotar_z(r.z), rotar_x(r.x), rotar_y(r.y)])


# Convierte una Matriz4 a Transform3D de Godot
static func a_transform3d(m: Matriz4) -> Transform3D:
	return Transform3D(
		Basis(Vector3(m.v[0], m.v[4], m.v[8]), Vector3(m.v[1], m.v[5], m.v[9]), Vector3(m.v[2], m.v[6], m.v[10])),
		Vector3(m.v[3], m.v[7], m.v[11]))
