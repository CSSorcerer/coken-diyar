extends RefCounted
## Süslerin kırılışı: her tür kendi gibi yıkılır ve kendi kalıntısını bırakır. `w`: ruin.gd.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const FALL := 1.98 ## Üst parça yere değene kadar bu kadar döner (radyan).
const STUMP := 1.3 ## Sütun bu yükseklikten kopar.

static func run(w: Node3D, prop: Dictionary, kind: String, way: Vector3) -> void:
	w.heard.emit("kirilir_" + kind, prop["at"])
	match kind:
		"sutun":
			_column(w, prop, clear_way(w, prop["at"], way, float(w.cfg["sutun"]["boy"])))
		"melek":
			_statue(w, prop, clear_way(w, prop["at"], way, float(w.cfg["sutun"]["boy"]) + 0.8))
		"agac":
			_tree(w, prop, clear_way(w, prop["at"], way, 2.0))
		"sutun_kirik":
			_swap(w, prop, w.kit.name_of("sutun_alt"), Basis.from_scale(Vector3(0.95, 0.72, 0.95)))
			_burst(w, prop["at"] + Vector3(0, 1.4, 0), way, 12, 3.4)
			w.trace("iri_0_kirik", beside(w, prop["at"], way, 1.5), w.rng.randf() * TAU, 0.85)
			w.stamps.bare(beside(w, prop["at"], way.rotated(Vector3.UP, 1.6), 1.45))
		"lahit":
			_swap(w, prop, "lahit_kirik", Basis.IDENTITY)
			_burst(w, prop["at"] + Vector3(0, 0.8, 0), way, 10, 3.0)
		"duvar":
			# Duvar çöker ama moloz seti geçit vermez.
			_swap(w, prop, "", Basis.from_scale(Vector3(1, 0.5, 1)))
			_burst(w, prop["at"] + Vector3(0, 1.0, 0), way, 16, 3.6)
			w.trace("iri_0_kirik", beside(w, prop["at"], way, 1.5), w.rng.randf() * TAU, 0.9)
		"mezar", "kitabe": # Zindanın takımında `mezar_kirik` ikiye bölünmüş kitabedir.
			w.topple.stop(prop["parca"])
			var worn: bool = prop["tur"] == "mezar_4"
			_swap(w, prop, w.kit.name_of("toz_yigini_0" if worn else "mezar_kirik"), Basis.IDENTITY)
			_burst(w, prop["at"] + Vector3(0, 0.6, 0), way, 7, 3.2, 0.8)
		"posta_kutusu": # Direği kırılır, içindeki bütün mektuplar ortalığa saçılır.
			_swap(w, prop, w.kit.name_of("mezar_kirik"), Basis.IDENTITY)
			_burst(w, prop["at"] + Vector3(0, 1.0, 0), way, 9, 3.2, 0.7)
		"mantar": # Et gibi dağılır: şapka söner, geriye tozu kalır.
			var girth: float = (prop["durus"] as Basis).get_scale().x
			_swap(w, prop, w.kit.name_of("toz_yigini_0"), Basis.from_scale(Vector3.ONE * 0.55))
			w.debris.scatter(prop["at"] + Vector3(0, 0.3 * girth, 0), int(3 + 2 * girth), 2.2, way * 0.6, 0.6 * girth, 0.5)
			w.puffs.dust(prop["at"] + Vector3(0, 0.5 * girth, 0), 4, 0.9 * girth, way * 0.3, 0.7)
		"kristal": # Buz şıngırdayarak dağılır, kökü yerde kalır.
			_swap(w, prop, "", Basis.from_scale(Vector3(0.9, 0.3, 0.9)))
			w.debris.scatter(prop["at"] + Vector3(0, 0.4, 0), 7, 3.4, way * 0.6, 0.6, 0.5)
			w.puffs.dust(prop["at"] + Vector3(0, 0.3, 0), 2, 0.6, way * 0.4, 0.4)
		"buz_sutun": # Direk gibi devrilmez, olduğu yerde patlar; dibi yolu kesmeyi sürdürür.
			_brace(w, prop["at"], STUMP, way, 0.3)
			_swap(w, prop, "", Basis.from_scale(Vector3(1.05, 0.34, 1.05)))
			_burst(w, prop["at"] + Vector3(0, 1.8, 0), way, 18, 4.0)
			w.trace("iri_1_kirik", beside(w, prop["at"], way, 1.5), w.rng.randf() * TAU, 1.0)
		"midye": # Kabuklar açılıp saçılır; taşı kumda kalır.
			_swap(w, prop, "moloz_3", Basis.from_scale(Vector3.ONE * 0.8))
			w.debris.scatter(prop["at"] + Vector3(0, 0.4, 0), 6, 3.0, way * 0.6, 0.45, 0.5)
			w.puffs.dust(prop["at"] + Vector3(0, 0.3, 0), 2, 0.6, way * 0.4, 0.4)
		"dolap", "sepet": # Tahtası dağılır; ayrılmış mektuplar yeniden karışır.
			var big: bool = kind == "dolap"
			_swap(w, prop, "moloz_2" if big else "moloz_4", Basis.from_scale(Vector3.ONE * (1.0 if big else 0.6)))
			_burst(w, prop["at"] + Vector3(0, 0.9 if big else 0.4, 0), way, 9 if big else 4, 3.0, 0.7 if big else 0.4)
			w.heard.emit("mektup_sacilir", prop["at"])
		"vazo":
			_swap(w, prop, "vazo_kirik", Basis.IDENTITY)
			_burst(w, prop["at"] + Vector3(0, 0.4, 0), way, 6, 3.0, 0.55)
		"mumlar":
			w.breakables.snuff(prop)
			w.topple.tip(prop["parca"], prop["at"], way, 1.35, 0.0, func() -> void: prop["kirik"] = true, 14.0)
			w.puffs.embers(prop["at"] + Vector3(0, 0.25, 0), 3, 1.4)
		"fener":
			_lantern(w, prop, way)
		"boru", "numara", "kadran", "disli", "mektup":
			(load("res://game/scripts/wreck/collapse_brass.gd") as GDScript).run(w, prop, kind, way)

## Süsün yerine kalıntısını koyar; "" ise aynı parça ezilir.
static func _swap(w: Node3D, prop: Dictionary, part: String, squash: Basis) -> void:
	var layers: Node3D = w.room.painted.layers
	w.topple.stop(prop["parca"])
	var name: String = prop["tur"] if part == "" else part
	layers.remove(prop["parca"])
	prop["parca"] = layers.add(name, prop["at"], (prop["durus"] as Basis) * squash, Color.WHITE, prop["hucre"])
	prop["kirik"] = true

static func _burst(w: Node3D, at: Vector3, way: Vector3, count: int, power: float, scale_by := 1.0) -> void:
	w.debris.scatter(at, count, power, way * 0.6, scale_by, 0.5)
	w.puffs.dust(at, 4, 1.0 * scale_by, way * 0.4, 0.5)
	w.puffs.dust(at * Vector3(1, 0, 1), 3, 1.3 * scale_by, Vector3.ZERO, 0.4)
	w.trace("toz_yigini", at * Vector3(1, 0, 1) + way * 0.7, w.rng.randf() * TAU, scale_by)
	w.shake.emit(0.16 * scale_by)

## Kalıntının düşeceği yan karo; doluysa boş komşu.
static func beside(w: Node3D, at: Vector3, way: Vector3, far: float) -> Vector3:
	for turn: float in [0.0, 0.8, -0.8, 1.6, -1.6, 2.4, -2.4, PI]:
		var spot := at + way.rotated(Vector3.UP, turn) * far
		if w.inside(spot) and w.room.is_walkable(spot):
			return spot
	return Vector3.INF

## Yıkılışa en açık yön: darbenin aksine yakın, duvara ve korunan yere değmeyen. Boşluğa da devrilebilir.
static func clear_way(w: Node3D, at: Vector3, away: Vector3, length: float) -> Vector3:
	var best := away
	var score := -INF
	for n in 16:
		var way := away.rotated(Vector3.UP, TAU * n / 16.0)
		var value := way.dot(away)
		for far: float in [0.45, 0.75, 1.0]:
			var spot := at + way * length * far
			if not w.inside(spot):
				value -= 0.5
			elif w.room.is_blocked(spot):
				value -= 3.0
			elif not w.room.is_walkable(spot):
				value -= 0.25
			for tile: int in w.room.grid.protected:
				if w.room.tile_center(tile).distance_to(spot) < 1.8:
					value -= 6.0
		if value > score:
			score = value
			best = way
	return best

## Uyarı şeridi: devrilecek yer önceden turuncu yanar.
static func _strip(w: Node3D, at: Vector3, way: Vector3, from: float, to: float, time: float) -> void:
	w.marks.add(w.marks.STRIP, at + way * (from + to) * 0.5, Vector2(float(w.cfg["sutun"]["genislik"]) * 2.0, to - from), time, atan2(-way.x, -way.z))

static func _along(at: Vector3, way: Vector3, from: float, to: float) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for n in 5:
		out.append(at + way * lerpf(from, to, n / 4.0))
	return out

## Yere vuran gövde: hasar, sarsıntı, toz, yonga; başka süslere de çarpar.
static func _slam(w: Node3D, at: Vector3, way: Vector3, from: float, to: float) -> void:
	var line := _along(at, way, from, to)
	w.fallers.hurt(line, float(w.cfg["sutun"]["genislik"]), float(w.cfg["sutun"]["hasar"]) * w.swarm.damage_power)
	for p in line:
		if w.standing(p):
			w.puffs.dust(p + Vector3(0, 0.3, 0), 3, 1.5, Vector3.ZERO, 0.75)
			w.debris.scatter(p + Vector3(0, 0.3, 0), 6, 3.6, Vector3.ZERO, 1.25)
		else:
			w.debris.scatter(p + Vector3(0, 0.3, 0), 2, 1.5)
		w.breakables.strike(p, 0.7, w.cfg["guc"]["sutun"], p - way)
	var middle := at + way * (from + to) * 0.5
	if w.standing(middle):
		w.marks.add(w.marks.RING, middle, Vector2.ONE * 5.5, 0.7, 0.0, w.puffs.tone)
		w.crack(middle)
		w.tile_crack(middle)
	w.shake.emit(0.5)
	w.heard.emit("govde_yere", middle)

static func _brace(w: Node3D, at: Vector3, high: float, way: Vector3, wait: float) -> void:
	w.crack(at + way * 0.8)
	w.chips(at + Vector3(0, high, 0) + way * 0.5, 9, way)
	w.puffs.dust(at + Vector3(0, high, 0), 4, 1.0, Vector3.ZERO, 0.55)
	w.puffs.dust(at, 3, 1.1, Vector3.ZERO, 0.4)
	w.leak(at + Vector3(0, high + 0.3, 0), wait)

static func _column(w: Node3D, prop: Dictionary, way: Vector3) -> void:
	var layers: Node3D = w.room.painted.layers
	var at: Vector3 = prop["at"]
	var wait: float = w.cfg["sutun"]["uyari_sn"]
	var size: float = (prop["durus"] as Basis).get_scale().x
	var length: float = w.cfg["sutun"]["boy"]
	_brace(w, at, STUMP * size, way, wait)
	_strip(w, at, way, 0.6, length + 0.3, wait + w.topple.time(FALL))
	# Önce kırılır: üstü ayrı parça olur, dibi yerinde kalır ve yolu kesmeyi sürdürür.
	w.topple.stop(prop["parca"])
	var base: Transform3D = prop["parca"]["yer"]
	layers.remove(prop["parca"])
	prop["parca"] = layers.add(w.kit.name_of("sutun_alt"), base.origin, base.basis, Color.WHITE, prop["hucre"])
	prop["kirik"] = true
	var top: Dictionary = layers.add(w.kit.name_of("sutun_ust"), base * Vector3(0, STUMP, 0), base.basis, Color.WHITE, prop["hucre"])
	w.topple.tip(top, at + Vector3(0, STUMP * size, 0) + way * 0.45 * size, way, FALL, wait, func() -> void:
		layers.remove(top)
		_slam(w, at, way, 0.7, length)
		w.stamps.bare(beside(w, at, way.rotated(Vector3.UP, 1.6), 1.45))
		if w.standing(at + way * 1.7):
			layers.add(w.kit.name_of("sutun_yatik"), at, Basis(Vector3.UP, atan2(-way.z, way.x)).scaled(Vector3.ONE * size), Color.WHITE, layers.cell_of(at + way * 1.7))
		else:
			w.debris.scatter(at + way * 1.8 + Vector3(0, 0.3, 0), 7, 2.0, way, 2.4) # Üstü boşluğa dökülür.
		w.leak(at + Vector3(0, STUMP * size, 0), 3.0))

static func _statue(w: Node3D, prop: Dictionary, way: Vector3) -> void:
	var layers: Node3D = w.room.painted.layers
	var at: Vector3 = prop["at"]
	var wait: float = w.cfg["sutun"]["uyari_sn"]
	var length: float = float(w.cfg["sutun"]["boy"]) + 0.8
	_brace(w, at, 0.5, way, wait)
	_strip(w, at, way, 0.6, length, wait + w.topple.time(1.5))
	w.topple.tip(prop["parca"], at + way * 0.55 + Vector3(0, 0.1, 0), way, 1.5, wait, func() -> void:
		_swap(w, prop, w.kit.name_of("sutun_alt"), Basis.from_scale(Vector3(1.1, 0.42, 1.1)))
		_slam(w, at, way, 0.8, length)
		# Kanadı ve eli tanınır: neyin yıkıldığı bellidir.
		w.trace("iri_3_kirik", at + way * 2.2, atan2(-way.z, way.x), 1.1, true)
		w.trace("iri_0_kirik", at + way * 3.6, w.rng.randf() * TAU, 0.8, true))

## Ağaç kökünden yarı sökülür ve öyle kalır; bir dalı kopup düşer.
static func _tree(w: Node3D, prop: Dictionary, way: Vector3) -> void:
	var at: Vector3 = prop["at"]
	_brace(w, at, 0.2, way, 0.7)
	w.topple.tip(prop["parca"], at + way * 0.3, way, 0.36, 0.7, func() -> void:
		prop["kirik"] = true
		w.trace("toz_yigini", at - way * 0.7, w.rng.randf() * TAU, 1.3)
		w.trace("iri_2_kirik", beside(w, at, way, 1.9), w.rng.randf() * TAU, 1.0, true)
		_burst(w, at + way * 1.4 + Vector3(0, 1.6, 0), way, 8, 2.4, 0.8), 3.0)

## Fener devrilir: alev savrulur, yerde birkaç kez parlar, söner; yağın düştüğü yer yanar.
static func _lantern(w: Node3D, prop: Dictionary, way: Vector3) -> void:
	w.breakables.douse(prop, 2.6)
	w.topple.tip(prop["parca"], prop["at"], way, 1.5, 0.12, func() -> void:
		var layers: Node3D = w.room.painted.layers
		var fall: Vector3 = prop["at"] + way * 1.9
		layers.remove(prop["parca"])
		var yaw: float = atan2(-way.z, way.x) - w.kit.lies_toward("fener_kirik")
		prop["parca"] = layers.add(w.kit.name_of("fener_kirik"), prop["at"], Basis(Vector3.UP, yaw), Color.WHITE, prop["hucre"])
		prop["kirik"] = true
		prop["dustu"] = fall + Vector3(0, 0.3, 0)
		if w.standing(fall):
			w.marks.add(w.marks.SCORCH, fall, Vector2.ONE * 2.1, w.marks.COOL)
			w.puffs.dust(fall, 3, 0.7, Vector3.ZERO, 0.35)
		w.puffs.embers(fall + Vector3(0, 0.3, 0), 12, 2.6)
		w.debris.scatter(fall + Vector3(0, 0.2, 0), 4, 2.4, way, 0.6)
		w.shake.emit(0.1)
		w.heard.emit("fener_kirilir", fall), 9.0)
