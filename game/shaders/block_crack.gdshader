shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never;

uniform float damage : hint_range(0.0, 1.0) = 0.0;
uniform vec3 crack_color : source_color = vec3(0.045, 0.035, 0.025);

varying vec2 v_uv;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	v_uv = UV;
}

void fragment() {
	vec2 uv = v_uv;
	float wobble = sin(uv.y * 9.0) * 0.06;
	float l1 = abs(uv.x - 0.5 + wobble);
	float l2 = abs(uv.x - 0.26 + sin(uv.y * 13.0) * 0.05);
	float l3 = abs(uv.y - 0.62 + sin(uv.x * 11.0) * 0.06);
	float line = min(min(l1, l2), l3);
	float crack = 1.0 - smoothstep(0.0, 0.012 + damage * 0.02, line);
	float blotch = step(1.0 - damage * 0.45, hash21(floor(uv * 14.0)));
	float mask = max(crack * smoothstep(0.05, 0.22, damage), blotch * damage * 0.45);
	ALBEDO = crack_color;
	ALPHA = clamp(mask, 0.0, 0.9);
}
