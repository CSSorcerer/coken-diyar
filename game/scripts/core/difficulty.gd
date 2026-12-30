extends RefCounted
## Zorluk (GDD 19): koliyi teslim etmenin üç denemesi. `now` sahnedeki kahramanın denemesidir (main.gd yazar); sayılar `denge.json: zorluk`.
## Normal'de her çarpan 1, her ceza 0'dır: hiçbir çağıran Normal'i değiştirmez.
## Yeni deneme `finish(main)` ile açılır: 4. perdenin son sahnesi bunu çağırır; boss ölünce road.gd de çağırır, ikincisi boşa gider.

const Acts := preload("res://game/scripts/core/acts.gd")

static var now := "normal"
static var coin := 1.0 ## Bölgede altın çarpanı: bölgenin Normal gücü x zorluğun payı (`enter` yazar).
static var _rules := {}

static func rules() -> Dictionary:
	if _rules.is_empty():
		_rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["zorluk"]
	return _rules

static func order() -> Array:
	return rules()["siralama"]

## Sayılardan biri; zorlukta yazmıyorsa `otherwise`.
static func value(key: String, otherwise := 0.0, id := now) -> float:
	return float(rules()[id].get(key, otherwise))

## Bölge gücü: düz çarpan değil üslü eğri; böylece ilk perde kolay, son perde aşılmaz olmaz.
static func power(map: Dictionary) -> float:
	return (value("carpan", 1.0) * pow(float(map["guc"]), value("us", 1.0)) if now != "normal" else float(map["guc"])) * float(map.get("kat_guc", 1.0)) # kat_guc: oyun sonu katı (endgame/office_floor.gd).

static func damage_power(map: Dictionary) -> float:
	return Acts.damage_power(map) * pow(float(map.get("kat_guc", 1.0)), float(rules()["hasar_us"])) if now == "normal" else pow(power(map), float(rules()["hasar_us"])) * value("hasar_kat", 1.0)

## Bölge kurulurken: sürünün ve ganimetin gücü. `again`: bu boss bu denemede daha önce kesildi mi.
static func enter(main: Node3D, map: Dictionary) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	swarm.power = power(map)
	swarm.damage_power = damage_power(map)
	coin = float(map["guc"]) * float(map.get("kat_guc", 1.0)) * loot_factor("altin")
	main.loot.gold_scale = coin / swarm.power # Canavarın tecrübesinde bölge gücü zaten var.
	main.loot.boss_sure = value("boss_tekrar", 1.0) if main.hero.journey.bosses.has(map.get("boss", "")) else 1.0

static func loot_factor(kind: String) -> float:
	return float(rules()["ganimet"].get(now, {}).get(kind, 1.0))

## Bölgenin Normal'deki eşya seviyesi zorluğun aralığına aynı oranla taşınır.
static func item_level(plain: int) -> int:
	if now == "normal":
		return plain
	var from: Array = rules()["normal"]["esya_seviyesi"]
	var to: Array = rules()[now]["esya_seviyesi"]
	return roundi(remap(clampf(plain, from[0], from[1]), from[0], from[1], to[0], to[1]))

## Bu özellik bu denemede çıkar mı? (1 her zaman, 2 Kâbus'tan, 3 Cehennem'den)
static func allows(gift: String) -> bool:
	return int(rules()["nitelikler"].get(gift, 1)) <= order().find(now) + 1

## Boss'un hamle araları kısalır, canı `boss_can` ile süreye, darbesi `boss_hasar` ile düz zırha uydurulur (bölgenin `dayanim`ı Normal içindir); verisi olduğu gibi durur, sahneye kopyası gider.
static func quicken(bosses: Dictionary) -> Dictionary:
	var wait := value("boss_bekleme", 1.0)
	var life := value("boss_can", 1.0)
	var force := value("boss_hasar", 1.0)
	if wait == 1.0 and life == 1.0 and force == 1.0:
		return bosses
	var own: Dictionary = rules()[now].get("boss_perde", {}) # Sonraki perdelerde yetenekler çok güçlenir, darbe zırhı geçer: boss'un kendi çarpanı.
	var out := {}
	for id: String in bosses:
		out[id] = bosses[id].duplicate()
		out[id]["can"] = float(out[id]["can"]) * float(own.get(id, {}).get("can", life))
		out[id]["hasar"] = float(out[id].get("hasar", 0.0)) * float(own.get(id, {}).get("hasar", force))
		for key: String in ["darbe_bekleme", "hamle_ara"]:
			if out[id].has(key):
				out[id][key] = (out[id][key] as Array).map(func(v: float) -> float: return v * wait)
	return out

# --- Açılış ---

## `id`den sonraki deneme; sonuncuysa "".
static func next_of(id: String) -> String:
	var n := order().find(id) + 1
	return order()[n] if n < order().size() else ""

## Kahraman şu anki denemesini bitirdi: sıradaki açılır. Açılanın kimliği döner; sıradaki yoksa ya da zaten açıksa "".
static func complete(hero: RefCounted) -> String:
	var next := next_of(hero.difficulty)
	if next == "" or hero.attempts.has(next):
		return ""
	hero.attempts.append(next)
	return next

## Son sahnenin çağıracağı tek satır: sıradaki denemeyi açar ve kaydeder.
static func finish(main: Node3D) -> String:
	var opened := complete(main.hero)
	if opened != "":
		main.save_game()
		main.town.say(main.tr("UI_DIFF_OPENED") % [main.tr(rules()[opened]["ad"]), main.tr(String(rules()[opened]["ad"]) + "_SUB")], 7.0)
	return opened

## Boss ölünce (road.gd): yeni denemeyi açan boss buysa.
static func boss_fell(main: Node3D, boss: String) -> void:
	var next := next_of(now)
	if next != "" and rules()[next]["acilis"]["boss"] == boss:
		finish(main)
