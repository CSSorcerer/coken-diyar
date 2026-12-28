extends RefCounted
## Geri sarar: `sn` önce durduğu yere geri yürür ve o andaki canına döner (en çok `can` kadar). Dövüşte bir kez (`kez`): bir dakikayı ancak bir kez çalabilir.

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	var move: Dictionary = now["veri"]
	var past: Array = s.Moves.Last.book(s)["gecmis"]
	var steps := mini(int(float(move["sn"]) / s.Moves.Last.TRACE), past.size())
	now["iz"] = past.slice(past.size() - steps)
	now["iz"].reverse()
	now["basta"] = s.hp[i]
	now["sonda"] = s.hp[i] if steps == 0 else clampf(float(now["iz"][-1][0]), s.hp[i], s.hp[i] + float(s.mind[i]["tam"]) * float(move["can"]))
	now["left"] = 0.0
	past.clear()

static func strike(_s: RefCounted, _i: int, _now: Dictionary, _hero: Vector3) -> void:
	pass

static func run(s: RefCounted, i: int, now: Dictionary, delta: float, _hero: Vector3) -> bool:
	now["sar"] = float(now.get("sar", 0.0)) + delta / float(now["veri"]["klip_sn"])
	var t := minf(now["sar"], 1.0)
	s.hp[i] = maxf(s.hp[i], lerpf(now["basta"], now["sonda"], t))
	if not now["iz"].is_empty():
		var to: Vector3 = now["iz"][int(t * (now["iz"].size() - 1))][1]
		if s.ground.is_walkable(to):
			s.pos[i] = to
	return t < 1.0
