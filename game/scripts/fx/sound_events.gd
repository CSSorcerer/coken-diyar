extends Node
## Oyunun olaylarını sese bağlar (GDD 09, 15). Var olan sinyalleri dinler; sinyali olmayan anları sound_watch.gd ve
## creature_sounds.gd gözler. feedback.gd'den ÖNCE kurulur: aynı anın eski Audio.play çağrısı kendiliğinden susar.

const Watch := preload("res://game/scripts/fx/sound_watch.gd")
const Creatures := preload("res://game/scripts/fx/creature_sounds.gd")
const TileGrid := preload("res://game/scripts/map/tile_grid.gd")

var main: Node
var audio: Node
var creatures := Creatures.new()
var watch := Watch.new()
var _stinger := 0.0 ## Boss düştükten sonra zafer ezgisine kalan süre.

static func hook(main_node: Node, player_of_sound: Node) -> void:
	var me: Node = load("res://game/scripts/fx/sound_events.gd").new()
	main_node.add_child(me)
	me.setup(main_node, player_of_sound)

func setup(main_node: Node, player_of_sound: Node) -> void:
	main = main_node
	audio = player_of_sound
	process_mode = Node.PROCESS_MODE_ALWAYS
	audio.listener = main.player
	audio.voice = main.player.get_node("Model").body_word("ses")
	audio.music_box.hush()
	audio.music_box.stage = 1
	audio.ambience.lamps = lit_lamps
	audio.ambience.danger = func() -> bool: return audio.music_box.mood != "sakin"
	creatures.setup(main, audio)
	watch.setup(main, audio)
	_fight()
	_ground()
	_loot()
	_wreck.call_deferred()
	get_tree().node_added.connect(watch.button)
	for node in main.get_node("Ui").find_children("*", "BaseButton", true, false):
		watch.button(node)

func _exit_tree() -> void:
	audio.listener = null
	audio.ambience.lamps = Callable()
	audio.ambience.danger = Callable()

func lit_lamps() -> Array:
	var out: Array = []
	for lamp: Dictionary in main.town.current_floor().painted.lanterns:
		if lamp["acik"]:
			out.append(lamp["yer"])
	return out

func _process(delta: float) -> void:
	audio.enter(main.town.current_floor().painted.look)
	watch.tick(delta)
	if not get_tree().paused and not main.town.inside:
		creatures.tick(delta)
	if _stinger > 0.0:
		_stinger -= delta
		if _stinger <= 0.0:
			audio.music_box.sting(audio.config["zafer"])

# --- Dövüş ---

func _fight() -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	swarm.struck.connect(creatures.struck)
	swarm.removed.connect(func(at: Vector3, data: Dictionary, fell: bool) -> void:
		if fell:
			audio.cover("SFX_010")
			audio.event("canavar_duser", at)
		else:
			audio.event(creatures.of(data["id"], "olur"), at, 2.0 if data.has("sampiyon") else 0.0, 0.88 if data.has("sampiyon") else 1.0)
		if data.has("evre_esikleri") and not data.has("son"): # Son boss'un ezgisi hikâyeyle başlar (core/last_post.gd).
			_stinger = 4.6 if not data.has("arena") else 9.4) # Parşömen Ana'nın sessizliği bölünmez.
	swarm.slammed.connect(func(at: Vector3, _radius: float) -> void: audio.event(creatures.boss("darbe"), at))
	swarm.boss_stage.connect(func(stage: int) -> void:
		audio.event(creatures.boss("evre"))
		audio.music_box.stage = stage)
	swarm.rammed.connect(func(at: Vector3, _way: Vector3) -> void: audio.event("toslayan_carpar", at))
	var health: RefCounted = main.player.health
	health.hurt.connect(func(_amount: float) -> void:
		audio.event("yaralanir" if health.hp > 0.0 else "olum"))
	health.died.connect(func() -> void: audio.music_box.sting(audio.config["yenilgi"]))
	main.player.dashed.connect(func() -> void: audio.event("atilma"))
	main.hero.leveled.connect(func() -> void: audio.event("seviye"))
	var book: RefCounted = main.skill_view.book
	book.cast.connect(func(behavior: String) -> void:
		var own: String = book.casting + "_salinir"
		audio.event(own if audio.rules.has(own) else behavior + "_salinir"))
	book.landed.connect(func(at: Vector3, _radius: float, behavior: String) -> void: audio.event(behavior + "_carpar", at))
	# Yeteneğin öbür anları: önce davranışın kendi olayı (cagir_dalis), yoksa hepsinin ortak olayı (yetenek_tahsil).
	book.acted.connect(func(what: String, at: Vector3, data: Dictionary) -> void:
		var mine := "%s_%s" % [data.get("id", ""), what]
		if audio.rules.has(mine):
			audio.event(mine, at)
			return
		var own := "%s_%s" % [book.skills.get(data.get("id", ""), {}).get("davranis", ""), what]
		audio.event(own if audio.rules.has(own) else "yetenek_" + what, at))
	book.burned.connect(func(at: Vector3) -> void: audio.event("iz_yanar", at))

# --- Zemin ve tuzak ---

func _ground() -> void:
	main.room.warned.connect(func() -> void: audio.event("karo_uyari", _nearest(TileGrid.UYARI)))
	main.room.fell.connect(func() -> void: audio.event("karo_duser", _nearest(TileGrid.DUSUYOR)))
	main.traps.sprung.connect(func() -> void: audio.cover("SFX_009")) # Yerli sinyal hemen ardından gelir.
	main.traps.fired.connect(func(at: Vector3, id: String, _tile: int) -> void:
		audio.event("" if main.traps.defs[id].has("ses") else {"TRP_001": "dikenler", "TRP_002": "alev_tutusur", "TRP_003": "can_vurur"}.get(id, "tuzak_eski"), at))

## Bu haldeki karoların kahramana en yakını.
func _nearest(state: int) -> Vector3:
	var best := Vector3.INF
	for tile: int in main.room.grid.active:
		var at: Vector3 = main.room.tile_center(tile)
		if main.room.grid.state[tile] == state and (best == Vector3.INF or at.distance_to(main.player.position) < best.distance_to(main.player.position)):
			best = at
	return best

# --- Ganimet ---

func _loot() -> void:
	main.ground_loot.picked.connect(func(kind: String) -> void:
		audio.event({"altin": "al_altin", "iksir": "al_iksir", "esya": "al_esya"}.get(kind, "al_tomar")))
	main.ground_loot.precious.connect(func() -> void: audio.event("dus_efsane"))
	main.ground_loot.full.connect(func() -> void: audio.event("ui_hata"))

# --- Yıkım: wreck/ yerini ve adını `heard` ile söyler ---

func _wreck() -> void:
	for part in main.traps.get_children():
		if part.has_signal("heard"):
			part.heard.connect(func(what: String, at: Vector3) -> void: audio.event(what, at))
