shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Akan sis tabakası. Yerdeki sis kahramanın çevresinden akar, hava dalgasıyla açılır.
global uniform vec3 kahraman_yer;
global uniform vec4 olay_dalga;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform vec3 renk : source_color;
uniform float guc = 0.5;
uniform float olcek = 0.03;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float acik = 1.0;
	vec2 yer = w.xz;
	if (w.y > 0.0) {
		vec2 k = w.xz - kahraman_yer.xz;
		float yakin = exp(-dot(k, k) * 0.35);
		yer += vec2(-k.y, k.x) * yakin * 1.6; // Çevresinde döner.
		acik = 1.0 - 0.75 * yakin;
		acik *= 1.0 - 0.85 * smoothstep(1.2, 0.0, abs(length(w.xz - olay_dalga.xy) - olay_dalga.z)) * min(olay_dalga.w, 1.0);
	}
	float a = texture(gurultu, yer * olcek + vec2(TIME * 0.008, TIME * 0.003)).r;
	float b = texture(gurultu, yer * olcek * 2.3 - vec2(TIME * 0.011, 0.0)).r;
	float edge = smoothstep(0.5, 0.25, length(UV - 0.5));
	ALBEDO = renk;
	ALPHA = smoothstep(0.38, 0.75, a * 0.65 + b * 0.35) * guc * edge * acik;
}
