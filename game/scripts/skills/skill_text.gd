extends RefCounted
## Yeteneğin sayıları yazı olarak: şimdiki ve sonraki seviye. Arayüz yalnız bunu çağırır; metinler localization/metin.csv.
## summary() açıklama, lines() satırlar, synergies() güç aldıkları.

const Engine_ := preload("res://game/scripts/skills/engine.gd")
## Veri alanı -> [metin anahtarı, biçim]. m: metre, sn: saniye, %: yüzde, "": sayı.
const ROWS := [["mana", "MANA", ""], ["bekleme", "BEKLEME", "sn"], ["sure", "SURE", "sn"], ["yaricap", "YARICAP", "m"], ["mesafe", "MESAFE", "m"],
	["menzil", "MENZIL", "m"], ["adet", "ADET", "tam"], ["ara", "ARA", "sn"], ["kalkan", "KALKAN", "tam"], ["geri", "GERI", "%"], ["hak", "HAK", "tam"],
	["en_cok_kurulu", "KURULU", "tam"], ["hizlanma", "HIZLANMA", "%"], ["sifa", "SIFA", "%"], ["odeme", "ODEME", "tam"],
	["can", "CAN", "tam"], ["dogus_sn", "DOGUS", "sn"], ["patla_yaricap", "PATLA", "m"], ["kalkan_oran", "PERDE", "%"], ["iyilestir", "SIFA", "%"], ["kor", "KOR", "%"], ["pay", "PAY", "%"],
	["azalt", "AZALT", "%"], ["seker", "SEKER", "tam"], ["donmusa_carpan", "KIRIK", "%"], ["biriktir", "BIRIKTIR", "tam"], ["iyilestir_sn", "SIFA_SN", "%"],
	["mana_sn", "MANA_SN", ""], ["menzil_ates", "MENZIL_ATES", "m"], ["gom", "GOM", "%"], ["engel", "ENGEL", "sn"], ["dirilt", "DIRILT", "%"],
	["mermi_yavas", "MERMI_YAVAS", "%"], ["yanki", "YANKI", "%"], ["tekrar", "TEKRAR", "%"], ["geri_sar", "GERI_SAR", "sn"], ["can_geri", "CAN_GERI", "%"], ["kur_sn", "KUR_SN", "sn"]]
const SCALED := ["yaricap", "patla_yaricap"] ## Eşyadaki "alan" artışından etkilenenler.

static func _t(key: String) -> String:
	return TranslationServer.translate(key)

static func summary(id: String) -> String:
	return _t(id + "_DESC")

static func _shape(value: float, form: String) -> String:
	match form:
		"sn":
			return "%s %s" % [String.num(value, 1).trim_suffix(".0"), _t("UI_SK_SN")]
		"m":
			return "%s %s" % [String.num(value, 1).trim_suffix(".0"), _t("UI_SK_M")]
		"%":
			return "%d%%" % roundi(value * 100.0)
		"tam":
			return str(int(value))
	return str(roundi(value))

## Kuşanılanın yeteneğe kattığı: yazıdaki sayı, kullanınca olanla aynı olsun (skill_book.gd: reach, wait_of, _throw; yoldas.gd, engine.gd).
static func _worn(book: RefCounted, s: Dictionary, key: String, value: float) -> float:
	var stats: RefCounted = book.stats
	var kind: String = s.get("davranis", "")
	if key in SCALED or key == "menzil" and kind in ["kanal", "nefes"]:
		return stats.value("alan", value) * (1.0 + (stats.total("nara") if key == "yaricap" and kind in ["nova", "aura", "patlama"] else 0.0))
	match key:
		"bekleme":
			return value * maxf(1.0 + stats.total("yetenek_bekleme"), book.MIN_WAIT)
		"adet":
			return value + stats.total({"koli": "koli_adet", "yoldas": "cagri_adet" if float(s.get("sure", 0.0)) <= 0.0 else ""}.get(kind, ""))
		"en_cok_kurulu":
			return value + int(s.get("kurma", 0)) * stats.total("cagri_adet")
	return value

## Bir seviyenin bütün sayıları, satır satır.
static func lines(book: RefCounted, id: String, rank: int) -> PackedStringArray:
	var s: Dictionary = book.skills[id]
	var out := PackedStringArray()
	if s.has("stat"):
		var per := float(s["artis"]) * rank
		var plain: bool = s["stat"] in ["savunma", "koli_adet", "alindi", "cagri_adet", "oldurme_can"]
		out.append("%s: +%s" % [_t("UI_STAT_" + String(s["stat"]).to_upper()), String.num(per, 1).trim_suffix(".0") if plain else _shape(per, "%")])
		return out
	if Engine_.num(s, "hasar", rank) > 0.0:
		var steady: bool = s["davranis"] in ["kanal", "aura", "iz", "alan", "nefes"] and not s.has("tek")
		out.append("%s: %d %s" % [_t("UI_SK_HASAR_SN" if steady else "UI_SK_HASAR"), roundi(Engine_.num(s, "hasar", rank) * book.vigor(id)), _t("UI_TYPE_" + String(s.get("hasar_turu", "fiziksel")).to_upper())])
	for row: Array in ROWS:
		if not s.has(row[0]):
			continue
		var value := Engine_.num(s, row[0], rank)
		if row[0] == "sure" and value <= 0.0: # Kalıcı yandaş.
			continue
		value = _worn(book, s, row[0], value)
		if row[0] == "mana" and book.hero.base.get("kaynak", {}).has("ad"): # Kaynağın adı sınıfa göre: Warmth, Cold...
			out.append("%s: %s" % [_t(book.hero.base["kaynak"]["ad"]), _shape(value, row[2])])
			continue
		var name_: String = {"cagir": "KUS", "yoldas": "YANDAS"}.get(s["davranis"], row[1]) if row[0] == "adet" else row[1]
		out.append("%s: %s" % [_t("UI_SK_" + name_), _shape(value, row[2])])
	for stat: String in s.get("statlar", {}):
		if not stat.ends_with("_seviye") and not stat.ends_with("_tavan"):
			var more := _shape(Engine_.num(s["statlar"], stat, rank), "%")
			out.append("%s: %s" % [_t("UI_SK_ATIS"), more] if stat == "bekleme" else "%s: +%s" % [_t("UI_STAT_" + stat.to_upper()), more])
	for word: String in ["catlat", "giremez", "geri_doner", "mermi_dondur", "bekleme_sifirla", "bosluga_iter"]:
		if s.has(word):
			out.append(_t("UI_SK_" + word.to_upper()))
	if s.get("bitince") is Dictionary:
		out.append("%s: %s (%s)" % [_t("UI_SK_BEDEL"), _shape(s["bitince"]["guc"], "%"), _shape(s["bitince"]["sure"], "sn")])
	if s.has("olunce"):
		out.append("%s: %s" % [_t("UI_SK_OLUNCE_CAN"), _shape(s["olunce"]["iyilestir"], "%")])
		out.append("%s: %d" % [_t("UI_SK_OLUNCE_TOPRAK"), int(s["olunce"]["toprak"])])
	if s.has("toprak_harcar"):
		out.append("%s: +%d%%" % [_t("UI_SK_TOPRAK"), roundi(float(book.hero.base.get("kaynak", {}).get("toprak", {}).get("sinif_carpan", 0.0)) * 100.0)])
	var gift: Dictionary = s.get("cikar", {})
	if gift.has("adet"):
		out.append("%s: %d" % [_t("UI_SK_CIKAN"), int(gift["adet"])])
	elif gift.has("sans"):
		out.append("%s: %s" % [_t("UI_SK_CIKAR"), _shape(gift["sans"], "%")])
	for kind: String in s.get("etki", {}):
		var e: Dictionary = s["etki"][kind]
		var time := _shape(Engine_.num(e, "sure", rank) * (1.0 + book.stats.total("etki_sure")), "sn")
		var power := Engine_.num(e, "guc", rank)
		var label := _t("UI_SK_" + kind.to_upper())
		match kind:
			"isaret", "yavas":
				out.append("%s: %s (%s)" % [label, _shape(power, "%"), time])
			"yanik", "zehir", "kanama":
				out.append("%s: %d (%s)" % [label, roundi(power * (book.vigor(id) if e.has("hasarla") else 1.0)), time])
			_:
				out.append("%s: %s" % [label, time])
	return out

## Sonraki seviyede değişecek satırlar "eski > yeni" yerine yalnız yenisi; en üstteyse boş.
static func next_lines(book: RefCounted, id: String) -> PackedStringArray:
	var rank: int = book.rank(id)
	var out := PackedStringArray()
	if rank >= int(book.skills[id]["en_cok"]):
		return out
	var now := lines(book, id, maxi(rank, 1)) if rank > 0 else PackedStringArray()
	for line in lines(book, id, rank + 1):
		if not now.has(line):
			out.append(line)
	return out

## Şimdiki ve sonraki seviye tek listede: değişen satır "eski → yeni" olur.
static func steps(book: RefCounted, id: String) -> PackedStringArray:
	var rank: int = book.rank(id)
	var now := lines(book, id, maxi(rank, 1))
	var next := lines(book, id, rank + 1) if rank > 0 and rank < int(book.skills[id]["en_cok"]) else now
	var out := PackedStringArray()
	for n in next.size():
		var cut := next[n].find(": ") + 2
		if n < now.size() and now[n] != next[n] and now[n].left(cut) == next[n].left(cut):
			out.append("%s → %s" % [now[n], next[n].substr(cut)])
		else:
			out.append(next[n])
	return out

static func synergies(book: RefCounted, id: String) -> PackedStringArray:
	var out := PackedStringArray()
	for other: String in book.skills[id].get("sinerji", {}):
		out.append("%s: +%d%% %s" % [_t(other + "_NAME"), roundi(float(book.skills[id]["sinerji"][other]) * 100.0), _t("UI_SK_HERSEVIYE")])
	return out
