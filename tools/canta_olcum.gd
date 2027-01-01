extends SceneTree
## Çok eşyalı çantanın hızı ve kayıt boyu: XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tools/canta_olcum.gd -- 500 (webde: yayın sayfasından ölçülür)

var main: Node
var n := 0

func _ms(what: String, act: Callable) -> void:
	var start := Time.get_ticks_usec()
	act.call()
	print("%-22s %7.1f ms" % [what, (Time.get_ticks_usec() - start) / 1000.0])

func _process(_delta: float) -> bool:
	n += 1
	if n == 1:
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
	elif n == 20:
		seed(3)
		var count := int(OS.get_cmdline_user_args()[0])
		var bag: RefCounted = main.inventory
		var list := []
		for k in count:
			var item: Dictionary = main.loot.make_item(["siradan", "buyulu", "nadir", "set", "benzersiz"][k % 5], 10 + k % 50)
			item["tanimli"] = true
			list.append(item)
		print("eşya: %d" % count)
		_ms("toplu ekleme", bag.add_all.bind(list))
		_ms("bir eşya alma", func() -> void: bag.add(list[0].duplicate(true)))
		_ms("topla", bag.sort)
		_ms("ilk kayıt", main.save_game)
		_ms("kayıt", main.save_game)
		print("kayıt boyu: %d KB" % (FileAccess.get_file_as_string("user://save.json").to_utf8_buffer().size() / 1024))
		var save: GDScript = load("res://game/scripts/core/save.gd")
		save.Roster._cache.clear()
		_ms("kaydı okuma", func() -> void: save.read())
		var screen: Node = main.get_node("Ui/Envanter")
		_ms("çanta açma", screen.toggle)
		_ms("eşya seçme", func() -> void: screen.select({"sira": 3}))
		_ms("süzgeç", func() -> void: screen._filter("silah"))
		_ms("dibe kaydırma", func() -> void: screen._grid._bar.value = 1e9)
		_ms("çanta kapama (kayıt)", screen.toggle)
		_ms("satıcı açma", func() -> void: main.town.screen.open("satici"))
		_ms("eşya satma", func() -> void: main.town.screen._sell(5))
		main.town.screen.close()
		_ms("tezgâh açma", main.town.screen.bench.open)
		return true
	return false
