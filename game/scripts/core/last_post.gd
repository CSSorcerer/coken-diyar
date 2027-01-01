extends Node3D
## Son teslimat (GDD 16 "Sonlar", 17 `son: teslim`): Müdür'ün masası ve kapısı, diz çökmüş Müdür'e koliyi verme, hikâye ekranı ve bölgenin kalan hâli.
## Dövüş kuralı enemies/last_master.gd'de, görüntüsü fx/last_scene.gd'de, resimli sayfalar ui/ending_screen.gd'dedir.
## Akış: diz çöker -> teslim et (F, tık, dokunuş) -> [Cehennem: seçim] -> koliyi alır -> hikâye -> gider, kapı açılır, saat vurur -> perde kapanışı.

## Oyun bitti: teslim edildi, kayıt yazıldı. Yeni zorluğu açacak olan buna bağlanır. `attempt` 0-2; `ending` "teslim", "iade" ya da "".
signal game_finished(attempt: int, ending: String)

const Office := preload("res://game/scripts/map/last_office.gd")
const EndingScreen := preload("res://game/scripts/ui/ending_screen.gd")
const Glow := preload("res://game/scripts/fx/glow.gd")
const MAP := "MAP_021"
const BOSS := "BOS_004"
const OFFER := "LETTER_DELIVER" ## Emanetler (quests/keepsakes.gd) mektup sanır: yanında durunca düğme çıkar, F ve tık çalışır; okununca road.gd buraya yollar.
const DESK := Vector3(0, 0, -10.1)
const DOOR := Vector3(0, 0, -12.35)
const TAKE := [1.5, 1.7, 3.5] ## Koliyi alışın hikâyeden önce görünen kısmı (sn), denemeye göre.
const TIERS := ["normal", "kabus", "cehennem"] ## Kahramanın zorluğu (denge.json zorluk.siralama) -> kaçıncı deneme.
const STRIKE := 2.2 ## İki vuruş arası (sn).

enum { FIGHT, KNEEL, OFFERED, TAKING, STORY, OVER }

var main: Node3D
var screen := EndingScreen.new()
var state := FIGHT
var ending := "" ## "teslim" ya da "iade"; ilk iki denemede "".
var forced := -1 ## Sınama ve resim araçları denemeyi buradan verir.
var _attempt := 0 ## Teslim edilen deneme: kapanış sözü ve vuruş sayısı.
var _place := ""
var _left := 0.0
var _parts := {} ## Masa, zarf, kanatlar, ışık.
var _open := 0.0 ## Kapının ve zarfın açıklığı.
var _strikes := 0
var _strike := 0.0

func setup(main_node: Node3D) -> void:
	main = main_node
	main.get_node("Ui").add_child(screen)
	screen.finished.connect(_told)
	screen.chosen.connect(_choose)

## Kaçıncı deneme (0-2): kahramanın zorluğu; zorluğu olmayan kayıtta ilk deneme.
func attempt() -> int:
	if forced >= 0:
		return forced
	return maxi(TIERS.find(main.hero.get("difficulty")), 0)

## Perdenin kapanış sözü saatin vuruşuna uyar: bir, iki, üç; iadede ayrı (road.gd).
func close_key(key: String) -> String:
	if main.map_id != MAP or _attempt == 0:
		return main.Hero.World.page(key)
	return "%s_%d" % [key, 2 if _attempt == 1 else (3 if ending == "teslim" else 4)]

func _process(delta: float) -> void:
	if main == null:
		return
	var place := "%s%d" % [main.map_id, main.map_seed]
	if place != _place:
		_place = place
		_build()
	visible = main.map_id == MAP and not main.town.inside
	if not visible:
		return
	_sway(delta)
	var swarm: RefCounted = main.swarm_view.swarm
	var boss: int = swarm.boss_index()
	if boss < 0 or not swarm.mind[boss].has("diz"):
		if state in [KNEEL, OFFERED]: # Sınama ya da yeniden kurulan bölge.
			state = FIGHT
		return
	match state:
		FIGHT:
			state = KNEEL
			if main.traps.land.by.has("kadran"):
				main.traps.land.by["kadran"].rest()
			Audio.music_box.stage = 5 # Tik ve hep bir nota eksik kalan ezgi.
		KNEEL:
			if float(swarm.mind[boss]["diz"]) >= 3.0:
				state = OFFERED
				var at: Vector3 = swarm.pos[boss] + Vector3(0, 0, 0.9)
				main.get_node("Emanetler")._put(OFFER, {"renk": "ffd070"}, at if main.room.is_walkable(at) else swarm.pos[boss], true)
		OFFERED:
			if main.town.near == "nesne": # Müdür'ün son sözü düğmeyi örtmesin.
				main.town._message_left = 0.0
		TAKING:
			_left -= delta
			if _left <= 0.0:
				state = STORY
				Audio.music_box.sting(Audio.config["son"])
				screen.tell(attempt(), ending, main.class_id, main.hero.title)

# --- Teslim ---

## Oyuncu düğmeye bastı (road.gd read_letter).
func deliver() -> void:
	if state != OFFERED:
		return
	main.get_node("Emanetler").set_deferred("_told", 0.0) # "Mektup buldun" satırı görünmesin.
	if attempt() == 2:
		state = STORY
		Audio.music_box.sting(Audio.config["son"])
		screen.choose()
	else:
		_take()

func _choose(what: String) -> void:
	ending = what
	if what == "iade": # Koli onun eline hiç geçmez.
		screen.tell(2, what, main.class_id, main.hero.title)
	else:
		_take()

func _take() -> void:
	state = TAKING
	_left = TAKE[attempt()]
	var swarm: RefCounted = main.swarm_view.swarm
	var boss: int = swarm.boss_index()
	swarm.Moves.play(swarm.mind[boss], "receive", INF)
	main.player.get_node("Model").salute()
	main.get_node("Olaylar").parts["last_scene"].receive(swarm.pos[boss], attempt() == 2)
	swarm.did.emit("koli_alir", swarm.pos[boss], {"id": BOSS})

## Hikâye bitti: kapı açılır, saat denemenin sayısı kadar vurur, Müdür gider; ganimet ve perde kapanışı `removed`dan sonra kendiliğinden gelir.
func _told() -> void:
	state = OVER
	var journey: RefCounted = main.hero.journey
	_attempt = attempt()
	journey.deneme = maxi(journey.deneme, _attempt + 1)
	if ending != "":
		journey.son = ending
	main.Hero.World.learn(main.hero.difficulty, journey) # Dünya bir adım daha gerçek (core/world.gd).
	_strikes = _attempt + 1
	_strike = 0.8
	var swarm: RefCounted = main.swarm_view.swarm
	var boss: int = swarm.boss_index()
	if boss >= 0:
		var stays := ending == "teslim"
		var look: Dictionary = swarm.look[boss]
		if stays:
			look.merge({"yavas": 0.82, "sakla": 4.4, "kor": 99.0}, true)
		else:
			look.erase("size") # Hikâye boyunca gitti: gövdesi kalmaz.
		main.get_node("Olaylar").parts["last_scene"].leave(swarm.pos[boss], stays)
		swarm.mind[boss]["teslim"] = true
		swarm._remove(boss, false)
	main.save_game()
	game_finished.emit(_attempt, ending)

# --- Masa, zarf, kapı ---

func _build() -> void:
	for child in get_children():
		child.queue_free()
	_parts.clear()
	state = FIGHT
	ending = ""
	_open = 0.0
	_strikes = 0
	if main.map_id != MAP:
		return
	_parts = {"masa": Office.desk(), "zarf": Office.envelope(), "sol": Office.leaf(-1.0), "sag": Office.leaf(1.0)}
	_parts["masa"].position = DESK
	_parts["zarf"].position = DESK + Vector3(0.12, 0.985, 0.14)
	_parts["zarf"].rotation.y = -0.22
	_parts["zarf"].scale = Vector3.ONE * 1.25
	_parts["sol"].position = DOOR + Vector3(-1.45, 0.02, 0)
	_parts["sag"].position = DOOR + Vector3(1.45, 0.02, 0)
	for node: Node3D in _parts.values():
		add_child(node)
	var light := Glow.disc(Color(1.0, 0.8, 0.45, 0.9), 4.2)
	light.position = DOOR + Vector3(0, 0.02, 1.4)
	light.visible = false
	add_child(light)
	_parts["isik"] = light

## Zarf hiçbir darbede kıpırdamaz; yalnız son sahnede kapağı kalkar. İçi okunmaz.
func _sway(delta: float) -> void:
	if state != OVER or _parts.is_empty():
		return
	_open = minf(_open + delta * 0.45, 1.0)
	var ease := smoothstep(0.0, 1.0, _open)
	_parts["zarf"].get_node("Kapak").rotation.x = -2.5 * ease
	_parts["sol"].rotation.y = -1.9 * ease
	_parts["sag"].rotation.y = 1.75 * ease
	_parts["isik"].visible = true
	_parts["isik"].scale = Vector3.ONE * (0.2 + ease + 0.04 * sin(Time.get_ticks_msec() * 0.003))
	if _strikes > 0:
		_strike -= delta
		if _strike <= 0.0:
			_strike = STRIKE
			_strikes -= 1
			main.camera.shake(0.25)
			Audio.event("saat_vurur", main.player.position)
			main.get_node("Olaylar").gust(Vector3.ZERO, 20.0, 1.2, 1.8)
