shader_type canvas_item;
// Kenar kararması; can azalınca nabızla kızarır (fx/moments.gd).
global uniform float kenar_karart; // Ayar: Vignette (core/graphics.gd); düşük canın nabzı onunla kısılmaz.
uniform float nabiz = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	COLOR = vec4(mix(c.rgb, vec3(0.55, 0.02, 0.02), nabiz), min(c.a * mix(kenar_karart, 1.35, nabiz), 1.0));
}
