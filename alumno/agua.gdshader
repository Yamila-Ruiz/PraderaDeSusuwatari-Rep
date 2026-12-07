// Rol MUNDO · Shader del agua de las lagunas.
//
// vertex(): cada vértice del plano sube y baja con una onda que depende de su
//           posición (x, z) y del tiempo (TIME), así el agua se mueve sola.
// fragment(): el color mezcla un azul profundo y uno claro según la altura de
//           la onda, y lo reparte en BANDAS (escalones) para un look de pintura.
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque;

uniform vec4 color_profundo : source_color = vec4(0.22, 0.52, 0.78, 1.0);
uniform vec4 color_claro : source_color = vec4(0.62, 0.84, 0.95, 1.0);
uniform float transparencia : hint_range(0.0, 1.0) = 0.82;
uniform float velocidad = 1.1;
uniform float frecuencia = 0.55;
uniform float amplitud = 0.06;
uniform float bandas = 3.0;

varying float onda;

void vertex() {
	onda = sin(VERTEX.x * frecuencia + TIME * velocidad)
		* cos(VERTEX.z * frecuencia * 0.8 + TIME * velocidad * 0.7);
	VERTEX.y += onda * amplitud;
}

void fragment() {
	// onda va de -1 a 1; t va de 0 a 1.
	float t = onda * 0.5 + 0.5;
	// Bandas: redondea t hacia abajo en escalones de 1/bandas.
	float escalon = floor(t * bandas) / max(bandas - 1.0, 1.0);
	vec3 color = mix(color_profundo.rgb, color_claro.rgb, clamp(escalon, 0.0, 1.0));
	ALBEDO = color;
	ALPHA = transparencia;
	ROUGHNESS = 0.08;
	SPECULAR = 0.7;
	METALLIC = 0.0;
}
