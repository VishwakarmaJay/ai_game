shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "res://fx/common.gdshaderinc"
// A tube that is brightest where it faces the camera, so it looks like a volume.
uniform float core = 0.0;
varying vec3 axis;

void vertex() {
	axis = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}

void fragment() {
	// Measured across the tube only, or it would vanish when you look along it.
	vec3 across = normalize(VIEW - axis * dot(VIEW, axis));
	float facing = abs(dot(normalize(NORMAL), across));
	float n = grain(vec2(UV.x * 1.0, UV.y * 1.6 + TIME * 2.2), TIME);
	float body = mix(pow(facing, 2.2) * (0.1 + n * 0.8), pow(facing, 1.2) * (0.55 + n * 0.5), core);
	float ends = smoothstep(0.0, 0.04, UV.y) * smoothstep(0.0, 0.1, 1.0 - UV.y);
	float heat = clamp(body * ends, 0.0, 1.0);
	ALBEDO = heat_colour(heat) * heat * mix(1.5, 2.1, core);
	ALPHA = heat * fade;
}
