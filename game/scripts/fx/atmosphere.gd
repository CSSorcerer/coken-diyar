extends Node3D
## Gece ışığı, sis, kahramanın feneri, yakındaki fenerler (en çok 4) ve müzik seçimi.

const SKY := Color("0f0e20")
const WARM := Color("ffd36b")
const LAMPS := 4
const Settings := preload("res://game/scripts/core/settings.gd")
const AutoQuality := preload("res://game/scripts/fx/auto_quality.gd")

var main: Node3D
var _hero_lamp := OmniLight3D.new()
var _lamps: Array[OmniLight3D] = []
var _wait := 0.0
var _painted := false
var _glow := 1.6
var _dark := {} ## Eski görünümün ışık ayarı; boyanmış bölgeden çıkınca geri konur.

func setup(main_node: Node3D) -> void:
	main = main_node
	var env: Environment = (main.get_node("Ortam") as WorldEnvironment).environment
	env.background_color = SKY
	env.ambient_light_color = Color(0.42, 0.46, 0.75)
	env.ambient_light_energy = 0.75
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = SKY
	env.fog_density = 0.95
	env.fog_depth_begin = 17.0
	env.fog_depth_end = 34.0
	var moon: DirectionalLight3D = main.get_node("Isik")
	moon.light_color = Color(0.62, 0.7, 1.0)
	moon.light_energy = 0.75
	_hero_lamp.light_color = WARM
	_hero_lamp.omni_range = 8.5
	_hero_lamp.light_energy = 1.6
	add_child(_hero_lamp)
	for n in LAMPS:
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(1.0, 0.68, 0.34)
		lamp.omni_range = 6.0
		lamp.light_energy = 2.0
		add_child(lamp)
		_lamps.append(lamp)

	add_child(AutoQuality.new())
	add_to_group("goruntu")
	apply_quality()

## Boyanmış bölgenin ışığı: arkadan vuran soğuk ay, sisli derinlik, sıcak fener.
func look(painted: bool) -> void:
	var env: Environment = (main.get_node("Ortam") as WorldEnvironment).environment
	var moon: DirectionalLight3D = main.get_node("Isik")
	var bright := {
		"ambient_light_color": Color(0.24, 0.42, 0.58), "ambient_light_energy": 0.55, "fog_light_color": Color("16263c"),
		"fog_density": 0.9, "fog_depth_begin": 19.0, "fog_depth_end": 52.0, "tonemap_mode": Environment.TONE_MAPPER_FILMIC,
	}
	if _dark.is_empty():
		for key: String in bright:
			_dark[key] = env.get(key)
		_dark["ay"] = moon.transform
	for key: String in bright:
		env.set(key, bright[key] if painted else _dark[key])
	moon.transform = _dark["ay"]
	if painted:
		moon.rotation_degrees = Vector3(-42, -148, 0)
	moon.light_color = Color(0.45, 0.72, 1.0) if painted else Color(0.62, 0.7, 1.0)
	for lamp in _lamps:
		lamp.omni_range = 7.5 if painted else 6.0
		lamp.light_energy = 4.0 if painted else 2.0
		lamp.light_color = Color(1.0, 0.56, 0.22) if painted else Color(1.0, 0.68, 0.34)
	_glow = 2.6 if painted else 1.6
	main.camera.offset = main.camera.LOW if painted else main.camera.OFFSET
	main.get_node("Oyuncu/Model").wear("MDL_025" if painted else "MDL_001")
	main.swarm_view.dress(painted)

## Ayarlardan görüntü kalitesi: gölge, kenar yumuşatma, parlama, 3B çözünürlük.
func apply_quality() -> void:
	var level := Settings.quality()
	var moon: DirectionalLight3D = main.get_node("Isik")
	moon.shadow_enabled = level >= 1
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if level < 2 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	moon.directional_shadow_max_distance = 42.0
	moon.shadow_opacity = 0.9
	moon.shadow_bias = 0.12
	moon.shadow_normal_bias = 2.5
	# Gölgeli ışık ayrı geçişte eklenir ve daha parlak çıkar; gece havası bozulmasın.
	moon.light_energy = 0.75 if level < 1 else 0.24
	var env: Environment = (main.get_node("Ortam") as WorldEnvironment).environment
	env.glow_enabled = level >= 1
	env.glow_intensity = 0.7
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 0.9
	var view := get_viewport()
	view.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][level]
	view.scaling_3d_scale = Settings.values["cozunurluk"] * AutoQuality.scale

func _process(delta: float) -> void:
	if main == null:
		return
	_hero_lamp.position = main.player.position + Vector3(0, 2.6, 0.6)
	# Alev titremesi.
	_hero_lamp.light_energy = _glow + sin(Time.get_ticks_msec() * 0.011) * 0.06
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.25
	var painted: bool = not main.town.inside and main.room.painted != null
	if painted != _painted:
		_painted = painted
		look(painted)
		main.camera.follow(main.player)
	_place_lamps()
	Audio.music(_mood())

func _place_lamps() -> void:
	var decor: Node3D = main.player.ground.decor
	var near: Array = decor.lanterns.filter(func(node: Node3D) -> bool: return node.visible)
	near.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		return a.position.distance_squared_to(main.player.position) < b.position.distance_squared_to(main.player.position))
	for n in LAMPS:
		_lamps[n].visible = n < near.size()
		if n < near.size():
			_lamps[n].position = near[n].position + (near[n].basis * Vector3(0.62, 2.1, 0) if near[n].has_meta("boyali") else Vector3(0, 1.9, 0))

func _mood() -> String:
	if main.town.inside:
		return "sakin"
	var swarm: RefCounted = main.swarm_view.swarm
	var boss: int = swarm.boss_index()
	if boss >= 0 and swarm.awake[boss]:
		return "boss"
	return "savas" if not swarm.nearest(main.player.position, 9.0, 1).is_empty() else "sakin"
