extends RefCounted
## Satıcı, sandık ve bilge işlemleri. Fiyatlar denge.json: fiyat.

const Lock := preload("res://game/scripts/items/item_lock.gd")

static func buy_price(item: Dictionary, prices: Dictionary) -> int:
	var worth := float(prices["esya"].get(item["nadirlik"], 0)) * (1.0 + float(prices["seviye_artisi"]) * float(item.get("seviye", 0)))
	for gem: String in item.get("yuvalar", []):
		worth += float(prices["esya"]["tas"]) * (0.5 if gem == "" else 1.0)
	return int(worth)

static func sell_price(item: Dictionary, prices: Dictionary) -> int:
	return int(buy_price(item, prices) * float(prices["satis_orani"]))

## kind: "can", "mana", "tomar", "donus". Para ya da yer yoksa false.
static func buy(inventory: RefCounted, kind: String, prices: Dictionary) -> bool:
	var price := int(prices[kind])
	if inventory.gold < price:
		return false
	match kind:
		"can", "mana":
			if not inventory.add_potion(kind):
				return false
		"tomar":
			inventory.scrolls += 1
		"donus":
			inventory.portals += 1
	inventory.gold -= price
	inventory.changed.emit()
	return true

static func buy_item(inventory: RefCounted, stock: Array[Dictionary], i: int, prices: Dictionary) -> bool:
	var price := buy_price(stock[i], prices)
	if inventory.gold < price or not inventory.add(stock[i]):
		return false
	inventory.gold -= price
	stock.remove_at(i)
	inventory.changed.emit()
	return true

## Kilitli eşya satılmaz: false.
static func sell(inventory: RefCounted, index: int, prices: Dictionary) -> bool:
	if Lock.on(inventory.bag[index]["esya"]):
		return false
	var item: Dictionary = inventory.take(index)
	inventory.gold += sell_price(item, prices)
	inventory.changed.emit()
	return true

## Bir çantadan diğerine; sığmazsa yerinde kalır.
static func move(from: RefCounted, index: int, to: RefCounted) -> bool:
	if not to.add(from.bag[index]["esya"]):
		return false
	from.take(index)
	return true

## Bilge: tanımlanmamış her şeyi ücretsiz açar.
static func identify_all(inventory: RefCounted) -> int:
	var count := 0
	for entry: Dictionary in inventory.bag:
		if not entry["esya"]["tanimli"]:
			entry["esya"]["tanimli"] = true
			count += 1
	if count > 0:
		inventory.changed.emit()
	return count

## Tezgâhtaki mallar kahramanın seviyesine göredir; hepsi tanımlıdır.
static func restock(loot: RefCounted, prices: Dictionary, hero_level: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for rarity: String in prices["stok"]:
		var item: Dictionary = loot.make_item(rarity, hero_level + int(prices["stok_pay"]))
		item["tanimli"] = true
		out.append(item)
	return out

static func gamble_price(slot: String, prices: Dictionary, hero_level: int) -> int:
	return int(float(prices["kumar"][slot]) * (1.0 + float(prices["seviye_artisi"]) * 2.0 * hero_level))

## Kumar: yuvası bellidir, ne çıkacağı değil. Tanımsız gelir; boşa giderse {}.
static func gamble(inventory: RefCounted, loot: RefCounted, slot: String, prices: Dictionary, hero_level: int) -> Dictionary:
	var price := gamble_price(slot, prices, hero_level)
	if inventory.gold < price:
		return {}
	var item: Dictionary = loot.make_item(loot._pick(prices["kumar_oran"]), hero_level + int(prices["stok_pay"]), slot)
	if not inventory.add(item):
		return {}
	inventory.gold -= price
	inventory.changed.emit()
	return item
