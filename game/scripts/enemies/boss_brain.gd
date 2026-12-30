extends RefCounted
## Mezar Bekçisi (BOS_001), 3 evre: kürek darbesi -> Tümsek çağırma ve ateş halkası -> daralan arena.

const Brain := preload("res://game/scripts/enemies/brain.gd")

static func stage_of(ratio: float, limits: Array) -> int:
	var stage := 1
	for limit: float in limits:
		if ratio <= limit:
			stage += 1
	return stage

static func act(s: RefCounted, i: int, delta: float, player_pos: Vector3, data: Dictionary) -> void:
	var stage := stage_of(s.hp[i] / float(s.mind[i]["tam"]), data["evre_esikleri"])
	if stage > s.phase[i]:
		s.phase[i] = stage
		if stage > 1:
			s.boss_stage.emit(stage)
	# Kürek inerken yerinde durur.
	if s.slams.is_empty():
		s.walk(i, delta, player_pos, 1.0 + 0.2 * (stage - 1))
	if s.timer[i] > 0.0:
		return
	s.timer[i] = float(data["darbe_bekleme"][stage - 1])
	s.boss_moves += 1
	if stage >= 2 and s.boss_moves % 3 == 0:
		_summon(s, i, data)
		Brain.burst(s, i)
		return
	_slam(s, i, player_pos, data)
	if stage >= 3:
		# Kaçış yönünü kapatan iki darbe daha.
		for turn: float in [1.0, -1.0]:
			var side := (player_pos - s.pos[i] as Vector3).normalized().rotated(Vector3.UP, turn) * 3.6
			_slam(s, i, player_pos + side, data)

static func _slam(s: RefCounted, i: int, at: Vector3, data: Dictionary) -> void:
	s.slams.append({"pos": Vector3(at.x, 0, at.z), "radius": float(data["darbe_yaricap"]), "left": float(data["darbe_uyari"]), "damage": s.damage_of(i)})

static func _summon(s: RefCounted, i: int, data: Dictionary) -> void:
	for n in int(data["cagri"]):
		if s.count() > int(data["cagri_sinir"]):
			return
		var at: Vector3 = s.pos[i] + Vector3(2.2, 0, 0).rotated(Vector3.UP, TAU * n / float(data["cagri"]))
		if s.ground.is_walkable(at) and s.spawn("ENM_001", at, 0.0):
			s.Traits.summoned(s, s.count() - 1)

## Süresi dolan darbeler iner. Oyuncuya vuranların en yüksek hasarını döndürür.
static func move_slams(s: RefCounted, delta: float, player_pos: Vector3) -> float:
	var hit := 0.0
	var n: int = s.slams.size() - 1
	while n >= 0:
		var slam: Dictionary = s.slams[n]
		slam["left"] -= delta
		if slam["left"] <= 0.0:
			var gap := Vector2(slam["pos"].x - player_pos.x, slam["pos"].z - player_pos.z).length()
			if gap <= slam["radius"]:
				hit = maxf(hit, slam["damage"])
			s.slams.remove_at(n)
			s.slammed.emit(slam["pos"], slam["radius"])
		n -= 1
	return hit
