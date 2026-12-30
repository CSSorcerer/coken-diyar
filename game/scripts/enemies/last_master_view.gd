extends RefCounted
## Son Posta Müdürü'nün yaptıklarının görüntüsü (GDD 15, 17). Kuralı değiştirmez: swarm.did'i ve kadranın olaylarını dinler; mühürlü mektubu,
## havada asılı kalanı, altın çemberi ve kadrandan kopan kolları her karede çizer. Yalnız iki kol düğümdür.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Office := preload("res://game/scripts/map/last_office.gd")
const Last := preload("res://game/scripts/enemies/last_master.gd")
const DANGER := Color(1.0, 0.42, 0.12)
const INK := Color(0.85, 0.2, 0.16) ## Damga mürekkebi.
const GOLD := Color(1.0, 0.78, 0.38)
const EYE := Color(0.3, 1.0, 0.62)
const GLASS := Color(0.75, 0.86, 0.95)
const BRASS := Color(0.95, 0.68, 0.3)

var s: Node3D ## Olay sahnesi (stage.gd).
var swarm: RefCounted
var _hands := {} ## Kolun adı -> düğüm.
var _still := 0.0 ## Duran zamanın sürdüğü an (görüntünün saati).

func start(stage: Node3D) -> void:
	s = stage
	swarm = s.main.swarm_view.swarm
	swarm.did.connect(_did)
	s.main.traps.land.did.connect(_dial)

func enter() -> void:
	for node: Node3D in _hands.values():
		node.queue_free()
	_hands.clear()

func _did(what: String, at: Vector3, data: Dictionary) -> void:
	if data.get("id", "") != "BOS_004":
		return
	var out: Sprites = s.sprites
	match what:
		"boss_sozu":
			if data["evre"] == 1: # Karşısındakini tanır.
				s.later(4.8, func() -> void: s.main.town.say(TranslationServer.translate("BOS_004_" + String(s.main.class_id)), 4.6))
		"hamle_yelpaze": # Deste elinde açılır, mühürler tutuşur.
			for n in 5:
				s.later(n * 0.1, func() -> void: out.fly(Sprites.ENVELOPE, Sprites.TUMBLE, at + Vector3(-0.4 + n * 0.2, 1.7, 0.4), Vector3(0, 0.7, 0), 0.5, 0.3, 0.36, Color.WHITE, 0.2, 0.0, 0.0, 3.0))
			out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 1.7, 0.5), Vector3.ZERO, float(data["sure"]), 0.6, 1.8, Color(DANGER, 0.8), 1.0)
		"hamle_alan":
			out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(-0.5, 2.4, 0.3), Vector3.ZERO, float(data["sure"]), 0.3, 1.1, Color(INK, 0.9), 1.0)
		"damga":
			_stamp(at, data["yari"])
		"hamle_isinlan_vur":
			for n in 6:
				var a := n * TAU / 6.0
				s.later(n * 0.05, func() -> void: out.fly(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(cos(a) * 0.7, 0.4 + n * 0.3, sin(a) * 0.7), Vector3(-cos(a) * 1.6, 0.6, -sin(a) * 1.6), 0.45, 0.34, 0.1, Color.WHITE, 0.1, 0.0, 0.0, 8.0))
		"katlanir": # Zarf kapanır, orada açılır.
			out.fly(Sprites.ENVELOPE, Sprites.FACE, at + Vector3(0, 1.2, 0), Vector3(0, 1.6, 0), 0.4, 0.9, 0.1, Color.WHITE, 0.4)
			s.puff(at, 4, 0.9, 0.35, Color(0.6, 0.6, 0.75))
			out.burst(Sprites.LETTER, Sprites.TUMBLE, (data["yer"] as Vector3) + Vector3(0, 1.0, 0), 5, 2.6, 1.6, 0.3, Color.WHITE, 0.1, 5.0)
			out.fly(Sprites.GLOW, Sprites.FACE, (data["yer"] as Vector3) + Vector3(0, 1.4, 0), Vector3.ZERO, 0.4, 2.0, 0.4, Color(EYE, 0.7), 1.0)
		"varis_vurur":
			out.mark(Sprites.CRACK, at, float(data["yari"]) * 2.0, 10.0, Color(GLASS, 0.9), s.rng.randf() * TAU, 0.2)
			_shards(at, 9, 4.0)
			s.shaken.emit(0.28)
		"hamle_cagir": # Boş üniformalar çekmeceden çıkar: düğme ve kumaş.
			s.shaken.emit(0.1)
			for n in 8:
				s.later(n * 0.08, func() -> void: out.burst(Sprites.CLOTH if n % 2 else Sprites.COIN, Sprites.TUMBLE, at + Vector3(0, 1.6, 0), 1, 3.0, 1.2, 0.2, Color(0.55, 0.58, 0.72), 0.0, 9.0))
		"hamle_ibre_supur": # Kolun yatağı gevşer: göbekten kıvılcım.
			for n in 6:
				s.later(n * 0.16, func() -> void:
					out.burst(Sprites.SPARK, Sprites.STREAK, Vector3(0, 0.2, 0), 4, 4.2, 0.5, 0.3, BRASS, 1.0, 10.0)
					out.mark(Sprites.RING, Vector3.ZERO, 1.6, 0.5, Color(DANGER, 0.8), 0.0, 1.0, 2.0)
					s.shaken.emit(0.06 + n * 0.02))
		"ibre_kopar":
			_shards(at, 10, 4.0)
			s.gust(Vector3.ZERO, 12.0, 1.1)
			s.shaken.emit(0.35)
		"ibre_vurur":
			out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.7, 0), 9, 6.0, 0.5, 0.36, BRASS, 1.0, 13.0)
			s.shaken.emit(0.3)
		"ibre_oturur":
			_shards(at, 7, 3.0)
			out.mark(Sprites.PUFFRING, at, 1.0, 0.5, Color(GLASS, 0.7), 0.0, 0.3, 3.0)
			s.shaken.emit(0.24)
		"hamle_zaman_dur": # Ses çekilir: bütün halkalar içe akar.
			for n in 5:
				s.later(n * 0.24, func() -> void: out.mark(Sprites.RIPPLE, at, 9.0, 0.6, Color(EYE, 0.5), 0.0, 1.0, 0.1))
		"zaman_durur":
			_still = float(data["sure"])
			out.mark(Sprites.RING, swarm.pos[maxi(swarm.boss_index(), 0)], 0.8, 0.45, Color(0.85, 0.95, 1.0, 1.0), 0.0, 1.0, 26.0)
			s.flash(at + Vector3(0, 3.0, 0), Color(0.75, 0.88, 1.0), 6.0, float(data["sure"]), 14.0)
		"zaman_akar":
			_still = 0.0
			s.gust(Vector3.ZERO, 16.0, 1.3, 1.2)
			s.shaken.emit(0.3)
		"asili_iner":
			out.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.2, 0), 2, 2.8, 2.4, 0.34, Color.WHITE, 0.0, 8.0)
			out.mark(Sprites.CRACK, at, float(data["yari"]) * 1.5, 8.0, Color(GLASS, 0.8), s.rng.randf() * TAU, 0.2)
			out.mark(Sprites.RING, at, 0.6, 0.35, Color(DANGER, 0.8), 0.0, 1.0, float(data["yari"]) * 3.0)
		"hamle_geri_sar": # Geride bıraktığı izler tersinden toplanır.
			for n in 10:
				s.later(n * 0.11, func() -> void:
					var boss: int = swarm.boss_index()
					if boss >= 0:
						out.mark(Sprites.RIPPLE, swarm.pos[boss], 3.6, 0.5, Color(EYE, 0.8), 0.0, 1.0, 0.15)
						out.fly(Sprites.SOUL if n % 2 else Sprites.LETTER, Sprites.FACE, swarm.pos[boss] + Vector3(0, 0.3 + n * 0.2, 0), Vector3(0, -0.4, 0), 0.8, 0.9, 0.3, Color(EYE, 0.6), 1.0))
		"arena":
			s.gust(at, 16.0, 1.4, 1.6)
			s.shaken.emit(0.45)
		"diz_coker":
			_kneel(at, data["zarflar"])

## Damga iner: "teslim edilemedi" mürekkebi camda kalır; içindeki kırmızı yavaş kurur.
func _stamp(at: Vector3, wide: float) -> void:
	var out: Sprites = s.sprites
	var turn: float = s.rng.randf_range(-0.5, 0.5)
	out.mark(Sprites.RING, at, wide * 1.75, 16.0, Color(INK, 0.9), turn, 0.1)
	out.mark(Sprites.RING, at, wide * 1.3, 16.0, Color(INK, 0.7), turn, 0.1)
	out.mark(Sprites.RUNE_B, at, wide * 0.95, 16.0, Color(INK, 0.95), turn, 0.15)
	out.mark(Sprites.CRACK, at, wide * 2.1, 12.0, Color(GLASS, 0.85), s.rng.randf() * TAU, 0.2)
	out.mark(Sprites.PUFFRING, at, 1.0, 0.45, Color(DANGER, 0.9), 0.0, 1.0, wide * 1.8)
	out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.2, 0), 9, 5.0, 0.8, 0.24, INK, 0.25, 12.0)
	_shards(at, 7, 4.2)
	s.gust(at, 7.0, 0.9)
	s.shaken.emit(0.32)

func _shards(at: Vector3, count: int, power: float) -> void:
	s.sprites.burst(Sprites.GLASS, Sprites.TUMBLE, at + Vector3(0, 0.3, 0), count, power, 1.8, 0.2, GLASS, 0.3, 12.0)
	s.sprites.burst(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 0.3, 0), count / 2, power * 0.6, 0.6, 0.12, Color(GLASS, 1.0), 1.0, 6.0)

## Kadranın kendi olayları.
func _dial(what: String, at: Vector3, _data: Dictionary) -> void:
	match what:
		"rakam_yanar":
			s.sprites.mark(Sprites.GLOW, at, 1.2, 1.0, Color(1.0, 0.6, 0.25, 0.9), 0.0, 1.0, 2.6)
			s.sprites.burst(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 0.2, 0), 5, 1.4, 0.9, 0.13, Color(1.0, 0.7, 0.3), 1.0, -1.2)
		"saat_dusuyor":
			_shards(at, 8, 3.4)
			s.sprites.mark(Sprites.CRACK, at, 4.4, 2.0, Color(DANGER, 0.9), s.rng.randf() * TAU, 0.8)
			s.shaken.emit(0.2)

## Diz çöker: havadaki bütün mektuplar zarf olup yere iner, kalan memurların düğmeleri yuvarlanır, yeşil ışık yumuşar.
func _kneel(at: Vector3, letters: Array) -> void:
	var out: Sprites = s.sprites
	s.main.town.say(TranslationServer.translate("BOS_004_DIE"), 4.6)
	s.shaken.emit(0.5)
	s.gust(at, 14.0, 1.0, 1.6)
	for spot: Vector3 in letters:
		out.fly(Sprites.ENVELOPE, Sprites.TUMBLE, spot, Vector3(0, 0.4, 0), 14.0, 0.4, 0.4, Color.WHITE, 0.0, 1.6, 1.6, 2.0)
	for n in 16:
		s.later(0.3 + n * 0.12, func() -> void:
			var a: float = s.rng.randf() * TAU
			out.fly(Sprites.ENVELOPE, Sprites.TUMBLE, at + Vector3(cos(a) * s.rng.randf_range(1.5, 6.0), 5.0, sin(a) * s.rng.randf_range(1.5, 4.5)), Vector3(0, -0.5, 0), 16.0, 0.36, 0.36, Color.WHITE, 0.0, 0.7, 1.4, 1.6))
	s.later(1.7, func() -> void: # Yelkovan elinden düşer: çınlar.
		_shards(at + Vector3(0.9, 0, 0.3), 6, 2.6)
		out.mark(Sprites.CRACK, at + Vector3(0.9, 0, 0.3), 2.2, 60.0, Color(GLASS, 0.9), 0.4)
		s.shaken.emit(0.2))

# --- Her kare ---

func tick(delta: float) -> void:
	if not s.field():
		return
	_still = maxf(_still - delta, 0.0)
	for shot: Dictionary in swarm.shots:
		if shot.get("cizim", "") == "muhurlu":
			_letter(shot)
	var b: Dictionary = swarm.packs.get(Last.KEY, {})
	for omen: Dictionary in swarm.omens:
		if omen["ad"] == "asili_iner" and s.standing(omen["pos"]):
			_hanging(omen)
	if not (b.get("guvenli", {}) as Dictionary).is_empty():
		_shelter(b["guvenli"])
	_turn_hands(b.get("kol", []), delta)
	var boss: int = swarm.boss_index()
	if boss >= 0 and swarm.kind[boss] == "BOS_004": # Fenerinin olması gereken yerde soluk bir ışık: siyah camda silüeti okunur.
		var foot: Vector3 = swarm.pos[boss]
		s.sprites.now(Sprites.GLOW, Sprites.FLAT, Vector3(foot.x, 0.12, foot.z), 4.2, 0.0, Color(0.55, 0.72, 0.95, 0.55), 1.0)
		s.sprites.now(Sprites.GLOW, Sprites.FACE, foot + Vector3(0, 1.5, -0.6), 3.0, 0.0, Color(0.42, 0.6, 0.85, 0.30), 1.0)

## Turuncu mühürlü mektup: kâğıdın kendisi beyaz, tehlikesi turuncu.
func _letter(shot: Dictionary) -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = shot["pos"]
	var way: Vector3 = shot["dir"]
	var spin: float = float(shot.get_or_add("tohum", s.rng.randf() * TAU)) + (0.0 if shot.has("hizi") else out.clock * 7.0)
	out.now(Sprites.GLOW, Sprites.FLAT, Vector3(at.x, 0.12, at.z), 1.0, 1.0, Color(DANGER, 0.5), 1.0)
	out.now(Sprites.TRAIL, Sprites.STREAK, at - way * 0.45, 1.3, 1.3, Color(DANGER, 0.8), 1.0, 0.0, way)
	out.now(Sprites.ENVELOPE, Sprites.FACE, at, 0.56, 0.56, Color(1.0, 0.96, 0.88), 0.9, sin(spin) * 0.9)
	out.now(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 0, 0.05), 0.26, 0.26, Color(DANGER, 1.0), 1.0, spin)

## Havada asılı kalan mektup: gölgesi yerde, kendisi üç metre yukarıda; zaman akınca iner.
func _hanging(omen: Dictionary) -> void:
	var left := float(omen["left"])
	var drop := clampf(left / 0.22, 0.0, 1.0)
	var born := clampf((3.0 - left) * 2.0, 0.0, 1.0)
	var at: Vector3 = omen["pos"] + Vector3(0, 0.3 + 3.0 * drop + (0.0 if _still > 0.0 else 0.12 * sin(s.sprites.clock * 5.0 + omen["pos"].x)), 0)
	s.sprites.now(Sprites.ENVELOPE, Sprites.FACE, at, 1.0 * born, 1.0 * born, Color(1.0, 0.96, 0.88), 0.95, fmod(omen["pos"].x * 1.7, 1.2) - 0.6)
	s.sprites.now(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 0, 0.06), 0.4 * born, 0.4 * born, Color(DANGER, 1.0), 1.0)

## Güvenli yer: fener ışığı renginde, tehlikenin turuncusundan ayrı durur; içe doğru soluyan halka.
func _shelter(safe: Dictionary) -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = (safe["pos"] as Vector3) + Vector3(0, 0.14, 0)
	var wide := float(safe["yari"]) * 2.0
	var beat := 0.5 + 0.5 * sin(out.clock * 6.0)
	out.now(Sprites.RING, Sprites.FLAT, at, wide * 1.12, 0.0, Color(GOLD, 1.0), 1.0)
	out.now(Sprites.RING, Sprites.FLAT, at, wide * (1.05 - 0.28 * fmod(out.clock, 1.0)), 0.0, Color(GOLD, 0.7 * (1.0 - fmod(out.clock, 1.0))), 1.0)
	out.now(Sprites.GLOW, Sprites.FLAT, at, wide * 1.25, 0.0, Color(GOLD, 0.35 + 0.15 * beat), 1.0)
	out.now(Sprites.BEAM, Sprites.STAND, safe["pos"], 1.6, 4.2, Color(GOLD, 0.28 + 0.12 * beat), 1.0)

## Kopan kollar: uyarıda yerinden oynar, sonra bel hizasında döner; ucundan kıvılcım saçılır.
func _turn_hands(list: Array, delta: float) -> void:
	for hand: Dictionary in list:
		var node: Node3D = _hands.get(hand["ad"])
		if node == null:
			node = Office.hand(float(hand["boy"]), hand["ad"] == "akrep")
			node.position.y = -0.2
			s.add_child(node)
			_hands[hand["ad"]] = node
		var moving: bool = hand["bek"] <= 0.0
		node.rotation.y = -float(hand["aci"]) + (0.0 if moving else 0.012 * sin(s.sprites.clock * 60.0))
		node.position.y = move_toward(node.position.y, (0.62 if hand["ad"] == "akrep" else 0.9) if moving else -0.02 - 0.25 * minf(float(hand["bek"]), 0.6), delta * 3.0)
		if moving and _still <= 0.0 and Last.touches(hand, s.hero(), 1.6):
			s.say("ibre_gecer")
		if moving and _still <= 0.0 and s.rng.randf() < 0.6:
			var tip: Vector3 = Last.way(hand["aci"]) * s.rng.randf_range(3.0, float(hand["boy"]))
			s.sprites.burst(Sprites.SPARK, Sprites.STREAK, tip + Vector3(0, 0.3, 0), 1, 3.2, 0.4, 0.26, BRASS, 1.0, 9.0, -Last.way(float(hand["aci"]) + PI * 0.5))
	for key: String in _hands.keys():
		if not list.any(func(hand: Dictionary) -> bool: return hand["ad"] == key): # Yerine oturur, cama gömülür.
			var node: Node3D = _hands[key]
			node.position.y -= delta * 2.0
			if node.position.y < -0.3:
				node.queue_free()
				_hands.erase(key)
