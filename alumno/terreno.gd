# Rol MUNDO · El terreno de la pradera, hecho con una malla propia (ArrayMesh).
#
# La altura de cada punto sale de una función: colinas suaves con senos,
# lagunas que hunden el terreno por debajo del agua (y = 0), islotes que lo
# vuelven a subir dentro de las lagunas y un borde que baja al mar.
# Con esa función se arma una cuadrícula de vértices, sus normales,
# sus coordenadas de textura (UV), un color por vértice y los triángulos.
#
# Es @tool: la malla también se genera en el editor, así el terreno se ve en la
# vista 3D sin ejecutar el juego. Las funciones static (altura, normal...) las
# usan otros scripts para poner cosas sobre el pasto.
@tool
extends StaticBody3D

# Tamaño del terreno en metros (eje X y eje Z) y cuántas celdas tiene por lado.
const ANCHO := 96.0
const FONDO := 76.0
const DIVISIONES_X := 120
const DIVISIONES_Z := 96

# Lagunas: centro (x, z) y radios (rx, rz) de una elipse. Salen del boceto.
const LAGUNAS := [
	[Vector2(-0.7, -9.3), Vector2(23.6, 6.8)],
	[Vector2(-19.3, 7.9), Vector2(12.1, 5.0)],
	[Vector2(22.1, 8.2), Vector2(10.7, 5.7)],
]

# Islotes dentro de las lagunas, con la misma forma de elipse.
const ISLOTES := [
	[Vector2(-7.1, -10.7), Vector2(5.0, 1.8)],
	[Vector2(8.6, -7.5), Vector2(4.3, 1.7)],
	[Vector2(-19.3, 7.9), Vector2(3.9, 1.5)],
]

const PROFUNDIDAD_LAGUNA := 2.2
const ALTURA_ISLOTE := 2.4

const COLOR_PASTO := Color(0.36, 0.62, 0.28)
const COLOR_PASTO_CLARO := Color(0.5, 0.74, 0.34)
const COLOR_ORILLA := Color(0.78, 0.72, 0.52)


# Convierte un punto del boceto (docs/boceto.png, en píxeles) a (x, z) en metros.
# 14 píxeles del dibujo = 1 metro; el centro del dibujo (610, 760) es el origen.
static func desde_boceto(punto: Vector2) -> Vector2:
	return (punto - Vector2(610, 760)) / 14.0


# Un punto del boceto puesto sobre el pasto (o sobre el agua), "sobre" metros arriba.
static func sobre_el_suelo(punto: Vector2, sobre: float) -> Vector3:
	var xz := desde_boceto(punto)
	return Vector3(xz.x, maxf(altura(xz.x, xz.y), 0.0) + sobre, xz.y)


# Distancia "elíptica": vale 0 en el centro de la elipse y 1 en su borde.
static func _elipse(x: float, z: float, centro: Vector2, radios: Vector2) -> float:
	var dx := (x - centro.x) / radios.x
	var dz := (z - centro.y) / radios.y
	return dx * dx + dz * dz


# La altura del terreno en el punto (x, z).
static func altura(x: float, z: float) -> float:
	var h := 0.9 + 0.35 * sin(x * 0.21) * cos(z * 0.17) + 0.2 * sin(x * 0.07 + z * 0.11)
	for laguna in LAGUNAS:
		var d := _elipse(x, z, laguna[0], laguna[1])
		h -= PROFUNDIDAD_LAGUNA * (1.0 - smoothstep(0.55, 1.15, d))
	for islote in ISLOTES:
		var d := _elipse(x, z, islote[0], islote[1])
		h += ALTURA_ISLOTE * (1.0 - smoothstep(0.6, 1.0, d))
	# El borde de la isla baja hasta quedar bajo el agua.
	var e := maxf(absf(x) / (ANCHO * 0.44), absf(z) / (FONDO * 0.44))
	h -= 4.0 * smoothstep(0.92, 1.05, e)
	return h


# La normal se calcula con diferencias centrales: cuánto sube la altura
# hacia X y hacia Z. Es perpendicular a la superficie en ese punto.
static func normal(x: float, z: float) -> Vector3:
	var e := 0.25
	var dx := altura(x - e, z) - altura(x + e, z)
	var dz := altura(x, z - e) - altura(x, z + e)
	return Vector3(dx, 2.0 * e, dz).normalized()


static func crear_malla() -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normales := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colores := PackedColorArray()
	var indices := PackedInt32Array()

	# 1) Vértices: una cuadrícula de (DIVISIONES_X + 1) × (DIVISIONES_Z + 1) puntos.
	for j in range(DIVISIONES_Z + 1):
		for i in range(DIVISIONES_X + 1):
			var x := -ANCHO / 2.0 + ANCHO * float(i) / DIVISIONES_X
			var z := -FONDO / 2.0 + FONDO * float(j) / DIVISIONES_Z
			var y := altura(x, z)
			vertices.append(Vector3(x, y, z))
			normales.append(normal(x, z))
			# La textura se repite cada 4 metros.
			uvs.append(Vector2(x, z) / 4.0)
			# Color por altura: orilla de arena cerca del agua, pasto arriba.
			var pasto := COLOR_PASTO.lerp(COLOR_PASTO_CLARO, clampf((y - 0.6) / 0.8, 0.0, 1.0))
			colores.append(COLOR_ORILLA.lerp(pasto, smoothstep(0.05, 0.45, y)))

	# 2) Triángulos: cada celda son dos triángulos, en el orden de las
	#    manecillas del reloj visto desde arriba (la cara de enfrente de Godot).
	var por_fila := DIVISIONES_X + 1
	for j in range(DIVISIONES_Z):
		for i in range(DIVISIONES_X):
			var a := j * por_fila + i
			var b := a + 1
			var c := a + por_fila
			var d := c + 1
			for indice in [a, b, c, b, d, c]:
				indices.append(indice)

	var arreglos := []
	arreglos.resize(Mesh.ARRAY_MAX)
	arreglos[Mesh.ARRAY_VERTEX] = vertices
	arreglos[Mesh.ARRAY_NORMAL] = normales
	arreglos[Mesh.ARRAY_TEX_UV] = uvs
	arreglos[Mesh.ARRAY_COLOR] = colores
	arreglos[Mesh.ARRAY_INDEX] = indices

	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arreglos)
	return malla


# Material propio del terreno: el color de cada vértice multiplicado por una
# textura de ruido que da manchitas de pasto. Poco brillo (rugoso).
static func crear_material() -> StandardMaterial3D:
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.08
	var textura := NoiseTexture2D.new()
	textura.noise = ruido
	textura.seamless = true
	textura.width = 256
	textura.height = 256
	var degradado := Gradient.new()
	degradado.set_color(0, Color(0.72, 0.8, 0.66))
	degradado.set_color(1, Color(1.0, 1.0, 1.0))
	textura.color_ramp = degradado

	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	# Los colores de los vértices están en sRGB (como los del editor). Sin esto Godot
	# los toma como lineales y el pasto se ve deslavado, casi blanco.
	material.vertex_color_is_srgb = true
	material.albedo_texture = textura
	material.roughness = 0.92
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


# Al entrar a la escena (en el juego y en el editor) se crean la malla y su
# colisión como hijos. No se guardan en la escena: se generan cada vez.
func _ready() -> void:
	var malla := crear_malla()

	var vista := MeshInstance3D.new()
	vista.name = "Malla"
	vista.mesh = malla
	vista.material_override = crear_material()
	add_child(vista)

	var colision := CollisionShape3D.new()
	colision.name = "Colision"
	var forma := malla.create_trimesh_shape()
	if forma is ConcavePolygonShape3D:
		forma.backface_collision = true
	colision.shape = forma
	add_child(colision)
