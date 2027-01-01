extends Node
## Yolculuğun akışı: boss ölünce perde kapanır ve ileri yol açılır, konağa ilk girişte yeni perde açılır,
## kesilen canavarın yanında bazen ulaşmamış bir mektup kalır, kişiler yanlarından geçince söz söyler.

const Acts := preload("res://game/scripts/core/acts.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const ActScreen := preload("res://game/scripts/ui/act_screen.gd")
const LettersScreen := preload("res://game/scripts/ui/letters_screen.gd")
const SayLines := preload("res://game/scripts/town/say_lines.gd")
const Speech := preload("res://game/scripts/town/speech.gd")
const Save := preload("res://game/scripts/core/save.gd")
const Soup := preload("res://game/scripts/quests/soup.gd")
const LastPost := preload("res://game/scripts/core/last_post.gd")
const Traces := preload("res://game/scripts/map/traces.gd")
const HUSH := 3.0 ## Boss öldükten sonraki sessizlik (sn).
const WAITS := "BEKLER_" ## Bu ekran sıradaydı ama açılamadan oyun kapandı (`journey.heard`): sonraki açılışta gösterilir.
const CHAT_EVERY := 14.0 ## Aynı kişi bu süre geçmeden kendiliğinden yeniden konuşmaz.
const OLD_BOSS := {"QST_004": "BOS_001", "QST_014": "BOS_002", "QST_019": "BOS_003", "QST_024": "BOS_004"} ## Bosslar kayda girmeden önceki kayıtlar görevden anlaşılır.

var main: Node3D
var lines := SayLines.new()
var speech := Speech.new()
var act_screen := ActScreen.new()
var letters := LettersScreen.new()
var soup := Soup.new()
var last_post := LastPost.new() ## Son teslimat (MAP_021).
var office := preload("res://game/scripts/endgame/dead_office.gd").new() ## Oyun sonu (MAP_020, MAP_022).
var _cues: Array = [] ## Sıradaki perde ekranları: [bekleme sn, anahtar].
var _open_at := -1.0 ## İleri yolun açılmasına kalan süre; < 0: beklenmiyor.
var _spoke := {} ## Kişi -> son konuştuğu an.
var _by := "" ## Şu an yanında durulan kişi.
var _sign := ""
var _clock := 0.0
var _post := {}
var _missed := {} ## Görev -> üst üste boş çıkan düşme denemesi.

func setup(main_node: Node3D) -> void:
	main = main_node
	_setup_quests()
	var ui: Node = main.get_node("Ui")
	speech.setup(main.camera)
	ui.add_child(speech)
	ui.move_child(speech, 0) # Düğmeler sözün altında kalmasın.
	ui.add_child(act_screen)
	letters.main = main
	ui.add_child(letters)
	add_child(soup)
	soup.setup(main)
	add_child(last_post)
	add_child(Traces.new())
	last_post.setup(main)
	add_child(office)
	office.setup(main)
	_post = Db.read_json("res://data/mektuplar.json")
	var journey: RefCounted = main.hero.journey
	for quest: String in OLD_BOSS:
		if main.quests.status(quest) in ["hazir", "bitti"]:
			journey.mark(journey.bosses, OLD_BOSS[quest])
	for left: String in journey.heard.duplicate():
		if left.begins_with(WAITS):
			_cues.append([0.8, left.trim_prefix(WAITS)])
	if Save.Roster.current(Save.Roster.open(Save.PATH)).has("yeni"): # Yeni açılan kahraman: koli kapıda.
		_cue(0.4, "ACT_1_OPEN")
	elif main.Hero.World.tier > 0 and journey.bosses.is_empty(): # Yeni deneme: koli yine kapıda (GDD 19).
		_cue(0.4, main.Hero.World.page("ACT_1_OPEN"))
	main.swarm_view.swarm.removed.connect(_fell)
	main.town.entered.connect(_arrived)
	_dodge.call_deferred()

func _dodge() -> void:
	speech.dodge = main.town.talk_button
	speech.below = main.town.quest_button

func _setup_quests() -> void:
	var quests: RefCounted = main.quests
	quests.defs = quests.ready(Db.all("QST_"), Db.has_id)
	quests.beaten = main.hero.journey.bosses
	quests.tier = main.Hero.World.tier
	quests.gold_rate = Difficulty.loot_factor("altin")
	quests.depth = main.hero.journey.kat
	quests.restore(Save.read().get("kahraman", {}).get("gorevler", {}))
	main.swarm_view.swarm.removed.connect(func(_at: Vector3, data: Dictionary, _dropped: bool) -> void:
		quests.on_kill(data["id"], data.get("sampiyon", false)))

func _cue(wait: float, key: String) -> void:
	var journey: RefCounted = main.hero.journey
	if journey.mark(journey.seen, key):
		_cues.append([wait, key])
		journey.mark(journey.heard, WAITS + key)

func _fell(at: Vector3, data: Dictionary, _dropped: bool) -> void:
	_check_clear.call_deferred()
	_leave_part(at, data["id"])
	if data.has("evre_esikleri"):
		_boss_fell(data["id"])
	elif randf() < float(_post["sampiyon_sans" if data.get("sampiyon", false) else "sans"]):
		_leave_letter(at)

## Görevin aradığı parça bazen kesilenin yanında kalır; her boş dönüşte olasılık artar, kimse sonsuza dek beklemez.
func _leave_part(at: Vector3, beast: String) -> void:
	for id: String in main.quests.state:
		var def: Dictionary = main.quests.defs[id]
		if main.quests.status(id) != "aktif" or def.get("dusurur", "") != beast:
			continue
		var luck := float(def["dusme_sans"]) + float(def.get("dusme_artis", 0.0)) * int(_missed.get(id, 0))
		_missed[id] = int(_missed.get(id, 0)) + 1
		if randf() < luck and main.get_node("Emanetler").drop_part(id, main.room.nearest_safe(at)):
			_missed[id] = 0

func _check_clear() -> void:
	if main.swarm_view.swarm.count() == 0:
		main.quests.on_clear(main.map_id)

## Arenadaki boss öldü: önce sessizlik, sonra perde sözü, sonra ileri yol.
func _boss_fell(id: String) -> void:
	var act := Acts.arena_of(main.map_id)
	if act == 0:
		_extra_fell(id)
		return
	var journey: RefCounted = main.hero.journey
	var boss: String = Acts.act(act)["boss"]
	journey.mark(journey.bosses, boss)
	main.Hero.World.learn(main.hero.difficulty, journey)
	main.quests.on_boss(boss)
	main.Hero.Difficulty.boss_fell(main, boss)
	var hush := float(Acts.act(act).get("sessizlik_sn", HUSH)) # Uzun ölüm sahnesi bitmeden söz açılmaz.
	_cue(hush, last_post.close_key("ACT_%d_CLOSE" % act))
	if way_on() != "":
		_open_at = hush

## Ek boss (GDD 17): perdeyi kapatmaz; yenildiği yazılır, görevi sayar, kendi yerindeyse konağın yolu açılır.
func _extra_fell(id: String) -> void:
	if not Acts.extras(Db).any(func(e: Dictionary) -> bool: return e["boss"] == id):
		return
	var journey: RefCounted = main.hero.journey
	journey.mark(journey.bosses, id)
	main.quests.on_boss(id)
	main.save_game.call_deferred()
	var here := Acts.extra_of(Db, main.map_id)
	if not here.is_empty():
		_open_at = float(here.get("sessizlik_sn", HUSH))

## Görevi alınan ek boss'un taşı uyanır (GDD 17 "Ek bosslar").
func _wake_stones() -> void:
	for e: Dictionary in Acts.extras(Db):
		if e.has("konak") and main.quests.status(e["gorev"]) != "yok" and not main.hero.waypoints.has(e["harita"]):
			main.hero.waypoints.append(e["harita"])
			main.town.say(tr("UI_EXTRA_OPEN") % tr(String(e["harita"]) + "_NAME"), 5.0)

## Arenadan ileriye giden yol; sıradaki perde açık değilse "".
func way_on() -> String:
	var extra := Acts.extra_of(Db, main.map_id)
	if not extra.is_empty():
		return extra["konak"] if extra.has("konak") and main.hero.journey.bosses.has(extra["boss"]) else ""
	var act := Acts.arena_of(main.map_id)
	if act == Acts.all().size() and main.hero.journey.bosses.has(Acts.act(act)["boss"]) and Db.has_id(Acts.act(act)["konak"]):
		return Acts.act(act)["konak"] # Son perde: yol eve döner.
	if act == 0 or not Acts.is_open(Db, act + 1) or not main.hero.journey.bosses.has(Acts.act(act)["boss"]):
		return ""
	return Acts.door(Db, act + 1)

func _open_way() -> void:
	main.exit_at = main.room.farthest(main.start_at)
	if main.traps.land.by.has("sokak"): # Oturan ev yolun üstünde kalmasın.
		main.exit_at = main.traps.land.by["sokak"].way_out(main.exit_at)
	main.room.protect(main.exit_at)
	main.exit_marker.position = main.exit_at
	main.exit_marker.visible = not main.town.inside
	main.camera.shake(0.35)
	Audio.play("SFX_011", 0.7)

func _arrived() -> void:
	var here: String = main.town.settlement.place
	_by = ""
	_sign = ""
	if here != "":
		_cue(0.7, main.Hero.World.page("ACT_%d_OPEN" % Acts.of_map(Db, here)))

# --- Mektup ---

func next_letter() -> String:
	var pool: Array = _post["perde"].get(str(Acts.of_map(Db, main.map_id)), [])
	for id: String in pool:
		if not main.hero.journey.letters.has(id):
			return id
	return ""

func _leave_letter(at: Vector3) -> void:
	var id := next_letter()
	if id != "":
		main.get_node("Emanetler").drop_letter(id, main.room.nearest_safe(at))

func read_letter(id: String) -> void:
	if id == LastPost.OFFER: # Okunan mektup değil: kolinin kendisi veriliyor.
		last_post.deliver()
		return
	var journey: RefCounted = main.hero.journey
	journey.mark(journey.letters, id)

# --- Söz ---

func speak(person: Dictionary) -> void:
	var id: String = person["veri"]["id"]
	var key: String = lines.next(id, main.class_id, main.hero.journey, main.quests)
	if key != "":
		say_as(id, key)

## Kişinin ağzından belli bir söz (görev teslimi).
func say_as(id: String, key: String) -> void:
	for person: Dictionary in main.town.people:
		if person["veri"]["id"] == id:
			_spoke[id] = _clock
			person["dugum"].talk()
			speech.say(id, tr(id + "_NAME"), tr(key), person["konum"] + Vector3(0, person["dugum"].tall + 0.35, 0))

func _process(delta: float) -> void:
	if main == null:
		return
	_clock += delta
	main.quests.tick(delta, main.town.inside)
	if _open_at >= 0.0 and not main.town.inside:
		_open_at -= delta
		if _open_at < 0.0 and way_on() != "":
			_open_way()
	if not _cues.is_empty():
		_cues[0][0] -= delta
		if _cues[0][0] <= 0.0 and not get_tree().paused:
			var page: String = _cues.pop_front()[1]
			main.hero.journey.heard.erase(WAITS + page)
			act_screen.open(page)
	if not main.town.inside:
		speech.hush()
		return
	_wake_stones()
	_listen()

## Yanına varılan kişi konuşur; uzaklaşınca susar. Tabela da böyle okunur.
func _listen() -> void:
	var near: String = main.town.near
	if near != _by:
		_by = near
		main.quests.on_reach(near)
		if speech.speaker != "" and speech.speaker != near:
			speech.hush()
		for person: Dictionary in main.town.people:
			if person["veri"]["id"] == near and person["veri"]["gorev"] != "sandik" and _clock - float(_spoke.get(near, -100.0)) > CHAT_EVERY:
				speak(person)
	var read := ""
	for board: Dictionary in main.town.settlement.signs:
		if board["yer"].distance_to(main.player.position) < 2.4:
			read = board["anahtar"]
			if main.town.fallen != "" and SayLines.exists(read + "_FELL"): # Düşen dönünce tahta silinir (GDD 16, satır 23).
				read += "_FELL"
	if read != _sign:
		_sign = read
		if read != "":
			main.get_node("Emanetler").tell(tr(read))
