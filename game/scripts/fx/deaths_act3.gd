extends RefCounted
## Üçüncü bölümün canavarları nasıl ölür, vurulunca ne döker, yürürken ne bırakır. Hepsi aynı anda donmuş bir vardiyadan kalmadır.
## `s`: olay sahnesi (stage.gd), `own`: deaths.gd (kopan parça ve soğuyan ışık). Modelde kesimi olmayan parça sessizce atlanır.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const ICE := Color(0.72, 0.92, 1.0)
const COAL := Color(0.16, 0.15, 0.19)
const OIL := Color(1.0, 0.66, 0.26)
const SONG := Color(1.0, 0.82, 0.36)
const TIN := Color(0.72, 0.78, 0.86) ## İsim plakası.
## Gövde -> [savrulma payı, vuruşun yüksekliği].
const BODIES := {"madenci": [0.9, 1.1], "yutan": [1.0, 0.8], "kus_kafesi": [0.8, 1.2], "komur_vagonu": [0.2, 0.8], "ocak_ati": [0.55, 1.0], "buz_rahibe": [0.12, 1.3], "asansor": [0.07, 2.0]}

static func impact(s: Node3D, body: String, at: Vector3, way: Vector3, share: float) -> void:
	var out: Sprites = s.sprites
	match body:
		"madenci": # Paltosunun buzu kırılır; ağır darbede cebinden bir şey düşer.
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 3, 3.2, 1.6, 0.15, ICE, 0.3, 12.0, way)
			out.burst(Sprites.CLOTH, Sprites.TUMBLE, at, 1, 2.0, 2.2, 0.2, Color(0.5, 0.42, 0.36), 0.0, 5.0, way, 1.6)
			if share > 0.4:
				out.burst([Sprites.ENVELOPE, Sprites.BREAD, Sprites.KEY][s.rng.randi_range(0, 2)], Sprites.TUMBLE, at, 1, 2.0, 3.0, 0.2, Color.WHITE, 0.0, 9.0, way)
		"yutan": # İçtiği yağ sızar.
			out.burst(Sprites.DROP, Sprites.STREAK, at, 4, 3.4, 1.2, 0.17, Color(OIL, 1.0), 0.8, 12.0, way)
			s.puff(at, 1, 0.5, 0.4, COAL, way * 0.5)
		"kus_kafesi":
			out.burst(Sprites.SPARK, Sprites.STREAK, at, 3, 4.6, 0.4, 0.3, Color(1.0, 0.85, 0.5), 1.0, 13.0, -way)
			out.burst(Sprites.FEATHER, Sprites.TUMBLE, at, 2, 2.0, 2.4, 0.2, SONG, 0.15, 2.0, way, 1.8)
		"komur_vagonu":
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 3, 3.6, 1.8, 0.18, COAL, 0.0, 13.0, way)
			out.burst(Sprites.SPARK, Sprites.STREAK, at, 4, 5.4, 0.5, 0.32, Color(1.0, 0.72, 0.35), 1.0, 14.0, -way)
			if share > 0.2:
				out.burst(Sprites.BOARD, Sprites.TUMBLE, at, 1, 2.6, 2.6, 0.32, Color(0.7, 0.56, 0.44), 0.0, 12.0, way)
		"ocak_ati":
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 2, 2.8, 1.6, 0.14, ICE, 0.3, 12.0, way)
			out.burst(Sprites.STRAW, Sprites.TUMBLE, at, 2, 2.2, 2.0, 0.22, Color(0.62, 0.5, 0.42), 0.0, 5.0, way, 1.4) # Yelesi.
			s.puff(at + Vector3(0, 0.5, 0), 1, 0.5, 0.35, Color(0.9, 0.96, 1.0), Vector3(0, 0.5, 0))
		"buz_rahibe":
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 4, 3.8, 1.8, 0.2, ICE, 0.4, 13.0, way)
			out.burst(Sprites.GLASS, Sprites.TUMBLE, at, 1, 3.0, 1.8, 0.24, ICE.lightened(0.2), 0.3, 13.0, way)
		"asansor": # Kafes çınlar: demir kıvılcımı, sakalından sarkıt, lambasından bir ışık sızıntısı.
			out.burst(Sprites.SPARK, Sprites.STREAK, at, 5, 6.0, 0.5, 0.4, Color(1.0, 0.8, 0.45), 1.0, 14.0, -way)
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 2 + int(share * 20.0), 3.4, 2.0, 0.24, ICE, 0.35, 13.0, way)
			out.burst(Sprites.PETAL, Sprites.FACE, at, 2, 1.4, 1.0, 0.16, Color(OIL, 1.0), 1.0, -0.6)

## Yürürken bıraktığı iz.
static func track(s: Node3D, body: String, at: Vector3, side: Vector3, yaw: float, beat: int, rush: bool, size: float) -> void:
	var out: Sprites = s.sprites
	match body:
		"madenci":
			out.mark(Sprites.SOLE, at + side, 0.34 * size, 6.0, Color(ICE, 0.5), yaw, 0.15) # Bastığı yer donar.
			if beat % 5 == 0: # Kazması sürünür.
				out.mark(Sprites.CLAW, at - side * 1.6, 0.4 * size, 5.0, Color(0.03, 0.03, 0.05, 0.6), yaw)
		"yutan":
			out.mark(Sprites.CLAW, at + side * 1.3, 0.34 * size, 4.0, Color(0.02, 0.015, 0.03, 0.6), yaw)
			if beat % 4 == 0 and out.rng.randf() < 0.5: # Karnından damlayan yağ.
				out.mark(Sprites.DROP, at, 0.2, 7.0, Color(OIL * 0.7, 0.8), out.rng.randf() * TAU, 0.5)
		"kus_kafesi":
			out.mark(Sprites.STRING, at + side, 0.34 * size, 5.0, Color(0.5, 0.42, 0.26, 0.6), yaw)
			if beat % 6 == 0:
				out.burst(Sprites.FEATHER, Sprites.TUMBLE, at + Vector3(0, 1.0, 0), 1, 0.5, 2.2, 0.16, SONG, 0.1, 1.4, Vector3.ZERO, 1.8)
		"komur_vagonu":
			for edge: float in [-1.0, 1.0]:
				out.mark(Sprites.HOOF, at + side.normalized() * 0.4 * edge * size, 0.26 * size, 8.0, Color(0.02, 0.02, 0.03, 0.65), yaw)
			if rush:
				out.burst(Sprites.CLOD, Sprites.TUMBLE, at + Vector3(0, 0.8, 0), 2, 2.2, 1.8, 0.15, COAL, 0.0, 12.0)
				out.burst(Sprites.SPARK, Sprites.STREAK, at, 3, 3.2, 0.4, 0.28, Color(1.0, 0.75, 0.35), 1.0, 11.0)
				s.shaken.emit(0.05)
		"ocak_ati": # Her nal izi küçük bir buz aynasıdır.
			out.mark(Sprites.HOOF, at + side, 0.36 * size, 7.0, Color(ICE, 0.75), yaw, 0.3)
			if beat % 8 == 0:
				out.fly(Sprites.MIST, Sprites.FACE, at + Vector3(0, 1.1, 0), Vector3(0, 0.3, 0), 0.9, 0.2, 0.7, Color(0.92, 0.97, 1.0, 0.4), 0.1)
		"asansor":
			out.mark(Sprites.CRACK, at + side * 2.2, 1.5, 9.0, Color(0.85, 0.96, 1.0, 0.75), out.rng.randf() * TAU)
			s.puff(at + side * 2.2, 2, 0.9, 0.35, Color(0.85, 0.93, 1.0))
			s.shaken.emit(0.07)

static func died(own: RefCounted, body: String, at: Vector3, d: Dictionary) -> void:
	match body:
		"madenci":
			_shiftman(own, at, d)
		"yutan":
			_eater(own, at, d)
		"kus_kafesi":
			_cage(own, at, d)
		"komur_vagonu":
			_tub(own, at, d)
		"ocak_ati":
			_pony(own, at, d)
		"buz_rahibe":
			_sister(own, at, d)

static func _ice(s: Node3D, at: Vector3, count: int, power: float, size: float) -> void:
	s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, at, count, power, 3.0, 0.22 * size, ICE, 0.3, 12.0)
	s.sprites.burst(Sprites.SPARK, Sprites.FACE, at, count / 2, power * 0.5, 0.9, 0.13, Color(ICE, 1.0), 1.0, 4.0)

## Vardiyacı: heykel gibi kırılır; kasktaki alev söner, isim plakası döne döne yere düşer ve bir an parlar.
static func _shiftman(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	var size: float = d["size"]
	d["kor"] = 0.3
	s.later(0.22, func() -> void:
		_ice(s, at + Vector3(0, 0.9 * size, 0), 12, 4.0, size)
		out.mark(Sprites.FROST, at, 2.2 * size, 14.0, Color(ICE, 0.7), s.rng.randf() * TAU, 0.15)
		out.mark(Sprites.PUFFRING, at, 0.8, 0.5, Color(ICE, 0.8), 0.0, 0.2, 2.8)
		out.fly(Sprites.TONGUE, Sprites.FACE, at + Vector3(0, 1.6 * size, 0), Vector3(0, 0.8, 0), 0.7, 0.35, 0.1, Color(OIL, 0.9), 1.0)
		s.puff(at, 3, 1.0, 0.4, Color(0.85, 0.93, 1.0)))
	own.shed(d, "kazma", at, 1.8, 2.4, true)
	own.shed(d, "kask", at, 1.4, 2.6)
	s.later(0.35, func() -> void:
		var side: float = s.rng.randf_range(-0.6, 0.6)
		out.fly(Sprites.COIN, Sprites.TUMBLE, at + Vector3(0, 1.0, 0), Vector3(side, 2.4, 0.5), 9.0, 0.3, 0.3, TIN, 0.15, 10.0, 0.4, 9.0)
		s.later(0.75, func() -> void: # Adı okunacak kadar.
			out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(side * 0.6, 0.2, 0.4), Vector3.ZERO, 0.4, 0.2, 0.7, Color(1.0, 0.95, 0.8, 0.9), 1.0)
			s.say("plaka_isim")))

## Fener Yutan: içtiği bütün ışık birden geri çıkar; üç saniye çevre aydınlanır. Çok yuttuysa daha büyük.
static func _eater(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	var full := 1.0 + 0.35 * minf(float(d.get("yuttu", 0)), 3.0)
	d["kor"] = 0.4
	s.later(0.3, func() -> void:
		var mid := at + Vector3(0, 0.7, 0)
		out.fly(Sprites.FLASH, Sprites.FACE, mid, Vector3.ZERO, 0.3, 1.0, 3.6 * full, Color(OIL, 1.0), 1.0)
		out.fly(Sprites.GLOW, Sprites.FACE, mid, Vector3(0, 0.25, 0), 3.0, 3.4 * full, 1.0, Color(OIL, 0.7), 1.0)
		s.flash(mid + Vector3(0, 0.8, 0), OIL, 5.0 * full, 3.0, 9.0 * full)
		out.burst(Sprites.DROP, Sprites.STREAK, mid, 12, 4.6, 1.2, 0.2, Color(OIL, 1.0), 0.9, 12.0)
		out.burst(Sprites.TONGUE, Sprites.FACE, mid, 5, 2.0, 0.8, 0.5, Color(OIL, 0.95), 1.0, -2.0)
		out.mark(Sprites.MIST, at, 2.4 * full, 20.0, Color(0.03, 0.02, 0.03, 0.85), s.rng.randf() * TAU) # Yağ lekesi.
		s.gust(at, 5.0, 0.7)
		s.shaken.emit(0.15)
		for n in 3 + int(d.get("yuttu", 0)): # Işıklar geldikleri lambalara doğru dağılır.
			var a: float = s.rng.randf() * TAU
			out.fly(Sprites.PETAL, Sprites.FACE, mid, Vector3(cos(a) * 2.2, 1.2, sin(a) * 2.2), 1.8, 0.3, 0.1, Color(OIL, 1.0), 1.0, 0.0, 0.6))
	own.shed(d, "karin", at, 1.2, 1.8)

## Kanarya: kapısı açılır, içindeki boşluk nihayet uçup gider. Şarkı değil, sessizlik kalır.
static func _cage(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	d["kor"] = 0.6
	own.shed(d, "kapi", at, 1.6, 1.4)
	s.later(0.5, func() -> void:
		out.burst(Sprites.FEATHER, Sprites.TUMBLE, at + Vector3(0, 1.1, 0), 8, 2.2, 3.8, 0.24, SONG, 0.15, 1.3, Vector3.ZERO, 1.9)
		for n in 3: # Kuş biçimli boşluk kanat çırparak yükselir.
			s.later(n * 0.3, func() -> void: out.fly(Sprites.CROW + n % 2, Sprites.FACE, at + Vector3(n * 0.4, 1.4 + n * 0.9, 0), Vector3(1.3, 3.0, -0.6), 0.55, 0.7, 0.6, Color(SONG, 0.85 - n * 0.2), 1.0, 0.0, 0.0, 0.0, 0.0))
		out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 1.2, 0), Vector3(0, 1.0, 0), 1.4, 1.2, 0.4, Color(SONG, 0.6), 1.0)
		out.mark(Sprites.RIPPLE, at, 5.0, 1.2, Color(SONG, 0.5), 0.0, 1.0, 0.1) # Halka içe kapanır: ses biter.
		s.say("sarki_biter"))

## Vagon: devrilir, yükü saçılır; altından kömür değil sökülen buz çıkar. Tekerleği bir süre kendi kendine döner.
static func _tub(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	d["kor"] = 1.2
	own.shed(d, "tekerlek", at, 2.4, 2.2)
	s.later(0.25, func() -> void:
		out.burst(Sprites.CLOD, Sprites.TUMBLE, at + Vector3(0, 0.8, 0), 14, 4.6, 4.0, 0.26, COAL, 0.0, 12.0)
		out.burst(Sprites.BOARD, Sprites.TUMBLE, at + Vector3(0, 0.8, 0), 3, 3.4, 4.0, 0.44, Color(0.7, 0.56, 0.44), 0.0, 12.0)
		out.mark(Sprites.MIST, at, 3.4, 20.0, Color(0.02, 0.02, 0.03, 0.85), s.rng.randf() * TAU)
		s.puff(at, 7, 1.8, 0.55, COAL)
		s.gust(at, 5.0, 0.8)
		s.shaken.emit(0.3))
	s.later(0.55, func() -> void: _ice(s, at + Vector3(0, 0.7, 0), 9, 3.6, 1.3))
	for n in 5: # Boşta dönen tekerlek yavaşlar.
		s.later(0.5 + n * n * 0.09 + n * 0.16, func() -> void:
			out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0.4, 0.7, 0), 2, 1.8 - n * 0.25, 0.35, 0.2, Color(1.0, 0.75, 0.35), 1.0, 9.0)
			s.say("tekerlek_doner"))

## Ocak Atı: diz çöker, yavaşça yatar. Son nefesi buhar olur; üstüne bir an, hiç görmediği güneşin ışığı düşer.
static func _pony(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	d["kor"] = 2.6
	d["yavas"] = 0.8
	s.later(0.7, func() -> void:
		s.puff(at, 4, 1.1, 0.4)
		_ice(s, at + Vector3(0, 0.4, 0), 5, 2.0, 1.0))
	for n in 3:
		s.later(0.6 + n * 0.8, func() -> void: out.fly(Sprites.MIST, Sprites.FACE, at + Vector3(0.5, 0.5, 0.3), Vector3(0.35, 0.35, 0), 1.4, 0.2, 0.8 - n * 0.15, Color(0.92, 0.97, 1.0, 0.5 - n * 0.12), 0.1))
	s.later(1.9, func() -> void:
		s.flash(at + Vector3(0, 2.4, 0), Color(1.0, 0.84, 0.5), 2.6, 2.4, 6.0)
		out.fly(Sprites.BEAM, Sprites.STAND, at, Vector3.ZERO, 2.2, 1.6, 4.0, Color(1.0, 0.86, 0.52, 0.45), 1.0, 0.0, 0.0, 0.0, 0.0)
		out.burst(Sprites.PETAL, Sprites.FACE, at + Vector3(0, 0.5, 0), 7, 0.6, 2.2, 0.12, Color(1.0, 0.86, 0.5), 1.0, -0.9))
	out.mark(Sprites.FROST, at, 2.4, 16.0, Color(ICE, 0.6), s.rng.randf() * TAU, 0.15)

## Sarkıt: boydan boya çatlar, iki yana düşer; kazınmış duası ve ellerindeki plakalar yere iner.
static func _sister(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	d["kor"] = 0.8
	for n in 3: # Çatlak yukarı tırmanır.
		s.later(n * 0.14, func() -> void: out.fly(Sprites.CRACK, Sprites.FACE, at + Vector3(0, 0.6 + n * 0.7, 0.4), Vector3.ZERO, 0.5, 0.8, 1.0, Color(0.95, 0.99, 1.0, 0.95), 1.0))
	own.shed(d, "pece", at, 1.4, 1.2)
	s.later(0.55, func() -> void:
		_ice(s, at + Vector3(0, 1.2, 0), 14, 4.4, 1.5)
		out.burst(Sprites.GLASS, Sprites.TUMBLE, at + Vector3(0, 1.0, 0), 5, 3.4, 3.6, 0.34, ICE.lightened(0.2), 0.3, 12.0)
		out.burst(Sprites.COIN, Sprites.TUMBLE, at + Vector3(0, 0.9, 0), 4, 2.2, 5.0, 0.2, TIN, 0.1, 11.0)
		out.mark(Sprites.CRACK, at, 2.8, 14.0, Color(0.85, 0.96, 1.0, 0.8), s.rng.randf() * TAU)
		out.mark(Sprites.FROST, at, 3.2, 14.0, Color(ICE, 0.6), s.rng.randf() * TAU, 0.15)
		out.fly(Sprites.SOUL, Sprites.FACE, at + Vector3(0, 1.0, 0), Vector3(0, 1.6, 0), 2.4, 0.6, 1.2, Color(0.7, 0.9, 1.0, 0.6), 1.0, 0.0, 0.4, 0.0, 0.0)
		s.shaken.emit(0.25)
		s.say("buz_boydan"))
