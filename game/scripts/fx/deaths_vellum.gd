extends RefCounted
## Parşömen Ana'nın ölümü (GDD 17), yaklaşık 8 sn: sayfaları tek tek kopup havada durur, hepsi aynı anda yere iner, kapak kapanır;
## üç saniye tam sessizlik. Arenanın ortasında kapalı kitap kalır.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const WORD := Color(0.4, 0.74, 1.0)
const PAGES := [26, 44, 70]
const HANG := 4.0 ## Bütün sayfalar bu anda bırakılır.
const LAND := 4.65
const QUIET := 7.7

var s: Node3D
var _t := -1.0
var _at := Vector3.ZERO
var _pages: Array[Dictionary] = []

func start(stage: Node3D) -> void:
	s = stage

func clear() -> void:
	_t = -1.0
	_pages.clear()

func active() -> bool:
	return _t >= 0.0

func begin(at: Vector3, d: Dictionary) -> void:
	clear()
	_t = 0.0
	_at = at
	d["kor"] = 3.6
	d["kalsin"] = true # Kapalı kitap arenada kalır.
	var count: int = PAGES[Settings.quality()]
	for n in count:
		var a := n * 2.4
		var r := 1.2 + 5.2 * sqrt(float(n) / count)
		_pages.append({"cik": 0.3 + 3.0 * n / count, "ev": at + Vector3(cos(a) * r, 1.0 + fmod(n * 0.77, 2.4), sin(a) * r * 0.85), "aci": a, "boy": 0.5 + fmod(n * 0.13, 0.22)})

func tick(delta: float) -> void:
	if _t < 0.0:
		return
	var before := _t
	_t += delta
	var out: Sprites = s.sprites
	var hit := func(moment: float) -> bool: return before < moment and _t >= moment
	if hit.call(0.02):
		s.flash(_at + Vector3(0, 2.4, 0), Color(1.0, 0.86, 0.6), 5.0, 1.6, 11.0)
		s.gust(_at, 12.0, 1.0, 1.6)
		s.shaken.emit(0.5)
		out.burst(Sprites.DROP, Sprites.STREAK, _at + Vector3(0, 2.2, 0), 8, 4.0, 1.6, 0.2, Color(0.8, 0.16, 0.12), 0.0, 13.0) # Ağzının mührü çözülür.
		s.main.town.say(TranslationServer.translate("BOS_002_DIE"), 3.4)
	if hit.call(HANG): # Havadaki hiçbir şey kıpırdamaz; sonra hepsi birden bırakılır.
		s.say("sayfalar_birakilir")
	if hit.call(LAND):
		_land()
	if hit.call(QUIET): # Aradığı satır: kapağın altında tek bir ışık yanar ve söner.
		out.fly(Sprites.GLOW, Sprites.FACE, _at + Vector3(0, 0.9, 0.4), Vector3(0, 0.25, 0), 2.6, 1.6, 0.4, Color(1.0, 0.78, 0.4, 0.8), 1.0)
		out.fly(Sprites.PETAL, Sprites.FACE, _at + Vector3(0, 0.9, 0.4), Vector3(0, 0.8, 0), 3.4, 0.3, 0.1, Color(1.0, 0.8, 0.45, 1.0), 1.0, 0.0, 0.3)
		s.say("kitap_kapandi")
		clear()
		return
	if _t < LAND:
		for p in _pages:
			_page(p)

func _page(p: Dictionary) -> void:
	var age: float = _t - float(p["cik"])
	if age <= 0.0:
		return
	var go := 1.0 - exp(-age * 3.2)
	var from := _at + Vector3(0, 2.7, 0)
	var at: Vector3 = from.lerp(p["ev"], go)
	var turn: float = p["aci"] + sin(age * 5.0) * 0.8 * exp(-age * 1.6)
	if _t > HANG:
		var fall := (_t - HANG) / (LAND - HANG)
		at.y = lerpf(at.y, 0.12, fall * fall)
	s.sprites.now(Sprites.LETTER, Sprites.FACE, at, p["boy"], p["boy"], Color(1.0, 0.95, 0.84), 0.55, turn)

## Hepsi aynı anda yere değer.
func _land() -> void:
	var out: Sprites = s.sprites
	for p in _pages:
		out.mark(Sprites.LETTER, p["ev"], float(p["boy"]) * 1.15, 60.0, Color(1.0, 0.95, 0.84), p["aci"], 0.5)
	out.mark(Sprites.PUFFRING, _at, 2.0, 1.2, Color(s.dust_tone(), 0.6), 0.0, 0.0, 5.0)
	s.gust(_at, 14.0, 0.7, 1.4)
	s.shaken.emit(0.35)
	s.say("sayfalar_iner")
	_pages.clear()
