# El plan: lo que decidí construir ANTES de construirlo, como en los Jefes de Mundo.
# Debe coincidir con el boceto (docs/boceto.png) y con lo que hace el juego.
extends Node

const PLAN := {
	"titulo": "Pradera de Konpeitō",
	"modalidad": "solo",
	"estrellas": 12,
	"obstaculos": 2,
	"tiempo": 90.0,
	"arbustos_fractales": 7,
	"niveles_fractal": 3,
}

# Qué pieza de cada misión usa cada parte del juego.
const PIEZAS := {
	"terreno": "ArrayMesh propio (terreno.gd), como las mallas de la Misión 13",
	"personaje": "Esfera de mallas.gd (Misión 13) con a_arraymesh",
	"arbustos": "Regla recursiva (Misión 10) con matrices 4×4 de matrices3d.gd (Misión 11)",
	"camara": "Cámara en perspectiva que sigue al personaje (Misión 12)",
	"obstaculo_1": "Libélula por una Bézier de bezier.gd (Misión 8), ida y vuelta por distancia",
	"obstaculo_2": "Remolino por una B-spline cerrada de bspline.gd (Misión 9)",
	"hud": "Primitivas 2D y colores en HSV (Misiones 1 y 2)",
}
