shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "res://fx/common.gdshaderinc"
// A blade trail. UV.x runs along the cut, UV.y from the hand to the tip.
void fragment() {
	float behind = progress * 1.7 - UV.x;
	float trail = smoothstep(0.0, 0.04, behind) * (1.0 - smoothstep(0.1, 0.75, behind));
	float blade = smoothstep(0.05, 0.9, UV.y) * (1.0 - smoothstep(0.93, 1.0, UV.y));
	float n = grain(vec2(UV.x * 1.2 - progress * 0.5, UV.y * 0.35), TIME);
	float tip = smoothstep(0.78, 0.94, UV.y) * (1.0 - smoothstep(0.95, 1.0, UV.y));
	float heat = clamp(trail * (blade * (0.25 + n * 0.8) + tip * 0.7), 0.0, 1.0);
	ALBEDO = heat_colour(heat) * heat * 1.7;
	ALPHA = heat * fade;
}
