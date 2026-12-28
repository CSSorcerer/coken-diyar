extends RefCounted
## Aşağıdaki Ustabaşı'nın ölümü (GDD 17), yaklaşık 8 sn: yukarıdan, yıllar sonra ilk kez düdük çalar. Başını kaldırır, balyozunu bırakır,
## lambasını kendi eliyle söndürür. Bir an tam karanlık; sonra gölün altında ışıklar yanar ve yukarı doğru gider: vardiya çıkıyor.
## Arenada boş asansör kafesi kalır.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const OIL := Color(1.0, 0.7, 0.32)
const ICE := Color(0.72, 0.92, 1.0)
const WHISTLE := 0.5
const DROP := 1.9 ## Balyoz yere değer.
const SNUFF := 3.1
const RISE := 3.9 ## İlk lamba gölün altında görünür.
const END := 8.6
const LAMPS := [12, 18, 23] ## Yirmi üç lamba; zayıf aygıtta azı.

var s: Node3D
var _t := -1.0
var _at := Vector3.ZERO
var _d := {}

func start(stage: Node3D) -> void:
	s = stage

func clear() -> void:
	_t = -1.0

func active() -> bool:
	return _t >= 0.0

func begin(at: Vector3, d: Dictionary) -> void:
	_t = 0.0
	_at = at
	_d = d
	d["yavas"] = 0.55
	d["kor"] = SNUFF
	d["kalsin"] = true

func tick(delta: float) -> void:
	if _t < 0.0:
		return
	var before := _t
	_t += delta
	var out: Sprites = s.sprites
	var hit := func(moment: float) -> bool: return before < moment and _t >= moment
	if hit.call(0.02): # Bütün buz aynı anda gerilir: ocak nefesini tutar.
		s.flash(_at + Vector3(0, 2.0, 0), OIL, 4.0, 1.0, 9.0)
		out.burst(Sprites.CHIP, Sprites.TUMBLE, _at + Vector3(0, 2.4, 0), 10, 3.4, 2.0, 0.24, ICE, 0.35, 12.0) # Sakalı kırılır.
		s.shaken.emit(0.4)
	if hit.call(WHISTLE):
		s.say("paydos_dudugu")
		s.main.town.say(TranslationServer.translate("BOS_003_DIE"), 3.6)
		for n in 4: # Ses yukarıdan gelir: gölün üstündeki toz halka halka iner.
			s.later(n * 0.32, func() -> void:
				out.mark(Sprites.RING, _at, 3.0, 1.6, Color(1.0, 0.9, 0.66, 0.5 - n * 0.1), 0.0, 1.0, 5.0)
				for k in 4:
					var a: float = s.rng.randf() * TAU
					out.fly(Sprites.MIST, Sprites.FACE, _at + Vector3(cos(a) * 4.0, 5.0, sin(a) * 3.4), Vector3(0, -1.6, 0), 2.0, 0.5, 1.2, Color(0.9, 0.95, 1.0, 0.3), 0.2))
	if hit.call(DROP - 0.4):
		s.parts["deaths"].shed(_d, "balyoz", _at, 1.0, 0.6, true)
	if hit.call(DROP):
		var side := _at + Vector3(1.5, 0, 0.8)
		out.mark(Sprites.CRACK, side, 3.2, 60.0, Color(0.85, 0.96, 1.0, 0.95), 0.7)
		out.burst(Sprites.CHIP, Sprites.TUMBLE, side, 12, 4.4, 2.2, 0.22, ICE, 0.3, 12.0)
		out.burst(Sprites.DROP, Sprites.STREAK, side, 6, 4.0, 0.9, 0.2, Color(0.55, 0.8, 0.95), 0.3, 11.0)
		s.gust(side, 8.0, 0.9, 1.0)
		s.shaken.emit(0.55)
		s.say("balyoz_birakilir")
	if _t < SNUFF: # Kafesindeki lamba, avucu yaklaştıkça kısılır.
		var left := 1.0 - _t / SNUFF
		out.now(Sprites.GLOW, Sprites.FACE, _at + Vector3(0, 1.7, 0.8), 1.4 + 1.6 * left, 0.0, Color(OIL, 0.35 + 0.6 * left * (0.85 + 0.15 * sin(_t * 19.0))), 1.0)
	if hit.call(SNUFF):
		out.fly(Sprites.FLASH, Sprites.FACE, _at + Vector3(0, 1.7, 0.9), Vector3.ZERO, 0.25, 1.6, 0.1, Color(OIL, 1.0), 1.0)
		for n in 5:
			s.later(n * 0.22, func() -> void: out.fly(Sprites.MIST + n % 2, Sprites.FACE, _at + Vector3(0, 1.8, 0.9), Vector3(0.12, 0.9, 0), 2.4, 0.2, 0.9, Color(0.75, 0.78, 0.85, 0.45), 0.0, 0.0, 0.4, 0.3))
		s.say("lamba_kisilir")
	if _t > RISE:
		_shift_goes_up()
	if hit.call(RISE):
		s.say("vardiya_cikar")
	if hit.call(END):
		s.gust(_at, 10.0, 0.5, 1.6)
		clear()

## Buzun altındaki lambalar: önce titrek nokta, sonra sıraya girip aynı yöne, yukarı.
func _shift_goes_up() -> void:
	var out: Sprites = s.sprites
	var count: int = LAMPS[Settings.quality()]
	for n in count:
		var age: float = _t - RISE - n * 0.11
		if age <= 0.0:
			continue
		var a := n * 2.4
		var home := _at + Vector3(cos(a), 0, sin(a) * 0.8) * (1.6 + 5.0 * sqrt(float(n) / count))
		var go := clampf((age - 1.0) / 2.4, 0.0, 1.0)
		var line := _at + Vector3(-5.5 + 0.5 * n, 0, -6.5) # Çıkış galerisi arka kıyıdadır.
		var at := home.lerp(line, go * go) + Vector3(0.05 * sin(age * 5.0 + n), 0.12, 0)
		var glow := minf(age * 1.6, 1.0) * clampf((END - _t) * 1.2, 0.0, 1.0)
		out.now(Sprites.GLOW, Sprites.FLAT, at, 1.5, 0.0, Color(OIL, 0.62 * glow), 1.0)
		if n % 2 == 0 or count < 20:
			out.now(Sprites.SPARK, Sprites.FLAT, at + Vector3(0, 0.02, 0), 0.34, 0.0, Color(1.0, 0.9, 0.66, glow), 1.0, age)
