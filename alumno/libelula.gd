@tool
extends Node3D

const Bezier := preload("res://alumno/bezier.gd")
const Terreno := preload("res://alumno/terreno.gd")
const Mallas := preload("res://alumno/mallas.gd")

const PUNTOS_BOCETO := [Vector2(330, 580), Vector2(470, 500), Vector2(740, 760), Vector2(880, 630)]
const MUESTRAS := 100

@export var velocidad := 4.0
@export var altura_vuelo := 1.4
@export var radio_choque := 0.6

var _ruta := PackedVector2Array()
var _largo := 0.0
var _tiempo := 0.0
var _alas: Array[MeshInstance3D] = []


# Inicializa la ruta Bezier y construye la libelula
func _ready() -> void:
	var puntos := []
	for p in PUNTOS_BOCETO:
		puntos.append(Terreno.desde_boceto(p))
	_ruta = Bezier.muestrear(puntos, MUESTRAS)
	_largo = Bezier.largo(_ruta)
	_crear_cuerpo()
	_colocar()


# Calcula la distancia recorrida de ida y vuelta sobre la ruta
func distancia_en_ruta(tiempo: float) -> float:
	if _largo <= 0.0:
		return 0.0
	var vuelta := fposmod(velocidad * tiempo, 2.0 * _largo)
	return vuelta if vuelta <= _largo else 2.0 * _largo - vuelta


# Devuelve la posicion global actual de la libelula
func posicion_actual() -> Vector3:
	return global_position


# Construye el cuerpo, cabeza y alas de la libelula
func _crear_cuerpo() -> void:
	var material_cuerpo := StandardMaterial3D.new()
	material_cuerpo.albedo_color = Color.from_hsv(0.72, 0.45, 0.65)
	var material_ala := StandardMaterial3D.new()
	material_ala.albedo_color = Color(0.85, 0.82, 1.0, 0.55)
	material_ala.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material_ala.cull_mode = BaseMaterial3D.CULL_DISABLED

	var cuerpo := MeshInstance3D.new()
	cuerpo.mesh = Mallas.a_arraymesh(Mallas.esfera(0.12, 8, 12))
	cuerpo.material_override = material_cuerpo
	cuerpo.scale = Vector3(1.0, 1.0, 5.0)
	add_child(cuerpo)
	var cabeza := MeshInstance3D.new()
	cabeza.mesh = Mallas.a_arraymesh(Mallas.esfera(0.16, 8, 12))
	cabeza.material_override = material_cuerpo
	cabeza.position = Vector3(0.0, 0.03, -0.62)
	add_child(cabeza)

	var ala_malla := Mallas.a_arraymesh(Mallas.malla_caja(Vector3(0.9, 0.02, 0.22)))
	for z in [-0.2, 0.12]:
		for lado in [-1.0, 1.0]:
			var ala := MeshInstance3D.new()
			ala.mesh = ala_malla
			ala.material_override = material_ala
			ala.position = Vector3(0.5 * lado, 0.08, z)
			ala.set_meta("lado", lado)
			add_child(ala)
			_alas.append(ala)


# Actualiza la posicion, orientacion y aleteo de la libelula
func _colocar() -> void:
	if _ruta.size() < 2:
		return
	var d := distancia_en_ruta(_tiempo)
	var p := Bezier.punto_a_distancia(_ruta, d)
	var adelante := Bezier.punto_a_distancia(_ruta, minf(d + 0.5, _largo)) - Bezier.punto_a_distancia(_ruta, maxf(d - 0.5, 0.0))
	if fposmod(velocidad * _tiempo, 2.0 * _largo) > _largo:
		adelante = -adelante
	position = Vector3(p.x, altura_vuelo + sin(_tiempo * 3.0) * 0.15, p.y)
	if adelante.length() > 0.001:
		rotation.y = atan2(-adelante.x, -adelante.y)
	for ala in _alas:
		var lado: float = ala.get_meta("lado")
		ala.rotation.z = sin(_tiempo * 30.0) * 0.5 * lado


# Avanza el tiempo y actualiza el vuelo en cada cuadro
func _process(delta: float) -> void:
	_tiempo += delta
	_colocar()
