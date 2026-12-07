# Rol MUNDO · Coloca los arbustos fractales en las posiciones del boceto.
# Es @tool: los arbustos también se ven en el editor.
@tool
extends Node3D

const Terreno := preload("res://alumno/terreno.gd")
const ArbustoFractal := preload("res://alumno/arbusto_fractal.gd")

const POSICIONES_BOCETO := [
	Vector2(150, 530), Vector2(1090, 530), Vector2(180, 1070), Vector2(600, 1010),
	Vector2(1100, 1070), Vector2(800, 440), Vector2(370, 440),
]

@export var tamano := 1.1
@export var colores_flor: Array[Color] = [
	Color.from_hsv(0.94, 0.35, 0.98),  # rosa
	Color.from_hsv(0.13, 0.45, 1.0),   # amarillo
	Color.from_hsv(0.73, 0.3, 0.96),   # lila
	Color.from_hsv(0.0, 0.0, 1.0),     # blanco
]


func _ready() -> void:
	for i in POSICIONES_BOCETO.size():
		var posicion := Terreno.sobre_el_suelo(POSICIONES_BOCETO[i], 0.0)
		var color := colores_flor[i % colores_flor.size()]
		add_child(ArbustoFractal.crear(posicion, tamano, color))
