extends RefCounted
## Kül Ocağı, Saat Kulesi ve son arena (T-F14 S1b, S2, S7): döşeme kuralları, bant, kül yağmuru, duruş, çark, iki tuzak, kırılanlar, bölgelerin kapalı kalışı. Haritalar taslaktan okunur.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const Furnisher := preload("res://game/scripts/map/furnisher.gd")
const Models := preload("res://game/scripts/map/models.gd")
const Dial := preload("res://game/scripts/map/dial.gd")
const STEP := 1.0 / 60.0
const FACING := ["ocak_agzi", "can_buyuk", "kadran_cam", "regulator", "bekleme_bankosu", "numara_makinesi", "zemberek_kutu"]
const WANT := {"MAP_006": ["ocak_agzi", "kurek_arabasi", "mektup_yigini_0", "mektup_yigini_1", "mektup_yigini_2", "boru_dikey", "duvar_1", "duvar_3", "mumlar", "fener"],
	"MAP_005": ["regulator", "bekleme_bankosu", "numara_makinesi", "can_buyuk", "kadran_cam", "merdiven_doner", "zemberek_kutu", "disli_orta", "disli_kucuk", "sarkac_agirlik"],
	"MAP_021": ["fener", "disli_buyuk", "disli_kucuk"]}

var t: SceneTree ## tests/run.gd

func _db() -> Node:
	var db: Node = t._db()
	for id: String in WANT:
		if not db.has_id(id):
			db._items[id] = JSON.parse_string(FileAccess.get_file_as_string("res://data_taslak/maps/%s.json" % id))
	return db

func test_ocak_ve_kule_dosemesi() -> void:
	var db := _db()
	for id: String in WANT:
		var seen := {}
		for s in 10:
			var a: Dictionary = t._furnished(db, id, s)
			var again: Dictionary = t._furnished(db, id, s)
			t.check(str(a["sus"]) == str(again["sus"]), "%s tohum %d: aynı tohum aynı süs olmalı" % [id, s])
			again["room"].free()
			var grid: RefCounted = a["room"].grid
			var clocks := 0
			for entry: Array in a["sus"]:
				var part: String = entry[0]
				var x := floori(entry[1] / 2.0 + grid.width * 0.5)
				var y := floori(entry[2] / 2.0 + grid.height * 0.5)
				seen[part] = true
				t.check(part == "isik" or Models._open("MDL_091").has(part), "%s: takımda %s yok" % [id, part])
				if part == "isik" or x < 0 or y < 0 or x >= grid.width or y >= grid.height:
					continue
				var tile: int = y * grid.width + x
				clocks += int(part == "regulator")
				if part in FACING:
					t.check(absf(wrapf(entry[3], -180.0, 180.0)) <= 25.01, "%s: %s arkasını dönmüş" % [id, part])
				t.check(tile != a["start"] and tile != a["exit"], "%s: girişte ya da çıkışta %s" % [id, part])
				t.check((a["rows"][y] as String)[x] != "T", "%s: tuzakta %s" % [id, part])
				if id == "MAP_021" and y <= 2: # Müdür'ün odası: karosunu map/mechanics/dial_fall.gd doldurur.
					continue
				t.check((grid.state[tile] == TileGrid.SUTUN) == Furnisher.SOLID.has(part), "%s: %s yanlış karoda" % [id, part])
			t.check(clocks == {"MAP_005": 3, "MAP_021": 1}.get(id, 0), "%s tohum %d: %d hizmet saati" % [id, s, clocks])
			t.check(grid.is_connected_without([] as Array[int]), "%s: yol koptu" % id)
			a["room"].free()
		for part: String in WANT[id]:
			t.check(seen.has(part), "%s: %s hiç konmadı" % [id, part])
	db.free()

## tests/bolum_mekanik.gd'nin deneme alanı.
func _bench() -> RefCounted:
	var bench: RefCounted = load("res://tests/bolum_mekanik.gd").new()
	bench.t = t
	return bench

func test_mekanikler_bolgede() -> void:
	var db := _db()
	var bench := _bench()
	for id: String in ["MAP_006", "MAP_005"]:
		for s in 4:
			var a: Dictionary = t._furnished(db, id, s)
			var w: Dictionary = bench._world(a["rows"], db.get_data(id)["mekanik"])
			var land: Node3D = w["land"]
			if id == "MAP_006":
				t.check(land.by["bant"].lines.size() >= 3, "%s: bant az (%d)" % [id, land.by["bant"].lines.size()])
			else:
				t.check(land.by["cark"].wheels.size() >= 3, "%s: çark az (%d)" % [id, land.by["cark"].wheels.size()])
			t.check(w["room"].grid.is_connected_without([] as Array[int]), id + ": yol koptu")
			bench._free(w)
			a["room"].free()
	db.free()

func test_bant_tasir() -> void:
	var bench := _bench()
	var w: Dictionary = bench._world(t._field(13), [{"tur": "bant", "sayi": 1}])
	var line: Dictionary = w["land"].by["bant"].lines[0]
	var p: Node3D = w["player"]
	p.position = line["a"] + line["way"] * 1.0
	bench._tick(w, 1.0)
	var gone: float = (p.position - line["a"]).dot(line["way"]) - 1.0
	t.check(absf(gone - 2.0) < 0.35, "bant saniyede 2 m taşımalı (%.2f)" % gone)
	t.check(line["iz"].size() >= 1, "ayak izi bantta kalmalı")
	t.check(not w["land"].affects(line["a"] + line["way"]).is_empty() and w["land"].affects(line["a"] + Vector3(line["way"].z, 0, line["way"].x) * 2.0).is_empty(), "bandın yeri bilinmeli")
	bench._free(w)

func test_cark_dondurur() -> void:
	var bench := _bench()
	var w: Dictionary = bench._world(t._field(13), [{"tur": "cark", "sayi": 2}, {"tur": "durus"}])
	var cogs: RefCounted = w["land"].by["cark"]
	t.check(cogs.wheels.size() == 2 and cogs.wheels[0]["yon"] == -cogs.wheels[1]["yon"], "komşu çark ters dönmeli")
	var wheel: Dictionary = cogs.wheels[0]
	for one: Dictionary in cogs.wheels:
		one["atla"] = 99.0
	w["land"].by["durus"]._wait = 99.0
	var p: Node3D = w["player"]
	p.position = wheel["at"] + Vector3(1.6, 0, 0)
	bench._tick(w, 1.0)
	var turned: float = Vector3.RIGHT.signed_angle_to((p.position - wheel["at"]).normalized(), Vector3.UP)
	t.check(absf(turned - 0.5 * float(wheel["yon"])) < 0.06, "çark saniyede yarım radyan döndürmeli (%.2f)" % turned)
	t.check(absf(w["land"].flat(p.position, wheel["at"]) - 1.6) < 0.05, "çark dışarı savurmamalı")
	# Zaman durunca çark da durur; regülatörler kapanınca duruş biter, tuzak hızlanır.
	var halt: RefCounted = w["land"].by["durus"]
	halt._wait = 0.0
	bench._tick(w, 0.1)
	t.check(halt.held() and w["land"].affects(p.position).has("durus"), "zaman durmalı")
	var before := p.position
	bench._tick(w, 1.0)
	t.check(p.position.distance_to(before) < 0.01, "duran çark taşımaz")
	bench._tick(w, 0.4, Vector2.RIGHT)
	t.check(p.position.distance_to(before) > 0.5, "zaman dururken ulak yürür")
	bench._tick(w, 1.0)
	t.check(not halt.held(), "iki saniye sonra zaman akmalı")
	halt.close()
	halt._wait = 0.0
	bench._tick(w, 0.5)
	t.check(not halt.held() and w["traps"].haste > 1.0, "üç regülatör durunca kule bir daha durmaz")
	bench._free(w)

func test_kul_yagmuru() -> void:
	var bench := _bench()
	var w: Dictionary = bench._world(t._field(11), [{"tur": "kul_yagmuru"}])
	var ash: RefCounted = w["land"].by["kul_yagmuru"]
	t.check(w["land"].affects(Vector3.ZERO).is_empty(), "başta hava açık")
	ash._wait = 1.0
	bench._tick(w, 3.0)
	t.check(ash.falling() and absf(float(w["land"].affects(Vector3.ZERO)["gorus"]) - 0.6) < 0.01, "kül inerken görüş 0,6 olmalı")
	bench._tick(w, 8.0)
	t.check(not ash.falling() and w["land"].affects(Vector3.ZERO).is_empty(), "kül dinmeli")
	bench._free(w)

func test_ocak_tuzaklari() -> void:
	var bench := _bench()
	var rows: Array = t._field(9)
	rows[4] = "....T...."
	var w: Dictionary = bench._world(rows, [], "", 0.0, ["TRP_016"])
	var trap: Dictionary = w["traps"].list[0]
	var p: Node3D = w["player"]
	p.position = trap["node"].position
	trap["time"] = 0.0
	w["traps"]._process(1.0)
	t.check(p.health.hp == p.health.max_hp, "ızgara dinlenirken yakmaz")
	trap["time"] = 2.69
	w["traps"]._process(0.05)
	t.check(p.health.hp < p.health.max_hp and p.fx.has("yanik"), "buhar yakmalı")
	bench._free(w)
	w = bench._world(rows, [], "", 0.0, ["TRP_017"])
	trap = w["traps"].list[0]
	p = w["player"]
	p.position = trap["node"].position
	trap["time"] = 2.7
	w["traps"]._process(0.12)
	t.check(p.health.hp < p.health.max_hp and p.push.length() > 3.0, "sarkaç dipten geçerken savurmalı")
	bench._free(w)

func test_ocak_ve_kule_kirilir() -> void:
	var db := _db()
	var kinds := {}
	for id: String in ["MAP_006", "MAP_005"]:
		var a: Dictionary = t._furnished(db, id, 2)
		var w: Dictionary = t._ruin(a["rows"], db.get_data(id)["gorunum"], 0.0, a["sus"])
		var ruin: Node3D = w["ruin"]
		var hit: Array = []
		for list: Array in w["room"].painted.props.values().duplicate():
			for prop: Dictionary in list:
				var kind: String = ruin.breakables.kind_of(prop)
				if kind != "" and ruin.inside(prop["at"]):
					ruin.breakables.hit(prop, 999.0, Vector3.RIGHT)
					kinds[kind] = true
					hit.append(prop)
				t.check(prop["tur"] != "regulator" or kind == "", "hizmet saati görev nesnesidir, kırılmaz")
		t._run(ruin, 5.0)
		t.check(hit.all(func(p: Dictionary) -> bool: return p.has("kirik")), id + ": kırılmayan süs kaldı")
		t.check(w["room"].grid.is_connected_without([] as Array[int]), id + ": yol kopmamalı")
		a["room"].free()
		t._end(w)
	for kind: String in ["boru", "mektup", "numara", "disli", "kadran", "sutun", "duvar", "fener"]:
		t.check(kinds.has(kind), kind + " sınanmadı")
	db.free()

## Kırık takımı şehirle ortaktır: eşleme tanınmalı, bütün adlar GLB'de olmalı.
func test_ortak_kiriklar() -> void:
	var kit: RefCounted = load("res://game/scripts/wreck/wreck_kit.gd").new("MDL_092")
	kit.swap = {"sutun_alt": "mermer_alt"}
	t.check(kit.name_of("sutun_alt") == "MDL_092:mermer_alt" and kit.name_of("sutun_ust") == "MDL_092:sutun_ust", "yikim.yerine eşlemesi")
	for id: String in ["MDL_091", "MDL_092", "MDL_093"]:
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/models/%s.json" % id))
		for part: String in data["parcalar"]:
			t.check(Models._open(id).has(part), "%s: %s yok" % [id, part])
	t.check(Dial.numeral_at(12).z < -11.0 and Dial.numeral_at(3).x > 11.0, "kadran: XII arkada, III sağda")

## Canavarları gelene dek üç bölge taslaktadır: oyundan gidilmez.
func test_ocak_kapali() -> void:
	var db: Node = t._db()
	for id: String in WANT:
		for other: String in db.registry:
			if other.begins_with("MAP_") and db.has_id(other) and not db.has_id(id):
				t.check(db.get_data(other).get("cikis", "") != id, "%s çıkışı henüz kapalı %s bölgesine gidiyor" % [other, id])
	db.free()
