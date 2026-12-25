shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "res://fx/common.gdshaderinc"
// An exploding ball: lumpy, soft at the rim so it never looks like glass, burning away in patches.
void vertex() {
	float lump = textureLod(clouds, UV * vec2(2.0, 1.0) + vec2(0.0, progress * 0.25), 0.0).r - 0.5;
	VERTEX *= 1.0 + lump * 0.7;
}

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float n = grain(UV * vec2(3.0, 1.5) + vec2(0.0, progress * 0.2), TIME * 0.6);
	float left = smoothstep(progress - 0.2, progress + 0.2, n + 0.1);
	float heat = clamp((0.12 + 0.95 * n * n) * left * smoothstep(0.0, 0.65, facing) * (1.1 - progress * 0.5), 0.0, 1.0);
	ALBEDO = heat_colour(heat) * heat * 1.9 * fade;
	ALPHA = heat * fade;
}
