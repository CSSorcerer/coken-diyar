extends RefCounted
## Satıcı, sandık ve bilge işlemleri. Fiyatlar denge.json: fiyat.

static func buy_price(item: Dictionary, prices: Dictionary) -> int:
	return int(prices["esya"].get(item["nadirlik"], 0))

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

static func sell(inventory: RefCounted, index: int, prices: Dictionary) -> void:
	var item: Dictionary = inventory.take(index)
	inventory.gold += sell_price(item, prices)
	inventory.changed.emit()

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
