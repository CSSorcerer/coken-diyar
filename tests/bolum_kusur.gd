extends RefCounted
## Küçük kusurlar (0.25.13): uzun eşya adı, parası yetmeyen satır, tanıtım yazısı, kaçınılan darbe, görev ödülünün zorluğu.
## Yanık kalan mumlar bölge kurulunca bakılır: mum_oyun.gd (burada ayrı süreçte koşar).

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const List := preload("res://game/scripts/ui/ui_list.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const Ekran := preload("res://tests/bolum_ekran.gd")
const LONG := {"item": "ITM_009", "nadirlik": "buyulu", "seviye": 40, "tanimli": true, "ekler": []}

var t: SceneTree

func _bag() -> RefCounted:
	var l: RefCounted = t._loot()
	var bag: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag.items = l.items
	bag.affixes = l.affixes
	return bag

## En uzun adlı büyülü eşya: iki ekin ve eşyanın en uzun adı.
func _longest(bag: RefCounted) -> Dictionary:
	var wide := func(a: String, b: String) -> bool: return Kit.font(true).get_string_size(t.tr(a + "_NAME")).x > Kit.font(true).get_string_size(t.tr(b + "_NAME")).x
	var ends: Array = bag.affixes.keys().filter(func(id: String) -> bool: return t.tr(id + "_NAME").begins_with("of "))
	var starts: Array = bag.affixes.keys().filter(func(id: String) -> bool: return not ends.has(id))
	var things: Array = t._loot().base_items()
	for list: Array in [ends, starts, things]:
		list.sort_custom(wide)
	return LONG.merged({"item": things[0], "ekler": [[starts[0], 0.1], [ends[0], 0.1]]}, true)

## T39: karşılaştırma varken uzun ad, "Equipped" sütununa binmez; altındaki yazıya da değmez.
func test_uzun_ad_sutununda_kalir() -> void:
	var bag := _bag()
	var item := _longest(bag)
	for wide: float in [336.0, 665.0]:
		var stage := Control.new()
		List.describe(stage, item, bag, Vector2.ZERO, wide)
		var last := 0.0
		for l: Label in stage.get_children():
			var size := l.get_theme_font_size("font_size")
			var f := Kit.font(l.theme_type_variation == "MurekkepBaslik")
			var need := f.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, l.custom_minimum_size.x if l.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0, size)
			t.check(need.x <= wide + 1.0, "\"%s\" %d piksel, yer %d" % [l.text.left(50), need.x, wide])
			t.check(l.position.y >= last - 8.0, "\"%s\" üstündekine biniyor" % l.text.left(50))
			last = l.position.y + need.y
		t.check(last <= 218.0, "kâğıt düğmelerin altına iniyor: %d" % last)
		stage.free()
	var side := Control.new()
	List.versus(side, {"item": "ITM_009", "nadirlik": "siradan", "ekler": [], "tanimli": true}, item, bag, Vector2.ZERO)
	var head: Label = side.get_child(0)
	t.check(Kit.font().get_multiline_string_size(head.text, HORIZONTAL_ALIGNMENT_LEFT, 220.0, head.get_theme_font_size("font_size")).y <= 54.0, "kuşanılanın adı altındaki yazıya biniyor")
	side.free()

## Yeni kahraman sayfasında beş sınıfın da niçin yola çıktığı yazar.
func test_herkesin_tanitimi_var() -> void:
	for id: String in ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]:
		t.check(t.tr(id + "_INTRO") != id + "_INTRO" and t.tr(id + "_INTRO").length() > 40, id + ": tanıtım yazısı yok")

## Kaçınılan darbe görünür ve duyulur.
func test_kacinma_soylenir() -> void:
	t.check(t.tr("UI_DODGED") != "UI_DODGED", "yazısı yok")
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))["olaylar"]
	t.check(rules.has("darbe_bosa"), "sesi yok")

## Görev ödülü zorlukla büyür: altın canavarınki kadar, taş bir kademe; puanlar aynıdır (GDD 19).
func test_gorev_odulu_zorlukla_buyur() -> void:
	var was: String = Difficulty.now
	var db: Node = t._db()
	var gold := []
	for k in 3:
		Difficulty.now = ["normal", "kabus", "cehennem"][k]
		var q: RefCounted = load("res://game/scripts/quests/quests.gd").new()
		q.tier = k
		q.gold_rate = Difficulty.loot_factor("altin")
		for id: String in ["QST_003", "QST_008"]:
			q.defs[id] = db.get_data(id)
			q.state[id] = {"durum": "hazir", "sayi": int(q.defs[id]["sayi"])}
		var l: RefCounted = t._loot()
		var bag := _bag()
		var h: RefCounted = t._hero()
		t.check(q.turn_in("QST_003", h, bag, l) and h.points == 5, "puan zorlukla değişmemeli")
		gold.append(bag.gold)
		t.check(bag.gold == int(q.reward_of("QST_003")["altin"]), "yazılan altın verilen değil")
		t.check(int(db.get_data("QST_003")["odul"]["altin"]) == 120, "görevin verisi değişti")
		var best := 0
		for n in 60:
			q.state["QST_008"]["durum"] = "hazir"
			q.turn_in("QST_008", h, bag, l)
			best = maxi(best, int(bag.items[bag.bag[-1]["esya"]["item"]]["kademe"]))
		t.check(best == mini(2 + k, 3), "%d. denemede taşın en iyi kademesi %d" % [k + 1, best])
	t.check(gold == [120, 360, 840], "altın: %s" % str(gold))
	Difficulty.now = was
	db.free()

func test_mumlar_yanik_kalir() -> void:
	Ekran.new().walk_for(t, "tests/mum_oyun.gd", [])

## Ender motor çökmesi: motor, çalan sesin ayarını iki kare sonra siler; ses ipliği o an okuyorsa silinmiş belleğe değer. Her karede ses kilidi bir kez beklenir.
func test_ses_ipligi_her_karede_beklenir() -> void:
	var audio: Node = (load("res://game/scripts/core/audio.gd") as GDScript).new()
	var held := [false]
	var mixer := Thread.new() # Karıştırmanın ortasındaki ses ipliği.
	mixer.start(func() -> void:
		AudioServer.lock()
		held[0] = true
		OS.delay_msec(120)
		AudioServer.unlock())
	while not held[0]:
		OS.delay_msec(1)
	var from := Time.get_ticks_msec()
	audio._process(0.016)
	t.check(Time.get_ticks_msec() - from >= 80, "kare, ses ipliğinin işini beklemedi (%d ms)" % (Time.get_ticks_msec() - from))
	mixer.wait_to_finish()
	audio.free()
