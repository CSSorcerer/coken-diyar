shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, specular_schlick_ggx, ambient_light_disabled;
// Kabartmalı ayak izi (fx/footprints.gd). Taban burada çizilir, yüksekliğinden eğim çıkarılır: fener nereden vuruyorsa izin o duvarı aydınlanır.
// INSTANCE_CUSTOM: taban türü, doğum anı, ömür, derinlik. COLOR: çukurun rengi, ıslaklık.
uniform float an = 0.0;
uniform vec3 kenar_renk : source_color = vec3(0.5);
varying flat vec4 is_;
varying flat vec4 boya;
varying flat float tohum;

float yumurta(vec2 p, vec2 o, vec2 r) { vec2 q = (p - o) / r; return (length(q) - 1.0) * min(r.x, r.y); }
float cubuk(vec2 p, vec2 a, vec2 b, float ra, float rb) {
	vec2 d = b - a;
	float t = clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0);
	return length(p - a - d * t) - mix(ra, rb, t);
}
float kat(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }
float zar(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1, 0), vec2(127.1, 311.7)), dot(i + vec2(0, 1), vec2(127.1, 311.7)), dot(i + vec2(1, 1), vec2(127.1, 311.7)))) * 43758.5453);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}

// x: tabana uzaklık (içi eksi), y: dişin yüksekliği (0-1). p: -1..1, y burna doğru, x içe doğru.
vec2 taban(int tur, vec2 p) {
	float d, dis = 0.0;
	if (tur == 1) { // Pençe: üç ön parmak, bir arka
		d = yumurta(p, vec2(0.0, -0.18), vec2(0.15, 0.17));
		d = kat(d, cubuk(p, vec2(0.0, -0.1), vec2(0.0, 0.82), 0.10, 0.035), 0.12);
		d = kat(d, cubuk(p, vec2(0.0, -0.1), vec2(0.50, 0.55), 0.10, 0.035), 0.12);
		d = kat(d, cubuk(p, vec2(0.0, -0.1), vec2(-0.50, 0.55), 0.10, 0.035), 0.12);
		d = kat(d, cubuk(p, vec2(0.0, -0.2), vec2(0.06, -0.72), 0.08, 0.03), 0.10);
		dis = 0.5 * smoothstep(0.5, 0.9, sin(length(p - vec2(0.0, -0.15)) * 26.0));
	} else if (tur == 5) { // Çatal toynak
		d = min(cubuk(p, vec2(0.20, -0.35), vec2(0.13, 0.45), 0.19, 0.09), cubuk(p, vec2(-0.20, -0.35), vec2(-0.13, 0.45), 0.19, 0.09));
		d = max(d, 0.035 - abs(p.x));
	} else if (tur == 6) { // Çıplak ayak: beş parmak
		d = kat(yumurta(p, vec2(0.02, 0.26), vec2(0.27, 0.26)), yumurta(p, vec2(-0.02, -0.56), vec2(0.20, 0.25)), 0.1);
		d = kat(d, cubuk(p, vec2(-0.10, 0.15), vec2(-0.08, -0.5), 0.13, 0.13), 0.16);
		for (int k = 0; k < 5; k++) {
			float f = float(k);
			d = min(d, yumurta(p, vec2(0.21 - f * 0.115, 0.68 - f * f * 0.022), vec2(0.085 - f * 0.009, 0.105 - f * 0.013)));
		}
	} else {
		vec2 on = tur == 2 ? vec2(0.36, 0.52) : tur == 4 ? vec2(0.25, 0.50) : vec2(0.31, 0.47);
		float burun = tur == 4 ? 0.05 : 0.02;
		d = yumurta(p, vec2(burun, 0.38), on);
		float topuk = yumurta(p, vec2(0.0, -0.60), tur == 2 ? vec2(0.30, 0.29) : tur == 4 ? vec2(0.19, 0.22) : vec2(0.25, 0.27));
		if (tur == 4) topuk = max(topuk, p.y + 0.42); // Küçük kare topuk
		float bel = cubuk(p, vec2(0.0, 0.1), vec2(-0.02, -0.5), 0.19, 0.17);
		if (tur == 3) { // Takunya: tek parça, düz
			d = kat(kat(d, topuk, 0.25), bel, 0.2);
			vec2 c = vec2(abs(abs(p.x) - 0.13), abs(mod(p.y + 0.12, 0.24) - 0.12));
			dis = smoothstep(0.045, 0.02, length(c)); // Çivi başları
		} else if (tur == 2) { // Zırhlı ayak: üst üste plakalar
			d = kat(kat(d, topuk, 0.1), bel, 0.12);
			d = min(d, cubuk(p, vec2(0.02, 0.7), vec2(0.02, 0.95), 0.12, 0.03));
			dis = smoothstep(0.72, 0.95, abs(sin(p.y * 8.5 + abs(p.x) * 2.2)));
		} else if (tur == 4) {
			d = min(d, topuk);
			d = min(d, cubuk(p, vec2(0.02, 0.1), vec2(0.0, -0.22), 0.13, 0.07));
			dis = 0.35 * smoothstep(0.05, 0.02, abs(d + 0.06)); // İnce dikiş
		} else { // Ulağın çizmesi: dişli taban, ayrı topuk
			d = min(kat(d, cubuk(p, vec2(0.0, 0.1), vec2(-0.02, -0.2), 0.19, 0.15), 0.12), topuk);
			d = max(d, 0.03 - abs(p.y + 0.335));
			float v = p.y * 15.0 + abs(p.x) * (p.y > 0.0 ? 7.0 : 0.0);
			dis = smoothstep(0.15, 0.55, sin(v)) * smoothstep(0.0, 0.04, abs(p.x) - 0.015);
		}
	}
	return vec2(d, dis);
}

float boy(int tur, vec2 p) {
	vec2 t = taban(tur, p);
	float e = zar(p * 7.0 + tohum * 31.0) - 0.5; // Dağılan kenar
	float d = t.x + e * 0.045;
	float ic = smoothstep(0.025, -0.05, d);
	float sirt = exp(-pow((d - 0.065) / 0.055, 2.0)) * (0.55 + 0.9 * e);
	return -ic * (1.0 - 0.55 * t.y) + sirt * 0.5 + (zar(p * 19.0 + tohum * 17.0) - 0.5) * 0.10 * (ic + sirt);
}

void vertex() {
	is_ = INSTANCE_CUSTOM;
	boya = COLOR;
	tohum = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.9898, 78.233))) * 437.58);
	if (is_.y + is_.z < an) VERTEX = vec3(0.0); // Silinmiş
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	int tur = int(is_.x + 0.5);
	vec2 p = vec2(UV.x - 0.5, 0.5 - UV.y) * 2.3;
	float t = clamp((an - is_.y) / max(is_.z, 0.01), 0.0, 1.0);
	float sol = 1.0 - smoothstep(0.55, 1.0, t);
	// Yaşlanınca kenarları içeri dolar.
	float h = boy(tur, p);
	float e = 0.03;
	float hx = boy(tur, p + vec2(e, 0.0)) - h;
	float hy = boy(tur, p + vec2(0.0, e)) - h;
	float derin = is_.w * mix(0.35, 1.0, sol);
	vec3 yuz = normalize(vec3(-hx / e * derin * 0.34, 1.0, hy / e * derin * 0.34));
	vec3 x = normalize((VIEW_MATRIX * vec4(MODEL_MATRIX[0].xyz, 0.0)).xyz);
	vec3 y = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 z = normalize((VIEW_MATRIX * vec4(MODEL_MATRIX[2].xyz, 0.0)).xyz);
	NORMAL = normalize(x * yuz.x + y * yuz.y + z * yuz.z);
	float ic = clamp(-h, 0.0, 1.0);
	float sirt = clamp(h * 2.0, 0.0, 1.0);
	float dip = smoothstep(0.05, 0.95, ic);
	ALBEDO = mix(kenar_renk, mix(kenar_renk * 0.55, boya.rgb, dip * dip), smoothstep(0.0, 0.25, ic)); // Dişlerin arası aydınlık, tabanı koyu
	ROUGHNESS = mix(0.95, 0.22, boya.a * ic);
	SPECULAR = 0.5 * boya.a;
	float a = max(smoothstep(0.02, 0.5, ic) * mix(0.7, 0.9, min(derin, 1.0)), sirt * 0.75 * min(derin, 1.0));
	ALPHA = a * sol * (0.75 + 0.25 * zar(p * 5.0 + tohum * 9.0));
}
