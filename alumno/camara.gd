const M := preload("res://alumno/matrices3d.gd")


# Crea la matriz de vista de la camara
static func vista(ojo: Vector3, objetivo: Vector3, arriba: Vector3) -> M.Matriz4:
	var adelante := (objetivo - ojo).normalized()
	var derecha := adelante.cross(arriba).normalized()
	var arriba_real := derecha.cross(adelante)
	var atras := -adelante
	return M.Matriz4.new([
		derecha.x, derecha.y, derecha.z, -derecha.dot(ojo),
		arriba_real.x, arriba_real.y, arriba_real.z, -arriba_real.dot(ojo),
		atras.x, atras.y, atras.z, -atras.dot(ojo),
		0.0, 0.0, 0.0, 1.0])


# Crea la matriz de proyeccion en perspectiva
static func perspectiva(fov_vertical: float, aspecto: float, cerca: float, lejos: float) -> M.Matriz4:
	var f := 1.0 / tan(deg_to_rad(fov_vertical) / 2.0)
	return M.Matriz4.new([
		f / aspecto, 0.0, 0.0, 0.0,
		0.0, f, 0.0, 0.0,
		0.0, 0.0, -(lejos + cerca) / (lejos - cerca), -2.0 * lejos * cerca / (lejos - cerca),
		0.0, 0.0, -1.0, 0.0])


# Crea la matriz de proyeccion ortografica
static func ortografica(alto: float, aspecto: float, cerca: float, lejos: float) -> M.Matriz4:
	return M.Matriz4.new([
		2.0 / (alto * aspecto), 0.0, 0.0, 0.0,
		0.0, 2.0 / alto, 0.0, 0.0,
		0.0, 0.0, -2.0 / (lejos - cerca), -(lejos + cerca) / (lejos - cerca),
		0.0, 0.0, 0.0, 1.0])


# Transforma un punto 3D a coordenadas de recorte
static func a_recorte(m: M.Matriz4, p: Vector3) -> Vector4:
	var r := []
	for fila in 4:
		r.append(m.v[fila * 4] * p.x + m.v[fila * 4 + 1] * p.y + m.v[fila * 4 + 2] * p.z + m.v[fila * 4 + 3])
	return Vector4(r[0], r[1], r[2], r[3])


# Convierte coordenadas de recorte a pixeles en pantalla
static func a_pantalla(recorte: Vector4, tamano: Vector2) -> Vector2:
	var x := recorte.x / recorte.w
	var y := recorte.y / recorte.w
	return Vector2((x * 0.5 + 0.5) * tamano.x, (1.0 - (y * 0.5 + 0.5)) * tamano.y)


# Proyecta un punto 3D directamente a coordenadas de pantalla
static func proyectar(pv: M.Matriz4, p: Vector3, tamano: Vector2) -> Vector2:
	return a_pantalla(a_recorte(pv, p), tamano)


# Verifica si un punto 3D esta dentro del volumen de vision
static func visible(pv: M.Matriz4, p: Vector3) -> bool:
	var c := a_recorte(pv, p)
	if c.w <= 0.0:
		return false
	return absf(c.x / c.w) <= 1.0 and absf(c.y / c.w) <= 1.0 and absf(c.z / c.w) <= 1.0
