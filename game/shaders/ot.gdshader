shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled;
// Rüzgârda sallanan, kahraman geçerken yatan ot. UV.y: kökten uca.
global uniform vec3 kahraman_yer;
global uniform vec4 olay_dalga; // Yayılan hava dalgası: x, z, yarıçap, güç (fx/stage.gd).
varying float tip;
varying vec3 tone;
void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	tip = UV.y;
	tone = COLOR.rgb;
	float wave = sin(TIME * 1.7 + root.x * 0.6 + root.z * 0.4) * 0.09 + sin(TIME * 4.1 + root.x * 2.0) * 0.025;
	vec2 away = root.xz - kahraman_yer.xz;
	float press = smoothstep(1.1, 0.2, length(away));
	vec2 lean = vec2(wave, wave * 0.4) + normalize(away + 0.001) * press * 0.4;
	vec2 blow = root.xz - olay_dalga.xy;
	float ring = smoothstep(1.6, 0.0, abs(length(blow) - olay_dalga.z)) * olay_dalga.w;
	lean += normalize(blow + 0.001) * ring * 0.55;
	press = max(press, ring * 0.6);
	vec3 moved = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	moved.xz += lean * tip * tip;
	moved.y -= press * 0.2 * tip;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(moved, 1.0)).xyz;
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	ALBEDO = mix(tone * 0.18, tone, tip);
	EMISSION = tone * tip * tip * 0.10;
}
