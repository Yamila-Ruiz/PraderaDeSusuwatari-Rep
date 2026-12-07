# Rol JUEGO · Una estrellita de azúcar que se recoge.
#
# La malla es propia: una estrella de 5 puntas extruida (con grosor), armada
# triángulo por triángulo. Flota, gira y, cuando el personaje la toca
# (su área detecta el cuerpo), avisa con la señal "recogida" y desaparece.
@tool
extends Area3D

signal recogida

const RADIO_EXTERIOR := 0.55
const RADIO_INTERIOR := 0.24
const GROSOR := 0.22
const VELOCIDAD_GIRO := 1.6
const ALTURA_FLOTE := 0.18

var color := Color(0.97, 0.66, 0.78)
var _altura_base := 0.0
var _fase := 0.0
var _vista: MeshInstance3D


# Construye la malla de la estrella con SurfaceTool.
static func crear_malla() -> ArrayMesh:
	var contorno: Array[Vector3] = []
	for i in range(10):
		var angulo := -PI / 2.0 + i * PI / 5.0
		var r := RADIO_EXTERIOR if i % 2 == 0 else RADIO_INTERIOR
		contorno.append(Vector3(cos(angulo) * r, sin(angulo) * r, 0.0))
	var frente := Vector3(0.0, 0.0, GROSOR / 2.0)
	var atras := Vector3(0.0, 0.0, -GROSOR / 2.0)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(10):
		var p := contorno[i]
		var q := contorno[(i + 1) % 10]
		# Cara de enfrente y cara de atrás (como un abanico desde el centro).
		st.add_vertex(frente); st.add_vertex(q + frente); st.add_vertex(p + frente)
		st.add_vertex(atras); st.add_vertex(p + atras); st.add_vertex(q + atras)
		# El costado: dos triángulos entre la orilla de enfrente y la de atrás.
		st.add_vertex(p + frente); st.add_vertex(q + frente); st.add_vertex(q + atras)
		st.add_vertex(p + frente); st.add_vertex(q + atras); st.add_vertex(p + atras)
	st.generate_normals()
	return st.commit()


func _ready() -> void:
	_altura_base = position.y
	_fase = randf() * TAU

	_vista = MeshInstance3D.new()
	_vista.mesh = crear_malla()
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 0.35
	material.roughness = 0.35
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_vista.material_override = material
	add_child(_vista)

	var colision := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = 0.75
	colision.shape = esfera
	add_child(colision)

	body_entered.connect(_al_entrar)


func _process(delta: float) -> void:
	_fase += delta
	_vista.rotate_y(VELOCIDAD_GIRO * delta)
	position.y = _altura_base + sin(_fase * 2.0) * ALTURA_FLOTE


func _al_entrar(cuerpo: Node3D) -> void:
	if Engine.is_editor_hint():
		return
	if cuerpo is CharacterBody3D:
		recogida.emit()
		queue_free()
