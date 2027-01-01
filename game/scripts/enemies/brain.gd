extends RefCounted
## Canavar davranışları (GDD 03). `s`: sürü (swarm.gd), `i`: sıra.

enum { YURU, HAZIRLIK, HUCUM }

const SHOT_LIFE := 3.0
const SHOT_RADIUS := 0.55
const Mind := preload("res://game/scripts/enemies/mind.gd")
const Harm := preload("res://game/scripts/enemies/harm.gd")
const Act1 := preload("res://game/scripts/enemies/act1.gd")

static func act(s: RefCounted, i: int, delta: float, player_pos: Vector3) -> void:
	var data: Dictionary = s.defs[s.kind[i]]
	s.timer[i] = maxf(s.timer[i] - delta, 0.0)
	if data.has("evre_esikleri"):
		(s.Moves if data.get("beyin", "") == "hamle" else s.BossBrain).act(s, i, delta, player_pos, data)
	elif data.has("akil"):
		s.Act3.act(s, i, delta, player_pos, data)
	elif Act1.KNOWN.has(data.get("davranis", "")):
		Act1.act(s, i, delta, player_pos, data)
	elif s.Act2.KNOWN.has(data.get("davranis", "")):
		s.Act2.act(s, i, delta, player_pos, data)
	elif data.has("menzil"):
		_shooter(s, i, delta, player_pos, data)
	elif data.has("hucum_hizi"):
		_charger(s, i, delta, player_pos, data)
	elif s.pack[i] >= 0:
		Mind.melee(s, i, delta, player_pos)
	else:
		s.walk(i, delta, player_pos, 1.0)

## İki nokta arasında sütun ya da duvar var mı?
static func sees(s: RefCounted, from: Vector3, to: Vector3) -> bool:
	var steps := ceili(from.distance_to(to) / 0.9)
	for n in range(1, steps):
		if s.ground.is_blocked(from.lerp(to, float(n) / steps)):
			return false
	return true

## Görüş hattını korur, atıştan sonra yer değiştirir, öbeğiyle yaylım ateşi açar, yaralanınca siper alır.
static func _shooter(s: RefCounted, i: int, delta: float, player_pos: Vector3, data: Dictionary) -> void:
	var m: Dictionary = s.mind[i]
	var rule: Dictionary = Mind.rules()
	var to := player_pos - s.pos[i] as Vector3
	to.y = 0.0
	var far := to.length()
	var reach: float = data["menzil"]
	m["bak"] = float(m.get("bak", 0.0)) - delta
	if m["bak"] <= 0.0:
		m["bak"] = 0.25
		m["gorur"] = sees(s, s.pos[i], player_pos)
	if _cover(s, i, delta, player_pos, m):
		return
	if far > reach or not m["gorur"]:
		# Görmüyorsa sütunun çevresinden dolaşır, üstüne yürümez.
		var side: float = m.get_or_add("yorunge", 1.0 if s.rng.randf() < 0.5 else -1.0)
		s.walk(i, delta, player_pos if far > reach else player_pos - to.rotated(Vector3.UP, 0.9 * side), 1.0)
	elif far < reach * 0.55:
		# Boşluğa geri geri düşmesin.
		var away: Vector3 = s.pos[i] - to.normalized() * 1.2
		s.walk(i, delta, away if s.ground.is_walkable(away) else s.pos[i], 0.8)
	elif m.has("kay") and m["kay"] > 0.0:
		m["kay"] -= delta
		s.walk(i, delta, player_pos - to.rotated(Vector3.UP, 0.7 * m["yorunge"]), 0.9)
	else:
		s.walk(i, delta, s.pos[i], 1.0)
	if far <= reach * 1.1 and s.timer[i] <= 0.0 and m["gorur"]:
		s.timer[i] = float(data["atis_bekleme"]) * s.rng.randf_range(0.85, 1.15)
		m["atis"] = int(m.get("atis", s.rng.randi_range(0, 1))) + 1
		# Her ikinci atış, koşulan yere: düz koşan vurulur, yön değiştiren kurtulur.
		var lead: Vector3 = s.hero_way * far / float(data["mermi_hizi"]) * 0.8 if m["atis"] % 2 == 0 else Vector3.ZERO
		shoot(s, i, (to + lead).normalized())
		m["kay"] = float(rule["kayma_sn"])
		m["yorunge"] = -float(m.get("yorunge", 1.0))
		_volley(s, i)

## İlk atan işareti verir: hazır olan öteki Gözcüler peş peşe ateşler.
static func _volley(s: RefCounted, i: int) -> void:
	if s.pack[i] < 0:
		return
	var p := Mind.pack_of(s, s.pack[i])
	if p.get("yaylim", 0.0) > 0.0:
		return
	var turn := 0
	for j: int in s.count():
		if j != i and s.pack[j] == s.pack[i] and s.kind[j] == s.kind[i] and s.timer[j] < 1.4:
			turn += 1
			s.timer[j] = 0.5 + 0.16 * turn
	if turn > 0:
		p["yaylim"] = 1.5
		s.did.emit("yaylim", s.pos[i], {"id": s.kind[i]})

## Canı azalınca bir kez sütun arkasına çekilir ve toparlanır; siperi yıkmak ya da dolanmak gerekir.
static func _cover(s: RefCounted, i: int, delta: float, hero: Vector3, m: Dictionary) -> bool:
	if not m.has("siper"):
		if s.pack[i] < 0 or m.has("siperde") or s.hp[i] > m["tam"] * float(Mind.rules()["siper_can"]):
			return false
		m["siperde"] = true
		for n in 12:
			var spot: Vector3 = s.pos[i] + Vector3.RIGHT.rotated(Vector3.UP, TAU * n / 12.0) * (3.0 if n % 2 else 5.0)
			if s.ground.is_walkable(spot) and not sees(s, spot, hero):
				m["siper"] = spot
				m["siper_sn"] = float(Mind.rules()["siper_sn"])
				break
		return m.has("siper")
	m["siper_sn"] -= delta
	s.walk(i, delta, m["siper"], 1.3)
	if not m["gorur"]:
		s.hp[i] = minf(s.hp[i] + m["tam"] * 0.08 * delta, m["tam"])
	if m["siper_sn"] <= 0.0:
		m.erase("siper")
	return true

static func shoot(s: RefCounted, i: int, direction: Vector3, how := {}, extra := {}) -> void:
	s.shots.append({"pos": s.pos[i] + Vector3(0, 0.8, 0), "dir": direction, "nasil": s.Late.bite(s, i, s.defs[s.kind[i]].get("mermi", {}) if how.is_empty() else how),
		"speed": float(s.defs[s.kind[i]].get("mermi_hizi", 6.0)), "damage": s.damage_of(i), "left": SHOT_LIFE, "cizim": s.defs[s.kind[i]].get("mermi_cizim", "")}.merged(extra, true))

## `from`dan `to`ya giden düz yol odanın kalıcı deliğinden geçiyor mu?
static func over_pit(s: RefCounted, from: Vector3, to: Vector3) -> bool:
	if not s.ground.has_method("is_pit"): # Yalın sınama zemini.
		return false
	var steps := maxi(ceili(from.distance_to(to) / 0.15), 1)
	for n in range(1, steps + 1):
		if s.ground.is_pit(from.lerp(to, float(n) / steps)):
			return true
	return false

## Kahramanla arasında kalıcı delik varken hücuma kalkmaz, çevresinden dolaşır. Delik kahramanın arkasındaysa: yerinde duranın önünde kıyıda frenler,
## çekilen kahraman onu düşürür.
## Hazırlanır (yön kilitlenir, turuncu çizgi), sonra düz hücum eder. Yönünü değiştiremez:
## sütuna, tuzağa ve boşluğa çekilebilir. Toslayınca sersemler.
static func _charger(s: RefCounted, i: int, delta: float, player_pos: Vector3, data: Dictionary) -> void:
	match s.phase[i]:
		YURU:
			s.walk(i, delta, player_pos, 1.0)
			if s.timer[i] <= 0.0 and (s.pos[i] as Vector3).distance_to(player_pos) <= float(data["hucum_menzil"]) and not over_pit(s, s.pos[i], player_pos):
				var to := player_pos - s.pos[i] as Vector3
				to.y = 0.0
				s.aim[i] = to.normalized()
				s.mind[i]["hedef"] = player_pos
				s.phase[i] = HAZIRLIK
				s.timer[i] = float(data["hazirlik"])
				s.did.emit("hazirlan", s.pos[i], {"id": s.kind[i]})
		HAZIRLIK:
			if s.timer[i] <= 0.0:
				s.phase[i] = HUCUM
				s.timer[i] = float(data["hucum_sure"])
				s.did.emit("hucum", s.pos[i], {"id": s.kind[i]})
		HUCUM:
			var next: Vector3 = s.pos[i] + s.aim[i] * float(data["hucum_hizi"]) * delta * (s.land.drag(s.pos[i]) if s.land else 1.0)
			next = s.Moves.sweep(s.ground, s.pos[i], next)
			var wall: bool = s.ground.is_blocked(next)
			if wall:
				s.rammed.emit(s.pos[i], s.aim[i])
				if Harm.afflict(s, i, "sersem", 1.0, float(data.get("carpma_sersem", 2.0))):
					s.did.emit("carp", s.pos[i], {"id": s.kind[i]})
			var edge: bool = player_pos.distance_to(s.mind[i].get("hedef", Vector3.INF)) <= s.TOUCH and over_pit(s, s.pos[i], next)
			if s.timer[i] <= 0.0 or wall or edge:
				s.phase[i] = YURU
				s.timer[i] = float(data["hucum_bekleme"])
			else:
				s.pos[i] = next
				_shove(s, i, delta)

## Yolundaki kendi arkadaşlarını savurur ve kısa süre sersemletir; kalıcı deliğe atmaz.
static func _shove(s: RefCounted, i: int, _delta: float) -> void:
	for j: int in s.count():
		if j == i or s.mind[j].has("gizli") or s.pos[j].distance_to(s.pos[i]) > 0.95 or s.defs[s.kind[j]].has("evre_esikleri"):
			continue
		var out: Vector3 = s.pos[j] - s.pos[i]
		var to: Vector3 = s.pos[j] + Vector3(out.x, 0, out.z).normalized() * 0.5
		if not s.ground.is_blocked(to) and not over_pit(s, s.pos[j], to):
			s.pos[j] = to
		Harm.afflict(s, j, "sersem", 1.0, 0.6)

## Ölünce halka biçiminde ateş saçar.
static func burst(s: RefCounted, i: int) -> void:
	for n in 8:
		shoot(s, i, Vector3.FORWARD.rotated(Vector3.UP, TAU * n / 8.0), {"tur": "ates", "etki": {"yanik": [2.0, 2.0]}})

## Mermileri ilerletir; oyuncuya değenlerin en yüksek hasarını döndürür.
static func move_shots(s: RefCounted, delta: float, player_pos: Vector3, hit := 0.0) -> float:
	var n: int = s.shots.size() - 1
	while n >= 0:
		var shot: Dictionary = s.shots[n]
		shot["pos"] += shot["dir"] * shot["speed"] * delta
		shot["left"] -= delta
		var gap := Vector2(shot["pos"].x - player_pos.x, shot["pos"].z - player_pos.z).length()
		if gap <= SHOT_RADIUS:
			hit = Harm.heavier(s, hit, shot["damage"], shot.get("nasil", {}))
		if gap <= SHOT_RADIUS or shot["left"] <= 0.0 or s.ground.is_blocked(shot["pos"]):
			s.shots.remove_at(n)
		n -= 1
	return hit
