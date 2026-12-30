shader_type spatial;
render_mode specular_disabled;
// Son arenanın zemini (MAP_021): camdan saat kadranı. Rakamlar, dakika yolu, kollar ve altındaki çarklar burada çizilir; doku istemez, her uzaklıkta keskindir.
// Bütün ölçüler dünyadadır: merkez (0, 0), XII arkada (-Z), saat yönü ekranda da saat yönüdür. Sürücüsü map/dial.gd.
global uniform vec4 bolge_kenar : source_color;
global uniform vec4 bolge_derin : source_color;
uniform float an = 0.0;        // Çarkların saati: durunca durur.
uniform float isik = 0.25;     // Kadranın arkadan aydınlığı (2. evrede yanar).
uniform float yanan = 0.0;     // I'den başlayarak yanan rakam sayısı (0-12).
uniform float akrep = -0.0087; // Radyan, saat yönü; on ikiye bir var.
uniform float yelkovan = -0.1047;
uniform float uyari = 0.0;     // Akrebin süpüreceği yay turuncu yanar (radyan, saat yönü).
uniform float uyari_y = 0.0;   // Yelkovanınki.
uniform float kirik = 0.0;     // 0-1: çatlaklar göbekten kıyıya yürür.
uniform float ince = 1.0;      // 0: düşük kalite, tek sıra çark.
varying vec3 yer;
varying float boy_y; // Karonun kendi tabanına göre: düşerken üstü sapsarı kesilmesin.

const float TUR = 6.2831853;
const float DIS = 13.7;
const float RAKAM = 11.35;

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float cizgi(vec2 p, vec2 a, vec2 b, float w) {
	vec2 d = b - a;
	return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0)) - w;
}
// Roma rakamı: `p` rakamın kendi ekseninde; harfler 0,62 aralıkla dizilir.
float harf(vec2 p, int c, float w) {
	if (c == 1) return max(abs(p.x) - w, abs(p.y) - 0.86);
	if (c == 5) return max(min(cizgi(p, vec2(-0.36, 0.86), vec2(0.0, -0.86), w), cizgi(p, vec2(0.36, 0.86), vec2(0.0, -0.86), w * 0.55)), abs(p.y) - 0.86);
	return max(min(cizgi(p, vec2(-0.38, 0.86), vec2(0.38, -0.86), w), cizgi(p, vec2(0.38, 0.86), vec2(-0.38, -0.86), w * 0.55)), abs(p.y) - 0.86);
}
float rakam(vec2 p, int n) {
	const ivec4 YAZI[12] = ivec4[12](ivec4(10, 1, 1, 0), ivec4(1, 0, 0, 0), ivec4(1, 1, 0, 0), ivec4(1, 1, 1, 0), ivec4(1, 1, 1, 1), ivec4(5, 0, 0, 0),
		ivec4(5, 1, 0, 0), ivec4(5, 1, 1, 0), ivec4(5, 1, 1, 1), ivec4(1, 10, 0, 0), ivec4(10, 0, 0, 0), ivec4(10, 1, 0, 0));
	ivec4 s = YAZI[n];
	float en = 0.0;
	for (int k = 0; k < 4; k++) en += s[k] == 0 ? 0.0 : (s[k] == 1 ? 0.46 : 0.92);
	float d = 9.0;
	float x = -en * 0.5;
	for (int k = 0; k < 4; k++) {
		if (s[k] == 0) break;
		float w = s[k] == 1 ? 0.46 : 0.92;
		d = min(d, harf(p - vec2(x + w * 0.5, 0.0), s[k], 0.115));
		x += w;
	}
	return min(d, max(abs(abs(p.y) - 0.90) - 0.045, abs(p.x) - en * 0.5 - 0.04)); // Üst ve alt tırnak çizgisi
}
// Dişli: x kapladığı yer (0-1), y yüzünün aydınlığı.
vec2 cark(vec2 p, vec2 c, float r, float dis, float hiz) {
	p -= c;
	float l = length(p);
	if (l > r * 1.1) return vec2(0.0);
	float a = atan(p.y, p.x) + an * hiz;
	float diste = r * (0.93 + 0.07 * smoothstep(-0.25, 0.25, sin(a * dis)));
	float govde = smoothstep(0.04, 0.0, l - diste) * smoothstep(0.0, 0.05, l - r * 0.74);
	float kol = smoothstep(0.05, 0.0, abs(sin(a * 2.5)) * l / 2.5 - r * 0.045) * step(l, r * 0.76);
	float gobek = smoothstep(0.04, 0.0, l - r * 0.2);
	float yuz = 0.55 + 0.45 * sin(a - an * hiz * 1.0 + 2.2) * smoothstep(r * 0.2, r, l);
	return vec2(max(max(govde, kol), gobek), yuz * (0.75 + 0.25 * smoothstep(0.0, 0.08, abs(l - r * 0.86))));
}
void vertex() {
	yer = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	boy_y = yer.y - MODEL_MATRIX[3].y;
}

void fragment() {
	vec2 p = yer.xz;
	float r = length(p);
	float a = atan(p.x, -p.y); // 0: XII, saat yönünde artar
	float px = max(fwidth(p.x) + fwidth(p.y), 0.004);
	vec3 n = normalize(cross(dFdx(yer), dFdy(yer)));
	float ust = smoothstep(0.7, 0.95, abs(n.y));
	vec3 bak = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD);
	vec2 egim = bak.xz / max(-bak.y, 0.2);

	// Altta, iki derinlikte dönen çarklar: her biri komşusuna ters döner.
	vec3 alt = mix(vec3(0.012, 0.014, 0.032), vec3(0.030, 0.026, 0.050), noise(p * 0.25 + 3.0));
	if (ince > 0.5) {
		vec2 q = p + egim * 3.4;
		vec2 g = cark(q, vec2(-7.5, 5.5), 5.4, 26.0, 0.10);
		vec2 h = cark(q, vec2(3.6, -4.2), 6.6, 32.0, -0.082);
		vec2 m = cark(q, vec2(9.0, 8.0), 4.6, 22.0, 0.118);
		g = h.x > g.x ? h : g;
		g = m.x > g.x ? m : g;
		alt = mix(alt, vec3(0.11, 0.072, 0.040) * g.y * (0.5 + isik), g.x * 0.85);
	}
	vec2 q = p + egim * 1.5;
	vec2 g = cark(q, vec2(-2.6, -8.4), 4.3, 22.0, -0.16);
	vec2 h = cark(q, vec2(-3.4, 0.4), 4.5, 23.0, 0.153);
	vec2 m = cark(q, vec2(5.2, 3.4), 4.7, 24.0, -0.146);
	g = h.x > g.x ? h : g;
	g = m.x > g.x ? m : g;
	float golge = max(max(cark(q + vec2(0.25, 0.4), vec2(-2.6, -8.4), 4.3, 22.0, -0.16).x, cark(q + vec2(0.25, 0.4), vec2(-3.4, 0.4), 4.5, 23.0, 0.153).x), cark(q + vec2(0.25, 0.4), vec2(5.2, 3.4), 4.7, 24.0, -0.146).x);
	alt *= 1.0 - 0.6 * golge;
	float fir = noise(q * 1.3) * 0.55 + noise(q * vec2(5.0, 9.0)) * 0.45; // Fırça izi: çark düz boya görünmesin.
	vec3 pir = mix(vec3(0.075, 0.042, 0.022), vec3(0.40, 0.25, 0.10), g.y * (0.35 + 0.9 * fir));
	pir = mix(pir, vec3(0.045, 0.085, 0.080), smoothstep(0.55, 0.78, noise(q * 0.9 + 4.0)) * 0.65);
	alt = mix(alt, pir * (0.85 + 0.9 * isik), g.x);

	// Sırlı kadran: mine halkası sütlü, içi saydam cam; yüzyılın çizikleri ve kül.
	float leke = noise(p * 0.7) * 0.6 + noise(p * 2.9) * 0.4;
	float halka = smoothstep(9.75, 9.85, r) * smoothstep(12.95, 12.85, r);
	float gobek = smoothstep(2.35, 2.25, r);
	vec3 mine_ = mix(vec3(0.20, 0.175, 0.15), vec3(0.40, 0.355, 0.275), leke);
	mine_ *= 0.62 + 0.5 * isik + 0.10 * noise(p * 11.0);
	mine_ = mix(mine_, vec3(0.055, 0.045, 0.055), smoothstep(0.56, 0.78, noise(p * 0.45 + 9.0)) * 0.7); // İs
	vec3 cam = alt + vec3(0.016, 0.026, 0.040) * (0.6 + leke) + vec3(0.10, 0.12, 0.13) * smoothstep(0.985, 1.0, noise(vec2(a * 3.0, r * 9.0)));
	vec3 renk = mix(cam, mine_, max(halka * 0.93, gobek * 0.9));
	vec3 murekkep = vec3(0.012, 0.010, 0.020);
	float parla = 0.0;

	// Dakika yolu ve rakamlar
	float dk = a / TUR * 60.0;
	float dm = abs(fract(dk + 0.5) - 0.5) / 60.0 * TUR * r;
	bool bes = abs(mod(dk + 2.5, 5.0) - 2.5) < 0.5;
	float yol = smoothstep(px, 0.0, dm - (bes ? 0.085 : 0.03)) * step(bes ? 9.95 : 12.38, r) * step(r, bes ? 10.2 : 12.75) + smoothstep(px, 0.0, dm - (bes ? 0.085 : 0.03)) * step(12.38, r) * step(r, 12.75);
	renk = mix(renk, murekkep, clamp(yol, 0.0, 1.0) * 0.9);
	float hs = a / TUR * 12.0;
	int sira = int(mod(floor(hs + 0.5), 12.0));
	float ha = floor(hs + 0.5) / 12.0 * TUR;
	vec2 dik = vec2(sin(ha), -cos(ha));
	vec2 yan = vec2(cos(ha), sin(ha));
	float no = rakam(vec2(dot(p, yan), dot(p, dik) - RAKAM) / 1.02, sira);
	float yazi = smoothstep(px, -px * 0.3, no);
	int kacinci = sira == 0 ? 12 : sira;
	float yanik = clamp(yanan - float(kacinci) + 1.0, 0.0, 1.0);
	renk = mix(renk, mix(murekkep, vec3(1.0, 0.55, 0.16), yanik), yazi * (0.94 - 0.35 * smoothstep(0.62, 0.8, noise(p * 3.1 + 5.0)) * (1.0 - yanik)));
	parla += yazi * yanik * 1.5 + halka * yanik * smoothstep(0.9, 0.0, no) * 0.22;

	// Pirinç çemberler: göbek, iç halka, dış kasnak
	float cember = min(min(abs(r - 2.42) - 0.10, abs(r - 9.72) - 0.10), min(abs(r - 13.25) - 0.30, abs(r - 6.1) - 0.035));
	float pirinc = smoothstep(px, 0.0, cember);
	float parlak = 0.5 + 0.5 * sin(a * 3.0 + 1.0) * noise(vec2(a * 14.0, r * 2.0));
	vec3 metal = mix(vec3(0.13, 0.070, 0.026), vec3(0.62, 0.40, 0.15), parlak * (0.55 + 0.45 * leke));
	metal *= 0.62 + 0.6 * noise(p * vec2(6.0, 9.0));
	metal = mix(metal, vec3(0.05, 0.11, 0.10), smoothstep(0.58, 0.75, noise(p * 1.7)) * 0.6);
	renk = mix(renk, metal, pirinc);
	renk *= 1.0 - 0.45 * smoothstep(0.22, 0.0, cember) * (1.0 - pirinc);

	// Kolların yolu: bir saniye önceden turuncu, kola yaklaştıkça koyu; içinde kola doğru akan çizikler
	for (int k = 0; k < 2; k++) {
		float yay = k == 0 ? uyari : uyari_y;
		if (yay > 0.0) {
			float once = mod(a - (k == 0 ? akrep : yelkovan), TUR);
			float serit = step(once, yay) * step(1.7, r) * step(r, 9.6);
			float uc = smoothstep(yay - 0.06, yay - 0.02, once);
			float cizik = smoothstep(0.55, 0.9, abs(sin(r * 5.0 + noise(p * 2.0) * 3.0))) * (1.0 - once / yay);
			renk = mix(renk, vec3(1.0, 0.30, 0.04), serit * (0.20 + 0.45 * uc + 0.35 * cizik + 0.18 * smoothstep(9.3, 9.55, r)));
			parla += serit * (0.30 + 0.9 * uc + 0.5 * cizik);
		}
	}
	// Kollar: yelkovan XII'nin bir dakika gerisinde
	vec2 ya = vec2(sin(yelkovan), -cos(yelkovan));
	vec2 ak = vec2(sin(akrep), -cos(akrep));
	vec2 u1 = vec2(dot(p, ya), dot(p, vec2(-ya.y, ya.x)));
	vec2 u2 = vec2(dot(p, ak), dot(p, vec2(-ak.y, ak.x)));
	float kol1 = max(max(-2.2 - u1.x, u1.x - 11.9), abs(u1.y) - mix(0.30, 0.07, clamp(u1.x / 11.9, 0.0, 1.0)));
	kol1 = min(kol1, abs(length(u1 - vec2(8.2, 0.0)) - 0.55) - 0.12);
	float kol2 = max(max(-1.8 - u2.x, u2.x - 7.4), abs(u2.y) - mix(0.42, 0.12, clamp(u2.x / 7.4, 0.0, 1.0)));
	kol2 = min(kol2, abs(length(u2 - vec2(5.2, 0.0)) - 0.75) - 0.16);
	float kol = min(kol1, min(kol2, r - 0.85));
	renk *= 1.0 - 0.55 * smoothstep(0.35, 0.0, kol);
	vec3 celik = mix(vec3(0.020, 0.022, 0.040), vec3(0.19, 0.185, 0.21), leke * (0.45 + 0.75 * noise(vec2(u1.x * 0.8 + u2.x, (u1.y + u2.y) * 14.0))));
	celik = mix(celik, metal * 1.1, smoothstep(px, 0.0, r - 0.62));
	renk = mix(renk, celik, smoothstep(px, -px * 0.3, kol));
	renk += vec3(0.34, 0.31, 0.27) * smoothstep(px * 2.0, 0.0, abs(kol + 0.03) - 0.012) * 0.45;

	// Cam çatlakları: her zaman birkaç kılcal; dövüşle göbekten yürür
	vec2 k = p * 0.36 + vec2(noise(p * 0.8), noise(p * 0.8 + 7.0)) * 0.35;
	float acik = smoothstep(0.66 - 0.62 * kirik, 0.72 - 0.55 * kirik, noise(p * 0.21 + 2.0));
	float ciz = 0.0;
	if (acik > 0.01) { // Kırık cam: hücrelerin ortak kenarı, düz ve sivri
		vec2 ev = floor(k);
		float en1 = 9.0;
		float en2 = 9.0;
		for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
			vec2 h2 = ev + vec2(float(i), float(j));
			float u2 = distance(k, h2 + vec2(hash(h2), hash(h2 + 17.0)));
			if (u2 < en1) { en2 = en1; en1 = u2; } else en2 = min(en2, u2);
		}
		ciz = smoothstep(0.010 + 0.016 * kirik, 0.002, en2 - en1) * acik * (0.35 + 0.65 * noise(p * 3.0)) * (1.0 - pirinc);
	}
	renk = mix(renk, vec3(0.62, 0.74, 0.82) * (0.45 + isik * 0.6), ciz * 0.7);
	parla += ciz * kirik * 0.4;
	float kul = smoothstep(0.60, 0.86, noise(p * 0.33 + 21.0) * 0.7 + noise(p * 4.0) * 0.3);
	renk = mix(renk, vec3(0.13, 0.12, 0.13), kul * 0.75);

	// Karonun derzi ve kesiti
	vec3 kesit = mix(vec3(0.020, 0.030, 0.045), vec3(0.09, 0.14, 0.17), smoothstep(-0.25, 0.0, yer.y) * noise(yer.xz * 5.0 + yer.y * 9.0));
	renk = mix(kesit, renk, ust);
	renk = mix(renk, metal * 0.5, smoothstep(13.55, 13.6, r) * ust * 0.85);

	float down = smoothstep(-0.15, -5.0, yer.y);
	float sonme = min(max(COLOR.r, max(COLOR.g, COLOR.b)), 1.0);
	float heat = 1.0 - COLOR.a;
	float gap = smoothstep(0.0, -0.12, boy_y) * smoothstep(-6.0, -0.3, boy_y);
	float yansi = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = renk * sonme * 1.25 * (1.0 - down);
	ROUGHNESS = 1.0;
	EMISSION = bolge_derin.rgb * down + (renk * (0.16 + 0.55 * isik * max(halka, gobek)) + renk * parla + bolge_kenar.rgb * yansi * 0.10) * (1.0 - down);
	EMISSION += vec3(1.0, 0.36, 0.06) * heat * (gap * 2.4 + 0.24 + 0.5 * smoothstep(0.7, 1.0, 1.0 - ust));
}
