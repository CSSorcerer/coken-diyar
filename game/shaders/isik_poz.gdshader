shader_type spatial;
render_mode unshaded, shadows_disabled;
// Canavarın parlayan gözü ve koru; ölünce söner.
#include "res://game/shaders/poz.gdshaderinc"
uniform vec3 renk : source_color = vec3(0.24, 1.0, 0.6);
varying float guc;

void vertex() {
	guc = INSTANCE_CUSTOM.w;
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	vec3 t = TANGENT;
	poz_ver(UV2, INSTANCE_CUSTOM, v, n, t);
	VERTEX = v;
	NORMAL = n;
	TANGENT = t;
}

void fragment() {
	ALBEDO = renk * mix(0.03, 1.25, guc);
}
