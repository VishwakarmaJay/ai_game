shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// Dark night water: two layers of ripples, clear at the edge, foam where it meets the shore.
uniform sampler2D ripples : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D patches : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform vec3 deep : source_color = vec3(0.012, 0.03, 0.045);
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(world.z * 0.35 + TIME * 0.8) * 0.05 + sin(world.x * 0.2 + world.z * 0.1 + TIME * 0.5) * 0.04;
}

void fragment() {
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_texture, SCREEN_UV).r, 1.0);
	float depth = max(0.0, VERTEX.z - behind.z / behind.w);
	vec2 a = world.xz * 0.09 + vec2(0.012, 0.03) * TIME;
	vec2 b = world.zx * 0.21 + vec2(-0.03, 0.017) * TIME;
	NORMAL_MAP = mix(texture(ripples, a).rgb, texture(ripples, b).rgb, 0.45);
	NORMAL_MAP_DEPTH = 0.7;
	float lace = texture(patches, world.xz * 0.35 + vec2(0.0, 0.02) * TIME).r;
	float wave = 0.35 + 0.3 * sin(TIME * 0.7 + world.x * 0.25);
	float foam = (1.0 - smoothstep(0.0, wave + 0.25, depth)) * smoothstep(0.42, 0.62, lace);
	ALBEDO = mix(deep, vec3(0.62, 0.68, 0.72), foam);
	ROUGHNESS = mix(0.09, 0.9, foam);
	SPECULAR = 0.5;
	ALPHA = max(foam, smoothstep(0.0, 1.6, depth) * 0.72 + 0.22);
}
