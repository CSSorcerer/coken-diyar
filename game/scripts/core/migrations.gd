extends RefCounted
## Kayıt biçimini yeni sürüme çevirir (GDD 11). Her adım bir sürüm ilerletir; örnekler tests/kayitlar/vN.json.

const VERSION := 2

static func upgrade(data: Dictionary) -> Dictionary:
	var out := data
	if int(out.get("save_version", 1)) < 2:
		out = _to_2(out)
	return out

## v1: tek kahraman, sandık onun içinde. v2: birden çok kahraman, sandık ortak.
static func _to_2(old: Dictionary) -> Dictionary:
	var hero: Dictionary = (old["kahraman"] as Dictionary).duplicate(true)
	var stash: Array = hero.get("sandik", [])
	hero.erase("sandik")
	hero["no"] = 1
	hero["ad"] = "Courier"
	return {"save_version": 2, "game_version": old.get("game_version", ""), "secili": 1, "sonraki": 2, "kahramanlar": [hero], "sandik": stash}
