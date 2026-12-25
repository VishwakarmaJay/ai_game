shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Particle card with ragged edges. COLOR comes from the particle system.
uniform sampler2D clouds : filter_linear_mipmap, repeat_enable;
uniform float ragged = 1.0;

varying flat float seed;

void vertex() {
	seed = fract(float(INSTANCE_ID) * 0.618);
}

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float n = texture(clouds, UV * 0.35 + vec2(seed, seed * 7.0 + TIME * 0.15)).r;
	float a = clamp((1.0 - d) * mix(1.6, n * 3.4 - 0.7, ragged), 0.0, 1.0);
	ALBEDO = COLOR.rgb * (0.5 + a);
	ALPHA = a * COLOR.a;
}
