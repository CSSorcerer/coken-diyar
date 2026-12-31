extends RefCounted
## Bu sürümün tanımadığı eşya, ek ve yuvadaki taş silinmez, kayıtta kenarda durur; oyun tanıyınca yerine döner (GDD 11).
## Kahramanda `kenar`, ortak sandıkta `sandik_kenar`: [{"esya", "yer": "canta" ya da kuşanma yuvası, "x", "y"}].
## Eşyanın içinde `kenar`: {"ekler": [[sıra, ek]], "yuvalar": [[sıra, kimlik]]}.

const GRID := "canta"

## Kayıttaki eşyaları çantaya kurar. Sığmayan ve tanınmayan `inventory.parked`da kalır, sonraki açılışta yeniden denenir.
static func fill(inventory: RefCounted, entries: Array, worn: Dictionary, kept: Array) -> void:
	var unknown := []
	for entry: Dictionary in entries:
		var item: Dictionary = entry["esya"]
		if tidy(item, inventory):
			inventory.bag.append({"esya": item, "x": int(entry["x"]), "y": int(entry["y"])})
		else:
			unknown.append({"esya": item, "yer": GRID, "x": int(entry["x"]), "y": int(entry["y"])})
	for slot: String in worn:
		if tidy(worn[slot], inventory):
			inventory.equipped[slot] = worn[slot]
		else:
			unknown.append({"esya": worn[slot], "yer": slot})
	# Önce herkes kendi yerine, sonra açıkta kalanlar ilk boş göze.
	var homeless := []
	for one: Dictionary in kept:
		if not tidy(one["esya"], inventory):
			unknown.append(one)
		elif not _home(inventory, one):
			homeless.append(one)
	inventory.parked = unknown + homeless.filter(func(one: Dictionary) -> bool: return not inventory._put(one["esya"]))

static func _home(inventory: RefCounted, one: Dictionary) -> bool:
	var item: Dictionary = one["esya"]
	var slot: String = one["yer"]
	if slot != GRID:
		if not inventory.SLOTS.has(slot) or inventory.equipped.has(slot) or not inventory.accepts(slot, item):
			return false
		inventory.equipped[slot] = item
		return true
	var at := Vector2i(int(one["x"]), int(one["y"]))
	if at.x < 0 or at.y < 0 or not inventory._fits(at, inventory.size_of(item)):
		return false
	inventory.bag.append({"esya": item, "x": at.x, "y": at.y})
	return true

## Eşyayı oyuna hazırlar: tanınmayan parçaları içindeki `kenar`a alır, artık tanınanları geri takar. Eşyanın kendisi tanınmıyorsa ona dokunmaz, false döner.
static func tidy(item: Dictionary, inventory: RefCounted) -> bool:
	if not inventory.items.has(item.get("item", "")):
		return false
	var aside: Dictionary = item.get("kenar", {})
	var affixes: Array = aside.get("ekler", [])
	var gems: Array = aside.get("yuvalar", [])
	# Geri takma: ek eski sırasına, taş yuvası hâlâ boşsa yerine.
	var waiting := []
	for row: Array in affixes:
		if inventory.affixes.has(row[1][0]):
			item["ekler"].insert(mini(int(row[0]), item["ekler"].size()), row[1])
		else:
			waiting.append(row)
	var known := []
	for n: int in item["ekler"].size():
		var affix: Array = item["ekler"][n]
		if inventory.affixes.has(affix[0]):
			known.append(affix)
		else:
			waiting.append([n, affix])
	item["ekler"] = known
	var holes: Array = item.get("yuvalar", [])
	var loose := []
	for row: Array in gems:
		var at := int(row[0])
		if inventory.items.has(row[1]) and at < holes.size() and holes[at] == "":
			holes[at] = row[1]
		else:
			loose.append(row)
	for n in holes.size():
		if holes[n] != "" and not inventory.items.has(holes[n]):
			loose.append([n, holes[n]])
			holes[n] = ""
	var left := {}
	if not waiting.is_empty():
		left["ekler"] = waiting
	if not loose.is_empty():
		left["yuvalar"] = loose
	if left.is_empty():
		item.erase("kenar")
	else:
		item["kenar"] = left
	if item.has("seviye"):
		item["seviye"] = int(item["seviye"])
	return true

## Postalanmış eşyaları çantaya verir: {"verilen": sayı, "bekleyen": sığmayan sayısı, "kalan": postada kalanlar (tanınmayanlar da)}.
static func hand(post: Array, inventory: RefCounted) -> Dictionary:
	var out := {"verilen": 0, "bekleyen": 0, "kalan": []}
	for item: Dictionary in post:
		if not tidy(item, inventory):
			out["kalan"].append(item)
		elif inventory.add(item):
			out["verilen"] += 1
		else:
			out["bekleyen"] += 1
			out["kalan"].append(item)
	return out
