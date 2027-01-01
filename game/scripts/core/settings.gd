extends RefCounted
## Oyuncu ayarları (user://settings.json): ses, sarsıntı, tam ekran, görüntü, tuşlar, okunurluk.

const Legible := preload("res://game/scripts/ui/legible.gd")
const PATH := "user://settings.json"
const LANGUAGE := "en" ## Oyunun tek dili (K-22); aygıtın diline bakılmaz, eski kayıttaki `language` ve `dil` ayarı okunmaz.

static var values := {"muzik": 0.7, "efekt": 0.8, "sarsinti": true, "tam_ekran": true, "kalite": -1.0, "oto_kalite": -1.0, "cozunurluk": 1.0, "grafik": {}, "tuslar": {}, "yazi": 0.0, "renk_yardimi": false}

const RANGE := {"muzik": [0.0, 1.0], "efekt": [0.0, 1.0], "kalite": [-1.0, 3.0], "oto_kalite": [-1.0, 2.0], "cozunurluk": [0.5, 1.5], "yazi": [0.0, 2.0]} ## Dosyada bunun dışında kalan sayı içeri çekilir.

static var as_phone := false ## Sınama: telefon tarayıcısı gibi davran.

static func restore() -> void:
	if FileAccess.file_exists(PATH):
		var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if saved is Dictionary:
			for key: String in values:
				if saved.has(key) and typeof(saved[key]) == typeof(values[key]):
					values[key] = clampf(saved[key], RANGE[key][0], RANGE[key][1]) if RANGE.has(key) else saved[key]
			for action: String in values["tuslar"].keys():
				if not (values["tuslar"][action] is float and values["tuslar"][action] > 0.0):
					values["tuslar"].erase(action)
			values["grafik"] = load("res://game/scripts/core/graphics.gd").clean(values["grafik"])
	# Tarayıcı tam ekranı yalnız bir dokunuşla açar.
	if OS.has_feature("web") and not on_phone():
		values["tam_ekran"] = false
	apply()

## 0 düşük, 1 orta, 2 yüksek (Ultra da 2'dir; farkı core/graphics.gd'nin seçenekleridir). Seçilmediyse aygıta göre (core/device.gd, açılışta); yavaşsa kendiliğinden iner ve sonraki açılışta oradan başlar (`oto_kalite`).
static func quality() -> int:
	if values["kalite"] >= 0.0:
		return mini(int(values["kalite"]), 2)
	var auto: int = load("res://game/scripts/fx/auto_quality.gd").level
	return auto if auto >= 0 else (2 if OS.has_feature("pc") else 1)

## Penceresi olan aygıt (bilgisayar, bilgisayar tarayıcısı).
static func has_window() -> bool:
	return not as_phone and (OS.has_feature("pc") or OS.has_feature("web") and not OS.has_feature("web_android") and not OS.has_feature("web_ios"))

## Telefon tarayıcısı: adres çubuğu ekranın yedide birini yer. Tam ekranı sayfa açar (tools/web/kabuk.html: diyarTam), yalnız dokunuşla.
static func on_phone() -> bool:
	return as_phone or OS.has_feature("web_android")

static func is_full() -> bool:
	if OS.has_feature("web_android"):
		return str(JavaScriptBridge.eval("document.fullscreenElement ? 'evet' : 'hayir'", true)) == "evet"
	return values["tam_ekran"]

static func fill_screen() -> void:
	if OS.has_feature("web_android") and is_full() != values["tam_ekran"]:
		JavaScriptBridge.eval("window.diyarTam && window.diyarTam(%s)" % str(values["tam_ekran"]), true)

static func change(key: String, value: Variant) -> void:
	values[key] = value
	# Önce geçici dosya: yazarken kapanan oyun ayarları yarım bırakmasın.
	var file := FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if file:
		var ok := file.store_string(JSON.stringify(values))
		file.close()
		if ok:
			DirAccess.rename_absolute(PATH + ".tmp", PATH)
	if key == "tam_ekran":
		fill_screen()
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
	Legible.apply(values["yazi"], values["renk_yardimi"])
	TranslationServer.set_locale(LANGUAGE)
