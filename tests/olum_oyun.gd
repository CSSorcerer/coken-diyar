extends SceneTree
## Ölünce yerde bekleyen altın ve yaralı boss, dönünce yerinde mi: XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/olum_oyun.gd
## Hedefi o bölgede kalmamış öldürme görevi sürerken de durmalı; görev ekranı ve tuzaktan uzak nesne de burada denenir.

var main: Node
var n := 0
var fails := 0

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("  - " + what)

func _process(_delta: float) -> bool:
	if main == null:
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 4:
		return false
	paused = false
	main.road._cues.clear()
	match n:
		4: _deaths()
		5: _bell()
		6: _keepsakes()
		7: _words()
		8:
			print("SONUC: %d hata" % fails)
			quit(1 if fails > 0 else 0)
			return true
	return false

func _deaths() -> void:
	for id: String in ["MAP_009", "MAP_001", "MAP_008", "MAP_014"]:
		main.quests.state["QST_002"] = {"durum": "aktif", "sayi": 1}
		seed(1)
		main.load_map(id)
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.town._place(main.start_at)
		var s: RefCounted = main.swarm_view.swarm
		for i in range(s.count() - 1, -1, -1):
			if i < s.count() and s.champion[i]:
				s.mind[i].erase("gizli")
				s.wound(i, 1e12)
		main.quests.state["QST_002"] = {"durum": "aktif", "sayi": 1}
		if s.boss_index() >= 0:
			s.hp[s.boss_index()] *= 0.3
			_check(not main.quests.starved(id, root.get_node("Db").get_data(id).get("dusmanlar", []), s), id + ": arenada şampiyon aranmamalı")
		main.ground_loot.clear()
		main.inventory.gold = 1000
		main.player.health.invulnerable = 0.0
		main.player.health.hp = 1.0
		main.player.health.damage(1e9, 0.0)
		main.get_node("Ui/Son")._retry()
		var land: int = main.map_seed
		_check(main.ground_loot.drops.size() == 1 and main.inventory.gold < 1000, id + ": ölünce altın düşmedi")
		main.town.travel_screen._set_out(id)
		_check(main.map_seed == land and main.ground_loot.drops.size() == 1, id + ": dönünce düşen altın yok")
		var boss: int = main.swarm_view.swarm.boss_index()
		if boss >= 0:
			_check(main.swarm_view.swarm.hp[boss] < main.swarm_view.swarm.mind[boss]["tam"] * 0.5, id + ": boss iyileşti")
		main.quests.state.erase("QST_002")

## Çan, darbesi değmeyen kahramanı savurmaz.
func _bell() -> void:
	var traps: Node3D = main.traps
	for safe: bool in [true, false]:
		main.player.push = Vector3.ZERO
		main.player.health.hp = main.player.health.max_hp
		main.player.health.invulnerable = 0.0
		main.player.health.dodge = 1.0 if safe else 0.0
		var node := Node3D.new()
		node.position = main.player.position
		traps._swing({"id": "TRP_003", "node": node, "time": 0.0, "wait": 9.0, "tile": 0}, traps.defs["TRP_003"])
		_check(main.player.push.is_zero_approx() == safe, "çan: kaçınan %s, savrulma %s" % [safe, main.player.push])
		node.free()
	main.player.health.dodge = 0.0
	main.player.push = Vector3.ZERO

func _keepsakes() -> void:
	for id: String in ["QST_006", "QST_010", "QST_011"]:
		main.quests.state = {id: {"durum": "aktif", "sayi": 0}}
		for map: String in main.quests.maps_of(id):
			for k in 12:
				seed(900 + k)
				main.load_map(map)
				for thing: Dictionary in main.get_node("Emanetler").things:
					_check(not main.traps.danger(thing["at"]), "%s %s #%d: nesne tuzağın üstünde" % [id, map, 900 + k])
	main.quests.state = {}

func _words() -> void:
	main.town.enter(Vector3.INF, "")
	for id: String in ["QST_024", "QST_030"]:
		_check(main.town.journal._reward(main.quests.defs[id]["odul"]).contains(tr("UI_UNIQUE_ITEM")), id + " ödülü: " + main.town.journal._reward(main.quests.defs[id]["odul"]))
	main.quests.state = {"QST_001": {"durum": "hazir", "sayi": 15}}
	main.town.journal.open("QST_001")
	_check(main.town.journal._panel != null and main.town.journal._panel.find_children("*", "Label", true, false).all(func(l: Label) -> bool: return not l.text.contains(tr("QST_001_WAIT"))), "biten işte bekleme sözü")
	main.town.journal.close()
