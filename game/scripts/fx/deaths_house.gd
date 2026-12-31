extends RefCounted
## Adressiz Ev'nin ölümü (GDD 17), yaklaşık 8 sn: çömelir, kazıkları toprağa girer; pencereleri yeşilden altına tek tek döner, bacası tüter,
## kapısı aralanır, eşiğinde fener yanar. Ev sokakta kalır: artık bir adrestir. Zamanlar MDL_131 `die` klibine uyar.
## Kaçak Sandalye'nin vuruluşu, izi ve ölümü de buradadır (deaths_act4.gd `kit`).

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Bits := preload("res://game/scripts/enemies/stray_house_bits.gd")
const GOLD := Color(1.0, 0.76, 0.34)
const EYE := Color(0.3, 1.0, 0.62)
const WOOD := Color(0.62, 0.48, 0.36)
const EARTH := Color(0.5, 0.42, 0.36)
const STAKES := [1.2, 1.9, 2.6, 3.3] ## Kazık kazık oturur.
const PANES := [3.9, 4.6, 5.2]
const SMOKE := 5.7
const DOOR := 6.2
const LAMP := 6.9
const END := 8.0
const WALL := 1.5 ## Oturan evin çarpma yarıçapı.
## Gövde -> [savrulma payı, vuruşun yüksekliği].
const BODIES := {"ev": [0.06, 1.9], "sandalye": [1.3, 0.6]}

var s: Node3D
var _t := -1.0
var _at := Vector3.ZERO
var _d := {}
var _home := Vector3.INF ## Oturmuş evin yeri: bölge kurulana dek penceresi yanar.
var _face := 0.0
var _wall := false
var _smoke := 0.0

func start(stage: Node3D) -> void:
	s = stage

func clear() -> void:
	_t = -1.0
	_home = Vector3.INF
	_wall = false

func active() -> bool:
	return _t >= 0.0

func begin(at: Vector3, d: Dictionary) -> void:
	_t = 0.0
	_at = at
	_d = d
	_face = float(d.get("face", 0.0))
	d["kor"] = INF # Işığı sönmez: kalan pencereler onundur.
	d["kalsin"] = true
	var land: Node3D = s.main.traps.land
	if land.by.has("sokak"):
		land.by["sokak"].rest(at)

func _tell(what: String) -> void:
	s.main.swarm_view.swarm.did.emit(what, _at, {"id": "BOS_006"})

func _on(local: Vector3) -> Vector3:
	return Bits.on(_at, _face, local)

func tick(delta: float) -> void:
	if _home != Vector3.INF:
		_lives(delta)
	if _t < 0.0:
		return
	var before := _t
	_t += delta
	var out: Sprites = s.sprites
	var hit := func(moment: float) -> bool: return before < moment and _t >= moment
	if hit.call(0.05): # Bütün tahtalar aynı anda gıcırdar, sonra ev soluğunu bırakır.
		out.burst(Sprites.CHIP, Sprites.TUMBLE, _on(Vector3(0, 3.6, 0)), 10, 3.0, 1.8, 0.22, Color(0.46, 0.44, 0.52), 0.0, 11.0)
		s.gust(_at, 10.0, 0.8, 1.4)
		s.shaken.emit(0.4)
	for n in 4:
		if hit.call(STAKES[n]):
			var foot := _on(Bits.FEET[n])
			out.burst(Sprites.CLOD, Sprites.TUMBLE, foot, 8, 3.2, 1.6, 0.22, EARTH, 0.0, 12.0)
			out.mark(Sprites.CRACK, foot, 1.8, 90.0, Color(0.03, 0.025, 0.03, 0.85), s.rng.randf() * TAU)
			out.mark(Sprites.PUFFRING, foot, 0.8, 0.5, Color(EARTH, 0.7), 0.0, 0.0, 2.6)
			s.puff(foot, 4, 1.2, 0.45)
			s.shaken.emit(0.2 + n * 0.06)
			if n == 3: # Son kazık: ev yerine oturur, sözünü söyler.
				_tell("ev_oturur")
				s.main.town.say(TranslationServer.translate("BOS_006_DIE"), 4.4)
				s.gust(_at, 12.0, 0.7, 1.4)
	for n in 3:
		if hit.call(PANES[n]):
			var pane := _on(Bits.WINDOWS[n] + Vector3(0, -0.8, 0.2)) # Oturunca pencereler alçalır.
			out.fly(Sprites.FLASH, Sprites.FACE, pane, Vector3.ZERO, 0.6, 0.4, 2.6, Color(GOLD, 1.0), 1.0)
			out.fly(Sprites.SOUL, Sprites.FACE, pane, Vector3(0, 0.8, 0), 1.6, 0.5, 0.2, Color(EYE, 0.8), 1.0) # Yeşili çıkar gider.
			s.flash(pane + Vector3(0, 0, 1.2), GOLD, 3.0 + n, 3.0, 8.0)
			_tell("pencere_altin")
	if hit.call(SMOKE):
		_home = _at
		_tell("baca_tuter")
	if hit.call(DOOR):
		out.fly(Sprites.GLOW, Sprites.FACE, _on(Vector3(0, 0.7, 1.4)), Vector3.ZERO, 1.6, 0.6, 2.6, Color(GOLD, 0.7), 1.0)
		out.burst(Sprites.LETTER, Sprites.TUMBLE, _on(Vector3(1.4, 1.1, 1.0)), 1, 0.7, 7.0, 0.3, Color.WHITE, 0.1, 1.2, Vector3.ZERO, 1.8) # Kutusunun ağzı kapanır; içindeki tek kâğıt artık bir adrese gelmiştir.
	if hit.call(LAMP):
		s.flash(_on(Vector3(0.3, 1.0, 2.0)), GOLD, 5.0, 2.4, 9.0)
		out.burst(Sprites.PETAL, Sprites.FACE, _on(Vector3(0.3, 0.6, 1.6)), 10, 1.2, 1.8, 0.13, GOLD, 1.0, -0.8)
	if hit.call(END):
		_stay()
		_t = -1.0

## Klip biter, ev oturduğu hâliyle kalır (`stay`: pencereler altın, kapı aralık, eşikte fener).
func _stay() -> void:
	var clips: Dictionary = (load("res://game/scripts/enemies/pose_bank.gd") as GDScript).of(s.main.swarm_view.swarm.defs["BOS_006"]["model"])["clips"]
	if clips.has("stay"):
		_d["from"] = clips["stay"]["row"]
		_d.merge({"clip": "stay", "t": 0.0, "mix": 1.0}, true)

## Ev artık bir evdir: bacası tüter, eşiğinin ışığı yerde durur, duvarına çarpılır.
func _lives(delta: float) -> void:
	if not s.field():
		return
	if not _wall and _t < 0.0 and _gap(s.hero()) > WALL + 0.5: # Altında kalan önce çıksın.
		_wall = true
		s.main.room.solids.add(_home, WALL)
	if not s.seen(_home, 20.0):
		return
	var out: Sprites = s.sprites
	var front := _on(Vector3(0.0, 0.12, 2.0))
	out.now(Sprites.GLOW, Sprites.FLAT, front, 3.6, 0.0, Color(GOLD, 0.55 + 0.06 * sin(out.clock * 7.0)), 1.0)
	_smoke -= delta
	if _smoke <= 0.0:
		_smoke = 0.7
		out.fly(Sprites.MIST + s.rng.randi_range(0, 1), Sprites.FACE, _on(Bits.CHIMNEY + Vector3(0, -0.8, 0)), Vector3(0.18, 0.9, 0), 3.4, 0.35, 1.5, Color(0.72, 0.72, 0.78, 0.4), 0.05, 0.0, 0.35, 0.3)

func _gap(at: Vector3) -> float:
	return Vector2(at.x - _home.x, at.z - _home.z).length()

# --- Vuruş, iz ve sandalye (deaths_act4.gd `kit` aynı adlarla çağırır) ---

static func impact(stage: Node3D, body: String, at: Vector3, way: Vector3, share: float) -> void:
	var out: Sprites = stage.sprites
	match body:
		"ev": # Sıvası dökülür; ağır darbede içeriden bir eşya düşer.
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 3, 3.0, 1.8, 0.2, Color(0.8, 0.76, 0.68), 0.0, 12.0, way)
			out.burst(Sprites.BOARD, Sprites.TUMBLE, at, 1 + int(share * 16.0), 3.2, 2.2, 0.26, WOOD, 0.0, 12.0, way)
			if share > 0.03 and stage.rng.randf() < 0.35:
				out.burst([Sprites.SOCK, Sprites.PHOTO, Sprites.BREAD, Sprites.KEY][stage.rng.randi_range(0, 3)], Sprites.TUMBLE, at, 1, 2.4, 4.0, 0.26, Color.WHITE, 0.0, 9.0, way)
		"sandalye":
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at, 3, 3.4, 1.4, 0.16, WOOD, 0.0, 12.0, way)
			out.burst(Sprites.STRAW, Sprites.TUMBLE, at, 2, 2.2, 1.8, 0.22, Color.WHITE, 0.0, 6.0, way) # Oturağının hasırı.

static func track(stage: Node3D, body: String, at: Vector3, side: Vector3, yaw: float, beat: int, rush: bool, size: float) -> void:
	var out: Sprites = stage.sprites
	match body:
		"ev": # Her adım bir temel çukuru: yürüdüğü yol sonradan okunur.
			var foot := at + side * 3.6
			out.mark(Sprites.HOOF, foot, 0.8 * size, 22.0, Color(0.02, 0.015, 0.015, 0.9), yaw)
			out.burst(Sprites.CLOD, Sprites.TUMBLE, foot, 2, 1.8, 1.0, 0.16, EARTH, 0.0, 12.0)
			stage.puff(foot, 2, 0.8, 0.4)
			if stage.seen(at, 9.0):
				stage.shaken.emit(0.08)
		"sandalye":
			for n: float in [-1.0, 1.0]:
				out.mark(Sprites.HOOF, at + side * n, 0.14 * size, 6.0, Color(0.02, 0.02, 0.03, 0.6), yaw)
			if rush or beat % 4 == 0:
				stage.puff(at, 1, 0.5, 0.35)

## Sandalye dağılır: bir bacağı birkaç adım daha koşar, hasırı uçar, yerinde kırık oturak kalır.
static func died(own: RefCounted, _body: String, at: Vector3, d: Dictionary) -> void:
	var stage: Node3D = own.s
	var out: Sprites = stage.sprites
	d["kor"] = 0.3
	for part: String in ["bacak", "sirt", "oturak"]: # Modelin kesimi varsa kendi parçası; yoksa tahta kıymığı.
		own.shed(d, part, at, 2.2, 2.4)
	out.burst(Sprites.BOARD, Sprites.TUMBLE, at + Vector3(0, 0.5, 0), 4, 3.0, 5.0, 0.3, WOOD, 0.0, 12.0)
	out.burst(Sprites.STRAW, Sprites.TUMBLE, at + Vector3(0, 0.6, 0), 5, 2.2, 2.6, 0.24, Color.WHITE, 0.0, 4.0)
	var way := Vector3.RIGHT.rotated(Vector3.UP, stage.rng.randf() * TAU)
	for n in 4: # Koşan bacağın izi.
		stage.later(0.12 + n * 0.11, func() -> void:
			out.mark(Sprites.HOOF, at + way * (0.6 + n * 0.42), 0.16, 9.0, Color(0.02, 0.02, 0.03, 0.7))
			out.fly(Sprites.BOARD, Sprites.TUMBLE, at + way * (0.6 + n * 0.42) + Vector3(0, 0.2, 0), way * 1.6 + Vector3(0, 1.4, 0), 0.2, 0.26, 0.26, WOOD, 0.0, 9.0))
	out.fly(Sprites.SOUL, Sprites.FACE, at + Vector3(0, 0.6, 0), Vector3(0, 1.3, 0), 1.1, 0.35, 0.1, Color(EYE, 0.8), 1.0)
	stage.puff(at, 3, 0.8, 0.4)
