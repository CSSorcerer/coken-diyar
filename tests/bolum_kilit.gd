extends RefCounted
## Eşya kilidi ve geri alma (satıcı): kilit kayıtta, kuşanırken, sandıkta ve toplarken kalır; kilitli eşya satılmaz, tezgâhta harcanmaz.
## Geri alma ne altın ne eşya çoğaltır. Ekranlar ve "yerde ganimet kaldı" sorusu gerçek sahnede: tests/kilit_oyun.gd.

const Lock := preload("res://game/scripts/items/item_lock.gd")
const Trade := preload("res://game/scripts/items/trade.gd")
const Buyback := preload("res://game/scripts/items/buyback.gd")
const Sockets := preload("res://game/scripts/items/sockets.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const Save := preload("res://game/scripts/core/save.gd")
const PATH := "user://sinama_kilit.json"

var t: SceneTree

func _bag(height := 4) -> RefCounted:
	var bag: RefCounted = t._inventory(t._loot())
	bag.height = height
	return bag

func _item(id: String, rank := "nadir") -> Dictionary:
	return {"item": id, "nadirlik": rank, "ekler": [["AFX_001", 0.1]] if rank == "nadir" else [], "tanimli": true}

func _prices() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["fiyat"]

func test_kilit_acilir_kapanir() -> void:
	var item := _item("ITM_009")
	var plain := item.duplicate(true)
	t.check(not Lock.on(item), "yeni eşya kilitsizdir")
	Lock.toggle(item)
	t.check(Lock.on(item) and ItemText.kind_line(item, _bag()).begins_with("Locked"), "kilit açılmadı ya da ipucunda yazmıyor")
	Lock.toggle(item)
	t.check(item == plain, "açılınca kayıtta iz kalmamalı: %s" % item)

func test_kilit_kusanma_sandik_toplama() -> void:
	var bag := _bag()
	var stash := _bag(8)
	var item := _item("ITM_009")
	bag.add(_item("ITM_003"))
	bag.add(item)
	Lock.toggle(item)
	t.check(bag.equip(1) and Lock.on(bag.equipped["silah"]), "kilitli eşya kuşanılmalı, kilidi kalmalı")
	t.check(bag.unequip("silah") and Lock.on(bag.bag[1]["esya"]), "çıkarınca kilit gitti")
	t.check(Trade.move(bag, 1, stash) and Lock.on(stash.bag[0]["esya"]), "sandığa koyunca kilit gitti")
	stash.add(_item("ITM_003"))
	stash.sort()
	t.check(stash.bag.filter(func(e: Dictionary) -> bool: return Lock.on(e["esya"])).size() == 1, "toplayınca kilit gitti")

func test_kilit_kayitta_kalir() -> void:
	Save.erase(PATH)
	var bag := _bag()
	var stash := _bag(8)
	for id: String in ["ITM_009", "ITM_003", "ITM_005"]:
		bag.add(_item(id))
	for at: int in [0, 1]:
		Lock.toggle(bag.bag[at]["esya"])
	bag.equip(0)
	stash.add(_item("ITM_003"))
	Lock.toggle(stash.bag[0]["esya"])
	t.check(Save.write(Save.snapshot(t._hero(), bag, t._book(), "0", stash), PATH), "kayıt yazılmadı")
	var bag2 := _bag()
	var stash2 := _bag(8)
	Save.apply(Save.read(PATH), t._hero(), bag2, t._book(), stash2)
	t.check(Lock.on(bag2.equipped["silah"]) and Lock.on(bag2.bag[0]["esya"]) and Lock.on(stash2.bag[0]["esya"]), "kilit kayıttan dönmedi")
	t.check(not bag2.bag[1]["esya"].has("kilit"), "kilitsiz eşya kilitlendi (eski kayıt da böyledir)")
	t.check(not Trade.sell(bag2, 0, _prices()), "kayıttan dönen kilitli eşya satıldı")
	Save.erase(PATH)

func test_kilitli_satilmaz_harcanmaz() -> void:
	var bag := _bag()
	var shop := Buyback.new()
	bag.add(_item("ITM_009"))
	Lock.toggle(bag.bag[0]["esya"])
	t.check(not shop.sell(bag, 0, _prices()) and bag.gold == 0 and bag.bag.size() == 1 and shop.goods.is_empty(), "kilitli eşya satıldı")
	var gem: String = bag.items.keys().filter(func(id: String) -> bool: return bag.items[id]["yuva"] == "tas" and bag.items[id].has("ust"))[0]
	bag.bag.clear()
	for k in 3:
		bag.add(_item(gem, "tas"))
	Lock.toggle(bag.bag[1]["esya"])
	bag.gold = 100000
	t.check(Sockets.combinable(bag).is_empty() and not Sockets.combine(bag, gem, _prices()), "kilitli taş birleştirmeye girdi")
	bag.add(_item(gem, "tas"))
	t.check(Sockets.combine(bag, gem, _prices()) and bag.bag.size() == 2 and Lock.on(bag.bag[0]["esya"]), "üç kilitsiz taş birleşmeli, kilitli kalmalı")
	var staff := _item("ITM_009")
	staff["yuvalar"] = [""]
	t.check(not Sockets.insert(bag, staff, 0) and bag.bag.size() == 2 and staff["yuvalar"] == [""], "kilitli taş yuvaya takıldı")
	bag.add(_item(gem, "tas"))
	t.check(Sockets.loose(bag).has(2) and not Sockets.loose(bag).has(0), "tezgâh kilitsiz taşı göstermeli")

func test_geri_alma() -> void:
	var bag := _bag()
	var shop := Buyback.new()
	var prices := _prices()
	var item := _item("ITM_009")
	bag.add(item)
	var worth := Trade.sell_price(item, prices)
	shop.sell(bag, 0, prices)
	t.check(bag.gold == worth and worth > 0 and shop.goods.size() == 1, "satış")
	bag.gold = worth - 1
	t.check(not shop.buy(bag, 0) and bag.gold == worth - 1 and bag.bag.is_empty() and shop.goods.size() == 1, "para yetmezken bir şey değişti")
	bag.gold = worth
	while bag.add(_item("ITM_003", "siradan")):
		pass
	while bag.add(_item("ITM_013", "siradan")):
		pass
	var full: int = bag.bag.size()
	t.check(not shop.buy(bag, 0) and bag.gold == worth and bag.bag.size() == full and shop.goods.size() == 1, "çanta doluyken bir şey değişti")
	bag.bag.clear()
	t.check(shop.buy(bag, 0) and bag.gold == 0 and shop.goods.is_empty() and is_same(bag.bag[0]["esya"], item), "geri alma satıldığı fiyata olmalı")
	t.check(not shop.buy(bag, 0) and bag.bag.size() == 1, "aynı eşya iki kez alındı")

func test_geri_alma_siniri() -> void:
	var bag := _bag()
	var shop := Buyback.new()
	var prices := _prices()
	for k in int(prices["geri_al"]) + 3:
		var item := _item("ITM_003", "siradan")
		item["seviye"] = k
		bag.add(item)
		shop.sell(bag, 0, prices)
	t.check(shop.goods.size() == int(prices["geri_al"]) and shop.goods[0]["esya"]["seviye"] == int(prices["geri_al"]) + 2, "yalnız son satılanlar, en yenisi başta")
	t.check(Buyback.new().goods.is_empty(), "yeni sahnenin listesi boş başlamalı")

func test_kilit_akisi() -> void:
	(load("res://tests/bolum_ekran.gd").new() as RefCounted).walk_for(t, "tests/kilit_oyun.gd", [])
