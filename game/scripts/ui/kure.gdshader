shader_type canvas_item;
// Can ve mana küresi: tek çizimde iki küre. Köşe rengi: r doluluk, g tür (0 can, 1 mana), b çalkantı, a: canda çatlak, kaynakta borç (Saatçi'nin dakikası).
// TEXTURE: R akan leke, G cam çatlağı, B kabarcık lekesi (tools/arayuz/atlas.py: glass).
// Sağ kürenin üç tonu sınıfın kaynağına göredir (CHR `kaynak.renk`); verilmezse mananın mavisi.
uniform vec3 kaynak_derin = vec3(0.01, 0.03, 0.16);
uniform vec3 kaynak_govde = vec3(0.05, 0.15, 0.50);
uniform vec3 kaynak_sicak = vec3(0.36, 0.68, 1.0);
varying vec4 orb;

void vertex() {
	orb = COLOR;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float inside = 1.0 - smoothstep(0.965, 1.0, r);
	float z = sqrt(max(1.0 - r * r, 0.0));
	float slosh = orb.b;
	float t = TIME + orb.g * 7.0;
	// Yüzey: durgunken nefes alır, vurulunca yana yatar.
	float wave = sin(p.x * 5.0 + t * 2.1) * 0.018 + sin(p.x * 9.0 - t * 3.0) * 0.010;
	wave = wave * (1.0 + slosh * 4.0) + p.x * sin(t * 8.5) * slosh * 0.30;
	float surface = 1.0 - 2.0 * orb.r;
	float depth = p.y - surface - wave;
	float rim_back = depth + 0.085 * z;
	// Camdan bakınca akıntı merkezde büyür.
	vec2 q = p * (0.42 + 0.16 * r);
	float flow = texture(TEXTURE, q + vec2(t * 0.021, -t * 0.045)).r;
	float swirl = texture(TEXTURE, q * 1.7 + vec2(flow * 0.35 - t * 0.03, t * 0.03)).r;
	vec3 deep = mix(vec3(0.13, 0.005, 0.02), kaynak_derin, orb.g);
	vec3 body = mix(vec3(0.50, 0.03, 0.045), kaynak_govde, orb.g);
	vec3 hot = mix(vec3(0.98, 0.34, 0.16), kaynak_sicak, orb.g);
	float heat = smoothstep(0.30, 0.78, flow * 0.55 + swirl * 0.55);
	vec3 liquid = mix(deep, body, 0.12 + 0.80 * z * (0.30 + 0.85 * heat));
	liquid += hot * pow(max(heat, 0.0), 4.0) * 0.38 * z;
	// Kabarcıklar yükselir, yüzeyde patlar.
	vec2 cell = vec2(p.x * 5.0 + sin(p.y * 6.0 + t) * 0.25, p.y * 3.4 + t * (0.55 + 0.25 * orb.g));
	vec2 id = floor(cell);
	float seed = fract(sin(dot(id, vec2(12.99, 78.23)) + orb.g) * 43758.5);
	float bubble = length(fract(cell) - vec2(0.3 + 0.4 * seed, 0.5)) / (0.10 + 0.13 * seed);
	liquid += hot * (smoothstep(1.0, 0.8, bubble) - 0.75 * smoothstep(0.8, 0.45, bubble)) * step(0.87 - slosh * 0.4, seed) * 0.34 * z;
	liquid += hot * smoothstep(0.075, 0.0, abs(depth)) * 0.65;
	// Az kalınca kalp gibi atar ve kararır.
	float low = smoothstep(0.32, 0.12, orb.r);
	float beat = pow(0.5 + 0.5 * sin(TIME * 5.2), 6.0);
	liquid *= mix(1.0, 0.62 + 0.75 * beat, low * (1.0 - orb.g));
	vec3 empty = mix(vec3(0.035, 0.03, 0.055), vec3(0.11, 0.10, 0.16), smoothstep(0.55, 1.0, r)) + body * 0.10 * low * beat;
	vec3 col = mix(empty, liquid, smoothstep(-0.012, 0.012, depth));
	float top = smoothstep(0.0, 0.02, rim_back) * (1.0 - smoothstep(-0.012, 0.012, depth));
	col = mix(col, mix(body, hot, 0.35 + 0.3 * swirl), top * 0.85);
	// Cam: koyu kenar, pencere ışığı, alttan fener yansıması.
	col *= 0.35 + 0.65 * smoothstep(1.02, 0.62, r);
	float shine = smoothstep(0.24, 0.0, length((p - vec2(-0.40, -0.50)) * mat2(vec2(0.80, 0.60), vec2(-0.9, 1.2))));
	col += vec3(0.95, 0.92, 1.0) * shine * 0.55;
	col += vec3(1.0, 0.72, 0.38) * smoothstep(0.17, 0.0, abs(r - 0.86)) * smoothstep(0.35, 1.0, dot(normalize(p + 1e-4), normalize(vec2(0.55, 0.8)))) * 0.42;
	// Çatlak: can azaldıkça merkezden kenara yürür.
	float owed = orb.a * orb.g;
	float broken = orb.a * (1.0 - orb.g);
	float line = texture(TEXTURE, UV).g;
	float reach = sqrt(broken) * 0.85;
	float crack = (1.0 - smoothstep(0.02, 0.07, line)) * step(length(UV - vec2(0.62, 0.36)), reach) * step(0.01, broken);
	col = mix(col, vec3(0.93, 0.90, 0.98), crack * 0.75);
	col *= 1.0 - 0.6 * (1.0 - smoothstep(0.07, 0.16, line)) * step(length(UV - vec2(0.62, 0.36)), reach) * step(0.01, broken) * (1.0 - crack);
	// Borç: camın içinde kırmızı kenar. On ikiden saat yönünde dolar, tam tur en büyük borçtur; dakika çentikleri sönük kalır.
	float turn = fract(atan(p.x, -p.y) / 6.2831853);
	float edge = smoothstep(0.74, 0.80, r) * (1.0 - smoothstep(0.93, 0.97, r));
	float notch = 0.55 + 0.45 * smoothstep(0.10, 0.22, abs(fract(turn * 30.0) - 0.5) * 2.0);
	float due = step(turn, owed) * step(0.001, owed);
	float pulse = 0.75 + 0.25 * sin(TIME * 6.2831853); // Saniyede bir.
	col = mix(col, vec3(0.95, 0.10, 0.07) * pulse * notch, edge * due);
	col += vec3(0.55, 0.03, 0.03) * smoothstep(0.35, 0.80, r) * (1.0 - edge) * min(owed * 3.0, 1.0) * 0.45 * pulse;
	COLOR = vec4(col, inside);
}
