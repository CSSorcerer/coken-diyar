extends RefCounted
## Görev durumu (GDD 06, 17): yok -> aktif -> hazir -> bitti.
## `tur`: oldur | topla (yerden alınır) | etkiles (yanında durup kullanılır) | tasi (`sure` içinde götürülür) | bitir (bölge temizlenir).
## `tur` yazmayan eski görev: hedef "bul" ise topla, değilse oldur.

signal spoiled(id: String) ## Taşınan şey zamanında varmadı; görev yeniden alınabilir.

var defs := {} ## QST kimliği -> veri.
var place := "" ## Kahramanın bulunduğu bölge; `bolge` yazan görevler yalnız orada sayar.
var beaten: Array = [] ## Yenilmiş bosslar (journey.bosses): boss görevi sonradan alınırsa hazır başlar.
var state := {} ## QST kimliği -> {"durum": String, "sayi": int, "yer": [bölge], "kalan": sn}

func status(id: String) -> String:
	return state.get(id, {}).get("durum", "yok")

func progress(id: String) -> int:
	return int(state.get(id, {}).get("sayi", 0))

func kind(id: String) -> String:
	return defs[id].get("tur", "topla" if defs[id]["hedef"] == "bul" else "oldur")

## Görevin bölgeleri; her yerdeyse boş.
func maps_of(id: String) -> Array:
	var def: Dictionary = defs[id]
	if def.has("haritalar"):
		return def["haritalar"]
	var one: String = def.get("harita", def.get("bolge", ""))
	return [one] if one != "" else []

## Bilinmeyen görev atlanır.
func restore(saved: Dictionary) -> void:
	for id: String in saved:
		if defs.has(id):
			state[id] = {"durum": saved[id]["durum"], "sayi": int(saved[id]["sayi"])}
			for extra: String in ["yer", "kalan"]:
				if saved[id].has(extra):
					state[id][extra] = saved[id][extra]

## Kişinin teslim edilecek, yoksa alınacak görevi; yoksa "".
func offer_of(npc: String) -> String:
	for id: String in state:
		if status(id) == "hazir" and receiver(id) == npc:
			return id
	for id: String in defs:
		if status(id) == "yok" and defs[id]["veren"] == npc:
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
	if status(id) != "yok":
		return
	state[id] = {"durum": "aktif", "sayi": 0}
	if kind(id) == "tasi":
		state[id]["kalan"] = float(defs[id]["sure"])
	if beaten.has(defs[id]["hedef"]):
		_count(id)

func _active(wanted: String) -> Array:
	return state.keys().filter(func(id: String) -> bool: return status(id) == "aktif" and kind(id) == wanted)

func on_kill(enemy: String, champion: bool) -> void:
	for id: String in _active("oldur"):
		var goal: String = defs[id]["hedef"]
		if not maps_of(id).is_empty() and not maps_of(id).has(place):
			continue
		if goal == "" or goal == enemy or (goal == "sampiyon" and champion):
			_count(id)

## Perdenin boss'u yenildi.
func on_boss(boss: String) -> void:
	for id: String in _active("oldur"):
		if defs[id]["hedef"] == boss:
			_count(id)

func _count(id: String) -> void:
	state[id]["sayi"] = progress(id) + 1
	if progress(id) >= int(defs[id]["sayi"]):
		state[id]["durum"] = "hazir"

## Yerdeki şey alındı (keepsakes.gd).
func on_pick(id: String) -> void:
	_found(id, "topla")

## Yanındaki şey kullanıldı.
func on_use(id: String) -> void:
	_found(id, "etkiles")

func on_found(id: String) -> void:
	_found(id, kind(id))

func _found(id: String, how: String) -> void:
	if status(id) != "aktif" or kind(id) != how or how == "oldur":
		return
	if defs[id].has("haritalar"):
		state[id]["yer"] = state[id].get("yer", []) + [place]
	_count(id)

## Taşınan şey yerine vardı: `who` kişi ya da bölge kimliği.
func on_reach(who: String) -> void:
	for id: String in _active("tasi"):
		if defs[id]["hedef"] == who or receiver(id) == who:
			_count(id)

## Bölgede canlı canavar kalmadı.
func on_clear(map: String) -> void:
	for id: String in _active("bitir"):
		if maps_of(id).has(map):
			_count(id)

## Taşıma süresi işler; dolunca görev baştan alınır.
func tick(delta: float) -> void:
	for id: String in _active("tasi"):
		state[id]["kalan"] = float(state[id]["kalan"]) - delta
		if state[id]["kalan"] <= 0.0:
			state.erase(id)
			spoiled.emit(id)

## Bu bölgede aranacaklar: görev -> kalan sayı.
func wanted(map: String) -> Dictionary:
	var out := {}
	for id: String in _active("topla") + _active("etkiles"):
		if not maps_of(id).has(map):
			continue
		if defs[id].has("haritalar"): # Her bölgede bir tane.
			if not (state[id].get("yer", []) as Array).has(map):
				out[id] = 1
		else:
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
