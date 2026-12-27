shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
// Kameranın arkasındaki boyanmış gökyüzü: ay, hale, bulut şeritleri, uzak şehir silüeti, yıldız.
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform vec2 kayma; // Kameranın dünya konumu: uzak katman yavaş kayar.
const vec3 LOW = vec3(0.010, 0.020, 0.048);
const vec3 HIGH = vec3(0.050, 0.105, 0.185);

float ridge(float x, float seed, float s) { return texture(gurultu, vec2(x * s + seed, seed)).r; }

void fragment() {
	vec2 p = vec2((UV.x - 0.5) * 1.78, 0.5 - UV.y);
	vec2 q = p + vec2(kayma.x, -kayma.y) * 0.0045;
	float n1 = texture(gurultu, q * vec2(0.55, 1.3) + vec2(TIME * 0.004, 0.0)).r;
	float n2 = texture(gurultu, q * vec2(1.3, 2.6) - vec2(TIME * 0.006, 0.2)).r;
	vec3 c = mix(LOW, HIGH, smoothstep(-0.35, 0.5, p.y + (n1 - 0.5) * 0.35));
	vec2 m = q - vec2(-0.16, 0.34);
	float d = length(m);
	float cloud = smoothstep(0.42, 0.7, n1 * 0.6 + n2 * 0.4);
	float moon = smoothstep(0.150, 0.146, d);
	float face = 0.78 + 0.3 * texture(gurultu, m * 1.8 + 0.3).r - 0.25 * smoothstep(0.55, 0.62, texture(gurultu, m * 3.1).r);
	c += vec3(0.16, 0.25, 0.42) * exp(-d * 5.0);
	c = mix(c, vec3(0.80, 0.88, 0.96) * face, moon * 0.92);
	c = mix(c, vec3(0.10, 0.155, 0.27), cloud * (0.45 + 0.35 * moon));
	float star = step(0.9965, fract(sin(dot(floor(q * 190.0), vec2(12.99, 78.23))) * 43758.5));
	c += star * (1.0 - moon) * (1.0 - cloud) * 0.45 * smoothstep(-0.1, 0.4, p.y);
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
		c = mix(c, mix(vec3(0.075, 0.12, 0.215), vec3(0.030, 0.050, 0.105) * (1.0 + (1.0 - f) * 0.7), fade), max(body, hill) * 0.9);
	}
	ALBEDO = c;
}
