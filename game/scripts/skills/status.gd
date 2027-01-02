extends RefCounted
## Durum etkileri (GDD 04): yanma, yavaşlama, donma, zehir, sersemlik, korku, kanama, işaret, zayıflık, solgunluk, bağlanma.
## Eşyanın öğeleri de buradan işler (combat/blows.gd): ateş yanik, zehir zehir, buz yavas, ışık zayif.
## Canavar da kahraman da aynı kuralı kullanır. Torba: etki -> {"left", "guc", "yigin"}. Sayılar `denge.json: etki`.

const TYPES := ["fiziksel", "isik", "ates", "buz", "zehir"] ## Hasar türleri.
const HOLDS := ["donma", "sersem", "bagli"] ## Yerinden kıpırdatmayanlar.
const SLOWS := ["yavas", "solgun"] ## Gücü hız kaybı olanlar: boss ve direnç süreyi değil gücü azaltır.
const BEAT := 0.5 ## Süreli hasar bu aralıkla işler.

static var _rules := {}

static func rules() -> Dictionary:
	if _rules.is_empty():
		_rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["etki"]
	return _rules

## Etkiyi ekler. `who`: "canavar", "boss" ya da "kahraman". Bağışıksa ya da etkisizse false.
## `owed`: süreye yayılacak toplam hasar (borç). Yığılmaz, üst üste eklenir ve ödenmeden silinmez; ötekilerin gücüne ve süresine dokunmaz.
## Yanma, zehir ve kanama yığılır; soğuk birikip dondurur; denetim etkileri ardından kısa bağışıklık bırakır.
static func apply(bag: Dictionary, kind: String, power: float, time: float, who := "canavar", resist := 0.0, owed := 0.0) -> bool:
	var rule: Dictionary = rules()[kind]
	var share: float = float(rule.get(who, 1.0)) * (1.0 - clampf(resist, 0.0, 1.0))
	if share <= 0.0 or time <= 0.0 or bag.has("_" + kind):
		return false
	if kind == "yavas" and bag.has("donma"):
		return false
	var now: Dictionary = bag.get(kind, {"left": 0.0, "guc": 0.0, "yigin": 0})
	if owed > 0.0:
		now["borc"] = float(now.get("borc", 0.0)) + owed * share
		now["borc_sn"] = minf(maxf(float(now.get("borc_sn", 0.0)), time), rule["sure"])
		if int(now["yigin"]) == 0:
			now["left"] = now["borc_sn"]
	elif rule.has("tur"): # Süreli hasar: her uygulama bir yığın, güç en yükseği.
		now["yigin"] = mini(int(now["yigin"]) + 1, int(rule["en_cok"]))
		now["guc"] = maxf(now["guc"], power * share)
		now["left"] = minf(maxf(now["left"] if int(now["yigin"]) > 1 else 0.0, time), rule["sure"])
	else:
		now["yigin"] = 1
		now["guc"] = minf(maxf(now["guc"], power * (share if kind in SLOWS else 1.0)), float(rule.get("tavan", 99.0)))
		now["left"] = minf(maxf(now["left"], time * (1.0 if kind in SLOWS else share)), rule["sure"])
	bag[kind] = now
	if kind == "yavas":
		now["soguk"] = float(now.get("soguk", 0.0)) + power * share
		if now["soguk"] >= float(rule["don_esik"]) and apply(bag, "donma", 1.0, rule["don_sure"], who, resist):
			bag.erase("yavas")
	return true

## Süreleri işletir. Dönen: bu adımda alınacak hasar, tür -> miktar (çoğu zaman boş).
static func tick(bag: Dictionary, delta: float, moving := false) -> Dictionary:
	var out := {}
	bag["_vur"] = float(bag.get("_vur", BEAT)) - delta
	var beats := 0 # Artan süre sonraki vuruşa taşınır: toplam, kare hızına bağlı kalmaz.
	while bag["_vur"] <= 0.0:
		bag["_vur"] += BEAT
		beats += 1
	var beat := beats > 0
	var busy := false
	for kind: String in bag.keys():
		if kind == "_vur":
			continue
		if kind[0] == "_":
			bag[kind] -= delta
			if bag[kind] <= 0.0:
				bag.erase(kind)
			else:
				busy = true
			continue
		busy = true
		var now: Dictionary = bag[kind]
		var rule: Dictionary = rules()[kind]
		var last: bool = now["left"] - delta <= 0.0001
		if rule.has("tur") and (beat or last): # Biten etki son vuruşunu da öder.
			var paid_for := BEAT * beats
			if last: # Son vuruştan beri geçen süre; etkinin bitişini aşan kısım sayılmaz.
				paid_for = maxf(paid_for + BEAT - float(bag["_vur"]) + minf(float(now["left"]) - delta, 0.0), 0.0)
			var amount: float = now["guc"] * now["yigin"] * paid_for
			if moving:
				amount *= float(rule.get("hareket", 1.0))
			out[rule["tur"]] = float(out.get(rule["tur"], 0.0)) + amount
		if now.has("borc"):
			now["borc_sn"] -= delta
			var paid: bool = now["borc_sn"] <= 0.0001
			if beat or paid:
				var part: float = now["borc"] if paid else now["borc"] * BEAT / (now["borc_sn"] + BEAT)
				out[rule["tur"]] = float(out.get(rule["tur"], 0.0)) + part
				now["borc"] -= part
			if paid:
				now.erase("borc")
				now.erase("borc_sn")
		now["left"] -= delta
		if last and now.has("borc"): # Yığınlar söndü, borç yanmayı sürdürür.
			now.merge({"guc": 0.0, "yigin": 0, "left": now["borc_sn"]}, true)
		elif last:
			end(bag, kind)
	if not busy:
		bag.clear()
	return out

static func end(bag: Dictionary, kind: String) -> void:
	bag.erase(kind)
	if rules()[kind].has("bagisik"):
		bag["_" + kind] = float(rules()[kind]["bagisik"])

## Yürüme hızı çarpanı.
static func pace(bag: Dictionary) -> float:
	if bag.is_empty():
		return 1.0
	if stopped(bag) or bag.has("bagli"):
		return 0.0
	var slow := 0.0 # Yavaşlatanlar toplanmaz, en ağırı işler.
	for kind: String in SLOWS:
		if bag.has(kind):
			slow = maxf(slow, bag[kind]["guc"])
	return 1.0 - slow

## Hiçbir şey yapamaz mı (donmuş ya da sersem)?
static func stopped(bag: Dictionary) -> bool:
	return bag.has("donma") or bag.has("sersem")

## Alınan hasarın çarpanı: işaret, zayıflık, sersemlik ve donma.
static func weakness(bag: Dictionary) -> float:
	var out := 1.0
	for kind: String in ["isaret", "zayif"]:
		if bag.has(kind):
			out += float(bag[kind]["guc"])
	for kind: String in ["sersem", "donma"]:
		if bag.has(kind):
			out += float(rules()[kind].get("zaaf", 0.0))
	return out

## Görünümün ve arayüzün göstereceği tek etki; yoksa "".
static func shown(bag: Dictionary) -> String:
	for kind: String in ["donma", "sersem", "korku", "isaret", "yanik", "zehir", "kanama", "yavas", "bagli", "zayif", "solgun"]:
		if bag.has(kind):
			return kind
	return ""
