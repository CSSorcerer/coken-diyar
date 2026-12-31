extends "res://game/scripts/enemies/stray_house_bits.gd"
## Adressiz Ev'nin yaptıklarının görüntüsü (GDD 15, 17). Kuralı değiştirmez: swarm.did'i dinler; düşen kiremidi, açık kapının ateşini ve
## davetin yere düşen pencere ışığını her karede çizer. Kendi düğümü yoktur: hepsi olay atlasındadır (fx/sprites.gd).

var _smoke := 0.0
var _lit := 0 ## Yanan pencere.

func start(stage: Node3D) -> void:
	s = stage
	swarm = s.main.swarm_view.swarm
	swarm.did.connect(_did)

func enter() -> void:
	_lit = 0

func _did(what: String, at: Vector3, data: Dictionary) -> void:
	if data.get("id", "") == "ENM_045" and what == "kalk":
		_chair_lands(at)
	if data.get("id", "") != House.ID:
		return
	var out: Sprites = s.sprites
	match what:
		"boss_sozu":
			if data["evre"] == 1: # Kapısına kimin geldiğini görür.
				s.later(4.8, func() -> void: s.main.town.say(TranslationServer.translate("BOS_006_" + String(s.main.class_id)), 4.6))
		"uyanis":
			_wakes(at, data["sure"])
		"hamle_alan": # Kazık kalkar: ucundan sökülen toprak dökülür.
			for n in 5:
				s.later(n * 0.14, func() -> void: out.burst(Sprites.CLOD, Sprites.TUMBLE, _spot(FEET[1] + Vector3(0, 0.9, 0)), 2, 1.2, 1.0, 0.16, EARTH, 0.0, 11.0))
			out.fly(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 0.9, 1.2), Vector3.ZERO, float(data["sure"]), 0.4, 1.6, Color(DANGER, 0.7), 1.0)
		"kazik":
			_stake(at, data["yari"])
		"hamle_koni": # Kapı aralanır, soluğunu içeri çeker.
			for n in 7:
				s.later(n * 0.12, func() -> void:
					var door := _spot(DOOR)
					var from := door + Vector3(s.rng.randf_range(-1.6, 1.6), s.rng.randf_range(-0.6, 0.8), 1.8)
					out.fly(Sprites.SPARK, Sprites.STREAK, from, (door - from) * 2.6, 0.36, 0.2, 0.06, Color(DANGER, 1.0), 1.0))
			s.flash(_spot(DOOR + Vector3(0, 0, 0.8)), DANGER, 4.0, float(data["sure"]), 7.0)
		"kapi_acilir":
			_breath(at, data)
		"kapi_kapanir":
			s.puff(_spot(DOOR), 3, 0.7, 0.4, SOOT)
			out.burst(Sprites.CHIP, Sprites.TUMBLE, _spot(DOOR), 3, 1.8, 0.9, 0.12, WOOD, 0.0, 12.0)
			s.shaken.emit(0.12)
		"hamle_sarkit_yagmuru": # Çatı silkelenir.
			for n in 9:
				s.later(n * 0.1, func() -> void:
					var roof := _spot(Vector3(s.rng.randf_range(-1.1, 1.1), 3.9, s.rng.randf_range(-0.6, 0.6)))
					out.burst(Sprites.CHIP, Sprites.TUMBLE, roof, 2, 2.4, 1.2, 0.18, SLATE, 0.0, 10.0)
					s.puff(roof, 1, 0.6, 0.3, SOOT))
			s.shaken.emit(0.16)
		"kiremit_duser":
			_tile_breaks(at, data["yari"])
		"hamle_davet":
			_lit = 0
			s.gust(at, 16.0, 0.6, 1.8)
		"pencere_yanar":
			_window(int(data["sira"]))
		"davet_calar":
			_bell(at, data)
		"hamle_cagir":
			for n in 6:
				s.later(n * 0.13, func() -> void: out.burst(Sprites.BOARD if n % 2 else Sprites.CHIP, Sprites.TUMBLE, _spot(DOOR), 1, 2.6, 1.4, 0.2, WOOD, 0.0, 10.0, Vector3(0, 0, 1)))
		"hamle_hamle": # Dört ayağını sırayla vurur.
			for n in 4:
				s.later(0.12 + n * 0.22, func() -> void:
					var foot := _spot(FEET[n])
					out.mark(Sprites.CRACK, foot, 1.5, 7.0, Color(0.03, 0.03, 0.04, 0.8), s.rng.randf() * TAU)
					out.mark(Sprites.PUFFRING, foot, 0.8, 0.4, Color(DANGER, 0.7), 0.0, 0.8, 2.6)
					s.puff(foot, 2, 0.8, 0.4)
					s.shaken.emit(0.12 + n * 0.04))
		"omuz":
			_moves_out(at, data["yon"])
		"omuz_vurur":
			out.burst(Sprites.BOARD, Sprites.TUMBLE, s.hero() + Vector3(0, 0.9, 0), 4, 4.4, 1.6, 0.26, WOOD, 0.0, 12.0, data["yon"])
			s.shaken.emit(0.35)
		"sersemledi":
			_rams(at)
		"fener_soner": # Alev yuvasından ayrılır, eve doğru süzülür: o da eve dönmek ister.
			out.fly(Sprites.SOUL, Sprites.FACE, at + Vector3(0, 2.1, 0), (_spot(DOOR) - at) * 0.28, 1.6, 0.4, 0.1, Color(GOLD, 0.9), 1.0, 0.0, 0.4)
			s.puff(at + Vector3(0, 2.0, 0), 2, 0.4, 0.4, SOOT, Vector3(0, 0.8, 0))
			out.mark(Sprites.PUFFRING, at, 1.2, 40.0, Color(0.05, 0.04, 0.05, 0.7))
		"sokak_coker":
			_plot_falls(at)
		"arena":
			s.gust(at, 16.0, 1.3, 1.6)
			s.shaken.emit(0.4)

## Pencere altına döner; ışığı yerdeki parçasına uzanır.
func _window(n: int) -> void:
	_lit = n
	var pane := _spot(WINDOWS[n - 1] + Vector3(0, 0, 0.2))
	s.sprites.fly(Sprites.FLASH, Sprites.FACE, pane, Vector3.ZERO, 0.45, 0.4, 2.4, Color(GOLD, 1.0), 1.0)
	var spots: Array = swarm.packs.get(House.KEY, {}).get("isik", [])
	if spots.is_empty():
		return
	var spot: Vector3 = spots[(n - 1) % spots.size()]
	for k in 5:
		s.later(k * 0.05, func() -> void: s.sprites.fly(Sprites.PETAL, Sprites.FACE, pane, (spot - pane) * 1.6, 0.6, 0.2, 0.1, Color(GOLD, 1.0), 1.0))
	s.flash(spot + Vector3(0, 1.6, 0), GOLD, 5.0, 2.6, 7.0)

# --- Her kare ---

func tick(delta: float) -> void:
	if not s.field() or not swarm.packs.has(House.KEY):
		return
	var i: int = House.find(swarm)
	if i < 0:
		return
	var out: Sprites = s.sprites
	var b: Dictionary = swarm.packs[House.KEY]
	for omen: Dictionary in swarm.omens:
		if omen["ad"] == "kiremit_duser" and s.standing(omen["pos"]):
			var drop := clampf(float(omen["left"]) / 0.5, 0.0, 1.0) # Son yarım saniyede iner; öncesinde havada, gölgesi yerdedir.
			out.now(Sprites.BOARD, Sprites.FACE, omen["pos"] + Vector3(0, 0.2 + 7.0 * drop, 0), 0.7, 0.7, SLATE, 0.3, out.clock * 7.0 + omen["pos"].x)
	if b["kapi"]: # Açık kapı: içerisi görünür ve yaralanır.
		var beat := 0.75 + 0.25 * sin(out.clock * 21.0)
		out.now(Sprites.GLOW, Sprites.FACE, _spot(DOOR + Vector3(0, 0, 0.3)), 2.2, 0.0, Color(1.0, 0.55, 0.2, 0.8 * beat), 1.0)
		out.now(Sprites.GLOW, Sprites.FLAT, _spot(Vector3(0, 0.12, 2.2)), 3.4, 0.0, Color(1.0, 0.55, 0.2, 0.5 * beat), 1.0)
	for spot: Vector3 in b["isik"]:
		_pane(spot, float(b["yari"]))
	for n in _lit if not (b["isik"] as Array).is_empty() else 0:
		out.now(Sprites.GLOW, Sprites.FACE, _spot(WINDOWS[n] + Vector3(0, 0, 0.25)), 1.1, 0.0, Color(GOLD, 0.8), 1.0)
	if swarm.mind[i].has("kalkti"): # Ocağı hâlâ yanar: evreyle bacası koyulaşır.
		_smoke -= delta
		if _smoke <= 0.0:
			_smoke = 0.55 - 0.12 * swarm.phase[i]
			out.fly(Sprites.MIST + s.rng.randi_range(0, 1), Sprites.FACE, _spot(CHIMNEY), Vector3(0.3, 1.1, 0), 2.2, 0.4, 1.5, Color(SOOT, 0.4), 0.0, 0.0, 0.5, 0.4)

## Yere düşen pencere ışığı: altın halka, içinde dört gözlü pencerenin gölgesi. Tehlikenin turuncusundan ayrı durur.
func _pane(spot: Vector3, wide: float) -> void:
	var out: Sprites = s.sprites
	var at := spot + Vector3(0, 0.14, 0)
	var beat := 0.5 + 0.5 * sin(out.clock * 6.0)
	out.now(Sprites.GLOW, Sprites.FLAT, at, wide * 2.9, 0.0, Color(GOLD, 0.6 + 0.2 * beat), 1.0)
	out.now(Sprites.RING, Sprites.FLAT, at, wide * 2.2, 0.0, Color(GOLD, 1.0), 1.0)
	for x: float in [-0.42, 0.42]:
		for z: float in [-0.42, 0.42]:
			out.now(Sprites.GLOW, Sprites.FLAT, at + Vector3(x, 0.01, z) * wide, wide * 0.95, 0.0, Color(1.0, 0.86, 0.5, 0.75), 1.0)
	out.now(Sprites.BEAM, Sprites.STAND, spot, 1.7, 4.0, Color(GOLD, 0.24 + 0.1 * beat), 1.0)
