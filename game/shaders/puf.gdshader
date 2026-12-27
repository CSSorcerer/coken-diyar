shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;
// Toz, duman ve kor tek çizimde; hep kameraya bakar. INSTANCE_CUSTOM: saydamlık, tohum, kor mu (0-1), yaş (0-1).
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying flat vec4 d;
varying flat vec3 ton;
void vertex() {
	d = INSTANCE_CUSTOM;
	ton = COLOR.rgb;
	float a = d.y * 6.2832 + d.w * (d.y - 0.5) * 1.4;
	mat2 turn = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX *= length(MODEL_MATRIX[0].xyz);
	VERTEX.xy = turn * VERTEX.xy;
}
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float n = texture(gurultu, UV * 0.45 + d.y * 3.7).r;
	float cloud = smoothstep(1.0, 0.25, r) * smoothstep(0.1 + d.w * 0.3, 0.75, n * 0.8 + 0.6 * (1.0 - r));
	float spark = pow(max(1.0 - r, 0.0), 2.0) * 1.6;
	float a = mix(cloud, spark, d.z) * d.x;
	ALBEDO = ton * a * mix(0.75 + n * 0.5, 1.0, d.z);
	ALPHA = a * (1.0 - d.z);
}
