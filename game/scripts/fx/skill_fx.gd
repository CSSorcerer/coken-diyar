extends RefCounted
## Yetenekler (GDD 15): yükleme, salınım, çarpma, sönme. Hasar skill_book.gd'de basıldığı anda verilir; burası yalnız gösterir.
## Çevre: yıkım mumu kısar ve küçük süsü kırar (ruin_links.gd), hava dalgası otu yatırır.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const GOLD := Color(1.0, 0.74, 0.36)
const FIRE := Color(1.0, 0.5, 0.16)
const FLIGHT := 0.13 ## Kolinin uçuşu; hasardan gözle seçilmeyecek kadar geç.

var s: Node3D
var _parcels: Array[Dictionary] = [] ## Havadaki koliler.
var _story := -1 ## Son açılan kolinin öyküsü; art arda aynısı çıkmaz.
var _sliding := false

func start() -> void:
	var book: RefCounted = s.main.skill_view.book
	book.landed.connect(_landed)
	book.burned.connect(_burned)

func enter() -> void:
	_parcels.clear()
	_sliding = false

func _lantern() -> Vector3:
	return s.main.player.get_node("Model").lantern_at()

func _landed(at: Vector3, radius: float, behavior: String) -> void:
	if s.main.class_id != "CHR_001": # Öteki sınıfların görüntüsü kendi dosyasında (skills/view_*.gd).
		return
	if behavior == "patlama":
		_light_burst(at, radius)
	else:
		_throw(at, radius)

# --- Işık Patlaması: fener içine çeker, yemini yere çizer, halka hâlinde boşalır, altın toz kalır ---

func _light_burst(at: Vector3, radius: float) -> void:
	var out: Sprites = s.sprites
	var lamp := _lantern()
	out.mark(Sprites.SIGIL, at, radius * 0.9, 1.5, Color(GOLD, 1.0), 0.4, 1.0, 2.1)
	for n in 8: # Yükleme: çevredeki ışık fenere akar.
		var from := lamp + Vector3(cos(n * 0.785), 0.2, sin(n * 0.785)) * 1.6
		out.fly(Sprites.TRAIL, Sprites.STREAK, from, (lamp - from) * 9.0, 0.12, 0.9, 0.3, Color(GOLD, 1.0), 1.0)
	out.fly(Sprites.SWIRL, Sprites.FACE, lamp, Vector3.ZERO, 0.3, 1.9, 0.2, Color(GOLD, 1.0), 1.0, 0.0, 0.0, -16.0)
	s.lamp_boost = 3.2
	s.flash(at + Vector3(0, 1.6, 0), GOLD, 6.5, 0.6, radius * 2.2)
	s.later(0.07, func() -> void: _release(at, radius))
	s.say("patlama")

func _release(at: Vector3, radius: float) -> void:
	var out: Sprites = s.sprites
	out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 0.9, 0), Vector3.ZERO, 0.22, 1.5, radius * 1.7, Color(GOLD, 0.85), 1.0)
	out.mark(Sprites.RING, at, 0.6, 0.5, Color(1.0, 0.9, 0.62, 1.0), 0.0, 1.0, radius * 3.7)
	out.mark(Sprites.PUFFRING, at, 1.0, 0.8, Color(s.dust_tone(), 0.6), 1.0, 0.0, radius * 2.2)
	out.mark(Sprites.CRACK, at, radius * 1.5, 1.0, Color(GOLD, 0.8), s.rng.randf() * TAU, 1.0)
	out.mark(Sprites.MIST, at, radius * 1.9, 8.0, Color(0.05, 0.035, 0.02, 0.55), s.rng.randf() * TAU) # İs lekesi.
	var count := 18
	for n in count: # Dışa doğru koşan alev dilleri halkayı taşır.
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * (n + s.rng.randf() * 0.5) / count)
		out.fly(Sprites.TONGUE + n % 2, Sprites.FACE, at + way * 0.7 + Vector3(0, 0.45, 0), way * radius * 4.0, 0.5, 1.0, 0.45, Color(GOLD.lerp(FIRE, s.rng.randf() * 0.6), 1.0), 1.0, 0.0, 3.6, 0.0, s.rng.randf_range(-0.3, 0.3))
	for n in 10: # Sönme: altın toz bir süre daha havada asılı kalır.
		var spot := at + Vector3.RIGHT.rotated(Vector3.UP, s.rng.randf() * TAU) * radius * sqrt(s.rng.randf())
		out.fly(Sprites.SPARK, Sprites.FACE, spot + Vector3(0, 0.3, 0), Vector3(s.rng.randf_range(-0.2, 0.2), s.rng.randf_range(0.5, 1.1), 0), s.rng.randf_range(1.4, 2.4), 0.2, 0.08, Color(GOLD, 0.9), 1.0, -0.1, 0.4, 2.0)
	s.gust(at, radius * 2.0, 1.2, 0.8)

# --- Koli Fırlat: koli uçar, parçalanır; içinden birinin yarım kalan işi saçılır ---

func _throw(at: Vector3, radius: float) -> void:
	var from: Vector3 = s.hero() + Vector3(0, 1.5, 0)
	s.puff(s.hero(), 3, 0.7, 0.35)
	_parcels.append({"from": from, "to": at, "t": 0.0, "radius": radius, "turn": s.rng.randf() * TAU})
	s.main.player.get_node("Model").drop_parcel(FLIGHT + 0.5)

func _open(at: Vector3, radius: float) -> void:
	var out: Sprites = s.sprites
	var stories: Array = s.cfg["koli_oykuleri"]
	_story = (_story + s.rng.randi_range(1, stories.size() - 1)) % stories.size()
	var high := at + Vector3(0, 0.5, 0)
	out.fly(Sprites.FLASH, Sprites.FACE, high, Vector3.ZERO, 0.16, 0.9, radius * 1.3, Color(1.0, 0.86, 0.6, 0.9), 1.0)
	out.mark(Sprites.PUFFRING, at, 0.8, 0.7, Color(s.dust_tone(), 0.75), 0.0, 0.0, radius * 2.4)
	out.mark(Sprites.CRACK, at, radius * 1.1, 10.0, Color(0, 0, 0, 0.75), s.rng.randf() * TAU)
	out.burst(Sprites.BOARD, Sprites.TUMBLE, high, 6, 4.6, 9.0, 0.66, Color.WHITE, 0.0, 13.0)
	out.burst(Sprites.STRING, Sprites.TUMBLE, high, 2, 3.0, 7.0, 0.5, Color.WHITE, 0.0, 8.0, Vector3.ZERO, 1.6)
	for n in (stories[_story] as Array).size(): # İçindekiler: önce eşya, sonra kâğıt; kâğıt geç iner.
		var thing: int = cell_of(stories[_story][n])
		out.burst(thing, Sprites.TUMBLE, high, 1 if n == 0 else 2, 2.6, 14.0, 0.8 if n == 0 else 0.62, Color.WHITE, 0.0, 10.0 if n == 0 else 3.4, Vector3.ZERO, 1.2 if n == 0 else 2.4)
	out.burst(Sprites.LETTER, Sprites.TUMBLE, high, 3, 3.4, 8.0, 0.46, Color.WHITE, 0.0, 2.6, Vector3.ZERO, 2.2)
	s.flash(high, Color(1.0, 0.8, 0.5), 3.4, 0.3, 5.5)
	s.gust(at, radius * 1.7, 0.9)
	s.shaken.emit(0.14)
	s.say("koli")

static func cell_of(word: String) -> int:
	return {"SOCK": Sprites.SOCK, "LETTER": Sprites.LETTER, "STRAW": Sprites.STRAW, "HORSE": Sprites.HORSE, "PHOTO": Sprites.PHOTO, "STRING": Sprites.STRING,
		"KEY": Sprites.KEY, "ENVELOPE": Sprites.ENVELOPE, "BREAD": Sprites.BREAD, "CLOTH": Sprites.CLOTH, "FEATHER": Sprites.FEATHER}[word]

func tick(delta: float) -> void:
	for n in range(_parcels.size() - 1, -1, -1):
		var p := _parcels[n]
		p["t"] += delta
		var t: float = minf(p["t"] / FLIGHT, 1.0)
		var at: Vector3 = (p["from"] as Vector3).lerp(p["to"], t) + Vector3(0, sin(t * PI) * 1.1, 0)
		s.sprites.now(Sprites.BOARD, Sprites.FACE, at, 0.85, 0.85, Color(1.0, 0.95, 0.85), 0.0, p["turn"] + t * 7.0)
		s.sprites.now(Sprites.TRAIL, Sprites.STREAK, at, 1.8, 1.8, Color(1.0, 0.8, 0.5, 0.5), 1.0, 0.0, (p["to"] as Vector3) - (p["from"] as Vector3))
		if t >= 1.0:
			_parcels.remove_at(n)
			_open(p["to"], p["radius"])
	if s.field():
		_trail()

# --- Fren İzi: topuktan kıvılcım, yerde yanan şerit, sönerken duman ---

func _burned(at: Vector3) -> void:
	var out: Sprites = s.sprites
	var way := Vector3(s.main.player.facing.x, 0, s.main.player.facing.y)
	if not _sliding:
		_sliding = true
		s.gust(at, 2.6, 0.9)
		s.puff(at, 4, 0.9, 0.4)
		s.lamp_boost = 1.4
		s.say("iz")
	if s.standing(at):
		for side: float in [-0.16, 0.16]:
			out.mark(Sprites.TRAIL, at + way.cross(Vector3.UP) * side, 1.1, 8.0, Color(0.03, 0.02, 0.02, 0.85), atan2(way.z, way.x))
	out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.12, 0), 3, 3.6, 0.45, 0.3, Color(FIRE, 1.0), 1.0, 11.0, -way)

func _trail() -> void:
	var trail: Array[Dictionary] = s.main.skill_view.book.trail
	if trail.is_empty():
		if _sliding:
			s.say("iz_soner")
		_sliding = false
		return
	var out: Sprites = s.sprites
	for n in trail.size():
		var at: Vector3 = trail[n]["pos"]
		var hot := clampf(trail[n]["left"] / 0.7, 0.0, 1.0)
		var seed_value := at.x * 7.1 + at.z * 3.3
		var beat := 0.5 + 0.5 * sin(out.clock * 13.0 + seed_value) * sin(out.clock * 7.7 + seed_value * 2.0)
		if n % 2 == 0:
			out.now(Sprites.GLOW, Sprites.FLAT, at + Vector3(0, 0.13, 0), 2.3, 2.3, Color(FIRE, 0.42 * hot), 1.0)
		out.now(Sprites.TONGUE + n % 2, Sprites.FACE, at + Vector3(sin(seed_value) * 0.2, 0.34 * hot, cos(seed_value) * 0.2), (0.65 + 0.4 * beat) * hot, (0.65 + 0.4 * beat) * hot, Color(FIRE.lerp(GOLD, beat * 0.5), 0.95 * hot), 1.0, sin(out.clock * 5.0 + seed_value) * 0.25)
	if s.rng.randf() < 0.08:
		var spot: Vector3 = trail[s.rng.randi_range(0, trail.size() - 1)]["pos"]
		out.fly(Sprites.SPARK, Sprites.FACE, spot + Vector3(0, 0.4, 0), Vector3(s.rng.randf_range(-0.3, 0.3), 1.6, 0), 1.0, 0.18, 0.05, Color(FIRE, 1.0), 1.0, 0.4, 0.3, 4.0)
