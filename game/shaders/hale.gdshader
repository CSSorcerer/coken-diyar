shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;
// Fenerin sıcak, titreyen halesi; hep kameraya bakar.
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float d = clamp(1.0 - length(UV - 0.5) * 2.0, 0.0, 1.0);
	float flicker = 0.92 + 0.08 * sin(TIME * 9.0) * sin(TIME * 5.3 + 1.0);
	ALBEDO = mix(vec3(1.0, 0.36, 0.08), vec3(1.0, 0.82, 0.5), d * d * d);
	ALPHA = (d * d * 0.42 + pow(d, 9.0) * 0.9) * flicker;
}
