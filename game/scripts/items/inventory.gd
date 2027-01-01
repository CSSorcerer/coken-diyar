extends RefCounted
## Çanta (ızgara), kuşanılanlar, altın ve tanıma tomarı.
## Çanta dolmaz: genişliği sabittir, satırları gerektikçe aşağı uzar. Sandık da aynı sınıftır.

signal changed

const Sockets := preload("res://game/scripts/items/sockets.gd")
const Growth := preload("res://game/scripts/items/growth.gd")
const ClassGear := preload("res://game/scripts/items/class_gear.gd")
const Parked := preload("res://game/scripts/items/parked.gd")
const AFFIX_LEVEL := 0.75 ## Ekin istediği seviye, çıktığı seviyenin bu kadarıdır.
const WIDTH := 10
const FULL_ROW := (1 << WIDTH) - 1
const SLOTS := ["silah", "yan_el", "baslik", "zirh", "eldiven", "kemer", "ayakkabi", "yuzuk1", "yuzuk2", "muska"]

var items := {} ## ITM kimliği -> veri.
var affixes := {}
var sets := {} ## SET kimliği -> veri.
var bag: Array[Dictionary] = [] ## {"esya": örnek, "x": int, "y": int}
var equipped := {} ## yuva -> örnek
var parked: Array = [] ## Kayıtta olup bu sürümün tanımadığı eşyalar (parked.gd); oyunda görünmez, kayda geri yazılır.
var gold := 0
var scrolls := 0
var portals := 0 ## Dönüş tomarı.
var belt: Array[String] = [] ## "can" / "mana"
var belt_size := 4
var words: Array = [] ## Rün sözleri (data/run_sozleri.json).
var class_id := "" ## Sınıf kısıtı; boşsa (sandık, sınama) bakılmaz.
var wearer: RefCounted ## Şartlara bakılan kahraman; yoksa (sandık, sınama) şart aranmaz.

func size_of(item: Dictionary) -> Vector2i:
	var s: Array = items[item["item"]]["boyut"]
	return Vector2i(int(s[0]), int(s[1]))

## Satır satır dolu kareler: her satır WIDTH bitlik bir maske. `skip`: sayılmayan eşyanın sırası.
func _taken(skip := -1) -> PackedInt32Array:
	var rows := PackedInt32Array()
	for i in bag.size():
		if i != skip:
			_mark(rows, Vector2i(bag[i]["x"], bag[i]["y"]), size_of(bag[i]["esya"]))
	return rows

static func _mark(rows: PackedInt32Array, at: Vector2i, size: Vector2i) -> void:
	if rows.size() < at.y + size.y:
		rows.resize(at.y + size.y)
	for y in range(at.y, at.y + size.y):
		rows[y] |= ((1 << size.x) - 1) << at.x

static func _open_at(rows: PackedInt32Array, at: Vector2i, size: Vector2i) -> bool:
	if at.x < 0 or at.y < 0 or at.x + size.x > WIDTH:
		return false
	var mask := ((1 << size.x) - 1) << at.x
	for y in range(at.y, mini(at.y + size.y, rows.size())):
		if rows[y] & mask:
			return false
	return true

## İlk uyan yeri bulur ve doldurur; yer yoksa yeni satır açılır. Çok eşya art arda konurken `hints` (boy -> ilk bakılacak satır) baştan aramayı önler.
static func seat(rows: PackedInt32Array, size: Vector2i, hints := {}) -> Vector2i:
	var y: int = hints.get(size, 0)
	while true:
		if y >= rows.size() or rows[y] & FULL_ROW != FULL_ROW:
			for x in WIDTH - size.x + 1:
				if _open_at(rows, Vector2i(x, y), size):
					_mark(rows, Vector2i(x, y), size)
					hints[size] = y
					return Vector2i(x, y)
		y += 1
	return Vector2i.ZERO

## Eşyaların kapladığı satır sayısı.
func rows_used() -> int:
	var used := 0
	for entry in bag:
		used = maxi(used, int(entry["y"]) + size_of(entry["esya"]).y)
	return used

## İlk uyan yere koyar; her zaman yer vardır.
func add(item: Dictionary) -> void:
	add_all([item])

func add_all(list: Array) -> void:
	_put_all(list)
	changed.emit()

func _put_all(list: Array) -> void:
	var rows := _taken()
	var hints := {}
	for item: Dictionary in list:
		var at := seat(rows, size_of(item), hints)
		bag.append({"esya": item, "x": at.x, "y": at.y})

func take(index: int) -> Dictionary:
	var item: Dictionary = bag.pop_at(index)["esya"]
	changed.emit()
	return item

func identify(item: Dictionary) -> bool:
	if item["tanimli"] or scrolls <= 0:
		return false
	scrolls -= 1
	item["tanimli"] = true
	changed.emit()
	return true

func slot_for(item: Dictionary) -> String:
	var slot: String = items[item["item"]]["yuva"]
	if slot == "yuzuk":
		return "yuzuk2" if equipped.has("yuzuk1") and not equipped.has("yuzuk2") else "yuzuk1"
	return slot

func accepts(slot: String, item: Dictionary) -> bool:
	return slot.trim_suffix("1").trim_suffix("2") == items[item["item"]]["yuva"]

## Çantadaki eşyayı başka hücreye taşır; yer doluysa yerinde kalır.
func place(index: int, x: int, y: int) -> bool:
	var entry: Dictionary = bag[index]
	var ok := _open_at(_taken(index), Vector2i(x, y), size_of(entry["esya"]))
	if ok:
		entry["x"] = x
		entry["y"] = y
	return ok

## Çantadakini kuşanır; yuvadaki eşya çantaya döner.
func equip(index: int, wanted := "") -> bool:
	var item: Dictionary = bag[index]["esya"]
	if not item["tanimli"]:
		return false
	var slot := slot_for(item) if wanted == "" else wanted
	if not SLOTS.has(slot) or not accepts(slot, item) or not usable(item):
		return false
	bag.remove_at(index)
	if equipped.has(slot):
		_put_all([equipped[slot]])
	equipped[slot] = item
	changed.emit()
	return true

func unequip(slot: String) -> bool:
	if not equipped.has(slot):
		return false
	_put_all([equipped[slot]])
	equipped.erase(slot)
	changed.emit()
	return true

## Eşyanın istediği {"seviye", "guc"}: tabanın ve eklerin en yükseği.
func needs(item: Dictionary) -> Dictionary:
	var data: Dictionary = items[item["item"]]
	var level := int(data.get("gerekli_seviye", 0))
	for rolled: Array in item["ekler"]:
		level = maxi(level, int(int(affixes[rolled[0]].get("seviye", 1)) * AFFIX_LEVEL))
	for gem: String in item.get("yuvalar", []):
		if gem != "":
			level = maxi(level, gem_level(gem))
	level = maxi(level, Growth.needs(int(item.get("seviye", 1))))
	return {"seviye": level, "guc": int(data.get("gerekli_guc", 0))}

func usable(item: Dictionary) -> bool:
	if not ClassGear.fits(items[item["item"]], class_id):
		return false
	if wearer == null:
		return true
	var need := needs(item)
	return wearer.level >= need["seviye"] and int(wearer.spent["guc"]) >= need["guc"]

## Bir eşyanın verdiği artışlar: stat -> toplam (taban, huy, sabit, ek, yuvadakiler, rün sözü).
func stats_of(item: Dictionary) -> Dictionary:
	var data: Dictionary = items[item["item"]]
	var out := {}
	if data.has("temel"):
		_sum(out, {data["temel"]["stat"]: data["temel"]["artis"]})
	_sum(out, data.get("ozellik", {}))
	_sum(out, data.get("sabit", {}))
	for rolled: Array in item["ekler"]:
		_sum(out, {affixes[rolled[0]]["stat"]: rolled[1]})
	out = Growth.apply(out, int(item.get("seviye", 1)))
	if data["yuva"] == "silah" and Growth.hurt(int(item.get("seviye", 1))) > 1.0:
		out["yetenek_gucu"] = Growth.hurt(int(item["seviye"])) - 1.0
	for gem: String in item.get("yuvalar", []):
		if gem != "":
			_sum(out, Sockets.gift(items[gem], data["yuva"]))
	_sum(out, Sockets.word_of(item, items, words).get("sabit", {}))
	return out

static func _sum(out: Dictionary, more: Dictionary) -> void:
	for stat: String in more:
		out[stat] = float(out.get(stat, 0.0)) + float(more[stat])

## Şartı tutmayan (puan sıfırlanınca olur) eşya yerinde durur ama güç vermez.
func totals() -> Dictionary:
	var out := {}
	for item: Dictionary in equipped.values():
		if usable(item):
			_sum(out, stats_of(item))
	for id: String in sets:
		for need: String in sets[id]["bonus"]:
			if worn_pieces(id) >= int(need):
				_sum(out, Growth.apply(sets[id]["bonus"][need], Growth.of_set(self, id)))
	return out

## Kuşanılanların özel güçleri: tür -> veri. Aynı güç iki kez varsa kuvvetlisi geçer.
func effects() -> Dictionary:
	var found: Array = []
	for item: Dictionary in equipped.values():
		if usable(item):
			found.append(Growth.effect(items[item["item"]].get("etki", {}), int(item.get("seviye", 1))))
			found.append(Sockets.word_of(item, items, words).get("etki", {}))
	for id: String in sets:
		for need: String in sets[id].get("etki", {}):
			if worn_pieces(id) >= int(need):
				found.append(Growth.effect(sets[id]["etki"][need], Growth.of_set(self, id)))
	var out := {}
	for one: Dictionary in found:
		if one.is_empty():
			continue
		var kept: Dictionary = out.get(one["tur"], {})
		if kept.is_empty() or _weight(one) > _weight(kept):
			out[one["tur"]] = one
	return out

static func _weight(effect: Dictionary) -> float:
	if effect.has("basamak") and effect.has("en_cok"): # Birikerek büyüyen güç: dolunca ne verdiği sayılır.
		return float(effect["basamak"]) * float(effect["en_cok"])
	return float(effect.get("sans", 1.0)) / float(effect.get("her", 1.0)) * float(effect.get("oran", effect.get("hasar", effect.get("can", effect.get("kat", effect.get("yavas", 1.0))))))

func worn_pieces(set_id: String) -> int:
	var found := {} # Aynı yüzüğün ikincisi ayrı parça değildir.
	for item: Dictionary in equipped.values():
		if items[item["item"]].get("set", "") == set_id and usable(item):
			found[item["item"]] = true
	return found.size()

## Taşın ya da rünün takıldığı eşyaya getirdiği seviye şartı.
func gem_level(id: String) -> int:
	return int(int(items[id]["seviye"]) * AFFIX_LEVEL)

## Bu taş takılınca şimdi giyilebilen eşya giyilemez mi olur? Takılan taş çıkmaz.
func locks_out(item: Dictionary, gem: String) -> bool:
	return wearer != null and usable(item) and wearer.level < gem_level(gem)

## Çantayı toplar: büyükten küçüğe, aynı yuvadakiler yan yana.
func sort() -> void:
	var order: Array = bag.map(func(e: Dictionary) -> Array: return [_rank(e["esya"]), e["esya"]])
	order.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	bag.clear()
	add_all(order.map(func(row: Array) -> Dictionary: return row[1]))

func _rank(item: Dictionary) -> String:
	var size := size_of(item)
	var slot := (SLOTS + ["yuzuk", "tas", "run"]).find(items[item["item"]]["yuva"])
	return "%02d%02d%s" % [99 - size.x * size.y, slot, item["item"]]

func add_potion(kind: String) -> bool:
	if belt.size() >= belt_size:
		return false
	belt.append(kind)
	changed.emit()
	return true

func potions(kind: String) -> int:
	return belt.count(kind)

## `ratio`: azaminin ne kadarını doldurur. Doluysa iksir harcanmaz.
func drink(kind: String, vitals: RefCounted, ratio: float) -> bool:
	var at := belt.find(kind)
	var full: bool = vitals.hp >= vitals.max_hp if kind == "can" else vitals.mana >= vitals.max_mana
	if at < 0 or full or vitals.hp <= 0.0:
		return false
	belt.remove_at(at)
	if kind == "can":
		vitals.heal(vitals.max_hp * ratio)
	else:
		vitals.mana = minf(vitals.mana + vitals.max_mana * ratio, vitals.max_mana)
	changed.emit()
	return true
