shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
// Atılmanın arkasında kalan kumaş hayali: kahramanın o anki pozu, kenarı parlak, lif lif çözülür.
#include "res://game/shaders/poz.gdshaderinc"
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying float boy;
void vertex() {
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	vec3 t = TANGENT;
	poz_ver(UV2, INSTANCE_CUSTOM, v, n, t);
	VERTEX = v;
	NORMAL = n;
	boy = v.y;
}
void fragment() {
	float kenar = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	float lif = texture(gurultu, vec2(boy * 1.6, UV.x * 2.0)).r;
	float kalan = smoothstep(1.0 - COLOR.a - 0.12, 1.0 - COLOR.a + 0.25, lif);
	ALBEDO = COLOR.rgb;
	ALPHA = (0.12 + kenar * 0.75) * COLOR.a * kalan;
}
