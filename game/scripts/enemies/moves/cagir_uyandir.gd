extends RefCounted
## Kanarya'nın şarkısı: `yaricap` içinde uyuyan öbekleri uyandırır ve peşi bırakmaz kılar. `susma_can` 0: sürerken tek darbe susturur.

static func begin(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	s.Moves.warn(s, s.Moves.WAVE, s.pos[i], Vector2.ONE * float(now["veri"]["yaricap"]) * 2.0, 0.0, now["left"], now, Color(1.0, 0.8, 0.3) * 0.5)

static func strike(s: RefCounted, i: int, now: Dictionary, _hero: Vector3) -> void:
	var woken: Array[int] = s.Act3.Far.sleepers(s, s.pos[i], float(now["veri"]["yaricap"]))
	for id in woken:
		s.Mind.wake(s, id, false)
		s.Mind.pack_of(s, id)["ofke"] = float(s.Mind.rules()["ofke_sn"])
	s.did.emit("uyandir", s.pos[i], {"id": s.kind[i], "yari": now["veri"]["yaricap"], "obek": woken.size()})

static func run(_s: RefCounted, _i: int, _now: Dictionary, _delta: float, _hero: Vector3) -> bool:
	return false
