shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
// Bölgenin altındaki uçurum: deliklerden gök değil, içinde sis kıvrılan karanlık görünür.
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform vec3 renk : source_color;
uniform vec3 duman : source_color;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float a = texture(gurultu, w.xz * 0.045 + vec2(TIME * 0.010, TIME * 0.004)).r;
	float b = texture(gurultu, w.xz * 0.11 - vec2(TIME * 0.013, 0.0)).r;
	vec2 rim = min(UV, 1.0 - UV);
	ALBEDO = mix(renk, duman, smoothstep(0.45, 0.8, a * 0.6 + b * 0.4) * 0.28);
	ALPHA = smoothstep(0.0, 0.12, min(rim.x, rim.y)) * 0.96;
}
