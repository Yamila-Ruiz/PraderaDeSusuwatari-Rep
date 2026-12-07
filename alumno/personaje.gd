# Rol PERSONAJE · El personaje que se juega.
#
# - Movimiento con el teclado, NORMALIZADO: el vector de entrada se normaliza,
#   así que ir en diagonal no es más rápido que ir derecho.
# - El movimiento es relativo a la cámara: "adelante" es hacia donde mira.
# - Salto con gravedad: la velocidad vertical cambia con GRAVEDAD × delta, así
#   no depende de los cuadros por segundo.
# - Animación por CUADROS CLAVE (AnimationPlayer): al caminar el cuerpo se
#   aplasta y se estira; quieto, "respira".
#
# Es @tool: el cuerpo también se ve en el editor.
# El aspecto es provisional (esferas hechas con mallas.gd de la Misión 13): se cambia en _crear_cuerpo()
# sin tocar el movimiento.
@tool
extends CharacterBody3D

const Mallas := preload("res://alumno/mallas.gd")

const VELOCIDAD := 6.0
const FUERZA_SALTO := 6.5
const GRAVEDAD := 16.0
const GIRO_VISUAL := 12.0
const ALTURA_LIMITE := -8.0

var camara: Camera3D
var activo := true
var punto_inicio := Vector3.ZERO

var _cuerpo: Node3D
var _animacion: AnimationPlayer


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
	# En el editor solo se dibuja; el movimiento y las animaciones corren en el juego.
	if not Engine.is_editor_hint():
		_animacion.play("reposo")


func _crear_cuerpo() -> void:
	_cuerpo = Node3D.new()
	_cuerpo.name = "Cuerpo"
	add_child(_cuerpo)

	# Las esferas son mallas propias: Mallas.esfera de la Misión 13.
	var cuerpo_malla := Mallas.a_arraymesh(Mallas.esfera(0.45, 12, 20))
	var material_cuerpo := StandardMaterial3D.new()
	material_cuerpo.albedo_color = Color(0.98, 0.95, 0.9)
	material_cuerpo.roughness = 0.8
	var bola := MeshInstance3D.new()
	bola.mesh = cuerpo_malla
	bola.material_override = material_cuerpo
	bola.position = Vector3(0.0, 0.5, 0.0)
	_cuerpo.add_child(bola)

	# Dos ojitos al frente (el frente del personaje es -Z).
	var ojo_malla := Mallas.a_arraymesh(Mallas.esfera(0.07, 6, 10))
	var material_ojo := StandardMaterial3D.new()
	material_ojo.albedo_color = Color(0.12, 0.12, 0.16)
	for lado in [-1.0, 1.0]:
		var ojo := MeshInstance3D.new()
		ojo.mesh = ojo_malla
		ojo.material_override = material_ojo
		ojo.position = Vector3(0.15 * lado, 0.62, -0.4)
		_cuerpo.add_child(ojo)


func _crear_animaciones() -> void:
	_animacion = AnimationPlayer.new()
	_animacion.name = "Animacion"
	add_child(_animacion)
	var biblioteca := AnimationLibrary.new()

	# Caminar: 3 cuadros clave en la escala del cuerpo, en bucle.
	var caminar := Animation.new()
	caminar.length = 0.4
	caminar.loop_mode = Animation.LOOP_LINEAR
	var pista := caminar.add_track(Animation.TYPE_VALUE)
	caminar.track_set_path(pista, NodePath("Cuerpo:scale"))
	caminar.track_insert_key(pista, 0.0, Vector3(1.0, 1.0, 1.0))
	caminar.track_insert_key(pista, 0.2, Vector3(1.12, 0.86, 1.12))
	caminar.track_insert_key(pista, 0.4, Vector3(1.0, 1.0, 1.0))
	biblioteca.add_animation("caminar", caminar)

	# Reposo: una respiración lenta.
	var reposo := Animation.new()
	reposo.length = 1.6
	reposo.loop_mode = Animation.LOOP_LINEAR
	var pista_r := reposo.add_track(Animation.TYPE_VALUE)
	reposo.track_set_path(pista_r, NodePath("Cuerpo:scale"))
	reposo.track_insert_key(pista_r, 0.0, Vector3(1.0, 1.0, 1.0))
	reposo.track_insert_key(pista_r, 0.8, Vector3(1.04, 0.97, 1.04))
	reposo.track_insert_key(pista_r, 1.6, Vector3(1.0, 1.0, 1.0))
	biblioteca.add_animation("reposo", reposo)

	# Salto: se estira hacia arriba.
	var salto := Animation.new()
	salto.length = 0.3
	var pista_s := salto.add_track(Animation.TYPE_VALUE)
	salto.track_set_path(pista_s, NodePath("Cuerpo:scale"))
	salto.track_insert_key(pista_s, 0.0, Vector3(0.85, 1.2, 0.85))
	salto.track_insert_key(pista_s, 0.3, Vector3(1.0, 1.0, 1.0))
	biblioteca.add_animation("salto", salto)

	_animacion.add_animation_library("", biblioteca)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	# 1) Gravedad: la velocidad vertical baja GRAVEDAD metros/s cada segundo.
	if not is_on_floor():
		velocity.y -= GRAVEDAD * delta

	# 2) Entrada del teclado, normalizada.
	var entrada := Vector2.ZERO
	if activo:
		entrada.x = Input.get_action_strength("derecha") - Input.get_action_strength("izquierda")
		entrada.y = Input.get_action_strength("atras") - Input.get_action_strength("adelante")
	if entrada.length() > 1.0:
		entrada = entrada.normalized()

	# 3) Pasar la entrada a una dirección en el mundo, relativa a la cámara
	#    (solo su giro horizontal: se ignora la parte vertical).
	var direccion := Vector3(entrada.x, 0.0, entrada.y)
	if camara != null:
		var adelante := -camara.global_transform.basis.z
		adelante.y = 0.0
		adelante = adelante.normalized()
		var derecha := Vector3(-adelante.z, 0.0, adelante.x)
		direccion = derecha * entrada.x - adelante * entrada.y

	velocity.x = direccion.x * VELOCIDAD
	velocity.z = direccion.z * VELOCIDAD

	# 4) Salto.
	if activo and is_on_floor() and Input.is_action_just_pressed("saltar"):
		velocity.y = FUERZA_SALTO
		_animacion.play("salto")

	move_and_slide()

	# 5) El cuerpo gira suavemente hacia donde camina (con delta).
	if direccion.length() > 0.01:
		var objetivo := atan2(-direccion.x, -direccion.z)
		_cuerpo.rotation.y = lerp_angle(_cuerpo.rotation.y, objetivo, 1.0 - exp(-GIRO_VISUAL * delta))

	_elegir_animacion(direccion)

	# Si cae fuera de la isla, vuelve al inicio.
	if position.y < ALTURA_LIMITE:
		position = punto_inicio
		velocity = Vector3.ZERO


func _elegir_animacion(direccion: Vector3) -> void:
	if not is_on_floor():
		return
	var deseada := "caminar" if direccion.length() > 0.01 else "reposo"
	if _animacion.current_animation != deseada and not (_animacion.current_animation == "salto" and _animacion.is_playing()):
		_animacion.play(deseada)
