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

// Desplaza los vertices en Y para animar las ondas del agua
void vertex() {
	onda = sin(VERTEX.x * frecuencia + TIME * velocidad)
		* cos(VERTEX.z * frecuencia * 0.8 + TIME * velocidad * 0.7);
	VERTEX.y += onda * amplitud;
}

// Colorea el agua en bandas segun la altura de la onda
void fragment() {
	float t = onda * 0.5 + 0.5;
	float escalon = floor(t * bandas) / max(bandas - 1.0, 1.0);
	vec3 color = mix(color_profundo.rgb, color_claro.rgb, clamp(escalon, 0.0, 1.0));
	ALBEDO = color;
	ALPHA = transparencia;
	ROUGHNESS = 0.08;
	SPECULAR = 0.7;
	METALLIC = 0.0;
}
