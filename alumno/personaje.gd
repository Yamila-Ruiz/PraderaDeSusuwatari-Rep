@tool
extends CharacterBody3D

const Mallas := preload("res://alumno/mallas.gd")

const VELOCIDAD := 6.0
const FUERZA_SALTO := 6.5
const GRAVEDAD := 16.0
const GIRO_VISUAL := 12.0
const ALTURA_LIMITE := -8.0

const VENTANA_DOBLE := 0.3
const DURACION_IMPULSO := 0.4
const MULTIPLICADOR_IMPULSO := 2.4
const ESPERA_IMPULSO := 1.0
const DURACION_EMPUJON := 0.45

const RADIO := 0.45
const COLOR_CUERPO := Color(0.08, 0.08, 0.1)
const COLOR_OJO := Color(0.98, 0.94, 0.82)
const COLOR_PUPILA := Color(0.15, 0.14, 0.16)
const TAMANO_OJO := 0.12
const SEPARACION_OJOS := 0.16
const CANTIDAD_PICOS := 36
const LARGO_PICO := 0.22
const GROSOR_PICO := 0.06

const ACCIONES_DIRECCION := ["adelante", "atras", "izquierda", "derecha"]

var camara: Camera3D
var activo := true
var punto_inicio := Vector3.ZERO

var _cuerpo: Node3D
var _animacion: AnimationPlayer
var _ultima_tecla := ""
var _tiempo_ultima := -10.0
var _impulso := 0.0
var _espera_impulso := 0.0
var _empujon := 0.0
var _velocidad_empujon := Vector3.ZERO


# Inicializa la colision, el modelo y las animaciones del personaje
func _ready() -> void:
	var colision := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.4
	capsula.height = 1.1
	colision.shape = capsula
	colision.position = Vector3(0.0, 0.55, 0.0)
	add_child(colision)
	_crear_cuerpo()
	_crear_animaciones()
	punto_inicio = position
	if not Engine.is_editor_hint():
		_animacion.play("reposo")


# Devuelve el centro global del personaje para calcular choques
func centro() -> Vector3:
	return global_position + Vector3(0.0, 0.5, 0.0)


# Indica si el impulso ya esta disponible
func impulso_listo() -> bool:
	return _espera_impulso <= 0.0


# Indica si el personaje esta ejecutando un impulso
func impulsando() -> bool:
	return _impulso > 0.0


# Crea un material basico con color y rugosidad
func _material(color: Color, rugosidad: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = rugosidad
	return material


# Crea el cuerpo del personaje con picos de pelusa y ojos
func _crear_cuerpo() -> void:
	_cuerpo = Node3D.new()
	_cuerpo.name = "Cuerpo"
	add_child(_cuerpo)
	var centro_cuerpo := Vector3(0.0, 0.5, 0.0)

	var material_cuerpo := _material(COLOR_CUERPO, 0.92)

	var bola := MeshInstance3D.new()
	bola.mesh = Mallas.a_arraymesh(Mallas.esfera(RADIO, 14, 22))
	bola.material_override = material_cuerpo
	bola.position = centro_cuerpo
	_cuerpo.add_child(bola)

	var pico_malla := Mallas.a_arraymesh(Mallas.esfera(1.0, 5, 6))
	var golden_angle := PI * (3.0 - sqrt(5.0))
	for i in range(CANTIDAD_PICOS):
		var y := 1.0 - (float(i) / float(CANTIDAD_PICOS - 1)) * 2.0
		var radio_en_y := sqrt(max(0.0, 1.0 - y * y))
		var theta := golden_angle * i
		var direccion := Vector3(
			cos(theta) * radio_en_y,
			y,
			sin(theta) * radio_en_y
		).normalized()

		if direccion.z < -0.72 and direccion.y > -0.15 and direccion.y < 0.55:
			continue

		var pico := MeshInstance3D.new()
		pico.mesh = pico_malla
		pico.material_override = material_cuerpo
		pico.position = centro_cuerpo + direccion * (RADIO * 0.9)

		var eje_arriba := Vector3.UP if abs(direccion.y) < 0.99 else Vector3.RIGHT
		pico.basis = Basis.looking_at(direccion, eje_arriba) * Basis(Vector3.RIGHT, -PI / 2.0)
		pico.scale = Vector3(GROSOR_PICO, LARGO_PICO * 0.5, GROSOR_PICO)
		_cuerpo.add_child(pico)

	var ojo_malla := Mallas.a_arraymesh(Mallas.esfera(TAMANO_OJO, 8, 12))
	var pupila_malla := Mallas.a_arraymesh(Mallas.esfera(TAMANO_OJO * 0.45, 6, 8))
	var material_ojo := _material(COLOR_OJO, 0.4)
	var material_pupila := _material(COLOR_PUPILA, 0.3)
	for lado in [-1.0, 1.0]:
		var ojo := MeshInstance3D.new()
		ojo.mesh = ojo_malla
		ojo.material_override = material_ojo
		ojo.position = centro_cuerpo + Vector3(SEPARACION_OJOS * lado, 0.1, -RADIO + 0.04)
		_cuerpo.add_child(ojo)
		var pupila := MeshInstance3D.new()
		pupila.mesh = pupila_malla
		pupila.material_override = material_pupila
		pupila.position = ojo.position + Vector3(0.0, 0.0, -TAMANO_OJO * 0.75)
		_cuerpo.add_child(pupila)


# Crea las animaciones de caminar, reposo, salto e impulso
func _crear_animaciones() -> void:
	_animacion = AnimationPlayer.new()
	_animacion.name = "Animacion"
	add_child(_animacion)
	var biblioteca := AnimationLibrary.new()

	var caminar := Animation.new()
	caminar.length = 0.4
	caminar.loop_mode = Animation.LOOP_LINEAR
	var pista := caminar.add_track(Animation.TYPE_VALUE)
	caminar.track_set_path(pista, NodePath("Cuerpo:scale"))
	caminar.track_insert_key(pista, 0.0, Vector3(1.0, 1.0, 1.0))
	caminar.track_insert_key(pista, 0.2, Vector3(1.12, 0.86, 1.12))
	caminar.track_insert_key(pista, 0.4, Vector3(1.0, 1.0, 1.0))
	biblioteca.add_animation("caminar", caminar)

	var reposo := Animation.new()
	reposo.length = 1.6
	reposo.loop_mode = Animation.LOOP_LINEAR
	var pista_r := reposo.add_track(Animation.TYPE_VALUE)
	reposo.track_set_path(pista_r, NodePath("Cuerpo:scale"))
	reposo.track_insert_key(pista_r, 0.0, Vector3(1.0, 1.0, 1.0))
	reposo.track_insert_key(pista_r, 0.8, Vector3(1.04, 0.97, 1.04))
	reposo.track_insert_key(pista_r, 1.6, Vector3(1.0, 1.0, 1.0))
	biblioteca.add_animation("reposo", reposo)

	var salto := Animation.new()
	salto.length = 0.3
	var pista_s := salto.add_track(Animation.TYPE_VALUE)
	salto.track_set_path(pista_s, NodePath("Cuerpo:scale"))
	salto.track_insert_key(pista_s, 0.0, Vector3(0.85, 1.2, 0.85))
	salto.track_insert_key(pista_s, 0.3, Vector3(1.0, 1.0, 1.0))
	biblioteca.add_animation("salto", salto)

	var impulso := Animation.new()
	impulso.length = DURACION_IMPULSO
	var pista_i := impulso.add_track(Animation.TYPE_VALUE)
	impulso.track_set_path(pista_i, NodePath("Cuerpo:scale"))
	impulso.track_insert_key(pista_i, 0.0, Vector3(0.85, 0.9, 1.35))
	impulso.track_insert_key(pista_i, DURACION_IMPULSO, Vector3(1.0, 1.0, 1.0))
	biblioteca.add_animation("impulso", impulso)

	_animacion.add_animation_library("", biblioteca)


# Detecta doble toque de direccion para activar el impulso
func _unhandled_input(evento: InputEvent) -> void:
	if Engine.is_editor_hint() or not activo:
		return
	for accion in ACCIONES_DIRECCION:
		if evento.is_action_pressed(accion, false):
			var ahora := Time.get_ticks_msec() / 1000.0
			if accion == _ultima_tecla and ahora - _tiempo_ultima <= VENTANA_DOBLE and impulso_listo():
				_impulso = DURACION_IMPULSO
				_espera_impulso = ESPERA_IMPULSO
				_animacion.play("impulso")
				_ultima_tecla = ""
			else:
				_ultima_tecla = accion
			_tiempo_ultima = ahora


# Aplica un empujon al personaje tras chocar con un obstaculo
func empujar(direccion: Vector3) -> void:
	direccion.y = 0.0
	_velocidad_empujon = direccion.normalized() * 9.0
	_empujon = DURACION_EMPUJON
	velocity.y = 4.0
	_impulso = 0.0


# Procesa gravedad, movimiento, salto, rotacion y limites del personaje
func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_impulso = maxf(_impulso - delta, 0.0)
	_espera_impulso = maxf(_espera_impulso - delta, 0.0)
	_empujon = maxf(_empujon - delta, 0.0)

	if not is_on_floor():
		velocity.y -= GRAVEDAD * delta

	var entrada := Vector2.ZERO
	if activo and _empujon <= 0.0:
		entrada.x = Input.get_action_strength("derecha") - Input.get_action_strength("izquierda")
		entrada.y = Input.get_action_strength("atras") - Input.get_action_strength("adelante")
	if entrada.length() > 1.0:
		entrada = entrada.normalized()

	var direccion := Vector3(entrada.x, 0.0, entrada.y)
	if camara != null:
		var adelante := -camara.global_transform.basis.z
		adelante.y = 0.0
		adelante = adelante.normalized()
		var derecha := Vector3(-adelante.z, 0.0, adelante.x)
		direccion = derecha * entrada.x - adelante * entrada.y

	var rapidez := VELOCIDAD * (MULTIPLICADOR_IMPULSO if impulsando() else 1.0)
	if _empujon > 0.0:
		var t := _empujon / DURACION_EMPUJON
		velocity.x = _velocidad_empujon.x * t
		velocity.z = _velocidad_empujon.z * t
	else:
		velocity.x = direccion.x * rapidez
		velocity.z = direccion.z * rapidez

	if activo and is_on_floor() and Input.is_action_just_pressed("saltar"):
		velocity.y = FUERZA_SALTO
		_animacion.play("salto")

	move_and_slide()

	if direccion.length() > 0.01:
		var objetivo := atan2(-direccion.x, -direccion.z)
		_cuerpo.rotation.y = lerp_angle(_cuerpo.rotation.y, objetivo, 1.0 - exp(-GIRO_VISUAL * delta))

	_elegir_animacion(direccion)

	if position.y < ALTURA_LIMITE:
		position = punto_inicio
		velocity = Vector3.ZERO


# Selecciona la animacion adecuada segun el estado de movimiento
func _elegir_animacion(direccion: Vector3) -> void:
	if not is_on_floor():
		return
	var actual := _animacion.current_animation
	if _animacion.is_playing() and (actual == "salto" or actual == "impulso"):
		return
	var deseada := "caminar" if direccion.length() > 0.01 else "reposo"
	if actual != deseada:
		_animacion.play(deseada)
