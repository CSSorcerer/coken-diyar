extends SceneTree
## Baştan sona gerçek oyun ölçümü (T-F16): bot 1. seviyeden başlar, kendi düşürdüğü eşyayı kuşanır, kendi altınıyla iksir alır, ölünce kasabadan yürür.
## `XDG_DATA_HOME=$(mktemp -d) KAHRAMAN=CHR_002 SON=<klasör> godot --headless --fixed-fps 60 --script tools/denge_sefer.gd -- <ağaç> [ilk bölge sırası 0-15] [son sıra] [zorluk]`
## Her bölgenin sonunda kahraman SON klasörüne `<sınıf>_<ağaç>_<zorluk>_<bölge>.json` olarak yazılır; ortadan başlayan sefer bir öncekini okur (yoksa beklenen kuşamla kurulur).
## HIZLI=1: savaşa karışmayan görünüş düğümleri (hava, harita, gösterge, ses olayları, köylüler) durur; üçte bir hızlanır. Bütün tur ve tablo: tools/denge_tur.sh.
## Bot haritayı bilir ve konuşmaz: süre insanınkinden kısadır (x1,5-2). `akil` tools/sefer_akil.gd'dedir.

const ROUTE := ["MAP_009", "MAP_001", "MAP_007", "MAP_008", "MAP_012", "MAP_002", "MAP_013", "MAP_014", "MAP_016", "MAP_003", "MAP_017", "MAP_018", "MAP_004", "MAP_006", "MAP_005", "MAP_021"]
const LEVELS := [1, 4, 7, 9, 10, 12, 14, 15, 16, 17, 18, 19, 20, 22, 23, 24] ## Kayıt yoksa giriş seviyesi.
const QUESTS := {"MAP_009": ["QST_001", "QST_005"], "MAP_001": ["QST_002", "QST_007"], "MAP_007": ["QST_003", "QST_008"], "MAP_008": ["QST_004"], "MAP_012": ["QST_010"], "MAP_002": ["QST_011", "QST_012"], "MAP_013": ["QST_013"], "MAP_014": ["QST_014"],
	"MAP_016": ["QST_015"], "MAP_003": ["QST_016", "QST_017"], "MAP_017": ["QST_018"], "MAP_018": ["QST_019"], "MAP_004": ["QST_020", "QST_021"], "MAP_006": ["QST_022"], "MAP_005": ["QST_023"], "MAP_021": ["QST_024"]} ## Bölge bitince alınan ödüller.
const Outfit := preload("res://tools/kusam.gd")
const Duel := preload("res://tools/denge_dovus.gd")
const Wit := preload("res://tools/sefer_akil.gd")
const Save := preload("res://game/scripts/core/save.gd")
const Trade := preload("res://game/scripts/items/trade.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const SHOW := ["atmosphere", "auto_quality", "automap", "hud", "hud_belt", "damage_numbers", "sound_events", "villager", "life_koy", "banner", "office_strip"] ## HIZLI=1'de duran betikler.

var main: Node
var wit: RefCounted
var tree := ""
var stage := 0
var last := 15
var tier := "normal"
var n := 0
var t := 0
var fight := 0
var first := 0
var deaths := 0
var trips := 0
var lost := 0.0
var spent := 0
var _hp := 0.0
var _least := 9999
var _since := 0
var _dead := false
var _still := 0
var _from := Vector3.ZERO
var _by := {}
var _entry := []
var _loot: Variant = null ## Gidilen ganimet; `_left`: bir kez denenenler.
var _left := {}

func _process(_delta: float) -> bool:
	if main == null:
		return _open()
	n += 1
	if n < 4:
		return false
	if n == 4:
		main.player.health.died.connect(func() -> void: _dead = true)
		_begin()
		return false
	t += 1
	main.road._cues.clear()
	if main.road.act_screen._panel:
		main.road.act_screen.close()
	paused = false
	if _dead:
		_die()
		return false
	var health: RefCounted = main.player.health
	if _hp > health.hp:
		var near: Array[Vector3] = main.swarm_view.swarm.nearest(main.player.position, 30.0, 1)
		var who := "?"
		if not near.is_empty():
			who = main.swarm_view.swarm.kind[main.swarm_view.swarm.pos.find(near[0])]
		_by[who] = _by.get(who, 0.0) + (_hp - health.hp) / health.max_hp
		lost += (_hp - health.hp) / health.max_hp
	_play()
	_hp = health.hp
	return _done()

func _open() -> bool:
	var args := OS.get_cmdline_user_args()
	tree = args[0]
	stage = int(args[1]) if args.size() > 1 else 0
	last = int(args[2]) if args.size() > 2 else 15
	tier = args[3] if args.size() > 3 else "normal"
	seed(int(OS.get_environment("TOHUM")) if OS.has_environment("TOHUM") else 7)
	(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
	(load("res://tools/kahraman.gd") as GDScript).pick()
	var old := _file(stage - 1)
	if stage == 0 and tier != "normal":
		old = _file(15, {"kabus": "normal", "cehennem": "kabus"}[tier])
	if (stage > 0 or tier != "normal") and FileAccess.file_exists(old):
		var held: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(old))
		held["kahraman"]["denemeler"] = ["normal", "kabus", "cehennem"]
		held["kahraman"]["zorluk"] = tier
		Save.write(held)
		Save.change_tier(tier)
	elif tier != "normal":
		Save.change_tier(tier)
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	if (stage > 0 or tier != "normal") and not FileAccess.file_exists(old):
		_make_up()
	return false

func _file(k: int, of := tier) -> String:
	var who := OS.get_environment("KAHRAMAN")
	return "%s/%s_%s_%s_%s.json" % [OS.get_environment("SON"), who if who != "" else "CHR_001", tree, of, ROUTE[k] if k >= 0 else "yok"]

## Kayıtsız başlangıç: beklenen seviye ve kuşam.
func _make_up() -> void:
	seed(hash([OS.get_environment("TOHUM"), stage, tier, "kuşam"]))
	var hero: RefCounted = main.hero
	hero.difficulty = tier
	hero.level = mini(LEVELS[stage] + {"normal": 0, "kabus": 23, "cehennem": 40}[tier], int(Difficulty.value("seviye_siniri", 30.0, tier)))
	hero.points = (hero.level - 1) * 5
	hero.skill_points = hero.level - 1
	main.inventory.equipped = Outfit.bag(root.get_node("Db"), main.class_id, hero.level + 1, hero).equipped
	main.inventory.gold = 1000 * stage
	main.inventory.changed.emit()

func _begin() -> void:
	wit = Wit.new(main, tree)
	_dice() # Harita ve sürü bu zarlarla kurulur; kurulurken yeniden karılanlar aşağıda bir daha bağlanır.
	main.load_map(ROUTE[stage])
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	main.mouse.set_process(false)
	_dice()
	_grow()
	_shop()
	main.player.health.hp = main.player.health.max_hp
	if OS.get_environment("HIZLI") == "1":
		for x: Node in main.find_children("*", "", true, false):
			if x.get_script() and (x.get_script() as Script).resource_path.get_file().get_basename() in SHOW:
				x.set_process(false)
				x.set_physics_process(false)
	t = 0
	fight = 0
	deaths = 0
	trips = 0
	lost = 0.0
	spent = 0
	_by = {}
	_loot = null
	_left.clear()
	wit.drunk = 0
	first = main.swarm_view.swarm.count()
	_least = first
	_since = 0
	_hp = main.player.health.hp
	_entry = [main.hero.level, main.inventory.gold]

## Oyunun kendi attığı zarlar da TOHUM'a bağlanır: aynı tohum aynı sürümde aynı koşuyu verir.
func _dice() -> void:
	seed(hash([OS.get_environment("TOHUM"), stage, tier]))
	var war: Node = main.arsenal_view.get_node("Savas")
	for part: RefCounted in [main.swarm_view.swarm, war.blows, war.powers, main.player.health, main.loot]:
		part.rng.seed = randi()

## Seviye puanlarını harcar, yetenekleri dizer.
func _grow() -> void:
	var hero: RefCounted = main.hero
	while hero.points > 0:
		if not hero.spend(["ceviklik", "canlilik", "enerji"][hero.points % 3]):
			break
	var book: RefCounted = main.skill_view.book
	var any := true
	while hero.skill_points > 0 and any:
		any = false
		for id: String in Duel.BUILDS[tree]:
			any = book.learn(id) or any
	var ready: Array = Duel.SLOTS[tree].filter(func(id: String) -> bool: return book.ranks.get(id, 0) > 0)
	for id: String in Duel.BUILDS[tree]:
		if ready.size() < 4 and not ready.has(id) and book.ranks.get(id, 0) > 0 and book.skills[id]["tur"] == "aktif":
			ready.append(id)
	for k in 4:
		book.slots[k] = ready[k] if k < ready.size() else ""

static func worth(bag: RefCounted, item: Dictionary) -> float:
	var sum := 0.0
	var gives: Dictionary = bag.stats_of(item)
	for stat: String in gives:
		sum += float(Outfit.WORTH.get(stat, 0.0)) * float(gives[stat])
	return sum

## İyisini takar; kalanı `sell` ise satar.
func _wear(sell: bool) -> void:
	var bag: RefCounted = main.inventory
	for k in range(bag.bag.size() - 1, -1, -1):
		if k >= bag.bag.size():
			continue
		var item: Dictionary = bag.bag[k]["esya"]
		if not item["tanimli"] and not sell:
			bag.identify(item)
		if item["tanimli"] and bag.items[item["item"]].has("yuva") and bag.usable(item):
			var slot: String = bag.slot_for(item)
			if slot != "" and (not bag.equipped.has(slot) or worth(bag, item) > worth(bag, bag.equipped[slot]) * 1.02):
				bag.equip(k)
	if sell:
		while not bag.bag.is_empty():
			var before: int = bag.bag.size()
			Trade.sell(bag, 0, _prices())
			if bag.bag.size() >= before:
				break

func _prices() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["fiyat"]

func _shop() -> void:
	Trade.identify_all(main.inventory)
	_wear(true)
	while main.inventory.potions("mana") > 1:
		main.inventory.belt.erase("mana")
	for k in 8:
		if main.inventory.belt.size() >= main.inventory.belt_size:
			break
		var kind := "mana" if main.inventory.potions("mana") == 0 and main.inventory.belt.size() >= main.inventory.belt_size - 1 and main.class_id != "CHR_003" else "can"
		var gold: int = main.inventory.gold
		if not Trade.buy(main.inventory, kind, _prices()):
			break
		spent += gold - main.inventory.gold

func _die() -> void:
	_dead = false
	deaths += 1
	var near := []
	for i: int in main.swarm_view.swarm.count():
		if main.swarm_view.swarm.pos[i].distance_to(main.player.position) < 9.0:
			near.append(main.swarm_view.swarm.kind[i].right(2) + ["", "ş", "B"][main.swarm_view.swarm.champion[i]])
	if OS.has_environment("AYRINTI"):
		print("   öldü %s %.1f dk sv%d çevrede %s" % [main.map_id, t / 3600.0, main.hero.level, " ".join(near)])
	var fall: Node = get_first_node_in_group("olum")
	paused = false
	fall.revive()
	main.get_node("Ui/Son").visible = false
	_shop()
	main.town.leave()
	main.mouse.set_process(false)
	_grow()
	_hp = main.player.health.hp

func _play() -> void:
	if main.hero.skill_points > 0 or main.hero.points > 0:
		_grow()
	var s: RefCounted = main.swarm_view.swarm
	if t % 20 == 0:
		while main.ground_loot.nearest_item(2.4) >= 0 and main.inventory.bag.size() < 24:
			if not main.ground_loot.pick(main.ground_loot.nearest_item(2.4)): # Çanta dolu: sat.
				_wear(true)
				break
		_wear(main.inventory.bag.size() > 14)
	if t % 90 == 1:
		wit.survey()
	var i: int = wit.prey()
	if i < 0:
		main.player.steer = Vector2.ZERO
		return
	var gap: float = Wit.flat(s.pos[i], main.player.position)
	if gap > 11.0 and main.inventory.potions("can") == 0 and main.inventory.gold >= 90 and main.inventory.portals > 0: # Kapıyla kasabaya uğrar.
		trips += 1
		t += 60 * 25
		main.inventory.portals -= int(randf() < 0.5)
		_shop()
		main.player.health.hp = main.player.health.max_hp
	if gap > 11.0 and t % 10 == 0 and _loot == null: # Yakında kalan ganimete uğrar; dört saniyede varamazsa bırakır.
		for d: Dictionary in main.ground_loot.drops:
			if not _left.has(d["node"]) and Wit.flat(d["node"].position, main.player.position) < 7.0 and wit.reachable(d["node"].position) and (d["veri"]["tur"] != "iksir" or main.inventory.belt.size() < main.inventory.belt_size):
				_loot = d["node"]
				_left[_loot] = t
				break
	if _loot != null:
		if is_instance_valid(_loot) and gap > 9.0 and t - int(_left[_loot]) < 240:
			main.player.steer = wit.go(_loot.position) if t % 10 == 0 or main.player.steer == Vector2.ZERO else main.player.steer
			return
		_loot = null
	if wit.play(i):
		fight += 1
	if t % 120 == 0: # Kıpırdayamıyor mu?
		_still = _still + 1 if Wit.flat(_from, main.player.position) < 0.5 and gap > 8.0 else 0
		_from = main.player.position
		if _still == 3:
			print("   TAKILDI? %s kahraman %s hedef %s yön %s sonraki %s itme %s karo %s" % [main.map_id, main.player.position, s.pos[i], main.player.steer, main.mouse.PathFinder.next_point(main.room, main.player.position, s.pos[i]), main.player.push, main.room.tile_at(main.player.position)])
		if _still == 8:
			print("   TAKILDI %s sv%d kahraman %s hedef %s %s (%.1f m) yol %s" % [main.map_id, main.hero.level, main.player.position, s.kind[i], s.pos[i], gap, wit.reachable(s.pos[i])])
			main.town._place(main.room.nearest_safe(s.pos[i]))

func _done() -> bool:
	var s: RefCounted = main.swarm_view.swarm
	var boss: int = s.boss_index()
	var arena: bool = main.map_id in ["MAP_008", "MAP_014", "MAP_018", "MAP_021"]
	if s.count() < _least or arena:
		_least = s.count()
		if not arena:
			_since = t
	if boss >= 0 and s.mind[boss].has("diz"):
		main.hero.gain(float(s.defs["BOS_004"]["tecrube"]) * s.power)
		main.hero.journey.mark(main.hero.journey.bosses, "BOS_004")
		boss = -1
	if arena and boss >= 0 and t < 3600 * 12 or not arena and s.count() > first * 0.12 and t < 3600 * 40 and (t - _since < 60 * 90):
		return false
	if not arena and t - _since >= 60 * 90:
		var i: int = wit.prey()
		print("   İLERLEMİYOR %s: %d kaldı, hedef %s %s yol %s kahraman %s akıl %s" % [main.map_id, s.count(), s.kind[i], s.pos[i], wit.reachable(s.pos[i]), main.player.position, str(s.mind[i]).left(160)])
		_chart(i)
	_report(boss >= 0)
	_reward()
	var out := FileAccess.open(_file(stage), FileAccess.WRITE)
	if out:
		out.store_string(JSON.stringify(Save.snapshot(main.hero, main.inventory, main.skill_view.book, "bot", main.stash, main.quests.state)))
		out.close()
	stage += 1
	if stage > last:
		quit()
		return true
	_begin()
	return false

## Takılınan yerin karo planı: K kahraman, H hedef, # geçilmez, . boş.
func _chart(i: int) -> void:
	var room: Node3D = main.room
	var me: int = room.tile_at(main.player.position)
	var it: int = room.tile_at(main.swarm_view.swarm.pos[i])
	var w: int = room.grid.width
	print("   yön %s sonraki %s daire %s itme %s" % [main.player.steer, main.mouse.PathFinder.next_point(room, main.player.position, main.swarm_view.swarm.pos[i]), str(room.solids.hit(main.player.position, 0.1)).left(200), main.player.push])
	for y in range(maxi(mini(me / w, it / w) - 3, 0), mini(maxi(me / w, it / w) + 4, room.grid.height)):
		var row := ""
		for x in range(maxi(mini(me % w, it % w) - 6, 0), mini(maxi(me % w, it % w) + 7, w)):
			var k: int = y * w + x
			row += "K" if k == me else ("H" if k == it else ("." if room.is_walkable(room.tile_center(k)) and not room.is_blocked(room.tile_center(k)) else "#"))
		print("   " + row)

func _report(failed: bool) -> void:
	var worn := 0.0
	for slot: String in main.inventory.equipped:
		worn += float(main.inventory.equipped[slot].get("seviye", 1)) / main.inventory.equipped.size()
	var keys := _by.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return _by[a] > _by[b])
	print("SEFER %-8s %s %-9s %s %s sv%2d-%2d %5.1f dk (dövüş %4.1f) ölüm %2d can %%%4d iksir %3d uğrama %2d eşya sv%4.1f (%d) altın %5d harcanan %4d kalan %d/%d  %s" % [
		tier, main.class_id, tree, main.map_id, "BİTMEDİ" if failed else "", _entry[0], main.hero.level, t / 3600.0, fight / 3600.0, deaths, roundi(lost * 100), wit.drunk, trips, worn, main.inventory.equipped.size(),
		main.inventory.gold, spent, main.swarm_view.swarm.count(), first, " ".join(keys.slice(0, 3).map(func(k: String) -> String: return "%s %d" % [k, roundi(_by[k] * 100)]))])

func _reward() -> void:
	for id: String in QUESTS.get(main.map_id, []):
		_shop()
		main.quests.state[id] = {"durum": "hazir", "sayi": 0}
		main.quests.turn_in(id, main.hero, main.inventory, main.loot)
	_shop()
