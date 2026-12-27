extends RefCounted
## Öğrenilen yetenekler, yuvalar, bekleme ve kullanım (GDD 04).

signal cast(behavior: String)
signal landed(at: Vector3, radius: float, behavior: String) ## Yetenek yere vurdu: çevre kırılır.
signal burned(at: Vector3) ## Fren İzi yeni bir yeri yaktı.

var skills := {} ## SKL kimliği -> veri (yalnız `agac` alanı olanlar).
var ranks := {}
var slots := ["", ""]
var cooldowns := {}
var hero: RefCounted
var vitals: RefCounted
var stats: RefCounted
var swarm: RefCounted
var room: Node ## tile_at / crack veren zemin (yoksa çatlatmaz).
var trail: Array[Dictionary] = [] ## Fren İzi noktaları.
var aim := Vector3.INF ## Farenin gösterdiği yer.
var _trail_left := 0.0
var _trail_hit := 0.0
var _trail_rank := 0

func rank(id: String) -> int:
	return int(ranks.get(id, 0))

## Öğrenilemiyorsa nedeni ("seviye", "kosul", "puan", "dolu"), yoksa "".
func blocked(id: String) -> String:
	var s: Dictionary = skills[id]
	if rank(id) >= int(s["en_cok"]):
		return "dolu"
	if hero.level < int(s["gerekli_seviye"]):
		return "seviye"
	if s.has("on_kosul") and rank(s["on_kosul"]) == 0:
		return "kosul"
	return "" if hero.skill_points > 0 else "puan"

func learn(id: String) -> bool:
	if blocked(id) != "":
		return false
	hero.skill_points -= 1
	ranks[id] = rank(id) + 1
	var s: Dictionary = skills[id]
	if s["tur"] == "pasif":
		stats.add(s["stat"], s["artis"])
		hero.refresh()
	elif not slots.has(id) and slots.has(""):
		slots[slots.find("")] = id
	return true

## Bütün yetenek ve nitelik puanlarını geri verir; kahraman başına bir kez.
func reset() -> bool:
	if hero.reset_used:
		return false
	hero.reset_used = true
	for id: String in ranks:
		if skills[id]["tur"] == "pasif":
			stats.add(skills[id]["stat"], -float(skills[id]["artis"]) * rank(id))
		hero.skill_points += rank(id)
	ranks.clear()
	slots = ["", ""]
	trail.clear()
	_trail_left = 0.0
	hero.reset_attributes()
	return true

func assign(id: String, slot: int) -> void:
	if rank(id) == 0 or skills[id]["tur"] != "aktif":
		return
	var other := slots.find(id)
	if other >= 0:
		slots[other] = slots[slot]
	slots[slot] = id

func damage_of(id: String) -> float:
	var s: Dictionary = skills[id]
	var base := float(s["hasar"]) + float(s["hasar_seviye"]) * (rank(id) - 1)
	var value: float = stats.value("hasar", base) * (1.0 + stats.total("yetenek_hasar"))
	if s["davranis"] == "koli":
		value *= 1.0 + stats.total("koli_hasar")
	return value

## Yuvadaki yeteneği kullanır. Mana ya da bekleme yetmezse false.
func use(slot: int, from: Vector3, facing: Vector3) -> bool:
	var id: String = slots[slot]
	if id == "" or float(cooldowns.get(id, 0.0)) > 0.0:
		return false
	var s: Dictionary = skills[id]
	if not vitals.spend(float(s["mana"])):
		return false
	cooldowns[id] = float(s["bekleme"]) * maxf(1.0 + stats.total("yetenek_bekleme"), 0.4)
	match s["davranis"]:
		"patlama":
			swarm.damage_area(from, stats.value("alan", s["yaricap"]), damage_of(id))
			landed.emit(from, stats.value("alan", s["yaricap"]), "patlama")
		"koli":
			_throw(id, s, from, facing)
		"iz":
			_trail_left = float(s["sure"])
			_trail_rank = rank(id)
	cast.emit(s["davranis"])
	return true

## En yakın canavarlara koli; vurduğu yerdeki karolar uyarı verir.
func _throw(id: String, s: Dictionary, from: Vector3, facing: Vector3) -> void:
	var count := int(s["adet"]) + int(stats.total("koli_adet"))
	var targets: Array[Vector3] = swarm.nearest(from, stats.value("alan", 10.0), count)
	var reach: float = stats.value("alan", 10.0)
	if aim != Vector3.INF:
		var way := Vector3(aim.x - from.x, 0, aim.z - from.z).limit_length(reach)
		targets = swarm.nearest(from + way, 2.5, count)
		if targets.is_empty():
			targets = [from + way]
	for n in count:
		var at := from + facing.rotated(Vector3.UP, 0.5 * (n - (count - 1) * 0.5)) * 5.0
		if not targets.is_empty():
			at = targets[n % targets.size()]
		swarm.damage_area(at, s["yaricap"], damage_of(id))
		landed.emit(at, float(s["yaricap"]), "koli")
		if room:
			room.crack(at, s["yaricap"])

func tick(delta: float, at: Vector3) -> void:
	for id: String in cooldowns:
		cooldowns[id] = maxf(cooldowns[id] - delta, 0.0)
	var s: Dictionary = skills.get("SKL_002", {})
	if _trail_left > 0.0:
		_trail_left -= delta
		if trail.is_empty() or (trail[-1]["pos"] as Vector3).distance_to(at) > 0.7:
			trail.append({"pos": at, "left": float(s["iz_omru"])})
			burned.emit(at)
	var i := trail.size() - 1
	while i >= 0:
		trail[i]["left"] -= delta
		if trail[i]["left"] <= 0.0:
			trail.remove_at(i)
		i -= 1
	_trail_hit -= delta
	if _trail_hit <= 0.0 and not trail.is_empty():
		_trail_hit = 0.5
		# Üst üste noktalar aynı canavarı iki kez yakmasın.
		var damage: float = stats.value("hasar", float(s["hasar"]) + float(s["hasar_seviye"]) * (_trail_rank - 1)) * 0.5
		var points: Array[Vector3] = []
		for p in trail:
			points.append(p["pos"])
		swarm.damage_points(points, 0.9, damage)
