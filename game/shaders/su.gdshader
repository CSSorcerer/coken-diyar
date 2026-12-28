shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;
// Batık Şehir'in saydam suyu (map/mechanics/hanging.gd, curtain.gd): asılı dalga, su perdesi ve yerdeki ayna. Boyası şehir atlasındandır.
// COLOR: r donma (perde) ya da koyulaşma (gölge), g dalgalanma gücü, b tohum, a 1 - çökme ısısı.
global uniform vec3 kahraman_yer;
global uniform vec4 bolge_kenar : source_color;
uniform sampler2D renk : source_color, filter_linear_mipmap;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform float tur = 0.0; // 0 perde, 1 asılı su, 2 yerde ayna / gölge
varying vec3 yer;
varying flat vec4 c;
void vertex() {
	c = COLOR;
	yer = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * (1.0 - 0.96 * c.r * step(tur, 0.5));
	float guc = 0.035 + 0.16 * c.g;
	if (tur < 0.5) {
		VERTEX.z += sin(yer.x * 2.3 + yer.z * 1.7 + t * 1.7 + yer.y) * guc * (0.4 + VERTEX.y * 0.35);
	} else if (tur < 1.5) {
		VERTEX += NORMAL * sin(VERTEX.x * 5.0 + t * 1.9 + c.b * 6.0) * cos(VERTEX.z * 4.0 - t * 1.4) * guc;
	}
}
void fragment() {
	vec3 boya = texture(renk, UV).rgb * 1.15;
	float n = texture(gurultu, yer.xz * 0.13 + vec2(0.0, yer.y * 0.11) + vec2(TIME * 0.018, -TIME * 0.014)).r;
	float ag = smoothstep(0.055, 0.0, abs(n - 0.52)); // Suyun içinde gezinen ışık
	float bakis = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fener = smoothstep(6.0, 0.6, distance(yer.xz, kahraman_yer.xz));
	float kopuk = smoothstep(0.42, 0.85, min(boya.r, min(boya.g, boya.b)));
	if (tur > 1.5) {
		// c.g: 0 yalnız gölge, 1 yerde duran su
		vec3 ayna = vec3(0.012, 0.10, 0.13) + vec3(0.25, 0.85, 0.80) * ag * (0.35 + 0.5 * fener) + bolge_kenar.rgb * pow(bakis, 3.0) * 0.4 + vec3(1.0, 0.65, 0.3) * fener * smoothstep(0.62, 0.7, n) * 0.6;
		ALBEDO = mix(vec3(0.0, 0.015, 0.03) + vec3(0.10, 0.45, 0.42) * ag * 0.7, ayna + boya * kopuk, c.g);
		ALPHA = mix(0.30 + 0.45 * c.r, 0.74 + 0.2 * kopuk, c.g);
	} else {
		vec3 su = boya * (0.72 + 0.35 * fener) + vec3(0.30, 0.95, 0.88) * ag * 0.42 + bolge_kenar.rgb * pow(bakis, 2.2) * 0.45;
		float a = mix(0.50, 0.94, max(kopuk, pow(bakis, 1.6))) + 0.12 * ag;
		if (tur < 0.5) {
			float buz = c.r;
			float cat = smoothstep(0.03, 0.0, abs(texture(gurultu, yer.xy * vec2(0.31, 0.27) + yer.zz * 0.3).r - 0.5));
			su = mix(su, mix(vec3(0.10, 0.27, 0.36) + vec3(0.20, 0.30, 0.32) * dot(boya, vec3(0.4)) + vec3(0.20, 0.14, 0.06) * fener, vec3(0.62, 0.82, 0.90), clamp(cat * 0.8 + kopuk * 0.9 + pow(bakis, 2.0) * 0.5, 0.0, 1.0)), buz);
			a = mix(a, 0.93, buz);
		} else {
			su *= 1.0 - 0.45 * c.r; // Ağırlaşan su koyulaşır
			a = min(a + 0.35 * c.r, 0.96);
		}
		ALBEDO = su;
		ALPHA = clamp(a, 0.0, 1.0);
	}
	if (tur < 1.5) { // Kahramanın önüne geçen su açılır: kahraman hep görünür.
		vec3 hero = (VIEW_MATRIX * vec4(kahraman_yer + vec3(0.0, 0.9, 0.0), 1.0)).xyz;
		if (VERTEX.z > hero.z + 0.4) ALPHA *= 0.22 + 0.78 * smoothstep(0.7, 2.2, length(VERTEX.xy * (hero.z / VERTEX.z) - hero.xy));
	}
	ALBEDO += vec3(1.0, 0.36, 0.06) * (1.0 - c.a) * 0.6;
}
