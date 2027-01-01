extends RefCounted
## Öğrenilen yetenekler, yuvalar, bekleme ve kullanım (GDD 04).

signal cast(behavior: String)
signal landed(at: Vector3, radius: float, behavior: String) ## Yetenek yere vurdu: çevre kırılır.
signal burned(at: Vector3) ## Fren İzi yeni bir yeri yaktı.
signal grew ## Edilgen öğrenildi ya da hepsi sıfırlandı: blok gibi üst sınırlı nitelikler yeniden hesaplanır (combat/war.gd).
signal acted(what: String, at: Vector3, data: Dictionary) ## Motorun olayları: görüntü ve ses bunları dinler (view_cast.gd).

const Engine_ := preload("res://game/scripts/skills/engine.gd")
const SLOTS := 4
const MIN_WAIT := 0.4 ## Eşya beklemeyi bunun altına indiremez.
const OWN := ["patlama", "koli", "iz"] ## Bu dosyada yürüyen ilk üç yetenek; ötekiler engine.gd'de.

var skills := {} ## SKL kimliği -> veri (yalnız `agac` alanı olanlar).
var ranks := {}
var slots := ["", "", "", ""]
var cooldowns := {}
var hero: RefCounted
var vitals: RefCounted
var stats: RefCounted
var gear_rules := {} ## denge.json: savas (eşyanın yeteneğe etkisi).
var swarm: RefCounted
var room: Object ## tile_at / crack veren zemin (yoksa çatlatmaz).
var trail: Array[Dictionary] = [] ## Fren İzi noktaları.
var player: Node3D ## Işınlanma ve atılma için; testte boş olabilir.
var engine := Engine_.new()
var auras := {} ## Öğrenilmiş haleler: SKL kimliği -> sıradaki vuruşa kalan süre.
var aim := Vector3.INF ## Farenin gösterdiği yer.
var casting := "" ## Son kullanılan yetenek (ses ve görüntü adını buradan alır).
var _trail_left := 0.0
var _trail_hit := 0.0
var _listening := false

func _init() -> void:
	engine.book = self

func rank(id: String) -> int:
	return int(ranks.get(id, 0))

## Öğrenilemiyorsa nedeni ("seviye", "kosul", "puan", "dolu"), yoksa "".
func blocked(id: String) -> String:
	var s: Dictionary = skills[id]
	if rank(id) >= int(s["en_cok"]):
		return "dolu"
	if hero.level < int(s["gerekli_seviye"]):
		return "seviye"
	if missing(id) != "":
		return "kosul"
	return "" if hero.skill_points > 0 else "puan"

## Eksik ön koşulun kimliği; yoksa "". `on_kosul` tek kimlik ya da liste olabilir.
func missing(id: String) -> String:
	var needs: Variant = skills[id].get("on_kosul", [])
	for need: String in ([needs] if needs is String else needs):
		if rank(need) == 0:
			return need
	return ""

func learn(id: String) -> bool:
	if blocked(id) != "":
		return false
	hero.skill_points -= 1
	raise(id, 1)
	if skills[id]["tur"] == "pasif":
		hero.refresh()
		grew.emit()
	elif not slots.has(id) and slots.has(""):
		slots[slots.find("")] = id
	return true

## Seviyeyi değiştirir ve pasifin etkisini yazar (öğrenme, kayıt, sıfırlama).
func raise(id: String, by: int) -> void:
	ranks[id] = rank(id) + by
	var s: Dictionary = skills[id]
	if s["tur"] == "pasif" and s.has("stat"):
		stats.add(s["stat"], float(s["artis"]) * by)
	if s["tur"] == "pasif" and s.get("davranis", "") == "aura" and rank(id) > 0: # Kullanılan haleler (Standing Order, Moth Prayer) süresini kinds/aura.gd sayar.
		auras[id] = 0.5

## Puan sıfırlamanın bedeli: her denemede ilki ücretsiz, sonrakiler seviye x denemenin payı (denge.json: fiyat.sifirlama).
func reset_price() -> int:
	if not hero.reset_used:
		return 0
	return int(hero.rules["fiyat"]["sifirlama"][hero.difficulty]) * int(hero.level)

## Geri alınacak bir şey var mı: boşuna altın gitmesin.
func spent_any() -> bool:
	return not ranks.values().filter(func(r: int) -> bool: return r > 0).is_empty() or not hero.spent.values().filter(func(v: int) -> bool: return v > 0).is_empty()

## Bütün yetenek ve nitelik puanlarını geri verir. Bedeli `purse`tan (inventory.gd) ödenir; altın yetmezse hiçbir şey değişmez.
func reset(purse: RefCounted = null) -> bool:
	var price := reset_price()
	if not spent_any() or price > (int(purse.gold) if purse else 0):
		return false
	if price > 0:
		purse.gold -= price
		purse.changed.emit()
	hero.reset_used = true
	for id: String in ranks.keys():
		hero.skill_points += rank(id)
		raise(id, -rank(id))
	ranks.clear()
	auras.clear()
	slots = ["", "", "", ""]
	clear()
	_trail_left = 0.0
	hero.reset_attributes()
	grew.emit()
	return true

func assign(id: String, slot: int) -> void:
	if rank(id) == 0 or skills[id]["tur"] != "aktif":
		return
	var other := slots.find(id)
	if other >= 0:
		slots[other] = slots[slot]
	slots[slot] = id

## Yetenek hasarının tabandan kaç kat olduğu: eşya ve nitelik, sonra sinerji.
func vigor(id: String) -> float:
	var s: Dictionary = skills[id]
	var out: float = stats.value("hasar", 1.0) * (1.0 + stats.total("yetenek_hasar"))
	# Eşyanın öğesi, aynı türden yeteneği besler (düz sayı değil, oran: çok vuran yetenek kazançlı çıkmasın).
	out *= 1.0 + minf(stats.total(s.get("hasar_turu", "fiziksel") + "_hasar") * float(gear_rules.get("yetenek_oge", 0.0)), float(gear_rules.get("yetenek_oge_en_cok", 0.0)))
	if s.get("etiket", "") == "koli":
		out *= 1.0 + stats.total("koli_hasar")
	out *= Engine_.Kinds.boost(stats, s) * (1.0 + stats.total("yetenek_gucu"))
	for other: String in s.get("sinerji", {}):
		out *= 1.0 + float(s["sinerji"][other]) * rank(other)
	return out

func damage_of(id: String) -> float:
	return Engine_.num(skills[id], "hasar", maxi(rank(id), 1)) * vigor(id)

## Yarıçap ya da menzil: seviye ve "alan" artışıyla.
func reach(id: String, key := "yaricap") -> float:
	var loud: float = stats.total("nara") if key == "yaricap" and skills[id].get("davranis", "") in ["nova", "aura", "patlama"] else 0.0
	return stats.value("alan", Engine_.num(skills[id], key, maxi(rank(id), 1), 1.0)) * (1.0 + loud)

func mana_of(id: String) -> float:
	return Engine_.num(skills[id], "mana", maxi(rank(id), 1))

func wait_of(id: String) -> float:
	return Engine_.num(skills[id], "bekleme", maxi(rank(id), 1)) * maxf(1.0 + stats.total("yetenek_bekleme"), MIN_WAIT)

## Yuvadaki yeteneği kullanır. Mana ya da bekleme yetmezse false.
func use(slot: int, from: Vector3, facing: Vector3) -> bool:
	var id: String = slots[slot]
	if id == "" or float(cooldowns.get(id, 0.0)) > 0.0:
		return false
	var s: Dictionary = skills[id]
	if player and (player.carried or Engine_.Harm.Status.stopped(player.fx)):
		return false
	if not vitals.spend(mana_of(id)):
		return false
	cooldowns[id] = wait_of(id)
	casting = id
	match s["davranis"]:
		"patlama":
			engine.strike(id, from, reach(id), damage_of(id))
			landed.emit(from, reach(id), "patlama")
		"koli":
			_throw(id, s, from, facing)
		"iz":
			_trail_left = float(s["sure"])
		_:
			engine.cast(id, from, facing)
	cast.emit(s["davranis"])
	return true

## En yakın canavarlara koli; vurduğu yerdeki karolar uyarı verir.
func _throw(id: String, s: Dictionary, from: Vector3, facing: Vector3) -> void:
	var count := int(s["adet"]) + int(stats.total("koli_adet"))
	var targets: Array[Vector3] = swarm.nearest(from, stats.value("alan", 10.0), count)
	var far: float = stats.value("alan", 10.0)
	if aim != Vector3.INF:
		var way := Vector3(aim.x - from.x, 0, aim.z - from.z).limit_length(far)
		targets = swarm.nearest(from + way, 2.5, count)
		if targets.is_empty():
			targets = [from + way]
	for n in count:
		var at := from + facing.rotated(Vector3.UP, 0.5 * (n - (count - 1) * 0.5)) * 5.0
		if not targets.is_empty():
			at = targets[n % targets.size()]
		engine.strike(id, at, reach(id), damage_of(id))
		landed.emit(at, reach(id), "koli")
		if room:
			room.crack(at, reach(id))

## Bölge değişince izler ve kurulanlar gider.
func clear() -> void:
	trail.clear()
	_trail_left = 0.0
	engine.clear()
	if player:
		player.fx.clear()

## Ölen canavar: "Teslim Alındı" mana verir, kapıda ödemeli paket altın bırakır.
func _collected(at: Vector3, data: Dictionary, _fell: bool) -> void:
	vitals.mana = minf(vitals.mana + stats.total("alindi"), vitals.max_mana)
	if "isaret" in data.get("etkiler", []) and rank("SKL_040") > 0:
		var pay: float = Engine_.num(skills["SKL_040"], "odeme", rank("SKL_040"))
		vitals.mana = minf(vitals.mana + Engine_.num(skills["SKL_040"], "geri_mana", rank("SKL_040")), vitals.max_mana)
		acted.emit("tahsil", at, {"id": "SKL_040", "altin": roundi(pay * preload("res://game/scripts/core/difficulty.gd").coin)})

func tick(delta: float, at: Vector3) -> void:
	if not _listening and swarm:
		_listening = true
		swarm.removed.connect(_collected)
	engine.tick(delta, at)
	vitals.dodge = Engine_.Kinds.unseen(engine, at)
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
		var damage: float = damage_of("SKL_002") * 0.5
		var points: Array[Vector3] = []
		for p in trail:
			points.append(p["pos"])
		for k in range(swarm.count() - 1, -1, -1):
			if swarm.falling[k] <= 0.0 and points.any(func(p: Vector3) -> bool: return Vector2(swarm.pos[k].x - p.x, swarm.pos[k].z - p.z).length() <= 0.9 + swarm.girth(k)):
				engine.touch("SKL_002", k, damage, swarm.pos[k])
