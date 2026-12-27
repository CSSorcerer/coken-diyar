extends RefCounted
## Görev durumu (GDD 06): yok -> aktif -> hazir -> bitti.

var defs := {} ## QST kimliği -> veri.
var place := "" ## Kahramanın bulunduğu bölge; `bolge` yazan görevler yalnız orada sayar.
var state := {} ## QST kimliği -> {"durum": String, "sayi": int}

func status(id: String) -> String:
	return state.get(id, {}).get("durum", "yok")

func progress(id: String) -> int:
	return int(state.get(id, {}).get("sayi", 0))

## Bilinmeyen görev atlanır.
func restore(saved: Dictionary) -> void:
	for id: String in saved:
		if defs.has(id):
			state[id] = {"durum": saved[id]["durum"], "sayi": int(saved[id]["sayi"])}

## Kişinin alınacak ya da teslim edilecek görevi; yoksa "".
func offer_of(npc: String) -> String:
	for id: String in defs:
		if status(id) == "yok" and defs[id]["veren"] == npc:
			return id
		if status(id) == "hazir" and receiver(id) == npc:
			return id
	return ""

## Teslim alan; çoğunlukla görevi veren.
func receiver(id: String) -> String:
	return defs[id].get("teslim", defs[id]["veren"])

func mark_of(npc: String) -> String:
	var id := offer_of(npc)
	if id == "":
		return ""
	return "?" if status(id) == "hazir" else "!"

func accept(id: String) -> void:
	if status(id) == "yok":
		state[id] = {"durum": "aktif", "sayi": 0}

func on_kill(enemy: String, champion: bool) -> void:
	for id: String in state:
		if status(id) != "aktif":
			continue
		var goal: String = defs[id]["hedef"]
		if defs[id].has("bolge") and defs[id]["bolge"] != place:
			continue
		if goal == "" or goal == enemy or (goal == "sampiyon" and champion):
			_count(id)

func _count(id: String) -> void:
	state[id]["sayi"] = progress(id) + 1
	if progress(id) >= int(defs[id]["sayi"]):
		state[id]["durum"] = "hazir"

## Sahada aranan şey bulundu (keepsakes.gd).
func on_found(id: String) -> void:
	if status(id) == "aktif" and defs[id]["hedef"] == "bul":
		_count(id)

## Bu bölgede aranacaklar: görev -> kalan sayı.
func wanted(map: String) -> Dictionary:
	var out := {}
	for id: String in state:
		if defs[id]["hedef"] == "bul" and status(id) == "aktif" and defs[id]["bolge"] == map:
			out[id] = int(defs[id]["sayi"]) - progress(id)
	return out

## Ödülü verir. Eşya ödülü çantaya sığmazsa hiçbir şey değişmez.
func turn_in(id: String, hero: RefCounted, inventory: RefCounted, loot: RefCounted) -> bool:
	if status(id) != "hazir":
		return false
	var reward: Dictionary = defs[id]["odul"]
	var gift := {}
	if reward.has("esya"):
		gift = loot.make_item(reward["esya"], hero.level + 2)
	elif reward.has("esya_kimlik"):
		gift = {"item": reward["esya_kimlik"], "nadirlik": "benzersiz", "ekler": [], "tanimli": true, "seviye": hero.level}
	elif reward.has("tas"):
		gift = loot.make_gem("tas", 11 * (int(reward["tas"]) - 1) + 1)
	if not gift.is_empty() and not inventory.add(gift):
		return false
	inventory.gold += int(reward.get("altin", 0))
	hero.skill_points += int(reward.get("yetenek_puani", 0))
	hero.points += int(reward.get("nitelik_puani", 0))
	state[id]["durum"] = "bitti"
	inventory.changed.emit()
	return true
