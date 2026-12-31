extends RefCounted
## Okunurluk ayarları: yazı boyu, renk körlüğü kipi, sayfası. Bütün ekranların düzeni en büyük yazıyla ayrı süreçte bakılır (ekran_duzen.gd).

const Settings := preload("res://game/scripts/core/settings.gd")
const Legible := preload("res://game/scripts/ui/legible.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const RANKS := ["siradan", "buyulu", "nadir", "set", "benzersiz"]
## Kırmızıyı ya da yeşili seçmeyen gözün gördüğü (Machado 2009, tam eksik; doğrusal kırmızı-yeşil-mavi).
const EYES := {"doteranopi": [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]],
	"protanopi": [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]]}

var t: SceneTree

func _lab(c: Color, eye: Array) -> Vector3:
	var l := c.srgb_to_linear()
	var rgb := Vector3(l.r, l.g, l.b)
	var seen := Vector3.ZERO
	for k in 3:
		seen[k] = clampf(Vector3(eye[k][0], eye[k][1], eye[k][2]).dot(rgb), 0.0, 1.0)
	var f := func(v: float) -> float: return pow(v, 1.0 / 3.0) if v > 0.008856 else 7.787 * v + 16.0 / 116.0
	var x: float = f.call(seen.dot(Vector3(0.4124, 0.3576, 0.1805)) / 0.95047)
	var y: float = f.call(seen.dot(Vector3(0.2126, 0.7152, 0.0722)))
	var z: float = f.call(seen.dot(Vector3(0.0193, 0.1192, 0.9505)) / 1.08883)
	return Vector3(116.0 * y - 16.0, 500.0 * (x - y), 200.0 * (y - z))

func _least(colors: Array, eye: Array) -> float:
	var least := INF
	for i in colors.size():
		for j in range(i + 1, colors.size()):
			least = minf(least, _lab(colors[i], eye).distance_to(_lab(colors[j], eye)))
	return least

func test_renkler_renk_koru_gozde_ayrilir() -> void:
	for eye: String in EYES:
		for pair: Array in [[Legible.COLORS, ItemText.COLORS, 25.0], [Legible.INKS, ItemText.INKS, 12.0]]:
			var now := _least(RANKS.map(func(r: String) -> Color: return pair[0][r]), EYES[eye])
			var old := _least(RANKS.map(func(r: String) -> Color: return pair[1][r]), EYES[eye])
			t.check(now >= pair[2] and now > old, "%s: nadirlik renkleri karışıyor (en yakın çift %.1f, kapalıyken %.1f)" % [eye, now, old])
		t.check(_least([Legible.GOOD, Legible.BAD], EYES[eye]) > 40.0 and _least([Legible.GOOD_INK, Legible.BAD_INK], EYES[eye]) > 40.0, "%s: kazanç ile kayıp karışıyor" % eye)

## Eski ayar dosyasında yeni ayarlar yoktur; JSON sayıları kesirli okunur.
func test_eski_ayar_dosyasi_acilir() -> void:
	var before: Dictionary = Settings.values.duplicate(true)
	var disk := FileAccess.get_file_as_string(Settings.PATH) if FileAccess.file_exists(Settings.PATH) else ""
	_disk(JSON.stringify({"muzik": 0.3, "sarsinti": false}))
	Settings.restore()
	t.check(is_equal_approx(Settings.values["muzik"], 0.3) and Settings.values["yazi"] == 0.0 and Settings.values["renk_yardimi"] == false, "eski dosya açılmalı, yeni ayarlar kapalı başlamalı")
	t.check(Legible.zoom == 1.0 and not Legible.marks, "eski oyuncunun ekranı değişmemeli")
	Settings.change("yazi", 2.0)
	Settings.change("renk_yardimi", true)
	Settings.values["yazi"] = 0.0
	Settings.values["renk_yardimi"] = false
	Settings.restore()
	t.check(Settings.values["yazi"] == 2.0 and Settings.values["renk_yardimi"] == true and Legible.zoom == 1.3 and Legible.marks, "yazılan ayar geri okunmalı")
	_disk(JSON.stringify({"yazi": 99, "renk_yardimi": "evet"}))
	Settings.values["renk_yardimi"] = false
	Settings.restore()
	t.check(Legible.zoom == 1.3 and not Legible.marks, "bozuk değer sınırda kalmalı")
	Settings.values = before
	if disk == "":
		DirAccess.remove_absolute(Settings.PATH)
	else:
		_disk(disk)
	Settings.apply()

func _disk(text: String) -> void:
	var file := FileAccess.open(Settings.PATH, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func test_yazi_buyur_ama_tasmaz() -> void:
	Legible.apply(2.0, false)
	t.check(Kit.px(20) == 26 and Kit.px(48) == 48 and Kit.base(20) == 20, "gövde büyür, iri başlık durur")
	Kit.phone = true
	t.check(Kit.px(13) == 31, "telefonda tabanın üstüne büyür")
	Kit.phone = false
	t.check(Kit.low(18, 23, 24.0) >= 18 and Kit.low(18, 23, 1.0) == 18, "tavan normal boyun altına indirmez")
	Settings.apply()

func test_isaret_ve_sozcuk() -> void:
	var rare := {"item": "ITM_004", "nadirlik": "nadir", "ekler": [], "tanimli": true}
	Legible.apply(0.0, false)
	t.check(ItemText.rank_word(rare) == "" and not ItemText.change_text("hiz", 0.05, true).begins_with("▲"), "kapalıyken yazılar eskisi gibi")
	t.check(ItemText.color(rare) == ItemText.COLORS["nadir"], "kapalıyken renk eskisi gibi")
	Legible.apply(0.0, true)
	t.check(ItemText.rank_word(rare) == "Rare" and ItemText.named(rare).ends_with(" · Rare"), "nadirlik sözcükle de yazar")
	t.check(ItemText.rank_word({"item": "ITM_004", "nadirlik": "siradan", "tanimli": true}) == "", "sıradan eşyada sözcük yok")
	# Kısalan bekleme eksi yazar ama iyidir: ok yönü iyiyi söyler.
	t.check(ItemText.change_text("bekleme", -0.05, true).begins_with("▲") and ItemText.change_text("hiz", -0.05, false).begins_with("▼"), "ok iyiyi ve kötüyü söyler")
	var mat := Legible.ground((load("res://game/scripts/map/air.gd") as GDScript).shader("leke"))
	t.check(mat.get_shader_parameter("yardim") == 1.0, "kip açıkken kurulan yer işareti taranır")
	Legible.apply(0.0, false)
	t.check(mat.get_shader_parameter("yardim") == 0.0, "kip kapanınca yer işareti hemen döner")
	Settings.apply()

## En büyük yazıda da hiçbir ekranda taşma, kesilme ve çakışma yok.
func test_duzen_en_buyuk_yazi() -> void:
	for extra: Array in [["hepsi", "dokun", "1280x720,960x720", "yazi=2", "renk=1"], ["hepsi", "fare", "1280x720", "yazi=2", "renk=1"]]:
		var said := _walk(extra)
		t.check(said.contains("SONUC: 0"), "%s: " % extra[1] + "\n".join(Array(said.split("\n")).filter(func(l: String) -> bool: return l.contains("  - ") or l.contains("SCRIPT ERROR") or l.contains("SONUC"))))

## Fark göze görünür: gövde yazısı bu ekranlarda en az onda bir büyür (satıcının uzun satırları sığmak için daha az).
func test_yazi_farki_gorunur() -> void:
	var list := "hud,canta,karakter,satici,mektup,yetenek2,soz"
	var sizes := [{}, {}]
	for k in 2:
		for line in _walk([list, "fare", "1280x720", "olcu", "yazi=%d" % (k * 2)]).split("\n"):
			if line.begins_with("OLCU "):
				sizes[k][line.get_slice(" ", 1)] = float(line.get_slice(" ", 2))
	t.check(sizes[0].size() == 7, "ölçü okunmadı")
	for what: String in sizes[0]:
		t.check(float(sizes[1].get(what, 0.0)) >= sizes[0][what] * 1.1, "%s: en büyük yazı %.1f, normali %.1f" % [what, sizes[1].get(what, 0.0), sizes[0][what]])

func _walk(extra: Array) -> String:
	var home := OS.get_environment("XDG_DATA_HOME")
	var temp := OS.get_temp_dir().path_join("okunur_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(temp)
	OS.set_environment("XDG_DATA_HOME", temp)
	var out: Array = []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--fixed-fps", "60", "--quit-after", "30000", "--script", "tests/ekran_duzen.gd", "--"] + extra, out, true)
	OS.set_environment("XDG_DATA_HOME", home)
	OS.execute("rm", ["-rf", temp])
	return String(out[0]) if not out.is_empty() else ""
