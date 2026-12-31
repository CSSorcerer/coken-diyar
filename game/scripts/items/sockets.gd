extends RefCounted
## Yuva, taş, rün ve rün sözü kuralları (GDD 05). Eşyada `yuvalar`: ["", "ITM_082", ...]; "" boş yuvadır.

const Lock := preload("res://game/scripts/items/item_lock.gd")

## Taşın ya da rünün bu yuva türündeki armağanı: silah | yan_el | geri kalan her şey zırh sayılır.
static func gift(gem: Dictionary, slot: String) -> Dictionary:
	return gem["yuvada"][slot if slot in ["silah", "yan_el"] else "zirh"]

static func is_gem(data: Dictionary) -> bool:
	return data["yuva"] in ["tas", "run"]

## Yuvaların hepsi doğru sırada rünle doluysa söz; değilse {}. Söz yalnız adsız eşyada (sıradan, büyülü değil) uyanır.
static func word_of(item: Dictionary, items: Dictionary, words: Array) -> Dictionary:
	var holes: Array = item.get("yuvalar", [])
	if holes.size() < 2 or (holes.has("") and not item.has("soz")) or item["nadirlik"] != "siradan":
		return {}
	for word: Dictionary in words:
		if word["runler"] == holes and (word["yuvalar"] as Array).has(items[item["item"]]["yuva"]):
			return word
	# 0.21.2 ve öncesi uyanmış sözlü eşyaya yuva açabiliyordu: fazladan yuva sözü bozmaz, eski kayıttaki eşya onarılır.
	for word: Dictionary in words:
		if item.get("soz", "") == word["anahtar"] and holes.slice(0, word["runler"].size()) == word["runler"]:
			return word
	return {}

static func room_for(item: Dictionary, items: Dictionary) -> int:
	return int(items[item["item"]].get("yuva_sayisi", 0)) - (item.get("yuvalar", []) as Array).size()

## Uyanmış söz eşyayı mühürler: yeni yuva açılmaz.
static func sealed(inventory: RefCounted, item: Dictionary) -> bool:
	return not word_of(item, inventory.items, inventory.words).is_empty()

## Tezgâhta yuva açma ücreti: her yuva bir öncekinden pahalıdır.
static func open_price(item: Dictionary, prices: Dictionary) -> int:
	var count: int = (item.get("yuvalar", []) as Array).size() + 1
	return int(prices["yuva"]) * count * (2 if item["nadirlik"] == "nadir" else 1)

static func open(inventory: RefCounted, item: Dictionary, prices: Dictionary) -> bool:
	var price := open_price(item, prices)
	if not item["tanimli"] or sealed(inventory, item) or room_for(item, inventory.items) <= 0 or inventory.gold < price:
		return false
	inventory.gold -= price
	item["yuvalar"] = (item.get("yuvalar", []) as Array) + [""]
	inventory.changed.emit()
	return true

## Çantadaki taş ve rünlerin sıraları, her cinsten biri: kilitsizi varsa o.
static func loose(inventory: RefCounted) -> Array:
	var found := {}
	for i: int in inventory.bag.size():
		var gem: Dictionary = inventory.bag[i]["esya"]
		if is_gem(inventory.items[gem["item"]]) and (not found.has(gem["item"]) or Lock.on(inventory.bag[found[gem["item"]]]["esya"])):
			found[gem["item"]] = i
	return found.values()

## Çantadaki taşı ilk boş yuvaya takar. Takılan taş çıkmaz: seçim kalıcıdır; kilitli taş takılmaz.
static func insert(inventory: RefCounted, item: Dictionary, bag_index: int) -> bool:
	var gem: Dictionary = inventory.bag[bag_index]["esya"]
	var hole := (item.get("yuvalar", []) as Array).find("")
	if hole < 0 or Lock.on(gem) or not is_gem(inventory.items[gem["item"]]):
		return false
	inventory.bag.remove_at(bag_index)
	item["yuvalar"][hole] = gem["item"]
	inventory.changed.emit()
	return true

## Çantada aynısından üç tane olan ve bir üstü bulunan taş ve rünler; kilitliler sayılmaz.
static func combinable(inventory: RefCounted) -> Array[String]:
	var count := {}
	for entry: Dictionary in inventory.bag:
		var id: String = entry["esya"]["item"]
		if inventory.items[id].has("ust") and not Lock.on(entry["esya"]):
			count[id] = int(count.get(id, 0)) + 1
	var out: Array[String] = []
	for id: String in count:
		if count[id] >= 3:
			out.append(id)
	return out

static func combine_price(data: Dictionary, prices: Dictionary) -> int:
	return int(prices["birlestir"]) * int(data.get("kademe", ceili(float(data.get("sira", 1)) / 3.0)))

## Üç aynı taş, bir üst taş olur.
static func combine(inventory: RefCounted, id: String, prices: Dictionary) -> bool:
	var price := combine_price(inventory.items[id], prices)
	if not combinable(inventory).has(id) or inventory.gold < price:
		return false
	var left := 3
	for n in range(inventory.bag.size() - 1, -1, -1):
		if left > 0 and inventory.bag[n]["esya"]["item"] == id and not Lock.on(inventory.bag[n]["esya"]):
			inventory.bag.remove_at(n)
			left -= 1
	inventory.gold -= price
	var next: String = inventory.items[id]["ust"]
	inventory.add({"item": next, "nadirlik": inventory.items[next]["yuva"], "ekler": [], "tanimli": true})
	return true
