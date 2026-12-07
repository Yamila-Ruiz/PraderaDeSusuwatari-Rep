extends Control

var puntos := 0
var total := 12
var tiempo := 90.0
var estado := "jugando"
var choques := 0
var impulso_listo := true

const COLOR_PANEL := Color(1.0, 1.0, 1.0, 0.78)
var color_estrellas := Color.from_hsv(0.93, 0.45, 0.85)
var color_tiempo := Color.from_hsv(0.58, 0.45, 0.8)
var color_alerta := Color.from_hsv(0.0, 0.6, 0.9)
var color_titulo := Color.from_hsv(0.12, 0.35, 0.98)


# Configura el contenedor del HUD en pantalla completa
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


# Actualiza los valores de puntaje, tiempo y estado del juego
func actualizar(nuevos_puntos: int, nuevo_tiempo: float, nuevo_estado: String) -> void:
	puntos = nuevos_puntos
	tiempo = nuevo_tiempo
	estado = nuevo_estado
	queue_redraw()


# Genera los vertices 2D de una estrella de 5 puntas
func _estrella(centro: Vector2, radio: float) -> PackedVector2Array:
	var puntos_estrella := PackedVector2Array()
	for i in range(10):
		var angulo := -PI / 2.0 + i * PI / 5.0
		var r := radio if i % 2 == 0 else radio * 0.45
		puntos_estrella.append(centro + Vector2(cos(angulo), sin(angulo)) * r)
	return puntos_estrella


# Dibuja la interfaz superior, controles y pantallas de victoria o derrota
func _draw() -> void:
	var fuente := ThemeDB.fallback_font
	var ancho := size.x

	draw_rect(Rect2(16, 14, ancho - 32, 52), COLOR_PANEL)

	draw_colored_polygon(_estrella(Vector2(44, 40), 15.0), color_estrellas)
	draw_string(fuente, Vector2(68, 50), "Estrellas %d/%d" % [puntos, total], HORIZONTAL_ALIGNMENT_LEFT, -1, 26, color_estrellas)

	var color := color_alerta if tiempo <= 10.0 else color_tiempo
	draw_string(fuente, Vector2(ancho - 300, 50), "Tiempo %d s" % ceili(tiempo), HORIZONTAL_ALIGNMENT_RIGHT, 270, 26, color)

	var info := "Choques %d   ·   Impulso %s" % [choques, "listo" if impulso_listo else "..."]
	draw_string(fuente, Vector2(0, 48), info, HORIZONTAL_ALIGNMENT_CENTER, ancho, 18, Color.from_hsv(0.6, 0.25, 0.45))

	if estado != "jugando":
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.12, 0.2, 0.55))
		var titulo := "¡Pradera dulce!" if estado == "ganaste" else "Se puso el sol..."
		var subtitulo := "Juntaste todas las estrellas" if estado == "ganaste" else "Se acabó el tiempo"
		draw_string(fuente, Vector2(0, size.y / 2.0 - 10), titulo, HORIZONTAL_ALIGNMENT_CENTER, ancho, 56, color_titulo)
		draw_string(fuente, Vector2(0, size.y / 2.0 + 40), subtitulo, HORIZONTAL_ALIGNMENT_CENTER, ancho, 26, Color.WHITE)
		draw_string(fuente, Vector2(0, size.y / 2.0 + 80), "Pulsa R para jugar otra vez", HORIZONTAL_ALIGNMENT_CENTER, ancho, 20, Color(1, 1, 1, 0.8))
	else:
		draw_string(fuente, Vector2(24, size.y - 20), "WASD o flechas: moverse · Doble toque: impulso · Espacio: saltar · Q/E: girar la cámara", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.85))
