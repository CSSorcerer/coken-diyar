extends RefCounted
## Ek bossların ortak altyapısı (GDD 17 "Ek bosslar"): köyün nüfusu, görevin denemesi, boss'un kendi eşyası.

const World := preload("res://game/scripts/core/world.gd")
const Quests := preload("res://game/scripts/quests/quests.gd")
const Loot := preload("res://game/scripts/items/loot.gd")

var t: SceneTree

func test_ek_boss_koyu_buyutmez() -> void:
	World.learn("kabus", {"deneme": 1, "boss": ["BOS_001", "BOS_002", "BOS_005", "BOS_006"]})
	t.check(World.bosses == 2, "ek boss nüfusa sayılmamalı: %d" % World.bosses)
	World.learn("normal", {})

func test_gorev_denemeyi_bekler() -> void:
	var q := Quests.new()
	q.defs["X"] = {"tur": "oldur", "hedef": "BOS_006", "veren": "NPC_005", "sayi": 1, "sonra_boss": "BOS_002", "en_az_deneme": 1}
	q.beaten = ["BOS_002"]
	t.check(q.offer_of("NPC_005") == "", "ilk denemede verilmemeli")
	q.tier = 1
	t.check(q.offer_of("NPC_005") == "X", "ikinci denemede verilmeli")
	q.beaten = []
	t.check(q.offer_of("NPC_005") == "", "Ana yenilmeden verilmemeli")

func test_boss_kendi_esyasini_birakir() -> void:
	var loot := Loot.new()
	loot.rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["ganimet"]
	loot.rng.seed = 3
	loot.items = {"ITM_A": {"yuva": "yuzuk1", "seviye": 1, "sabit": {"can": 0.1}, "yalniz_boss": "BOS_005"}, "ITM_B": {"yuva": "muska", "seviye": 1, "sabit": {"can": 0.1}},
		"ITM_C": {"yuva": "kemer", "seviye": 1, "temel": {"stat": "can", "artis": 0.1}}, "ITM_D": {"yuva": "tas", "seviye": 1}, "ITM_E": {"yuva": "run", "seviye": 1}}
	t.check(loot.fixed_items("benzersiz") == ["ITM_B"], "boss'un eşyası genel havuza girmemeli")
	var monster := {"id": "BOS_005", "evre_esikleri": [0.5], "sampiyon": true, "benzersiz": true, "tecrube": 10.0}
	var fell := loot.drops(monster, 0.0).filter(func(e: Dictionary) -> bool: return e["tur"] == "esya" and e["esya"]["item"] == "ITM_A")
	t.check(fell.size() == 1, "ek boss kendi eşyasını bırakmalı")
	monster["id"] = "BOS_004"
	t.check(loot.drops(monster, 0.0).all(func(e: Dictionary) -> bool: return e["tur"] != "esya" or e["esya"]["item"] != "ITM_A"), "başka boss onu bırakmamalı")
