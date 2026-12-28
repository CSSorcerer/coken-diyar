shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;
// Olay resimleri (T-F06): kıvılcım, alev, iz, mektup, karga... hepsi tek çizim. Hareketi burada hesaplanır; oyun yalnız doğarken yazar (fx/sprites.gd).
// Örnek düzeni: x = ilk hız, y = (ilk boy, son boy, açı), z = (doğum anı, yerçekimi, sürtünme), yer = çıkış noktası.
// COLOR: boya ve saydamlık. INSTANCE_CUSTOM: göz + 64 x biçim (+512: altı boş), ömür (0: anlık, hep görünür), ışık mı (0-1), dönüş hızı.
global uniform vec3 kahraman_yer;
uniform sampler2D resim : source_color, filter_linear_mipmap;
uniform float an = 0.0;
uniform vec3 ortam = vec3(0.3, 0.35, 0.45);
varying flat vec4 boya;
varying flat float isikli;
const float TABAN = 0.1;

void vertex() {
	vec3 v0 = MODEL_MATRIX[0].xyz;
	vec3 boy = MODEL_MATRIX[1].xyz;
	vec3 fizik = MODEL_MATRIX[2].xyz;
	vec3 p = MODEL_MATRIX[3].xyz;
	int kod = int(INSTANCE_CUSTOM.x + 0.5);
	bool bosluk = kod >= 512;
	kod = kod % 512;
	int goz = kod % 64;
	int bicim = kod / 64;
	float omur = INSTANCE_CUSTOM.y;
	float yas = omur > 0.0 ? max(an - fizik.x, 0.0) : 0.0;
	float t = omur > 0.0 ? yas / omur : 0.0;
	float g = fizik.y;
	float k = max(fizik.z, 0.001);
	float ucus = 1e6; // Yere değme anı.
	vec3 hiz = vec3(v0.x * exp(-k * yas), v0.y - g * yas, v0.z * exp(-k * yas));
	float yatik = 0.0;
	if (g > 0.0) {
		float taban = bosluk ? -30.0 : min(TABAN, p.y);
		ucus = (v0.y + sqrt(max(v0.y * v0.y + 2.0 * g * (p.y - taban), 0.0))) / g;
		float y = p.y + v0.y * yas - 0.5 * g * yas * yas;
		if (yas > ucus) { // İki kez seker, sonra yatar.
			float u = 0.36 * max(g * ucus - v0.y, 0.0);
			float s = yas - ucus;
			float d = 2.0 * u / g;
			if (s > d) { s -= d; u *= 0.36; d = 2.0 * u / g; }
			y = s < d ? taban + u * s - 0.5 * g * s * s : taban;
			yatik = smoothstep(0.0, 0.22, yas - ucus);
		}
		p.y = y;
	} else {
		p.y += v0.y * (1.0 - exp(-k * yas)) / k - 0.5 * g * yas * yas;
	}
	float yol = min(yas, ucus + 0.18);
	p.xz += v0.xz * (1.0 - exp(-k * yol)) / k;

	float en = mix(abs(boy.x), abs(boy.y), sqrt(clamp(t, 0.0, 1.0)));
	float aci = boy.z + INSTANCE_CUSTOM.w * min(yas, ucus + 0.12);
	vec2 q = VERTEX.xy * vec2(boy.x < 0.0 ? -1.0 : 1.0, 1.0);
	vec3 sag = INV_VIEW_MATRIX[0].xyz;
	vec3 ust = INV_VIEW_MATRIX[1].xyz;
	vec3 goze = INV_VIEW_MATRIX[2].xyz;
	vec3 at;
	if (bicim == 1) { // yerde yatan
		vec2 r = mat2(vec2(cos(aci), -sin(aci)), vec2(sin(aci), cos(aci))) * q * en;
		at = p + vec3(r.x, 0.0, -r.y);
	} else if (bicim == 2) { // hız yönünde uzayan
		vec3 yon = normalize(hiz + vec3(1e-4));
		vec3 yan = normalize(cross(goze, yon));
		at = p + yon * q.x * en + yan * q.y * en + goze * 0.25;
	} else if (bicim == 3) { // dönerek uçan, düşünce yatan
		vec3 a = vec3(cos(aci), sin(aci * 1.3) * (1.0 - yatik), sin(aci));
		a = normalize(a);
		vec3 b = normalize(mix(cross(a, normalize(vec3(sin(aci * 0.7), 0.4, cos(aci * 0.9)))), vec3(-a.z, 0.0, a.x), yatik));
		at = p + (a * q.x + b * q.y) * en + vec3(0.0, 0.02, 0.0);
	} else if (bicim == 4) { // ayakta duran: en, boy
		at = p + sag * q.x * abs(boy.x) + vec3(0.0, (q.y + 0.5) * boy.y, 0.0);
	} else { // kameraya bakan
		vec2 r = mat2(vec2(cos(aci), sin(aci)), vec2(-sin(aci), cos(aci))) * q * en;
		at = p + sag * r.x + ust * r.y + goze * 0.3;
	}
	if (t >= 1.0 || en <= 0.0) at = p;
	VERTEX = at;
	MODELVIEW_MATRIX = VIEW_MATRIX;
	UV = (vec2(float(goz % 8), float(goz / 8)) + UV) / 8.0;

	isikli = INSTANCE_CUSTOM.z;
	float sonme = 1.0;
	if (omur > 0.0) {
		if (bicim == 1) sonme = smoothstep(0.0, 0.04, t) * (1.0 - t * t);
		else if (isikli > 0.5) sonme = smoothstep(0.0, 0.06, t) * (1.0 - t * t);
		else sonme = bicim == 0 ? smoothstep(0.0, 0.15, t) * (1.0 - t) : smoothstep(1.0, 0.8, t);
	}
	vec3 vuran = vec3(1.0);
	if (isikli < 0.5) // Işık değil, eşya: kahramanın feneri ve bölgenin havası boyar.
		vuran = ortam + vec3(1.0, 0.78, 0.5) * 0.85 * smoothstep(6.5, 0.5, length(p - kahraman_yer));
	boya = vec4(COLOR.rgb * vuran, COLOR.a * sonme);
}

void fragment() {
	vec4 c = texture(resim, UV);
	float a = c.a * boya.a;
	ALBEDO = c.rgb * boya.rgb * a;
	ALPHA = clamp(a, 0.0, 1.0) * (1.0 - isikli);
}
