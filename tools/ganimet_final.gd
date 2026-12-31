extends SceneTree
## Hell turunda "Final Notice" payı (GDD 19): oyunun kendi loot.gd'siyle Monte Carlo. Bölgeler bir kez temizlenir, boss bir kez kesilir.
## `godot --headless --script tools/ganimet_final.gd -- [tekrar] [zorluk]`. Kumar, görev ödülü ve Ölü Mektuplar Dairesi'nin kolisi ayrı satırdadır.

const Loot := preload("res://game/scripts/items/loot.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const Office := preload("res://game/scripts/endgame/office_floor.gd")
const ROAD := ["MAP_009", "MAP_001", "MAP_007", "MAP_008", "MAP_012", "MAP_002", "MAP_013", "MAP_014", "MAP_016", "MAP_003", "MAP_017", "MAP_018", "MAP_004", "MAP_006", "MAP_005", "MAP_021"]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var tries := int(args[0]) if args.size() > 0 else 300
	Difficulty.now = args[1] if args.size() > 1 else "cehennem"
	var db: Node = load("res://game/scripts/core/db.gd").new()
	db.reload()
	var l := Loot.new()
	l.items = db.all("ITM_")
	l.affixes = db.all("AFX_")
	l.rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["ganimet"]
	l.class_id = "CHR_001"
	var named := 0
	var final := 0
	var any := 0
	var kinds := {}
	var by_map := {}
	var mobs := 0
	for n in tries:
		var got := 0
		for id: String in ROAD:
			var map: Dictionary = db.get_data(id)
			l.level = Loot.level_of(map)
			var beasts: Array[Dictionary] = []
			if map.has("obek"):
				var o: Dictionary = map["obek"]
				for p in int(o["sayi"]):
					var rank := 2 if p < int(o.get("benzersiz", 0)) else int(l.rng.randf() < float(o["sampiyon_sans"]) + Difficulty.value("sampiyon_art"))
					for k in l.rng.randi_range(int(o["boyut"][0]), int(o["boyut"][1])):
						beasts.append({"tecrube": 1.0, "sampiyon": k == 0 and rank > 0, "benzersiz": k == 0 and rank == 2})
			if map.has("izgara") and map.has("boss"):
				beasts.append({"tecrube": 1.0, "sampiyon": true, "benzersiz": true, "evre_esikleri": []})
			mobs += beasts.size()
			for beast in beasts:
				for drop: Dictionary in l.drops(beast, 0.0):
					if drop["tur"] == "esya" and drop["esya"]["nadirlik"] == "benzersiz":
						named += 1
						if l.items[drop["esya"]["item"]].has("zorluk"):
							got += 1
							kinds[drop["esya"]["item"]] = kinds.get(drop["esya"]["item"], 0) + 1
							by_map[id] = by_map.get(id, 0) + 1
		final += got
		any += int(got > 0)
	print("%s, %d tur: canavar %d, benzersiz %.1f, Final Notice %.2f (benzersizlerin %%%.1f'i), en az bir tane bulan %%%d" % [Difficulty.now, tries, mobs / tries, float(named) / tries, float(final) / tries, 100.0 * final / maxi(named, 1), 100 * any / tries])
	print("tür: ", kinds)
	print("bölge: ", by_map)
	var cfg: Dictionary = db.get_data("MAP_020")["kademe"]
	var gift := 0
	var post := 0
	for n in tries:
		for floor_n in range(1, 13):
			var map: Dictionary = Office.plan(db.get_data("MAP_020"), floor_n, [], l.rng)
			l.level = Loot.level_of(map)
			for item: Dictionary in Office.reward(l, floor_n, [], cfg, 1.0)["esyalar"]:
				gift += int(item["nadirlik"] == "benzersiz")
				post += int(l.items[item["item"]].has("zorluk"))
	print("Dairenin 12 katının kolileri: benzersiz %.2f, Final Notice %.2f" % [float(gift) / tries, float(post) / tries])
	db.free()
	quit()
