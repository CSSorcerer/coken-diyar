extends Node
## Oyun sonu (GDD 19): Ölü Mektuplar Dairesi'nin (MAP_020) akışı, mektup koleksiyonunun kapanışı ve Kayıp Eşya'nın (MAP_022) girişi.
## Kat: payı kadar canavar kesilince merdiven açılır; başında ya inilir ya koli alınıp çıkılır. İnilen katların kolisi yukarı postalanmıştır:
## ölünce yalnız o katınki gider. Postalananlar `journey.emanet`te bekler (kayıtta), konağa girince verilir.

const Floor := preload("res://game/scripts/endgame/office_floor.gd")
const Notes := preload("res://game/scripts/endgame/office_notes.gd")
const Screen := preload("res://game/scripts/endgame/office_screen.gd")
const Strip := preload("res://game/scripts/endgame/office_strip.gd")
const Hall := preload("res://game/scripts/endgame/office_hall.gd")
const LettersClose := preload("res://game/scripts/endgame/letters_close.gd")
const MAP := "MAP_020"
const LOST := "MAP_022"
const QUEST := "QST_026"
const HUB := "MAP_019"

var main: Node3D
var n := 0 ## Bulunulan kat; 0: dairede değil.
var next := 1 ## Sıradaki kurulacak kat.
var order: Array = [] ## Bu inişin şerh sırası.
var active: Array = []
var kinds: Array = [] ## Bu katın canavar türleri.
var total := 0
var sent := 0 ## Bu katta teslim edilen (kesilen).
var cleared := false
var parcel: Dictionary: ## Biten katın kolisi: {"altin", "esyalar", "mektup"}. Yolculukta durur: oyun kapansa da kayıttadır.
	get: return main.hero.journey.koli
	set(value): main.hero.journey.koli = value
var waiting := true ## Sıradaki gidişte kat yeni kurulur (iniş bitti ya da hiç başlamadı).
var cfg := {}
var notes := Notes.new()
var screen := Screen.new()
var strip := Strip.new()
var closing := LettersClose.new()
var hall := Hall.new() ## Her beşinci kat.
var rng := RandomNumberGenerator.new()
var _settle := false ## Bölge yeni kuruldu, ilk karede düzenlenir.
var _picked := false
var _near := ""

func setup(main_node: Node3D) -> void:
	main = main_node
	notes.hook(main)
	var ui: Node = main.get_node("Ui")
	strip.setup(self)
	ui.add_child(strip)
	ui.move_child(strip, ui.get_node("Hud").get_index())
	screen.office = self
	ui.add_child(screen)
	closing.setup(self)
	ui.add_child(closing)
	main.swarm_view.swarm.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void:
		sent += int(n > 0 and hall.counts(data)))
	main.player.health.died.connect(func() -> void:
		if n > 0: # Yalnız bu katın kolisi gider.
			parcel = {}
			waiting = true
			main.save_game()) # Kapatıp açmak ölümü geri almasın.
	main.town.entered.connect(hand_over)

## Yarım kalan iniş sürüyor mu?
func running() -> bool:
	return n > 0 and not waiting

## main.gd load_map: bölgenin o gidişteki hâli. Daire dışında veri olduğu gibi döner.
func plan(map: Dictionary) -> Dictionary:
	_settle = true
	if not map.has("kademe"):
		n = 0
		waiting = true
		return map
	cfg = map["kademe"]
	rng.randomize()
	if order.is_empty():
		order = Floor.shuffled(cfg, rng)
	n = next
	waiting = false
	cleared = false
	sent = 0
	bank()
	active = Floor.notes(order, n, cfg)
	var here := Hall.plan(map, Db.get_data(cfg["salon"]["harita"]), n) if Hall.due(n, cfg) else Floor.plan(map, n, active, rng)
	hall.enter(n, cfg, here)
	kinds = here["dusmanlar"]
	return here

func deepest() -> int: return main.hero.journey.kat

# --- Yol ---

## town.travel: daireye yeni gidişte kat sorulur; doğruysa yolculuk ekranın cevabını bekler.
func gate(map: String) -> bool:
	if map != MAP or (main.map_id == MAP and running()):
		return false
	if _picked:
		_picked = false
		return false
	cfg = Db.get_data(MAP)["kademe"]
	var list := Floor.landings(deepest(), cfg)
	order = []
	if list.size() < 2:
		next = 1
		return false
	screen.choose(list)
	return true

func start(at: int) -> void:
	next = at
	_picked = true
	main.town.travel(MAP)

## town.descend: katın merdiveninde ekran açılır.
func at_door() -> bool:
	if n == 0 or not cleared or hall.door >= 0.0:
		return false
	screen.floor_done()
	return true

func go_down() -> void:
	bank()
	next = n + 1
	main.town.pass_to(MAP)

func leave() -> void:
	bank()
	waiting = true
	main.town.enter(Vector3.INF, HUB)
	main.save_game()

## Gizli bölgenin dolabı (map/mechanics/tales_city.gd).
func open_drawer() -> void:
	if Packs.open_road(LOST, open_drawer):
		main.town.pass_to(LOST)

func door_text() -> String: return tr("UI_OFFICE_DOOR")

func suffix() -> String:
	return " · %s %d" % [tr("UI_FLOOR"), n] + (" · " + tr("MAP_030_NAME") if hall.here else "") if n > 0 and main.map_id == MAP else ""

# --- Kat ---

func _process(delta: float) -> void:
	if main == null or main.town.settlement == null:
		return
	if _settle:
		_settle = false
		_arrive()
	_open_office()
	if main.town.inside:
		if main.town.near != _near: # Çanta doluyduysa memurun yanında yeniden sorulur.
			_near = main.town.near
			if _near == "NPC_012":
				hand_over()
		return
	if n == 0:
		return
	notes.tick(delta)
	if hall.opens(delta):
		_open_stairs()
	if not cleared and total > 0 and sent >= Floor.quota(total, cfg):
		clear_floor()

func left() -> int:
	return maxi(Floor.quota(total, cfg) - sent, 0)

func _arrive() -> void:
	if n == 0:
		notes.end()
		if main.map_id == LOST:
			main.get_node("Emanetler").tell(tr("SIGN_13"))
			Floor.lost_names(main.swarm_view.swarm)
		return
	total = main.swarm_view.swarm.count()
	main.exit_at = Vector3.INF # Merdiven kat bitince açılır.
	main.exit_marker.visible = false
	notes.begin(hall.working(active, cfg), cfg)
	strip.show_slip(Floor.fresh(order, n, cfg))

func clear_floor() -> void:
	cleared = true
	var journey: RefCounted = main.hero.journey
	journey.kat = maxi(journey.kat, n)
	parcel = Floor.reward(main.loot, n, active, cfg, main.Hero.Difficulty.loot_factor("altin") * Floor.strength(n, cfg))
	var letter := missing_letter()
	if letter != "":
		parcel["mektup"] = letter
	main.quests.depth = journey.kat
	main.quests.on_clear(MAP)
	main.save_game()
	if hall.here: # Koli hazırdır; merdiven, makinenin son sahnesinden sonra açılır.
		hall.door = float(cfg["salon"]["kapi_sn"])
	else:
		_open_stairs()

func _open_stairs() -> void:
	main.road._open_way()
	Audio.event("damga_basilir", main.player.position)
	main.town.say(tr("UI_OFFICE_CLEAR"), 4.0)

## Dairenin rafında bekleyen ilk okunmamış mektup; hepsi okunduysa "".
func missing_letter() -> String:
	var pool: Dictionary = Db.read_json("res://data/mektuplar.json")["perde"]
	for act: String in pool:
		for id: String in pool[act]:
			if not main.hero.journey.letters.has(id):
				return id
	return ""

## Koli yukarı postalanır: artık ölünce gitmez.
func bank() -> void:
	if parcel.is_empty():
		return
	var journey: RefCounted = main.hero.journey
	journey.emanet_altin += int(parcel["altin"])
	journey.emanet.append_array(parcel["esyalar"])
	if parcel.has("mektup"):
		journey.mark(journey.letters, parcel["mektup"])
	parcel = {}

## Konakta ya da köyde: bekleyen koliler çantaya. Sığmayan memurda kalır.
func hand_over() -> void:
	bank() # Dönüş kapısıyla gelen de, kat bitince oyunu kapatan da biten katın kolisini alır.
	var journey: RefCounted = main.hero.journey
	if journey.emanet.is_empty() and journey.emanet_altin == 0:
		return
	var bag: RefCounted = main.inventory
	var gold: int = journey.emanet_altin
	bag.gold += gold
	journey.emanet_altin = 0
	var given := 0
	var kept: Array = []
	for item: Dictionary in journey.emanet:
		if bag.add(item):
			given += 1
		elif bag.items.has(item.get("item", "")):
			kept.append(item)
	journey.emanet = kept
	bag.changed.emit()
	if given > 0 or gold > 0:
		main.get_node("Emanetler").tell(tr("UI_OFFICE_HANDED") % [given, gold] + ("" if kept.is_empty() else " " + tr("UI_OFFICE_KEPT") % kept.size()))
		Audio.event("al_esya", main.player.position)
	elif not kept.is_empty():
		main.get_node("Emanetler").tell(tr("UI_OFFICE_KEPT") % kept.size())
	main.save_game()

## Görev alınınca dairenin geçit taşı uyanır.
func _open_office() -> void:
	if main.quests.status(QUEST) == "aktif" and not main.hero.waypoints.has(MAP):
		main.hero.waypoints.append(MAP)
		main.town.say(tr("UI_OFFICE_OPEN"), 4.0)
