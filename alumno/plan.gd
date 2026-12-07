extends Node

const PLAN := {
	"titulo": "Pradera de Konpeitō",
	"modalidad": "solo",
	"estrellas": 12,
	"obstaculos": 2,
	"personaje": "Bolita negra con picos y ojos color crema",
	"impulso": "doble toque de una tecla de dirección",
	"tiempo": 90.0,
	"arbustos_fractales": 7,
	"niveles_fractal": 3,
}

const PIEZAS := {
	"terreno": "ArrayMesh propio (terreno.gd), como las mallas de la Misión 13",
	"personaje": "Esferas de mallas.gd (Misión 13) con a_arraymesh",
	"arbustos": "Regla recursiva (Misión 10) con matrices 4×4 de matrices3d.gd (Misión 11)",
	"camara": "Cámara en perspectiva que sigue al personaje (Misión 12)",
	"obstaculo_1": "Libélula por una Bézier de bezier.gd (Misión 8), ida y vuelta por distancia",
	"obstaculo_2": "Tres piedras que ruedan por una B-spline cerrada de bspline.gd (Misión 9)",
	"hud": "Primitivas 2D y colores en HSV (Misiones 1 y 2)",
}
