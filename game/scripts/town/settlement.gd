extends Node3D
## Güvenli yerin kendisi: Fenerli Köy ya da bir perde konağı. Plan veriden gelir (data/kasaba.json ya da konağın haritası);
## zemin, süs, kişiler, geçit taşı, tabela ve yola açılan kapı buradan kurulur.

const TileRoom := preload("res://game/scripts/map/tile_room.gd")
const Furnisher := preload("res://game/scripts/map/furnisher.gd")
const Models := preload("res://game/scripts/map/models.gd")
const Theme_ := preload("res://game/scripts/map/theme.gd")
const Glow := preload("res://game/scripts/fx/glow.gd")
const Acts := preload("res://game/scripts/core/acts.gd")
const Props := preload("res://game/scripts/town/town_props.gd")
const Villager := preload("res://game/scripts/town/villager.gd")

var place := "?" ## "" köy, MAP_011 konak; "?" henüz kurulmadı.
var floor_room := TileRoom.new()
var people: Array[Dictionary] = [] ## {"veri", "konum", "etiket", "dugum"}
var waypoint_at := Vector3(0, 0, 6)
var gate_at := Vector3.INF ## Konaktan bölgeye çıkılan yer; köyde yok.
var hearth := Vector3.INF ## Konağın ocağı: çorba tası burada dolar; yoksa INF.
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
	for person: Dictionary in Acts.residents(Db, id):
		_add_person(person)
	var stone: Array = plan.get("gecit", [0, 6])
	waypoint_at = Vector3(stone[0], 0, stone[1])
	_place(Props.waypoint(waypoint_at))
	hearth = Vector3(plan["ocak"][0], 0, plan["ocak"][1]) if plan.has("ocak") else Vector3.INF
	gate_at = Vector3.INF
	if plan.has("kapi"):
		gate_at = Vector3(plan["kapi"][0], 0, plan["kapi"][1])
		var way := Glow.disc(Color(1.0, 0.72, 0.36, 0.4), 4.6)
		way.position = gate_at
		_place(way)
	for row: Array in plan.get("tabela", []):
		signs.append({"anahtar": row[0], "yer": Vector3(row[1], 0, row[2])})
	if plan.has("canli"): # Konağın kıpırdayan ayrıntıları.
		var life: Node3D = (load("res://game/scripts/town/life_%s.gd" % plan["canli"]) as GDScript).new()
		life.home = self
		_place(life)
	if id == "": # Köy tek takımla çizilir; konağın takımları artık gerekmez.
		Models.hold(out_there)

## Konağın kendi parçalarının ve kişilerinin modelleri.
static func _models_in(plan: Dictionary, id: String) -> Array:
	var out := {}
	for prop: Array in plan["sus"]:
		if String(prop[0]).contains(":"):
			out[String(prop[0]).get_slice(":", 0)] = true
	for person: Dictionary in Acts.residents(Db, id):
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
