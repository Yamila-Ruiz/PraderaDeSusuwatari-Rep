# La escena principal. Los nodos viven en principal.tscn (se ven y se editan en el
# editor); este script solo lleva las reglas del juego:
#   - registra las teclas,
#   - cuenta las estrellas recogidas y el tiempo,
#   - y cambia el estado: jugando → ganaste o perdiste.
extends Node3D

const TIEMPO_LIMITE := 90.0

var puntos := 0
var tiempo := TIEMPO_LIMITE
var estado := "jugando"

@onready var _personaje = $Personaje
@onready var _camara = $Camara
@onready var _estrellas = $Estrellas
@onready var _hud = $HUD/Marcador


func _ready() -> void:
	_crear_controles()
	_personaje.camara = _camara
	_estrellas.estrella_recogida.connect(_al_recoger)
	_hud.total = _estrellas.total()
	_hud.actualizar(puntos, tiempo, estado)


# Las acciones del teclado se registran aquí para que el proyecto no dependa
# de configurarlas a mano en el editor.
func _crear_controles() -> void:
	_accion("adelante", [KEY_W, KEY_UP])
	_accion("atras", [KEY_S, KEY_DOWN])
	_accion("izquierda", [KEY_A, KEY_LEFT])
	_accion("derecha", [KEY_D, KEY_RIGHT])
	_accion("saltar", [KEY_SPACE])
	_accion("girar_izquierda", [KEY_Q])
	_accion("girar_derecha", [KEY_E])
	_accion("reiniciar", [KEY_R])


func _accion(nombre: String, teclas: Array) -> void:
	if InputMap.has_action(nombre):
		return
	InputMap.add_action(nombre)
	for tecla in teclas:
		var evento := InputEventKey.new()
		evento.physical_keycode = tecla
		InputMap.action_add_event(nombre, evento)


func _al_recoger() -> void:
	if estado != "jugando":
		return
	puntos += 1
	if puntos >= _estrellas.total():
		_terminar("ganaste")
	_hud.actualizar(puntos, tiempo, estado)


func _terminar(nuevo_estado: String) -> void:
	estado = nuevo_estado
	_personaje.activo = false


func _process(delta: float) -> void:
	if estado == "jugando":
		tiempo = maxf(tiempo - delta, 0.0)
		if tiempo <= 0.0:
			_terminar("perdiste")
		_hud.actualizar(puntos, tiempo, estado)
	elif Input.is_action_just_pressed("reiniciar"):
		get_tree().reload_current_scene()
