shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
// Ayak altındaki yumuşak koyuluk: gölge kapalıyken de herkes yere basar.
void fragment() {
	ALBEDO = vec3(0.01, 0.012, 0.03);
	ALPHA = smoothstep(0.5, 0.05, length(UV - 0.5)) * 0.62;
}
