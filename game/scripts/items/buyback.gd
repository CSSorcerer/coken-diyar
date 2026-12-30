extends RefCounted
## Satıcıya satılanların son birkaçı: satıldığı fiyata geri alınır. Kayda yazılmaz; sahneyle doğar, sahneyle ölür:
## kahraman ya da zorluk değişince (sahne yeniden kurulur) boş başlar, başka kahramana geçmez.

const Trade := preload("res://game/scripts/items/trade.gd")

var goods: Array[Dictionary] = [] ## {"esya", "fiyat"}; son satılan başta.

## Kilitli eşya satılmaz: false.
func sell(inventory: RefCounted, index: int, prices: Dictionary) -> bool:
	var item: Dictionary = inventory.bag[index]["esya"]
	var price := Trade.sell_price(item, prices)
	if not Trade.sell(inventory, index, prices):
		return false
	goods.push_front({"esya": item, "fiyat": price})
	goods.resize(mini(goods.size(), int(prices["geri_al"])))
	return true

## Para ya da yer yoksa hiçbir şey değişmez.
func buy(inventory: RefCounted, i: int) -> bool:
	if i < 0 or i >= goods.size() or inventory.gold < goods[i]["fiyat"] or not inventory.add(goods[i]["esya"]):
		return false
	inventory.gold -= goods[i]["fiyat"]
	goods.remove_at(i)
	inventory.changed.emit()
	return true
