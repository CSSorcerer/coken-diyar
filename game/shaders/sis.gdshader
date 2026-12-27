shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Akan sis tabakası.
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform vec3 renk : source_color = vec3(0.25, 0.35, 0.55);
uniform float guc = 0.5;
uniform float olcek = 0.03;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float a = texture(gurultu, w.xz * olcek + vec2(TIME * 0.008, TIME * 0.003)).r;
	float b = texture(gurultu, w.xz * olcek * 2.3 - vec2(TIME * 0.011, 0.0)).r;
	float edge = smoothstep(0.5, 0.25, length(UV - 0.5));
	ALBEDO = renk;
	ALPHA = smoothstep(0.38, 0.75, a * 0.65 + b * 0.35) * guc * edge;
}
