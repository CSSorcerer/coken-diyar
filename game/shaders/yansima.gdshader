shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, depth_test_disabled, shadows_disabled, cull_disabled, fog_disabled;
// Yerdeki ıslaklık: taşların arasında duran ince su, çevreyi (ekrandaki görüntüden) ve fenerleri yansıtır. Yalnız zemin düzleminde.
global uniform vec4 bolge_kenar : source_color;
global uniform vec4 olay_dalga;
uniform sampler2D derinlik : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D ekran : hint_screen_texture, source_color, filter_linear, repeat_disable;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform vec4 yer[7];
uniform vec4 isik[7];
uniform vec3 gok : source_color;
uniform float islak = 0.5;
uniform int adim = 14; // 0: yalnız fenerlerin parıltısı
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }

vec3 bakis(mat4 ters, vec2 uv, float d) {
	vec4 v = ters * vec4(uv * 2.0 - 1.0, d * 2.0 - 1.0, 1.0);
	return v.xyz / v.w;
}

void fragment() {
	vec3 v = bakis(INV_PROJECTION_MATRIX, SCREEN_UV, texture(derinlik, SCREEN_UV).r);
	vec3 p = (INV_VIEW_MATRIX * vec4(v, 1.0)).xyz;
	float duz = smoothstep(-0.16, -0.05, p.y) * smoothstep(0.13, 0.07, p.y);
	if (duz <= 0.0) discard;
	// Mahzende su, adımın şıpırdadığı yerdedir (fx/steps.gd _puddle).
	float cukur = sin(p.x * 0.83 + 2.0) + sin(p.z * 0.71 + p.x * 0.4);
	float n = texture(gurultu, p.xz * 0.09).r * 0.65 + texture(gurultu, p.xz * 0.31 + 0.4).r * 0.35;
	float su = smoothstep(0.0, 0.22, (cukur - mix(1.75, 0.35, islak)) * 0.25 + (n - 0.47) * 1.5) * duz;
	if (su <= 0.01) discard;
	vec2 kip = vec2(texture(gurultu, p.xz * 0.45 + TIME * 0.021).r, texture(gurultu, p.zx * 0.45 - TIME * 0.017).r) - 0.5;
	vec2 halka = p.xz - olay_dalga.xy;
	kip += normalize(halka + 0.001) * sin((length(halka) - olay_dalga.z) * 9.0) * smoothstep(1.4, 0.0, abs(length(halka) - olay_dalga.z)) * min(olay_dalga.w, 1.0) * 0.5;
	vec3 yuz = normalize(vec3(kip.x * 0.10, 1.0, kip.y * 0.10));
	vec3 goz = normalize(p - INV_VIEW_MATRIX[3].xyz);
	vec3 r = reflect(goz, yuz);
	vec3 gorunen = mix(gok * 0.10, mix(gok, bolge_kenar.rgb, 0.4) * 0.55, smoothstep(0.35, 0.75, texture(gurultu, (p.xz + r.xz * 6.0) * 0.035 + TIME * 0.004).r)); // Bulutlu gök
	if (adim > 0) {
		vec3 yol = normalize((VIEW_MATRIX * vec4(r, 0.0)).xyz);
		float boy = 7.0 / float(adim);
		float t = boy * 0.9;
		for (int k = 0; k < adim; k++) {
			vec3 q = v + yol * t;
			vec4 c = PROJECTION_MATRIX * vec4(q, 1.0);
			vec2 uv = c.xy / c.w * 0.5 + 0.5;
			if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) break;
			float on = bakis(INV_PROJECTION_MATRIX, uv, texture(derinlik, uv).r).z - q.z;
			if (on > 0.0 && on < boy * 1.6 + 0.25) {
				float az = t - boy, cok = t; // Değdiği yer ikiye bölerek bulunur: basamak ve benek kalmaz.
				for (int j = 0; j < 5; j++) {
					float o = (az + cok) * 0.5;
					vec3 m = v + yol * o;
					vec4 w = PROJECTION_MATRIX * vec4(m, 1.0);
					vec2 yuv = w.xy / w.w * 0.5 + 0.5;
					if (bakis(INV_PROJECTION_MATRIX, yuv, texture(derinlik, yuv).r).z > m.z) { cok = o; uv = yuv; } else az = o;
				}
				float kenar = smoothstep(0.0, 0.08, min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y)));
				// Işın ince bir parçanın arkasından geçtiyse oradaki renk yansıma değildir: kırık şerit ve benek yerine gök görünür.
				vec3 son = v + yol * cok;
				float guven = 1.0 - smoothstep(0.06, 0.30, abs(bakis(INV_PROJECTION_MATRIX, uv, texture(derinlik, uv).r).z - son.z));
				vec2 pay = (0.6 + cok) * 1.2 / VIEWPORT_SIZE; // Uzaklaştıkça dağılan su görüntüsü
				vec3 renk = texture(ekran, uv).rgb * 0.36 + (texture(ekran, uv + pay).rgb + texture(ekran, uv - pay).rgb + texture(ekran, uv + vec2(pay.x, -pay.y)).rgb + texture(ekran, uv + vec2(-pay.x, pay.y)).rgb) * 0.16;
				gorunen = mix(gorunen, renk * 1.7, guven * kenar * (1.0 - t / 9.0));
				break;
			}
			t += boy;
		}
	}
	vec3 parilti = vec3(0.0);
	for (int k = 0; k < 7; k++) { // Alevin sudaki uzayan parıltısı
		if (isik[k].a <= 0.01) continue;
		vec3 l = yer[k].xyz - p;
		float u = length(l);
		float s = max(dot(r, l / u), 0.0);
		parilti += isik[k].rgb * min(isik[k].a, 4.0) * (pow(s, 160.0) * 0.34 + pow(s, 26.0) * 0.08) * smoothstep(yer[k].w * 1.4, 0.5, u);
	}
	float ayna = 0.45 + 0.55 * pow(1.0 - clamp(-goz.y, 0.0, 1.0), 2.0);
	float kiyi = smoothstep(0.0, 0.5, su) * (1.0 - smoothstep(0.5, 1.0, su)); // Su kenarında ince ışık
	ALBEDO = (gorunen * ayna * 1.5 + parilti + bolge_kenar.rgb * kiyi * 0.10) * su;
	ALPHA = su * 0.60; // Altındaki taş koyulaşır ama görünür.
}
