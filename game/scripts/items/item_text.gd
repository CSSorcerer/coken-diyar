extends RefCounted
## Eşya adı, rengi ve özellik satırları.

const COLORS := {"siradan": Color(0.92, 0.92, 0.92), "buyulu": Color(0.45, 0.62, 1.0), "nadir": Color(1.0, 0.88, 0.3), "benzersiz": Color(0.85, 0.65, 0.3)}
const FLAT := ["savunma", "silah_hasari"] ## Yüzde değil, düz sayı.

static func title(item: Dictionary) -> String:
	return TranslationServer.translate(String(item["item"]) + "_NAME")

static func color(item: Dictionary) -> Color:
	return COLORS[item["nadirlik"]]

static func lines(item: Dictionary, inventory: RefCounted) -> String:
	if not item["tanimli"]:
		return TranslationServer.translate("UI_UNKNOWN")
	var out := PackedStringArray()
	var values: Dictionary = inventory.stats_of(item)
	for stat: String in values:
		var label := String(TranslationServer.translate("UI_STAT_" + stat.to_upper()))
		if FLAT.has(stat):
			out.append("%s %+d" % [label, roundi(values[stat])])
		else:
			out.append("%s %+d%%" % [label, roundi(values[stat] * 100.0)])
	return "\n".join(out)
