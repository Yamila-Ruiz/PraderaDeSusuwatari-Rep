# Rol MUNDO · Arbusto de flores generado con una regla recursiva (fractal).
#
# La regla: una rama crece hacia arriba; en su punta nacen RAMIFICACION ramas
# hijas, más cortas (FACTOR) e inclinadas (APERTURA), repartidas alrededor.
# Cada hija vuelve a aplicar la misma regla hasta llegar al nivel 0, donde en
# lugar de ramas se pone una flor.
#
# Con NIVELES = 3 y RAMIFICACION = 3 hay 1 + 3 + 9 = 13 ramas que se dividen
# y 27 flores: cada nivel multiplica por 3 el número de puntas.
@tool
extends RefCounted

const M := preload("res://alumno/matrices3d.gd")

const NIVELES := 3
const RAMIFICACION := 3
const FACTOR := 0.65
const APERTURA := 0.6   # radianes que se inclina cada rama hija
const GROSOR := 0.06

const COLOR_TALLO := Color(0.3, 0.55, 0.25)
const COLORES_FLOR := [
	Color(0.97, 0.66, 0.78),  # rosa
	Color(0.99, 0.88, 0.55),  # amarillo
	Color(0.8, 0.72, 0.95),   # lila
	Color(1.0, 1.0, 1.0),     # blanco
]

static var _tallo_base: CylinderMesh
static var _flor_base: SphereMesh


static func _mallas_base() -> void:
	if _tallo_base == null:
		_tallo_base = CylinderMesh.new()
		_tallo_base.top_radius = GROSOR * 0.7
		_tallo_base.bottom_radius = GROSOR
		_tallo_base.height = 1.0
		_tallo_base.radial_segments = 6
		_tallo_base.rings = 1
	if _flor_base == null:
		_flor_base = SphereMesh.new()
		_flor_base.radius = 0.13
		_flor_base.height = 0.2
		_flor_base.radial_segments = 8
		_flor_base.rings = 4


# Aplica la regla a una rama que nace en "base": una matriz 4×4 de la Misión 11 cuyo
# eje y apunta hacia donde crece la rama.
static func _rama(tallos: SurfaceTool, flores: SurfaceTool, base: M.Matriz4, largo: float, nivel: int, giro: float) -> void:
	if nivel == 0:
		flores.append_from(_flor_base, 0, M.a_transform3d(base))
		return
	# El cilindro mide 1 de alto y está centrado: primero se escala al largo y después
	# se sube la mitad (componer aplica primero el primero de la lista).
	var local := M.componer([M.escalar(Vector3(1.0, largo, 1.0)), M.trasladar(Vector3(0.0, largo / 2.0, 0.0))])
	tallos.append_from(_tallo_base, 0, M.a_transform3d(M.multiplicar(base, local)))
	# La punta: la base movida "largo" sobre su propio eje y.
	var punta := M.multiplicar(base, M.trasladar(Vector3(0.0, largo, 0.0)))
	for k in range(RAMIFICACION):
		var angulo := giro + TAU * float(k) / RAMIFICACION
		# Cada hija se inclina APERTURA en x y luego se reparte alrededor girando en y.
		var hija := M.multiplicar(punta, M.componer([M.rotar_x(APERTURA), M.rotar_y(angulo)]))
		_rama(tallos, flores, hija, largo * FACTOR, nivel - 1, giro + 0.4)


# Crea un arbusto completo con dos mallas: una de tallos y otra de flores.
static func crear(posicion: Vector3, tamano: float, color_flor: Color) -> Node3D:
	_mallas_base()
	var tallos := SurfaceTool.new()
	var flores := SurfaceTool.new()
	_rama(tallos, flores, M.identidad(), tamano, NIVELES, 0.0)

	var arbusto := Node3D.new()
	arbusto.name = "ArbustoFractal"
	arbusto.position = posicion

	var material_tallo := StandardMaterial3D.new()
	material_tallo.albedo_color = COLOR_TALLO
	material_tallo.roughness = 0.9
	var vista_tallos := MeshInstance3D.new()
	vista_tallos.mesh = tallos.commit()
	vista_tallos.material_override = material_tallo
	arbusto.add_child(vista_tallos)

	var material_flor := StandardMaterial3D.new()
	material_flor.albedo_color = color_flor
	material_flor.roughness = 0.5
	var vista_flores := MeshInstance3D.new()
	vista_flores.mesh = flores.commit()
	vista_flores.material_override = material_flor
	arbusto.add_child(vista_flores)
	return arbusto
