extends RefCounted
## İkinci bölümün canavarları nasıl ölür ve vurulunca ne döker (deaths.gd, hits.gd çağırır). Her biri, içinde ne taşıdığını gösterir.
## `s`: olay sahnesi (stage.gd), `own`: deaths.gd (kopan parça ve soğuyan ışık).

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const SPORE := Color(0.86, 0.8, 0.36)
const WORD := Color(0.4, 0.74, 1.0) ## Gömülü mektubun ışığı.
const WARM := Color(1.0, 0.66, 0.28)
## Gövde -> [savrulma payı, vuruşun yüksekliği].
const BODIES := {"mantar": [1.35, 0.5], "can": [0.45, 1.1], "kok": [0.7, 0.8], "tuy": [1.6, 1.4], "kutuk": [0.35, 0.8], "pelerin": [0.9, 1.2], "kitap": [0.08, 2.0]}

## Kopan şey gövdenin neden yapıldığını söyler.
static func impact(s: Node3D, body: String, at: Vector3, way: Vector3, share: float) -> void:
	var out: Sprites = s.sprites
	match body:
		"mantar":
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 2, 3.0, 1.6, 0.15, Color(0.72, 0.5, 0.66), 0.0, 11.0, way)
			s.puff(at, 2, 0.5, 0.35, SPORE, way * 0.6)
		"can": # Pirinç kıvılcımı ve yosun; vurulan çan yine ses vermez.
			out.burst(Sprites.SPARK, Sprites.STREAK, at, 4, 5.4, 0.5, 0.34, Color(1.0, 0.8, 0.4), 1.0, 14.0, -way)
			out.burst(Sprites.MOSS, Sprites.TUMBLE, at, 1, 2.2, 2.2, 0.2, Color.WHITE, 0.0, 9.0, way)
		"kok":
			out.burst(Sprites.STRING, Sprites.TUMBLE, at, 2, 3.0, 2.2, 0.32, Color(0.56, 0.42, 0.36), 0.0, 10.0, way)
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 2, 2.6, 1.8, 0.15, Color.WHITE, 0.0, 12.0, way)
			out.burst(Sprites.SPARK, Sprites.FACE, at, 2, 1.6, 0.7, 0.18, Color(WORD, 1.0), 1.0, -0.5, way)
		"tuy":
			out.burst(Sprites.FEATHER, Sprites.TUMBLE, at, 3, 2.6, 2.4, 0.24, Color(0.74, 0.8, 0.9), 0.0, 2.0, way, 1.8)
			if share > 0.3:
				out.burst(Sprites.LETTER, Sprites.TUMBLE, at, 1, 2.0, 2.4, 0.2, Color.WHITE, 0.0, 3.0, way, 1.8)
		"kutuk":
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 4, 4.0, 2.2, 0.22, Color(0.7, 0.54, 0.4), 0.0, 13.0, way)
			s.puff(at, 1, 0.5, 0.35, Color(0.72, 0.58, 0.42), way * 0.5)
		"pelerin":
			out.burst(Sprites.CLOTH, Sprites.TUMBLE, at, 2, 2.4, 2.6, 0.26, Color(0.72, 0.6, 0.4), 0.0, 4.0, way, 1.8)
			s.puff(at, 1, 0.5, 0.35, Color(0.4, 0.46, 0.7), way * 0.6)
		"kitap": # Kopan her sayfa birinin mektubudur; mühür mumu damlar.
			out.burst(Sprites.LETTER, Sprites.TUMBLE, at, 2 + int(share * 20.0), 3.2, 3.6, 0.32, Color.WHITE, 0.0, 2.8, way, 1.8)
			out.burst(Sprites.DROP, Sprites.STREAK, at, 3, 3.4, 1.6, 0.18, Color(0.8, 0.16, 0.12), 0.0, 13.0, way)

## Yürürken bıraktığı iz.
static func track(s: Node3D, body: String, at: Vector3, side: Vector3, yaw: float, beat: int, rush: bool, size: float) -> void:
	var out: Sprites = s.sprites
	match body:
		"mantar": # Her sekişte bir tutam spor.
			if beat % 4 == 0 and out.rng.randf() < 0.5:
				out.burst(Sprites.PETAL, Sprites.FACE, at + Vector3(0, 0.5 * size, 0), 1, 0.7, 1.1, 0.1, Color(SPORE.lightened(0.3), 0.9), 1.0, 0.5)
		"can":
			out.mark(Sprites.HOOF, at + side, 0.4 * size, 7.0, Color(0.02, 0.02, 0.03, 0.6), yaw)
			s.puff(at + side, 1, 0.5, 0.3)
		"kok": # Kökleri toprağı çizer; arkasından hafif mavi sızar.
			out.mark(Sprites.CLAW, at + side * 1.6, 0.42 * size, 5.0, Color(0.02, 0.02, 0.03, 0.6), yaw)
		"tuy":
			if beat % 6 == 0 and out.rng.randf() < 0.3:
				out.burst(Sprites.FEATHER, Sprites.TUMBLE, at + Vector3(0, 1.3, 0), 1, 0.6, 2.4, 0.2, Color(0.74, 0.8, 0.9), 0.0, 1.2, Vector3.ZERO, 1.8)
		"kutuk": # Tekerlek izi: iki paralel oluk; hızlanınca toprak savurur.
			for edge: float in [-1.0, 1.0]:
				out.mark(Sprites.HOOF, at + side.normalized() * 0.42 * edge * size, 0.3 * size, 8.0, Color(0.02, 0.015, 0.01, 0.65), yaw)
			if rush:
				s.puff(at, 2, 0.8, 0.45)
				out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 2, 2.8, 1.4, 0.18, Color.WHITE, 0.0, 12.0)
				s.shaken.emit(0.05)
		"pelerin": # İki ayak izi yan yana değildir: içinde yürüyen kimse yok, etek sürünür.
			out.mark(Sprites.MIST, at, 0.7 * size, 4.0, Color(0.05, 0.05, 0.1, 0.4), yaw)
		"kitap":
			out.mark(Sprites.CRACK, at + side * 2.0, 1.0, 7.0, Color(0, 0, 0, 0.55), out.rng.randf() * TAU)
			if out.rng.randf() < 0.5: # Eteğinden mektup düşer.
				out.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.6, 0), 1, 1.0, 5.0, 0.3, Color.WHITE, 0.0, 3.0, Vector3.ZERO, 1.6)

static func died(own: RefCounted, body: String, at: Vector3, d: Dictionary) -> void:
	match body:
		"mantar":
			_cap(own.s, at, d)
		"can":
			_bell(own.s, at, d)
		"kok":
			_knot(own, at, d)
		"tuy":
			_pigeon(own, at, d)
		"kutuk":
			_log(own.s, at, d)
		"pelerin":
			_cloak(own, at, d)

## Şapkacık: şişer, puf diye söner. Üstünde bittiği çocuk mektubu en üstte açık kalır.
static func _cap(s: Node3D, at: Vector3, d: Dictionary) -> void:
	var out: Sprites = s.sprites
	var size: float = d["size"]
	var small := size < 0.7
	d["kor"] = 0.35
	s.later(0.2, func() -> void:
		s.puff(at + Vector3(0, 0.3, 0), 3 if small else 6, 1.5 * size, 0.6, SPORE)
		out.burst(Sprites.PETAL, Sprites.FACE, at + Vector3(0, 0.4, 0), 4 if small else 9, 2.4 * size, 1.5, 0.13, Color(SPORE.lightened(0.3), 1.0), 1.0, 0.8, Vector3.ZERO, 1.2)
		out.mark(Sprites.MIST, at, 2.0 * size, 14.0, Color(SPORE * 0.5, 0.6), s.rng.randf() * TAU)
		out.mark(Sprites.PUFFRING, at, 0.7 * size, 0.45, Color(SPORE, 0.8), 0.0, 0.0, 3.4))
	if small: # Bosun harfi: geriye tek bir işaret uçar.
		out.fly(Sprites.RUNE + s.rng.randi_range(0, 1), Sprites.FACE, at + Vector3(0, 0.4, 0), Vector3(0, 1.3, 0), 1.2, 0.4, 0.2, Color(WORD, 0.9), 1.0, 0.0, 0.6, 0.0, 0.0)
	else:
		out.fly(Sprites.PHOTO if s.rng.randf() < 0.3 else Sprites.ENVELOPE, Sprites.TUMBLE, at + Vector3(0, 0.6, 0), Vector3(s.rng.randf_range(-1.0, 1.0), 2.2, s.rng.randf_range(-0.6, 1.0)), 6.0, 0.24, 0.24, Color.WHITE, 0.0, 4.0, 0.8, 4.0)

## Çan Mantarı: devrilirken dili çözülür, son bir gerçek ses çıkar; o sesle içindeki dualar uçar.
static func _bell(s: Node3D, at: Vector3, d: Dictionary) -> void:
	var out: Sprites = s.sprites
	var size: float = d["size"]
	d["kor"] = 0.8
	s.later(0.62, func() -> void:
		for n in 3:
			s.later(n * 0.16, func() -> void: out.mark(Sprites.RING, at, 0.9, 0.9, Color(1.0, 0.86, 0.5, 0.9 - n * 0.2), 0.0, 1.0, 11.0 - n * 2.0))
		out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 0.6, 0), Vector3.ZERO, 0.3, 1.2, 3.0, Color(1.0, 0.86, 0.5, 0.9), 1.0)
		out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 6, 4.0, 2.4, 0.24, Color.WHITE, 0.0, 12.0)
		out.mark(Sprites.CRACK, at, 2.2 * size, 12.0, Color(0, 0, 0, 0.8), s.rng.randf() * TAU)
		s.flash(at + Vector3(0, 0.8, 0), Color(1.0, 0.8, 0.45), 3.6, 0.9, 8.0)
		s.gust(at, 9.0, 1.0, 1.0)
		s.shaken.emit(0.3)
		s.say("can_son_ses")
		for n in 6:
			s.later(0.1 + n * 0.12, func() -> void:
				out.fly(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(s.rng.randf_range(-0.4, 0.4), 0.5, 0), Vector3(s.rng.randf_range(-0.7, 0.7), 1.9, s.rng.randf_range(-0.5, 0.5)), 3.4, 0.28, 0.28, Color(0.8, 0.92, 1.1), 0.4, -0.3, 0.5, 3.0)
				out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 0.7, 0), Vector3(0, 1.4, 0), 1.0, 0.7, 0.2, Color(WORD, 0.6), 1.0)))

## Kökayak: düğüm çözülür, sıktığı mektubu bırakır; altında geldiği delik kalır.
static func _knot(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	var size: float = d["size"]
	d["kor"] = 0.9
	out.mark(Sprites.CLOD, at, 1.5 * size, 16.0, Color(0.0, 0.0, 0.0, 0.9), s.rng.randf() * TAU)
	out.mark(Sprites.CRACK, at, 2.3 * size, 16.0, Color(0, 0, 0, 0.75), s.rng.randf() * TAU)
	for n in 5:
		s.later(0.1 + n * 0.13, func() -> void:
			out.burst(Sprites.STRING, Sprites.TUMBLE, at + Vector3(0, 0.8 - n * 0.1, 0), 2, 2.6, 5.0, 0.42, Color(0.5, 0.38, 0.33), 0.0, 9.0)
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at, 1, 2.0, 2.0, 0.18, Color.WHITE, 0.0, 11.0))
	s.later(0.45, func() -> void:
		own.shed(d, "levha", at, 1.0, 2.0, true)
		out.fly(Sprites.ENVELOPE, Sprites.TUMBLE, at + Vector3(0, 0.8, 0), Vector3(0.3, 1.6, 0.4), 7.0, 0.32, 0.32, Color.WHITE, 0.0, 2.4, 1.0, 2.0)
		out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 0.8, 0), Vector3(0.3, 0.7, 0.4), 1.6, 1.5, 0.3, Color(WORD, 0.8), 1.0)
		s.flash(at + Vector3(0, 0.9, 0), WORD, 2.6, 1.0, 5.0))

## Yitik Güvercin: tüy saçılır, bacağındaki zarf nihayet açılır.
static func _pigeon(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	d["kor"] = 0.4
	out.burst(Sprites.FEATHER, Sprites.TUMBLE, at + Vector3(0, 1.3, 0), 9, 3.0, 3.6, 0.26, Color(0.74, 0.8, 0.9), 0.0, 1.5, Vector3.ZERO, 1.9)
	own.shed(d, "tup", at, 1.2, 1.6)
	s.later(0.55, func() -> void:
		out.fly(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.7, 0), Vector3(0.2, 1.5, 0.3), 6.0, 0.4, 0.4, Color.WHITE, 0.0, 1.4, 1.2, 1.5)
		out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 0.8, 0), Vector3(0, 0.7, 0), 1.2, 0.5, 1.6, Color(WORD, 0.5), 1.0))

## Kütük: boyuna yarılır; içinde sıkışmış mektuplar ve posta arabasının dingili çıkar. Yerde talaş kalır.
static func _log(s: Node3D, at: Vector3, d: Dictionary) -> void:
	var out: Sprites = s.sprites
	var size: float = d["size"]
	d["kor"] = 0.7
	s.later(0.38, func() -> void:
		out.burst(Sprites.BOARD, Sprites.TUMBLE, at + Vector3(0, 0.7, 0), 3, 3.6, 5.0, 0.5, Color(0.8, 0.66, 0.5), 0.0, 12.0)
		out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.7, 0), 8, 4.6, 3.4, 0.2, Color(0.86, 0.66, 0.46), 0.0, 12.0)
		out.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.8, 0), 6, 3.0, 4.6, 0.28, Color(0.86, 0.95, 1.1), 0.3, 2.4, Vector3.ZERO, 1.6)
		out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 0.7, 0), Vector3.ZERO, 0.24, 0.8, 2.6, Color(WORD, 0.9), 1.0)
		out.mark(Sprites.MIST, at, 3.0 * size, 14.0, Color(0.62, 0.46, 0.3, 0.6), s.rng.randf() * TAU)
		s.puff(at, 5, 1.6, 0.5, Color(0.72, 0.56, 0.4))
		s.flash(at + Vector3(0, 0.8, 0), WORD, 3.0, 0.7, 5.0)
		s.shaken.emit(0.22)
		s.say("kutuk_yarilir"))

## Ödünç Ses: takındığı sesler birer birer ayrılır ve ayrı yönlere gider; boş pelerin yere iner, ödünç feneri titreyip söner.
static func _cloak(own: RefCounted, at: Vector3, d: Dictionary) -> void:
	var s: Node3D = own.s
	var out: Sprites = s.sprites
	d["kor"] = 0.25
	for n in 4:
		s.later(0.1 + n * 0.22, func() -> void:
			var a: float = n * TAU / 4.0 + 0.6
			out.fly(Sprites.GHOST, Sprites.FACE, at + Vector3(0, 1.2 - n * 0.15, 0), Vector3(cos(a) * 1.4, 1.3, sin(a)), 1.8, 0.5, 1.1, Color(WARM.lerp(WORD, n / 3.0), 0.75), 1.0, 0.0, 0.4, 0.4)
			out.mark(Sprites.RIPPLE, at, 0.7, 0.7, Color(WARM, 0.6), 0.0, 1.0, 4.0))
	own._cool(own.shed(d, "fener", at, 1.1, 1.6), 3.0)
	out.burst(Sprites.CLOTH, Sprites.TUMBLE, at + Vector3(0, 1.0, 0), 4, 1.8, 3.0, 0.32, Color(0.72, 0.6, 0.4), 0.0, 3.0, Vector3.ZERO, 2.0)
	s.later(0.9, func() -> void: s.puff(at, 4, 1.0, 0.4))
