extends RefCounted
## Dördüncü bölümün canavarları nasıl ölür, vurulunca ne döker, yürürken ne bırakır. Hepsi o son dakikada kalmıştır: su eğilmiş, mektup yanıyor, yay son turunda.
## `s`: olay sahnesi (stage.gd), `own`: deaths.gd (kopan parça ve soğuyan ışık). Modelde kesimi olmayan parça sessizce atlanır.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Act2 := preload("res://game/scripts/fx/deaths_act2.gd")
const Act3 := preload("res://game/scripts/fx/deaths_act3.gd")
const House := preload("res://game/scripts/fx/deaths_house.gd")
const Clock := preload("res://game/scripts/fx/deaths_clock.gd")
const SEA := Color(0.42, 0.86, 0.84)
const FOAM := Color(0.86, 0.98, 0.95)
const EMBER := Color(1.0, 0.45, 0.12)
const ASH := Color(0.42, 0.38, 0.38)
const BRASS := Color(1.0, 0.78, 0.42)
const PAPER := Color(1.0, 0.94, 0.8)
const SHELL := Color(0.62, 0.66, 0.62)
const CLOTH := Color(0.52, 0.54, 0.62)
const DARK := Color(0.02, 0.02, 0.03, 0.6)
## Gövde -> [savrulma payı, vuruşun yüksekliği].
const BODIES := {"memur": [1.0, 1.1], "sahte_fener": [0.7, 0.9], "hamal": [0.2, 1.0], "katip": [1.1, 1.2], "curuf": [0.35, 0.7], "tazi": [1.1, 0.7], "saniye": [0.8, 1.2], "imzasiz": [1.5, 1.1]}

## Gövdenin perdesi: hits.gd, steps.gd ve deaths.gd bununla seçer.
static func kit(body: String) -> GDScript:
	if body == "makine":
		return load("res://game/scripts/fx/deaths_engine.gd")
	if BODIES.has(body):
		return load("res://game/scripts/fx/deaths_act4.gd")
	if House.BODIES.has(body):
		return House
	return Act3 if Act3.BODIES.has(body) else Act2

static func impact(s: Node3D, body: String, at: Vector3, way: Vector3, share: float) -> void:
	var out: Sprites = s.sprites
	match body:
		"memur": # Sırtındaki dalga çalkalanır; ağır darbede sicilinden yaprak kopar.
			out.burst(Sprites.DROP, Sprites.STREAK, at, 5, 3.6, 1.0, 0.16, SEA, 0.35, 12.0, way)
			if share > 0.35:
				out.burst(Sprites.LETTER, Sprites.TUMBLE, at, 2, 2.0, 2.4, 0.2, PAPER, 0.0, 3.0, way, 1.4)
		"sahte_fener": # Direk çınlar, alevi irkilir.
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 3, 3.2, 1.6, 0.17, SHELL, 0.0, 13.0, way)
			out.burst(Sprites.DROP, Sprites.STREAK, at, 2, 2.6, 1.0, 0.14, Color(0.7, 0.3, 0.45), 0.2, 11.0, way)
			out.fly(Sprites.TONGUE, Sprites.FACE, at + Vector3(0, 1.1, 0), Vector3(-0.8, 0.6, 0), 0.3, 0.5, 0.2, Color(1.0, 0.75, 0.35), 1.0)
		"hamal":
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 5, 3.8, 1.8, 0.2, SHELL, 0.0, 13.0, way)
			out.burst(Sprites.SPARK, Sprites.STREAK, at, 2, 4.2, 0.35, 0.26, FOAM, 0.8, 13.0, -way)
			if share > 0.2:
				out.burst(Sprites.BOARD, Sprites.TUMBLE, at, 1, 2.6, 2.8, 0.3, Color(0.7, 0.56, 0.44), 0.0, 12.0, way)
		"katip": # Cübbesinin bir yaprağı tutuşup kopar.
			out.burst(Sprites.LETTER, Sprites.TUMBLE, at, 2, 2.2, 2.0, 0.2, Color(0.75, 0.6, 0.45), 0.1, 2.4, way, 1.6)
			out.burst(Sprites.SPARK, Sprites.FACE, at, 4, 2.4, 0.8, 0.13, Color(EMBER, 1.0), 1.0, -0.8, way)
		"curuf": # Kabuğu çatlar: altı hâlâ sıvı.
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 3, 3.0, 1.6, 0.18, Color(0.16, 0.13, 0.14), 0.0, 13.0, way)
			out.burst(Sprites.DROP, Sprites.STREAK, at, 4, 4.0, 0.9, 0.18, Color(EMBER, 1.0), 1.0, 11.0, way)
			if share > 0.3:
				out.burst(Sprites.GLASS, Sprites.TUMBLE, at, 1, 2.8, 2.2, 0.22, Color(0.5, 0.85, 0.75), 0.3, 12.0, way)
		"tazi":
			out.burst(Sprites.SPARK, Sprites.STREAK, at, 4, 5.2, 0.4, 0.3, Color(BRASS, 1.0), 1.0, 14.0, -way)
			out.burst(Sprites.COIN, Sprites.TUMBLE, at, 1 + int(share > 0.3), 2.8, 2.2, 0.14, BRASS, 0.1, 12.0, way)
		"saniye":
			out.burst(Sprites.SPARK, Sprites.STREAK, at, 5, 6.0, 0.35, 0.32, Color(0.9, 0.94, 1.0), 1.0, 14.0, -way)
			out.mark(Sprites.RING, Vector3(at.x, 0, at.z), 0.5, 0.35, Color(BRASS, 0.6), 0.0, 1.0, 2.0)
		"imzasiz": # İçinde kimse yok: kumaş çöker, geri dolar; bir düğme sıçrar.
			out.burst(Sprites.CLOTH, Sprites.TUMBLE, at, 2, 2.4, 1.8, 0.22, CLOTH, 0.0, 5.0, way, 1.4)
			out.burst(Sprites.COIN, Sprites.TUMBLE, at, 1, 2.6, 2.6, 0.11, BRASS, 0.2, 11.0, way)
			s.puff(at, 1, 0.4, 0.25)

## Yürürken bıraktığı iz.
static func track(s: Node3D, body: String, at: Vector3, side: Vector3, yaw: float, beat: int, _rush: bool, size: float) -> void:
	var out: Sprites = s.sprites
	match body:
		"memur": # Islak ayak; üç adımda bir eteğinden küçük birikinti.
			out.mark(Sprites.SOLE, at + side, 0.33 * size, 7.0, Color(0.05, 0.22, 0.24, 0.7), yaw, 0.1)
			if beat % 3 == 0:
				out.mark(Sprites.DROP, at, 0.5 * size, 9.0, Color(0.10, 0.34, 0.36, 0.6), out.rng.randf() * TAU, 0.25)
		"sahte_fener": # Kaidesini sürür: taşta sümüklü bir yol.
			out.mark(Sprites.CLAW, at + side * 1.4, 0.36 * size, 6.0, Color(0.06, 0.12, 0.12, 0.7), yaw)
			if beat % 4 == 0:
				out.mark(Sprites.MIST, at, 0.8 * size, 8.0, Color(0.12, 0.26, 0.24, 0.5), yaw, 0.2)
		"hamal": # Her adım ağırlığını taşın üstüne basar.
			out.mark(Sprites.HOOF, at + side * 1.3, 0.5 * size, 8.0, DARK, yaw)
			s.puff(at + side, 1, 0.5, 0.3)
			if beat % 2 == 0 and out.rng.randf() < 0.5:
				out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.8, 0), 1, 0.8, 0.6, 0.12, SHELL, 0.0, 12.0)
		"katip": # Eteğinden kopan yaprak yanarak düşer, yerde kor bir satır kalır.
			out.mark(Sprites.STRING, at + side * 0.5, 0.36 * size, 3.5, Color(EMBER, 0.5), yaw, 1.0)
			if beat % 4 == 0:
				out.fly(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.7, 0), Vector3(0.2, 0.5, 0), 1.6, 0.16, 0.05, Color(0.6, 0.45, 0.35), 0.4, 1.4, 1.2, 4.0)
		"curuf":
			out.mark(Sprites.MIST, at + side, 0.7 * size, 7.0, Color(0.03, 0.025, 0.03, 0.75), out.rng.randf() * TAU)
			if beat % 2 == 0:
				out.fly(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 0.5, 0), Vector3(out.rng.randf_range(-0.4, 0.4), 0.9, 0), 0.9, 0.12, 0.04, Color(EMBER, 1.0), 1.0, -0.4)
		"tazi": # Dört nokta: pirinç tırnaklar hep aynı aralıkla.
			out.mark(Sprites.HOOF, at + side * 0.8, 0.2 * size, 5.0, DARK, yaw)
			if beat % 2 == 0:
				out.burst(Sprites.SPARK, Sprites.STREAK, at + side, 1, 2.0, 0.25, 0.16, Color(BRASS, 1.0), 1.0, 10.0)
		"saniye": # İbre ucu taşı çizer: kısa, eşit çentikler, altmışa hiç varmaz.
			out.mark(Sprites.CLAW, at + side * 0.6, 0.26 * size, 9.0, Color(0.85, 0.8, 0.65, 0.4), yaw, 0.2)
		"imzasiz": # Ayak izi yoktur: yalnız kumaşın süpürdüğü toz.
			if beat % 2 == 0:
				s.puff(at, 1, 0.45, 0.22)

static func died(own: RefCounted, body: String, at: Vector3, d: Dictionary) -> void:
	match body:
		"memur":
			_clerk(own, at, d)
		"sahte_fener":
			_lantern(own, at, d)
		"hamal":
			_porter(own, at, d)
		"katip":
			_scribe(own, at, d)
		"curuf":
			if not d.has("bolundu"): # Bölünenin görüntüsü act4_view.gd'dedir.
				_slag(own, at, d)
		"tazi":
			Clock.hound(own, at, d)
		"saniye":
			Clock.duelist(own, at, d)
		"imzasiz":
			Clock.uniform(own, at, d)

## Memur: üstüne eğilen dalga nihayet iner. Su boşalır, cübbe boş kalır; balık bir kez çırpınıp suyla gider.
static func _clerk(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	var size: float = d["size"]
	d["kor"] = 0.5
	d["basik"] = 0.85
	own.shed(d, "defter", at, 1.4, 2.0)
	s.later(0.25, func() -> void:
		out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 1.0 * size, 0), 14, 4.2, 1.0, 0.24, SEA, 0.4, 12.0)
		out.mark(Sprites.PUFFRING, at, 1.0, 0.7, Color(FOAM, 0.8), 0.0, 0.4, 3.2)
		out.mark(Sprites.MIST, at, 2.6 * size, 18.0, Color(0.06, 0.26, 0.28, 0.8), s.rng.randf() * TAU, 0.2)
		out.mark(Sprites.RIPPLE, at, 1.2, 1.6, Color(FOAM, 0.6), 0.0, 0.5, 2.4)
		out.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.8, 0), 3, 2.0, 4.0, 0.24, PAPER, 0.0, 3.0, Vector3.ZERO, 1.6)
		s.puff(at, 2, 1.2, 0.4, FOAM))
	for n in 3: # Balık yere değmez: havada üç kez kıvrılır, kaybolur.
		s.later(0.4 + n * 0.22, func() -> void: out.fly(Sprites.PETAL, Sprites.STREAK, at + Vector3(0.3 + n * 0.35, 0.9 + 0.25 * (n % 2), 0.2), Vector3(1.6, 1.2 - n * 1.0, 0), 0.35, 0.4, 0.34, Color(0.8, 0.95, 0.95, 0.95), 0.5))

## Sahte Fener: ışığı son bir kez, gerçek bir fener gibi yumuşak yanar ve davet eder; sonra söner. Yerde eski ilanı kalır.
static func _lantern(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	var warm := Color(1.0, 0.72, 0.36)
	d["kor"] = 0.7
	var i: int = own.shed(d, "fener", at, 0.8, 2.2)
	own._cool(i, 2.2)
	own.shed(d, "cene", at, 1.6, 1.8)
	s.later(0.35, func() -> void:
		s.flash(at + Vector3(0, 1.4, 0), warm, 4.0, 1.9, 7.0)
		out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 0.9, 0), Vector3(0, 0.1, 0), 1.9, 2.6, 1.0, Color(warm, 0.7), 1.0)
		out.mark(Sprites.GLOW, at, 4.2, 1.9, Color(warm, 0.5), 0.0, 1.0))
	s.later(0.75, func() -> void:
		out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.4, 0), 8, 3.0, 4.0, 0.24, SHELL, 0.0, 12.0)
		out.mark(Sprites.MIST, at, 2.4, 18.0, Color(0.05, 0.16, 0.17, 0.8), s.rng.randf() * TAU)
		out.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.6, 0), 1, 1.4, 7.0, 0.36, PAPER, 0.0, 3.0, Vector3.ZERO, 1.6)
		s.puff(at, 4, 1.3, 0.45)
		s.shaken.emit(0.12))
	s.later(2.2, func() -> void: # Sönünce ince bir duman; sokak yine karanlık.
		for n in 3:
			out.fly(Sprites.WISP, Sprites.FACE, at + Vector3(0.3, 0.4 + n * 0.2, 0), Vector3(-0.2, 0.7, 0), 1.4, 0.3, 0.9, Color(0.5, 0.6, 0.6, 0.45), 0.1))

## Hamal: kabuk iki yana açılır, altından sıradan bir adam çıkar; boş ellerine bakar, ayağından başlayarak kül olur. Yükü yere iner.
static func _porter(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	d["kor"] = 0.7
	var late := 0.0
	if not d.has("ciplak"):
		_shell_falls(own, at, d)
	else:
		late = 0.68
	s.later(1.15 - late, func() -> void:
		for n in 6:
			s.later(n * 0.1, func() -> void: out.fly(Sprites.MIST, Sprites.FACE, at + Vector3(s.rng.randf_range(-0.3, 0.3), 0.2 + n * 0.18, 0), Vector3(0.5, 0.5, 0), 1.4, 0.3, 0.8, Color(ASH, 0.55), 0.05))
		out.mark(Sprites.MIST, at, 1.5, 20.0, Color(ASH, 0.8), s.rng.randf() * TAU))
	s.later(1.6 - late, func() -> void: # Kasketi külün üstünde kalır.
		out.fly(Sprites.SOUL, Sprites.FACE, at + Vector3(0, 0.8, 0), Vector3(0, 1.4, 0), 2.0, 0.5, 0.9, Color(0.75, 0.95, 0.9, 0.5), 1.0, 0.0, 0.4, 0.0, 0.0)
		out.burst(Sprites.CLOTH, Sprites.TUMBLE, at + Vector3(0, 0.6, 0), 1, 0.4, 8.0, 0.32, Color(0.34, 0.3, 0.28), 0.0, 8.0))

static func _shell_falls(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	for part: String in ["kabuk_sol", "kabuk_sag", "kabuk_sirt"]:
		own.shed(d, part, at, 2.6, 2.0)
	out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 1.0, 0), 14, 4.8, 4.0, 0.26, SHELL, 0.0, 12.0)
	out.burst(Sprites.BOARD, Sprites.TUMBLE, at + Vector3(0, 0.9, 0), 3, 3.4, 5.0, 0.42, Color(0.7, 0.56, 0.44), 0.0, 12.0)
	out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 1.0, 0), 6, 3.6, 0.9, 0.18, SEA, 0.35, 12.0)
	out.mark(Sprites.PUFFRING, at, 1.0, 0.6, Color(FOAM, 0.7), 0.0, 0.2, 3.4)
	out.mark(Sprites.CRACK, at, 2.0, 14.0, Color(0, 0, 0, 0.6), s.rng.randf() * TAU)
	s.puff(at, 5, 1.6, 0.5)
	s.gust(at, 4.0, 0.7)
	s.shaken.emit(0.28)

## Kâtip: satır satır yanar, eteğinden yüzüne; ezberindeki mektuplar bir an havada durur. Yüzü olan "My dearest" en son gider.
static func _scribe(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	var size: float = d["size"]
	d["kor"] = 1.3
	own.shed(d, "kalem", at, 1.6, 2.6, true)
	for n in 6:
		s.later(n * 0.2, func() -> void:
			var y: float = (0.15 + n * 0.22) * size
			for k in 3:
				out.fly(Sprites.STRING, Sprites.FACE, at + Vector3((k - 1) * 0.28, y, 0.3), Vector3(0, 0.35, 0), 0.55, 0.42, 0.36, Color(EMBER, 1.0), 1.0, 0.0, 0.0, 0.0, 0.0)
			out.burst(Sprites.SPARK, Sprites.FACE, at + Vector3(0, y, 0.2), 3, 1.4, 1.0, 0.13, Color(EMBER, 1.0), 1.0, -1.4)
			out.fly(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(s.rng.randf_range(-0.4, 0.4), y, 0), Vector3(s.rng.randf_range(-0.6, 0.6), 1.3, 0), 2.2, 0.26, 0.06, Color(0.8, 0.6, 0.42), 0.5, -0.1, 0.8, 3.0))
	s.later(1.25, func() -> void:
		s.flash(at + Vector3(0, 1.2, 0), EMBER, 3.0, 0.9, 5.0)
		out.fly(Sprites.LETTER, Sprites.FACE, at + Vector3(0, 1.3 * size, 0.2), Vector3(0, 0.5, 0), 1.5, 0.5, 0.42, Color(1.0, 0.86, 0.66), 0.8, 0.0, 0.0, 0.0, 0.0)
		out.mark(Sprites.MIST, at, 2.0, 20.0, Color(0.05, 0.04, 0.045, 0.85), s.rng.randf() * TAU)
		out.mark(Sprites.STRING, at + Vector3(0.1, 0, 0.3), 0.9, 5.0, Color(EMBER, 0.7), 0.2, 1.0)
		s.puff(at, 3, 1.0, 0.45, ASH))

## Cüruf (son yarı): çekirdek soğur; kızıldan bakıra, sonra yeşil cama döner ve boydan boya çatlar.
static func _slag(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	var size: float = d["size"]
	d["kor"] = 1.0
	own.shed(d, "hokka", at, 1.2, 2.2)
	s.flash(at + Vector3(0, 0.6, 0), EMBER, 2.4, 1.0, 4.0)
	for n in 4:
		s.later(n * 0.18, func() -> void: out.fly(Sprites.MIST, Sprites.FACE, at + Vector3(s.rng.randf_range(-0.3, 0.3), 0.4, 0), Vector3(0.1, 1.3, 0), 1.0, 0.4, 1.0, Color(0.86, 0.86, 0.88, 0.45), 0.15))
	s.later(0.85, func() -> void:
		out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 0.5 * size, 0.2), Vector3.ZERO, 0.3, 0.5, 1.4, Color(0.6, 0.95, 0.85, 0.9), 1.0)
		out.burst(Sprites.GLASS, Sprites.TUMBLE, at + Vector3(0, 0.5 * size, 0), 7, 3.0, 5.0, 0.28 * size, Color(0.5, 0.85, 0.75), 0.3, 12.0)
		out.mark(Sprites.CRACK, at, 1.6 * size, 16.0, Color(0.5, 0.85, 0.75, 0.6), s.rng.randf() * TAU, 0.3)
		out.mark(Sprites.MIST, at, 1.9 * size, 20.0, Color(0.02, 0.02, 0.025, 0.85), s.rng.randf() * TAU)
		s.say("cam_catlar"))
