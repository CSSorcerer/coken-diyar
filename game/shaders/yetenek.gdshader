shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Yetenek görüntüleri tek çizimde (skills/view_fx.gd). INSTANCE_CUSTOM: tür, yaş (0-1), tohum, saydamlık. COLOR: ton.
// 0 halka · 1 ışın · 2 zincir · 3 sersem yıldızları · 4 ödeme damgası · 5 yumuşak ışık · 6 hale · 7 yanan mektup · 8 buz · 9 kesik · 10 yelpaze · 11 can halkası · 12 bağ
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
	} else { // Sicim / pranga
		float loop = band(r - 0.72 - 0.05 * sin(a * 9.0), 0.09);
		dark = loop;
		light = ton * loop * (0.6 + 0.5 * sin(a * 26.0));
	}
	ALBEDO = light * d.w;
	ALPHA = clamp(dark, 0.0, 1.0) * d.w;
}
