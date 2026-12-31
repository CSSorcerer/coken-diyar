shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
// Yerdeki lekeler tek çizimde: 0 düşen parçanın gölgesi, 1 yanık, 2 toz halkası, 3 devrilme şeridi, 4 boss küreğinin ineceği yer, 5 hücum yolu, 6 okunan satır (beyaz: tehlikeli kelime, renkli: geçilecek boşluk), 7 çağrı: içe çeken halka, 8 koni: soğuk nefes (kırmızı kanal: açı / 360, yeşil: ateş).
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
	} else if (d.x > 7.5) { // Koni: kırağı iğneleri dipten uca yürür; kenarı turuncu.
		float yari = ton.r * 3.14159;
		float aci = abs(atan(p.x, -p.y));
		float ic = step(aci, yari) * step(r, 0.98);
		float kiyi = ic * max(smoothstep(0.07, 0.0, (yari - aci) * r), smoothstep(0.05, 0.0, 0.98 - r));
		float igne = smoothstep(0.55, 0.95, abs(sin(atan(p.x, -p.y) * 34.0 + n * 7.0)) + n * 0.5) * smoothstep(t * 1.1, t * 1.1 - 0.4, r);
		float dolu = smoothstep(t + 0.04, t - 0.3, r + n * 0.2);
		dark = ic * (0.3 + 0.3 * dolu) + kiyi * 0.4;
		light = TEHLIKE * blink * (kiyi * 1.2 + ic * (igne * 0.85 + dolu * 0.28 + 0.06)) + mix(vec3(0.2, 0.55, 0.8), vec3(1.0, 0.5, 0.1), ton.g) * ic * igne * 0.35;
	} else if (d.x > 6.5) { // Çağrı: ses halkaları içe akar, kenarı turuncu.
		float rim = smoothstep(0.03, 0.0, abs(r - 0.97));
		float kol = smoothstep(0.86, 0.99, sin(atan(p.y, p.x) * 22.0 + r * 5.0 + n * 2.0) * 0.5 + 0.5);
		float dalga = smoothstep(0.35, 0.0, abs(fract(r * 5.0 + TIME * 1.3) - 0.5)) * smoothstep(1.0, 0.7, r);
		dark = step(r, 1.0) * (0.12 + 0.2 * r * r) + rim * 0.5;
		light = TEHLIKE * step(r, 1.0) * (rim * 1.1 * blink + kol * dalga * 1.2 * (0.35 + 0.65 * r)) + vec3(1.0, 0.45, 0.12) * dalga * 0.05;
	} else if (d.x > 5.5) { // Satır: kelime yol boyunca alt alta yazılır; sayfa gibi okunur.
		float yol = 1.0 - UV.y;
		float yazildi = smoothstep(yol, yol + 0.08, t * 1.7);
		bool bosluk = ton.b < 0.9;
		float sira = yol * 13.0;
		float no = floor(sira) + d.z * 37.0;
		float yan = p.x * (7.0 + 3.0 * fract(no * 0.37));
		float egri = (sin(yan * 2.1 + no * 1.7) * 0.6 + sin(yan * 4.7 + no * 3.1) * 0.4) * 0.17 * step(0.2, fract(p.x * 1.6 + no * 0.23));
		float harf = smoothstep(0.075, 0.02, abs(fract(sira) - 0.5 - egri)) * smoothstep(0.93, 0.8, abs(p.x));
		float uc = smoothstep(1.0, 0.9, yol);
		if (bosluk) {
			float kiyi = smoothstep(0.7, 0.95, abs(p.x));
			dark = 0.22 * uc * yazildi;
			light = ton * uc * yazildi * (0.16 + 0.5 * kiyi + 0.3 * smoothstep(0.3, 0.0, abs(fract(sira * 0.5 + TIME * 1.2) - 0.5)) * smoothstep(0.6, 0.1, abs(p.x)));
		} else {
			dark = (0.42 + 0.3 * harf) * uc * yazildi;
			light = TEHLIKE * blink * uc * yazildi * (harf * 1.35 + 0.05);
		}
	} else if (d.x > 4.5) { // Hücum yolu: yeri tarayan pençe izleri, dolunca gelir.
		float yol = 1.0 - UV.y;
		float kir = n * 0.5;
		float ic = smoothstep(1.0, 0.86, abs(p.x) + kir) * smoothstep(1.0, 0.94, yol);
		float cizik = smoothstep(0.55, 0.9, abs(sin(p.x * 11.0 + n * 5.0)) + n * 0.6) * smoothstep(t * 1.2, t * 1.2 - 0.5, yol);
		float ok = smoothstep(0.16, 0.05, abs(fract(yol * 4.0 - TIME * 1.6 + abs(p.x) * 0.55) - 0.5)) * step(yol, t + 0.25);
		float kiyi = smoothstep(0.72, 0.9, abs(p.x) + kir) * ic;
		dark = ic * 0.42;
		light = TEHLIKE * blink * ic * (0.16 + 0.75 * kiyi + 0.5 * cizik + 0.45 * ok);
	} else if (d.x > 3.5) { // Kürek: yer içten çatlar, ışık dibe doğru dolar.
		float cat = smoothstep(0.09, 0.0, abs(fract(atan(p.y, p.x) * 1.432 + n * 1.3 + d.z) - 0.5) * r) * smoothstep(t * 1.1, t * 1.1 - 0.25, r);
		float rim = smoothstep(0.08, 0.0, abs(r - 0.93 + n * 0.08));
		float dolu = smoothstep(t + 0.05, t - 0.25, r + n * 0.25) * step(r, 0.95);
		dark = max(step(r, 0.95) * 0.35 + dolu * 0.4, rim * 0.6);
		light = TEHLIKE * blink * (rim * 1.2 + dolu * 0.30 + cat * 1.3 * step(r, 0.93) + 0.07 * step(r, 0.95));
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
