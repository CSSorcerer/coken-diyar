extends RefCounted
## Tecrübe, seviye ve kart seçimi (GDD 04, 14).

const HEAL_CARD := "heal"

var upgrades := {} ## UPG kimliği -> veri.
var arsenal: RefCounted
var health: RefCounted
var base_hp := 100.0
var level := 1
var xp := 0.0
var pending := 0 ## Seçilmeyi bekleyen kart ekranı sayısı.
var taken := {}
var base_req := 5.0
var step_req := 5.0
var rng := RandomNumberGenerator.new()

func required() -> float:
	return base_req + step_req * level

func gain(amount: float) -> void:
	xp += amount
	while xp >= required():
		xp -= required()
		level += 1
		pending += 1

func eligible(id: String) -> bool:
	var u: Dictionary = upgrades[id]
	if u["tip"] == "silah":
		var weapon_id: String = u["silah"]
		# Davranışı henüz yazılmamış silah (`tur` yok) sunulmaz.
		if not arsenal.defs.get(weapon_id, {}).has("tur"):
			return false
		if int(arsenal.levels.get(weapon_id, 0)) >= arsenal.max_level(weapon_id):
			return false
	return int(taken.get(id, 0)) < int(u["en_cok"])

## En çok 3 farklı kart; uygun kart yoksa iyileşme kartı.
func options() -> Array[String]:
	var pool: Array[String] = []
	for id: String in upgrades:
		if eligible(id):
			pool.append(id)
	var out: Array[String] = []
	while out.size() < 3 and not pool.is_empty():
		out.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	if out.is_empty():
		out.append(HEAL_CARD)
	return out

func choose(id: String) -> void:
	pending = maxi(pending - 1, 0)
	if id == HEAL_CARD:
		health.heal(health.max_hp * 0.2)
		return
	var u: Dictionary = upgrades[id]
	taken[id] = int(taken.get(id, 0)) + 1
	if u["tip"] == "silah":
		arsenal.give(u["silah"])
		return
	arsenal.stats.add(u["stat"], u["artis"])
	if u["stat"] == "can":
		var before: float = health.max_hp
		health.max_hp = arsenal.stats.value("can", base_hp)
		health.heal(health.max_hp - before)
