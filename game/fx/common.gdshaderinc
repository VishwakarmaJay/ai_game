// Shared by the skill effects. style: 0 fire, 1 frost, 2 storm, 3 plain.
uniform vec3 hot = vec3(1.0);
uniform vec3 mid = vec3(0.7);
uniform vec3 edge = vec3(0.2);
uniform int style = 3;
uniform float progress = 0.0;
uniform float fade = 1.0;
uniform sampler2D clouds : filter_linear_mipmap, repeat_enable;
uniform sampler2D cells : filter_linear_mipmap, repeat_enable;

vec3 heat_colour(float heat) {
	return mix(edge, mix(mid, hot, smoothstep(0.7, 1.05, heat)), smoothstep(0.0, 0.6, heat));
}

// The inner texture of each essence, 0 to 1.
float grain(vec2 uv, float time) {
	float a = texture(clouds, uv + vec2(0.0, time * 0.35)).r;
	float b = texture(clouds, uv * 2.3 - vec2(time * 0.2, 0.0)).r;
	if (style == 1) {
		return clamp(texture(cells, uv * 1.4).r * 0.75 + a * 0.4, 0.0, 1.0);
	}
	if (style == 2) {
		float line = 1.0 - abs(texture(clouds, uv * 1.6 + floor(time * 18.0) * 0.37).r - 0.5) * 9.0;
		return clamp(max(line, a * 0.35), 0.0, 1.0);
	}
	return clamp((a * 0.6 + b * 0.4 - 0.5) * 2.2 + 0.5, 0.0, 1.0);
}
