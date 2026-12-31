extends RefCounted
## Evine dönemeyen uyuyan canavar, kare hızı ne olursa olsun aynı sürede olduğu yerde kılığına girer (enemies/act2.gd rests).

const Kit := preload("res://tests/bolum_yetenek.gd")
const FAR := Vector3(900, 0, 0) ## Evi ve kahramanı ulaşamayacağı kadar uzak.

var t: SceneTree ## tests/run.gd

## Kılığa girene kadar geçen süre (sn); 30 sn'de girmezse 30.
func _settles(id: String, rate: int) -> float:
	var db: Node = t._db()
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = db.all("ENM_")
	db.free()
	s.ground = Kit.Yard.new()
	s.rng.seed = 7
	s.spawn(id, Vector3.ZERO, 0.0, 0)
	s.home[0] = FAR
	s.awake[0] = 0
	for n in rate * 30:
		s.tick(1.0 / rate, -FAR, 0.0)
		if s.mind[0].has("gizli") or s.mind[0].has("arkadan"):
			return (n + 1.0) / rate
	return 30.0

func test_dinlenme_suresi_kare_hizina_bagli_degil() -> void:
	for id: String in ["ENM_010", "ENM_012"]: # Şapkacık, Kökayak
		for rate: int in [120, 60, 30, 15, 10]:
			var took := _settles(id, rate)
			t.check(absf(took - 12.5) <= 1.5 / rate, "%s %d karede %.3f sn'de yerleşti, 12,5 olmalı" % [id, rate, took])
