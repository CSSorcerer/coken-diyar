shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
// Yerdeki lekeler tek çizimde: 0 düşen parçanın gölgesi, 1 yanık, 2 toz halkası, 3 devrilme şeridi.
// INSTANCE_CUSTOM: tür, ilerleme (0-1), tohum, güç.
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying flat vec4 d;
varying flat vec3 ton;
const vec3 TEHLIKE = vec3(1.0, 0.2, 0.028); // Doğrusal uzayda FF7A2E.
void vertex() {
	d = INSTANCE_CUSTOM;
	ton = COLOR.rgb;
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float n = texture(gurultu, UV * 0.33 + d.z).r - 0.5;
	float t = d.y;
	float blink = t > 0.72 ? 0.65 + 0.35 * step(0.5, fract(t * 16.0)) : 1.0;
	vec3 light = vec3(0.0);
	float dark = 0.0;
	if (d.x < 0.5) {
		float grow = mix(0.22, 0.86, t * t);
		dark = smoothstep(grow + 0.12, grow - 0.3, r + n * 0.35) * mix(0.35, 0.88, t);
		float rim = smoothstep(0.075, 0.0, abs(r - 0.9)) * (0.45 + 0.55 * t);
		light = TEHLIKE * blink * (rim * 1.15 + 0.16 * t * step(r, 0.9));
		dark = max(dark, rim * 0.5);
	} else if (d.x < 1.5) {
		dark = smoothstep(0.95, 0.3, r + n * 0.9) * 0.86;
		light = vec3(1.0, 0.22, 0.03) * smoothstep(0.5, 0.1, r + n * 1.2) * smoothstep(0.02, 0.2, abs(n)) * pow(1.0 - t, 4.0) * 0.55;
	} else if (d.x < 2.5) {
		float edge = sqrt(t) * 0.86;
		dark = smoothstep(0.26, 0.0, abs(r - edge)) * (1.0 - t) * (0.6 + n);
		light = ton * dark;
	} else {
		vec2 q = abs(p);
		float inside = step(q.x, 0.86) * step(q.y, 0.96);
		float rim = inside * max(smoothstep(0.7, 0.86, q.x), smoothstep(0.9, 0.96, q.y));
		float reach = 1.0 - UV.y;
		dark = inside * smoothstep(t * 1.15, t * 1.15 - 0.35, reach + n * 0.3) * 0.6;
		light = TEHLIKE * blink * (rim * (0.35 + 0.65 * t) + inside * 0.13);
	}
	ALBEDO = light * d.w;
	ALPHA = clamp(dark, 0.0, 1.0) * d.w;
}
