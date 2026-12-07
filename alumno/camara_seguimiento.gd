@tool
extends Camera3D

const DISTANCIA := 8.0
const ALTURA := 4.5
const SUAVIDAD := 5.0
const VELOCIDAD_GIRO := 1.8

@export var objetivo_ruta: NodePath
var objetivo: Node3D
var azimut := 0.0


# Configura la camara y la posiciona detras del objetivo
func _ready() -> void:
	fov = 60.0
	near = 0.1
	far = 400.0
	if objetivo == null and not objetivo_ruta.is_empty():
		objetivo = get_node_or_null(objetivo_ruta) as Node3D
	if objetivo != null and objetivo.is_inside_tree():
		global_position = _posicion_deseada()
		look_at(objetivo.global_position + Vector3.UP, Vector3.UP)


# Calcula la posicion deseada de la camara respecto al personaje
func _posicion_deseada() -> Vector3:
	var atras := Vector3(sin(azimut), 0.0, cos(azimut)) * DISTANCIA
	return objetivo.global_position + atras + Vector3(0.0, ALTURA, 0.0)


# Actualiza la rotacion y el seguimiento suave de la camara
func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or objetivo == null:
		return
	azimut += (Input.get_action_strength("girar_izquierda") - Input.get_action_strength("girar_derecha")) * VELOCIDAD_GIRO * delta
	var factor := 1.0 - exp(-SUAVIDAD * delta)
	global_position = global_position.lerp(_posicion_deseada(), factor)
	look_at(objetivo.global_position + Vector3.UP, Vector3.UP)
