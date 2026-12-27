// Boyanmış yüzey: ışık dokuya pişirilmiştir; burada kabartma, ay kenar ışığı, derinlik sisi ve olay rengi eklenir.
uniform sampler2D renk : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D kabartma : hint_normal, filter_linear_mipmap;
uniform float kenar = 0.12;
uniform float parlak = 1.35;
uniform vec3 kenar_renk : source_color = vec3(0.55, 0.72, 1.0);
uniform vec3 derin_renk : source_color = vec3(0.035, 0.075, 0.14);
varying float world_y;
varying vec3 world_n;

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
	world_n = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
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
	EMISSION = derin_renk * down + kenar_renk * fres * back * kenar * (1.0 - down);
	EMISSION += COLOR.rgb / top * event * (0.25 + fres) + vec3(0.9) * step(0.95, event);
	EMISSION += vec3(1.0, 0.36, 0.06) * heat * (gap * 2.4 + 0.10);
}
