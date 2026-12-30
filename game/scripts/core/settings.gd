extends RefCounted
## Oyuncu ayarları (user://settings.json): ses, dil, sarsıntı, tam ekran, görüntü, tuşlar.

const PATH := "user://settings.json"
const LANGUAGES := ["en", "tr"] ## Asıl dil İngilizce; aygıtın diline bakılmaz. Eski "dil" ayarı okunmaz.

static var values := {"muzik": 0.7, "efekt": 0.8, "language": "en", "sarsinti": true, "tam_ekran": true, "kalite": -1.0, "oto_kalite": -1.0, "cozunurluk": 1.0, "tuslar": {}}

static func restore() -> void:
	if FileAccess.file_exists(PATH):
		var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if saved is Dictionary:
			for key: String in values:
				if saved.has(key) and typeof(saved[key]) == typeof(values[key]):
					values[key] = saved[key]
	# Tarayıcı tam ekranı yalnız bir dokunuşla açar.
	if OS.has_feature("web"):
		values["tam_ekran"] = false
	apply()

## 0 düşük, 1 orta, 2 yüksek. Seçilmediyse aygıta göre (core/device.gd, açılışta); yavaşsa kendiliğinden iner ve sonraki açılışta oradan başlar (`oto_kalite`).
static func quality() -> int:
	if values["kalite"] >= 0.0:
		return int(values["kalite"])
	var auto: int = load("res://game/scripts/fx/auto_quality.gd").level
	return auto if auto >= 0 else (2 if OS.has_feature("pc") else 1)

## Penceresi olan aygıt (bilgisayar, bilgisayar tarayıcısı).
static func has_window() -> bool:
	return OS.has_feature("pc") or (OS.has_feature("web") and not OS.has_feature("web_android") and not OS.has_feature("web_ios"))

static func change(key: String, value: Variant) -> void:
	values[key] = value
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(values))
	apply()

static func apply() -> void:
	if has_window():
		var goal := DisplayServer.WINDOW_MODE_FULLSCREEN if values["tam_ekran"] else DisplayServer.WINDOW_MODE_WINDOWED
		var full: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		if full != values["tam_ekran"]:
			DisplayServer.window_set_mode(goal)
	for pair: Array in [["Muzik", "muzik"], ["Efekt", "efekt"]]:
		var bus := AudioServer.get_bus_index(pair[0])
		if bus >= 0:
			AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(values[pair[1]], 0.0001)))
			AudioServer.set_bus_mute(bus, values[pair[1]] <= 0.0)
	TranslationServer.set_locale(values["language"] if values["language"] in LANGUAGES else "en")
