extends RefCounted
## Eşyanın düştüğü yere göre büyümesi (GDD 19): Kâbus ve Cehennem'de düşen aynı eşya daha ağırdır, sevilen eşya eskimez.
## Büyüme `denge.json: ganimet.buyume` seviyesinden sonra başlar; Normal'in en derin bossu bile oraya varmaz.
## Hasar üslü, zırh ve can yenileme düz büyür; yüzdeler büyümez. Silah büyüdükçe yetenek de güçlenir (`yetenek_gucu`).

const DAMAGE := ["silah_hasari", "ates_hasar", "buz_hasar", "isik_hasar", "zehir_hasar"]
const BODY := ["savunma", "oldurme_can", "can_dolum"]
const NEEDS := 0.75 ## Büyümüş eşyanın istediği seviye, kendi seviyesinin bu kadarı.

static var _rules := {}

static func rules() -> Dictionary:
	if _rules.is_empty():
		_rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["ganimet"]["buyume"]
	return _rules

static func hurt(level: int) -> float:
	return pow(float(rules()["us"]), maxf(level - int(rules()["seviye"]), 0.0))

static func body(level: int) -> float:
	return maxf(float(level) / float(rules()["seviye"]), 1.0)

## Düz sayıları büyütür; büyümeyen seviyede aynı sözlük döner.
static func apply(values: Dictionary, level: int) -> Dictionary:
	if level <= int(rules()["seviye"]):
		return values
	var out := values.duplicate()
	for stat: String in out:
		if DAMAGE.has(stat):
			out[stat] = roundf(float(out[stat]) * hurt(level))
		elif BODY.has(stat):
			out[stat] = snappedf(float(out[stat]) * body(level), 0.1 if stat == "can_dolum" else 1.0)
	return out

## Özel gücün düz hasarı (1'den küçük olan paydır, büyümez).
static func effect(what: Dictionary, level: int) -> Dictionary:
	if level <= int(rules()["seviye"]) or float(what.get("hasar", 0.0)) < 1.0:
		return what
	return what.merged({"hasar": roundf(float(what["hasar"]) * hurt(level))}, true)

## Setin gücü en zayıf parçası kadardır.
static func of_set(bag: RefCounted, set_id: String) -> int:
	var low := 999
	for item: Dictionary in bag.equipped.values():
		if bag.items[item["item"]].get("set", "") == set_id and bag.usable(item):
			low = mini(low, int(item.get("seviye", 1)))
	return low if low < 999 else 1

static func needs(level: int) -> int:
	return int(level * NEEDS) if level > int(rules()["seviye"]) else 0
