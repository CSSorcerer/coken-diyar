shader_type canvas_item;
// Kenar kararması; can azalınca nabızla kızarır (fx/moments.gd).
uniform float nabiz = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	COLOR = vec4(mix(c.rgb, vec3(0.55, 0.02, 0.02), nabiz), min(c.a * (1.0 + nabiz * 0.35), 1.0));
}
