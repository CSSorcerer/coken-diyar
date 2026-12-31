extends RefCounted
## Ayıklama Makinesi'nin gövdesi ve ölümü (GDD 17 "Ek bosslar"), yaklaşık 8 sn: çan bir kez çalar, kırk gözü sırayla kapanır, son mektup tırmığın
## ucunda kalır; mercek ona bakar, yeşilden altına döner, mektubu boş bir göze koyar. Sönmüş dolap salonda durur, o gözde ışık yanar.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const View := preload("res://game/scripts/enemies/sorting_engine_view.gd")
const World := preload("res://game/scripts/core/world.gd")
const BODIES := {"makine": [0.04, 1.9]}
const BRASS := View.BRASS
const PAPER := View.PAPER
const GOLD := View.GOLD
const WOOD := Color(0.42, 0.27, 0.18)
const ID := "BOS_005"
const SHUT := 0.9 ## İlk göz kapanır.
const EACH := 0.075
const HANG := 4.1 ## Son mektup tırmığın ucunda.
const LOOK := 5.0 ## Mercek altına döner.
const PUT := 6.3 ## Mektup göze varır.
const END := 8.0
const HOLE := 13 ## Mektubun gözü.

var view := View.new()
var s: Node3D
var _t := -1.0
var _at := Vector3.ZERO
var _d := {}
var _rest := {} ## Sönmüş dolap: {"yer", "tohum"}; aynı katta kaldıkça gözü yanar.

func start(stage: Node3D) -> void:
	s = stage
	view.start(stage)

func enter() -> void:
	_t = -1.0
	if not _rest.is_empty() and _rest["tohum"] != s.main.map_seed:
		_rest = {}

func active() -> bool:
	return _t >= 0.0

func begin(at: Vector3, d: Dictionary) -> void:
	_t = 0.0
	_at = at
	_d = d
	d["kor"] = 1e6 # Gözü sönmez, altına döner.
	d["kalsin"] = true

## Gövdedeki gözün yeri: sekiz sütun, beş sıra.
func _hole(n: int) -> Vector3:
	return _at + Basis(Vector3.UP, float(_d["face"])) * Vector3((n % 8 - 3.5) * 0.24, 0.95 + (n / 8) * 0.30, 0.95)

func _side(x: float, y: float, z: float) -> Vector3:
	return _at + Basis(Vector3.UP, float(_d["face"])) * Vector3(x, y, z)

func tick(delta: float) -> void:
	view.tick(delta)
	var out: Sprites = s.sprites
	if not _rest.is_empty() and s.field():
		out.now(Sprites.GLOW, Sprites.FACE, _rest["yer"], 0.9 + 0.08 * sin(out.clock * 2.3), 0.0, Color(GOLD, 0.8), 1.0)
		out.now(Sprites.LETTER, Sprites.FACE, _rest["yer"], 0.2, 0.2, PAPER, 0.8)
	if _t < 0.0:
		return
	var before := _t
	_t += delta
	var hit := func(moment: float) -> bool: return before < moment and _t >= moment
	if hit.call(0.02): # Çan bir kez: ses halkası bütün salonu geçer.
		s.flash(_side(0, 3.7, 0), GOLD, 5.0, 1.4, 12.0)
		s.gust(_at, 18.0, 1.0, 1.8)
		s.shaken.emit(0.5)
		for n in 3:
			s.later(n * 0.2, func() -> void: out.mark(Sprites.RIPPLE, _at, 2.0, 1.6, Color(BRASS, 0.8 - n * 0.2), 0.0, 1.0, 12.0))
		out.burst(Sprites.COIN, Sprites.TUMBLE, _side(0, 2.0, 0.8), 8, 3.6, 2.6, 0.2, BRASS, 0.2, 12.0)
	if _t < PUT: # Kırk göz: her biri kendi küçük ışığıyla, sırayla kapanır.
		var shut := floori((_t - SHUT) / EACH)
		var was := floori((before - SHUT) / EACH)
		for n in 40:
			if n > shut or _t < SHUT:
				out.now(Sprites.GLOW, Sprites.FACE, _hole(n), 0.26, 0.0, Color(World.eye(), 0.75), 1.0)
		if _t >= SHUT and shut != was and shut < 40:
			out.burst(Sprites.CHIP, Sprites.TUMBLE, _hole(shut), 1, 1.4, 0.9, 0.1, WOOD, 0.0, 10.0)
			out.fly(Sprites.MIST, Sprites.FACE, _hole(shut), Vector3(0, 0.3, 0.3), 0.7, 0.1, 0.4, Color(0.7, 0.66, 0.6, 0.35))
			swarm().did.emit("goz_kapanir", _hole(shut), {"id": ID, "sira": shut})
	if _t > HANG and _t < PUT:
		_last_letter()
	if hit.call(LOOK):
		out.fly(Sprites.FLASH, Sprites.FACE, _side(0, 3.1, 0.4), Vector3.ZERO, 0.8, 0.3, 2.4, Color(GOLD, 1.0), 1.0)
		s.flash(_side(0, 3.0, 0.6), GOLD, 4.0, 2.4, 9.0)
	if hit.call(PUT):
		_rest = {"yer": _hole(HOLE), "tohum": s.main.map_seed}
		out.burst(Sprites.SPARK, Sprites.FACE, _rest["yer"], 7, 0.9, 1.6, 0.13, GOLD, 1.0, -0.7)
		swarm().did.emit("mektup_konur", _rest["yer"], {"id": ID})
		s.main.town.say(TranslationServer.translate("BOS_005_DIE"), 4.0)
	if hit.call(END): # Kasnaklar son kez gevşer, salon susar.
		s.puff(_at, 5, 1.6, 0.3)
		s.gust(_at, 10.0, 0.4, 1.8)
		swarm().did.emit("makine_susar", _at, {"id": ID})
		_d.merge({"clip": "stay", "t": 0.0, "mix": 0.0} if _has("stay") else {}, true)
		_t = -1.0

func swarm() -> RefCounted:
	return s.main.swarm_view.swarm

## Ölü duruşu modelde var mı (geçici modelin klipleri eksik olabilir).
func _has(clip: String) -> bool:
	return s.main.swarm_view.PoseBank.of(swarm().defs[ID]["model"])["clips"].has(clip)

## Son mektup: tırmığın ucunda asılı, mercek altına dönünce ağır ağır boş göze gider.
func _last_letter() -> void:
	var out: Sprites = s.sprites
	var tip := _side(1.35, 2.5, 1.0)
	var go := smoothstep(LOOK + 0.3, PUT, _t)
	var at := tip.lerp(_hole(HOLE), go) + Vector3(0, 0.05 * sin(_t * 3.0) * (1.0 - go), 0)
	var size := lerpf(0.62, 0.22, go)
	var tone := World.eye().lerp(GOLD, smoothstep(LOOK, LOOK + 0.6, _t))
	out.now(Sprites.GLOW, Sprites.FACE, at, size * 3.0, 0.0, Color(tone, 0.55), 1.0)
	out.now(Sprites.ENVELOPE, Sprites.FACE, at + Vector3(0, 0, 0.05), size, size, PAPER, 0.8, 0.12 * sin(_t * 1.7))
	out.now(Sprites.TRAIL, Sprites.STREAK, _side(0, 3.1, 0.4).lerp(at, 0.5), 1.4, 0.7, Color(tone, 0.4), 1.0, 0.0, (at - _side(0, 3.1, 0.4)).normalized())

# --- Vuruş ve iz (deaths_act4.gd kit) ---

## Ceviz kıymığı ve pirinç kıvılcımı; ağır darbede bir gözünden mektup fırlar.
static func impact(stage: Node3D, _body: String, at: Vector3, way: Vector3, share: float) -> void:
	var out: Sprites = stage.sprites
	out.burst(Sprites.SPARK, Sprites.STREAK, at, 4, 5.4, 0.4, 0.3, Color(BRASS, 1.0), 1.0, 14.0, -way)
	out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 2, 3.0, 1.6, 0.17, WOOD, 0.0, 13.0, -way)
	if share > 0.055 or stage.rng.randf() < 0.2:
		out.burst(Sprites.LETTER, Sprites.TUMBLE, at, 1, 2.2, 2.2, 0.24, PAPER, 0.0, 3.2, -way, 1.4)

## Yürümez, kayar: iki palet izi.
static func track(stage: Node3D, _body: String, at: Vector3, side: Vector3, yaw: float, beat: int, _rush: bool, size: float) -> void:
	for half: float in [-1.0, 1.0]:
		stage.sprites.mark(Sprites.HOOF, at + side.normalized() * half * 0.9, 0.55 * size, 6.0, Color(0.02, 0.02, 0.03, 0.55), yaw)
	if beat % 3 == 0:
		stage.puff(at, 1, 0.6, 0.22)
