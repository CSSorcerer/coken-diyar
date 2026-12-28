shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// Izgaradan püsküren buhar (TRP_016): sık dipten başlar, yukarıda yırtılıp dağılır; dibi alttaki korla ısınır.
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying vec3 yer;
varying float boy;

void vertex() {
	boy = clamp(VERTEX.y / 2.3, 0.0, 1.0);
	float s = sin(TIME * 9.0 + VERTEX.y * 5.0 + VERTEX.x * 3.0) * 0.07 * boy;
	VERTEX.xz *= 1.0 + 0.9 * boy;
	VERTEX.x += s;
	VERTEX.z += s * 0.6;
	yer = VERTEX;
}

void fragment() {
	vec2 u = vec2(atan(yer.z, yer.x) * 0.32 + yer.x * 0.25, yer.y * 0.30 - TIME * 1.7);
	float n = texture(gurultu, u * 0.55).r * 0.6 + texture(gurultu, u * 1.7 + 0.3).r * 0.4;
	float kenar = pow(abs(dot(normalize(NORMAL), VIEW)), 1.1);
	float yirtik = smoothstep(0.28 + 0.34 * boy, 0.62 + 0.24 * boy, n + 0.12);
	ALBEDO = mix(vec3(1.0, 0.66, 0.38), vec3(0.80, 0.76, 0.76), smoothstep(0.0, 0.35, boy)) * (0.6 + 0.5 * n);
	ALPHA = kenar * yirtik * smoothstep(0.0, 0.05, boy) * smoothstep(1.0, 0.7, boy) * 0.85;
}
