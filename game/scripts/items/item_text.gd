extends RefCounted
## Eşya adı, rengi ve özellik satırları.

const COLORS := {"siradan": Color(0.92, 0.92, 0.92), "buyulu": Color(0.45, 0.62, 1.0), "nadir": Color(1.0, 0.88, 0.3), "set": Color(0.35, 0.9, 0.45), "benzersiz": Color(0.9, 0.62, 0.2)}
const FLAT := ["savunma", "silah_hasari"] ## Yüzde değil, düz sayı.

static func title(item: Dictionary) -> String:
	return TranslationServer.translate(String(item["item"]) + "_NAME")

static func color(item: Dictionary) -> Color:
	return COLORS[item["nadirlik"]]

static func lines(item: Dictionary, inventory: RefCounted) -> String:
	if not item["tanimli"]:
		return TranslationServer.translate("UI_UNKNOWN")
	var out := _rows(inventory.stats_of(item))
	var set_id: String = inventory.items[item["item"]].get("set", "")
	if inventory.sets.has(set_id):
		var data: Dictionary = inventory.sets[set_id]
		out.append("%s (%d/%d)" % [TranslationServer.translate(set_id + "_NAME"), inventory.worn_pieces(set_id), data["parcalar"].size()])
		for need: String in data["bonus"]:
			out.append("%s %s: %s" % [need, TranslationServer.translate("UI_SET_PIECES"), ", ".join(_rows(data["bonus"][need]))])
	return "\n".join(out)

static func _rows(values: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for stat: String in values:
		var label := String(TranslationServer.translate("UI_STAT_" + stat.to_upper()))
		if FLAT.has(stat):
			out.append("%s %+d" % [label, roundi(values[stat])])
		else:
			out.append("%s %+d%%" % [label, roundi(values[stat] * 100.0)])
	return out
