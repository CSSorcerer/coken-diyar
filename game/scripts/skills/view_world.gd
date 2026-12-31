extends RefCounted
## Canavar davranışının, durum etkilerinin ve yeni tuzakların görüntüsü ve sesi. Kuralları swarm.did, traps.stirred ve
## player.afflicted bildirir. Sesi creature_sounds.gd çalar.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Status := preload("res://game/scripts/skills/status.gd")
const COLD := Color(0.5, 0.78, 1.0)
const GRIEF := Color(0.62, 0.55, 1.0) ## Yasçının çanı.
const GHOST := Color(0.35, 1.0, 0.65)
const TOP := {"ENM_005": 2.5, "BOS_001": 3.4, "BOS_002": 4.4, "ENM_011": 2.1, "ENM_013": 2.2, "ENM_015": 2.6, "ENM_020": 2.1, "ENM_022": 2.4, "ENM_024": 2.0, "ENM_025": 3.0, "BOS_003": 4.2, "BOS_005": 3.9, "BOS_006": 4.8} ## Baş üstü işaretinin yüksekliği.
const GRAVITY := 7.0
const HALF_DRAG := 1.8

var main: Node
var fx: Node3D
var ruin: Node3D
var swarm: RefCounted
var scraps: Array[Dictionary] = [] ## Süzülen kâğıtlar.
var _rings: Array[Dictionary] = [] ## Yasçı çalarken büyüyen uyarı halkası.

func setup(main_node: Node, effects: Node3D, wreck: Node3D) -> void:
	main = main_node
	fx = effects
	ruin = wreck
	swarm = main.swarm_view.swarm
	swarm.did.connect(_did)
	swarm.removed.connect(_died)
	main.traps.stirred.connect(_stirred)
	main.traps.fired.connect(func(at: Vector3, _id: String, tile: int) -> void: swarm.Mind.learn_trap(swarm, tile, at))
	main.player.afflicted.connect(_caught)

func say(event: String, at := Vector3.INF) -> void:
	main.get_node("/root/Audio").event(event, at)

func _alive() -> bool:
	return ruin != null and ruin.alive

func _did(what: String, at: Vector3, data: Dictionary) -> void:
	match what:
		"uyari":
			if _alive():
				ruin.marks.add(ruin.marks.SHADOW, at, Vector2.ONE * data["yari"] * 2.3, data["sure"], randf() * TAU)
		"cik", "toprak":
			_soil(at, 9 if what == "cik" else 5, 3.6)
			main.camera.shake(0.1)
		"gomul":
			_soil(at, 7, 2.6)
		"kabar":
			_soil(at, 1, 1.4)
		"can_basla":
			_rings.append({"at": at, "left": data["sure"], "sure": data["sure"], "yari": data["yari"]})
		"can":
			fx.ground(Fx.TOLL, at, data["yari"] * 2.2, 1.1, GRIEF)
			fx.sprite(Fx.GLOW, at + Vector3(0, 1.9, 0), 2.6, 0.5, GRIEF)
			main.camera.shake(0.1)
		"can_ses":
			fx.ground(Fx.TOLL, at, data["yari"] * 2.4, 0.6, COLD)
		"adini_okudu":
			fx.line(Fx.CHAIN, at + Vector3(0, 3.5, 0), at, 0.7, 0.5, GRIEF)
			_soil(at, 6, 2.0)
		"cagri":
			fx.ground(Fx.RING, at, 3.6, 0.5, GHOST)
			if _alive():
				ruin.puffs.dust(at, 4, 1.3, Vector3.ZERO, 0.45)
		"isinlan":
			for spot: Vector3 in [at, data["yer"]]:
				fx.sprite(Fx.GLOW, spot + Vector3(0, 0.8, 0), 2.6, 0.35, Color(0.8, 0.4, 1.0))
				if _alive():
					ruin.puffs.smoke(spot + Vector3(0, 0.5, 0), 0.7)
					ruin.puffs.dust(spot, 4, 1.0, Vector3.ZERO, 0.5)
			fx.line(Fx.SLASH, at + Vector3(0, 0.7, 0), data["yer"] + Vector3(0, 0.7, 0), 0.8, 0.25, Color(0.75, 0.45, 1.0))
		"bolun":
			fx.ground(Fx.RING, at, 2.8, 0.4, GHOST)
			if _alive():
				ruin.debris.scatter(at + Vector3(0, 0.5, 0), 6, 3.2, Vector3.ZERO, 0.8)
		"emdi":
			fx.line(Fx.CHAIN, main.player.position + Vector3(0, 1, 0), at + Vector3(0, 0.8, 0), 0.4, 0.3, Color(1.0, 0.15, 0.2))
		"carp":
			fx.sprite(Fx.STARS, at + Vector3(0, 1.9, 0), 1.6, 0.4, Color(1.0, 0.85, 0.4))
		"cagir", "yaylim":
			fx.sprite(Fx.GLOW, at + Vector3(0, 1.4, 0), 1.8, 0.35, Color(1.0, 0.5, 0.18))
		"isik_boguldu":
			for k in 6:
				scraps.append({"at": at, "vel": Vector3(randf_range(-1.5, 1.5), randf_range(0.5, 2.0), randf_range(-1.5, 1.5)), "left": 1.6, "seed": randf()})
		"etki_donma":
			fx.ground(Fx.ICE, at, 2.4, 1.8, COLD)
		"etki_isaret":
			fx.ground(Fx.STAMP, at, 1.5, 0.4, Color(0.86, 0.2, 0.13))

func _soil(at: Vector3, count: int, power: float) -> void:
	if _alive():
		ruin.debris.scatter(at + Vector3(0, 0.1, 0), count, power, Vector3.ZERO, 0.7, 0.5)
		ruin.puffs.dust(at, clampi(count / 2, 1, 4), 0.9, Vector3.ZERO, 0.5)

## Türüne göre dağılma (`olum`): Geri Dönen mektuplarını, güveler kâğıtlarını, Yasçı mumlarını bırakır.
func _died(at: Vector3, data: Dictionary, fell: bool) -> void:
	if fell or not data.has("olum"):
		return
	var how: Dictionary = data["olum"]
	if _alive() and int(how["parca"]) > 0:
		ruin.debris.scatter(at + Vector3(0, 0.5, 0), int(how["parca"]) / 2 + 1, 3.0, Vector3.ZERO, 0.7)
	if how["iz"] in ["mektup", "kagit", "kunye"]:
		for k in 5:
			scraps.append({"at": at + Vector3(0, 0.8, 0), "vel": Vector3(randf_range(-2, 2), randf_range(1.0, 3.4), randf_range(-2, 2)), "left": randf_range(1.2, 2.2), "seed": randf()})
	if how["iz"] == "kunye" and _alive():
		ruin.puffs.smoke(at + Vector3(0, 0.9, 0), 0.6)
	if "donma" in data.get("etkiler", []): # Donmuşken ölen buz gibi kırılır.
		fx.ground(Fx.ICE, at, 3.0, 2.6, COLD)
		fx.sprite(Fx.FLASH, at + Vector3(0, 0.7, 0), 2.2, 0.25, COLD)
		say("donuk_kirilir", at)
		if _alive():
			ruin.debris.scatter(at + Vector3(0, 0.6, 0), 7, 4.4, Vector3.ZERO, 0.7)

func _stirred(at: Vector3, id: String, data: Dictionary) -> void:
	match id:
		"TRP_004":
			_soil(at, 4, 1.6)
			say("mezar_kapar", at)
		"TRP_005":
			say("mektup_tukurur", at)
			if _alive():
				var way: Vector3 = data["yon"]
				ruin.marks.add(ruin.marks.STRIP, at + way * (float(data["uzun"]) * 0.5 + 0.6), Vector2(1.1, data["uzun"]), float(data["sure"]) + 0.6, atan2(way.x, way.z) + PI)
				ruin.puffs.smoke(at + way * 0.5 + Vector3(0, 0.9, 0), 0.5)
		"mektup":
			fx.sprite(Fx.GLOW, at, 1.3, 0.25, Color(1.0, 0.5, 0.15))
			if _alive():
				ruin.puffs.embers(at, 4, 1.6)
				if main.room.is_walkable(at):
					ruin.marks.add(ruin.marks.SCORCH, at, Vector2.ONE * 0.9, ruin.marks.COOL)

## Kahramana bir etki bulaşınca: ses, kısa işaret; tutulduysa ne yapacağı yazılır.
func _caught(kind: String) -> void:
	say("bulasir_" + kind)
	if kind == "bagli":
		main.town.say(main.tr("UI_FX_BAGLI"), 1.6)

## Her kare: baş üstü işaretleri, kahramanın üstündeki etkiler, süzülen kâğıtlar, uçan mektuplar.
func draw(delta: float, time: float) -> void:
	for i: int in swarm.count():
		if not swarm.fx[i].is_empty() and not swarm.mind[i].has("gizli"):
			_mark(swarm.pos[i], float(TOP.get(swarm.kind[i], 1.75)), swarm.fx[i], swarm.girth(i), i * 0.17)
		elif swarm.mind[i].has("cosku"):
			fx.now(Fx.GLOW, fx.flat(swarm.pos[i], 1.9), GRIEF, 0.25, 0.7)
	var hero: Vector3 = main.player.position
	if not main.player.fx.is_empty():
		_mark(hero, 2.3, main.player.fx, 0.0, 0.5)
	for k in range(_rings.size() - 1, -1, -1):
		var r := _rings[k]
		r["left"] -= delta
		if r["left"] <= 0.0:
			_rings.remove_at(k)
			continue
		fx.now(Fx.HALO, fx.flat(r["at"], r["yari"] * 2.0 * (1.0 - r["left"] / r["sure"])), GRIEF, 0.0, 0.8)
	for k in range(scraps.size() - 1, -1, -1):
		var s := scraps[k]
		s["left"] -= delta
		if s["left"] <= 0.0 or k >= 40:
			scraps.remove_at(k)
			continue
		var v: Vector3 = s["vel"]
		v.y = maxf(v.y - GRAVITY * delta, -1.1) # Kâğıt düşmez, süzülür.
		v.x += sin(time * 5.0 + s["seed"] * 20.0) * delta * 4.0
		s["vel"] = Vector3(v.x * (1.0 - HALF_DRAG * delta), v.y, v.z * (1.0 - HALF_DRAG * delta))
		s["at"] += s["vel"] * delta
		s["at"].y = maxf(s["at"].y, 0.12)
		var turn := Basis.from_euler(Vector3(time * 3.0 * s["seed"] - 1.2, s["seed"] * 6.0, sin(time * 4.0 + s["seed"] * 9.0) * 0.6))
		fx.now(Fx.LETTER, Transform3D(turn.scaled(Vector3.ONE * 0.34), s["at"]), Color.WHITE, clampf(0.7 - s["left"], 0.0, 0.6), minf(s["left"] * 3.0, 1.0), s["seed"])
	for l: Dictionary in main.traps.letters:
		var spin := Basis(Vector3.UP, time * 11.0 + l["pos"].z) * Basis(Vector3.RIGHT, -1.0)
		fx.now(Fx.LETTER, Transform3D(spin.scaled(Vector3.ONE * 0.75), l["pos"]), Color(1.0, 0.5, 0.2), 0.25)
		if _alive() and randf() < 0.3:
			ruin.puffs.embers(l["pos"], 1, 0.9)

func _mark(at: Vector3, high: float, bag: Dictionary, wide: float, seed_: float) -> void:
	var over := at + Vector3(0, high, 0)
	match Status.shown(bag):
		"sersem":
			fx.now(Fx.STARS, fx.facing(over, 1.25 + wide), Color(1.0, 0.85, 0.45), 0.0, 1.0, seed_)
		"donma", "yavas":
			fx.now(Fx.ICE, fx.flat(at, 1.6 + wide), COLD, 0.1, 1.0, seed_)
		"isaret":
			if main.class_id == "CHR_004": # Nine damga basmaz; papatyayı view_nine_live.gd çizer.
				fx.now(Fx.GLOW, fx.facing(over, 0.9), Color(1.0, 0.8, 0.42), 0.1)
			elif main.class_id == "CHR_005": # Saatçi'ninki küçük bir kadrandır: ibresi kalan süreyi sayar.
				fx.now(Fx.DIAL, fx.facing(over, 0.75), Color(0.86, 0.72, 1.0), 1.0 - fmod(float(bag["isaret"]["left"]), 4.0) / 4.0)
			else:
				fx.now(Fx.STAMP, fx.facing(over, 0.62), Color(0.9, 0.22, 0.15), 0.0, 1.0, 0.2)
		"korku":
			fx.now(Fx.RING, fx.facing(over, 0.8 + wide), COLD, fmod(Time.get_ticks_msec() * 0.0016 + seed_, 1.0), 1.0, seed_)
		"bagli":
			fx.now(Fx.KNOT, fx.flat(at, 1.7 + wide), GHOST, 0.0, 0.9, seed_)
		"yanik":
			if _alive() and randf() < 0.22:
				ruin.puffs.embers(at + Vector3(0, 0.7, 0), 1, 1.3)
		"zehir":
			fx.now(Fx.GLOW, fx.facing(at + Vector3(0, 0.9, 0), 1.3), Color(0.4, 0.9, 0.2), 0.3, 0.5, seed_)
		"zayif": # Işık çarpmış: üstünde sönük bir parıltı titrer.
			fx.now(Fx.GLOW, fx.facing(at + Vector3(0, 0.9, 0), 1.1), Color(1.0, 0.95, 0.55), 0.35, 0.4, seed_)
		"solgun": # Ayağının altında soluk halka: çevreden gelen ağırlık.
			fx.now(Fx.HALO, fx.flat(at, 1.3 + wide), COLD, 0.2, 0.35, seed_)
		"kanama":
			if _alive() and randf() < 0.12:
				ruin.debris.launch(at + Vector3(0, 0.6, 0), Vector3(randf_range(-0.6, 0.6), 0.6, randf_range(-0.6, 0.6)), 0.3)
