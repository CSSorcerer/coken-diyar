shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
// Kameranın arkasındaki boyanmış gökyüzü: ay, hale, bulut şeritleri, uzak şehir silüeti, yıldız.
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform vec2 kayma; // Kameranın bölgedeki yeri: uzak katman yavaş kayar.
uniform vec3 alt : source_color;
uniform vec3 ust : source_color;
uniform float ay = 0.15; // Yarıçap; 0: ay yok (yeraltı).
uniform vec2 ay_yer = vec2(-0.16, 0.34);
uniform vec3 ay_renk : source_color;
uniform vec3 isilti : source_color;
uniform vec3 bulut : source_color;
uniform float yildiz = 0.45;
uniform vec3 yakin : source_color; // Uzak yıkıntı sıraları.
uniform vec3 uzak : source_color;
uniform float tan = 0.0; // Doğu ufkunun açıklığı (core/world.gd): 0 gece, 1 şafak.
uniform vec3 tan_renk : source_color = vec3(1.0);
uniform float gunes = 0.0;
uniform float acik = 0.0;
uniform vec2 dogu = vec2(0.47, 0.14); // Güneşin çıktığı yer: sağ ufuk.

float ridge(float x, float seed, float s) { return texture(gurultu, vec2(x * s + seed, seed)).r; }

void fragment() {
	vec2 p = vec2((UV.x - 0.5) * 1.78, 0.5 - UV.y);
	vec2 q = p + vec2(kayma.x, -kayma.y) * 0.0045;
	float n1 = texture(gurultu, q * vec2(0.55, 1.3) + vec2(TIME * 0.004, 0.0)).r;
	float n2 = texture(gurultu, q * vec2(1.3, 2.6) - vec2(TIME * 0.006, 0.2)).r;
	vec3 c = mix(alt, ust, smoothstep(-0.35, 0.5, p.y + (n1 - 0.5) * 0.35));
	vec2 m = q - ay_yer;
	float d = length(m);
	float cloud = smoothstep(0.42, 0.7, n1 * 0.6 + n2 * 0.4);
	float moon = smoothstep(ay, ay - 0.004, d) * step(0.001, ay);
	float face = 0.78 + 0.3 * texture(gurultu, m * 1.8 + 0.3).r - 0.25 * smoothstep(0.55, 0.62, texture(gurultu, m * 3.1).r);
	c += isilti * exp(-d * 5.0);
	c = mix(c, ay_renk * face, moon * 0.92);
	c = mix(c, bulut, cloud * (0.45 + 0.35 * moon));
	float star = step(0.9965, fract(sin(dot(floor(q * 190.0), vec2(12.99, 78.23))) * 43758.5));
	c += star * (1.0 - moon) * (1.0 - cloud) * yildiz * smoothstep(-0.1, 0.4, p.y);
	vec3 far = uzak;
	vec3 near = yakin;
	if (tan > 0.0) {
		float east = smoothstep(-0.75, 0.75, p.x); // Doğu sağdadır; batı gece kalır.
		float line = exp(-abs(q.y - 0.11 - (n1 - 0.5) * 0.10) * mix(16.0, 4.5, tan * tan)); // İnce şeritten açık göğe.
		float glow = line * east * tan;
		c = mix(c, tan_renk * (0.75 + 0.5 * n2), clamp(glow, 0.0, 0.92));
		c += tan_renk * vec3(0.9, 0.45, 0.55) * smoothstep(0.42, 0.7, n2) * east * tan * tan * exp(-abs(q.y - 0.27) * 7.0) * 0.4; // Bulutun altı kızarır.
		if (gunes > 0.0) {
			vec2 s = vec2(q.x, q.y) - dogu;
			float r = length(s);
			c += tan_renk * exp(-r * 4.2) * 0.75 * gunes;
			c = mix(c, vec3(1.0, 0.90, 0.68) * 1.25, smoothstep(0.088, 0.082, r + (n2 - 0.5) * 0.004) * gunes);
		}
		far = mix(uzak, tan_renk, 0.34 * tan * east); // Uzaktaki yıkıntı aydınlığın içinde silinir.
		near = mix(yakin, tan_renk * 0.5, 0.22 * tan * east);
	}
	c *= 1.0 + acik;
	// İki sıra uzak yıkıntı: yakını koyu, uzağı sisli.
	for (int k = 0; k < 2; k++) {
		float f = float(k);
		float x = p.x + kayma.x * (0.006 + f * 0.005);
		float cell = floor(x * (9.0 + f * 5.0));
		float r = fract(sin(cell * 91.7 + f * 13.0) * 437.5);
		float in_cell = abs(fract(x * (9.0 + f * 5.0)) - 0.5) * 2.0;
		float width = 0.35 + 0.5 * fract(r * 7.3);
		float h = 0.20 - f * 0.12 + r * 0.17 - kayma.y * 0.003;
		float spire = h + (1.0 - in_cell / width) * 0.10 * step(0.45, r);
		float body = step(in_cell, width) * smoothstep(spire + 0.003, spire, p.y);
		float hill = smoothstep(0.02, 0.0, p.y - (0.10 - f * 0.13 + ridge(x, f * 0.37, 0.4) * 0.14 - kayma.y * 0.003));
		float fade = smoothstep(-0.15 - f * 0.12, 0.30 - f * 0.12, p.y);
		c = mix(c, mix(far, near * (1.0 + (1.0 - f) * 0.7), fade), max(body, hill) * 0.9);
	}
	ALBEDO = c;
}
