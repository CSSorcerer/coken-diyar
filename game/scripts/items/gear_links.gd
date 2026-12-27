extends RefCounted
## Eşya, savaş, görev nesnesi ve ölüm bağlarını kurar; main.gd bunu bir kez çağırır.

const War := preload("res://game/scripts/combat/war.gd")
const Fall := preload("res://game/scripts/core/fall.gd")
const Keepsakes := preload("res://game/scripts/quests/keepsakes.gd")
const Bench := preload("res://game/scripts/ui/bench_screen.gd")
const Trade := preload("res://game/scripts/items/trade.gd")
const Loot := preload("res://game/scripts/items/loot.gd")
const Save := preload("res://game/scripts/core/save.gd")

static func connect_all(main: Node3D, denge: Dictionary) -> void:
	var words: Array = Db.read_json("res://data/run_sozleri.json")["sozler"]
	for bag: RefCounted in [main.inventory, main.stash]:
		bag.words = words
	main.inventory.wearer = main.hero
	_new_hero(main)
	main.loot.level = Loot.level_of(Db.get_data(main.map_id))
	main.room.rebuilt.connect(func(_seed: int) -> void: main.loot.level = Loot.level_of(Db.get_data(main.map_id)))
	# Güç ya da seviye artınca kuşanılanın şartı yeniden sorulur.
	var known := [0, 0]
	main.hero.changed.connect(func() -> void:
		var now := [main.hero.level, int(main.hero.spent["guc"])]
		if now != known:
			known.assign(now)
			main.inventory.changed.emit())
	var war := War.new()
	main.arsenal_view.add_child(war)
	war.setup(main, denge)
	var fall := Fall.new()
	main.add_child(fall)
	fall.setup(main, denge)
	var things := Keepsakes.new()
	things.name = "Emanetler"
	main.add_child(things)
	things.setup(main)
	var bench := Bench.new()
	bench.name = "Tezgah"
	bench.main = main
	bench.prices = denge["fiyat"]
	main.get_node("Ui").add_child(bench)
	main.town.screen.bench = bench
	main.town.entered.connect(func() -> void: _restock(main, denge))
	_restock(main, denge)
	main.inventory.changed.emit()

## Sahadan her dönüşte tezgâh yenilenir.
static func _restock(main: Node3D, denge: Dictionary) -> void:
	main.town.screen.stock = Trade.restock(main.loot, denge["fiyat"], main.hero.level)

## Yeni açılan kahraman ortak sandığı ve adını bulur.
static func _new_hero(main: Node3D) -> void:
	if main.hero.title != "":
		return
	main.hero.title = Save.active_name()
	if main.stash.bag.is_empty():
		Save._fill(main.stash, Save.Roster.open(Save.PATH)["sandik"].duplicate(true))
