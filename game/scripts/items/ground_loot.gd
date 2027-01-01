extends Node3D
## Yerdeki ganimet: altın ve tomar yaklaşınca alınır; eşyaya dokunulur (ya da F). Düşüşü, ışığı ve çantaya akışı fx/loot_fx.gd çizer.

signal picked(kind: String)
signal full
signal precious ## Benzersiz ya da set eşya düştü.
signal taken(drop: Dictionary) ## Alındı (silinmeden hemen önce).

const ItemText := preload("res://game/scripts/items/item_text.gd")
const PARTS := {"altin": "altin", "donus": "tomar_donus", "tomar": "tomar", "esya": "cikin"} ## MDL_035 parçaları.
const GLINT := {"altin": Color("ffd36b"), "tomar": Color("ffe2a8"), "donus": Color("7ab8ff"), "can": Color("ff5a4a"), "mana": Color("5a8cff")}
const RANKS := ["siradan", "buyulu", "nadir", "set", "benzersiz"]
const REACH := 4.0 ## Dokunarak alma mesafesi.
const TAP_PIXELS := 70.0

var player: Node3D
var camera: Camera3D
var inventory: RefCounted
var radius := 2.0
var drops: Array[Dictionary] = []

## `at`: çıktığı yer (ölen canavar, açılan sandık); birkaç karış ötesine düşer.
func drop(entry: Dictionary, at: Vector3) -> void:
	var node := Node3D.new()
	node.position = _free_spot(at)
	add_child(node)
	var part: String = PARTS.get(entry["tur"], "iksir")
	if entry["tur"] == "iksir" and entry["cins"] == "mana":
		part = "iksir_mana"
	# "sinif": nadirlik sırası; eşya değilse -1. "yas" ve "yon" görüntü içindir.
	var record := {"veri": entry, "node": node, "parca": part, "cikis": at + Vector3(0, 0.5, 0), "yas": 0.0, "yon": randf() * TAU, "sinif": -1, "renk": GLINT.get(entry.get("cins", entry["tur"]), Color.WHITE)}
	if entry["tur"] == "esya":
		record["renk"] = ItemText.color(entry["esya"])
		record["sinif"] = maxi(RANKS.find(entry["esya"]["nadirlik"]), 0)
		record["damga"] = inventory != null and inventory.items.get(entry["esya"]["item"], {}).has("zorluk") # Final Notice: siyah kenarlı ışık (fx/loot_fx.gd).
		record["etiket"] = _label(entry["esya"], record["renk"])
		node.add_child(record["etiket"])
		if record["sinif"] >= 3:
			precious.emit()
	drops.append(record)

## Birkaç yer dener, en boşunu seçer: yığılan ganimetin adları üst üste binmesin.
func _free_spot(at: Vector3) -> Vector3:
	var best := at
	var best_gap := -1.0
	var wide := 1.1 * ItemText.Legible.zoom # Büyük ad daha çok yer ister.
	for n in 8:
		var spot := at + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6)) * (1.0 + n * 0.12)
		var gap := wide
		for other in drops:
			gap = minf(gap, (other["node"].position as Vector3).distance_to(spot))
		if gap > best_gap:
			best = spot
			best_gap = gap
		if gap >= wide:
			break
	return best

## Adı, yere değince görünür.
func _label(item: Dictionary, tint: Color) -> Label3D:
	var label := Label3D.new()
	label.text = ItemText.title(item) + ("\n" + ItemText.rank_word(item)).trim_suffix("\n") # Sözcük altta: yan yana düşenlerin adları birbirine girmesin.
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	label.line_spacing = -6.0
	label.modulate = tint
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 56
	label.outline_size = 16
	label.pixel_size = 0.006
	ItemText.Legible.plate(label)
	label.position.y = 0.88
	label.visible = false
	return label

func _process(_delta: float) -> void:
	if player == null:
		return
	collect_near()
	if Input.is_action_just_pressed("interact"):
		pick_nearest(2.5)

## Altın ve tomar kendiliğinden toplanır.
func collect_near() -> void:
	var i := drops.size() - 1
	while i >= 0:
		var kind: String = drops[i]["veri"]["tur"]
		var room_for: bool = kind != "iksir" or inventory.belt.size() < inventory.belt_size and (drops[i]["veri"]["cins"] != "mana" or inventory.potions("mana") * 2 < inventory.belt_size) # Kemerin yarısı can iksirine kalır.
		if kind != "esya" and room_for and _flat_distance(i) <= radius:
			if kind == "altin":
				inventory.gold += int(drops[i]["veri"]["miktar"])
			elif kind == "iksir":
				inventory.add_potion(drops[i]["veri"]["cins"])
			elif kind == "donus":
				inventory.portals += 1
			else:
				inventory.scrolls += 1
			taken.emit(drops[i])
			_remove(i)
			picked.emit(kind)
		i -= 1

func pick(i: int) -> bool:
	if not inventory.add(drops[i]["veri"]["esya"]):
		full.emit()
		return false
	taken.emit(drops[i])
	_remove(i)
	picked.emit("esya")
	return true

func nearest_item(reach: float) -> int:
	var best := -1
	for i in drops.size():
		if drops[i]["veri"]["tur"] == "esya" and _flat_distance(i) <= reach:
			if best < 0 or _flat_distance(i) < _flat_distance(best):
				best = i
	return best

func pick_nearest(reach: float) -> void:
	var best := nearest_item(reach)
	if best >= 0:
		pick(best)

## Ekranda eşyaya (ya da adına) dokunma.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventScreenTouch and event.pressed) or camera == null:
		return
	for i in drops.size():
		if drops[i]["veri"]["tur"] != "esya" or _flat_distance(i) > REACH:
			continue
		var at: Vector3 = drops[i]["node"].position
		for height: float in [0.2, 0.9]:
			if camera.unproject_position(at + Vector3(0, height, 0)).distance_to(event.position) <= TAP_PIXELS:
				pick(i)
				return

func _flat_distance(i: int) -> float:
	var d: Vector3 = drops[i]["node"].position - player.position
	return Vector2(d.x, d.z).length()

func _remove(i: int) -> void:
	drops[i]["node"].queue_free()
	drops.remove_at(i)

func clear() -> void:
	while not drops.is_empty():
		_remove(0)
