extends RefCounted
## Çanta (ızgara), kuşanılanlar, altın ve tanıma tomarı.

signal changed

const WIDTH := 10
const HEIGHT := 4
const SLOTS := ["silah", "yan_el", "baslik", "zirh", "eldiven", "kemer", "ayakkabi", "yuzuk1", "yuzuk2", "muska"]

var items := {} ## ITM kimliği -> veri.
var affixes := {}
var sets := {} ## SET kimliği -> veri.
var bag: Array[Dictionary] = [] ## {"esya": örnek, "x": int, "y": int}
var equipped := {} ## yuva -> örnek
var gold := 0
var scrolls := 0
var portals := 0 ## Dönüş tomarı.
var height := HEIGHT ## Sandık daha yüksek.
var belt: Array[String] = [] ## "can" / "mana"
var belt_size := 4

func size_of(item: Dictionary) -> Vector2i:
	var s: Array = items[item["item"]]["boyut"]
	return Vector2i(int(s[0]), int(s[1]))

func _fits(at: Vector2i, size: Vector2i) -> bool:
	if at.x + size.x > WIDTH or at.y + size.y > height:
		return false
	var rect := Rect2i(at, size)
	for entry in bag:
		if rect.intersects(Rect2i(Vector2i(entry["x"], entry["y"]), size_of(entry["esya"]))):
			return false
	return true

## İlk uyan yere koyar.
func add(item: Dictionary) -> bool:
	var size := size_of(item)
	for y in height:
		for x in WIDTH:
			if _fits(Vector2i(x, y), size):
				bag.append({"esya": item, "x": x, "y": y})
				changed.emit()
				return true
	return false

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
	bag.remove_at(index)
	var ok := x >= 0 and y >= 0 and _fits(Vector2i(x, y), size_of(entry["esya"]))
	if ok:
		entry["x"] = x
		entry["y"] = y
	bag.insert(index, entry)
	return ok

## Çantadakini kuşanır; yuvadaki eşya çantaya döner. Sığmazsa hiçbir şey değişmez.
func equip(index: int, wanted := "") -> bool:
	var entry: Dictionary = bag[index]
	var item: Dictionary = entry["esya"]
	if not item["tanimli"]:
		return false
	var slot := slot_for(item) if wanted == "" else wanted
	if not accepts(slot, item):
		return false
	var old: Dictionary = equipped.get(slot, {})
	bag.remove_at(index)
	if not old.is_empty() and not add(old):
		bag.insert(index, entry)
		return false
	equipped[slot] = item
	changed.emit()
	return true

func unequip(slot: String) -> bool:
	if not equipped.has(slot) or not add(equipped[slot]):
		return false
	equipped.erase(slot)
	changed.emit()
	return true

## Bir eşyanın verdiği artışlar: stat -> toplam.
func stats_of(item: Dictionary) -> Dictionary:
	var base: Dictionary = items[item["item"]]["temel"]
	var out := {base["stat"]: float(base["artis"])}
	var fixed: Dictionary = items[item["item"]].get("sabit", {})
	for stat: String in fixed:
		out[stat] = float(out.get(stat, 0.0)) + float(fixed[stat])
	for rolled: Array in item["ekler"]:
		var stat: String = affixes[rolled[0]]["stat"]
		out[stat] = float(out.get(stat, 0.0)) + float(rolled[1])
	return out

func totals() -> Dictionary:
	var out := {}
	for item: Dictionary in equipped.values():
		var one := stats_of(item)
		for stat: String in one:
			out[stat] = float(out.get(stat, 0.0)) + one[stat]
	for id: String in sets:
		for need: String in sets[id]["bonus"]:
			if worn_pieces(id) >= int(need):
				for stat: String in sets[id]["bonus"][need]:
					out[stat] = float(out.get(stat, 0.0)) + float(sets[id]["bonus"][need][stat])
	return out

func worn_pieces(set_id: String) -> int:
	return equipped.values().filter(func(item: Dictionary) -> bool:
		return items[item["item"]].get("set", "") == set_id).size()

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
