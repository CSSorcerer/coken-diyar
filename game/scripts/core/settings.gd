extends RefCounted
## Oyuncu ayarları (user://settings.json): ses, dil, sarsıntı.

const PATH := "user://settings.json"

static var values := {"muzik": 0.7, "efekt": 0.8, "dil": "", "sarsinti": true}

static func restore() -> void:
	if FileAccess.file_exists(PATH):
		var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if saved is Dictionary:
			for key: String in values:
				if saved.has(key) and typeof(saved[key]) == typeof(values[key]):
					values[key] = saved[key]
	apply()

static func change(key: String, value: Variant) -> void:
	values[key] = value
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(values))
	apply()

static func apply() -> void:
	for pair: Array in [["Muzik", "muzik"], ["Efekt", "efekt"]]:
		var bus := AudioServer.get_bus_index(pair[0])
		if bus >= 0:
			AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(values[pair[1]], 0.0001)))
			AudioServer.set_bus_mute(bus, values[pair[1]] <= 0.0)
	if values["dil"] != "":
		TranslationServer.set_locale(values["dil"])
