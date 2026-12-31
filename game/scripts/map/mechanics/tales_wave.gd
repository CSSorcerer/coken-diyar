extends RefCounted
## Şehrin üstünde donmuş dalga (GDD 16: 34): içinde sokak lambaları. Vurunca bütün dalga uğuldar, tepesinden bir damla kopar, düştüğü yerde küçük bir su aynası kalır.
## Duvarın kendisidir (dalga_duvari_0/1); üstüne inen asılı su başka iştir (hanging.gd). tales_city.gd çağırır.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Water := preload("res://game/scripts/map/mechanics/water.gd")
const FOAM := Color(0.86, 1.0, 0.97)
const HUM := 1.6 ## Uğultunun süresi (sn).
const LET_GO := 0.5 ## Damla bu kadar sonra kopar, FALL sonra düşer.
const FALL := 0.72
const CREST := 3.05
const POOLS := 3 ## Bir dalganın altında en çok bu kadar büyür.

var t: RefCounted ## tales.gd
var _told := false
var waves: Array[Dictionary] = [] ## {"sus", "t": uğultu, "damla": kaçıncı, "ayna": {}, "yer", "boy"}

func begin(host: RefCounted) -> void:
	t = host
	for part: String in ["dalga_duvari_0", "dalga_duvari_1"]:
		for prop: Dictionary in t.props(part):
			var basis: Basis = prop["durus"]
			for x: float in [0.5, -0.5, 1.1, -1.1]: # Damlanın düşeceği yer sağlam zemindir.
				var spot: Vector3 = prop["at"] + basis * Vector3(x, 0, 1.75)
				if t.land.ground(spot):
					waves.append({"sus": prop, "t": 0.0, "damla": 0, "boy": 0.0, "yer": Vector3(spot.x, 0, spot.z), "ayna": {}})
					break
	if not waves.is_empty():
		Water.paint(t.land, "birikinti", 2.0)

func blow(at: Vector3, radius: float) -> void:
	for wave in waves:
		var prop: Dictionary = wave["sus"]
		var near: Vector3 = (prop["durus"] as Basis).inverse() * (at - prop["at"])
		if wave["t"] <= 0.0 and absf(near.x) < 2.0 + radius and absf(near.z) < 1.0 + radius:
			_hum(wave, at)

func _hum(wave: Dictionary, at: Vector3) -> void:
	wave["t"] = HUM
	var prop: Dictionary = wave["sus"]
	Audio.event("dalga_ugular", prop["at"])
	var s: Node3D = t.land.stage()
	if s:
		s.shaken.emit(0.07)
		s.gust(prop["at"], 6.0, 0.5)
		for n in 3: # Uğultu suyun yüzünde halka halka yayılır.
			s.later(0.13 * n, func() -> void: s.sprites.fly(Sprites.RIPPLE, Sprites.FACE, prop["at"] + (prop["durus"] as Basis) * Vector3(0, 1.5, 1.25), Vector3.ZERO, 0.9, 0.5, 3.4, Color(FOAM, 0.55), 0.7))
	if not _told: # Darbenin karşılığı hemen söylenir; bölgede bir kez.
		_told = true
		t.tell("TALE_DALGA")

func tick(delta: float) -> void:
	for wave in waves:
		if wave["t"] > 0.0:
			_shiver(wave, delta)
		if not (wave["ayna"] as Dictionary).is_empty() and wave["boy"] < _want(wave):
			wave["boy"] = move_toward(wave["boy"], _want(wave), delta * 0.8)
			_pool(wave)

func _want(wave: Dictionary) -> float:
	return 0.32 + 0.2 * mini(wave["damla"], POOLS)

func _shiver(wave: Dictionary, delta: float) -> void:
	var before: float = HUM - wave["t"]
	wave["t"] = maxf(wave["t"] - delta, 0.0)
	var now: float = HUM - wave["t"]
	var prop: Dictionary = wave["sus"]
	var k: float = wave["t"] / HUM
	var beat := sin(now * 58.0) * 0.012 * k * k
	t.move(prop["parca"], Transform3D((prop["durus"] as Basis) * Basis.from_scale(Vector3(1.0 + beat, 1.0 - beat, 1.0 + beat)), prop["at"]))
	var s: Node3D = t.land.stage()
	if before < LET_GO and now >= LET_GO and s:
		s.sprites.fly(Sprites.DROP, Sprites.STREAK, wave["yer"] + Vector3(0, CREST, 0), Vector3(0, -0.6, 0), FALL, 0.34, 0.34, FOAM, 0.8, 10.0)
	if before < LET_GO + FALL and now >= LET_GO + FALL:
		_splash(wave, s)

func _splash(wave: Dictionary, s: Node3D) -> void:
	wave["damla"] += 1
	var at: Vector3 = wave["yer"]
	Audio.event("deniz_damlar", at)
	if (wave["ayna"] as Dictionary).is_empty():
		wave["ayna"] = Water.put(t.land, "birikinti", at + Vector3(0, 0.05, 0), Basis.from_scale(Vector3.ONE * 0.01))
	elif wave["damla"] == 2:
		t.tell("TALE_DALGA_AYNA")
	if s:
		s.sprites.fly(Sprites.RIPPLE, Sprites.FLAT, at + Vector3(0, 0.15, 0), Vector3.ZERO, 0.8, 0.2, 1.9, FOAM, 0.7)
		s.sprites.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.15, 0), 6, 1.8, 0.5, 0.1, FOAM, 0.7, 8.0)

func _pool(wave: Dictionary) -> void:
	var r: float = wave["boy"]
	Water.show(t.land, wave["ayna"], wave["yer"] + Vector3(0, 0.05, 0), Basis(Vector3.UP, wave["yer"].x).scaled(Vector3(r, 1.0, r)), Color(0.0, 1.0, fposmod(wave["yer"].z, 1.0)))

## Aynada sokak lambası hâlâ yanar.
func draw(s: Node3D) -> void:
	for wave in waves:
		if wave["boy"] > 0.0 and s.seen(wave["yer"], 14.0):
			var r: float = wave["boy"]
			var beat := 0.75 + 0.1 * sin(t.clock * 1.7)
			s.sprites.now(Sprites.RIPPLE, Sprites.FLAT, wave["yer"] + Vector3(0, 0.13, 0), r * 1.9, 0.0, Color(FOAM, 0.3), 0.6)
			s.sprites.now(Sprites.GLOW, Sprites.FLAT, wave["yer"] + Vector3(0.12 * r, 0.14, -0.1 * r), r * 0.9, 0.0, Color(1.0, 0.78, 0.42, beat), 1.0)
