shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Fenerin ve mumun sıcak, titreyen halesi; hep kameraya bakar. Boyu örneğin ölçeğidir, her biri ayrı titrer.
global uniform vec3 kahraman_yer;
global uniform vec4 olay_dalga;
varying float kendi;
varying vec2 egim; // Hava dalgasında alev yana yatar ve kısılır.
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX *= length(MODEL_MATRIX[0].xyz);
	VERTEX.z += 0.5; // Kendi direğinin arkasında kalmasın.
	vec3 yer = MODEL_MATRIX[3].xyz;
	vec2 blow = yer.xz - olay_dalga.xy;
	float ring = smoothstep(2.2, 0.0, abs(length(blow) - olay_dalga.z)) * olay_dalga.w;
	egim = vec2(normalize(blow + 0.001).x, 1.0) * ring;
	kendi = MODEL_MATRIX[3].x * 3.1 + MODEL_MATRIX[3].z * 1.7;
}
void fragment() {
	vec2 p = UV - 0.5;
	p.x += egim.x * (0.5 - UV.y) * 0.45;
	float d = clamp(1.0 - length(p) * 2.0, 0.0, 1.0);
	float flicker = 0.92 + 0.08 * sin(TIME * 9.0 + kendi) * sin(TIME * 5.3 + kendi * 1.7);
	ALBEDO = mix(vec3(1.0, 0.36, 0.08), vec3(1.0, 0.82, 0.5), d * d * d);
	if (COLOR.r < 0.98) ALBEDO = mix(COLOR.rgb * 0.7, COLOR.rgb * 1.2, d * d * d); // Kendi rengi olan ışık: mektup mantarı.
	ALPHA = (d * d * 0.42 + pow(d, 9.0) * 0.9) * flicker * (1.0 - 0.45 * egim.y);
}
