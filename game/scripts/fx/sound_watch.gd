extends RefCounted
## Sinyali olmayan anlar: adım, atılmanın bitişi, tuzağın hazırlığı, düşen ganimet, kuşanma, görev, geçit, ekranlar.
## Her karede birkaç değeri bir öncekiyle karşılaştırır; oyuna hiç dokunmaz.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const HEAR := 15.0

var main: Node
var audio: Node
var rng := RandomNumberGenerator.new()
var _step := 0.0 ## Koşu klibinin son görülen oranı.
var _steps := 0
var _ran := false
var _dashed := false
var _beat := 0.0
var _hp := -1.0
var _belt := -1
var _gold := -1
var _scrolls := -1
var _worn := {}
var _quests := {}
var _place := ""
var _stones := -1
var _screens := {} ## Ekran -> açıkken bilinen adı.
var _ready_skills := {}
var _trail := false
var _landing := {} ## Yerine inen karolar.
var _grid := -1 ## `_landing`in ait olduğu bölge (tohumu): karo nesnesi her bölgede aynıdır, ona bakılmaz.

func setup(main_node: Node, player_of_sound: Node) -> void:
	main = main_node
	audio = player_of_sound

func tick(delta: float) -> void:
	_ui()
	_pack()
	_travel()
	if main.get_tree().paused:
		return
	_hero(delta)
	if not main.town.inside:
		_traps()
		_drops()
		_tiles()
		_bolts()

# --- Kahraman ---

func _hero(delta: float) -> void:
	var player: Node3D = main.player
	var anim: AnimationPlayer = player.get_node("Model").anim
	var running: bool = anim.current_animation in ["run", "run_attack"]
	if running and not player.is_dashing():
		var t: float = anim.current_animation_position / anim.current_animation_length
		for foot: float in audio.config["adim_an"]:
			if _ran and fposmod(t - _step, 1.0) < 0.5 and fposmod(foot - _step, 1.0) <= fposmod(t - _step, 1.0) and t != _step:
				_foot(player.position)
		_step = t
	elif _ran and anim.current_animation == "idle" and rng.randf() < 0.6:
		audio.event("ayak_surter")
	_ran = running
	if _dashed and not player.is_dashing():
		audio.event("atilma_biter")
	_dashed = player.is_dashing()
	var health: RefCounted = player.health
	var ratio: float = health.hp / health.max_hp
	_beat -= delta
	if ratio > 0.0 and ratio < float(audio.config["kalp_esik"]) and _beat <= 0.0:
		# Can azaldıkça hızlanır.
		_beat = lerpf(audio.config["kalp_ara"][0], audio.config["kalp_ara"][1], ratio / float(audio.config["kalp_esik"]))
		audio.event("kalp")
	if main.town.inside and _hp >= 0.0 and health.hp > _hp + 1.0 and health.hp >= health.max_hp:
		audio.event("sifa")
	_hp = health.hp
	for id: String in main.skill_view.book.cooldowns:
		var waits: bool = main.skill_view.book.cooldowns[id] > 0.0
		if _ready_skills.get(id, false) and not waits:
			audio.event("yetenek_hazir")
		_ready_skills[id] = waits
	var burning: bool = not main.skill_view.book.trail.is_empty()
	if _trail and not burning:
		audio.event("iz_soner")
	_trail = burning

## Zemin: bölgenin toprağı ya da taşı, üstünde ot ve moloz varsa onların da sesi.
func _foot(at: Vector3) -> void:
	_steps += 1
	var ground: Node3D = main.town.current_floor()
	var tile: int = ground.tile_at(at)
	audio.event("adim_" + String(audio.region["zemin"]), at)
	if float(ground.painted.theme["ot"]["oran"]) > 0.0 and tile % 3 != 0:
		audio.event("adim_ot", at, -2.0)
	for part in main.traps.get_children():
		if not main.town.inside and part.get("debris") != null and not (part.debris.on_tile.get(tile, []) as Array).is_empty():
			audio.event("adim_moloz", at)
	if _steps % 3 == 0:
		audio.event("pelerin", at)
	if _steps % 5 == 2:
		audio.event("elde_fener", at)

# --- Tuzakların hazırlığı ---

func _traps() -> void:
	for trap: Dictionary in main.traps.list:
		var node: Node3D = trap["node"]
		if not node.visible or node.position.distance_to(main.player.position) > HEAR:
			continue
		var data: Dictionary = main.traps.defs[trap["id"]]
		var now := ""
		match trap["id"]:
			"TRP_001":
				now = {"kuruldu": "plaka_coker", "": "diken_iner"}.get(trap["phase"], "vurdu")
			"TRP_002":
				var quiet: float = float(data["aralik"]) - float(data["aktif"])
				now = "yanar" if trap["time"] >= quiet else ("alev_uyari" if trap["time"] >= quiet - main.traps.WARN else "alev_soner")
				if now == "yanar" and trap["time"] > quiet + 0.45:
					audio.event("alev_yanar", node.position)
			"TRP_003":
				# Çan en yüksekten bırakıldığında başlar; sesin tepesi alttan geçişe denk gelir.
				now = "can_sallanir" if fposmod(trap["time"] / float(data["periyot"]) - 0.25, 0.5) < 0.25 else ""
		if trap.has("ses") and trap["ses"] != now:
			audio.event(now, node.position)
		trap["ses"] = now

## Düşüp geri gelen karo yerine oturur.
func _tiles() -> void:
	var grid: RefCounted = main.room.grid
	if _grid != main.map_seed: # Bölge değişti: eskisinin inen karoları burada yoktur (küçük haritada liste taşar, sesler susardı).
		_grid = main.map_seed
		_landing.clear()
	for tile: int in _landing.keys():
		if tile >= grid.state.size(): # Aynı ızgara daha küçük bölgeye kuruldu: o karo artık yok.
			_landing.erase(tile)
		elif not grid.active.has(tile):
			if grid.state[tile] == TileGrid.SAGLAM:
				audio.event("karo_oturur", main.room.tile_center(tile))
			_landing.erase(tile)
	for tile: int in grid.active:
		if grid.state[tile] == TileGrid.INIYOR:
			_landing[tile] = true

func _bolts() -> void:
	for shot: Dictionary in main.arsenal_view.arsenal.shots:
		if not shot.has("ses"):
			shot["ses"] = true
			audio.event("asa_atis")

# --- Ganimet ve çanta ---

func _drops() -> void:
	for drop: Dictionary in main.ground_loot.drops:
		if drop.has("ses"):
			continue
		drop["ses"] = true
		var kind: String = drop["veri"]["tur"]
		var at: Vector3 = drop["node"].position
		audio.event({"altin": "dus_altin", "iksir": "dus_iksir", "esya": "dus_esya"}.get(kind, "dus_tomar"), at)
		if kind == "esya":
			audio.event({"buyulu": "parilti_buyulu", "nadir": "parilti_nadir"}.get(drop["veri"]["esya"]["nadirlik"], ""), at)

func _pack() -> void:
	var bag: RefCounted = main.inventory
	if _belt >= 0:
		if bag.belt.size() < _belt:
			audio.event("iksir_ic")
		if bag.gold != _gold and main.town.screen._panel != null and main.town.screen.mode == "satici":
			audio.event("alisveris")
		if bag.scrolls < _scrolls:
			audio.event("tomar_oku")
		for slot: String in bag.equipped:
			if not is_same(bag.equipped[slot], _worn.get(slot)):
				audio.event(audio.config["kusanma"].get(slot, "kusan_deri"))
	_belt = bag.belt.size()
	_gold = bag.gold
	_scrolls = bag.scrolls
	_worn = bag.equipped.duplicate()

# --- Yolculuk ve görev ---

func _travel() -> void:
	if _place == "" and main.get_tree().paused:
		return # Açılış menüsü kapanınca uyanır.
	var place: String = "kasaba" if main.town.inside else main.map_id
	if _place != "" and place != _place:
		audio.event("merdiven" if _place != "kasaba" and place != "kasaba" else "gecit_acilir")
	elif _place == "":
		audio.event("uyanis")
	_place = place
	var stones: int = main.hero.waypoints.size()
	if _stones >= 0 and stones > _stones:
		audio.event("gecit_tasi")
	_stones = stones
	for id: String in main.quests.state:
		var now: String = main.quests.status(id)
		if _quests.has("") and _quests.get(id, "yok") != now:
			audio.event({"aktif": "gorev_alinir", "hazir": "gorev_hazir", "bitti": "gorev_biter"}.get(now, ""))
		_quests[id] = now
	_quests[""] = "" # İlk bakış kayıttan gelir; ses çıkarmaz.

# --- Arayüz ---

func _ui() -> void:
	for screen in main.get_node("Ui").get_children():
		if not "_panel" in screen:
			continue
		var open: bool = is_instance_valid(screen._panel) and not screen._panel.is_queued_for_deletion()
		if open and not _screens.has(screen):
			_screens[screen] = String(screen.mode) if "mode" in screen else String(screen.name)
			_screen_sound("ekran_ac", _screens[screen])
		elif not open and _screens.has(screen):
			_screen_sound("ekran_kapa", _screens[screen])
			_screens.erase(screen)

func _screen_sound(what: String, which: String) -> void:
	audio.event(what + "_" + which if audio.rules.has(what + "_" + which) else what)

## Her düğme ses verir: üstüne gelince, basınca; kapalı düğme tok bir "olmaz" der.
func button(node: Node) -> void:
	if not node is BaseButton or node.has_meta("ses"):
		return
	node.set_meta("ses", true)
	node.pressed.connect(func() -> void: audio.event("ui_tik"))
	node.mouse_entered.connect(func() -> void:
		if not node.disabled and not DisplayServer.is_touchscreen_available():
			audio.event("ui_uzerinde"))
	node.gui_input.connect(func(event: InputEvent) -> void:
		if node.disabled and event is InputEventMouseButton and event.pressed:
			audio.event("ui_hata"))
