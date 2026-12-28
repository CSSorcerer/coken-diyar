extends RefCounted
## Orman ve maden döşemesi (GDD 17): kurallar, yüzü olan parçanın yönü, ayrı ışık kayıtları, yeni kırılışlar, denenen bölgelerin kapalı kalışı.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const Furnisher := preload("res://game/scripts/map/furnisher.gd")
const Models := preload("res://game/scripts/map/models.gd")
const MAPS := {"MAP_012": "MDL_070", "MAP_016": "MDL_080"}
const FACING := ["ev_yikik", "kervan", "kamp", "posta_kutusu", "iskelet", "kulube", "donmus_isci", "asansor"] ## Yüzü kameraya.

var t: SceneTree ## tests/run.gd

func test_orman_ve_maden_dosemesi() -> void:
	var db: Node = t._db()
	for id: String in MAPS:
		var seen := {}
		for s in 12:
			var a: Dictionary = t._furnished(db, id, s)
			var again: Dictionary = t._furnished(db, id, s)
			t.check(str(a["sus"]) == str(again["sus"]), "%s tohum %d: aynı tohum aynı süs olmalı" % [id, s])
			again["room"].free()
			_rules(id, s, a, seen)
			a["room"].free()
		for part: String in (["kervan", "ev_yikik", "kamp", "posta_kutusu", "iskelet", "tas_cember", "kutuk"] if id == "MAP_012" else ["kulube", "asansor", "makara", "vagon_devrik", "vagon", "ray_duz", "ray_bitis", "donmus_isci", "ates_varili", "sarkac_lamba", "kristal_0"]):
			t.check(seen.has(part), "%s: %s hiç konmadı" % [id, part])
		for part: String in seen:
			t.check(part == "isik" or Models._open(MAPS[id]).has(part.get_slice(":", 1) if part.contains(":") else part), "%s: takımda %s yok" % [id, part])
	db.free()

func _rules(id: String, s: int, a: Dictionary, seen: Dictionary) -> void:
	var room: Node3D = a["room"]
	var lamps := 0
	var fires := 0
	var glows := 0
	for entry: Array in a["sus"]:
		var part: String = entry[0]
		seen[part] = true
		fires += int(part in ["ates_varili", "kamp", "sarkac_lamba", "kulube", "asansor", "ev_yikik"])
		glows += int(part == "isik")
		var turn := wrapf(entry[3], -180.0, 180.0)
		if part in FACING or (part in ["duvar_1", "duvar_3"] and id == "MAP_016" and entry[5] == 0.0):
			t.check(absf(turn) <= 25.01, "%s: %s arkasını dönmüş (%.0f)" % [id, part, turn])
		var x := floori(entry[1] / 2.0 + room.grid.width * 0.5)
		var y := floori(entry[2] / 2.0 + room.grid.height * 0.5)
		if part == "isik" or x < 0 or y < 0 or x >= room.grid.width or y >= room.grid.height:
			continue
		var tile: int = y * room.grid.width + x
		lamps += int(part == "fener")
		t.check(tile != a["start"] and tile != a["exit"], "%s: girişte ya da çıkışta %s" % [id, part])
		t.check((a["rows"][y] as String)[x] != "T", "%s: tuzakta %s" % [id, part])
		t.check(room.grid.state[tile] != TileGrid.BOSLUK, "%s: boşlukta %s" % [id, part])
		t.check((room.grid.state[tile] == TileGrid.SUTUN) == Furnisher.SOLID.has(part), "%s: %s yanlış karoda" % [id, part])
	t.check(lamps >= 6, "%s tohum %d: fener az (%d)" % [id, s, lamps])
	t.check(fires == glows, "%s tohum %d: %d alev, %d ışık" % [id, s, fires, glows])

func test_orman_ve_maden_kirilir() -> void:
	var db: Node = t._db()
	for id: String in MAPS:
		var a: Dictionary = t._furnished(db, id, 2)
		var w: Dictionary = t._ruin(a["rows"], db.get_data(id)["gorunum"], 0.0, a["sus"])
		var ruin: Node3D = w["ruin"]
		var kinds := {}
		for list: Array in w["room"].painted.props.values().duplicate():
			for prop: Dictionary in list:
				var kind: String = ruin.breakables.kind_of(prop)
				if kind != "" and ruin.inside(prop["at"]):
					ruin.breakables.hit(prop, 999.0, Vector3.RIGHT)
					kinds[kind] = kinds.get(kind, []) + [prop]
		t._run(ruin, 5.0)
		for kind: String in kinds:
			t.check(kinds[kind].all(func(p: Dictionary) -> bool: return p.has("kirik")), "%s: %s kırılmadı" % [id, kind])
		for kind: String in (["posta_kutusu", "mantar", "agac", "sutun", "duvar", "fener"] if id == "MAP_012" else ["kristal", "buz_sutun", "sutun", "duvar", "fener"]):
			t.check(kinds.has(kind), "%s: %s sınanmadı" % [id, kind])
		t.check(w["room"].grid.is_connected_without([] as Array[int]), id + ": yol kopmamalı")
		a["room"].free()
		t._end(w)
	db.free()

## Canavarları gelene dek bu bölgelere oyunda yol yok: ne bir çıkış ne geçit taşı oraya götürür, paketi de boşuna inmez.
func test_denenen_bolgeler_kapali() -> void:
	var db: Node = t._db()
	var acts: GDScript = load("res://game/scripts/core/acts.gd")
	for id: String in db.registry:
		if not id.begins_with("MAP_") or not db.has_id(id) or not db.get_data(id).has("deneme"):
			continue
		var act: int = acts.of_map(db, id)
		t.check(not acts.stops(db, act).has(id) and not acts.is_open(db, act), id + " oyuncuya açık")
		for other: String in db.registry:
			if other.begins_with("MAP_") and db.registry[other]["status"] == "active" and not db.get_data(other).has("deneme"):
				t.check(db.get_data(other).get("cikis", "") != id, "%s çıkışı %s bölgesine gidiyor" % [other, id])
	db.free()
