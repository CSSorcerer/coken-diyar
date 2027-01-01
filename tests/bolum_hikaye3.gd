extends RefCounted
## 3. ve 4. perdenin küçük hikâyeleri (GDD 16: 24, 26-31, 34, 44): parçalar, sofranın ayrılan kaşığı, metin, ses ve paket. Oyundaki hâli tests/hikaye3_oyun.gd'dedir.

const Tales := preload("res://game/scripts/map/mechanics/tales.gd")
const Parts := preload("res://game/scripts/map/mechanics/tales_parts.gd")
const Models := preload("res://game/scripts/map/models.gd")
const FILES := ["tales_mine", "tales_vein", "tales_wave", "tales_desk", "tales_shovels"]
const TOUCHED := ["KARTOPU", "ELLER", "CUVAL", "CUVAL_OKU", "SAFAK", "OTUS", "KASIK", "KUREK"]

var t: SceneTree ## tests/run.gd

func _source() -> String:
	var out := ""
	for file: String in FILES:
		out += FileAccess.get_file_as_string("res://game/scripts/map/mechanics/%s.gd" % file)
	return out

func _found(pattern: String) -> Array:
	var find := RegEx.create_from_string(pattern)
	return find.search_all(_source()).map(func(m: RegExMatch) -> String: return m.get_string(1))

func test_hikaye3_duzenleri() -> void:
	for look: String in ["maden", "damar", "sehir", "kadran_ustu"]:
		t.check(Tales.tells({"duzen": look}), look + " hikâyesiz")
	t.check(not Tales.tells({"duzen": "lamba_golu"}), "boss arenasında hikâye açılmaz")

func test_hikaye3_parcalari() -> void:
	for part: String in ["lamba_direk", "lamba_sarkac", "kartopu", "kar_siper", "kar_cukur", "kafes", "kafes_aski", "buz_cukur", "el", "safak_buzu", "buz_cicegi"]:
		var mesh: Mesh = Models.lit("MDL_161:" + part)
		t.check(mesh.get_surface_count() == 1, "%s tek çizim değil: %d" % [part, mesh.get_surface_count()])
	# Donmuş lamba ile ikiye ayrılmışı aynı yerdedir: buz kırılınca sıçramaz.
	var whole: AABB = Models.mesh("MDL_080:sarkac_lamba").get_aabb()
	var lamp: AABB = Models.mesh("MDL_161:lamba_sarkac").get_aabb()
	t.check(absf(lamp.end.x + Parts.PIVOT.x - whole.end.x) < 0.03, "lamba yerinden oynamış: %s" % lamp)
	t.check(lamp.has_point(Parts.FLAME), "alev lambanın içinde değil")

func test_hikaye3_yirmi_uc_kasik() -> void:
	var table: Mesh = Models.lit("MDL_104:vardiya_masasi")
	var half: Array = Parts.split(table, Parts.SPOON_BOX)
	var count := func(m: Mesh) -> int: return (m.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	t.check(half[1].get_surface_count() == 1, "kaşık ayrılmadı")
	if half[1].get_surface_count() == 0:
		return
	t.check(count.call(half[0]) + count.call(half[1]) == count.call(table), "sofradan üçgen eksildi")
	t.check(count.call(half[1]) >= 24 and count.call(half[1]) <= 120, "tek kaşık değil: %d üçgen" % count.call(half[1]))

func test_hikaye3_iki_kurek() -> void:
	var source := FileAccess.get_file_as_string("res://game/scripts/map/mechanics/tales_shovels.gd")
	t.check(source.contains("AABB(Vector3(-1.09, -0.04, -0.6), Vector3(0.26, 1.02, 0.32))"), "kutu değişti: sınamayı da güncelle")
	var one: Mesh = Parts.split(Models.lit("MDL_105:sifa_kose"), AABB(Vector3(-1.09, -0.04, -0.6), Vector3(0.26, 1.02, 0.32)))[1]
	t.check(one.get_surface_count() == 1 and (one.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3 == 60, "sap, tutamak ve ağız tam ayrılmadı")

func test_hikaye3_metin_ve_ses() -> void:
	var text := FileAccess.get_file_as_string("res://localization/metin.csv")
	var keys: Array = _found("\"(TALE_[A-Z0-9_]+)\"")
	for tag: String in TOUCHED:
		keys.append("TALE_%s_DO" % tag)
	t.check(keys.size() > 20, "metin anahtarı bulunamadı")
	for key: String in keys:
		t.check(text.contains("\n%s," % key), "metin yok: " + key)
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))["olaylar"]
	for what: String in _found("Audio\\.event\\(\"([a-z0-9_]+)\""):
		t.check(rules.has(what), "ses olayı yok: " + what)

func test_hikaye3_paketi() -> void:
	var packs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/paketler.json"))
	for file: String in ["assets/models/MDL_161.glb", "assets/audio/SFX_377.ogg", "assets/audio/SFX_378.ogg"]:
		t.check((packs["3"]["dosya"] as Array).has(file), file + " 3. perdenin paketinde değil")

## Duvarın köşesine değerken aynı karodaki yere tıklanınca kahraman yerinde kalıyordu (MAP_003, posta vagonunun yanı).
func test_hikaye3_ayni_karoda_yol() -> void:
	var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
	room.build(["......", "......", "...#..", "......", "......"], t._karo_cfg(), 0.0, 3)
	var wall := -1
	for i: int in room.grid.state.size():
		if room.grid.state[i] == room.grid.SUTUN:
			wall = i
	var from: Vector3 = room.tile_center(wall - 1) + Vector3(0.94, 0, 0.93) # Duvarın köşesine değiyor.
	var to: Vector3 = room.tile_center(wall - 1) + Vector3(0.26, 0, -0.55)
	var next: Vector3 = (load("res://game/scripts/map/path_finder.gd") as GDScript).next_point(room, from, to)
	t.check(next.distance_to(from) > 0.2, "kahraman köşede kaldı: %s" % next)
	room.free()
