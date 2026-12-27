extends RefCounted
## Görev durumu (GDD 06): yok -> aktif -> hazir -> bitti.

var defs := {} ## QST kimliği -> veri.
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
		if defs[id]["veren"] == npc and status(id) in ["yok", "hazir"]:
			return id
	return ""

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
		if goal == "" or goal == enemy or (goal == "sampiyon" and champion):
			state[id]["sayi"] = progress(id) + 1
			if progress(id) >= int(defs[id]["sayi"]):
				state[id]["durum"] = "hazir"

## Ödülü verir. Eşya ödülü çantaya sığmazsa hiçbir şey değişmez.
func turn_in(id: String, hero: RefCounted, inventory: RefCounted, loot: RefCounted) -> bool:
	if status(id) != "hazir":
		return false
	var reward: Dictionary = defs[id]["odul"]
	if reward.has("esya") and not inventory.add(loot.make_item(reward["esya"])):
		return false
	inventory.gold += int(reward.get("altin", 0))
	hero.skill_points += int(reward.get("yetenek_puani", 0))
	hero.points += int(reward.get("nitelik_puani", 0))
	state[id]["durum"] = "bitti"
	inventory.changed.emit()
	return true
