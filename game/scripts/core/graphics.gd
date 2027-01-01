extends RefCounted
## Grafik ayarları (data/grafik.json): hazır ayar (Low, Medium, High, Ultra) her seçeneği belirler; oyuncunun tek tek seçtiği üstündür.
## Seçilenler `Settings.values["grafik"]` içinde durur: {anahtar: sıra}. Görüntüye fx/graphics_view.gd uygular, ekranı ui/graphics_screen.gd.

const Settings := preload("res://game/scripts/core/settings.gd")
const PATH := "res://data/grafik.json"

static var _data := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return _data

static func row(key: String) -> Dictionary:
	return data()["secenek"][key]

## 0 Low, 1 Medium, 2 High, 3 Ultra.
static func preset() -> int:
	return int(Settings.values["kalite"]) if Settings.values["kalite"] >= 0.0 else Settings.quality()

## Seçeneğin sırası: oyuncununki, yoksa hazır ayarınki ya da ilk değeri.
static func level(key: String) -> int:
	var chosen: Dictionary = Settings.values["grafik"]
	if chosen.has(key):
		return int(chosen[key])
	var one := row(key)
	return int(one["onayar"][preset()]) if one.has("onayar") else int(one["ilk"])

## Seçimin sayısı (`deger`); yoksa sırası.
static func value(key: String) -> Variant:
	var one := row(key)
	return one["deger"][level(key)] if one.has("deger") else level(key)

static func choose(key: String, at: int) -> void:
	var chosen: Dictionary = Settings.values["grafik"].duplicate()
	chosen[key] = float(clampi(at, 0, row(key)["secim"].size() - 1))
	Settings.change("grafik", chosen)

## Hazır ayar seçilince ona bağlı seçeneklerin elle seçilmişi bırakılır; ekran ve renk ayarları kalır. -1: aygıta göre.
static func take_preset(at: int) -> void:
	var kept := {}
	for key: String in Settings.values["grafik"]:
		if not row(key).has("onayar"):
			kept[key] = Settings.values["grafik"][key]
	Settings.values["grafik"] = kept
	Settings.change("kalite", float(at))

static func reset() -> void:
	Settings.values["grafik"] = {}
	Settings.values["cozunurluk"] = 1.0
	Settings.change("kalite", -1.0)

## Hazır ayardan ayrılan seçenek var mı?
static func custom() -> bool:
	return Settings.values["grafik"].keys().any(func(key: String) -> bool:
		return row(key).has("onayar") and int(Settings.values["grafik"][key]) != int(row(key)["onayar"][preset()]))

## Dosyadan okunan: tanınmayan anahtar ve aralık dışı sıra atılır.
static func clean(read: Dictionary) -> Dictionary:
	var out := {}
	for key: Variant in read:
		if data()["secenek"].has(key) and read[key] is float and read[key] >= 0.0 and read[key] < row(key)["secim"].size():
			out[key] = floorf(read[key])
	return out

## Bu aygıtta gösterilir mi?
static func offered(key: String) -> bool:
	match row(key).get("yer", ""):
		"bilgisayar":
			return OS.has_feature("pc") and not Settings.as_phone
		"pencere":
			return OS.has_feature("pc") and not Settings.as_phone and not Settings.values["tam_ekran"]
	return true

## Gölgeli ışık ayrı geçişte eklenir ve daha parlak çıkar; gece havası bozulmasın diye ayın gücü bu payla yazılır.
static func moon_share() -> float:
	return 0.75 if level("golge") == 0 else 0.24

## Bölgenin payı (`iz`, `su`); yazmayan bölgede "" satırı.
static func of_look(table: String, look: String) -> Variant:
	var all: Dictionary = data()[table]
	return all.get(look, all[""])
