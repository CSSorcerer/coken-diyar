extends RefCounted
## Sınıfa bağlı eşya (GDD 18): silah sınıfınındır, geri kalan ortaktır. Sınıfı yazmayan silah Kurye'nindir.
## Eşyadaki `silah: WPN_nnn` saldırı türünü değiştirir; `baslangic` yeni kahramanın yanında getirdikleridir (CHR verisi).

static func owner_of(data: Dictionary) -> String:
	return data.get("sinif", "CHR_001" if data.get("yuva", "") == "silah" else "")

static func fits(data: Dictionary, class_id: String) -> bool:
	return class_id == "" or owner_of(data) in ["", class_id]

## Kuşanılan sınıf silahının WPN kimliği; yoksa `otherwise`.
static func weapon_id(bag: RefCounted, otherwise: String) -> String:
	var held: Dictionary = bag.equipped.get("silah", {})
	return bag.items[held["item"]].get("silah", otherwise) if not held.is_empty() and bag.usable(held) else otherwise

static func start(bag: RefCounted, kit: Dictionary) -> void:
	for kind: String in kit.get("iksir", {}):
		for n in int(kit["iksir"][kind]):
			bag.add_potion(kind)
	for id: String in kit.get("esya", []):
		var item := {"item": id, "nadirlik": "siradan", "ekler": [], "tanimli": true, "seviye": 1}
		bag.equipped[bag.slot_for(item)] = item
	if kit.has("esya"):
		bag.changed.emit()
