shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, shadows_disabled, cull_disabled, fog_disabled;
// Hacimsel ışık: fenerin ışığı havadaki pusta asılı kalır. Işının lambanın yanından geçişi tek formülle toplanır (adım atılmaz), bu yüzden ucuzdur.
// Duvarın arkasında kalan pus çizilmez: ışın, ekran derinliğinde biter.
uniform sampler2D derinlik : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform vec4 yer[7]; // yer, menzil
uniform vec4 isik[7]; // renk, güç
uniform float guc = 1.0;
uniform bool ince = true; // İki katlı pus
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
void fragment() {
	float d = texture(derinlik, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d * 2.0 - 1.0, 1.0);
	vec3 uc = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
	vec3 goz = INV_VIEW_MATRIX[3].xyz;
	float boy = min(length(uc - goz), 80.0);
	vec3 yon = normalize(uc - goz);
	vec3 toplam = vec3(0.0);
	for (int n = 0; n < 7; n++) {
		if (isik[n].a <= 0.01) continue;
		vec3 a = yer[n].xyz - goz;
		float t = dot(a, yon);
		float uzak = sqrt(max(dot(a, a) - t * t, 0.0));
		float menzil = yer[n].w * 0.8;
		if (uzak > menzil) continue;
		float h = sqrt(uzak * uzak + 0.35);
		float pay = (atan((boy - t) / h) + atan(t / h)) / h;
		vec3 p = goz + yon * clamp(t, 0.0, boy);
		float pus = texture(gurultu, p.xz * 0.055 + vec2(TIME * 0.011, p.y * 0.05 - TIME * 0.006)).r;
		if (ince) pus = pus * 0.6 + 0.4 * texture(gurultu, p.xz * 0.14 - vec2(TIME * 0.019, p.y * 0.11 + TIME * 0.008)).r;
		float s = 1.0 - uzak / menzil;
		toplam += isik[n].rgb * min(isik[n].a, 5.0) * pay * s * s * smoothstep(0.22, 0.8, pus);
	}
	toplam = 1.0 - exp(-toplam * guc * 0.034);
	toplam += (fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 255.0; // Basamak görünmesin.
	ALBEDO = max(toplam, vec3(0.0));
}
