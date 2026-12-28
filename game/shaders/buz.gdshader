shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;
// Kaygan buz lekesi (map/mechanics/ice.gd) ve kırılan karonun altındaki kara su (cracking.gd): karo başına iki üçgen.
// COLOR: r komşu biti (0-255), g erime (su kipinde açıklık), b tohum, a 1 - çökme ısısı (su kipinde sıçrama).
global uniform vec3 kahraman_yer;
global uniform vec4 bolge_derin : source_color;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform float su = 0.0;
uniform vec3 hava = vec3(1.0); // Bölgenin ışığı: buz kendi kendine parlamaz.
varying vec2 yer;
varying flat vec4 c;
void vertex() {
	c = COLOR;
	yer = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
float bit(int m, int n) { return float((m >> n) & 1); }
float cizgi(vec2 p, float en) {
	float n = texture(gurultu, p).r;
	return smoothstep(en, 0.0, abs(n - 0.5));
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; // y aşağı: +z
	float n = texture(gurultu, yer * 0.11).r - 0.5;
	float n2 = texture(gurultu, yer * 0.37 + 0.3).r - 0.5;
	vec2 bak = normalize(VIEW.xy + 1e-4);
	float fener = smoothstep(5.5, 0.4, distance(yer, kahraman_yer.xz));
	if (su > 0.5) {
		float r = max(abs(p.x), abs(p.y));
		float ac = smoothstep(c.g * 0.98, c.g * 0.98 - 0.22, r + n2 * 0.35) * step(0.02, c.g);
		float dalga = texture(gurultu, yer * 0.22 + vec2(TIME * 0.02, -TIME * 0.015)).r;
		vec3 kara = mix(vec3(0.003, 0.012, 0.028), vec3(0.01, 0.05, 0.10), smoothstep(0.45, 0.75, dalga));
		float halka = smoothstep(0.08, 0.0, abs(length(p) - (1.0 - c.a) * 1.4)) * c.a;
		float isik = smoothstep(0.035, 0.0, abs(dalga - 0.55)) * (0.05 + 0.30 * fener) + halka * 0.6;
		ALBEDO = (kara + vec3(0.75, 0.9, 1.0) * isik + vec3(0.8, 0.94, 1.0) * smoothstep(0.16, 0.0, abs(r + n2 * 0.35 - c.g * 0.86)) * 0.5) * ac;
		ALPHA = 0.96 * ac;
	} else {
		int m = int(c.r * 255.0 + 0.5);
		// Kıyı: komşusu olmayan yanda buz incelir; köşeler yuvarlanır.
		float k = 1.0;
		float kir = n * 0.55 + n2 * 0.35;
		k = min(k, mix(1.0 + p.y + kir * 0.8, 1.0, bit(m, 0)));
		k = min(k, mix(1.0 - p.x + kir * 0.8, 1.0, bit(m, 2)));
		k = min(k, mix(1.0 - p.y + kir * 0.8, 1.0, bit(m, 4)));
		k = min(k, mix(1.0 + p.x + kir * 0.8, 1.0, bit(m, 6)));
		k = min(k, mix(length(p - vec2(1.0, -1.0)) * 1.1 + kir * 0.6, 1.0, max(bit(m, 1), 1.0 - bit(m, 0) * bit(m, 2))));
		k = min(k, mix(length(p - vec2(1.0, 1.0)) * 1.1 + kir * 0.6, 1.0, max(bit(m, 3), 1.0 - bit(m, 2) * bit(m, 4))));
		k = min(k, mix(length(p - vec2(-1.0, 1.0)) * 1.1 + kir * 0.6, 1.0, max(bit(m, 5), 1.0 - bit(m, 4) * bit(m, 6))));
		k = min(k, mix(length(p - vec2(-1.0, -1.0)) * 1.1 + kir * 0.6, 1.0, max(bit(m, 7), 1.0 - bit(m, 6) * bit(m, 0))));
		float var_ = smoothstep(0.16, 0.40, k);
		float kiyi = var_ * smoothstep(0.75, 0.34, k);
		// Derinlik: bakışa göre kayan iki kat; altta ışık yüzer.
		vec2 alt = yer + bak * 0.5;
		float bulut = texture(gurultu, alt * 0.09 + 0.17).r;
		float yuzen = smoothstep(0.52, 0.80, texture(gurultu, alt * 0.13 + vec2(TIME * 0.012, TIME * 0.009)).r);
		float ince = cizgi(yer * 0.19 + 0.4, 0.016) + 0.6 * cizgi(yer * 0.33 + 0.1, 0.012);
		float derin = cizgi(alt * 0.12 + 0.7, 0.022) * 0.6;
		vec3 buz = mix(vec3(0.16, 0.34, 0.45), vec3(0.42, 0.66, 0.78), smoothstep(0.3, 0.7, bulut));
		buz += vec3(0.10, 0.42, 0.62) * yuzen * 0.55 + vec3(0.30, 0.55, 0.68) * derin;
		buz = mix(buz, vec3(0.72, 0.88, 0.97), clamp(ince * 0.55 + kiyi * 0.7, 0.0, 0.9));
		// Yüzey parıltısı: gökten ince bir yansıma, ulağın fenerinden sıcak bir leke.
		float cila = smoothstep(0.50, 0.66, texture(gurultu, yer * vec2(0.05, 0.16) + bak * 0.12).r);
		buz += vec3(0.55, 0.62, 0.66) * cila * 0.7;
		buz *= hava + vec3(0.42, 0.30, 0.18) * fener;
		vec2 f = yer - kahraman_yer.xz - vec2(0.0, 0.9);
		buz += vec3(1.0, 0.62, 0.28) * exp(-dot(f * vec2(1.5, 0.75), f * vec2(1.5, 0.75)) * 1.1) * (0.55 + 0.45 * n2);
		buz += vec3(0.9, 0.97, 1.0) * step(0.985, texture(gurultu, yer * 1.7).r + 0.28 * fener) * fener * 0.6;
		// Erimiş: su gibi koyu, kıpırdayan; donarken yeniden beyazlar.
		float dalga = texture(gurultu, yer * 0.3 + vec2(TIME * 0.05, -TIME * 0.04)).r;
		vec3 islak = vec3(0.015, 0.03, 0.05) + vec3(0.5, 0.6, 0.65) * smoothstep(0.6, 0.72, dalga) * (0.12 + 0.5 * fener);
		buz = mix(buz, islak, c.g);
		buz += vec3(1.0, 0.36, 0.06) * (1.0 - c.a) * 0.8;
		float a = var_ * mix(0.88, 0.42, c.g);
		ALBEDO = buz * a;
		ALPHA = a;
	}
}
