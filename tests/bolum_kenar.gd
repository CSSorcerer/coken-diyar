extends RefCounted
## Bu sürümün tanımadığı eşya, ek ve rün silinmez (0.23): kayıtta bir kenarda durur, oyun tanıyınca yerine döner.
## "Eski sürüm" burada listesinden bir kimlik çıkarılmış çantadır.

const Save := preload("res://game/scripts/core/save.gd")
const Inventory := preload("res://game/scripts/items/inventory.gd")
const Trade := preload("res://game/scripts/items/trade.gd")
const PATH := "user://sinama_kenar.json"
const SWORD := "ITM_009" ## 1x3
const HELM := "ITM_011" ## 2x2
const GEM := "ITM_082"

var t: SceneTree
var _items := {}
var _affixes := {}

func _bag(missing: Array) -> RefCounted:
	if _items.is_empty():
		var db: Node = t._db()
		_items = db.all("ITM_")
		_affixes = db.all("AFX_")
		db.free()
	var bag := Inventory.new()
	bag.items = _items.duplicate()
	bag.affixes = _affixes.duplicate()
	for id: String in missing:
		bag.items.erase(id)
		bag.affixes.erase(id)
	return bag

func _item(id: String, more := {}) -> Dictionary:
	var out := {"item": id, "nadirlik": "nadir", "ekler": [], "tanimli": true, "seviye": 5}
	out.merge(more, true)
	return out

## Dosyayı açar, verilenleri tanımayan oyuna uygular: [çanta, sandık].
func _open(missing := []) -> Array:
	Save.Roster._cache.erase(PATH)
	var book: RefCounted = t._book()
	var out := [_bag(missing), _bag(missing), book.hero, book]
	Save.apply(Save.read(PATH), book.hero, out[0], book, out[1])
	return out

func _save(world: Array) -> void:
	t.check(Save.write(Save.snapshot(world[2], world[0], world[3], "x", world[1], {}), PATH), "kayıt yazılmalı")

## Kahramanı verilen eşyalarla dosyaya koyar.
func _write(bag: Array, worn := {}, stash := []) -> void:
	Save.erase(PATH)
	Save._bound_path = ""
	Save.hold = false
	Save.Roster.create("Ada", "CHR_001", PATH)
	t.check(Save.write({"kahraman": {"sinif": "CHR_001", "seviye": 30, "tecrube": 0, "puan": 0, "yetenek_puani": 0, "nitelik": {}, "yetenekler": {}, "yuvalar": [],
		"canta": bag, "kusanilan": worn, "altin": 10, "tomar": 1, "kemer": [], "sandik": stash}}, PATH), "ilk kayıt yazılmalı")

func _at(item: Dictionary, x: int, y: int) -> Dictionary:
	return {"esya": item, "x": x, "y": y}

func _count(bag: RefCounted, id: String) -> int:
	return (bag.bag.map(func(e: Dictionary) -> String: return e["esya"]["item"]) + bag.equipped.values().map(func(i: Dictionary) -> String: return i["item"])).count(id)

## Dosyada bu kimlikten kaç tane var; nerede olduğu önemsiz.
func _in_file(id: String) -> int:
	return FileAccess.get_file_as_string(PATH).count("\"%s\"" % id)

func _no_overlap(bag: RefCounted, what: String) -> void:
	for a in bag.bag.size():
		for b in a:
			var rects := [a, b].map(func(n: int) -> Rect2i: return Rect2i(Vector2i(bag.bag[n]["x"], bag.bag[n]["y"]), bag.size_of(bag.bag[n]["esya"])))
			t.check(not rects[0].intersects(rects[1]), what + ": iki eşya üst üste")

func test_bilinmeyen_esya_geri_doner() -> void:
	_write([_at(_item(SWORD), 4, 1), _at(_item(HELM), 0, 0)], {"baslik": _item(HELM, {"seviye": 9})}, [_at(_item(SWORD, {"seviye": 7}), 6, 3)])
	for k in 3: # Üç kez açıp kaydetmek hiçbir şeyi değiştirmez.
		var old := _open([SWORD, HELM])
		t.check(old[0].bag.is_empty() and old[0].equipped.is_empty() and old[1].bag.is_empty(), "bilinmeyen eşya oyuna girmemeli")
		_save(old)
		t.check(_in_file(SWORD) == 2 and _in_file(HELM) == 2, "tur %d: dosyada %d kılıç, %d başlık" % [k, _in_file(SWORD), _in_file(HELM)])
	for k in 3:
		var now := _open()
		t.check(_count(now[0], SWORD) == 1 and _count(now[0], HELM) == 2 and _count(now[1], SWORD) == 1, "tur %d: eşyalar geri dönmeli" % k)
		var spots := {}
		for e: Dictionary in now[0].bag:
			spots[e["esya"]["item"]] = Vector2i(e["x"], e["y"])
		t.check(spots.get(SWORD) == Vector2i(4, 1) and spots.get(HELM) == Vector2i(0, 0), "çantada eski yerine dönmeli: %s" % spots)
		t.check(int(now[0].equipped.get("baslik", {}).get("seviye", 0)) == 9, "kuşanılan yuvasına dönmeli")
		t.check(now[1].bag.size() == 1 and now[1].bag[0]["x"] == 6 and now[1].bag[0]["y"] == 3 and now[1].bag[0]["esya"]["seviye"] == 7, "sandıktaki yerine dönmeli")
		_save(now)
		t.check(_in_file(SWORD) == 2 and _in_file(HELM) == 2, "geri dönen eşya iki kez yazıldı")
	Save.erase(PATH)

## Yeri dolan eşya başka göze gider; ne kaybolur ne çoğalır. Çanta dolmadığı için bekleyen yalnız tanınmayandır.
func test_yeri_dolan_kaybolmaz() -> void:
	_write([_at(_item(SWORD), 0, 0)], {"baslik": _item(HELM)})
	var old := _open([SWORD, HELM])
	for n in 40:
		old[0].add({"item": GEM, "nadirlik": "tas", "ekler": [], "tanimli": true})
	old[0].equipped["baslik"] = _item("ITM_043", {"seviye": 2})
	_save(old)
	for k in 3:
		var full := _open()
		t.check(full[0].bag.size() == 42 and _count(full[0], SWORD) == 1 and _count(full[0], HELM) == 1 and full[0].equipped["baslik"]["seviye"] == 2, "yeri dolanlar çantada yeni satıra girmeli: %d" % full[0].bag.size())
		t.check(full[0].parked.is_empty(), "sığmadığı için bekleyen kalmamalı")
		_no_overlap(full[0], "dolu çanta")
		_save(full)
		t.check(_in_file(SWORD) == 1 and _in_file(HELM) == 1, "tur %d: dosyada %d kılıç, %d başlık" % [k, _in_file(SWORD), _in_file(HELM)])
	Save.erase(PATH)

## 0.25.0 ve öncesinde sığmadığı için kenarda kalan eşya (tanınan) ilk açılışta çantaya ve sandığa döner; tanınmayan beklemeye devam eder.
func test_sigmayan_bekleyenler_doner() -> void:
	var gems := []
	for n in 40:
		gems.append(_at({"item": GEM, "nadirlik": "tas", "ekler": [], "tanimli": true}, n % 10, n / 10))
	_write(gems)
	var all: Dictionary = Save.Roster.open(PATH)
	Save.Roster.current(all)["kenar"] = [{"esya": _item(HELM), "yer": "canta", "x": 0, "y": 0}, {"esya": _item(HELM, {"seviye": 9}), "yer": "baslik"}, {"esya": {"item": "ITM_9999"}, "yer": "canta", "x": 2, "y": 0}]
	all["sandik_kenar"] = [{"esya": _item(SWORD), "yer": "canta", "x": 5, "y": 7}]
	Save.Roster.store(all, PATH)
	for k in 2:
		var now := _open()
		t.check(_count(now[0], HELM) == 2 and now[0].equipped["baslik"]["seviye"] == 9 and now[0].bag.size() == 41, "sığmayan çantaya dönmeli")
		t.check(now[0].parked.size() == 1 and now[0].parked[0]["esya"]["item"] == "ITM_9999", "tanınmayan beklemeli: %s" % str(now[0].parked))
		t.check(now[1].parked.is_empty() and now[1].bag.size() == 1, "sandıkta bekleyen dönmeli")
		_no_overlap(now[0], "bekleyenler")
		_save(now)
	Save.erase(PATH)

func test_ek_ve_run_geri_doner() -> void:
	var item := _item(SWORD, {"ekler": [["AFX_001", 0.1], ["AFX_005", 0.2]], "yuvalar": [GEM, ""]})
	_write([_at(item, 0, 0)])
	for k in 3:
		var old := _open(["AFX_001", GEM])
		var sword: Dictionary = old[0].bag[0]["esya"]
		t.check(sword["ekler"].size() == 1 and sword["yuvalar"] == ["", ""], "bilinmeyen ek ve rün işlememeli")
		old[0].stats_of(sword)
		old[0].needs(sword)
		_save(old)
		t.check(_in_file("AFX_001") == 1 and _in_file(GEM) == 1, "tur %d: ek ya da rün kayboldu ya da çoğaldı" % k)
	for k in 2:
		var now := _open()
		var sword: Dictionary = now[0].bag[0]["esya"]
		t.check(JSON.stringify(sword["ekler"]) == JSON.stringify([["AFX_001", 0.1], ["AFX_005", 0.2]]) and sword["yuvalar"] == [GEM, ""], "ek ve rün eski yerine dönmeli: %s" % sword)
		t.check(not sword.has("kenar"), "boş kalan `kenar` silinmeli")
		_save(now)
	# Yuva bu arada dolduysa rün bekler.
	var again := _open([GEM])
	again[0].bag[0]["esya"]["yuvalar"][0] = "ITM_083"
	_save(again)
	for k in 2:
		var now := _open()
		t.check(now[0].bag[0]["esya"]["yuvalar"] == ["ITM_083", ""], "dolu yuvanın üstüne yazıldı")
		_save(now)
		t.check(_in_file(GEM) == 1, "yuvası dolan rün kayboldu")
	# Parçası kenarda duran eşya satılır, taşınır, dizilir.
	var sale := _open([GEM])
	Trade.move(sale[0], 0, sale[1])
	t.check(sale[0].bag.is_empty() and sale[1].bag[0]["esya"].has("kenar"), "sandığa parçasıyla geçmeli")
	sale[1].sort()
	var prices: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["fiyat"]
	var gold: int = sale[1].gold
	Trade.sell(sale[1], 0, prices)
	t.check(sale[1].gold > gold and sale[1].bag.is_empty(), "satılmalı")
	Save.erase(PATH)

## Sandığın kenarı ortaktır: kahraman silinse, yenisi açılsa da durur.
func test_sandik_kenari_ortaktir() -> void:
	_write([], {}, [_at(_item(SWORD), 2, 2)])
	_save(_open([SWORD]))
	Save.Roster.remove(1, PATH)
	Save.Roster.create("Bora", "CHR_001", PATH)
	t.check(_in_file(SWORD) == 1, "kahraman silinince sandığın kenarı gitti")
	for k in 2: # İkinci çağrı çoğaltmaz.
		var stash := _bag([SWORD])
		Save.fill_stash(stash, Save.Roster.open(PATH))
		Save.fill_stash(stash, Save.Roster.open(PATH))
		var book: RefCounted = t._book()
		_save([_bag([SWORD]), stash, book.hero, book])
		t.check(_in_file(SWORD) == 1, "yeni kahramanla sandığın kenarı %d" % _in_file(SWORD))
	var now := _open()
	t.check(_count(now[1], SWORD) == 1 and _count(now[0], SWORD) == 0, "sandığa dönmeli")
	Save.erase(PATH)

## Deneme değişince kahramanın kenarı onunla gelir.
func test_deneme_degisince_kenar_durur() -> void:
	_write([_at(_item(SWORD), 0, 0)])
	_save(_open([SWORD]))
	Save.change_tier("kabus", PATH)
	var other := _open([SWORD])
	other[2].difficulty = "kabus"
	_save(other)
	t.check(_in_file(SWORD) == 1, "deneme değişince kenar kayboldu")
	t.check(_count(_open()[0], SWORD) == 1, "öbür denemede geri dönmeli")
	Save.erase(PATH)

## Dairenin yukarı postaladığı eşya da çantaya girerken aynı kapıdan geçer.
func test_postadaki_bilinmeyen_kaybolmaz() -> void:
	var bag := _bag([SWORD, "AFX_001"])
	var post := [_item(SWORD), _item(HELM, {"ekler": [["AFX_001", 0.1]]})]
	var out: Dictionary = bag.Parked.hand(post, bag)
	t.check(out["verilen"] == 1 and out["kalan"].size() == 1 and out["kalan"][0]["item"] == SWORD, "bilinmeyen postada beklemeli: %s" % out)
	t.check(bag.bag.size() == 1 and bag.bag[0]["esya"]["ekler"].is_empty(), "bilinmeyen ek çantada işlememeli")
	bag.stats_of(bag.bag[0]["esya"])
	bag.items[SWORD] = _items[SWORD]
	out = bag.Parked.hand(out["kalan"], bag)
	t.check(out["verilen"] == 1 and out["kalan"].is_empty() and _count(bag, SWORD) == 1, "tanınınca verilmeli")
