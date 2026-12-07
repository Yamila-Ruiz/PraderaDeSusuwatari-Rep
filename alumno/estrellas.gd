@tool
extends Node3D

signal estrella_recogida

const Terreno := preload("res://alumno/terreno.gd")
const Estrella := preload("res://alumno/estrella.gd")

const POSICIONES_BOCETO := [
	Vector2(510, 602), Vector2(730, 648), Vector2(340, 862),
	Vector2(260, 670), Vector2(970, 710), Vector2(1120, 810),
	Vector2(170, 810), Vector2(640, 890), Vector2(490, 1110),
	Vector2(1020, 1120), Vector2(920, 410), Vector2(270, 410),
]

@export var colores: Array[Color] = [
	Color.from_hsv(0.94, 0.35, 0.98),
	Color.from_hsv(0.42, 0.3, 0.92),
	Color.from_hsv(0.13, 0.45, 1.0),
	Color.from_hsv(0.73, 0.3, 0.96),
	Color.from_hsv(0.0, 0.0, 1.0),
	Color.from_hsv(0.06, 0.35, 1.0),
]


# Devuelve la cantidad total de estrellas
func total() -> int:
	return POSICIONES_BOCETO.size()


# Instancia y coloca las estrellas sobre el terreno
func _ready() -> void:
	for i in POSICIONES_BOCETO.size():
		var estrella := Estrella.new()
		estrella.name = "Estrella%d" % (i + 1)
		estrella.color = colores[i % colores.size()]
		estrella.position = Terreno.sobre_el_suelo(POSICIONES_BOCETO[i], 1.0)
		estrella.recogida.connect(func(): estrella_recogida.emit())
		add_child(estrella)
