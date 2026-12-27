extends Node3D
## Gece ışığı, sis, kahramanın feneri, yakındaki fenerler (en çok 4) ve müzik seçimi.

const SKY := Color("0f0e20")
const WARM := Color("ffd36b")
const LAMPS := 4

var main: Node3D
var _hero_lamp := OmniLight3D.new()
var _lamps: Array[OmniLight3D] = []
var _wait := 0.0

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

func _process(delta: float) -> void:
	if main == null:
		return
	_hero_lamp.position = main.player.position + Vector3(0, 2.6, 0.6)
	# Alev titremesi.
	_hero_lamp.light_energy = 1.6 + sin(Time.get_ticks_msec() * 0.011) * 0.06
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.25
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
			_lamps[n].position = near[n].position + Vector3(0, 1.9, 0)

func _mood() -> String:
	if main.town.inside:
		return "sakin"
	var swarm: RefCounted = main.swarm_view.swarm
	var boss: int = swarm.boss_index()
	if boss >= 0 and swarm.awake[boss]:
		return "boss"
	return "savas" if not swarm.nearest(main.player.position, 9.0, 1).is_empty() else "sakin"
