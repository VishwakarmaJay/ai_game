shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled;
// One flame on a card that turns to the camera around its upright axis.
uniform sampler2D patches : filter_linear_mipmap, repeat_enable;

void vertex() {
	vec3 to_camera = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
	vec3 side = normalize(vec3(to_camera.z, 0.0, -to_camera.x));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(side, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(normalize(cross(side, vec3(0.0, 1.0, 0.0))), 0.0), MODEL_MATRIX[3]);
}

void fragment() {
	float up = 1.0 - UV.y;
	float n = texture(patches, vec2(UV.x * 0.55, UV.y * 0.4 + TIME * 0.62)).r * 0.65 + texture(patches, vec2(UV.x * 1.3 + 0.4, UV.y * 0.9 + TIME * 1.1)).r * 0.35;
	float x = (UV.x - 0.5) * 2.0 + (n - 0.5) * 0.9 * up;
	float width = mix(0.62, 0.05, pow(up, 0.8)) * smoothstep(-0.05, 0.14, up);
	float body = 1.0 - smoothstep(width * 0.25, width + 0.04, abs(x));
	float heat = clamp(body * (0.45 + n * 1.1) - up * 0.55, 0.0, 1.0);
	ALBEDO = mix(vec3(1.0, 0.13, 0.01), vec3(1.0, 0.62, 0.18), smoothstep(0.1, 0.6, heat)) * heat * 3.2;
	ALPHA = smoothstep(0.0, 0.25, heat);
}
