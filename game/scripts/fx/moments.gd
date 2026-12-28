extends RefCounted
## Kahramanın anları (GDD 15): seviye, iksir, yara, düşük can, ölüm ve uyanış, dönüş kapısı, geçit taşı, merdiven.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const RED := Color(1.0, 0.25, 0.18) ## Kırmızı yalnız kahramanın (GDD 08).
const BLUE := Color(0.35, 0.62, 1.0)
const GOLD := Color(1.0, 0.74, 0.38)

var fell := false ## Son ölümden beri uyanılmadı.

signal pulsed(amount: float) ## Düşük canın nabzı (0-1): arayüz de kullanabilir.

var s: Node3D
var pulse := 0.0
var _edge := ShaderMaterial.new() ## Ekran kenarının kararması (map/air.gd kurar).
var _beat := 0.0
var _belt := []
var _near := ""
var _portal := {} ## Kapanan dönüş kapısı.
var _inside := true
var _first := true
var _draft := 0.0

func start() -> void:
	_edge.shader = load("res://game/shaders/karart.gdshader")
	var hero: Node3D = s.main.player
	hero.health.hurt.connect(_hurt)
	hero.health.died.connect(_died)
	s.main.hero.leveled.connect(_level)
	_belt = s.main.inventory.belt.duplicate()

func tick(delta: float) -> void:
	_drink()
	_low(delta)
	_ways(delta)
	_near = s.main.town.near
	_inside = s.main.town.inside

func _hero(up := 0.0) -> Vector3:
	return s.hero() + Vector3(0, up, 0)

# --- Seviye: yemin yere çizilir, işaretler yükselir, arma açılır ---

func _level() -> void:
	var out: Sprites = s.sprites
	out.mark(Sprites.SIGIL, _hero(), 1.6, 2.4, Color(GOLD, 1.0), 0.0, 1.0, 2.0)
	out.mark(Sprites.RING, _hero(), 0.8, 0.8, Color(GOLD, 1.0), 0.0, 1.0, 8.0)
	out.fly(Sprites.BEAM, Sprites.STAND, _hero(), Vector3.ZERO, 1.1, 2.0, 5.5, Color(GOLD, 0.8), 1.0)
	s.later(0.25, func() -> void:
		out.fly(Sprites.CREST, Sprites.FACE, _hero(2.7), Vector3(0, 0.5, 0), 2.0, 1.2, 2.4, Color(GOLD, 1.0), 1.0, 0.0, 0.8, 0.0, 0.0)
		out.fly(Sprites.RAYS, Sprites.FACE, _hero(2.7), Vector3(0, 0.5, 0), 1.6, 1.4, 3.6, Color(GOLD, 0.6), 1.0, 0.0, 0.8, 0.5))
	for n in 12:
		var a := n * TAU / 12.0
		s.later(n * 0.04, func() -> void:
			out.fly(Sprites.RUNE + n % 2, Sprites.FACE, _hero(0.2) + Vector3(cos(a), 0, sin(a)) * 1.1, Vector3(-sin(a) * 0.9, 1.9, cos(a) * 0.9), 1.3, 0.4, 0.15, Color(GOLD, 1.0), 1.0, 0.0, 0.7, 0.0, 0.0))
	s.main.player.get_node("Model").salute()
	s.lamp_boost = 4.0
	s.flash(_hero(1.8), GOLD, 6.0, 1.2, 9.0)
	s.gust(_hero(), 7.0, 0.9, 1.0)
	s.say("seviye")

# --- İksir: şişe kırığı arkaya atılır, renk gövdeyi sarar ---

func _drink() -> void:
	var belt: Array = s.main.inventory.belt
	if belt.size() < _belt.size() and s.main.player.health.hp > 0.0:
		_potion("can" if belt.count("can") < _belt.count("can") else "mana")
	if belt.size() != _belt.size():
		_belt = belt.duplicate()

func _potion(kind: String) -> void:
	var out: Sprites = s.sprites
	var tint := RED if kind == "can" else BLUE
	var back := Vector3(-s.main.player.facing.x, 0, -s.main.player.facing.y)
	out.fly(Sprites.GLASS, Sprites.TUMBLE, _hero(1.3), back * 2.2 + Vector3(0, 2.0, 0), 5.0, 0.26, 0.26, Color.WHITE, 0.0, 11.0, 0.8, 9.0)
	for n in 10:
		var a := n * 0.63
		s.later(n * 0.035, func() -> void:
			out.fly(Sprites.DROP if n % 2 == 0 else Sprites.PETAL, Sprites.FACE, _hero(0.25 + n * 0.12) + Vector3(cos(a), 0, sin(a)) * 0.6, Vector3(-sin(a) * 1.4, 1.2, cos(a) * 1.4), 0.75, 0.32, 0.08, Color(tint, 1.0), 1.0, 0.0, 1.6, 0.0, 0.0))
	out.fly(Sprites.GLOW, Sprites.FACE, _hero(1.0), Vector3.ZERO, 0.7, 1.2, 3.0, Color(tint, 0.55), 1.0)
	out.mark(Sprites.RING, _hero(), 0.5, 0.5, Color(tint, 0.8), 0.0, 1.0, 4.0)
	s.flash(_hero(1.4), tint, 2.8, 0.6, 4.5)
	s.say("iksir_" + kind)

# --- Yara ve düşük can ---

func _hurt(amount: float) -> void:
	var out: Sprites = s.sprites
	var share := clampf(amount / s.main.player.health.max_hp, 0.05, 0.6)
	out.fly(Sprites.FLASH, Sprites.FACE, _hero(1.0), Vector3.ZERO, 0.13, 0.6, 1.2 + share, Color(RED, 0.8), 1.0)
	out.burst(Sprites.CLOTH, Sprites.TUMBLE, _hero(1.0), 2 + int(share * 6.0), 2.8, 3.0, 0.22, Color(3.4, 0.55, 0.4), 0.0, 5.0, Vector3.ZERO, 1.5)
	var loose: int = Sprites.FEATHER if s.main.player.get_node("Model").body_word("iz") == "pence" else Sprites.STRAW
	out.burst(loose, Sprites.TUMBLE, _hero(1.1), 2, 2.2, 3.0, 0.24, Color.WHITE, 0.0, 6.0) # Sırttaki kolinin samanı ya da tüyü.
	s.lamp_boost = -0.9 # Fener sarsılır, ışık kısılır.
	s.say("yaralanma")

## Nabız: kenarlar kararıp kızarır, fener onunla birlikte kısılır. Çizim çağrısı eklemez.
func _low(delta: float) -> void:
	var vitals: RefCounted = s.main.player.health
	var limit: float = s.cfg["dusuk_can"]
	var danger := clampf(1.0 - vitals.hp / (vitals.max_hp * limit), 0.0, 1.0)
	if danger > 0.0:
		var before := _beat
		_beat += delta * lerpf(1.0, 1.7, danger)
		if floorf(before) != floorf(_beat):
			s.say("kalp")
			s.sprites.fly(Sprites.DROP, Sprites.FACE, _hero(0.8), Vector3(0, -0.2, 0), 0.7, 0.16, 0.1, Color(RED, 0.9), 1.0, 5.0, 1.0, 0.0, 0.0)
		var t := fmod(_beat, 1.0)
		pulse = (0.25 + 0.75 * exp(-t * 5.0) + 0.5 * exp(-absf(t - 0.28) * 14.0)) * (0.35 + 0.65 * danger)
	else:
		pulse = move_toward(pulse, 0.0, delta * 2.0)
	pulsed.emit(pulse)
	var dim: CanvasLayer = s.ground().painted._air._dim
	(dim.get_child(0) as Control).material = _edge
	_edge.set_shader_parameter("nabiz", pulse)

# --- Ölüm ve uyanış ---

func _died() -> void:
	s.lamp_out = 1.0 # Fener ağır ağır kısılır.
	s.process_mode = Node.PROCESS_MODE_ALWAYS # Oyun dursa da son mektuplar yere insin.
	var out: Sprites = s.sprites
	s.later(0.5, func() -> void: # Koli açılır: teslim edilemeyenler saçılır.
		for cell: int in [Sprites.ENVELOPE, Sprites.LETTER, Sprites.LETTER, Sprites.ENVELOPE, Sprites.PHOTO, Sprites.LETTER, Sprites.STRING]:
			out.fly(cell, Sprites.TUMBLE, _hero(0.8), Vector3(s.rng.randf_range(-2.2, 2.2), s.rng.randf_range(2.0, 3.6), s.rng.randf_range(-1.4, 1.8)), 40.0, 0.4, 0.4, Color.WHITE, 0.0, 3.2, 1.6, s.rng.randf_range(-6, 6))
		s.puff(_hero(), 6, 1.4, 0.45))
	s.later(1.3, func() -> void: # Fenerin ışığı ondan ayrılır ama sönmez.
		out.fly(Sprites.GHOST, Sprites.FACE, _hero(0.3), Vector3(0, 1.2, 0), 9.0, 0.6, 1.5, Color(GOLD, 0.9), 1.0, 0.0, 0.5, 0.15, 0.0))
	s.shaken.emit(0.3)
	s.say("olum")

## Kasabada uyanıldı (core/fall.gd): sahne silinmediği için ölümün karanlığı burada geri alınır.
func awake() -> void:
	fell = true
	s.lamp_out = 0.0
	s.process_mode = Node.PROCESS_MODE_INHERIT

## Kasabada gözünü açar: ışık toplanır, doğrulur, üstünden toz dökülür.
func _wake() -> void:
	var out: Sprites = s.sprites
	s.main.player.get_node("Model").rise()
	out.mark(Sprites.SIGIL, _hero(), 2.4, 3.2, Color(GOLD, 0.8), 0.0, 1.0, 1.15)
	for n in 14:
		var a := n * 2.4
		s.later(n * 0.07, func() -> void:
			var from := _hero(0.4) + Vector3(cos(a) * 2.6, 0, sin(a) * 2.6)
			out.fly(Sprites.SPARK, Sprites.FACE, from, (_hero(1.0) - from) * 1.5, 0.9, 0.3, 0.12, Color(GOLD, 1.0), 1.0, 0.0, 0.6, 3.0))
	s.later(1.0, func() -> void:
		s.puff(_hero(), 5, 0.9, 0.35)
		s.lamp_boost = 2.5
		s.flash(_hero(1.6), GOLD, 3.0, 1.0, 7.0))
	s.say("uyanis")

# --- Geçişler ---

## Bölge değişti: nereden geçildiyse onun izi üstündedir.
func enter() -> void:
	_portal.clear()
	var town: Node3D = s.main.town
	if fell:
		fell = false
		_first = false
		_wake()
		return
	if _first:
		_first = false
		return
	if _near == "cikis":
		_stairs()
	elif _near == "gecit" or town.return_at == Vector3.INF:
		_waypoint()
	else:
		_portal = {"at": _hero(), "t": 0.0}
		_step_out()

func _step_out() -> void:
	var out: Sprites = s.sprites
	out.mark(Sprites.RING, _hero(), 0.6, 0.7, Color(BLUE, 1.0), 0.0, 1.0, 5.0)
	for n in 6:
		out.fly(Sprites.LETTER if n % 2 else Sprites.LEAF, Sprites.TUMBLE, _hero(1.0), Vector3(s.rng.randf_range(-2, 2), 1.6, s.rng.randf_range(0.4, 2.2)), 2.6, 0.28, 0.28, Color.WHITE, 0.0, 3.0, 1.8, 6.0)
	s.flash(_hero(1.5), BLUE, 5.0, 0.8, 7.0)
	s.gust(_hero(), 5.0, 0.8)
	s.say("kapi")

func _waypoint() -> void:
	var out: Sprites = s.sprites
	out.fly(Sprites.BEAM, Sprites.STAND, _hero(), Vector3.ZERO, 1.0, 2.2, 6.0, Color(BLUE, 0.9), 1.0)
	out.mark(Sprites.SIGIL, _hero(), 3.4, 1.6, Color(BLUE, 1.0), 0.0, 1.0, 0.7)
	for n in 10:
		var a := n * 0.63
		out.fly(Sprites.RUNE + n % 2, Sprites.FACE, _hero(2.4) + Vector3(cos(a), 0, sin(a)) * 1.3, Vector3(0, -1.6 - n * 0.08, 0), 1.0, 0.42, 0.3, Color(BLUE, 1.0), 1.0, 0.0, 0.5, 0.0, 0.0)
	s.flash(_hero(1.5), BLUE, 6.0, 0.9, 8.0)
	s.gust(_hero(), 5.0, 0.8)
	s.say("gecit")

## Merdivenden inen, üstünde yukarının tozunu getirir.
func _stairs() -> void:
	s.puff(_hero(), 6, 1.2, 0.5)
	s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, _hero(2.4), 6, 1.6, 4.0, 0.16, Color(0.8, 0.8, 0.9), 0.0, 10.0)
	for n in 3:
		s.sprites.fly(Sprites.LEAF, Sprites.TUMBLE, _hero(3.0 + n * 0.5), Vector3(s.rng.randf_range(-0.5, 0.5), 0, 0.6), 5.0, 0.26, 0.26, Color.WHITE, 0.0, 0.9, 0.6, 3.0)
	s.lamp_boost = 1.2
	s.say("merdiven")

## Açık kapı bekler; taş ve merdiven yaklaşana kıpırdar.
func _ways(delta: float) -> void:
	var out: Sprites = s.sprites
	var town: Node3D = s.main.town
	if town.inside and town.return_at != Vector3.INF:
		_gate(Vector3.ZERO, 1.0)
	if not _portal.is_empty() and not town.inside:
		_portal["t"] += delta
		var left: float = 1.0 - _portal["t"] / 1.4
		if left <= 0.0:
			_portal.clear()
		else:
			_gate(_portal["at"], left)
	_draft -= delta
	if _draft > 0.0:
		return
	_draft = 0.16
	var stone: Vector3 = town.TOWN_WAYPOINT if town.inside else s.main.start_at
	if (town.inside or town._has_waypoint()) and s.hero().distance_to(stone) < 4.5:
		var a: float = s.rng.randf() * TAU
		out.fly(Sprites.RUNE + s.rng.randi_range(0, 1), Sprites.FACE, stone + Vector3(cos(a), 0.2, sin(a)) * 1.1, Vector3(-sin(a) * 0.3, 0.8, cos(a) * 0.3), 1.5, 0.26, 0.12, Color(BLUE, 0.85), 1.0, 0.0, 0.3, 0.0, 0.0)
	var down: Vector3 = s.main.exit_at
	if not town.inside and down != Vector3.INF and s.hero().distance_to(down) < 7.0: # Aşağısı soluk alır: toz ve yaprak içeri çekilir.
		var a: float = s.rng.randf() * TAU
		var from := down + Vector3(cos(a) * 2.4, 0.3, sin(a) * 2.4)
		out.fly(Sprites.MIST, Sprites.FACE, from, (down - from) * 1.1 + Vector3(0, 0.1, 0), 1.6, 0.4, 0.9, Color(s.dust_tone(), 0.2), 0.0, 0.0, 0.7, 0.5)

func _gate(at: Vector3, size: float) -> void:
	var out: Sprites = s.sprites
	var t: float = out.clock
	var middle := at + Vector3(0, 1.35, -0.5)
	out.now(Sprites.GLOW, Sprites.FACE, middle, 3.8 * size, 3.8 * size, Color(0.12, 0.3, 0.8, 0.35), 1.0)
	out.now(Sprites.PORTAL, Sprites.FACE, middle, 2.7 * size, 2.7 * size, Color(0.16, 0.36, 0.85, 0.75), 1.0, -t * 1.7)
	out.now(Sprites.PORTAL, Sprites.FACE, middle, 1.6 * size, 1.6 * size, Color(0.3, 0.6, 1.0, 0.5), 1.0, t * 2.6)
	out.now(Sprites.GLOW, Sprites.FLAT, at + Vector3(0, 0.13, 0), 3.0 * size, 3.0 * size, Color(BLUE, 0.4), 1.0)
	for n in 4:
		var a := t * 0.9 + n * PI / 2.0
		out.now(Sprites.RUNE + n % 2, Sprites.FACE, middle + Vector3(cos(a), sin(a), 0) * 1.35 * size, 0.4, 0.4, Color(BLUE.lightened(0.3), 0.9), 1.0)
