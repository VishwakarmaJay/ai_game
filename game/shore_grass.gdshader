shader_type spatial;
render_mode cull_disabled;
varying vec3 colour;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float push = sin(TIME * 1.7 + root.x * 0.6 + root.z * 0.4) + 0.4 * sin(TIME * 4.1 + root.x * 3.0);
	VERTEX.xz += vec2(0.07, 0.04) * push * VERTEX.y * VERTEX.y * 2.0;
	colour = COLOR.rgb;
}

void fragment() {
	ALBEDO = colour;
	ROUGHNESS = 0.85;
	BACKLIGHT = colour * 0.5;
}
