shader_type canvas_item;
render_mode unshaded;
// Son kat (fx/graphics_view.gd): renk sapması, FXAA, keskinlik, alan derinliği, hareket bulanıklığı, gren. Kapalı işin örneği alınmaz.
uniform sampler2D ekran : hint_screen_texture, filter_linear, repeat_disable;
uniform bool yumusat = false;
uniform float keskin = 0.0;
uniform float odak = 0.0; // En büyük bulanıklık (720 satırda piksel)
uniform float hareket = 0.0;
uniform vec2 yon = vec2(0.0); // Kameranın bir karelik yolu (ekran boyuna göre)
uniform float gren = 0.0;
uniform float sapma = 0.0;
const vec3 GOZ = vec3(0.299, 0.587, 0.114);

vec3 oku(vec2 uv, vec2 kay) {
	if (sapma <= 0.0) return texture(ekran, uv).rgb;
	return vec3(texture(ekran, uv + kay).r, texture(ekran, uv).g, texture(ekran, uv - kay).b);
}

vec3 fxaa(vec2 uv, vec2 px, vec3 m) {
	float sb = dot(texture(ekran, uv + vec2(-1.0, -1.0) * px).rgb, GOZ);
	float sg = dot(texture(ekran, uv + vec2(1.0, -1.0) * px).rgb, GOZ);
	float gb = dot(texture(ekran, uv + vec2(-1.0, 1.0) * px).rgb, GOZ);
	float gg = dot(texture(ekran, uv + vec2(1.0, 1.0) * px).rgb, GOZ);
	float o = dot(m, GOZ);
	float az = min(o, min(min(sb, sg), min(gb, gg)));
	float cok = max(o, max(max(sb, sg), max(gb, gg)));
	if (cok - az < max(0.04, cok * 0.125)) return m;
	vec2 d = vec2(-((sb + sg) - (gb + gg)), (sb + gb) - (sg + gg));
	float az_yol = max((sb + sg + gb + gg) * 0.03125, 0.0078);
	d = clamp(d / (min(abs(d.x), abs(d.y)) + az_yol), vec2(-8.0), vec2(8.0)) * px;
	vec3 a = 0.5 * (texture(ekran, uv - d / 6.0).rgb + texture(ekran, uv + d / 6.0).rgb);
	vec3 b = a * 0.5 + 0.25 * (texture(ekran, uv - d * 0.5).rgb + texture(ekran, uv + d * 0.5).rgb);
	float l = dot(b, GOZ);
	return (l < az || l > cok) ? a : b;
}

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE;
	vec2 uv = SCREEN_UV;
	vec2 orta = uv - 0.5;
	vec2 kay = orta * dot(orta, orta) * sapma * 0.012;
	vec3 c = oku(uv, kay);
	if (yumusat && sapma <= 0.0) c = fxaa(uv, px, c);
	if (keskin > 0.0) {
		vec3 u = texture(ekran, uv + vec2(0.0, -px.y)).rgb;
		vec3 a = texture(ekran, uv + vec2(0.0, px.y)).rgb;
		vec3 s = texture(ekran, uv + vec2(-px.x, 0.0)).rgb;
		vec3 g = texture(ekran, uv + vec2(px.x, 0.0)).rgb;
		vec3 az = min(c, min(min(u, a), min(s, g)));
		vec3 cok = max(c, max(max(u, a), max(s, g)));
		vec3 w = sqrt(clamp(min(az, 1.0 - cok) / max(cok, vec3(0.004)), 0.0, 1.0)) * -mix(0.05, 0.19, keskin);
		c = clamp(((u + a + s + g) * w + c) / (1.0 + 4.0 * w), az - 0.06 * keskin, cok + 0.06 * keskin);
	}
	if (hareket > 0.0) { // Kahraman ortada net kalır.
		vec2 v = yon * vec2(px.x / px.y, 1.0) * hareket * smoothstep(0.06, 0.30, length(orta * vec2(px.y / px.x, 1.0)));
		if (length(v / px) > 0.75) {
			float zar = fract(52.9829 * fract(dot(FRAGCOORD.xy, vec2(0.0671, 0.00584)))) - 0.5;
			vec3 t = c;
			for (int k = 0; k < 8; k++) t += texture(ekran, uv + v * ((float(k) + 0.5 + zar) / 8.0 - 0.5)).rgb;
			c = t / 9.0;
		}
	}
	if (odak > 0.0) { // Sabit eğik kamerada uzaklık ekranın satırıdır: en üst ve en alt şerit yumuşar, dövüşün yeri hep nettir.
		float r = odak * max(smoothstep(0.24, 0.0, uv.y), 0.6 * smoothstep(0.90, 1.0, uv.y)) / (720.0 * px.y);
		if (r > 0.3) {
			vec3 t = c;
			float top = 1.0;
			for (int k = 1; k < 20; k++) {
				float f = sqrt(float(k) / 20.0) * r;
				float a = float(k) * 2.39996;
				vec3 o = texture(ekran, uv + vec2(cos(a), sin(a)) * f * px).rgb;
				float pay = 1.0 + 2.5 * dot(o, o); // Parlak nokta ışık topağı olur.
				t += o * pay;
				top += pay;
			}
			c = mix(c, t / top, smoothstep(0.3, 1.0, r));
		}
	}
	if (gren > 0.0) {
		float z = fract(sin(dot(floor(FRAGCOORD.xy * max(720.0 * px.y, 0.5)) + fract(TIME * 7.13) * 91.7, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
		c += z * gren * (1.0 - 0.6 * dot(c, GOZ));
	}
	COLOR = vec4(c, 1.0);
}
