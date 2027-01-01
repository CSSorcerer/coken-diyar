extends RefCounted
## 2. perdenin çevre hikâyeleri (GDD 16: 10-21): parçalar, yazılar ve modelden kesilen çizme ile teker. Oynanışı tests/hikaye2_oyun.gd dener.

const Models := preload("res://game/scripts/map/models.gd")
const Cut := preload("res://game/scripts/map/cut.gd")
const Tales := preload("res://game/scripts/map/mechanics/tales.gd")
const Forest := preload("res://game/scripts/map/mechanics/tales_forest.gd")
const DOOR := "MDL_104:konak_kapi"
const TAGS := {"KUTU": 3, "PENCERE": 0, "ARABA": 0, "LEVHA": 3, "ASIK": 3, "UYUYAN": 2, "CAN": 2, "CESME": 0, "BOY": 0, "ULAK": 0}

var t: SceneTree ## tests/run.gd

func test_hikaye2_bolgeleri() -> void:
	for id: String in ["mantar_ormani", "spor_patikasi", "kovuk", "okuma_halkasi"]:
		t.check(Tales.tells(JSON.parse_string(FileAccess.get_file_as_string("res://data/gorunum.json"))[id]), id + " hikâyesiz")
	for file: String in ["tales_forest", "tales_grove", "tales_chapel", "tales_hollow", "tales_ring"]:
		t.check((load("res://game/scripts/map/mechanics/%s.gd" % file) as GDScript).can_instantiate(), file + " derlenmiyor")

func test_hikaye2_yazilari() -> void:
	var words := FileAccess.get_file_as_string("res://localization/metin.csv")
	for tag: String in TAGS:
		t.check(words.contains("\nTALE_%s_DO," % tag), "TALE_%s_DO yok" % tag)
		for k in TAGS[tag]:
			t.check(words.contains("\nTALE_%s_%d," % [tag, k + 1]), "TALE_%s_%d yok" % [tag, k + 1])
	for key: String in ["SIGN_BOOTS", "SIGN_BOOTS_GONE", "TALE_GOLGE", "TALE_LEVHA_DUSTU", "TALE_ASIK_KES", "TALE_ASIK_SON", "TALE_UYUYAN_NEFES", "TALE_CESME", "TALE_CESME_BOS", "TALE_BOY", "TALE_BOY_ISIK", "TALE_TABURE", "TALE_ULAK", "TALE_PENCERE", "TALE_ARABA"]:
		t.check(words.contains("\n%s," % key), key + " yok")

func test_hikaye2_parcalari() -> void:
	var kit: Dictionary = Models._open("MDL_156")
	for part: String in JSON.parse_string(FileAccess.get_file_as_string("res://data/models/MDL_156.json"))["parcalar"]:
		t.check(kit.has(part), "MDL_156'da %s yok" % part)
	t.check(Models.SETS["MDL_156"] == "orman", "MDL_156 orman atlasını kullanmalı")

func _faces(mesh: Mesh) -> int:
	var sum := 0
	for s in mesh.get_surface_count():
		sum += (mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return sum

## Kesilen parça tam çıkar, üçgen kaybolmaz.
func test_hikaye2_kesme() -> void:
	for row: Array in [[Models.mesh(DOOR), Cut.BOOTS[0], 0.3, 0.5], [Models.mesh(DOOR), Cut.BOOTS[1], 0.3, 0.5], [Models.mesh("MDL_070:kervan"), Forest.WHEEL, 0.7, 1.1], [Models.lean("MDL_070:kervan"), Forest.WHEEL, 0.7, 1.1]]:
		var made := Cut.out(row[0], row[1], Vector3.ZERO)
		var high: float = made["parca"].get_aabb().size.y
		t.check(_faces(made["kalan"]) + _faces(made["parca"]) == _faces(row[0]), "kesimde üçgen kayboldu")
		t.check(high > row[2] and high < row[3], "kesilen parçanın boyu %.2f" % high)

func _room(rows: Array) -> Node3D:
	var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
	room.build(rows, t._karo_cfg(), 0.0, 1)
	room.solids.build(room, {})
	return room

## Duvara yaslı kahraman aynı karonun öbür ucuna yürür; geçidi kapatan engel konmaz, kapatmayan konur.
func test_hikaye2_yol_acik_kalir() -> void:
	var room := _room([".....", ".###.", ".....", "....."])
	var from: Vector3 = room.tile_center(12) + Vector3(0.9, 0, -0.86)
	var to: Vector3 = room.tile_center(12) + Vector3(-0.9, 0, -0.3)
	var next: Vector3 = (load("res://game/scripts/map/path_finder.gd") as GDScript).next_point(room, from, to)
	t.check(next.distance_to(to) < 0.1, "duvara yaslıyken yerinde sayıyor: %s" % next)
	var at: Vector3 = room.tile_center(17)
	t.check(not room.solids.place([[at, 1.0]]) and room.solids.hit(at).is_empty(), "geçidi kapatan engel kondu")
	t.check(room.solids.place([[at, 0.42]]) and not room.solids.hit(at).is_empty(), "küçük engel konmadı")
	room.free()
