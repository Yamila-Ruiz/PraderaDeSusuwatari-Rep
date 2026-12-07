@tool
extends Node3D

const Bezier := preload("res://alumno/bezier.gd")
const Bspline := preload("res://alumno/bspline.gd")
const Terreno := preload("res://alumno/terreno.gd")
const Mallas := preload("res://alumno/mallas.gd")

const PUNTOS_BOCETO := [
	Vector2(180, 400), Vector2(450, 360), Vector2(800, 360), Vector2(1080, 400),
	Vector2(1080, 500), Vector2(800, 520), Vector2(450, 520), Vector2(180, 500),
]
const MUESTRAS_TRAMO := 16

@export var cantidad := 3
@export var velocidad := 5.0
@export var radio := 0.75
@export var color_piedra := Color(0.5, 0.47, 0.44)

var _ruta := PackedVector2Array()
var _largo := 0.0
var _tiempo := 0.0
var _piedras: Array[MeshInstance3D] = []
var _distancias: Array[float] = []


# Inicializa la trayectoria B-spline cerrada y crea las piedras
func _ready() -> void:
	var puntos := []
	for p in PUNTOS_BOCETO:
		puntos.append(Terreno.desde_boceto(p))
	_ruta = Bspline.bspline_cerrada(puntos, MUESTRAS_TRAMO)
	_largo = Bezier.largo(_ruta)
	_crear_piedras()
	_colocar(0.0)


# Crea las mallas irregulares de las piedras
func _crear_piedras() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color_piedra
	material.roughness = 0.95
	var malla := Mallas.esfera(radio, 8, 12)
	var vertices: PackedVector3Array = malla["vertices"]
	for i in vertices.size():
		var v := vertices[i]
		var abolladura := 1.0 + 0.12 * sin(v.x * 7.0) * cos(v.y * 5.0 + v.z * 3.0)
		vertices[i] = v * abolladura
	malla["vertices"] = vertices
	malla["normales"] = Mallas.normales_suaves(vertices, malla["indices"])
	var forma := Mallas.a_arraymesh(malla)

	for k in cantidad:
		var piedra := MeshInstance3D.new()
		piedra.name = "Piedra%d" % (k + 1)
		piedra.mesh = forma
		piedra.material_override = material
		add_child(piedra)
		_piedras.append(piedra)
		_distancias.append(-1.0)


# Devuelve las posiciones globales de todas las piedras
func posiciones() -> Array:
	var resultado := []
	for piedra in _piedras:
		resultado.append(piedra.global_position)
	return resultado


# Actualiza la posicion y rotacion de rodado de cada piedra
func _colocar(delta: float) -> void:
	if _ruta.size() < 2 or _largo <= 0.0:
		return
	for k in _piedras.size():
		var piedra := _piedras[k]
		var d := fposmod(velocidad * _tiempo + _largo * float(k) / _piedras.size(), _largo)
		var p := Bezier.punto_a_distancia(_ruta, d)
		var y := maxf(Terreno.altura(p.x, p.y), 0.0) + radio * 0.9
		var nueva := Vector3(p.x, y, p.y)
		var avance := nueva - piedra.position
		avance.y = 0.0
		if _distancias[k] >= 0.0 and avance.length() > 0.0001 and avance.length() < 2.0:
			var eje := Vector3.UP.cross(avance.normalized())
			piedra.basis = Basis(eje, avance.length() / radio) * piedra.basis
			piedra.basis = piedra.basis.orthonormalized()
		piedra.position = nueva
		_distancias[k] = d


# Avanza el tiempo y mueve las piedras en cada cuadro
func _process(delta: float) -> void:
	_tiempo += delta
	_colocar(delta)
