shader_type spatial;
// Shingle with patches of sand. Darker and shinier towards the waterline.
uniform sampler2D shingle_colour : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D shingle_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D shingle_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_colour : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D patches : filter_linear_mipmap, repeat_enable;
uniform float sea_level = -0.35;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float big = texture(patches, world.xz * 0.021).r;
	float small = texture(patches, world.zx * 0.13).r;
	vec3 stones = texture(shingle_colour, UV).rgb;
	// Sand fills the gaps between stones first, because the gaps are dark.
	float sand = smoothstep(0.42, 0.66, big * 0.75 + small * 0.25 + (0.35 - dot(stones, vec3(0.33))) * 0.35);
	float wet = 1.0 - smoothstep(sea_level + 0.1, sea_level + 0.42, world.y + (small - 0.5) * 0.15);
	vec3 arm = mix(texture(shingle_arm, UV).rgb, texture(sand_arm, UV).rgb, sand);
	vec3 colour = mix(stones, texture(sand_colour, UV).rgb * vec3(0.72, 0.74, 0.78), sand);
	ALBEDO = colour * mix(0.45, 0.75, small) * mix(1.0, 0.45, wet);
	NORMAL_MAP = vec3(mix(texture(shingle_normal, UV).rg, texture(sand_normal, UV).rg, sand), 1.0);
	AO = arm.r;
	ROUGHNESS = mix(arm.g, 0.22, wet * 0.85);
	METALLIC = 0.0;
}
