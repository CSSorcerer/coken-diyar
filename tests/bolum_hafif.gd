extends RefCounted
## T-F16: aygıt tahmini, ana paketin içi, sade takımlar ve sade canavar.

const Device := preload("res://game/scripts/core/device.gd")
const PackList := preload("res://game/scripts/core/pack_list.gd")
const Models := preload("res://game/scripts/map/models.gd")
const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")

var t: SceneTree ## tests/run.gd

func test_aygit_tahmini() -> void:
	for row: Array in [
		["Intel(R) HD Graphics 4000", 4, 4.0, true, 0], ["Mesa Intel(R) HD Graphics", 4, 8.0, true, 0], ["Intel(R) Iris(R) Xe Graphics", 8, 16.0, true, 1],
		["Intel(R) UHD Graphics", 12, 16.0, true, 1], ["NVIDIA GeForce GTX 1650", 8, 16.0, true, 2], ["AMD Radeon RX 6600", 12, 16.0, true, 2],
		["llvmpipe (LLVM 15)", 16, 64.0, true, 0], ["ANGLE (Google, SwiftShader)", 8, 8.0, false, 0],
		["ANGLE (ARM, Mali-G52 MC2, OpenGL ES 3.2)", 8, 4.0, false, 0], ["ANGLE (Qualcomm, Adreno (TM) 740, OpenGL ES 3.2)", 8, 8.0, false, 1],
		["Apple GPU", 6, 0.0, false, 1], ["WebKit WebGL", 0, 0.0, false, 1], ["WebKit WebGL", 4, 2.0, false, 0]]:
		t.check(Device.guess(row[0], row[1], row[2], row[3]) == row[4], "%s: %d beklenirdi" % [row[0], row[4]])

## Ana paket kasabaya ve ilk bölgeye yeter; 1. perdenin gerisi paket_1'dedir.
func test_ana_paket_ilk_bolge() -> void:
	var db: Node = t._db()
	t.check(int(db.get_data("MAP_009").get("paket", 1)) == 0 and not PackList.plan().has("0"), "ilk bölge ana pakette olmalı")
	for beast: String in db.get_data("MAP_009")["dusmanlar"]:
		t.check(not PackList.is_late(db.get_data(beast)["model"]), beast + " ana pakette olmalı")
	for id: String in ["MDL_030", "MDL_038", "MDL_028", "MDL_029", "MDL_061", "MDL_062"]:
		t.check(PackList.plan()["1"]["dosya"].has("assets/models/%s.glb" % id), id + " paket_1'de olmalı")
	t.check(Models.mesh("MDL_024:aletler").get_surface_count() > 0, "mezarcının aletleri mezarlık takımında olmalı")
	db.free()

## 1. perdenin sade takımları karo ve duvarı taşır, asılından en az üçte bir hafiftir; ezilen canavar gövdesi boş kalmaz.
func test_birinci_perde_sadesi() -> void:
	var count := func(mesh: Mesh) -> int:
		return range(mesh.get_surface_count()).reduce(func(sum: int, s: int) -> int: return sum + (mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3, 0)
	for kit: String in ["MDL_024", "MDL_030"]:
		t.check(Models.has_lean(kit), kit + " sadesi yok")
		var full := 0
		var thin := 0
		for n in 16:
			full += count.call(Models.mesh("%s:zemin_%d" % [kit, n]))
			thin += count.call(Models.lean("%s:zemin_%d" % [kit, n]))
		t.check(thin < full * 0.67 and thin > 16 * 60, "%s karoları %d -> %d" % [kit, full, thin])
	for beast: String in ["MDL_026", "MDL_028", "MDL_061"]:
		var low: int = count.call(PoseBank.body(beast, 0))
		t.check(low > 300 and low < count.call(PoseBank.body(beast, 2)) * 0.6, "%s düşük kalitede %d üçgen" % [beast, low])
