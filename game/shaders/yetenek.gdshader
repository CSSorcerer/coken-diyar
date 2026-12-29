shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Yetenek görüntüleri tek çizimde (skills/view_fx.gd). INSTANCE_CUSTOM: tür, yaş (0-1), tohum, saydamlık. COLOR: ton.
// 0 halka · 1 ışın · 2 zincir · 3 sersem yıldızları · 4 ödeme damgası · 5 yumuşak ışık · 6 hale · 7 yanan mektup · 8 buz · 9 kesik · 10 yelpaze · 11 can halkası · 12 bağ
// Buzdolabı Şövalyesi: 21 kapalı ocak arması · 22 soğuk nefes (x boyunca genişler) · 23 emaye siper · 24 kar
// Mezarcı Nine: 40 kazılmış çukur (yaş = açılma; yaw 0 çizilir) · 41 tuz çemberi (yaş = ne kadarı döküldü)
// Saatçi: 50 kadran (yaş = ibrenin yeri) · 51 dönen dişli halka (yaş = dönüş) · 52 ağır akan an · 53 ibrenin süpürdüğü dilim (yaş = ön kenarın açısı) · 54 iç içe geri sarılan halkalar
// Tavuk Büyücüsü: 13 küçük güneş · 14 yanan sarı · 15 telek · 16 şafak (açılan gök) · 17 kanat · 18 göçen kuş (yaş = kanat çırpışı) · 19 pençe damgası · 20 gölge
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying flat vec4 d;
varying flat vec3 ton;
varying flat float boy;
void vertex() {
	d = INSTANCE_CUSTOM;
	ton = COLOR.rgb;
	boy = length(MODEL_MATRIX[0].xyz);
}
float band(float x, float w) { return smoothstep(w, 0.0, abs(x)); }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float t = d.y;
	int k = int(d.x + 0.5);
	float n = texture(gurultu, vec2(a * 0.32, r * 0.35 - t * 0.4) + d.z).r;
	float m = texture(gurultu, UV * 0.6 + d.z).r;
	vec3 light = vec3(0.0);
	float dark = 0.0;
	if (k == 0) { // Fırça izli, dışa açılan halka
		float edge = mix(0.18, 0.9, sqrt(t));
		float w = band(r - edge, 0.2 * (1.0 - t * 0.6)) * smoothstep(0.25, 0.62, n + 0.25 * (1.0 - t));
		float core = band(r - edge, 0.05) * smoothstep(0.35, 0.5, n);
		light = ton * (w * 0.55 + core * 0.9) * (1.0 - t) + ton * smoothstep(edge, 0.0, r) * 0.12 * (1.0 - t);
	} else if (k == 1) { // Akan ışık: ortası ak, kenarı ton, içinde sürüklenen zerreler
		float x = UV.x * boy;
		float flow = texture(gurultu, vec2(x * 0.16 - TIME * 2.6, p.y * 0.22 + d.z)).r;
		float wide = mix(0.5, 0.95, UV.x) * (0.85 + 0.3 * flow);
		float body = smoothstep(wide, wide * 0.25, abs(p.y));
		float core = smoothstep(0.24, 0.02, abs(p.y + (flow - 0.5) * 0.2));
		float ends = smoothstep(0.0, 0.05, UV.x) * smoothstep(1.0, 0.9, UV.x);
		float hair = smoothstep(0.35, 0.65, texture(gurultu, vec2(x * 0.05 - TIME * 1.4, p.y * 1.7 + d.z)).r);
		light = (ton * body * (0.3 + 0.8 * hair * flow) + mix(ton, vec3(1.0, 0.95, 0.8), 0.6) * core * (0.55 + 0.6 * flow)) * ends;
		dark = body * 0.25 * ends;
	} else if (k == 2) { // Kırık çizgi: kalın fırça, ince kollar
		float x = UV.x * boy;
		float z1 = (texture(gurultu, vec2(x * 0.13 + d.z, d.z * 3.0 + floor(TIME * 18.0) * 0.17)).r - 0.5) * 1.5 * sin(UV.x * 3.14);
		float z2 = (texture(gurultu, vec2(x * 0.23 + d.z * 2.0, floor(TIME * 14.0) * 0.31)).r - 0.5) * 2.6 * sin(UV.x * 3.14);
		light = (ton * band(p.y - z1, 0.5) * 0.75 + vec3(1.0, 0.95, 0.8) * band(p.y - z1, 0.13) * 1.3 + ton * band(p.y - z2, 0.09) * 0.8) * (1.0 - t * t);
		dark = band(p.y - z1, 0.45) * 0.4 * (1.0 - t);
	} else if (k == 3) { // Başın çevresinde dönen üç yıldız
		for (int s = 0; s < 3; s++) {
			float b = TIME * 4.0 + float(s) * 2.094 + d.z * 6.0;
			vec2 q = p - vec2(cos(b) * 0.68, sin(b) * 0.3);
			float star = max(0.0, 0.2 - (abs(q.x) + abs(q.y)) - 3.0 * abs(q.x * q.y) * 6.0) * 7.0;
			light += ton * star * (0.6 + 0.4 * sin(b));
			dark += star * 0.4;
		}
	} else if (k == 4) { // Kırmızı mühür: çift çember, ortada çapraz çizgili pul
		float worn = smoothstep(0.3, 0.55, m + 0.18);
		float rim = band(r - 0.82, 0.07) + band(r - 0.66, 0.035);
		vec2 q = abs(p);
		float card = band(max(q.x - 0.34, q.y - 0.24), 0.05) + band(abs(p.x) / 0.34 * 0.24 - p.y - 0.02, 0.04) * step(q.x, 0.34) * step(q.y, 0.24);
		float teeth = step(0.45, fract(a * 3.8197)) * band(r - 0.93, 0.05);
		dark = clamp((rim + card + teeth) * worn, 0.0, 1.0) * mix(1.0, 0.75, t);
		light = ton * dark;
	} else if (k == 5) {
		float g = max(1.0 - r, 0.0);
		light = ton * (g * g * 0.42 + pow(g, 6.0) * 0.9) * (1.0 - t);
	} else if (k == 6) { // Bekçi halesi: yavaş dönen kafes gölgesi
		float bars = smoothstep(0.25, 0.7, abs(sin((a + TIME * 0.35) * 3.0)));
		float fall = smoothstep(1.0, 0.72, r);
		light = ton * fall * (0.10 + 0.16 * bars * smoothstep(0.2, 0.9, r) + 0.5 * band(r - 0.93, 0.045) * smoothstep(0.35, 0.6, n));
	} else if (k == 7) { // Yanan mektup
		vec2 q = abs(p) - vec2(0.62, 0.42);
		float lit = step(ton.g, 0.7); // Ton turuncuysa yanıyor, aksa düz kâğıt.
		float torn = (m - 0.5) * 0.35 * lit + (m - 0.5) * 0.08;
		float edge = max(q.x, q.y) - torn + t * 0.5 * lit;
		float sheet = step(edge, 0.0);
		float burn = mix(1.0, smoothstep(0.0, -0.3, edge), lit);
		vec3 paper = mix(vec3(0.03, 0.015, 0.01), vec3(0.50, 0.41, 0.27), burn);
		paper *= 1.0 - 0.6 * band(fract(p.y * 4.0) - 0.5, 0.12) * step(abs(p.x), 0.42);
		paper = mix(paper, vec3(0.45, 0.05, 0.03), step(length(p - vec2(0.4, -0.2)), 0.13)); // Mühür
		light = paper * sheet + (vec3(1.0, 0.32, 0.05) * (1.0 - burn) * sheet * 1.4 + vec3(1.0, 0.4, 0.08) * pow(max(1.0 - r, 0.0), 1.5) * 0.5) * lit;
		dark = sheet;
	} else if (k == 8) { // Donan yer: kristal damarları
		float vein = band(sin(a * 7.0 + m * 5.0) * r - 0.1, 0.12) + band(sin(a * 11.0 - n * 6.0) * r, 0.07);
		float area = smoothstep(0.95, 0.45, r + (n - 0.5) * 0.7);
		dark = area * 0.45 * (1.0 - t * t);
		light = ton * area * (0.28 + 0.6 * vein * smoothstep(0.15, 0.5, r)) * (1.0 - t * t);
	} else if (k == 9) { // Hız kesiği: başı kalın, kuyruğu fırça lifi
		float hair = texture(gurultu, vec2(UV.x * 0.3 + d.z, p.y * 1.2)).r;
		float body = smoothstep(UV.x * 0.8 + 0.05, 0.0, abs(p.y)) * smoothstep(0.2, 0.6, hair + UV.x * 0.55 - t * 0.6);
		light = ton * body * (1.0 - t) * 1.2 + vec3(1.0) * band(p.y, 0.07) * UV.x * (1.0 - t);
		dark = body * 0.35 * (1.0 - t);
	} else if (k == 10) { // Kör eden ışık: merkezden fırlayan ışın demetleri
		float rays = pow(texture(gurultu, vec2(a * 0.9 + d.z, 0.3)).r, 2.0) * 2.6;
		light = (ton * rays * 0.6 * smoothstep(1.0, 0.1, r) + mix(ton, vec3(1.0, 0.95, 0.82), 0.5) * smoothstep(0.3, 0.0, r) * 0.45) * pow(1.0 - t, 1.6);
	} else if (k == 11) { // Çan sesi: iç içe soğuk halkalar
		float wave = 0.0;
		for (int s = 0; s < 3; s++) wave += band(r - (t * 1.25 - float(s) * 0.16), 0.06) * step(0.0, t * 1.25 - float(s) * 0.16);
		light = ton * wave * smoothstep(1.0, 0.7, r) * (1.0 - t) * (0.6 + n);
		dark = wave * 0.25 * (1.0 - t);
	} else if (k == 13) { // Küçük güneş: fokurdayan yüz, dönen taç
		float boil = texture(gurultu, p * 0.45 + vec2(TIME * 0.05, d.z - TIME * 0.08)).r;
		float disc = smoothstep(0.5, 0.46, r + (boil - 0.5) * 0.05);
		float rays = pow(texture(gurultu, vec2(a * 0.95 + TIME * 0.05, d.z)).r, 2.0) * 2.0;
		float limb = smoothstep(0.15, 0.5, r);
		vec3 skin = mix(vec3(1.0, 0.86, 0.48), ton * vec3(1.0, 0.8, 0.7), clamp(limb * 0.9 + (boil - 0.45) * 2.4, 0.0, 1.0));
		light = skin * disc * 0.78 + ton * smoothstep(1.0, 0.45, r) * (0.07 + rays * 0.28) * (1.0 - disc);
		light *= 1.0 - t * t;
		dark = disc * 0.9 * (1.0 - t);
	} else if (k == 14) { // Yerde yanan yumurta sarısı: parlak göbek, kabuk bağlayan kenar, gezen kabarcık
		float rim = 0.74 + (texture(gurultu, vec2(a * 0.32 + d.z, d.z * 2.0)).r - 0.5) * 0.55;
		float body = smoothstep(rim, rim - 0.08, r);
		float flow = texture(gurultu, UV * 0.8 + vec2(d.z, TIME * 0.05)).r;
		float yolk = smoothstep(0.42, 0.30, length(p - vec2(0.08, -0.05)) + (flow - 0.5) * 0.12);
		float crust = smoothstep(rim - 0.22, rim - 0.04, r) * body;
		vec3 white = mix(vec3(0.75, 0.24, 0.05), vec3(1.0, 0.52, 0.12), flow);
		light = (mix(white * 0.75, vec3(1.0, 0.80, 0.30) * 1.1, yolk) * (1.0 - crust * 0.75)) * body + ton * smoothstep(1.0, rim, r) * (1.0 - body) * 0.35;
		light *= 1.0 - t * t;
		dark = body * 0.85 * (1.0 - t);
	} else if (k == 15) { // Telek: sapı açık, dalları eğik, ucu koyu, bir iki yarığı var
		float x = UV.x * 2.0 - 1.0;
		float wide = 0.62 * sqrt(max(1.0 - x * x, 0.0)) * smoothstep(-1.0, -0.45, x) * (p.y > 0.0 ? 1.0 : 0.7);
		float vane = step(abs(p.y), wide) * step(-0.72, x);
		float barb = sin((x * 1.6 - abs(p.y) * 1.3) * 17.0 + d.z * 9.0);
		float slit = step(0.93, sin((x - abs(p.y) * 0.8) * 9.0 + d.z * 40.0)) * step(0.25, abs(p.y) / max(wide, 0.01));
		float shaft = band(p.y, 0.05) * step(-0.98, x) * step(x, 0.9);
		vec3 tone = ton * (0.60 + 0.10 * barb + 0.35 * m) * mix(1.0, 0.45, smoothstep(0.35, 0.95, x));
		float on = max(vane * (1.0 - slit), shaft);
		light = (mix(tone, vec3(0.96, 0.92, 0.80), shaft * 0.8) + ton * band(abs(p.y) - wide, 0.08) * vane * 0.5) * on * (1.0 - t * t);
		dark = on * (1.0 - t * t);
	} else if (k == 16) { // Gök bir an açılır: ufuktan yükselen şafak demetleri
		vec2 q = vec2(p.x, 1.0 - UV.y * 1.0);
		float far = length(vec2(q.x, q.y * 1.15));
		float b = atan(q.y, q.x);
		float beam = pow(texture(gurultu, vec2(b * 0.75 + d.z, 0.4)).r, 2.0) * 2.4;
		float open = smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(0.45, 1.0, t));
		light = (ton * beam * smoothstep(1.0, 0.1, far) * 0.34 + mix(ton, vec3(1.0, 0.92, 0.7), 0.4) * smoothstep(0.35, 0.0, far) * 0.28) * open * smoothstep(0.0, 0.08, q.y) * smoothstep(1.0, 0.75, abs(p.x));
	} else if (k == 17) { // Ana kanadı: omuzdan yelpazelenen iki sıra tüy
		vec2 q = vec2(UV.x, 1.0 - UV.y);
		float far = length(q);
		float b = atan(q.y, q.x) / 1.5708;
		float feather = abs(fract(b * 7.0) - 0.5) * 2.0;
		float end = 0.96 - 0.10 * feather * feather;
		float row = step(far, 0.55 - 0.05 * feather);
		float vane = smoothstep(end, end - 0.03, far) * smoothstep(0.08, 0.2, far);
		float barb = 0.75 + 0.25 * sin(far * 60.0 + feather * 9.0);
		float line = smoothstep(0.75, 1.0, feather) + band(far - (0.55 - 0.05 * feather), 0.03) + band(far - end, 0.035);
		light = ton * vane * (0.16 + 0.18 * barb * (1.0 - row * 0.4) + 0.55 * line) * (1.0 - t);
		dark = vane * 0.30 * (1.0 - t);
	} else if (k == 18) { // Göçen kuşun hayali, üstten: kanat çırptıkça daralır, dirseği öne, ucu geriye
		float x = abs(p.x) / (0.66 + 0.30 * cos(t * 6.2832));
		float bend = x < 0.42 ? -0.42 * x : -0.176 + 0.75 * (x - 0.42);
		float chord = 0.17 * pow(max(1.0 - x, 0.0), 0.55);
		float wing = smoothstep(chord, chord * 0.55, abs(p.y - bend + 0.02)) * step(x, 1.0);
		float body = smoothstep(1.0, 0.7, length(vec2(p.x / 0.085, (p.y - 0.06) / 0.34)));
		float neck = smoothstep(1.0, 0.6, length(vec2(p.x / 0.045, (p.y + 0.42) / 0.26)));
		float tail = step(0.32, p.y) * step(p.y, 0.62) * smoothstep(0.03, 0.0, abs(p.x) - (p.y - 0.30) * 0.45);
		float on = max(max(wing * 0.85, body), max(neck, tail * 0.7));
		light = mix(ton * 0.75, vec3(0.9, 0.95, 1.0), 0.35 * body + 0.35 * wing * smoothstep(0.3, 1.0, x)) * on * 0.7 + ton * pow(max(1.0 - r, 0.0), 2.0) * 0.10;
		dark = on * 0.45;
	} else if (k == 19) { // Pençe damgası: üç ön parmak, bir arka tırnak
		float toe = band(p.x, 0.10) * step(-0.85, p.y) * step(p.y, 0.25);
		for (int s = -1; s <= 1; s += 2) {
			vec2 q = p - vec2(0.0, 0.2);
			float along = dot(q, normalize(vec2(float(s) * 0.75, -0.8)));
			float side = abs(dot(q, normalize(vec2(0.8, float(s) * 0.75))));
			toe = max(toe, smoothstep(0.11, 0.02, side) * step(0.0, along) * step(along, 0.95));
		}
		toe = max(toe, band(p.x, 0.08) * step(0.2, p.y) * step(p.y, 0.62));
		float rim = band(r - 0.93, 0.05) * smoothstep(0.35, 0.55, n);
		dark = clamp(toe * smoothstep(0.25, 0.5, m + 0.2) + rim, 0.0, 1.0) * (1.0 - t * t);
		light = ton * dark;
	} else if (k == 20) {
		dark = smoothstep(1.0, 0.15, r) * 0.5;
	} else if (k == 21) { // Kapalı ocak: kemerli ağız, iki kanat kapı, ortada saklanan kor
		vec2 q = p * vec2(1.35, 1.35) - vec2(0.0, 0.08);
		float arch = band(length(vec2(q.x, min(q.y, 0.0))) - 0.55, 0.075) * step(q.y, 0.5);
		float base = band(q.y - 0.5, 0.06) * step(abs(q.x), 0.75);
		float leaf = band(q.x, 0.035) * step(-0.52, q.y) * step(q.y, 0.5);
		float pane = max(band(abs(abs(q.x) - 0.27) - 0.14, 0.03) * step(abs(q.y - 0.12), 0.3), band(abs(q.y - 0.12) - 0.3, 0.03) * step(abs(abs(q.x) - 0.27), 0.15));
		float rim = band(r - 0.93, 0.045) + band(r - 0.82, 0.02);
		float ink = clamp(max(max(arch, base), max(leaf, pane)) + rim, 0.0, 1.0) * smoothstep(0.18, 0.42, m + 0.12);
		float ember = smoothstep(0.16, 0.0, length(q - vec2(0.0, 0.08)));
		light = (ton * ink + vec3(1.0, 0.5, 0.2) * ember) * (1.0 - t * t);
		dark = ink * 0.5 * (1.0 - t * t);
	} else if (k == 22) { // Kapaktan dökülen kış: köke yakın ışıklı, uca doğru açılıp dağılan sis ve kırağı
		float open = mix(0.10, 0.96, pow(UV.x, 0.8));
		float side = abs(p.y) / open;
		float f1 = texture(gurultu, vec2(UV.x * 0.5 - t, p.y / open * 0.28 + d.z)).r;
		float f2 = texture(gurultu, vec2(UV.x * 1.3 - t * 2.1, p.y / open * 0.7 + 0.4)).r;
		float fog = smoothstep(1.0, 0.35, side) * smoothstep(1.0, 0.7, UV.x) * smoothstep(0.0, 0.07, UV.x) * smoothstep(0.25, 0.75, f1 * 0.7 + f2 * 0.5);
		float hair = smoothstep(0.62, 0.8, f2) * smoothstep(1.0, 0.6, side);
		light = ton * fog * (0.5 + 0.35 * (1.0 - UV.x)) + vec3(0.9, 0.97, 1.0) * hair * 0.5 * smoothstep(1.0, 0.8, UV.x) + vec3(1.0, 0.8, 0.45) * smoothstep(0.22, 0.0, length(vec2(UV.x, p.y * 0.35)));
		dark = fog * 0.22;
	} else if (k == 23) { // Emaye siper: yuvarlak köşeli kapı; yüzünden bir parlaklık geçer
		vec2 q = abs(p) - vec2(0.62, 0.72) + 0.2;
		float box = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - 0.2;
		float edge = band(box, 0.05);
		float inn = smoothstep(0.02, -0.05, box);
		float shine = band(fract(p.x * 0.28 + p.y * 0.42 - t) - 0.5, 0.13);
		float frost = smoothstep(-0.32, 0.0, box) * smoothstep(0.42, 0.66, m + 0.12);
		light = ton * (edge * 0.9 + inn * 0.10) + vec3(1.0, 0.98, 0.92) * inn * shine * 0.55 + vec3(0.8, 0.94, 1.0) * inn * frost * 0.45;
		dark = inn * 0.14 + edge * 0.3;
	} else if (k == 24) { // Kar: üç derinlikte eğik yağan taneler
		float snow = 0.0;
		for (int s = 0; s < 3; s++) {
			vec2 g = UV * (15.0 + 8.0 * float(s)) + vec2(d.z * 7.0 + t * (3.0 + 2.0 * float(s)), -t * (19.0 - 4.0 * float(s)));
			vec2 c = floor(g);
			float h = fract(sin(dot(c, vec2(12.99, 78.23))) * 43758.5);
			vec2 o = vec2(0.3 + 0.4 * h, 0.3 + 0.4 * fract(h * 7.3));
			snow += smoothstep(0.17, 0.03, length(fract(g) - o)) * step(0.45, h) * (1.0 - 0.22 * float(s));
		}
		light = mix(ton, vec3(1.0), 0.6) * snow * smoothstep(1.0, 0.55, r) * 0.85;
	} else if (k == 40) { // Kazılmış çukur: kenarı kabarık, uzak duvarında kök ve taş katmanları, dibi serin karanlık
		vec2 q = abs(p) - vec2(0.80, 0.80) + 0.34;
		float torn = (texture(gurultu, UV * 0.55 + d.z).r - 0.5) * 0.20;
		float open = smoothstep(0.0, 0.3, t);
		float hole = length(max(q, vec2(0.0))) - 0.34 + torn + (1.0 - open) * 0.9;
		vec2 f = abs(p - vec2(0.0, 0.36)) - vec2(0.72, 0.62) + 0.3;
		float base = length(max(f, vec2(0.0))) - 0.3 + torn;
		float inside = smoothstep(0.03, -0.03, hole);
		float wall = inside * smoothstep(-0.05, 0.04, base);
		float deep = clamp((p.y + 0.84) / 0.62, 0.0, 1.0);
		float layer = texture(gurultu, vec2(UV.x * 1.4 + d.z, p.y * 1.9)).r;
		float root = band(fract(p.x * 2.3 + (layer - 0.5) * 0.9 + d.z) - 0.5, 0.05) * smoothstep(0.75, 0.2, deep);
		vec3 earth = mix(vec3(0.30, 0.19, 0.10), vec3(0.10, 0.065, 0.045), deep) * (0.55 + 0.9 * layer);
		earth = mix(earth, vec3(0.42, 0.30, 0.17), root * 0.7);
		float glow = smoothstep(0.75, 0.0, length(p - vec2(0.0, 0.32)));
		light = earth * wall + ton * glow * inside * (1.0 - wall) * 0.16;
		light = mix(light, vec3(0.17, 0.115, 0.07) * (0.5 + m), band(hole - 0.01, 0.10) * open);
		dark = max(inside, band(hole - 0.02, 0.09) * 0.8 * open);
	} else if (k == 41) { // Tuz çemberi: iki avuçta dökülmüş taneli çizgi, içeri doğru tek tük tane
		float g1 = texture(gurultu, p * 3.1 + d.z).r;
		float g2 = texture(gurultu, p * 7.3 - d.z).r;
		float drawn = step(fract(a / 6.2832 + 0.25), t * 1.02);
		float wob = 0.93 + 0.025 * sin(a * 5.0 + d.z * 9.0) + 0.012 * sin(a * 13.0);
		float line = band(r - wob, 0.055) * smoothstep(0.30, 0.52, g2 * 0.6 + g1 * 0.5) + band(r - wob, 0.022);
		float loose = smoothstep(0.70, 0.78, g2) * smoothstep(0.55, 0.9, r) * step(r, 1.0) * 0.8;
		float shine = pow(max(sin(a * 2.0 - TIME * 1.3), 0.0), 12.0) * band(r - wob, 0.09);
		float grain = clamp(line + loose, 0.0, 1.0) * drawn;
		light = vec3(0.80, 0.84, 0.92) * grain * 0.85 + ton * shine * drawn * 0.9 + ton * smoothstep(0.6, 0.93, r) * step(r, wob) * 0.05;
		dark = grain * 0.85;
	} else if (k == 50) { // Kadran: on iki çizgi, on ikisi kırmızı; iki ibre, silik iç çember
		float h = fract(a / 6.2832 + 0.25);
		float tick12 = band(fract(h * 12.0 + 0.5) - 0.5, 0.09) * smoothstep(0.70, 0.73, r) * smoothstep(0.90, 0.87, r);
		float tick60 = band(fract(h * 60.0 + 0.5) - 0.5, 0.22) * smoothstep(0.82, 0.84, r) * smoothstep(0.90, 0.88, r);
		float rim = band(r - 0.95, 0.035) + band(r - 0.62, 0.012) * 0.5;
		float g = t * 6.2832;
		vec2 w = vec2(sin(g), -cos(g));
		float along = dot(p, w);
		float hand = band(dot(p, vec2(-w.y, w.x)), 0.035 * smoothstep(0.86, 0.2, along) + 0.012) * step(-0.12, along) * step(along, 0.86);
		vec2 v = vec2(sin(g / 12.0 - 0.02), -cos(g / 12.0 - 0.02));
		float al2 = dot(p, v);
		float hour = band(dot(p, vec2(-v.y, v.x)), 0.06 * smoothstep(0.55, 0.3, al2) + 0.015) * step(-0.08, al2) * step(al2, 0.55);
		float worn = 0.55 + 0.6 * m;
		float marks = clamp(tick12 + tick60 * 0.5 + rim, 0.0, 1.0) * worn;
		vec3 noon = mix(ton, vec3(1.0, 0.25, 0.18), step(abs(h - 0.5) , 0.0) + smoothstep(0.03, 0.02, min(h, 1.0 - h)) * tick12);
		light = noon * marks + mix(ton, vec3(1.0), 0.6) * (hand + hour) + ton * smoothstep(0.95, 0.2, r) * 0.07;
		dark = clamp(marks * 0.55 + (hand + hour) * 0.8 + smoothstep(0.96, 0.9, r) * 0.22, 0.0, 1.0);
	} else if (k == 51) { // Işıktan dişli
		float tooth = smoothstep(0.35, 0.55, abs(fract((a / 6.2832 + t) * 16.0) - 0.5) * 2.0);
		float edge = mix(0.94, 0.83, tooth);
		float body = band(r - edge, 0.035) + band(r - 0.70, 0.02) * 0.6;
		float spoke = band(abs(sin((a + t * 6.2832) * 3.0)) * r, 0.035) * step(r, 0.68) * step(0.2, r) * 0.5;
		light = ton * (body + spoke) * (0.5 + 0.7 * n) + ton * smoothstep(edge, 0.3, r) * 0.05;
		dark = clamp(body + spoke, 0.0, 1.0) * 0.35;
	} else if (k == 52) { // Ağır akan an: merkeze doğru zor ilerleyen halkalar, asılı duran zerreler
		float in_ = smoothstep(1.0, 0.94, r);
		float flow = texture(gurultu, p * 0.35 + d.z + vec2(TIME * 0.012, 0.0)).r;
		float wave = band(fract(r * 3.0 + TIME * 0.10 + flow * 0.35) - 0.5, 0.10) * smoothstep(0.1, 0.6, r);
		vec2 c = p * 6.0; vec2 cell = floor(c); float hash = fract(sin(dot(cell, vec2(12.99, 78.23)) + d.z * 40.0) * 43758.5);
		vec2 o = fract(c) - vec2(0.3 + 0.4 * hash, 0.3 + 0.4 * fract(hash * 7.3));
		float mote = smoothstep(0.10, 0.02, length(o)) * step(0.55, hash) * (0.6 + 0.4 * sin(TIME * 0.7 + hash * 30.0));
		light = (ton * (wave * 0.34 + band(r - 0.965, 0.03) * 0.9 * (0.5 + n) + 0.05) + mix(ton, vec3(1.0), 0.6) * mote) * in_;
		dark = in_ * 0.20;
	} else if (k == 53) { // İki uçlu ibrenin ardındaki dilim
		float g = a - t * 6.2832;
		float back = min(fract(g / 6.2832), fract(g / 6.2832 + 0.5));
		float body = smoothstep(0.20, 0.0, back) * smoothstep(1.0, 0.95, r) * smoothstep(0.22, 0.4, r);
		float hair = texture(gurultu, vec2(r * 1.6, back * 1.3 + d.z)).r;
		light = ton * body * (0.18 + 0.75 * smoothstep(0.4, 0.75, hair)) + vec3(1.0) * smoothstep(0.018, 0.0, back) * body * 0.7;
		dark = body * 0.35;
	} else if (k == 54) { // Geri sarılan halkalar: dıştan içe, dönerek
		float turn = band(fract(r * 2.2 + a / 6.2832 + t * 2.6) - 0.5, 0.13) * smoothstep(1.0, 0.7, r) * smoothstep(0.05, 0.3, r);
		light = ton * turn * (0.5 + 0.8 * n) * sin(clamp(t, 0.0, 1.0) * 3.1416) * 1.3 + ton * smoothstep(0.35, 0.0, r) * (1.0 - t) * 0.5;
		dark = turn * 0.3 * (1.0 - t);
	} else { // Sicim / pranga
		float loop = band(r - 0.72 - 0.05 * sin(a * 9.0), 0.09);
		dark = loop;
		light = ton * loop * (0.6 + 0.5 * sin(a * 26.0));
	}
	ALBEDO = light * d.w;
	ALPHA = clamp(dark, 0.0, 1.0) * d.w;
}
