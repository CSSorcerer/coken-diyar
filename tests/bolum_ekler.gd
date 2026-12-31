extends RefCounted
## 25. seviyenin üstündeki ekler (GDD 05, 19) ve altınla puan sıfırlama. run.gd kendisi yükler.

const ItemText := preload("res://game/scripts/items/item_text.gd")

var t: SceneTree ## tests/run.gd

func _rolls(l: RefCounted, ilvl: int, n: int) -> Array:
	var out: Array = []
	for k in n:
		for rolled: Array in l.make_item("nadir", ilvl)["ekler"]:
			out.append(l.affixes[rolled[0]])
	return out

func test_ek_her_zorlukta_yenisi_var() -> void:
	var l: RefCounted = t._loot()
	l.rng.seed = 3
	for span: Array in [[26, 34], [35, 44], [45, 56]]: # Kâbus'un başı, sonu, Cehennem.
		var fresh: Array = l.affixes.values().filter(func(a: Dictionary) -> bool: return int(a["seviye"]) >= span[0] and int(a["seviye"]) <= span[1])
		t.check(fresh.size() >= 3, "%s aralığında yeni ek yok" % str(span))
	for slot: String in ["silah", "yan_el", "baslik", "zirh", "eldiven", "kemer", "ayakkabi", "yuzuk", "muska"]:
		t.check(l.affixes.values().any(func(a: Dictionary) -> bool: return int(a["seviye"]) > 28 and (a["yuvalar"] as Array).has(slot)), slot + " yuvasının yüksek eki yok")

## Aynı işi yapan üst ek alt ekten güçlüdür; aralıklar üst üste binmez.
func test_ek_basamaklari_yukselir() -> void:
	var l: RefCounted = t._loot()
	for id: String in l.affixes:
		var a: Dictionary = l.affixes[id]
		for other: String in l.affixes:
			var b: Dictionary = l.affixes[other]
			if b["stat"] == a["stat"] and b["tur"] == a["tur"] and int(b["seviye"]) > int(a["seviye"]) and (a["yuvalar"] as Array).any(func(s: String) -> bool: return b["yuvalar"].has(s)):
				t.check(maxf(absf(b["min"]), absf(b["max"])) > maxf(absf(a["min"]), absf(a["max"])), "%s, %s ekinden zayıf" % [other, id])

func test_ek_cehennemde_eskiler_seyrelir() -> void:
	var l: RefCounted = t._loot()
	l.rng.seed = 4
	var share := func(ilvl: int) -> float:
		var all := _rolls(l, ilvl, 500)
		return float(all.filter(func(a: Dictionary) -> bool: return int(a["seviye"]) > 25).size()) / all.size()
	t.check(is_zero_approx(share.call(25)), "Normal'de yüksek ek çıkmamalı")
	t.check(share.call(52) > 0.4, "Cehennem'de yüksek ek payı %.2f" % share.call(52))
	t.check(l._fresh("AFX_001", "silah", 30) == 1.0 and l._fresh("AFX_001", "silah", 52) < 0.1, "alt basamak yalnız Normal'in ötesinde seyrelir")

func test_ek_seviye_sarti_giyilebilir() -> void:
	var l: RefCounted = t._loot()
	var inv: RefCounted = t._inventory(l)
	for id: String in l.affixes:
		var a: Dictionary = l.affixes[id]
		if int(a["seviye"]) > 25:
			var item := {"item": "ITM_009", "nadirlik": "nadir", "ekler": [[id, l.roll_value(a)]], "tanimli": true, "seviye": int(a["seviye"])}
			t.check(inv.needs(item)["seviye"] <= int(a["seviye"]) - 6, id + " düştüğü yerdeki kahramana giyilmez")
			t.check(not ItemText.lines(item, inv).contains("UI_") and not TranslationServer.translate(id + "_NAME").contains("_NAME"), id + " yazısı")

# --- Puan sıfırlama

func _book() -> RefCounted:
	var hero: RefCounted = t._hero()
	hero.rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))
	var b: RefCounted = (load("res://game/scripts/skills/skill_book.gd") as GDScript).new()
	b.hero = hero
	b.stats = hero.stats
	b.vitals = hero.health
	hero.level = 20
	hero.points = 5
	return b

func test_sifirlama_ilki_ucretsiz_sonra_altinla() -> void:
	var b := _book()
	var inv: RefCounted = t._inventory(t._loot())
	inv.gold = 1000
	t.check(not b.reset(inv) and not b.hero.reset_used, "harcanmış puan yokken ilk hak yanmamalı")
	b.hero.spend("guc")
	t.check(b.reset_price() == 0 and b.reset(inv) and inv.gold == 1000 and b.hero.points == 5, "ilki ücretsiz")
	b.hero.spend("guc")
	t.check(b.reset_price() == 20 * 60, "Normal bedeli %d" % b.reset_price())
	t.check(not b.reset(inv) and inv.gold == 1000 and int(b.hero.spent["guc"]) == 1, "altın yetmezse hiçbir şey değişmez")
	t.check(not b.reset() and int(b.hero.spent["guc"]) == 1, "kesesiz çağrı bedava sıfırlamaz")
	inv.gold = 1300
	t.check(b.reset(inv) and inv.gold == 100 and int(b.hero.spent["guc"]) == 0 and b.hero.points == 5, "altınla sıfırlanır, bir kez öder")
	t.check(not b.reset(inv) and inv.gold == 100, "geri alınacak puan yokken altın gitmez")
	var before: int = b.reset_price()
	b.hero.difficulty = "cehennem"
	t.check(b.reset_price() > before * 3, "Cehennem'in altını bol, bedeli de yüksek")
