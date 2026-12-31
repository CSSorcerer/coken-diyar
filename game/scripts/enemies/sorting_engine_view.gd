extends RefCounted
## Ayıklama Makinesi'nin yaptıklarının görüntüsü (GDD 15, 17). Kuralı değiştirmez: swarm.did'i dinler; her karede şeridin başındaki ışığı, banttaki
## mektupları ve sıkışan dişliyi çizer. Baskının ve bandın kendisi map/mechanics/sorting_floor.gd'dedir. Düğümü yoktur.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Engine_ := preload("res://game/scripts/enemies/sorting_engine.gd")
const World := preload("res://game/scripts/core/world.gd")
const DANGER := Color(1.0, 0.42, 0.12)
const GOLD := Color(1.0, 0.78, 0.38)
const INK := Color(0.85, 0.2, 0.16)
const BRASS := Color(0.95, 0.68, 0.3)
const PAPER := Color(1.0, 0.95, 0.84)
const STEAM := Color(0.8, 0.82, 0.86)
const LENS := Vector3(0, 3.1, 0.35) ## Okuma merceği.

var s: Node3D ## Olay sahnesi (stage.gd).
var swarm: RefCounted
var _ride := 0.0 ## Bandın aldığı yol: üstündeki mektuplar bununla kayar.

func start(stage: Node3D) -> void:
	s = stage
	swarm = s.main.swarm_view.swarm
	swarm.did.connect(_did)

func _head(lane: int, high := 1.7) -> Vector3:
	return Vector3(Engine_.middle(lane), high, Engine_.BACK + 0.35)

func _did(what: String, at: Vector3, data: Dictionary) -> void:
	if data.get("id", "") != Engine_.ID:
		return
	var out: Sprites = s.sprites
	var sure := float(data.get("sure", 0.8))
	match what:
		"uyan":
			_wakes(at)
		"boss_sozu":
			if data["evre"] == 1: # Karşısındakini okur ve gözüne ayırır.
				s.later(4.8, func() -> void: s.main.town.say(TranslationServer.translate("BOS_005_" + String(s.main.class_id)), 4.6))
		"hamle_yelpaze": # Gözlerinden yedi mektup çekilir, mühürleri tutuşur.
			for n in 7:
				s.later(n * 0.07, func() -> void: out.fly(Sprites.ENVELOPE, Sprites.TUMBLE, at + Vector3(-0.9 + n * 0.3, 1.0 + 0.3 * (n % 3), 0.7), Vector3(0, 0.8, 0.5), 0.5, 0.2, 0.42, Color.WHITE, 0.2, 0.0, 0.0, 3.0))
			out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 1.6, 0.9), Vector3.ZERO, sure, 0.6, 2.4, Color(DANGER, 0.8), 1.0)
		"hamle_alan": # Pres kalkar, yastığından mürekkep damlar.
			out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(-1.1, 3.2, 0.5), Vector3.ZERO, sure, 0.3, 1.3, Color(INK, 0.9), 1.0)
			for n in 4:
				s.later(n * 0.16, func() -> void: out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(-1.1, 2.9, 0.6), 1, 0.5, 0.7, 0.16, INK, 0.25, 11.0))
			_steam(at, 3)
		"pres":
			_stamp(at, float(data["yari"]))
		"hamle_tasnif":
			_reads(at, sure)
		"serit_iner":
			_lands(int(data["serit"]), at)
		"hamle_bant_akit": # Üç makara döner, tellerinden kıvılcım; yerdeki latalar titrer.
			for n in 9:
				s.later(n * sure / 9.0, func() -> void:
					out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3((n % 3 - 1) * 0.5, 3.5, 0.2), 2, 3.0, 0.5, 0.26, BRASS, 1.0, 9.0)
					s.shaken.emit(0.03 + n * 0.012))
			for lane: int in Engine_.lanes(swarm):
				out.mark(Sprites.GLOW, _head(lane), 3.0, sure, Color(0.55, 0.8, 0.85, 0.5), 0.0, 1.0, 1.4)
		"bant_uyanir":
			s.gust(at, 18.0, 0.8, 1.2)
			s.shaken.emit(0.3)
			for lane: int in Engine_.lanes(swarm):
				s.puff(_head(lane, 0.3), 2, 0.9, 0.35)
		"bant_durur":
			s.shaken.emit(0.35)
			for lane: int in Engine_.lanes(swarm):
				out.burst(Sprites.LETTER, Sprites.TUMBLE, Vector3(Engine_.middle(lane), 0.3, s.hero().z - 2.0), 2, 2.4, 1.8, 0.28, PAPER, 0.0, 5.0)
		"sikisti": # Dişli atar: önce tek büyük kıvılcım, sonra buhar.
			s.flash(at + Vector3(0, 1.6, 0.8), GOLD, 5.0, 0.6, 8.0)
			out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 1.5, 0.8), 14, 7.0, 0.7, 0.42, BRASS, 1.0, 13.0)
			out.burst(Sprites.COIN, Sprites.TUMBLE, at + Vector3(0, 1.5, 0.8), 6, 4.2, 2.4, 0.2, BRASS, 0.2, 12.0)
			_steam(at, 7)
			s.shaken.emit(0.4)
		"sikisma_biter":
			out.mark(Sprites.PUFFRING, at, 2.0, 0.6, Color(STEAM, 0.7), 0.0, 0.2, 3.0)
			_steam(at, 4)
			s.shaken.emit(0.2)
		"hamle_cagir": # Çan sallanır; ses halkası göz duvarına gider, askıdaki üniformalar iner.
			for n in 3:
				s.later(n * 0.26, func() -> void:
					out.mark(Sprites.RIPPLE, at, 2.0, 0.8, Color(BRASS, 0.8), 0.0, 1.0, 7.0)
					out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 3.7, 0), Vector3.ZERO, 0.25, 0.8, 2.0, Color(GOLD, 0.8), 1.0)
					out.burst(Sprites.CLOTH, Sprites.TUMBLE, at + Vector3(0, 3.0, 0), 2, 3.4, 1.6, 0.26, Color(0.52, 0.54, 0.62), 0.0, 6.0))
		"hamle_cekme": # Haznenin kapağı ağır ağır açılır; içi kor.
			for n in 6:
				s.later(n * sure / 6.0, func() -> void:
					out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 1.1, 0.9), Vector3.ZERO, 0.5, 0.6 + n * 0.3, 1.0 + n * 0.4, Color(DANGER, 0.7), 1.0)
					out.mark(Sprites.RIPPLE, at, 14.0 - n, 0.7, Color(DANGER, 0.35), 0.0, 1.0, 0.2))
		"hamle_halka": # Yuttuğunu geri basar: vida sıkışır.
			out.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 1.2, 0.8), 6, 2.0, 1.2, 0.3, PAPER, 0.1, 3.0)
			s.flash(at + Vector3(0, 1.2, 0.8), DANGER, 3.4, sure, 7.0)
			_steam(at, 4)
		"halka":
			_bursts(at, float(data["yari"]))
		"arena":
			_changes(String(data["an"]), at)
		"serit_coker":
			s.shaken.emit(0.35)
			for n in 11: # Raylar baştan aşağı kopar.
				s.later(n * 0.13, func() -> void:
					var spot := Vector3(at.x, 0, Engine_.BACK + 1.0 + n * 2.0)
					out.burst(Sprites.SPARK, Sprites.STREAK, spot + Vector3(-signf(at.x) * 1.9, 0.2, 0), 3, 4.6, 0.6, 0.3, BRASS, 1.0, 12.0)
					s.puff(spot, 2, 1.2, 0.4))

## Uyanış: çan bir kez, üstünden yılların kâğıt tozu, şeritlerin lambaları ortadan kenara yanar, mercek açılır.
func _wakes(at: Vector3) -> void:
	var out: Sprites = s.sprites
	s.puff(at + Vector3(0, 2.6, 0), 8, 1.4, 0.45, Color(0.7, 0.66, 0.58), Vector3(0, -0.6, 0))
	out.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 3.0, 0), 9, 2.6, 3.4, 0.3, PAPER, 0.0, 2.6, Vector3.ZERO, 1.4)
	out.mark(Sprites.RIPPLE, at, 2.0, 1.4, Color(BRASS, 0.8), 0.0, 1.0, 10.0)
	s.shaken.emit(0.25)
	for lane in Engine_.LANES:
		s.later(0.3 + absi(lane - 3) * 0.28, func() -> void:
			out.fly(Sprites.GLOW, Sprites.FACE, _head(lane, 3.3), Vector3.ZERO, 1.8, 0.6, 2.4, Color(GOLD, 0.8), 1.0)
			out.burst(Sprites.SPARK, Sprites.FACE, _head(lane, 3.2), 4, 1.4, 0.9, 0.14, GOLD, 1.0, 3.0))
	s.later(1.5, func() -> void:
		out.fly(Sprites.FLASH, Sprites.FACE, at + LENS, Vector3.ZERO, 0.6, 0.3, 2.6, Color(World.eye(), 1.0), 1.0)
		s.flash(at + LENS, World.eye(), 4.0, 0.9, 9.0)
		s.gust(at, 12.0, 0.8))

## Mercek salonu bir uçtan öbürüne okur: ışığı şerit başlarında gezer.
func _reads(at: Vector3, sure: float) -> void:
	var out: Sprites = s.sprites
	out.fly(Sprites.GLOW, Sprites.FACE, at + LENS, Vector3.ZERO, sure, 1.0, 2.2, Color(World.eye(), 0.8), 1.0)
	for n in 7:
		s.later(n * 0.07, func() -> void:
			if Engine_.lanes(swarm).has(n):
				out.fly(Sprites.TRAIL, Sprites.STREAK, at + LENS, (_head(n) - at - LENS) * 3.4, 0.3, 0.9, 0.5, Color(World.eye(), 0.9), 1.0)
				out.fly(Sprites.LETTER, Sprites.TUMBLE, _head(n, 2.0), Vector3(0, 0.9, 1.2), 1.1, 0.24, 0.24, PAPER, 0.2, 2.6, 0.8, 3.0))

## Baskı değdi: mürekkepli damga sırası, kenarlardan toz, taşta çatlak.
func _lands(lane: int, at: Vector3) -> void:
	var out: Sprites = s.sprites
	for n in 5:
		var spot := Vector3(at.x, 0, clampf(at.z, Engine_.BACK + 6.0, Engine_.FRONT - 6.0) + (n - 2) * 3.4)
		out.mark(Sprites.CREST if n % 2 else Sprites.RUNE_B, spot, 2.3, 7.0, Color(INK, 0.75), 0.0, 0.1)
		for side: float in [-1.0, 1.0]:
			out.fly(Sprites.MIST + n % 2, Sprites.FACE, spot + Vector3(side * 1.9, 0.25, 0), Vector3(side * 2.4, 0.5, 0), 0.7, 0.7, 1.7, Color(s.dust_tone(), 0.42), 0.0, 0.0, 2.4)
	out.burst(Sprites.SPARK, Sprites.STREAK, _head(lane, 0.4), 4, 4.0, 0.5, 0.3, BRASS, 1.0, 12.0)
	s.gust(at, 9.0, 1.0)
	s.shaken.emit(0.3)

func _stamp(at: Vector3, wide: float) -> void:
	var out: Sprites = s.sprites
	var turn: float = s.rng.randf_range(-0.4, 0.4)
	out.mark(Sprites.RING, at, wide * 1.8, 14.0, Color(INK, 0.9), turn, 0.1)
	out.mark(Sprites.CREST, at, wide * 1.2, 14.0, Color(INK, 0.9), turn, 0.15)
	out.mark(Sprites.CRACK, at, wide * 2.1, 12.0, Color(0, 0, 0, 0.8), s.rng.randf() * TAU)
	out.mark(Sprites.PUFFRING, at, 1.0, 0.45, Color(DANGER, 0.9), 0.0, 1.0, wide * 1.8)
	out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.2, 0), 9, 5.0, 0.8, 0.24, INK, 0.25, 12.0)
	out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.2, 0), 7, 4.4, 1.8, 0.2, Color(0.5, 0.48, 0.56), 0.0, 13.0)
	s.gust(at, 7.0, 0.9)
	s.shaken.emit(0.32)

func _bursts(at: Vector3, wide: float) -> void:
	var out: Sprites = s.sprites
	out.mark(Sprites.PUFFRING, at, 1.6, 0.5, Color(DANGER, 1.0), 0.0, 1.0, wide * 1.3)
	out.mark(Sprites.CRACK, at, wide * 2.0, 12.0, Color(0, 0, 0, 0.8), s.rng.randf() * TAU)
	for n in 14:
		var way := Vector3.RIGHT.rotated(Vector3.UP, n * TAU / 14.0)
		out.fly(Sprites.LETTER if n % 3 else Sprites.ENVELOPE, Sprites.TUMBLE, at + way + Vector3(0, 0.9, 0), way * 7.0 + Vector3(0, 2.4, 0), 1.3, 0.34, 0.3, Color(1.0, 0.8, 0.6), 0.4, 6.0, 1.2, 6.0)
	s.flash(at + Vector3(0, 1.0, 0), DANGER, 5.0, 0.4, 9.0)
	s.gust(at, 12.0, 1.3)
	s.shaken.emit(0.45)

func _changes(what: String, at: Vector3) -> void:
	var out: Sprites = s.sprites
	s.gust(at, 16.0, 1.4, 1.6)
	s.shaken.emit(0.45)
	_steam(at, 6)
	if what == "uyan": # Duvarın bütün gözleri aynı anda boşalır.
		for n in 28:
			s.later(n * 0.03, func() -> void: out.fly(Sprites.ENVELOPE if n % 3 else Sprites.LETTER, Sprites.TUMBLE, _head(n % 7, 0.9 + 0.44 * (n % 5)) + Vector3(s.rng.randf_range(-1.6, 1.6), 0, 0), Vector3(s.rng.randf_range(-1.0, 1.0), 1.4, s.rng.randf_range(2.0, 6.0)), 2.6, 0.32, 0.32, PAPER, 0.1, 3.0, 0.8, 4.0))

func _steam(at: Vector3, count: int) -> void:
	for n in count:
		s.later(n * 0.09, func() -> void: s.sprites.fly(Sprites.MIST + n % 2, Sprites.FACE, at + Vector3(s.rng.randf_range(-0.9, 0.9), s.rng.randf_range(1.0, 3.0), 0.5), Vector3(s.rng.randf_range(-1.4, 1.4), 1.2, 0.4), 1.2, 0.4, 1.5, Color(STEAM, 0.4), 0.1, 0.0, 1.0))

# --- Her kare ---

func tick(delta: float) -> void:
	if not s.field() or not swarm.packs.has(Engine_.KEY):
		return
	var i: int = swarm.kind.find(Engine_.ID)
	if i < 0:
		return
	var out: Sprites = s.sprites
	var b: Dictionary = swarm.packs[Engine_.KEY]
	if not (b["altin"] as Array).is_empty(): # Şeridin başındaki gözler: altın durur, turuncu atar.
		var beat := 0.5 + 0.5 * sin(out.clock * 9.0)
		for lane: int in Engine_.lanes(swarm):
			var safe: bool = b["altin"].has(lane)
			out.now(Sprites.GLOW, Sprites.FACE, _head(lane), 3.6 if safe else 2.6 + beat, 0.0, Color(GOLD if safe else DANGER, 0.75), 1.0)
	var belt: Dictionary = b["bant"]
	if not belt.is_empty() and belt["bek"] <= 0.0: # Bandın üstünde giden mektuplar.
		_ride += float(belt["hiz"]) * delta * (0.0 if belt.has("tutuk") else 1.0)
		var long := Engine_.FRONT - Engine_.BACK
		for lane: int in Engine_.lanes(swarm):
			var way := float(belt["yon"]) * (1.0 if lane % 2 else -1.0)
			for n in 2:
				var z := Engine_.BACK + fposmod(way * _ride + lane * 3.7 + n * long * 0.5, long)
				out.now(Sprites.ENVELOPE if n else Sprites.LETTER, Sprites.FLAT, Vector3(Engine_.middle(lane) + sin(lane * 2.1 + n * 3.0) * 1.1, 0.17, z), 0.5, 0.0, PAPER, 0.35, lane + n * 1.4)
	var m: Dictionary = swarm.mind[i]
	if m.has("sikis"): # Zayıf anı: açık kapağın içi altın yanar, dişliden kıvılcım.
		var at: Vector3 = swarm.pos[i]
		out.now(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 1.5, 0.9), 2.6 + 0.4 * sin(out.clock * 31.0), 0.0, Color(GOLD, 0.8), 1.0)
		out.now(Sprites.RING, Sprites.FLAT, at + Vector3(0, 0.14, 0), 4.2, 0.0, Color(GOLD, 0.6), 1.0, out.clock * 3.0)
		if s.rng.randf() < 0.35:
			out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 1.4, 0.8), 2, 4.0, 0.4, 0.26, BRASS, 1.0, 11.0)
