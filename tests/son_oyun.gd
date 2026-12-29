extends SceneTree
## Son sahnenin gerçek girdiyle yürüyüşü, dört yoldan: godot --headless --fixed-fps 60 --script tests/son_oyun.gd -- <fare|tus|dokunus> <deneme 0-2> [teslim|iade]
## Müdür diz çöker, kahraman yanına varır, düğmeye GERÇEK olayla basılır (tık, F tuşu, parmak), sayfalar ve seçim aynı elle geçilir;
## perde kapanışı da okunur, sonra kahraman yürür ve kayıt dosyadan yeniden okunur. Ayrı süreçte koşar (run.gd'nin sahnesi yoktur).

const Save := preload("res://game/scripts/core/save.gd")

var main: Node
var n := 0
var hand := "fare"
var attempt := 0
var ending := "teslim"
var fails := 0
var step := 0
var wait := 0
var pages := 0
var over := 0
var closed := 0
var told: Array = [] ## game_finished ile gelenler.
var from := Vector3.ZERO
var shut: Array = [] ## Açılan perde ekranları.

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - " + text)

func _send(event: InputEvent) -> void:
	Input.parse_input_event(event)

## Ekrandaki bir yere basıp bırakır; tuşla oynayan için `key`.
func _press(at: Vector2, key: Key) -> void:
	for down: bool in [true, false]:
		match hand:
			"tus":
				var e := InputEventKey.new()
				e.keycode = key
				e.physical_keycode = key
				e.pressed = down
				_send(e)
			"dokunus":
				var e := InputEventScreenTouch.new()
				e.position = root.get_final_transform() * at
				e.pressed = down
				_send(e)
			_:
				var e := InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_LEFT
				e.position = root.get_final_transform() * at
				e.global_position = e.position
				e.pressed = down
				_send(e)

func _middle(c: Control) -> Vector2:
	return c.get_global_rect().get_center()

func _start() -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	main.load_map("MAP_021")
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.road._cues.clear()
	main.road.last_post.forced = attempt
	main.road.last_post.game_finished.connect(func(a: int, e: String) -> void: told.append([a, e]))
	check(swarm.boss_index() >= 0, "boss yok")
	main.traps.land.by["kadran"].turn("kadran_kir") # Son darbe cam kırılırken iner.
	main.town._place(swarm.pos[swarm.boss_index()] + Vector3(0, 0, 4.0))

func _process(_delta: float) -> bool:
	if main == null:
		var args := OS.get_cmdline_user_args()
		hand = args[0] if args.size() > 0 else hand
		attempt = int(args[1]) if args.size() > 1 else 0
		ending = args[2] if args.size() > 2 else ending
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		Save.hold = false
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n > 60 * 150:
		check(false, "bitmedi: adım %d, durum %d" % [step, main.road.last_post.state])
		return _end()
	if n == 3:
		_start()
	if n < 20:
		return false
	if wait > 0:
		wait -= 1
		return false
	var post: Node3D = main.road.last_post
	var swarm: RefCounted = main.swarm_view.swarm
	var boss: int = swarm.boss_index()
	match step:
		0: # Son darbe. Altındaki karo sonradan düşerse koliye yürünemez: kırılma diz çökünce durmalı. Duruş (kulenin sessizliği) sahneyi donduramaz: Müdür'ün sayacı işlemeli.
			swarm.hit(boss, 1e9)
			check(swarm.boss_index() >= 0 and swarm.mind[boss].has("diz"), "ölmemeli, diz çökmeli")
			swarm.hit(boss, 1e9)
			check(swarm.boss_index() >= 0, "diz çökene vurulmaz")
			step = 1
		1:
			if post.state == post.OFFERED:
				var to: Vector3 = swarm.pos[boss] + Vector3(0, 0, 1.2)
				main.town._place(to if main.room.is_walkable(to) else main.room.nearest_safe(to))
				var floor_: RefCounted = main.room.grid
				check(floor_.active.is_empty() and main.room.is_walkable(swarm.pos[boss]), "diz çökünce kadran kırılmayı bırakmalı: %d karo oynuyor" % floor_.active.size())
				step = 2
				wait = 12
		2:
			check(main.town.near == "nesne", "yanında durunca teslim çıkmalı: " + main.town.near)
			var button: Button = main.town.talk_button
			check(hand == "tus" or button.visible, "düğme görünmüyor")
			check(button.text == main.tr("LETTER_DELIVER_DO") or hand != "dokunus", "düğmenin sözü: " + button.text)
			_press(_middle(button), KEY_F)
			step = 3
			wait = 4
		3:
			check(post.state > post.OFFERED, "teslim olmadı (%s)" % hand)
			step = 4
		4:
			var screen: Control = post.screen
			if screen._panel == null:
				if post.state == post.OVER:
					over = n
					step = 5
				return false
			if screen._t < 1.0:
				return false
			if screen._choosing:
				check(attempt == 2, "seçim yalnız Cehennem'de")
				var before: int = pages
				if hand != "tus": # Resme basmak seçim sayılmaz.
					_press(Vector2(640, 250), KEY_SPACE)
				check(screen._choosing and pages == before, "boşa basış seçti")
				_press(_middle(screen._buttons[0 if ending == "teslim" else 1]), KEY_1 if ending == "teslim" else KEY_2)
			else:
				if screen.done():
					pages += 1
				_press(Vector2(640, 300), KEY_SPACE)
			wait = 6
		5:
			var act: Control = main.road.act_screen
			if act._panel and closed == 0:
				closed = n
				shut.append(act._key)
			if act._panel and act._t > 1.0:
				_press(Vector2(640, 300), KEY_SPACE)
				wait = 6
			elif closed > 0 and act._panel == null:
				from = main.player.position
				step = 6
				wait = 30
		6: # Dünyaya dönüldü: duraklama kalktı, kahraman yürür.
			check(not paused, "oyun duraklamış kaldı")
			step = 7
		7:
			var side := 1.0 if from.x < 0 else -1.0
			if hand == "fare": # Farede yön eli dinlemez: yere basılı tutulur.
				var e := InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_LEFT
				e.position = root.get_final_transform() * Vector2(640 + 260 * side, 400)
				e.global_position = e.position
				e.pressed = true
				_send(e)
			else:
				main.player.steer = Vector2(side, 0)
			from.y += 1.0
			if from.y < 40.0:
				return false
			from.y = main.player.position.y
			main.player.steer = Vector2.ZERO
			return _finish()
	return false

func _finish() -> bool:
	var told_end := ending if attempt == 2 else ""
	check(main.player.position.distance_to(from) > 0.8, "kahraman yürümüyor")
	check(pages == (4 if attempt == 2 and ending == "teslim" else 3), "okunan sayfa: %d" % pages)
	check(told == [[attempt, told_end]], "game_finished: %s" % str(told))
	check(closed - over > 60 * 8, "kapanış sahneyi kesti: %.1f sn" % ((closed - over) / 60.0))
	check(shut == ["ACT_4_CLOSE" + ["", "_2", "_3" if ending == "teslim" else "_4"][attempt]], "kapanış sözü: %s" % str(shut))
	check(main.room.is_walkable(main.player.position), "kahraman boşlukta")
	main.save_game()
	var kept: Dictionary = Save.read().get("kahraman", {}).get("yolculuk", {})
	check(kept.get("son", "-") == told_end and int(kept.get("deneme", 0)) == attempt + 1, "kayıtta yok: %s" % str(kept))
	check((kept.get("boss", []) as Array).has("BOS_004"), "boss kayda geçmedi")
	return _end()

func _end() -> bool:
	print("SON %s deneme %d %s: %d sayfa, kapanış +%.1f sn, %d hata" % [hand, attempt + 1, ending if attempt == 2 else "-", pages, (closed - over) / 60.0, fails])
	quit(1 if fails else 0)
	return true
