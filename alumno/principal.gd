extends Node3D

const TIEMPO_LIMITE := 90.0
const PENALIZACION := 5.0
const INVULNERABLE := 1.2
const RADIO_PERSONAJE := 0.45

var puntos := 0
var tiempo := TIEMPO_LIMITE
var estado := "jugando"
var choques := 0
var _invulnerable := 0.0

@onready var _personaje = $Personaje
@onready var _camara = $Camara
@onready var _estrellas = $Estrellas
@onready var _hud = $HUD/Marcador
@onready var _libelula = $Libelula
@onready var _piedras = $Piedras


# Inicializa controles, conexiones y el marcador del juego
func _ready() -> void:
	_crear_controles()
	_personaje.camara = _camara
	_estrellas.estrella_recogida.connect(_al_recoger)
	_hud.total = _estrellas.total()
	_actualizar_hud()


# Registra las acciones de teclado del jugador
func _crear_controles() -> void:
	_accion("adelante", [KEY_W, KEY_UP])
	_accion("atras", [KEY_S, KEY_DOWN])
	_accion("izquierda", [KEY_A, KEY_LEFT])
	_accion("derecha", [KEY_D, KEY_RIGHT])
	_accion("saltar", [KEY_SPACE])
	_accion("girar_izquierda", [KEY_Q])
	_accion("girar_derecha", [KEY_E])
	_accion("reiniciar", [KEY_R])


# Asigna una lista de teclas a una accion en InputMap
func _accion(nombre: String, teclas: Array) -> void:
	if InputMap.has_action(nombre):
		return
	InputMap.add_action(nombre)
	for tecla in teclas:
		var evento := InputEventKey.new()
		evento.physical_keycode = tecla
		InputMap.action_add_event(nombre, evento)


# Suma puntos al recoger una estrella y verifica si se gano
func _al_recoger() -> void:
	if estado != "jugando":
		return
	puntos += 1
	if puntos >= _estrellas.total():
		_terminar("ganaste")
	_actualizar_hud()


# Actualiza la informacion mostrada en el HUD
func _actualizar_hud() -> void:
	_hud.choques = choques
	_hud.impulso_listo = _personaje.impulso_listo()
	_hud.actualizar(puntos, tiempo, estado)


# Detecta colisiones entre el personaje y los obstaculos
func _revisar_choques(delta: float) -> void:
	_invulnerable = maxf(_invulnerable - delta, 0.0)
	if _invulnerable > 0.0:
		return
	var centro: Vector3 = _personaje.centro()
	var obstaculos := [[_libelula.posicion_actual(), _libelula.radio_choque]]
	for p in _piedras.posiciones():
		obstaculos.append([p, _piedras.radio])
	for o in obstaculos:
		var posicion: Vector3 = o[0]
		var radio: float = o[1]
		if centro.distance_to(posicion) < RADIO_PERSONAJE + radio:
			choques += 1
			tiempo = maxf(tiempo - PENALIZACION, 0.0)
			_invulnerable = INVULNERABLE
			_personaje.empujar(centro - posicion)
			return


# Cambia el estado de la partida y desactiva al personaje
func _terminar(nuevo_estado: String) -> void:
	estado = nuevo_estado
	_personaje.activo = false


# Actualiza el temporizador, choques y reinicio de escena
func _process(delta: float) -> void:
	if estado == "jugando":
		tiempo = maxf(tiempo - delta, 0.0)
		_revisar_choques(delta)
		if tiempo <= 0.0:
			_terminar("perdiste")
		_actualizar_hud()
	elif Input.is_action_just_pressed("reiniciar"):
		get_tree().reload_current_scene()
