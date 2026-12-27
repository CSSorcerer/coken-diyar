shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Bölgenin ışık huzmesi: yumuşak kenarlı, içinde yavaş oynayan şeritler.
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform float guc = 0.16;
uniform vec3 renk : source_color;
varying float kendi;
void vertex() { kendi = fract(MODEL_MATRIX[3].x * 0.37); }
void fragment() {
	float side = smoothstep(0.0, 0.35, UV.x) * smoothstep(1.0, 0.65, UV.x);
	float tall = smoothstep(0.0, 0.25, UV.y) * smoothstep(1.0, 0.55, UV.y);
	float line = 0.45 + 0.9 * texture(gurultu, vec2(UV.x * 0.7 + TIME * 0.006, kendi)).r;
	ALBEDO = renk;
	ALPHA = side * tall * line * guc;
}
