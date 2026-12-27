// Kemik pozları dokudan okunur (pose_bank.gd): satır = kare, kemik başına 3 nokta. Canavarların hepsi tek çizimde kendi pozunda durur.
uniform highp sampler2D pozlar : filter_nearest, repeat_disable;

mat4 kemik(int b, int kare) {
	return mat4(texelFetch(pozlar, ivec2(b * 3, kare), 0), texelFetch(pozlar, ivec2(b * 3 + 1, kare), 0), texelFetch(pozlar, ivec2(b * 3 + 2, kare), 0), vec4(0.0, 0.0, 0.0, 1.0));
}

mat4 poz(ivec2 b, float w, float kare) {
	int k = int(kare);
	float f = kare - float(k);
	return (kemik(b.x, k) * w + kemik(b.y, k) * (1.0 - w)) * (1.0 - f) + (kemik(b.x, k + 1) * w + kemik(b.y, k + 1) * (1.0 - w)) * f;
}

// uv2: x = iki kemiğin sırası, y = ilkinin ağırlığı. an: önceki kare, şimdiki kare, geçiş, ışık.
void poz_ver(vec2 uv2, vec4 an, inout vec3 v, inout vec3 n, inout vec3 t) {
	int ikili = int(uv2.x + 0.5);
	ivec2 b = ivec2(ikili / 32, ikili % 32);
	mat4 m = poz(b, uv2.y, an.y);
	if (an.z < 0.99) {
		m = m * an.z + poz(b, uv2.y, an.x) * (1.0 - an.z);
	}
	v = (vec4(v, 1.0) * m).xyz;
	n = normalize((vec4(n, 0.0) * m).xyz);
	t = normalize((vec4(t, 0.0) * m).xyz);
}
