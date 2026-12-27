extends Node3D
## Bölgenin havası: gök, akan sis, ışık huzmesi, süzülen toz, koyulaşan kenarlar. Kamerayı izler.

const RAY_SPAN := 44.0 ## Huzmeler bu genişlikte sıralanır ve kahramanla birlikte ilerler.

static var noise: NoiseTexture2D ## Bütün bölgeler paylaşır; bir kez üretilir.

var theme: Dictionary
var rng := RandomNumberGenerator.new()
var _dim := CanvasLayer.new()
var _sky: MeshInstance3D
var _half := Vector2.ONE
var _fogs: Array[MeshInstance3D] = []
var _rays: MultiMesh
var _ray_spots: Array[Transform3D] = []
var _motes: Array[Node3D] = []

## `half`: bölgenin yarı boyu (m).
func setup(settings: Dictionary, half: Vector2) -> void:
	theme = settings
	_half = half
	rng.seed = 11
	_make_noise()
	_sky = _quad(Vector2(200, 112), shader("gok", theme["gok"]))
	var pit := _quad(half * 2.3, shader("ucurum", {"renk": theme["ucurum"], "duman": theme["sis"]["ton"]}))
	pit.rotation.x = -PI / 2
	pit.position.y = -6.0
	(pit.material_override as ShaderMaterial).render_priority = -1
	for layer: Array in theme["sis"]["katman"]:
		var fog := _quad(Vector2(110, 90), shader("sis", {"guc": layer[1], "olcek": layer[2], "renk": theme["sis"]["ton"]}))
		fog.rotation.x = -PI / 2
		fog.position.y = layer[0]
		_fogs.append(fog)
	if theme["huzme"]["sayi"] > 0:
		_build_rays()
	for dust: Array in theme["toz"]:
		_motes.append(_dust(dust[0], dust[1], Color(dust[2] as String), dust[3]))
	_build_vignette(theme["kararti"])

static func _make_noise() -> void:
	if noise:
		return
	noise = NoiseTexture2D.new()
	var source := FastNoiseLite.new()
	source.frequency = 0.012
	source.fractal_octaves = 4
	noise.width = 256
	noise.height = 256
	noise.seamless = true
	noise.generate_mipmaps = true
	noise.noise = source

## Metin değerler onaltılık renktir, ikili dizi yer.
static func shader(path: String, values := {}) -> ShaderMaterial:
	_make_noise()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://game/shaders/%s.gdshader" % path)
	mat.set_shader_parameter("gurultu", noise)
	for key: String in values:
		var value: Variant = values[key]
		if value is String:
			value = Color(value as String)
		elif value is Array:
			value = Vector2(value[0], value[1])
		mat.set_shader_parameter(key, value)
	return mat

func _quad(size: Vector2, mat: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

func _build_rays() -> void:
	var count: int = theme["huzme"]["sayi"]
	var quad := QuadMesh.new()
	quad.size = Vector2(1, 20)
	_rays = MultiMesh.new()
	_rays.transform_format = MultiMesh.TRANSFORM_3D
	_rays.mesh = quad
	_rays.instance_count = count
	var tilt := Basis.from_euler(Vector3(deg_to_rad(-30), 0, deg_to_rad(-32)))
	for n in count:
		var wide := Basis.from_scale(Vector3(rng.randf_range(2.0, 4.5), 1, 1))
		_ray_spots.append(Transform3D(tilt * wide, Vector3((n - count * 0.5) * RAY_SPAN / count + rng.randf_range(-1, 1), 6.5, -7.0 + rng.randf_range(-4, 5))))
	var node := MultiMeshInstance3D.new()
	node.multimesh = _rays
	node.material_override = shader("huzme", {"guc": theme["huzme"]["guc"], "renk": theme["huzme"]["renk"]})
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
	add_child(node)

## Süzülen toz ve kül: kahramanın çevresinde kalır.
func _dust(amount: int, size: float, color: Color, speed: float) -> CPUParticles3D:
	var dust := CPUParticles3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(size, size)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = color
	mesh.material = mat
	dust.mesh = mesh
	dust.amount = amount
	dust.lifetime = 7.0
	dust.preprocess = 7.0
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(12, 3, 9)
	dust.direction = Vector3(1, 0.5, 0.2)
	dust.spread = 60.0
	dust.gravity = Vector3.ZERO
	dust.initial_velocity_min = speed * 0.5
	dust.initial_velocity_max = speed
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.4, Color.WHITE)
	dust.color_ramp = fade
	add_child(dust)
	return dust

## Bakış ortada toplansın diye kenarlar koyulaşır; arayüzün altında kalır.
func _build_vignette(strength: float) -> void:
	var fall := Gradient.new()
	var ink := Color(theme["gok"]["alt"] as String).darkened(0.8)
	fall.set_color(0, Color(ink, 0.0))
	fall.set_color(1, Color(ink, strength))
	fall.set_offset(0, 0.45)
	var tex := GradientTexture2D.new()
	tex.gradient = fall
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.08, 0.5)
	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.layer = 0
	_dim.add_child(rect)
	add_child(_dim)
	visibility_changed.connect(func() -> void: _dim.visible = is_visible_in_tree())

## Gök, bölge ne kadar büyük olursa olsun aynı aralıkta kayar.
func follow(camera: Camera3D, hero: Vector3) -> void:
	_sky.global_transform = camera.global_transform.translated_local(Vector3(0, 0, -95))
	var drift := Vector2(hero.x / _half.x, hero.z / _half.y) * 11.0 + Vector2(0, 11.4)
	(_sky.material_override as ShaderMaterial).set_shader_parameter("kayma", drift)
	for fog in _fogs:
		fog.position.x = hero.x
		fog.position.z = hero.z
	for n in _ray_spots.size():
		var at := _ray_spots[n]
		at.origin.x += roundf((hero.x - at.origin.x) / RAY_SPAN) * RAY_SPAN
		at.origin.z += hero.z
		_rays.set_instance_transform(n, at)
	for node in _motes:
		node.position = hero + Vector3(0, 2.2, -1)
