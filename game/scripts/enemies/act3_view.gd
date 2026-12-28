extends RefCounted
## 3. bölüm canavarlarının ve Ustabaşı'nın yaptıklarının görüntüsü (GDD 15, 17). Kuralı değiştirmez: swarm.did'i dinler; uçan buzu, notayı ve
## kömürü her karede çizer. Boss act3_boss_view.gd'dedir. Bütün resimler olay atlasındadır (fx/sprites.gd).

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const BossView := preload("res://game/scripts/enemies/act3_boss_view.gd")
const ICE := Color(0.72, 0.92, 1.0)
const COAL := Color(0.16, 0.15, 0.19)
const OIL := Color(1.0, 0.66, 0.26) ## Lamba yağının ışığı.
const SONG := Color(1.0, 0.82, 0.36) ## Kanarya sarısı.
const DANGER := Color(1.0, 0.42, 0.12)

var s: Node3D ## Olay sahnesi (stage.gd).
var swarm: RefCounted
var works := BossView.new() ## Ustabaşı, vagonları ve arenası.
var _sips: Array[Dictionary] = [] ## Yağını içen: lambadan karnına akan ışık.

func start(stage: Node3D) -> void:
	s = stage
	swarm = s.main.swarm_view.swarm
	works.start(self)
	swarm.did.connect(_did)

func enter() -> void:
	_sips.clear()
	works.enter()

func _did(what: String, at: Vector3, data: Dictionary) -> void:
	var id: String = data.get("id", "")
	if not (id.begins_with("ENM_02") or id == "BOS_003" or what == "vagon_carpar") or not s.seen(at, 20.0):
		return
	var out: Sprites = s.sprites
	match what:
		# Vardiyacı
		"don": # Buz ayaktan başa tırmanır; nefesi havada asılı kalır.
			for n in 4:
				s.later(n * 0.09, func() -> void: out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.25 + n * 0.4, 0), 3, 1.4, 0.7, 0.14, ICE, 0.35, 6.0))
			out.mark(Sprites.FROST, at, 2.0, float(data["sure"]) + 6.0, Color(ICE, 0.75), s.rng.randf() * TAU, 0.2, 1.15)
			out.fly(Sprites.MIST, Sprites.FACE, at + Vector3(0, 1.5, 0.3), Vector3(0, 0.12, 0), float(data["sure"]), 0.3, 0.7, Color(0.9, 0.96, 1.0, 0.4), 0.2)
			s.flash(at + Vector3(0, 1.0, 0), ICE, 2.0, 0.4, 4.0)
		"erir":
			for n in 5:
				s.later(n * 0.18, func() -> void:
					out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 1.0, 0), 2 + n / 2, 2.0, 0.9, 0.12, ICE, 0.35, 11.0)
					out.mark(Sprites.CRACK, at, 0.8 + n * 0.2, 0.5, Color(DANGER, 0.7), s.rng.randf() * TAU, 1.0))
		"yeniden_kalk":
			shards(at, 9, 3.4)
			out.mark(Sprites.PUFFRING, at, 0.8, 0.5, Color(ICE, 0.8), 0.0, 0.3, 2.6)
		"heykel_kirilir":
			shards(at, 12, 4.4)
			s.shaken.emit(0.12)
		"kalk":
			if id == "ENM_021": # Karanlıktan çözülür: kömür tozu ve sönük kor.
				s.puff(at, 4, 0.9, 0.5, COAL)
				out.burst(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 0.6, 0), 5, 1.4, 0.8, 0.14, Color(OIL, 1.0), 1.0, -1.0)
			else: # Yarım vardiyacı buzun altından çıkar.
				shards(at, 5, 2.6)
				out.mark(Sprites.CRACK, at, 1.6, 8.0, Color(0.85, 0.96, 1.0, 0.7), s.rng.randf() * TAU)
		# Fener Yutan
		"yudum":
			_sips.append({"kim": at + Vector3(0, 1.0, 0), "yer": data["yer"], "left": data["sure"]})
			s.flash(data["yer"], OIL, 3.0, data["sure"], 5.0)
		"fener_yut":
			s.puff(at, 3, 0.6, 0.45, COAL, Vector3(0, 0.8, 0))
			out.burst(Sprites.DROP, Sprites.STREAK, at, 6, 2.6, 0.9, 0.14, Color(OIL, 1.0), 0.6, 11.0)
			out.mark(Sprites.MIST, at, 1.4, 20.0, Color(0.02, 0.015, 0.03, 0.8), s.rng.randf() * TAU)
		"sustu":
			_sips.clear()
			if id == "ENM_022": # Şarkı yarım kalır: tek tüy.
				out.fly(Sprites.FEATHER, Sprites.TUMBLE, at + Vector3(0, 1.6, 0), Vector3(0.4, 1.4, 0.3), 3.0, 0.3, 0.3, SONG, 0.2, 1.4, 1.6, 3.0)
			else:
				out.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 1.0, 0), 8, 3.4, 0.9, 0.16, Color(OIL, 1.0), 0.8, 11.0)
		# Kanarya
		"hamle_cagir_uyandir":
			for n in 5:
				s.later(n * 0.26, func() -> void:
					out.mark(Sprites.RIPPLE, at, 0.8, 0.9, Color(SONG, 0.6), 0.0, 1.0, 5.0 + n)
					out.fly(Sprites.FEATHER, Sprites.TUMBLE, at + Vector3(0, 1.2, 0), Vector3(s.rng.randf_range(-0.8, 0.8), 1.2, 0.4), 1.8, 0.2, 0.2, SONG, 0.3, 1.2, 1.4, 4.0))
		"uyandir": # Ses bütün galeriyi dolaşır: sarkıtlar titrer, toz iner.
			for n in 3:
				s.later(n * 0.14, func() -> void: out.mark(Sprites.RING, at, 1.2, 1.1, Color(SONG, 0.9 - n * 0.25), 0.0, 1.0, float(data["yari"]) * 1.5))
			s.gust(at, data["yari"], 0.8, 1.0)
			s.shaken.emit(0.1)
			for n in 6:
				var a: float = n * TAU / 6.0
				drip(at + Vector3(cos(a), 0, sin(a)) * 3.4, 0.2)
		"koni_carpar", "nefes_carpar":
			_breath(at, data, what == "nefes_carpar")
		# Vagon, at, sarkıt
		"hazirlan":
			out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.2, 0), 6, 2.6, 0.5, 0.26, Color(1.0, 0.8, 0.45), 1.0, 9.0)
			s.puff(at, 3, 0.9, 0.4, COAL)
		"hucum":
			for n in 8 if data["ray"] else 4: # Rayda kıvılcım, taşta kömür tozu.
				s.later(n * 0.06, func() -> void: out.burst(Sprites.SPARK if data["ray"] else Sprites.CLOD, Sprites.STREAK if data["ray"] else Sprites.TUMBLE, at, 3, 4.0, 0.6, 0.3, Color(1.0, 0.75, 0.35) if data["ray"] else COAL, 1.0 if data["ray"] else 0.0, 10.0))
		"carp", "sersemledi":
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.8, 0), 8, 4.4, 2.0, 0.2, COAL if id == "ENM_023" else ICE, 0.1, 12.0)
			s.puff(at, 5, 1.4, 0.5)
			s.shaken.emit(0.3)
			for n in 5 if what == "sersemledi" else 0: # Boş kafeste çınlayan ışık: vurma zamanı.
				s.later(n * 0.5, func() -> void: out.mark(Sprites.RING, at, 1.6, 0.6, Color(1.0, 0.85, 0.5, 0.7), 0.0, 1.0, 1.8))
		"sicra":
			s.puff(at, 3, 0.8, 0.4, Color(0.85, 0.93, 1.0))
			out.mark(Sprites.HOOF, at, 0.6, 9.0, Color(ICE, 0.8), 0.0, 0.3)
		"cifte":
			shards(at, 8, 3.8)
			out.mark(Sprites.CRACK, at, 2.4, 9.0, Color(0.85, 0.96, 1.0, 0.8), s.rng.randf() * TAU)
			out.mark(Sprites.FROST, at, 2.8, 5.0, Color(ICE, 0.7), s.rng.randf() * TAU, 0.2)
			s.gust(at, 4.0, 0.7)
			s.shaken.emit(0.16)
		"hayran": # Gözbağının altından ilk kez sıcak bir ışık görür.
			out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 1.3, 0.3), Vector3(0, 0.2, 0), 1.0, 1.8, 0.6, Color(1.0, 0.86, 0.5, 0.8), 1.0)
			out.burst(Sprites.PETAL, Sprites.FACE, at + Vector3(0, 1.3, 0.3), 5, 0.7, 1.2, 0.12, Color(1.0, 0.86, 0.5), 1.0, -0.8)
		"tavan_catlar":
			for n in 5:
				s.later(n * 0.17, drip.bind(at + Vector3(s.rng.randf_range(-0.8, 0.8), 0, s.rng.randf_range(-0.8, 0.8)), 0.5))
		"sarkit_iner", "sarkit_duser":
			_icicle(at, data["yari"], what == "sarkit_duser")
		"nisan_alir":
			out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 1.3, 0), Vector3.ZERO, 0.45, 0.3, 0.9, Color(DANGER, 0.9), 1.0)
		"buz_atar":
			out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 1.2, 0), 4, 2.4, 0.8, 0.13, ICE, 0.4, 9.0)
		_:
			works.did(what, at, data)

func shards(at: Vector3, count: int, power: float) -> void:
	s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.5, 0), count, power, 2.2, 0.2, ICE, 0.3, 12.0)
	s.sprites.burst(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 0.6, 0), count / 2, power * 0.6, 0.7, 0.12, Color(ICE, 1.0), 1.0, 5.0)
	s.puff(at, 2 + count / 5, power * 0.25, 0.4, Color(0.85, 0.93, 1.0))

## Tavandan süzülen buz tozu ve tek damla: yukarıda bir şey kıpırdadı.
func drip(at: Vector3, alpha: float) -> void:
	s.sprites.fly(Sprites.MIST, Sprites.FACE, at + Vector3(0, 4.5, 0), Vector3(0, -3.6, 0), 1.1, 0.3, 0.8, Color(0.88, 0.95, 1.0, alpha), 0.2)
	s.sprites.fly(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 5.0, 0), Vector3(0, -2.0, 0), 0.9, 0.13, 0.13, ICE, 0.4, 9.0, 0.0, 7.0)

## İnen sarkıt: son anda gökten uzun bir buz çizgisi, sonra kırık ve kırağı.
func _icicle(at: Vector3, wide: float, small: bool) -> void:
	var out: Sprites = s.sprites
	out.fly(Sprites.TRAIL, Sprites.STREAK, at + Vector3(0, 2.4, 0), Vector3(0, -9.0, 0), 0.16, 3.2, 3.2, Color(ICE, 0.95), 1.0)
	shards(at, 7 if small else 11, 3.8)
	out.mark(Sprites.CRACK, at, wide * 1.9, 9.0, Color(0.85, 0.96, 1.0, 0.9), s.rng.randf() * TAU)
	out.mark(Sprites.FROST, at, wide * 2.2, 5.0, Color(ICE, 0.7), s.rng.randf() * TAU, 0.2)
	s.shaken.emit(0.1 if small else 0.2)

## Soğuk nefes: iğne iğne buz, yüzünde kırağı, yerde yelpaze biçimli don.
func _breath(at: Vector3, data: Dictionary, big: bool) -> void:
	var out: Sprites = s.sprites
	var way: Vector3 = data["yon"]
	var reach := float(data["menzil"])
	var half := deg_to_rad(float(data["aci"]) * 0.5)
	for n in 16 if big else 10:
		var go := way.rotated(Vector3.UP, s.rng.randf_range(-half, half))
		s.later(n * 0.015, func() -> void:
			out.fly(Sprites.MIST + n % 2, Sprites.FACE, at + go * 0.8 + Vector3(0, 1.0 if big else 0.8, 0), go * reach * 1.7, 0.75, 0.5, 1.9 if big else 1.3, Color(0.86, 0.95, 1.0, 0.5), 0.25, 0.0, 1.4)
			out.fly(Sprites.CHIP, Sprites.STREAK, at + go + Vector3(0, 0.9, 0), go * reach * 2.0, 0.5, 0.3, 0.2, ICE, 0.6, 1.0, 0.6))
	for far: float in [0.35, 0.65, 0.92]:
		out.mark(Sprites.FROST, at + way * reach * far, reach * far * 1.0, 7.0, Color(ICE, 0.7), s.rng.randf() * TAU, 0.15)
	s.gust(at + way * reach * 0.5, reach, 0.9)

# --- Her kare ---

func tick(delta: float) -> void:
	if not s.field():
		return
	for shot: Dictionary in swarm.shots:
		if shot.get("cizim", "") in ["nota", "buz", "komur"]:
			_shot(shot)
	for n in range(_sips.size() - 1, -1, -1):
		var sip := _sips[n]
		sip["left"] -= delta
		if sip["left"] <= 0.0:
			_sips.remove_at(n)
		elif s.rng.randf() < 0.5:
			s.sprites.fly(Sprites.SPARK, Sprites.FACE, sip["yer"], ((sip["kim"] as Vector3) - (sip["yer"] as Vector3)) * 2.2, 0.42, 0.26, 0.1, Color(OIL, 1.0), 1.0, 0.0, 0.4)
	works.tick(delta)

func _shot(shot: Dictionary) -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = shot["pos"]
	var way: Vector3 = shot["dir"]
	var spin: float = out.clock * 8.0 + float(shot.get_or_add("tohum", s.rng.randf() * TAU))
	out.now(Sprites.GLOW, Sprites.FLAT, Vector3(at.x, 0.12, at.z), 1.0, 1.0, Color(DANGER, 0.45), 1.0)
	out.now(Sprites.TRAIL, Sprites.STREAK, at - way * 0.45, 1.3, 1.3, Color(DANGER, 0.8), 1.0, 0.0, way)
	match shot["cizim"]:
		"nota": # Bitmeyen şarkının bir parçası: titreyen halka ve tüy.
			out.now(Sprites.RIPPLE, Sprites.FACE, at, 0.8 + 0.2 * sin(spin), 0.8 + 0.2 * sin(spin), Color(SONG, 0.95), 1.0, spin * 0.3)
			out.now(Sprites.FEATHER, Sprites.FACE, at, 0.4, 0.4, SONG, 0.5, spin)
		"buz":
			out.now(Sprites.CHIP, Sprites.STREAK, at, 0.62, 0.62, ICE.lightened(0.3), 0.7, 0.0, way)
			out.now(Sprites.FLASH, Sprites.FACE, at, 0.5, 0.5, Color(ICE, 0.6), 1.0, spin)
		"komur":
			out.now(Sprites.CLOD, Sprites.FACE, at, 0.42, 0.42, COAL.lightened(0.15), 0.0, spin)
			out.now(Sprites.SPARK, Sprites.FACE, at, 0.24, 0.24, Color(1.0, 0.6, 0.2), 1.0, spin)
