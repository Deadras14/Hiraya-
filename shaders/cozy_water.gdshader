shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.24, 0.72, 0.80, 0.82);
uniform vec4 deep_color : source_color = vec4(0.12, 0.45, 0.62, 0.90);
uniform float wave_speed = 0.6;
uniform float wave_scale = 0.35;

void fragment() {
	float t = TIME * wave_speed;
	vec2 uv_a = UV * 16.0 + vec2(t * 0.25, t * 0.15);
	vec2 uv_b = UV * 24.0 - vec2(t * 0.18, t * 0.22);
	float ripple = sin(uv_a.x + cos(uv_a.y)) * 0.5 + cos(uv_b.y + sin(uv_b.x)) * 0.5;
	float foam = smoothstep(0.65, 0.95, ripple);
	vec3 col = mix(deep_color.rgb, shallow_color.rgb, 0.55 + 0.25 * ripple);
	col = mix(col, vec3(0.92, 0.98, 1.0), foam * 0.45);
	ALBEDO = col;
	ALPHA = mix(deep_color.a, shallow_color.a, 0.5 + 0.5 * ripple);
	ROUGHNESS = 0.18;
	SPECULAR = 0.6;
}
