extends RefCounted
## Grafik ayarları (core/graphics.gd, data/grafik.json) ve kabartmalı ayak izleri (fx/footprints.gd).

const Graphics := preload("res://game/scripts/core/graphics.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const AutoQuality := preload("res://game/scripts/fx/auto_quality.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Theme_ := preload("res://game/scripts/map/theme.gd")

var t: SceneTree

func _with(preset: float, chosen: Dictionary, work: Callable) -> void:
	var old := Settings.values.duplicate(true)
	Settings.values["kalite"] = preset
	Settings.values["grafik"] = chosen
	work.call()
	Settings.values["kalite"] = old["kalite"]
	Settings.values["grafik"] = old["grafik"]
	Settings.values["cozunurluk"] = old["cozunurluk"]

func test_veri_tam() -> void:
	var words := FileAccess.get_file_as_string("res://localization/metin.csv")
	for key: String in Graphics.data()["secenek"]:
		var row: Dictionary = Graphics.row(key)
		var count: int = row["secim"].size()
		t.check(row["sayfa"] in Graphics.data()["sayfa"], key + ": sayfası yok")
		t.check(row.has("onayar") != row.has("ilk"), key + ": ya hazır ayar ya ilk değer")
		t.check(row.get("deger", row["secim"]).size() == count, key + ": seçim ile sayı eşit değil")
		if row.has("onayar"):
			t.check(row["onayar"].size() == 4 and row["onayar"].all(func(n: float) -> bool: return n >= 0 and n < count), key + ": hazır ayar aralık dışı")
		for id: String in [row["ad"], row["ad"] + "_NOTE"] + row["secim"].filter(func(c: String) -> bool: return c.begins_with("UI_")):
			t.check(words.contains("\n" + id + ","), id + " yazısı yok")
	for look: String in Theme_.all():
		var print_: Dictionary = Graphics.of_look("iz", look)
		t.check(Color.html_is_valid(print_["ic"]) and Color.html_is_valid(print_["kenar"]) and print_["derin"] > 0.0, look + ": iz satırı bozuk")

func test_hazir_ayar() -> void:
	_with(0.0, {}, func() -> void: # En hafif: pahalı hiçbir iş açık değil.
		for key: String in ["golge", "fener_golge", "ao", "parlama", "hacim", "yansima", "kenar", "keskin", "odak", "hareket", "gren", "sapma"]:
			t.check(Graphics.level(key) == 0, "Low'da açık: " + key)
		t.check(not Graphics.custom(), "el sürülmemiş ayar Custom olmaz"))
	_with(3.0, {}, func() -> void:
		t.check(Settings.quality() == 2 and Graphics.preset() == 3 and Graphics.level("golge") == 4, "Ultra"))
	_with(1.0, {"golge": 0.0, "parlaklik": 5.0}, func() -> void:
		t.check(Graphics.level("golge") == 0 and is_equal_approx(Graphics.moon_share(), 0.75) and Graphics.custom(), "elle seçilen hazır ayarın üstündedir"))
	_with(1.0, {"parlaklik": 5.0}, func() -> void:
		t.check(not Graphics.custom() and is_equal_approx(Graphics.value("parlaklik"), 1.2), "parlaklık hazır ayarı bozmaz"))

## Oyuncunun koyduğu 30 kare sınırı "aygıt yavaş" sayılıp görüntüyü düşürmesin; gerçekten yavaşsa düşürsün.
func test_kare_siniri_yavaslik_degil() -> void:
	var old := Engine.max_fps
	Engine.max_fps = 30
	t.check(not AutoQuality.slow(1.0 / 30.0) and AutoQuality.slow(1.0 / 20.0), "30 sınırında 30 kare yavaş değil, 20 kare yavaştır")
	Engine.max_fps = 0
	t.check(AutoQuality.slow(1.0 / 30.0) and not AutoQuality.slow(1.0 / 60.0), "sınırsızken 30 kare yavaştır")
	Engine.max_fps = old

func test_ayak_izi() -> void:
	var limits := {"iz": [40, 90, 170], "anlik": [10, 10, 10], "ucan": [10, 10, 10]}
	_with(2.0, {"iz": 2.0}, func() -> void: # Detailed
		var pool := Sprites.new()
		pool.setup(limits, 2, 10)
		pool.prints.enter("mezarlik")
		pool.walking = true
		for n in 200:
			pool.mark(Sprites.HOOF, Vector3(n * 0.1, 0, 0), 0.4, 5.0, Color(0, 0, 0, 0.6))
		t.check(pool.prints.count() == 160 and pool._next_ground == 0, "izler havuzda kalmalı, düz leke basılmamalı: %d" % pool.prints.count())
		pool.lose(Vector3(19.0, 0, 0), 0.55)
		t.check(pool.prints.count() == 149 or pool.prints.count() == 150, "düşen karonun izi gitmeli: %d" % pool.prints.count())
		pool.walking = false
		pool.mark(Sprites.SOLE, Vector3.ZERO, 0.4, 5.0, Color.WHITE)
		t.check(pool._next_ground == 1, "hikâyenin izi ayardan etkilenmez")
		pool.clear()
		t.check(pool.prints.count() == 0, "bölge değişince iz kalmaz")
		pool.free())
	_with(2.0, {"iz": 0.0}, func() -> void:
		var pool := Sprites.new()
		pool.setup(limits, 2, 10)
		pool.walking = true
		pool.mark(Sprites.SOLE, Vector3.ZERO, 0.4, 5.0, Color.WHITE)
		t.check(pool._next_ground == 0 and pool.prints.count() == 0, "Off: iz yok")
		pool.free())
