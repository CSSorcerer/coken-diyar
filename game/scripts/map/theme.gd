extends RefCounted
## Bölge görünümleri (data/gorunum.json): takım, gök, sis, ışık, hava. Renkler onaltılık yazılır.

const PATH := "res://data/gorunum.json"

static var _all := {}

static func all() -> Dictionary:
	if _all.is_empty():
		_all = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return _all

static func of(id: String) -> Dictionary:
	return all()[id]
