extends Node3D
## Olay sahnesi (T-F06, GDD 15): her olayın beş katmanını kuran parçaları ve ortak araçları tutar.
## Yalnız görüntü ve ses isteği üretir; hasara, süreye ve ganimete dokunmaz. Kasabada da sahada da çalışır.

signal sounded(event: String) ## Ses isteği; hangi ses olduğu sounds.gd'de.
signal shaken(strength: float)

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const Graphics := preload("res://game/scripts/core/graphics.gd")
const PARTS := ["steps", "hits", "bolts", "deaths", "skill_fx", "dash_fx", "loot_fx", "moments", "wildlife", "land_fx", "trait_fx", "final_fx", "last_scene", "found"]
const LIGHTS := 2 ## Olay ışığı; fenerlerle birlikte 6'yı geçmez (GDD 08).

var main: Node3D
var cfg: Dictionary ## data/olay.json
var wreck: Node3D ## Yıkım (wreck/ruin.gd): parça, toz ve yanık ondan istenir.
var sprites := Sprites.new()
var parts := {} ## Ad -> olay parçası.
var rng := RandomNumberGenerator.new()
var lamp_out := 0.0 ## 1: kahraman öldü, fenerin ışığı çekilir.
var lamp_boost := 0.0 ## Kahramanın fenerine eklenen parlaklık; olay geçince söner.
var lamp: OmniLight3D ## Kahramanın feneri (atmosphere.gd).
var _lights: Array[OmniLight3D] = []
var _later: Array[Dictionary] = []
var _wave := {"at": Vector3.ZERO, "t": 1.0, "life": 1.0, "wide": 1.0, "power": 0.0}
var _floor: Node3D
var _falling := {} ## Düşmekte olan karolar: izi silinenler.

func setup(main_node: Node3D, ruin: Node3D) -> void:
	main = main_node
	wreck = ruin
	cfg = JSON.parse_string(FileAccess.get_file_as_string("res://data/olay.json"))
	add_child(sprites)
	wreck.debris.guests = sprites
	for n in LIGHTS:
		var light := OmniLight3D.new()
		light.visible = false
		light.omni_attenuation = 1.3
		add_child(light)
		_lights.append(light)
	for part: String in PARTS:
		var script := load("res://game/scripts/fx/%s.gd" % part) as GDScript
		parts[part] = script.new()
		parts[part].s = self
	apply_quality()
	for part: String in PARTS:
		parts[part].start()
	add_to_group("goruntu")
	add_to_group("olay_sahnesi") # Yıkım buradan mektup savurur (wreck/collapse_brass.gd).

func apply_quality() -> void:
	var level: int = Graphics.level("parca")
	sprites.setup(cfg["sinir"], level, int(wreck.cfg["sinir"]["ucan"][level]))

func ground() -> Node3D:
	return main.town.current_floor()

func hero() -> Vector3:
	return main.player.position

func field() -> bool:
	return not main.town.inside

## Bölge ya da kasaba değişti: eskinin izi kalmaz.
func _enter() -> void:
	_floor = ground().painted
	sprites.clear()
	_later.clear()
	_falling.clear()
	_wave["t"] = _wave["life"]
	for light in _lights:
		light.visible = false
	var theme: Dictionary = _floor.theme
	var air := Color(theme["ortam"]["renk"] as String)
	sprites.ambient(air * (float(theme["ortam"]["guc"]) * 0.75))
	for part: String in PARTS:
		if parts[part].has_method("enter"):
			parts[part].enter()

func _process(delta: float) -> void:
	tick(delta)

func tick(delta: float) -> void:
	if ground().painted != _floor:
		_enter()
	sprites.rival = wreck.debris if wreck.alive and field() else null
	sprites.begin(delta)
	for n in range(_later.size() - 1, -1, -1):
		_later[n]["wait"] -= delta
		if _later[n]["wait"] <= 0.0:
			var job: Dictionary = _later.pop_at(n)
			(job["do"] as Callable).call()
	for part: String in PARTS:
		parts[part].tick(delta)
	sprites.finish()
	lamp_boost = move_toward(lamp_boost, 0.0, delta * 5.0)
	for light in _lights:
		if light.visible:
			light.light_energy = move_toward(light.light_energy, 0.0, delta * float(light.get_meta("sonme")))
			light.visible = light.light_energy > 0.01
	_drop_marks()
	_blow(delta)
	if lamp_out > 0.0:
		lamp.light_energy = move_toward(lamp.light_energy, 0.5, delta * 0.9)

## Düşen karonun izleri onunla gider.
func _drop_marks() -> void:
	var tiles := ground()
	for i: int in _falling.keys():
		if tiles.grid.state[i] != tiles.TileGrid.DUSUYOR:
			_falling.erase(i)
	for i: int in tiles.grid.active:
		if tiles.grid.state[i] == tiles.TileGrid.DUSUYOR and not _falling.has(i):
			_falling[i] = true
			sprites.lose(tiles.tile_center(i), tiles.tile_size * 0.5)

# --- Ortak araçlar ---

func later(time: float, action: Callable) -> void:
	_later.append({"wait": time, "do": action})

## Kısa ışık: en sönük olay ışığı buraya taşınır.
func flash(at: Vector3, color: Color, energy: float, time: float, wide := 5.0) -> void:
	var pick := _lights[0]
	for light in _lights:
		if not light.visible or light.light_energy < pick.light_energy:
			pick = light
	if pick.visible and pick.light_energy > energy:
		return
	pick.visible = true
	pick.position = at
	pick.light_color = color
	pick.light_energy = energy
	pick.omni_range = wide
	pick.set_meta("sonme", energy / maxf(time, 0.02))

## Yayılan hava dalgası: ot yatar, alev eğilir, sis açılır (gölgelendiriciler `olay_dalga`yı okur).
func gust(at: Vector3, wide: float, power: float, life := 0.7) -> void:
	_wave = {"at": at, "t": 0.0, "life": life, "wide": wide, "power": power}
	parts["wildlife"].scare(at, wide)

func _blow(delta: float) -> void:
	_wave["t"] = minf(_wave["t"] + delta, _wave["life"])
	var t: float = _wave["t"] / _wave["life"]
	var at: Vector3 = _wave["at"]
	RenderingServer.global_shader_parameter_set("olay_dalga", Vector4(at.x, at.z, maxf(sqrt(t) * _wave["wide"], 0.01), _wave["power"] * (1.0 - t)))

func puff(at: Vector3, count: int, wide: float, alpha := 0.35, tone := Color(0, 0, 0, 0), way := Vector3.ZERO) -> void:
	var color := tone if tone.a > 0.0 else dust_tone()
	for n in count:
		var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * (n + rng.randf()) / count) * wide * rng.randf_range(0.5, 1.2)
		sprites.fly(Sprites.MIST + rng.randi_range(0, 1), Sprites.FACE, at + out * 0.12 + Vector3(0, 0.12, 0), out + way + Vector3(0, rng.randf_range(0.2, 0.7), 0), rng.randf_range(0.5, 1.0), wide * 0.5, wide * rng.randf_range(1.1, 1.7), Color(color, alpha * rng.randf_range(0.7, 1.0)), 0.0, 0.0, 2.6, rng.randf_range(-0.8, 0.8))

func dust_tone() -> Color:
	var theme: Dictionary = ground().painted.theme
	return Color(theme["yikim"]["toz"] as String).lightened(0.15) if theme.has("yikim") else Color("b8a184")

func standing(at: Vector3) -> bool:
	var tiles := ground()
	return absf(at.x) < tiles.grid.width * tiles.tile_size * 0.5 and absf(at.z) < tiles.grid.height * tiles.tile_size * 0.5 and tiles.is_walkable(at)

## Kameradan uzaktaki olay boşuna çizilmesin.
func seen(at: Vector3, far := 15.0) -> bool:
	return Vector2(at.x - hero().x, at.z - hero().z).length() < far

func say(event: String) -> void:
	sounded.emit(event)
