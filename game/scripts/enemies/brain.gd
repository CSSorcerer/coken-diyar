extends RefCounted
## Canavar davranışları (GDD 03). `s`: sürü (swarm.gd), `i`: sıra.

enum { YURU, HAZIRLIK, HUCUM }

const SHOT_LIFE := 3.0
const SHOT_RADIUS := 0.55
const TRAITS := ["hizli", "zirhli", "atesli"] ## Benzersizlerin özellikleri.

static func act(s: RefCounted, i: int, delta: float, player_pos: Vector3) -> void:
	var data: Dictionary = s.defs[s.kind[i]]
	s.timer[i] = maxf(s.timer[i] - delta, 0.0)
	if data.has("evre_esikleri"):
		load("res://game/scripts/enemies/boss_brain.gd").act(s, i, delta, player_pos, data)
	elif data.has("menzil"):
		_shooter(s, i, delta, player_pos, data)
	elif data.has("hucum_hizi"):
		_charger(s, i, delta, player_pos, data)
	else:
		s.walk(i, delta, player_pos, 1.0)

## Mesafe korur, aralıklı mermi atar.
static func _shooter(s: RefCounted, i: int, delta: float, player_pos: Vector3, data: Dictionary) -> void:
	var to := player_pos - s.pos[i] as Vector3
	to.y = 0.0
	var far := to.length()
	var reach: float = data["menzil"]
	if far > reach:
		s.walk(i, delta, player_pos, 1.0)
	elif far < reach * 0.55:
		# Boşluğa geri geri düşmesin.
		var away: Vector3 = s.pos[i] - to.normalized() * 1.2
		s.walk(i, delta, away if s.ground.is_walkable(away) else s.pos[i], 0.8)
	else:
		s.walk(i, delta, s.pos[i], 1.0)
	if far <= reach * 1.1 and s.timer[i] <= 0.0:
		s.timer[i] = float(data["atis_bekleme"]) * s.rng.randf_range(0.85, 1.15)
		shoot(s, i, to.normalized())

static func shoot(s: RefCounted, i: int, direction: Vector3, element := "") -> void:
	s.shots.append({"pos": s.pos[i] + Vector3(0, 0.8, 0), "dir": direction,
		"speed": float(s.defs[s.kind[i]].get("mermi_hizi", 6.0)), "damage": s.damage_of(i), "left": SHOT_LIFE, "oge": s.defs[s.kind[i]].get("oge", "") if element == "" else element})

## Hazırlanır (yön kilitlenir, turuncu çizgi), sonra düz hücum eder.
static func _charger(s: RefCounted, i: int, delta: float, player_pos: Vector3, data: Dictionary) -> void:
	match s.phase[i]:
		YURU:
			s.walk(i, delta, player_pos, 1.0)
			if s.timer[i] <= 0.0 and (s.pos[i] as Vector3).distance_to(player_pos) <= float(data["hucum_menzil"]):
				var to := player_pos - s.pos[i] as Vector3
				to.y = 0.0
				s.aim[i] = to.normalized()
				s.phase[i] = HAZIRLIK
				s.timer[i] = float(data["hazirlik"])
		HAZIRLIK:
			if s.timer[i] <= 0.0:
				s.phase[i] = HUCUM
				s.timer[i] = float(data["hucum_sure"])
		HUCUM:
			var next: Vector3 = s.pos[i] + s.aim[i] * float(data["hucum_hizi"]) * delta
			var wall: bool = s.ground.is_blocked(next)
			if wall:
				s.rammed.emit(s.pos[i], s.aim[i])
			if s.timer[i] <= 0.0 or wall:
				s.phase[i] = YURU
				s.timer[i] = float(data["hucum_bekleme"])
			else:
				s.pos[i] = next

## Ölünce halka biçiminde ateş saçar.
static func burst(s: RefCounted, i: int) -> void:
	for n in 8:
		shoot(s, i, Vector3.FORWARD.rotated(Vector3.UP, TAU * n / 8.0), "ates")

## Mermileri ilerletir; oyuncuya değenlerin en yüksek hasarını döndürür.
static func move_shots(s: RefCounted, delta: float, player_pos: Vector3) -> float:
	var hit := 0.0
	var n: int = s.shots.size() - 1
	while n >= 0:
		var shot: Dictionary = s.shots[n]
		shot["pos"] += shot["dir"] * shot["speed"] * delta
		shot["left"] -= delta
		var gap := Vector2(shot["pos"].x - player_pos.x, shot["pos"].z - player_pos.z).length()
		if gap <= SHOT_RADIUS:
			hit = maxf(hit, shot["damage"] * (1.0 - float(s.resist.get(shot["oge"], 0.0))))
		if gap <= SHOT_RADIUS or shot["left"] <= 0.0 or s.ground.is_blocked(shot["pos"]):
			s.shots.remove_at(n)
		n -= 1
	return hit
