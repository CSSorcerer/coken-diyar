extends RefCounted
## Eşya adı, rengi, özellik satırları ve karşılaştırma. Ekranlar yazıyı yalnız buradan alır.

const Legible := preload("res://game/scripts/ui/legible.gd")
const Sockets := preload("res://game/scripts/items/sockets.gd")
const Lock := preload("res://game/scripts/items/item_lock.gd")
const COLORS := {"siradan": Color(0.92, 0.92, 0.92), "buyulu": Color(0.45, 0.62, 1.0), "nadir": Color(1.0, 0.88, 0.3), "set": Color(0.35, 0.9, 0.45), "benzersiz": Color(0.9, 0.62, 0.2),
	"tas": Color(0.78, 0.55, 0.95), "run": Color(0.95, 0.72, 0.5)}
const INKS := {"siradan": Color("3a2a1c"), "buyulu": Color("1f3f96"), "nadir": Color("7a5200"), "set": Color("1c6130"), "benzersiz": Color("8a3a08"), "tas": Color("5a2a86"), "run": Color("8a4a1c")} ## Kâğıt üstünde.
const GOOD := Color(0.5, 0.95, 0.5)
const BAD := Color(1.0, 0.42, 0.36)
const GOOD_INK := Color("1c6130")
const BAD_INK := Color("8e1f1c")
const LORE := Color(0.72, 0.62, 0.46)
const FLAT := ["savunma", "silah_hasari", "ates_hasar", "buz_hasar", "isik_hasar", "zehir_hasar", "oldurme_can", "can_dolum", "koli_adet", "mermi_adet", "delme", "alindi", "cagri_adet"] ## Yüzde değil, düz sayı.
const LOWER_IS_BETTER := ["bekleme", "yetenek_bekleme"]

static func _t(key: String) -> String:
	return TranslationServer.translate(key)

## Sözün adı > nadirin iki sözcüklü adı > büyülünün ön ve son ekli adı > taban adı.
static func title(item: Dictionary) -> String:
	var base := _t(String(item["item"]) + "_NAME")
	if item.get("soz", "") != "":
		return _t(item["soz"])
	if not item["tanimli"]:
		return base
	if item.has("ad"):
		return "%s %s" % [_t("UI_RARE_A_%d" % int(item["ad"][0])), _t("UI_RARE_B_%d" % int(item["ad"][1]))]
	if item["nadirlik"] != "buyulu" or not item.has("seviye"):
		return base
	# İngilizcede "of ..." sona gelir; Türkçede ekin iki türü de öndedir.
	var before := ""
	var after := ""
	for rolled: Array in item["ekler"]:
		var word := _t(String(rolled[0]) + "_NAME")
		if word.begins_with("of "):
			after = " " + word
		else:
			before += word + " "
	return before + base + after

## Çanta hücresine sığan ad: ekler yazılmaz.
static func short(item: Dictionary) -> String:
	return _t(String(item["item"]) + "_NAME")

static func rank(item: Dictionary) -> String:
	return "benzersiz" if item.get("soz", "") != "" else item["nadirlik"]

## Nadirliğin rengi (karanlıkta) ve mürekkebi (kâğıtta); renk körlüğü kipinde ayrılan renkler.
static func tone(of: String) -> Color:
	return Legible.COLORS[of] if Legible.marks else COLORS[of]

static func stain(of: String) -> Color:
	return Legible.INKS[of] if Legible.marks else INKS[of]

## Kazanç ve kayıp: kâğıtta (`paper`) koyusu.
static func verdict(good: bool, paper := false) -> Color:
	if paper:
		return (Legible.GOOD_INK if good else Legible.BAD_INK) if Legible.marks else (GOOD_INK if good else BAD_INK)
	return (Legible.GOOD if good else Legible.BAD) if Legible.marks else (GOOD if good else BAD)

## Renk körlüğü kipinde nadirliğin sözcüğü; kapalıyken ve sıradan eşyada boş.
static func rank_word(item: Dictionary) -> String:
	return _t("UI_RANK_" + rank(item).to_upper()) if Legible.marks and rank(item) not in ["siradan", "tas", "run"] else ""

## Yanında başka yazı olmayan yerde ad: "Grim Band · Rare".
static func named(item: Dictionary) -> String:
	return title(item) if rank_word(item) == "" else "%s · %s" % [title(item), rank_word(item)]

static func color(item: Dictionary) -> Color:
	return tone(rank(item))

## Taban türü, kalite ve yuva: "Exceptional · Weapon". Adı değişen eşyada taban adı da yazar; kilitliyse başta söylenir.
static func kind_line(item: Dictionary, inventory: RefCounted) -> String:
	var data: Dictionary = inventory.items[item["item"]]
	var out := PackedStringArray()
	if Lock.on(item):
		out.append(_t("UI_LOCKED"))
	if rank_word(item) != "":
		out.append(rank_word(item))
	if data.get("kalite", "normal") != "normal":
		out.append(_t("UI_QUALITY_" + String(data["kalite"]).to_upper()))
	out.append(_t("UI_SLOT_" + String(data["yuva"]).to_upper()))
	var base := _t(String(item["item"]) + "_NAME")
	if title(item) != base:
		out.append(base)
	return " · ".join(out)

static func lore(item: Dictionary) -> String:
	var key := String(item["item"]) + "_LORE"
	return _t(key) if item["tanimli"] and _t(key) != key else ""

## Kâğıt üstünde okunan koyu hâli.
static func ink(item: Dictionary) -> Color:
	return stain(rank(item))

static func lines(item: Dictionary, inventory: RefCounted) -> String:
	if not item["tanimli"]:
		return _t("UI_UNKNOWN")
	var data: Dictionary = inventory.items[item["item"]]
	if data.has("yuvada"):
		var level: int = inventory.gem_level(item["item"])
		return "\n".join(gem_lines(data) + PackedStringArray(["%s %d" % [_t("UI_NEEDS_LEVEL"), level]] if level > 1 else []))
	var out := rows(inventory.stats_of(item))
	var at := int(item.get("seviye", 1))
	for effect: Dictionary in [inventory.Growth.effect(data.get("etki", {}), at), Sockets.word_of(item, inventory.items, inventory.words).get("etki", {})]:
		if not effect.is_empty():
			out.append(effect_line(effect).replace(". ", ".\n") if data.has("zorluk") else effect_line(effect)) # Uzun kural cümle cümle okunur.
	if data.has("zorluk"):
		out.append(_t("UI_FINAL_NOTICE"))
	if item.has("yuvalar"):
		out.append(socket_line(item))
	for need in needs(item, inventory):
		if not need["tamam"]:
			out.append(need["yazi"])
	var set_id: String = data.get("set", "")
	if inventory.sets.has(set_id):
		var set_data: Dictionary = inventory.sets[set_id]
		out.append("%s (%d/%d)" % [_t(set_id + "_NAME"), inventory.worn_pieces(set_id), set_data["parcalar"].size()])
		if inventory.worn_pieces(set_id) > 0:
			at = inventory.Growth.of_set(inventory, set_id)
		for need: String in set_data["bonus"]:
			var gifts := rows(inventory.Growth.apply(set_data["bonus"][need], at))
			if set_data.get("etki", {}).has(need):
				gifts.append(effect_line(inventory.Growth.effect(set_data["etki"][need], at)))
			out.append("%s %s: %s" % [need, _t("UI_SET_PIECES"), ", ".join(gifts)])
	return "\n".join(out)

## Şartlar: [{"yazi", "tamam"}]. Tutmayan şart `lines` içinde de yazar.
static func needs(item: Dictionary, inventory: RefCounted) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not item["tanimli"] or not inventory.items[item["item"]].has("temel"):
		return out
	var need: Dictionary = inventory.needs(item)
	var hero: RefCounted = inventory.wearer
	if need["seviye"] > 1:
		out.append({"yazi": "%s %d" % [_t("UI_NEEDS_LEVEL"), need["seviye"]], "tamam": hero == null or hero.level >= need["seviye"]})
	if need["guc"] > 0:
		out.append({"yazi": "%s %d" % [_t("UI_NEEDS_STRENGTH"), need["guc"]], "tamam": hero == null or int(hero.spent["guc"]) >= need["guc"]})
	var owner: String = inventory.ClassGear.owner_of(inventory.items[item["item"]])
	if owner != "" and inventory.class_id != "" and owner != inventory.class_id:
		out.append({"yazi": "%s: %s" % [_t("UI_NEEDS_CLASS"), _t(owner + "_NAME")], "tamam": false})
	return out

static func gem_lines(data: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for slot: String in data["yuvada"]:
		out.append("%s: %s" % [_t({"silah": "UI_SLOT_SILAH", "zirh": "UI_SLOT_ZIRH", "yan_el": "UI_SLOT_YAN_EL"}[slot]), ", ".join(rows(data["yuvada"][slot]))])
	return out

static func socket_line(item: Dictionary) -> String:
	var names := PackedStringArray()
	for gem: String in item["yuvalar"]:
		names.append(_t("UI_SOCKET_EMPTY") if gem == "" else _t(gem + "_NAME"))
	return "%s: %s" % [_t("UI_SOCKETS"), ", ".join(names)]

## Özel gücün sayılı anlatımı; metindeki {oran} gibi yerler veriden dolar.
static func effect_line(effect: Dictionary) -> String:
	var values := {}
	for key: String in effect:
		if key == "tur":
			continue
		var v := float(effect[key])
		values[key] = "%s%%" % String.num(v * 100.0, 1).trim_suffix(".0") if key in ["sans", "oran", "basamak", "esik", "yavas", "hiz", "pay", "ceza", "silinen"] or (key == "hasar" and v < 1.0) or (key == "can" and v < 1.0) else String.num(v, 1).trim_suffix(".0")
	return _t("UI_POWER_" + String(effect["tur"]).to_upper()).format(values)

static func value_text(stat: String, value: float) -> String:
	if stat == "can_dolum":
		return "%+.1f" % value
	return "%+d" % roundi(value) if FLAT.has(stat) else "%+d%%" % roundi(value * 100.0)

static func rows(values: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for stat: String in values:
		out.append("%s %s" % [_t("UI_STAT_" + stat.to_upper()), value_text(stat, values[stat])])
	return out

## Artı eksi yön söyler, iyi mi kötü mü söylemez (kısalan bekleme iyidir): renk körlüğü kipinde ok da çıkar.
static func change_text(stat: String, gap: float, good: bool) -> String:
	return "%s%s %s" % [("▲ " if good else "▼ ") if Legible.marks else "", _t("UI_STAT_" + stat.to_upper()), value_text(stat, gap)]

## Kuşanılana göre fark: [{"stat", "fark", "iyi", "yazi", "renk"}]. Kuşanılan yoksa hepsi kazançtır.
static func compare(item: Dictionary, worn: Dictionary, inventory: RefCounted) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not item["tanimli"] or not inventory.items[item["item"]].has("temel"):
		return out
	var mine: Dictionary = inventory.stats_of(item)
	var other: Dictionary = {} if worn.is_empty() or not worn["tanimli"] or not inventory.usable(worn) else inventory.stats_of(worn)
	var all := mine.duplicate()
	all.merge(other)
	for stat: String in all:
		var gap := float(mine.get(stat, 0.0)) - float(other.get(stat, 0.0))
		if absf(gap) < 0.005:
			continue
		var good := (gap < 0.0) == LOWER_IS_BETTER.has(stat)
		out.append({"stat": stat, "fark": gap, "iyi": good, "renk": verdict(good), "yazi": change_text(stat, gap, good)})
	return out

