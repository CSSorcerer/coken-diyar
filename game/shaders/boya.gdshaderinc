// Boyanmış yüzey: ışık dokuya pişirilmiştir; burada kabartma, ay kenar ışığı, derinlik sisi ve olay rengi eklenir.
uniform sampler2D renk : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D kabartma : hint_normal, filter_linear_mipmap;
uniform float kenar = 0.12;
uniform float parlak = 1.35;
uniform float nur = 0.0; // Kendi ışığı olan boya (Mantar Ormanı): doygun mavi ve kehribar yerler ışır; ayrı çizim istemez.
global uniform vec4 bolge_kenar : source_color; // Bölgenin kenar ışığı ve derinlik rengi (data/gorunum.json).
global uniform vec4 bolge_derin : source_color;
#ifdef PENCERE
global uniform vec3 kahraman_yer;
const mat4 NOKTA = mat4(vec4(0.03, 0.53, 0.16, 0.66), vec4(0.78, 0.28, 0.91, 0.41), vec4(0.22, 0.72, 0.09, 0.59), vec4(0.97, 0.47, 0.84, 0.34));
#endif
varying float world_y;
varying vec3 world_n;
varying vec2 world_at;

void vertex() {
#ifdef POZLU
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	vec3 t = TANGENT;
	poz_ver(UV2, INSTANCE_CUSTOM, v, n, t);
	VERTEX = v;
	NORMAL = n;
	TANGENT = t;
#endif
	world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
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
	float down = smoothstep(-0.15, -5.0, world_y);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	float back = clamp(world_n.y * 0.5 + 0.5 - world_n.z * 0.4, 0.0, 1.0);
	ALBEDO = base * (1.0 - down);
	ROUGHNESS = 1.0;
	float heat = 1.0 - COLOR.a;
	float gap = smoothstep(0.0, -0.12, world_y) * smoothstep(-6.0, -0.3, world_y);
	EMISSION = bolge_derin.rgb * down + bolge_kenar.rgb * fres * back * kenar * (1.0 - down);
	if (nur > 0.0) {
		float cold = smoothstep(0.16, 0.55, min(base.g, base.b) - base.r);
		float warm = smoothstep(0.62, 1.0, base.r - base.b * 2.0);
		float beat = 0.82 + 0.18 * sin(TIME * 0.9 + world_at.x * 0.55 + world_at.y * 0.8); // Orman ağır ağır soluk alır.
#ifdef PENCERE
		beat += 0.55 * smoothstep(3.6, 0.8, distance(world_at, kahraman_yer.xz)); // Mektup taşıyan yaklaşınca uyanır.
#endif
		EMISSION += base * nur * (cold * beat + warm * (0.94 + 0.06 * sin(TIME * 7.0 + world_at.x * 3.0))) * (1.0 - 0.7 * down);
	}
	EMISSION += COLOR.rgb / top * event * (0.25 + fres) + vec3(0.9) * step(0.95, event);
	EMISSION += vec3(1.0, 0.36, 0.06) * heat * (gap * 2.4 + 0.10);
}
