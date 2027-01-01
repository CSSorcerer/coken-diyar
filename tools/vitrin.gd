extends SceneTree
## Modellerin oyun içi resmini çeker: `tools/vitrin.sh <harita> <sahne> <resim> [kareler]`. Harita `kasaba` olabilir. Sahne: sira | dovus | olum | boss | kurye:<klip>:<0-1> | gez:<x>:<z> (oyun kamerası; `gez:yol:0.5` giriş-çıkış yolunun ortası, `gez:parca:kamp` o süsün önü) | ganimet | tuzak:<TRP kimliği> | yikim:<sutun|melek|agac|tavan|fener|tuzak|karo|boss|boss3> (vitrin_yikim.gd) | olay:<ad> (vitrin_olay.gd) | perde2:<sahne> (vitrin_perde2.gd) | perde4:<sahne> (vitrin_canavar4.gd) | mekanik:<ad> (vitrin_mekanik.gd) | ek5:<sahne> (vitrin_ekboss.gd) | ek6:<sahne> (vitrin_ekboss6.gd) | gorev:<QST kimliği>[:bul] | canavar:<MDL+MDL>:<klip>:<0-1> (vitrin_canavar.gd). Birden çok kare virgülle: resim_1.png ...

const LINE := {"ENM_001": Vector3(-2.6, 0, 0.6), "ENM_002": Vector3(1.9, 0, -1.7), "ENM_003": Vector3(3.0, 0, 0.9)}

const Wreck := preload("res://tools/vitrin_yikim.gd")
const Events := preload("res://tools/vitrin_olay.gd")
const Land := preload("res://tools/vitrin_mekanik.gd")
const Act2 := preload("res://tools/vitrin_perde2.gd")
const Act3 := preload("res://tools/vitrin_perde3.gd")
const House := preload("res://tools/vitrin_ekboss6.gd")
const Act4 := preload("res://tools/vitrin_canavar4.gd")
const Hub4 := preload("res://tools/vitrin_konak4.gd")
const Last := preload("res://tools/vitrin_son.gd")
const Extra := preload("res://tools/vitrin_ekboss.gd")
const Marks := preload("res://tools/vitrin_zorluk.gd")
const Beasts := preload("res://tools/vitrin_canavar.gd")

var main: Node
var n := 0
var done := 0

## Yerdeki her tür ganimet kahramanın çevresinde, toplanma menzilinin dışında.
func _drop_all(at: Vector3) -> void:
	main.ground_loot.radius = 0.0
	var list: Array = [{"tur": "altin", "miktar": 30}, {"tur": "iksir", "cins": "can"}, {"tur": "iksir", "cins": "mana"}, {"tur": "tomar"}, {"tur": "donus"}]
	for rarity: String in ["siradan", "buyulu", "nadir", "set", "benzersiz"]:
		list.append({"tur": "esya", "esya": main.loot.make_item(rarity)})
	for k in list.size():
		main.ground_loot.drop(list[k], at + Vector3((k % 5 - 2) * 1.5, 0, -2.4 if k < 5 else 1.8))

func _spot(scene: String) -> Vector3:
	var a := scene.get_slice(":", 1)
	var b := float(scene.get_slice(":", 2))
	if a == "parca": # Süsün önü: hikâyesi okunuyor mu?
		for list: Array in main.room.painted.props.values():
			for prop: Dictionary in list:
				if prop["tur"] == scene.get_slice(":", 2) and main.room.is_walkable(prop["at"] + Vector3(0, 0, 2)):
					return prop["at"] + Vector3(0, 0, 2)
	if a != "yol":
		return Vector3(float(a), 0, b)
	var f: RefCounted = (load("res://game/scripts/map/furnisher.gd") as GDScript).new()
	f.grid = main.room.grid
	f._find_path(main.room.tile_at(main.start_at), main.room.tile_at(main.exit_at))
	return f.center(f.walk[int((f.walk.size() - 1) * b)])

func _process(_delta: float) -> bool:
	var args := OS.get_cmdline_user_args()
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(OS.get_environment("KALITE")) if OS.has_environment("KALITE") else 2.0
		for one: String in OS.get_environment("GRAFIK").split(",", false): # GRAFIK="ao=3,hacim=2": tek tek seçenek (data/grafik.json)
			(load("res://game/scripts/core/settings.gd") as GDScript).values["grafik"][one.get_slice("=", 0)] = float(one.get_slice("=", 1))
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	var shots := (args[3] if args.size() > 3 else "60").split(",")
	var next := int(shots[done])
	RenderingServer.render_loop_enabled = n >= next - 2
	var swarm: RefCounted = main.swarm_view.swarm
	var hero: Node3D = main.player
	if n == 3:
		if args[0] != "kasaba" and not root.get_node("Db").has_id(args[0]): # Taslaktaki harita: dışarıdan okunur.
			Land.draft(args[0], root.get_node("Db"))
		if args[1].begins_with("mekanik:"):
			Land.prepare(args[0], args[1].get_slice(":", 1), root.get_node("Db"))
		if args[0] != "kasaba":
			if root.get_node("Db").get_data(args[0]).has("guvenli"): # Konak
				main.town.enter(Vector3.INF, args[0])
			else:
				if args[0] in ["MAP_014", "MAP_018"]:
					Act2.lend(args[0])
				main.load_map(args[0])
				main.town.return_at = Vector3.INF
				main.town._set_zone(false)
				main.town._place(main.start_at)
		hero.health.setup(100000.0)
		swarm.clear()
		for layer in main.find_children("*", "CanvasLayer", true, false):
			(layer as CanvasLayer).visible = false
		if args[1].begins_with("gez:"):
			main.town._place(_spot(args[1]))
		if args[1].begins_with("gorev:"): # Görev nesnesinin önü: gorev:QST_013 (sona :bul eklenirse bulunmuş hâli)
			main.quests.accept(args[1].get_slice(":", 1))
			main.get_node("Emanetler")._process(0.01)
			var thing: Dictionary = main.get_node("Emanetler").things[0]
			main.town._place(thing["at"] + Vector3(-1.7, 0, 1.2))
			if args[1].ends_with(":bul"):
				main.get_node("Emanetler").things.erase(thing)
				main.get_node("Emanetler")._find(thing)
		if args[1].begins_with("yikim:"):
			Wreck.start(main, args[1].get_slice(":", 1))
		if args[1].begins_with("olay:"):
			Events.start(main, args[1].get_slice(":", 1))
		if args[1].begins_with("mekanik:"):
			Land.start(main, args[1].get_slice(":", 1))
		if args[1].begins_with("perde2:"):
			Act2.start(main, args[1].trim_prefix("perde2:"))
		if args[1].begins_with("ek6:"):
			House.start(main, args[1].trim_prefix("ek6:"))
		if args[1].begins_with("perde3:"):
			Act3.start(main, args[1].trim_prefix("perde3:"))
		if args[1].begins_with("perde4:"):
			Act4.start(main, args[1].trim_prefix("perde4:"))
		if args[1].begins_with("konak4:"):
			Hub4.start(main, args[1].trim_prefix("konak4:"))
		if args[1].begins_with("son:"):
			Last.start(main, args[1].trim_prefix("son:"))
		if args[1].begins_with("ek5:"):
			Extra.start(main, args[1].trim_prefix("ek5:"))
		if args[1].begins_with("ozellik:"):
			Marks.start(main, args[1])
		if args[1].begins_with("canavar:"):
			Beasts.show(main, args[1])
		if args[1] == "ganimet":
			_drop_all(hero.position)
		if args[1].begins_with("tuzak:"):
			for trap: Dictionary in main.traps.list:
				if trap["id"] == args[1].get_slice(":", 1):
					main.town._place(trap["node"].position + Vector3(0, 0, 2.2))
					break
		if args[1] == "boss":
			swarm.spawn("BOS_001", hero.position + Vector3(0.5, 0, -4.2), 0.0)
		elif args[1] in ["sira", "dovus", "olum"]:
			for id: String in LINE:
				var side := 1 if args[1] == "sira" else 3
				for k in side:
					swarm.spawn(id, main.room.nearest_safe(hero.position + LINE[id] * (1.0 if side == 1 else 1.3) + Vector3(k * 1.3 - 1.3 * (side - 1) / 2.0, 0, -k * 1.4)), 0.0)
	if n < 4:
		return false
	hero.health.invulnerable = 0.0
	hero.visible = true
	if args[1].begins_with("yikim:"):
		Wreck.step(main, args[1].get_slice(":", 1), n)
	if args[1].begins_with("mekanik:"):
		Land.step(main, args[1].get_slice(":", 1), n)
		Events.look(main, "", float(OS.get_environment("YAKIN")) if OS.has_environment("YAKIN") else Events.ZOOM)
	if args[1].begins_with("olay:"):
		Events.step(main, args[1].get_slice(":", 1), n)
		Events.look(main, args[1].get_slice(":", 1))
	if args[1].begins_with("perde2:"):
		Act2.step(main, args[1].trim_prefix("perde2:"), n)
		Act2.look(main, args[1].trim_prefix("perde2:"))
	if args[1].begins_with("ek6:"):
		House.step(main, args[1].trim_prefix("ek6:"), n)
		House.look(main, args[1].trim_prefix("ek6:"))
	if args[1].begins_with("perde3:"):
		Act3.step(main, args[1].trim_prefix("perde3:"), n)
		Act3.look(main, args[1].trim_prefix("perde3:"))
	if args[1].begins_with("perde4:"):
		Act4.step(main, args[1].trim_prefix("perde4:"), n)
		Act3.look(main, "")
	if args[1].begins_with("konak4:"):
		Hub4.step(main, args[1].trim_prefix("konak4:"), n)
	if args[1].begins_with("son:"):
		Last.step(main, args[1].trim_prefix("son:"), n)
	if args[1].begins_with("ek5:"):
		Extra.step(main, args[1].trim_prefix("ek5:"), n)
	if args[1].begins_with("ozellik:"):
		Marks.step(main, args[1], n)
	if args[1] == "olum" and n == 30:
		swarm.damage_area(hero.position, 30.0, 99999.0)
	if args[1] == "iz":
		hero.visible = false
	if args[1] == "iz" and n == 20: # Yedi taban yan yana ve kahramanın yürüdüğü yol.
		var prints: Node3D = get_first_node_in_group("olay_sahnesi").sprites.prints
		for k in 14:
			prints.side = 1.0 if k % 2 == 0 else -1.0
			prints.stamp(k / 2, hero.position + Vector3(-2.3 + (k / 2) * 0.76 + 0.15 * prints.side, 0, 0.95 - 0.5 * (k % 2)), 0.56, 0.0)
		for k in 9:
			prints.side = 1.0 if k % 2 == 0 else -1.0
			prints.stamp(prints.hero_sole, hero.position + Vector3(-2.4 + k * 0.5, 0, -1.5 + 0.14 * prints.side), 0.56, PI * 0.5)
	if args[1] == "sira":
		# Dursunlar: yalnız duruş görünsün.
		for i in swarm.count():
			swarm.pos[i] = swarm.home[i]
			swarm.timer[i] = 5.0
			swarm.phase[i] = 0
		hero.rotation.y = 0.35
	if OS.has_environment("ESYA") and n == 5: # ESYA=ITM_189: silahı elinde göster.
		main.inventory.equipped["silah"] = {"item": OS.get_environment("ESYA"), "nadirlik": "benzersiz", "ekler": [], "tanimli": true}
		main.hero.level = 40
		main.hero.spent["guc"] = 60
		main.inventory.changed.emit()
	if args[1].begins_with("kurye:"):
		var rig: Node3D = hero.get_node("Model")
		rig._hold = INF
		rig.anim.play(args[1].get_slice(":", 1), 0.0)
		rig.anim.seek(rig.anim.current_animation_length * float(args[1].get_slice(":", 2)), true)
	var cam: Camera3D = main.camera
	if not args[1] in ["dovus", "olum"] and not args[1].begins_with("gez") and not args[1].begins_with("yikim") and not args[1].begins_with("olay") and not args[1].begins_with("mekanik") and not args[1].begins_with("perde2") and not args[1].begins_with("son:") and not args[1].begins_with("ek5:") and not args[1].begins_with("ek6:") and not args[1].begins_with("ozellik"):
		var back := 7.4 if args[1] == "boss" else (4.4 if args[1].begins_with("kurye") else 6.6)
		if OS.has_environment("UZAK"): # UZAK=10: kamera uzaklığı (m), büyük boss kareye sığsın.
			back = float(OS.get_environment("UZAK"))
		cam.set_process(false)
		cam.global_position = hero.position + Vector3(0, 0.62, 0.78).normalized() * back + Vector3(0, 0.7, -0.6)
		cam.look_at(hero.position + Vector3(0, 1.0 if args[1] != "boss" else 1.6, -0.6 if args[1] != "boss" else -2.0))
	if args[1].begins_with("konak4:"):
		Hub4.look(main)
	if n < next:
		return false
	done += 1
	var path := args[2] if shots.size() == 1 else args[2].replace(".png", "_%d.png" % done)
	root.get_texture().get_image().save_png(path)
	print("VITRIN " + path)
	if done < shots.size():
		return false
	quit()
	return true
