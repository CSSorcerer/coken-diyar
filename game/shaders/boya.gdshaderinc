// Boyanmış yüzey: ışık dokuya pişirilmiştir; burada kabartma, ay kenar ışığı, derinlik sisi ve olay rengi eklenir.
uniform sampler2D renk : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D kabartma : hint_normal, filter_linear_mipmap;
uniform float kenar = 0.12;
uniform float parlak = 1.35;
uniform float nur = 0.0; // Kendi ışığı olan boya (Mantar Ormanı): doygun mavi ve kehribar yerler ışır; ayrı çizim istemez.
#ifdef PENCERE
uniform float su_isik = 0.0; // Batık Şehir: yukarı bakan yüzlerde gezinen su ışığı.
#endif
global uniform vec4 bolge_kenar : source_color; // Bölgenin kenar ışığı ve derinlik rengi (data/gorunum.json).
global uniform vec4 bolge_derin : source_color;
#ifdef PENCERE
global uniform vec3 kahraman_yer;
const mat4 NOKTA = mat4(vec4(0.03, 0.53, 0.16, 0.66), vec4(0.78, 0.28, 0.91, 0.41), vec4(0.22, 0.72, 0.09, 0.59), vec4(0.97, 0.47, 0.84, 0.34));
#endif
#ifdef POZLU
global uniform float goz_altin; // Yeşil gözdeki altının payı (core/world.gd): varmaya yakınlık.
#endif
#ifdef ISIKLI
varying flat vec4 isik; // Parlayan köşe: rengi ve 1.
#endif
varying float world_y;
varying float boy_y; // Parçanın kendi tabanına göre: düşen karonun yalnız kesiti kor olur, üstü değil.
varying vec3 world_n;
#ifdef POZLU
varying vec3 govde; // Pozdan önceki yer: yara gövdede sabit kalır.
varying flat vec4 yara; // Geldiği yön (xy), derinlik, sıcaklık.
#endif
varying vec2 world_at;

void vertex() {
#ifdef ISIKLI
	isik = CUSTOM0;
#ifdef POZLU
	isik.rgb = pow(isik.rgb, vec3(1.8)) * mix(0.03, 1.25, INSTANCE_CUSTOM.w); // Ölünce söner.
#else
	isik.rgb = pow(isik.rgb * 1.6, vec3(2.2));
#endif
#endif
#ifdef POZLU
	govde = VERTEX;
	int kod = int(COLOR.a + 0.5);
	float yon = (float((kod / 16) % 16) + 0.5) / 16.0 * 6.28318;
	yara = vec4(sin(yon), cos(yon), float(kod / 256) / 7.0, float(kod % 16) / 15.0);
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	vec3 t = TANGENT;
	poz_ver(UV2, INSTANCE_CUSTOM, v, n, t);
	VERTEX = v;
	NORMAL = n;
	TANGENT = t;
#endif
	world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	boy_y = world_y - MODEL_MATRIX[3].y;
	world_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	world_n = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
#ifdef PENCERE
	if (world_y > 0.4) {
		vec3 hero = (VIEW_MATRIX * vec4(kahraman_yer + vec3(0.0, 0.9, 0.0), 1.0)).xyz;
		if (VERTEX.z > hero.z + 0.9) {
			float near = smoothstep(0.7, 1.7, length(VERTEX.xy * (hero.z / VERTEX.z) - hero.xy));
			ivec2 dot_at = ivec2(FRAGCOORD.xy) % 4;
			if (0.18 + near < NOKTA[dot_at.x][dot_at.y]) discard;
		}
	}
#endif
	vec3 base = texture(renk, UV).rgb * parlak;
	NORMAL_MAP = texture(kabartma, UV).rgb;
	NORMAL_MAP_DEPTH = 1.1;
	// COLOR.rgb: 1 = olduğu gibi, üstü olay rengi (şampiyon, vuruş). COLOR.a: 1 - çökme ısısı.
	float top = max(max(COLOR.r, COLOR.g), max(COLOR.b, 1.0));
	float event = clamp((top - 1.0) / 13.0, 0.0, 1.0);
	base *= mix(vec3(1.0), COLOR.rgb / top, 0.6 * step(1.01, top));
#ifdef POZLU
	const float sonme = 1.0;
#else
	float sonme = min(max(COLOR.r, max(COLOR.g, COLOR.b)), 1.0); // 1in altı: kısılan ya da sönen parça (parlak mantar).
#endif
	if (sonme < 0.99) base = mix(vec3(dot(base, vec3(0.3, 0.5, 0.2))) * 0.35, base, sonme);
	float down = smoothstep(-0.15, -5.0, world_y);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	float back = clamp(world_n.y * 0.5 + 0.5 - world_n.z * 0.4, 0.0, 1.0);
	ALBEDO = base * (1.0 - down);
	ROUGHNESS = 1.0;
#ifdef POZLU
	const float heat = 0.0;
#else
	float heat = 1.0 - COLOR.a;
#endif
	float gap = smoothstep(-0.02, -0.17, boy_y) * smoothstep(-6.0, -0.3, boy_y);
	EMISSION = bolge_derin.rgb * down + bolge_kenar.rgb * fres * back * kenar * (1.0 - down);
	if (nur > 0.0) {
		float cold = smoothstep(0.16, 0.55, min(base.g, base.b) - base.r);
		float warm = smoothstep(0.62, 1.0, base.r - base.b * 2.0);
		float beat = 0.82 + 0.18 * sin(TIME * 0.9 + world_at.x * 0.55 + world_at.y * 0.8); // Orman ağır ağır soluk alır.
#ifdef PENCERE
		beat += 0.55 * smoothstep(3.6, 0.8, distance(world_at, kahraman_yer.xz)); // Mektup taşıyan yaklaşınca uyanır.
#endif
		EMISSION += base * nur * sonme * (cold * beat + warm * (0.94 + 0.06 * sin(TIME * 7.0 + world_at.x * 3.0))) * (1.0 - 0.7 * down);
	}
#ifdef PENCERE
	if (su_isik > 0.0) {
		vec2 s = world_at * 0.7;
		vec2 q = s;
		for (int k = 0; k < 3; k++) {
			float t = TIME * 0.35 + float(k) * 2.1;
			q = s + vec2(cos(t - q.x) + sin(t + q.y), sin(t - q.y) + cos(t + q.x));
		}
		float ag = min(abs(sin(q.x * 1.1 + 0.4)), abs(sin(q.y * 1.1))); // İki eğrinin buluşan ağı
		ag = 0.75 * smoothstep(0.30, 0.0, ag) * smoothstep(0.2, 0.9, 0.5 + 0.5 * sin(world_at.x * 0.31 + sin(world_at.y * 0.23 + TIME * 0.13) * 2.0)) + 0.16 * smoothstep(0.8, 0.0, ag);
		EMISSION += (base * 0.9 + 0.02) * vec3(0.22, 1.0, 0.92) * ag * su_isik * clamp(world_n.y, 0.0, 1.0) * (1.0 - down);
	}
#endif
	EMISSION += COLOR.rgb / top * event * (0.25 + fres) + vec3(0.9) * step(0.95, event);
	EMISSION += vec3(1.0, 0.36, 0.06) * heat * (gap * 2.0 + 0.24);
#ifdef POZLU
	if (yara.z > 0.0) { // Fenerin ışığı yarada kalır: vurulan yanda parlayan çatlaklar, darbeyle derinleşir, zamanla kora döner.
		vec3 q = govde * 5.2;
		float iz = abs(sin(q.x * 1.7 + 1.4 * sin(q.y * 1.9 + q.z)) + 0.8 * sin(q.y * 2.3 + 1.2 * sin(q.z * 2.1 + q.x)));
		float yan = dot(normalize(govde.xz + 1e-4), yara.xy);
		float acik = smoothstep(0.75 - yara.z * 1.6, 1.15 - yara.z * 1.5, yan);
		float cizgi = smoothstep(0.10 + 0.16 * yara.z, 0.02, iz) * acik;
		EMISSION += mix(vec3(0.42, 0.13, 0.02), vec3(2.6, 1.7, 0.7), yara.w * yara.w) * cizgi * (0.35 + 0.65 * yara.z);
		ALBEDO *= 1.0 - 0.7 * smoothstep(0.32 + 0.2 * yara.z, 0.06, iz) * acik;
	}
#endif
#ifdef ISIKLI
	if (isik.a > 0.5) {
		ALBEDO = vec3(0.0);
		EMISSION = isik.rgb;
#ifdef POZLU
		if (goz_altin > 0.0) { // Altın benekler gözde ağır ağır yer değiştirir; payı arttıkça yeşili örter.
			float yesil = smoothstep(0.04, 0.28, isik.g - max(isik.r, isik.b * 0.9));
			vec3 q = govde * 34.0;
			float benek = 0.5 + 0.25 * (sin(q.x + 1.7 * sin(q.y * 0.8 + TIME * 0.7)) + sin(q.z + 1.3 * sin(q.x * 0.9 - TIME * 0.5) + q.y));
			EMISSION = mix(EMISSION, vec3(1.0, 0.56, 0.10) * isik.g * 1.15, smoothstep(0.84 - goz_altin, 1.0 - goz_altin, benek) * yesil);
		}
#endif
	}
#endif
}
