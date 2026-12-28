extends Node3D
## Gece ışığı, sis, kahramanın feneri, yakındaki fenerler (en çok 4) ve müzik seçimi.

const LAMPS := 4
const Settings := preload("res://game/scripts/core/settings.gd")
const AutoQuality := preload("res://game/scripts/fx/auto_quality.gd")

var main: Node3D
var _hero_lamp := OmniLight3D.new()
var _lamps: Array[OmniLight3D] = []
var _lit: Array = [] ## Işık verilen fenerler; yıkımda titrer, devrilir, söner.
var _color := Color.WHITE ## Bölge fenerinin rengi; mektup mantarı kendi rengini taşır (`renk`).
var _wait := 0.0
var _painted: Node3D ## Şu an görünen bölge.
var _theme: Dictionary
var _stage: Node3D ## Olaylar (stage.gd): fenerin parlaması ve kısılması.

## Fener ışığı asadaki fenerin kemiğini izler.
func follow_lantern(stage: Node3D) -> void:
	_stage = stage
	stage.lamp = _hero_lamp

func setup(main_node: Node3D) -> void:
	main = main_node
	var env: Environment = (main.get_node("Ortam") as WorldEnvironment).environment
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_hero_lamp.light_color = Color("ffd36b")
	_hero_lamp.omni_range = 8.5
	add_child(_hero_lamp)
	for n in LAMPS:
		var lamp := OmniLight3D.new()
		add_child(lamp)
		_lamps.append(lamp)
	add_child(AutoQuality.new())
	add_to_group("goruntu")
	_look(main.town.current_floor().painted)

## Bölgenin ışığı ve sisi (data/gorunum.json).
func _look(painted: Node3D) -> void:
	_painted = painted
	_lit = []
	_theme = painted.theme
	var env: Environment = (main.get_node("Ortam") as WorldEnvironment).environment
	var fog: Dictionary = _theme["sis"]
	env.background_color = Color(_theme["gok"]["alt"] as String)
	env.ambient_light_color = Color(_theme["ortam"]["renk"] as String)
	env.ambient_light_energy = _theme["ortam"]["guc"]
	env.fog_light_color = Color(fog["renk"] as String)
	env.fog_density = fog["yogun"]
	env.fog_depth_begin = fog["bas"]
	env.fog_depth_end = fog["son"]
	var moon: DirectionalLight3D = main.get_node("Isik")
	moon.rotation_degrees = Vector3(_theme["ay"]["aci"][0], _theme["ay"]["aci"][1], 0)
	moon.light_color = Color(_theme["ay"]["renk"] as String)
	for lamp in _lamps:
		_color = Color(_theme["fener"]["renk"] as String)
		lamp.light_color = _color
		lamp.omni_range = _theme["fener"]["menzil"]
		lamp.light_energy = _theme["fener"]["guc"]
	RenderingServer.global_shader_parameter_set("bolge_kenar", Color(_theme["kenar_renk"] as String))
	RenderingServer.global_shader_parameter_set("bolge_derin", Color(_theme["derin_renk"] as String))
	apply_quality()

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
	moon.light_energy = (0.75 if level < 1 else 0.24) * float(_theme["ay"]["guc"])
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
	_light_hero()
	if main.town.current_floor().painted != _painted:
		_look(main.town.current_floor().painted)
		_wait = 0.0
	for n in _lit.size():
		_lamps[n].position = _lit[n]["yer"]
		_lamps[n].light_color = _lit[n].get("renk", _color)
		_lamps[n].light_energy = float(_theme["fener"]["guc"]) * float(_lit[n]["guc"])
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.25
	_place_lamps()
	Audio.music(_mood())

## Işık fenerin camından gelir; biraz yukarıda durur ki kahramanın kendisi de aydınlansın. Salınınca gölge de salınır.
func _light_hero() -> void:
	var rig: Node3D = main.player.get_node("Model")
	_hero_lamp.position = (main.player.position + Vector3(0, 2.7, 0.7)).lerp(rig.lantern_at() + Vector3(0, 0.8, 0.35), 0.6)
	var clock := Time.get_ticks_msec() * 0.001
	var flicker := sin(clock * 11.0) * 0.06 + sin(clock * 27.0 + sin(clock * 5.0)) * 0.035
	var boost := 0.0
	if _stage:
		boost = _stage.lamp_boost
		flicker -= _stage.parts["moments"].pulse * 0.55
	_hero_lamp.light_energy = maxf(float(_theme["fener"]["elde"]) + flicker + boost, 0.35)

## Işık en yakın yanan fenerlere taşınır.
func _place_lamps() -> void:
	var hero: Vector3 = main.player.position
	var near: Array = _painted.lanterns.filter(func(lamp: Dictionary) -> bool: return lamp["acik"])
	near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return hero.distance_squared_to(a["yer"]) < hero.distance_squared_to(b["yer"]))
	_lit = near.slice(0, LAMPS)
	for n in LAMPS:
		_lamps[n].visible = n < _lit.size()

func _mood() -> String:
	if main.town.inside:
		return "sakin"
	var swarm: RefCounted = main.swarm_view.swarm
	var boss: int = swarm.boss_index()
	if boss >= 0 and swarm.awake[boss]:
		return "boss"
	return "savas" if not swarm.nearest(main.player.position, 9.0, 1).is_empty() else "sakin"
