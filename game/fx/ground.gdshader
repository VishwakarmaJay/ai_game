shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "res://fx/common.gdshaderinc"
// Marks on the ground: a round spot, or a lane when half_length is above 0. Sizes in metres.
uniform float radius = 1.0;
uniform float half_length = 0.0;
uniform bool warning = false;
varying vec2 place;
varying vec2 world;

void vertex() {
	place = VERTEX.xz;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float d = length(vec2(place.x, max(abs(place.y) - half_length, 0.0))) / radius;
	float rough = texture(clouds, world * 0.22).r - 0.5;
	float n = grain(world * 0.28, TIME * 0.25);
	vec3 colour;
	float alpha;
	if (warning) {
		// A ring, and a second one closing in: when they meet, it hits.
		float ring = smoothstep(0.045, 0.0, abs(d - 0.95));
		float closing = smoothstep(0.05, 0.0, abs(d - mix(0.05, 0.95, progress))) * 0.8;
		float heat = clamp(max(ring, closing) + 0.22 * n * step(d, 0.95), 0.0, 1.0);
		colour = heat_colour(0.35 + heat * 0.65) * 1.6;
		alpha = heat;
	} else {
		float mask = 1.0 - smoothstep(0.72, 0.98, d + rough * 0.5);
		if (style == 0) {
			float crack = smoothstep(0.16, 0.0, abs(texture(clouds, world * 0.45).r - 0.5)) * (0.6 + 0.4 * sin(TIME * 5.0 + rough * 20.0));
			colour = mix(vec3(0.012, 0.008, 0.006), heat_colour(0.35 + 0.65 * n) * 2.2, crack);
			alpha = mask * mix(0.82, 1.0, crack);
		} else if (style == 1) {
			float crack = smoothstep(0.72, 0.95, texture(cells, world * 0.35).r);
			colour = mix(mid * 0.42, hot * 0.95, clamp(crack + n * 0.25, 0.0, 1.0));
			alpha = mask * mix(0.5, 0.92, crack);
		} else {
			float arcs = smoothstep(0.35, 1.0, n);
			colour = mix(edge * 0.35, mix(mid, hot, arcs) * 1.9, arcs);
			alpha = mask * mix(0.3, 1.0, arcs);
		}
	}
	ALBEDO = colour;
	ALPHA = alpha * fade;
}
