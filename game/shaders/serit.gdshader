shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
// Ayıklama salonunun şeritleri tek çizimde (map/mechanics/sorting_floor.gd). Uyuyan: iki pirinç ray ve soluk lata. Uyanan: latalar akar, oklar yönü söyler.
// INSTANCE_CUSTOM: uyanıklık (0-1), akan yol (m), çökmüş pay (0-1, göz duvarından başlar), yön (-1, 0, 1). Turuncu tehlikenin, altın güvenli yerin rengidir: ikisi de burada yoktur.
uniform float boy = 22.0;
varying flat vec4 d;
void vertex() {
	d = INSTANCE_CUSTOM;
}
void fragment() {
	if (UV.y < d.z) {
		discard;
	}
	float yan = abs(UV.x * 2.0 - 1.0);
	float z = UV.y * boy;
	float ray = smoothstep(0.925, 0.94, yan) * smoothstep(0.995, 0.98, yan);
	float civi = smoothstep(0.10, 0.06, abs(fract(z) - 0.5)) * ray;
	float ic = smoothstep(0.90, 0.88, yan);
	float lata = smoothstep(0.42, 0.49, abs(fract(z * 2.0 - d.y * 2.0) - 0.5)) * ic;
	float ok_z = fract((z - d.y) * 0.5) - 0.5;
	float ok = smoothstep(0.075, 0.045, abs(ok_z + (yan * 0.32 - 0.1) * d.w)) * smoothstep(0.62, 0.56, yan) * abs(d.w) * d.x;
	vec3 renk = mix(vec3(0.012, 0.012, 0.018), vec3(0.16, 0.10, 0.035), ray);
	renk = mix(renk, vec3(0.42, 0.29, 0.10), civi);
	renk = mix(renk, vec3(0.42, 0.58, 0.62), ok);
	ALBEDO = renk;
	ALPHA = max(max(ray * 0.92, lata * (0.30 + 0.45 * d.x)), max(ok * 0.95, ic * 0.30 * d.x));
}
