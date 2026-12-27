extends RefCounted
## Canavardaki etkiler (GDD 05): yanık, zehir, üşüme, çarpılma, donma. Her canavarın `ail` sözlüğünde durur:
## {"ates": [kalan, sn başı hasar], "zehir": [...], "buz": kalan, "isik": kalan, "don": kalan, "solgun": oran}.

const TICK := 0.5 ## Yanık ve zehir bu aralıkla can götürür.

## Yürüme hızı çarpanı. Boss donmaz, yarı üşür.
static func pace(ail: Dictionary, cfg: Dictionary, boss := false) -> float:
	if ail.is_empty():
		return 1.0
	if ail.has("don") and not boss:
		return 0.0
	var slow := maxf(float(cfg["buz_yavas"]) if ail.has("buz") else 0.0, float(ail.get("solgun", 0.0)))
	return 1.0 - slow * (0.5 if boss else 1.0)

## Çarpılmış canavar her darbeden daha çok alır.
static func weakness(ail: Dictionary, cfg: Dictionary) -> float:
	return 1.0 + float(cfg["isik_zayiflik"]) if ail.has("isik") else 1.0

## `dealt`: o öğeden geçen hasar. Yeni yanık eskisinden kuvvetliyse onun yerine geçer, süre hep yenilenir.
static func apply(ail: Dictionary, element: String, dealt: float, cfg: Dictionary) -> void:
	if dealt <= 0.0:
		return
	match element:
		"ates", "zehir":
			var time := float(cfg[element + "_sure"])
			var per_second := dealt * float(cfg[element + "_pay"]) / time
			var old: Array = ail.get(element, [0.0, 0.0])
			ail[element] = [time, maxf(per_second, old[1])]
		"buz", "isik":
			ail[element] = float(cfg[element + "_sure"])

static func freeze(ail: Dictionary, time: float) -> void:
	ail["don"] = maxf(float(ail.get("don", 0.0)), time)

## Süreleri düşürür; `burn` ise yanık ve zehir can götürür. Götürülen canı döndürür.
static func step(ail: Dictionary, delta: float, burn: bool) -> float:
	var lost := 0.0
	for key: String in ail.keys():
		if key in ["ates", "zehir"]:
			ail[key][0] -= delta
			if burn:
				lost += float(ail[key][1]) * TICK
			if ail[key][0] <= 0.0:
				ail.erase(key)
		elif key != "solgun":
			ail[key] -= delta
			if ail[key] <= 0.0:
				ail.erase(key)
	return lost

## Baskın etkinin rengi (çizim); yoksa beyaz.
static func tint(ail: Dictionary) -> Color:
	if ail.has("don"):
		return Color(2.4, 4.6, 7.0)
	if ail.has("ates"):
		return Color(4.2, 1.7, 0.7)
	if ail.has("zehir"):
		return Color(1.1, 2.9, 0.7)
	if ail.has("buz"):
		return Color(1.1, 1.9, 2.9)
	if ail.has("isik"):
		return Color(3.0, 2.8, 1.2)
	return Color.WHITE
