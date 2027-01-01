extends RefCounted
## Görev durumu (GDD 06, 17): yok -> aktif -> hazir -> bitti.
## `tur`: oldur | topla (yerden alınır) | etkiles (yanında durup kullanılır) | tasi (`sure` içinde götürülür) | bitir (bölge temizlenir).
## `tur` yazmayan eski görev: hedef "bul" ise topla, değilse oldur.

signal spoiled(id: String) ## Taşınan şey zamanında varmadı ya da döküldü. `yeniden` yazan görev düşmez: kabı boşalır, ocaktan dolar (soup.gd).

var defs := {} ## QST kimliği -> veri.
var place := "" ## Kahramanın bulunduğu bölge; `bolge` yazan görevler yalnız orada sayar.
var beaten: Array = [] ## Yenilmiş bosslar (journey.bosses): boss görevi sonradan alınırsa hazır başlar.
var tier := 0 ## Kaçıncı deneme (0-2): `en_az_deneme` yazan görev ondan önce verilmez.
var gold_rate := 1.0 ## Ödül altınının çarpanı: canavarın altınıyla aynı (denge.json: zorluk.ganimet).
var depth := 0 ## Dairede bitirilen en derin kat (journey.kat): `en_az_kat` yazan görev ondan önce verilmez.
var state := {} ## QST kimliği -> {"durum": String, "sayi": int, "yer": [bölge], "kalan": sn, "bos": kap boşaldı}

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
			for extra: String in ["yer", "kalan", "bos"]:
				if saved[id].has(extra):
					state[id][extra] = saved[id][extra]

## Hedef canavarın verisi henüz yoksa görevin `yedek` alanı üstüne yazılır; veri gelince kendiliğinden düşer (acts.gd: living gibi).
static func ready(all: Dictionary, has: Callable) -> Dictionary:
	var out := {}
	for id: String in all:
		var def: Dictionary = all[id]
		var goal: String = def.get("dusurur", def["hedef"])
		out[id] = def.merged(def["yedek"], true) if def.has("yedek") and not has.call(goal) else def
	return out

## Kişinin teslim edilecek, yoksa alınacak görevi; yoksa "".
func offer_of(npc: String) -> String:
	for id: String in state:
		if status(id) == "hazir" and receiver(id) == npc:
			return id
	var again := "" # Yinelenen görev en sona kalır: bir kezlik olan onun arkasında beklemesin (QST_026, QST_030).
	for id: String in defs:
		if status(id) != "yok" or defs[id]["veren"] != npc or tier < int(defs[id].get("en_az_deneme", 0)) or depth < int(defs[id].get("en_az_kat", 0)) or (defs[id].has("sonra_boss") and not beaten.has(defs[id]["sonra_boss"])):
			continue
		if not defs[id].has("tekrar"):
			return id
		again = id if again == "" else again
	return again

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

## Kesilecek hedef bu bölgede yaşar ama hepsi ölmüş mü? Görevi bölgeyi temizledikten sonra alan geri gelince boş yer bulmasın: town.travel bölgeyi yeniden kurar.
func starved(map: String, types: Array, swarm: RefCounted) -> bool:
	for id: String in state:
		var goal: String = defs[id].get("dusurur", defs[id]["hedef"])
		if status(id) != "aktif" or not (kind(id) == "oldur" or defs[id].has("dusurur")) or not (goal in ["", "sampiyon"] and not types.is_empty() or types.has(goal)):
			continue
		if not maps_of(id).is_empty() and not maps_of(id).has(map):
			continue
		if goal == "sampiyon" and swarm.boss_index() >= 0: # Arenada şampiyon hiç doğmaz: yaralı boss boşuna iyileşmesin.
			continue
		if not range(swarm.count()).any(func(i: int) -> bool: return goal == "" or swarm.kind[i] == goal or goal == "sampiyon" and swarm.champion[i] > 0):
			return true
	return false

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
	if status(id) != "aktif" or kind(id) != how or how == "oldur" or state[id].has("bos"): # Boş tas sofraya konmaz.
		return
	if defs[id].has("haritalar"):
		state[id]["yer"] = state[id].get("yer", []) + [place]
	_count(id)

## Taşınan şey yerine vardı: `who` kişi ya da bölge kimliği.
func on_reach(who: String) -> void:
	for id: String in _active("tasi"):
		if defs[id].has("nesne"): # Kişiye değil, sahadaki nesneye götürülür (on_found).
			continue
		if defs[id]["hedef"] == who or receiver(id) == who:
			_count(id)

## Bölgede canlı canavar kalmadı.
func on_clear(map: String) -> void:
	for id: String in _active("bitir"):
		if maps_of(id).has(map):
			_count(id)

## Taşıma süresi işler. Bölgesi yazılı taşıma yalnız orada soğur; `away`: kahraman güvenli yerde.
func tick(delta: float, away := false) -> void:
	for id: String in _active("tasi"):
		if state[id].has("bos") or (defs[id].has("harita") and (away or defs[id]["harita"] != place)):
			continue
		state[id]["kalan"] = float(state[id]["kalan"]) - delta
		if state[id]["kalan"] <= 0.0:
			spill(id)

## Süre doldu ya da döküldü.
func spill(id: String) -> void:
	if defs[id].has("yeniden"):
		state[id].merge({"bos": true, "kalan": float(defs[id]["sure"])}, true)
	else:
		state.erase(id)
	spoiled.emit(id)

func refill(id: String) -> void:
	state[id].erase("bos")
	state[id]["kalan"] = float(defs[id]["sure"])

## Elinde dolu kapla yürünen görev; yoksa "".
func carried() -> String:
	for id: String in _active("tasi"):
		if defs[id].has("yeniden") and not state[id].has("bos"):
			return id
	return ""

## Bu bölgede aranacaklar: görev -> kalan sayı.
func wanted(map: String) -> Dictionary:
	var out := {}
	for id: String in _active("topla") + _active("etkiles") + _active("tasi"):
		if not maps_of(id).has(map) or not defs[id].has("nesne") or state[id].has("bos"):
			continue
		if defs[id].has("haritalar"): # Her bölgede bir tane.
			if not (state[id].get("yer", []) as Array).has(map):
				out[id] = 1
		else:
			out[id] = int(defs[id]["sayi"]) - progress(id)
	return out

## Bu denemedeki ödül (GDD 19): altın zorluğun altınıyla büyür, taş her denemede bir kademe artar; puanlar aynıdır, eşya zaten kahramanın seviyesindendir.
func reward_of(id: String) -> Dictionary:
	var out: Dictionary = (defs[id]["odul"] as Dictionary).duplicate()
	if out.has("altin"):
		out["altin"] = roundi(float(out["altin"]) * gold_rate)
	if out.has("tas"):
		out["tas"] = int(out["tas"]) + tier
	return out

## Ödülü verir.
func turn_in(id: String, hero: RefCounted, inventory: RefCounted, loot: RefCounted) -> bool:
	if status(id) != "hazir":
		return false
	var reward := reward_of(id)
	var gift := {}
	if reward.has("esya"):
		gift = loot.make_item(reward["esya"], hero.level + 2)
	elif reward.has("esya_kimlik"):
		gift = {"item": reward["esya_kimlik"], "nadirlik": "benzersiz", "ekler": [], "tanimli": true, "seviye": hero.level}
	elif reward.has("tas"):
		gift = loot.make_gem("tas", 11 * (int(reward["tas"]) - 1) + 1)
	if not gift.is_empty():
		inventory.add(gift)
	inventory.gold += int(reward.get("altin", 0))
	hero.skill_points += int(reward.get("yetenek_puani", 0))
	hero.points += int(reward.get("nitelik_puani", 0))
	state[id]["durum"] = "bitti"
	if defs[id].has("tekrar"): # Yeniden alınabilir.
		state.erase(id)
	inventory.changed.emit()
	return true
