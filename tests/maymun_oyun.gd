extends "res://tests/dokunus_oyun.gd"
## Rastgele dokunan parmaklar: XDG_DATA_HOME=$(mktemp -d) KAHRAMAN=CHR_003 godot --headless --fixed-fps 60 --script tests/maymun_oyun.gd -- <tohum> <dokunuş>
## Bütün ekranlarda düğmelere, boşluğa, kenara basar, sürükler, tuşa vurur, ekranı çevirir. Betik hatası çıktıda görünür; kilitlenme (duran ama ekranı olmayan oyun, hiçbir tuşun çıkaramadığı ekran) burada yakalanır.

const KEYS := [KEY_ESCAPE, KEY_I, KEY_C, KEY_K, KEY_L, KEY_T, KEY_M, KEY_TAB, KEY_F, KEY_Q, KEY_E, KEY_SPACE, KEY_ENTER, KEY_1, KEY_2]
const SIZES := [Vector2i(780, 360), Vector2i(1560, 720), Vector2i(1280, 720), Vector2i(960, 720), Vector2i(360, 780)]
var visited := {}
var rng := RandomNumberGenerator.new()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	rng.seed = int(args[0]) if args.size() > 0 else 1
	seed(rng.seed)
	root.size = SIZES[0]
	Settings.as_phone = true
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
	(load("res://tools/kahraman.gd") as GDScript).pick()
	change_scene_to_file("res://game/scenes/main.tscn")
	await find_main()
	_rich()
	var turns := int(args[1]) if args.size() > 1 else 600
	for k in turns:
		await _poke()
		if not is_instance_valid(main) or current_scene != main:
			await find_main()
			_rich()
		_stuck_check(k)
		if k % 50 == 49:
			await _out(k)
		if k % 25 == 12 and not paused and current_scene == main:
			match rng.randi() % 6:
				0: main.town.screen.open("satici")
				1: main.town.screen.open("sandik")
				2: main.town.screen.bench.open()
				3: main.road.letters.open()
				4: main.town.travel_screen.open()
				5: main.town.journal.open("QST_001")
		if k % 120 == 119 and not paused:
			main.town.travel(["MAP_009", "MAP_001", "MAP_011", "", "MAP_008"][k / 120 % 5])
			await wait(5)
	await _out(turns)
	print("ekranlar: ", visited)
	check(visited.size() >= 8, "maymun az ekran gezdi")
	print("SONUC: %d hata, %d bakış" % [fails, seen])
	quit(1 if fails else 0)

func _rich() -> void:
	main.inventory.gold = 20000
	main.hero.level = 20
	main.hero.points = 10
	main.hero.skill_points = 10
	main.hero.attempts = ["normal", "kabus"]
	main.hero.waypoints = ["MAP_009", "MAP_001", "MAP_007", "MAP_011", "MAP_002"]
	main.hero.journey.bosses = ["BOS_001"]
	main.hero.journey.letters = ["LETTER_01", "LETTER_07"]
	main.quests.state = {"QST_001": {"durum": "hazir", "sayi": 10}, "QST_002": {"durum": "aktif", "sayi": 3}}
	for id: String in ["ITM_005", "ITM_013", "ITM_007", "ITM_010"]:
		_give(id)
	for id: String in main.inventory.items:
		if main.inventory.items[id]["yuva"] in ["tas", "run"] and rng.randf() < 0.2:
			_give(id, main.inventory.items[id]["yuva"])

func _top() -> Node:
	var found: Node = null
	for screen in main.get_node("Ui").get_children():
		if screen.get("_panel") != null:
			found = screen
	if main.get_node("Ui/Son").visible:
		found = main.get_node("Ui/Son")
	return root.get_node("Packs/Yol") if root.has_node("Packs/Yol") else found

func _spot() -> Vector2:
	var top := _top()
	var list: Array = []
	for b: Button in (top if top else main.get_node("Ui")).find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.is_queued_for_deletion() and (not b.has_meta("kapat") or rng.randf() < 0.25):
			list.append(b)
	if not list.is_empty() and rng.randf() < 0.75:
		return (list[rng.randi() % list.size()] as Button).get_global_rect().get_center()
	var room := root.get_visible_rect().size
	return Vector2(rng.randf() * room.x, rng.randf() * room.y)

func _poke() -> void:
	var dice := rng.randf()
	var at := _spot()
	var finger := rng.randi() % 3
	if dice < 0.62:
		await tap(at, finger)
	elif dice < 0.78:
		var to := _spot()
		down(at, finger)
		await wait()
		for k in 4:
			slide(at.lerp(to, k / 4.0), at.lerp(to, (k + 1) / 4.0), finger)
			await wait(1)
		if rng.randf() < 0.8: # Kimi parmak hiç kalkmaz.
			up(to, finger)
		await wait(2)
	elif dice < 0.97:
		await key(KEYS[rng.randi() % KEYS.size()])
	elif dice < 0.985:
		root.size = SIZES[rng.randi() % SIZES.size()]
		await wait(2)
	else:
		root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		await wait(2)
	await wait(rng.randi() % 12)
	# Düşman yolu kapatmasın: ölüm ekranı da ara sıra gelir.
	if is_instance_valid(main) and rng.randf() < 0.01 and not paused and not main.town.inside:
		main.player.health.died.emit()

func _stuck_check(k: int) -> void:
	if current_scene != main:
		return
	var top := _top()
	if top:
		visited[top.name if top.name.length() < 14 and not String(top.name).begins_with("@") else (top.get_script() as Script).resource_path.get_file()] = true
	check(paused == (top != null), "%d. dokunuşta %s" % [k, "oyun duruyor ama ekran yok" if paused else "ekran açık ama oyun sürüyor: %s" % top])

## Ekrandan her zaman çıkış vardır: Esc ya da dokunuş.
func _out(k: int) -> void:
	for n in 24:
		if current_scene != main:
			return
		var top := _top()
		if top == null:
			return
		if top == main.get_node("Ui/Son"):
			await press("Awaken")
		elif n % 2 == 0 and root.get_node_or_null("Packs/Yol") == null:
			await key(KEY_ESCAPE)
		else:
			await tap(Vector2(30, root.get_visible_rect().size.y * 0.5))
		await wait(50)
	check(false, "%d: ekrandan çıkılamıyor: %s" % [k, _top()])
