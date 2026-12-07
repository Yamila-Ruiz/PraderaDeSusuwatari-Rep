# Decoración del fondo: montañas con nieve y nubes (sin colisión).
# Es @tool: se ven en el editor.
@tool
extends Node3D

const MONTANAS := [
	# posición de la base, radio, altura
	[Vector3(-45.0, 0.0, -70.0), 20.0, 26.0],
	[Vector3(-12.0, 0.0, -80.0), 16.0, 20.0],
	[Vector3(25.0, 0.0, -75.0), 18.0, 24.0],
	[Vector3(55.0, 0.0, -68.0), 22.0, 28.0],
]
const NUBES := [
	Vector3(-20.0, 26.0, -65.0), Vector3(-14.0, 30.0, -66.0), Vector3(-7.0, 25.0, -64.0),
	Vector3(30.0, 32.0, -70.0), Vector3(37.0, 28.0, -69.0),
]

@export var color_roca := Color(0.36, 0.46, 0.42)
@export var color_nieve := Color(0.95, 0.96, 1.0)
@export var color_nube := Color(0.97, 0.97, 0.98)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.95
	return material


func _ready() -> void:
	var material_roca := _material(color_roca)
	var material_nieve := _material(color_nieve)
	var material_nube := _material(color_nube)

	for datos in MONTANAS:
		var radio: float = datos[1]
		var alto: float = datos[2]
		var base: Vector3 = datos[0]
		var cono := CylinderMesh.new()
		cono.top_radius = 0.0
		cono.bottom_radius = radio
		cono.height = alto
		var montana := MeshInstance3D.new()
		montana.mesh = cono
		montana.material_override = material_roca
		montana.position = base + Vector3(0.0, alto / 2.0 - 2.0, 0.0)
		add_child(montana)
		# La nieve: un cono más pequeño en la punta.
		var cima := CylinderMesh.new()
		cima.top_radius = 0.0
		cima.bottom_radius = radio * 0.3
		cima.height = alto * 0.3
		var nieve := MeshInstance3D.new()
		nieve.mesh = cima
		nieve.material_override = material_nieve
		nieve.position = montana.position + Vector3(0.0, alto * 0.35 + 0.05, 0.0)
		add_child(nieve)

	for centro in NUBES:
		var esfera := SphereMesh.new()
		esfera.radius = 6.0
		esfera.height = 9.0
		var nube := MeshInstance3D.new()
		nube.mesh = esfera
		nube.material_override = material_nube
		nube.position = centro
		nube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(nube)
