extends Node3D
## Güvenli yerin kendisi: Fenerli Köy ya da bir perde konağı. Plan veriden gelir (data/kasaba.json ya da konağın haritası);
## zemin, süs, kişiler, geçit taşı, tabela ve yola açılan kapı buradan kurulur.

const TileRoom := preload("res://game/scripts/map/tile_room.gd")
const Furnisher := preload("res://game/scripts/map/furnisher.gd")
const Models := preload("res://game/scripts/map/models.gd")
const Theme_ := preload("res://game/scripts/map/theme.gd")
const Glow := preload("res://game/scripts/fx/glow.gd")
const Props := preload("res://game/scripts/town/town_props.gd")
const Villager := preload("res://game/scripts/town/villager.gd")

var place := "?" ## "" köy, MAP_011 konak; "?" henüz kurulmadı.
var floor_room := TileRoom.new()
var people: Array[Dictionary] = [] ## {"veri", "konum", "etiket", "dugum"}
var waypoint_at := Vector3(0, 0, 6)
var gate_at := Vector3.INF ## Konaktan bölgeye çıkılan yer; köyde yok.
var signs: Array[Dictionary] = [] ## {"anahtar", "yer"}: yaklaşınca okunan tabela.
var chest_open := Callable()
var _loose: Array[Node] = [] ## Yer değişince sökülenler.
var _karo := {}

func setup(target: Node3D, karo: Dictionary) -> void:
	_karo = karo
	add_child(floor_room)
	floor_room.target = target

static func plan_of(id: String) -> Dictionary:
	return Db.read_json("res://data/kasaba.json") if id == "" else Db.get_data(id)

## Yer zaten kuruluysa dokunmaz. `field`: sahadaki bölgenin görünümü; takımı bellekten düşmesin.
func build(id: String, field: Dictionary) -> void:
	if id == place:
		return
	place = id
	var plan := plan_of(id)
	var look := Theme_.of(plan["gorunum"])
	var own: Array = [] if id == "" else [look["takim"], look["yikim"]["takim"]] + _models_in(plan, id)
	var out_there := [field["takim"], field.get("yikim", {}).get("takim", "")]
	Models.kept = own + out_there # Zemin kurulurken sahanınki de kalsın.
	for node in _loose:
		node.queue_free()
	_loose.clear()
	people.clear()
	signs.clear()
	floor_room.build(plan["izgara"], _karo, 0.0, 1, plan["gorunum"])
	floor_room.painted.furnish(Furnisher.surround(floor_room.grid, floor_room.tile_size, plan.get("kenar", plan["gorunum"]), 7) + plan["sus"])
	Models.kept = own
	for person: Dictionary in residents(Db, id):
		_add_person(person)
	var stone: Array = plan.get("gecit", [0, 6])
	waypoint_at = Vector3(stone[0], 0, stone[1])
	_place(Props.waypoint(waypoint_at))
	gate_at = Vector3.INF
	if plan.has("kapi"):
		gate_at = Vector3(plan["kapi"][0], 0, plan["kapi"][1])
		var way := Glow.disc(Color(1.0, 0.72, 0.36, 0.4), 4.6)
		way.position = gate_at
		_place(way)
	for row: Array in plan.get("tabela", []):
		signs.append({"anahtar": row[0], "yer": Vector3(row[1], 0, row[2])})
	if id == "": # Köy tek takımla çizilir; konağın takımları artık gerekmez.
		Models.hold(out_there)

## Bu yerde oturanlar, `konum`u o yere göre: köyde haritası olmayan kişiler, konakta planın yazdıkları.
static func residents(db: Node, id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var plan: Dictionary = {} if id == "" else db.get_data(id)
	for npc: String in db.registry:
		if not npc.begins_with("NPC_") or not db.has_id(npc):
			continue
		var data: Dictionary = db.get_data(npc)
		if data.get("harita", "") == id and not data.has("duraklar"):
			out.append(data)
		elif (plan.get("kisiler", []) as Array).has(npc):
			var spot: Array = plan["sandik"] if data["gorev"] == "sandik" else data.get("duraklar", {}).get(id, data["konum"])
			out.append(data.merged({"konum": spot}, true))
	return out

## Konağın kendi parçalarının ve kişilerinin modelleri.
static func _models_in(plan: Dictionary, id: String) -> Array:
	var out := {}
	for prop: Array in plan["sus"]:
		if String(prop[0]).contains(":"):
			out[String(prop[0]).get_slice(":", 0)] = true
	for person in residents(Db, id):
		out[person["model"]] = true
	return out.keys()

func _place(node: Node) -> void:
	add_child(node)
	_loose.append(node)

func _add_person(data: Dictionary) -> void:
	var node := Villager.new()
	node.setup(data)
	node.is_open = chest_open
	_place(node)
	floor_room.solids.add(node.position, 0.42)
	people.append({"veri": data, "konum": node.position, "etiket": node.label, "dugum": node})
