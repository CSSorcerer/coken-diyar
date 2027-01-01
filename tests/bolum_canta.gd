extends RefCounted
## Sınırsız çanta ve sandık (K-26): dolmaz, üst üste binmez, binlerce eşyada da hızlıdır. Parmakla yürüyüşü tests/dokunus_oyun.gd'de.

const Inventory := preload("res://game/scripts/items/inventory.gd")
const Trade := preload("res://game/scripts/items/trade.gd")
const BagGrid := preload("res://game/scripts/ui/bag_grid.gd")
const Save := preload("res://game/scripts/core/save.gd")
const PATH := "user://sinama_canta.json"

var t: SceneTree

func _bag() -> RefCounted:
	return t._inventory(t._loot())

func _many(bag: RefCounted, count: int) -> Array:
	var ids: Array = bag.items.keys()
	var out := []
	for n in count:
		out.append({"item": ids[(n * 37) % ids.size()], "nadirlik": "nadir", "ekler": [["AFX_001", 0.1], ["AFX_005", 0.12], ["AFX_002", 0.08]], "tanimli": true, "seviye": 30})
	return out

func _no_overlap(bag: RefCounted, what: String) -> void:
	var cells := {}
	for e: Dictionary in bag.bag:
		var size: Vector2i = bag.size_of(e["esya"])
		t.check(int(e["x"]) >= 0 and int(e["x"]) + size.x <= 10 and int(e["y"]) >= 0, what + ": eşya çantanın dışında")
		for x in size.x:
			for y in size.y:
				var cell := Vector2i(int(e["x"]) + x, int(e["y"]) + y)
				t.check(not cells.has(cell), what + ": iki eşya üst üste")
				cells[cell] = true

func test_binlerce_esya_sigar() -> void:
	var bag := _bag()
	bag.add_all(_many(bag, 2000))
	t.check(bag.bag.size() == 2000, "hepsi girmeli")
	_no_overlap(bag, "toplu ekleme")
	for item: Dictionary in _many(bag, 20):
		bag.add(item)
	_no_overlap(bag, "tek tek ekleme")
	var start := Time.get_ticks_msec()
	bag.add(_many(bag, 1)[0])
	t.check(Time.get_ticks_msec() - start < 60, "2000 eşyada bir ekleme %d ms" % (Time.get_ticks_msec() - start))
	start = Time.get_ticks_msec()
	bag.sort()
	t.check(Time.get_ticks_msec() - start < 1500, "2000 eşyayı toplama %d ms" % (Time.get_ticks_msec() - start))
	t.check(bag.bag.size() == 2021, "toplarken eşya kayboldu")
	_no_overlap(bag, "toplama")

func test_cok_esya_kayittan_ayni_doner() -> void:
	Save.erase(PATH)
	var bag := _bag()
	var stash := _bag()
	bag.add_all(_many(bag, 500))
	stash.add_all(_many(stash, 300))
	bag.place(3, 4, 400)
	var was := JSON.stringify(bag.bag)
	t.check(Save.write(Save.snapshot(t._hero(), bag, t._book(), "0", stash), PATH), "kayıt yazılmadı")
	Save.Roster._cache.erase(PATH)
	var bag2 := _bag()
	var stash2 := _bag()
	Save.apply(Save.read(PATH), t._hero(), bag2, t._book(), stash2)
	t.check(JSON.stringify(bag2.bag) == was and bag2.parked.is_empty() and stash2.bag.size() == 300, "çanta aynen dönmeli")
	Save.erase(PATH)

## Bozuk kayıttaki yer (üst üste, dışarıda, çok aşağıda) eşyayı yitirmez, çantayı da sonsuza uzatmaz.
func test_bozuk_yer_duzelir() -> void:
	var bag := _bag()
	var item := _many(bag, 1)[0] as Dictionary
	var entries := []
	for at: Array in [[0, 0], [0, 0], [-4, 2], [3, -9], [9, 1e12], [40, 1]]:
		entries.append({"esya": item.duplicate(true), "x": at[0], "y": at[1]})
	bag.Parked.fill(bag, entries, {}, [])
	t.check(bag.bag.size() == 6 and bag.parked.is_empty() and bag.rows_used() < 40, "bozuk yerli eşyalar: %d, %d satır" % [bag.bag.size(), bag.rows_used()])
	_no_overlap(bag, "bozuk kayıt")

func test_her_tur_bir_suzgecte() -> void:
	var bag := _bag()
	for id: String in bag.items:
		var seen := 0
		for kind: String in BagGrid.KINDS:
			seen += int(bag.items[id]["yuva"] in BagGrid.KINDS[kind]["yuva"])
		t.check(seen == 1, "%s %d süzgeçte görünüyor" % [id, seen])
	t.check(BagGrid.after("tas") == BagGrid.ALL and BagGrid.after(BagGrid.ALL) == "silah", "süzgeç sırası dönmeli")

## Alışverişin hiçbir yolu yer yüzünden takılmaz.
func test_alisveris_takilmaz() -> void:
	var bag := _bag()
	var stash := _bag()
	bag.add_all(_many(bag, 200))
	var prices: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["fiyat"]
	bag.gold = 1000000
	var loot: RefCounted = t._loot()
	var stock := Trade.restock(loot, prices, 10)
	t.check(Trade.buy_item(bag, stock, 0, prices) and not Trade.gamble(bag, loot, "zirh", prices, 10).is_empty() and bag.bag.size() == 202, "satın alma ve kumar")
	for n in 202:
		Trade.move(bag, 0, stash)
	t.check(bag.bag.is_empty() and stash.bag.size() == 202, "sandık da dolmaz")
	_no_overlap(stash, "sandık")
	var out: Dictionary = bag.Parked.hand(_many(bag, 90), bag)
	t.check(out["verilen"] == 90 and out["kalan"].is_empty() and bag.bag.size() == 90, "postadaki koli")
