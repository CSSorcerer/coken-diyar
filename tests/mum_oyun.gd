extends SceneTree
## QST_007: yakılan mumlar bölge yeniden kurulunca da yanar; kaçınılan darbe ekranda yazar ve duyulur: XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/mum_oyun.gd

const ID := "QST_007"

var main: Node
var n := 0
var fails := 0
var step := 0

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("  - [%s #%d] %s" % [main.map_id, main.map_seed, what])

func _enter(land: int) -> void:
	seed(land)
	main.load_map("MAP_009")
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)

## Bölgede yanan mumların yerleri.
func _candles() -> Array:
	return main.get_node("Emanetler").get_children().filter(func(c: Node) -> bool: return not c.is_queued_for_deletion() and c.has_node("Kalan")).map(func(c: Node3D) -> Vector3: return c.position)

func _left() -> Array:
	return main.get_node("Emanetler").things.filter(func(x: Dictionary) -> bool: return x["id"] == ID)

func _light() -> void:
	main.player.position = _left()[0]["at"]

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
	main.player.health.invulnerable = 1.0
	if n % 20 != 4:
		return false
	match step:
		0:
			main.quests.accept(ID)
			_enter(31)
		1:
			_check(_left().size() == 3 and _candles().is_empty(), "başta üç sönük taş")
			_light()
		2:
			_check(main.quests.progress(ID) == 1 and _candles().size() == 1, "ilk mum yanmadı: %d, %d" % [main.quests.progress(ID), _candles().size()])
			_enter(32)
		3:
			_check(_candles().size() == 1 and _left().size() == 2, "yeniden kurulunca 1 mum yanmalı: %d yanan, %d bekleyen" % [_candles().size(), _left().size()])
			_light()
		4:
			_light()
		5:
			_check(main.quests.status(ID) == "hazir" and _candles().size() == 3, "üçü de yanmalı: %d" % _candles().size())
			main.quests.turn_in(ID, main.hero, main.inventory, main.loot)
			_enter(33)
		6, 7, 8:
			var at := _candles()
			_check(at.size() == 3 and _left().is_empty(), "görev bitince de üç mum yanmalı: %d" % at.size())
			for i in at.size():
				for j in i:
					_check(at[i].distance_to(at[j]) > 5.0, "iki mum aynı taşta")
			_enter(34 + step)
		9:
			var health: RefCounted = main.player.health
			var heard: int = root.get_node("Audio").heard.get("darbe_bosa", 0)
			health.invulnerable = 0.0
			health.dodge = 1.0
			var hp: float = health.hp
			_check(not health.damage(5.0, 0.5) and health.hp == hp, "darbe boşa gitmeli")
			_check(main.numbers.numbers.any(func(x: Dictionary) -> bool: return x["text"] == tr("UI_DODGED")), "kaçınma ekranda yazmıyor")
			_check(int(root.get_node("Audio").heard.get("darbe_bosa", 0)) == heard + 1, "kaçınma duyulmuyor")
			print("SONUC: %d hata" % fails)
			quit(1 if fails else 0)
			return true
	step += 1
	return false
