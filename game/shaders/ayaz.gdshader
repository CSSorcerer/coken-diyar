shader_type canvas_item;
// Ayaz (map/mechanics/chill.gd): soğudukça ekranın kenarından içeri uzayan kırağı dalları. Orta her zaman açık kalır.
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform float miktar = 0.0;
void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	float kenar = max(pow(p.x, 1.6), pow(p.y, 1.9));
	vec2 q = UV * vec2(1.78, 1.0);
	float n = texture(gurultu, q * 0.9).r;
	float dal = 1.0 - abs(texture(gurultu, q * 2.3 + n * 0.3).r - 0.5) * 7.0;
	float igne = 1.0 - abs(texture(gurultu, q * 5.1 - n * 0.4).r - 0.5) * 6.0;
	float esik = mix(1.25, 0.66, miktar);
	float buz = smoothstep(esik, esik + 0.42, kenar + (n - 0.5) * 0.45);
	float a = buz * (0.22 + 0.5 * clamp(dal, 0.0, 1.0) + 0.28 * clamp(igne, 0.0, 1.0)) * mix(0.55, 0.85, miktar);
	COLOR = vec4(mix(vec3(0.62, 0.80, 0.94), vec3(0.95, 0.99, 1.0), clamp(dal, 0.0, 1.0)), a);
}
