shader_type canvas_item;
// Zaman durdu (GDD 17 `durus`): renkler çekilir, kenarlar kararır, ortada ulağın sıcaklığı kalır. Yalnız iki saniye ekranda durur.
uniform sampler2D ekran : hint_screen_texture, filter_linear;

void fragment() {
	vec3 c = texture(ekran, SCREEN_UV).rgb;
	float g = dot(c, vec3(0.32, 0.52, 0.16));
	float uzak = smoothstep(0.10, 0.42, distance(SCREEN_UV, vec2(0.5, 0.52)));
	vec3 soluk = pow(vec3(g), vec3(0.88)) * vec3(0.92, 0.92, 1.06);
	COLOR = vec4(mix(c, soluk, (0.45 + 0.5 * uzak)) * (1.0 - 0.25 * uzak), COLOR.a);
}
