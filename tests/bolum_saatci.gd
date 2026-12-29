extends RefCounted
## Saatçi (GDD 18): 24 yetenek, dakika borcu, giden ve dönen ibre, ağır akan ve duran an (mermi, çöken karo, boss), yankı, geri sarma tamponu, ikinci düşünce,
## kurulan yay, muhafız sayısı, büyük maşa, çift silah, sarkaç, kulenin duruşu ve durgun balon, sınıf eşyası, kayıt, bosslarla sözleri.

const Kit := preload("res://tests/bolum_yetenek.gd")
const Resource_ := preload("res://game/scripts/player/resource.gd")
const ClassGear := preload("res://game/scripts/items/class_gear.gd")
const Text := preload("res://game/scripts/skills/skill_text.gd")
const Past := preload("res://game/scripts/skills/kinds/saatci_iz.gd")
const CLOCK := "CHR_005"
const STEP := 1.0 / 60.0
const PATH := "user://sinama_saatci.json"

var t: SceneTree
var kit: RefCounted

func _world(id := "", rank := 1) -> Array:
	kit = Kit.new()
	kit.t = t
	kit.db = t._db()
	var s: RefCounted = kit._swarm()
	var b: RefCounted = t._book(CLOCK)
	b.swarm = s
	b.room = s.ground
	b.hero.level = 30
	b.hero.base = kit.db.get_data(CLOCK)
	var p: Node3D = kit._walker(b)
	s.world = Kit.Site.new()
	var res := Resource_.new()
	res.setup(p, kit.db.get_data(CLOCK), s)
	b.engine.set_meta("kaynak", res)
	if id != "":
		b.raise(id, rank)
		b.slots[0] = id
	b.tick(STEP, p.position) # Dinleyiciler ilk karede bağlanır.
	return [s, b, p, res]

func _end(w: Array) -> void:
	w[1].engine.clear()
	w[2].free()
	kit.db.free()

func _run(w: Array, seconds: float) -> void:
	for k in int(seconds / STEP):
		w[1].tick(STEP, w[2].position)

func _dummy(s: RefCounted, at: Vector3, hp := 5000.0) -> void:
	s.spawn("ENM_001", at, 0.0)
	s.hp[-1] = hp

func test_butun_yetenekleri_calisir() -> void:
	var trees := {}
	for id: String in t._book(CLOCK).skills:
		var w := _world(id, 3)
		var s: RefCounted = w[0]
		var b: RefCounted = w[1]
		var d: Dictionary = b.skills[id]
		trees[d["agac"]] = trees.get(d["agac"], 0) + 1
		for locale: String in ["en", "tr"]:
			TranslationServer.set_locale(locale)
			t.check(TranslationServer.translate(id + "_DESC") != id + "_DESC", id + ": metin yok")
			for line in Text.lines(b, id, 2) + Text.synergies(b, id):
				t.check(not "UI_" in line, "%s: çevirisiz satır %s" % [id, line])
		t.check(not Text.lines(b, id, 2).is_empty(), id + ": sayılar yazılmalı")
		for k in 6:
			_dummy(s, Vector3(1.5 + k * 0.7, 0, 0.3 * (k % 3)))
		if d["tur"] == "aktif":
			t.check(b.use(0, Vector3.ZERO, Vector3.RIGHT), id + " kullanılamadı")
		_run(w, 7.0)
		var harmed := false
		for i: int in s.count():
			harmed = harmed or s.hp[i] < 4999.0
		if d["tur"] == "aktif" and float(d.get("hasar", 0.0)) > 0.0:
			t.check(harmed, id + " hasar vermedi")
		_run(w, 14.0)
		b.engine.clear()
		t.check(b.engine.live.all(func(e: Dictionary) -> bool: return e["tur"] == "yoldas") and not w[2].carried and absf(w[2].haste) < 0.001, "%s arkasında kalan: %s" % [id, str(b.engine.live)])
		_end(w)
	TranslationServer.set_locale("en")
	t.check(trees == {"saniye": 8, "zemberek": 8, "keske": 8}, "ağaç başına 8: %s" % str(trees))

func _shot(s: RefCounted, at: Vector3) -> void:
	s.shots.append({"pos": at, "dir": Vector3.LEFT, "speed": 6.0, "damage": 30.0, "left": 3.0, "nasil": {}})

func test_dakika_borcu() -> void:
	var w := _world("SKL_220", 1)
	var h: RefCounted = w[2].health
	h.setup(100.0)
	h.setup_mana(65.0, 0.0)
	h.mana = 4.0
	t.check(w[1].use(0, Vector3.ZERO, Vector3.RIGHT) and is_equal_approx(h.mana, -4.0), "dakikası yetmeyen borçlanır: %f" % h.mana)
	h.mana = -26.0
	w[1].cooldowns.clear()
	t.check(not w[1].use(0, Vector3.ZERO, Vector3.RIGHT), "borç otuzu geçemez")
	for k in 310:
		w[3].tick(STEP)
	t.check(absf(h.mana) < 0.01 and absf(h.hp - 87.0) < 0.2, "beş saniyede, dakikası yarım canla kapanır: %f, %f" % [h.mana, h.hp])
	h.mana = -30.0
	h.hp = 3.0
	for k in 310:
		w[3].tick(STEP)
	t.check(is_equal_approx(h.hp, 1.0), "borç öldürmez: %f" % h.hp)
	_end(w)

func test_ibre_gider_doner() -> void:
	var w := _world("SKL_220", 1)
	_dummy(w[0], Vector3(4, 0, 0))
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.4)
	var once: float = 5000.0 - w[0].hp[0]
	_run(w, 1.6)
	t.check(once > 0.0 and is_equal_approx(5000.0 - w[0].hp[0], once * 2.0), "giderken ve dönerken vurur: %f, %f" % [once, 5000.0 - w[0].hp[0]])
	t.check(w[1].engine.live.is_empty(), "ele gelince biter")
	w[0].ground.walls[Vector2i(3, 0)] = true # Duvardan da döner.
	w[1].cooldowns.clear()
	var turned := [0]
	w[1].acted.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: turned[0] += int(what == "doner") + 10 * int(what == "yakalar"))
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 2.0)
	t.check(turned[0] == 11, "duvara değen ibre de sahibine döner: %d" % turned[0])
	_end(w)

func test_yavas_dakika() -> void:
	var w := _world("SKL_221", 1)
	w[1].aim = Vector3(5, 0, 0)
	_dummy(w[0], Vector3(5, 0, 0))
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.1)
	t.check(w[0].fx[0].has("yavas"), "içindeki ağırlaşır")
	_shot(w[0], Vector3(5, 0.8, 0))
	_shot(w[0], Vector3(-6, 0.8, 0))
	for k in 30: # Sürü mermiyi yürütür, alan geri iter.
		for shot: Dictionary in w[0].shots:
			shot["pos"] += shot["dir"] * float(shot["speed"]) * STEP
			shot["left"] -= STEP
		w[1].tick(STEP, w[2].position)
	t.check(absf((5.0 - w[0].shots[0]["pos"].x) - 1.2) < 0.05 and absf((-6.0 - w[0].shots[1]["pos"].x) - 3.0) < 0.05, "içindeki mermi beşte iki hızla: %f, %f" % [5.0 - w[0].shots[0]["pos"].x, -6.0 - w[0].shots[1]["pos"].x])
	_end(w)

func test_duran_saat() -> void:
	var w := _world("SKL_227", 1)
	_dummy(w[0], Vector3(3, 0, 0))
	w[0].spawn("BOS_001", Vector3(-4, 0, 0), 0.0)
	w[0].hp[1] = 9000.0
	_shot(w[0], Vector3(4, 0.8, 0))
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	t.check(w[0].fx[0]["sersem"]["left"] > 2.4 and w[0].fx[1]["sersem"]["left"] < w[0].fx[0]["sersem"]["left"] * 0.6, "herkes durur, boss daha az: %s" % str(w[0].fx[1].get("sersem", {})))
	for k in 60:
		w[0].shots[0]["pos"] += Vector3.LEFT * 6.0 * STEP
		w[0].shots[0]["left"] -= STEP
		w[1].tick(STEP, w[2].position)
	t.check(w[0].shots.size() == 1 and absf(w[0].shots[0]["pos"].x - 4.0) < 0.01, "mermi havada asılı kalır: %f" % w[0].shots[0]["pos"].x)
	_run(w, 1.7)
	t.check(w[0].shots.is_empty() and w[1].engine.live.is_empty(), "zaman yetişince yere düşer")
	_end(w)

func test_coken_karo_durur() -> void: # Gerçek zemin: sarsılan karonun saati durur, sonra kaldığı yerden sürer.
	var w := _world("SKL_227", 1)
	var room: Node3D = load("res://game/scripts/map/tile_room.gd").new()
	var karo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["karo"]
	room.build(t._field(15), karo, 5.0, 3)
	w[1].room = room
	var at: Vector3 = room.tile_center(room.tile_at(Vector3(2.5, 0, 0)))
	room.crack(at, 0.5)
	var i: int = room.tile_at(at)
	t.check(room.grid.state[i] == room.grid.UYARI, "karo sarsılmalı")
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	for k in 120:
		room.grid.tick(STEP)
		w[1].tick(STEP, w[2].position)
	t.check(room.grid.state[i] == room.grid.UYARI and room.is_walkable(at), "duran saatte karo düşmez")
	var fell := false
	for k in 240:
		room.grid.tick(STEP)
		w[1].tick(STEP, w[2].position)
		fell = fell or room.grid.state[i] != room.grid.UYARI
	t.check(fell, "sonra düşer")
	w[1].room = w[0].ground
	room.free()
	_end(w)

func test_geri_al() -> void:
	var w := _world("SKL_241", 1)
	var h: RefCounted = w[2].health
	h.setup(100.0)
	for k in 240: # Dört saniye yürür; ikinci saniyede yaralanır.
		w[2].position = Vector3(k * STEP, 0, 0)
		if k == 120:
			h.hp = 40.0
		w[1].tick(STEP, w[2].position)
	w[2].fx["yanik"] = {"left": 3.0, "guc": 5.0, "yigin": 1}
	w[1].use(0, w[2].position, Vector3.RIGHT)
	t.check(absf(w[2].position.x - 1.0) < 0.15, "üç saniye önceki yer: %f" % w[2].position.x)
	t.check(is_equal_approx(h.hp, 70.0), "kaybettiğinin yarısı geri gelir: %f" % h.hp)
	t.check(w[2].fx.is_empty() and h.invulnerable > 0.0, "üstündeki yanık geride kalır")
	# Dönülecek yer çöktüyse yol üstündeki ilk sağlam yer.
	w[1].cooldowns.clear()
	for k in 200:
		w[2].position = Vector3(10.0 + k * STEP, 0, 0)
		w[1].tick(STEP, w[2].position)
	w[0].ground.holes[Vector2i(10, 0)] = true
	w[1].use(0, w[2].position, Vector3.RIGHT)
	t.check(w[2].position.x >= 11.0 and w[2].position.x < 11.3, "çöken yere dönmez: %f" % w[2].position.x)
	# Bölge değişince geçmiş silinir: eski haritanın yerine dönülmez.
	w[1].tick(STEP, w[2].position)
	w[1].clear()
	t.check(Past.frames(w[1].engine).is_empty(), "bölge değişince geçmiş boşalır")
	w[2].position = Vector3(60, 0, 0)
	for k in 60:
		w[1].tick(STEP, w[2].position)
	w[1].cooldowns.clear()
	w[1].use(0, w[2].position, Vector3.RIGHT)
	t.check(is_equal_approx(w[2].position.x, 60.0), "yeni bölgede kalır: %f" % w[2].position.x)
	_end(w)

func test_yanki() -> void:
	var w := _world("SKL_240", 1)
	_dummy(w[0], Vector3(2, 0, 0))
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	w[0].wound(0, 100.0)
	_run(w, 0.3)
	t.check(is_equal_approx(w[0].hp[0], 4900.0), "gölge biraz geriden gelir")
	_run(w, 0.2)
	var left: float = 4900.0 - 100.0 * float(w[1].skills["SKL_240"]["yanki"])
	t.check(is_equal_approx(w[0].hp[0], left), "darbenin payı yeniden iner: %f" % w[0].hp[0])
	_run(w, 1.0)
	t.check(is_equal_approx(w[0].hp[0], left), "yankının yankısı olmaz")
	w[0].Harm.afflict(w[0], 0, "yanik", 20.0, 1.0)
	var heard := [0]
	w[1].acted.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: heard[0] += int(what == "yanki"))
	for k in 90:
		w[0].flash[0] = 0.0
		w[0].Harm.tick(w[0], 0, STEP)
		w[1].tick(STEP, w[2].position)
	t.check(heard[0] == 0 and w[0].hp[0] < left, "süreli hasar yankılanmaz: %d" % heard[0])
	_end(w)

func test_bir_daha_dusun() -> void:
	var w := _world("SKL_243", 1)
	_dummy(w[0], Vector3(4, 0, 0))
	w[1].aim = Vector3(4, 0, 0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 1.0)
	w[0].wound(0, 1000.0)
	_run(w, 2.8)
	t.check(is_equal_approx(w[0].hp[0], 4000.0), "işaret sürerken bekler")
	_run(w, 0.4)
	t.check(is_equal_approx(w[0].hp[0], 4000.0 - 1000.0 * float(w[1].skills["SKL_243"]["tekrar"])), "bitince aldığının payı yeniden: %f" % w[0].hp[0])
	_end(w)

func test_ana_zemberek() -> void:
	var w := _world("SKL_236", 1)
	_dummy(w[0], Vector3(5, 0, 0))
	_dummy(w[0], Vector3(5, 0, 3))
	w[1].aim = Vector3(9, 0, 0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 1.0)
	t.check(w[0].hp[0] == 5000.0 and w[2].haste < 0.0, "kurarken vurmaz, ağır yürür")
	_run(w, 1.2)
	var full: float = 5000.0 - w[0].hp[0]
	t.check(full >= w[1].engine.damage("SKL_236") and w[0].hp[1] == 5000.0 and absf(w[2].haste) < 0.001, "dolunca çizgi boyunca boşalır: %f" % full)
	w[0].hp[0] = 5000.0
	w[0].fx[0].clear()
	w[1].cooldowns.clear()
	w[1].vitals.mana = 99.0
	if not InputMap.has_action("skill_1"):
		InputMap.add_action("skill_1")
	Input.action_press("skill_1")
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.4)
	Input.action_release("skill_1")
	_run(w, 0.1)
	var part: float = 5000.0 - w[0].hp[0]
	t.check(part > full * 0.25 and part < full * 0.45 and w[1].engine.live.is_empty(), "erken bırakılan zayıf vurur: %f / %f" % [part, full])
	_end(w)

func test_kurduklari() -> void:
	var w := _world("SKL_230", 1)
	w[1].raise("SKL_235", 1)
	for k in 5:
		w[1].cooldowns.clear()
		w[1].vitals.mana = 99.0
		w[1].aim = Vector3(2.0 + 0.4 * k, 0, 0)
		w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	t.check(w[1].engine.live.size() == 3, "iki muhafız, yedek parçayla üç: %d" % w[1].engine.live.size())
	var plain: float = w[1].engine.damage("SKL_230")
	w[1].raise("SKL_232", 2)
	t.check(is_equal_approx(w[1].engine.damage("SKL_230"), plain * 1.2), "yağlı dişliler kurduklarına işler")
	w[1].clear()
	w[1].raise("SKL_237", 1)
	w[1].slots[1] = "SKL_237"
	w[1].vitals.mana = 200.0
	_dummy(w[0], Vector3(5, 0, 0))
	w[1].aim = Vector3(2, 0, 0)
	w[1].use(1, Vector3.ZERO, Vector3.RIGHT)
	_run(w, 0.8)
	var beat: float = 5000.0 - w[0].hp[0]
	t.check(beat > 0.0 and w[1].engine.live.size() == 1, "büyük maşa vurur, bir tanedir")
	_end(w)

func test_odunc_zaman_ve_bir_dakika_once() -> void:
	var w := _world("SKL_226", 1)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	t.check(is_equal_approx(w[1].stats.total("hiz"), 0.25), "hızlanır")
	_run(w, 7.05)
	t.check(w[2].fx.has("yavas") and absf(w[1].stats.total("hiz")) < 0.001, "sonunda bedelini öder")
	w[1].raise("SKL_247", 1)
	w[1].slots[1] = "SKL_247"
	var h: RefCounted = w[2].health
	h.setup(100.0)
	h.hp = 10.0
	h.setup_mana(65.0, 0.0)
	h.debt = 30.0
	h.mana = 25.0
	t.check(w[1].use(1, Vector3.ZERO, Vector3.RIGHT), "borçla da kullanılır")
	t.check(is_equal_approx(h.hp, 100.0) and w[1].cooldowns["SKL_226"] == 0.0 and w[1].cooldowns["SKL_247"] > 90.0 and h.mana == 0.0, "can, bekleme ve borç geri sarılır; kendisi beklemede kalır")
	_end(w)

func test_atla_bosluktan_gecer() -> void:
	var w := _world("SKL_224", 1)
	for x in range(1, 5):
		w[0].ground.holes[Vector2i(x, 0)] = true
	w[1].aim = Vector3(9, 0, 0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	t.check(is_equal_approx(w[2].position.x, 6.0), "boşluğun öbür yanında belirir: %f" % w[2].position.x)
	_dummy(w[0], Vector3(0.4, 0, 0))
	_run(w, 0.3)
	t.check(w[0].fx[0].has("yavas"), "bıraktığı saniye ağırdır")
	_end(w)

func test_cift_ibre_ve_sarkac() -> void:
	var db: Node = t._db()
	for row: Array in [["WPN_016", Vector3(1.4, 0, 0), 2, 40], ["WPN_017", Vector3(4, 0, 0), 2, 110]]:
		var a: RefCounted = load("res://game/scripts/weapons/arsenal.gd").new()
		a.defs = db.all("WPN_")
		a.swarm = t._swarm()
		a.give(row[0])
		_dummy(a.swarm, row[1])
		_dummy(a.swarm, row[1] + Vector3(0.3, 0, 0))
		for k in int(row[3]):
			a.tick(STEP, Vector3.ZERO, k == 0, Vector3.RIGHT)
		var once: float = a.damage(a.defs[row[0]]) * float(a.defs[row[0]].get("pay", 1.0))
		t.check(absf(5000.0 - a.swarm.hp[0] - once * row[2]) < 0.01 and absf(5000.0 - a.swarm.hp[1] - once * row[2]) < 0.01, "%s ikisine de iki kez değer: %f / %f" % [row[0], 5000.0 - a.swarm.hp[0], once])
		t.check(a.shots.is_empty() and a.swings.pending.is_empty(), row[0] + " bitince temiz kalır")
	db.free()

func test_zaman_ona_islemez() -> void: # Kulenin duruşu ve ocağın durgun balonu.
	var bench: RefCounted = load("res://tests/bolum_mekanik.gd").new()
	bench.t = t
	var w: Dictionary = bench._world(t._field(13), [{"tur": "durgun_balon", "sayi": 1}])
	var ball: Dictionary = w["land"].by["durgun_balon"].balls[0]
	var p: Node3D = w["player"]
	var far: Array = []
	for free_: bool in [false, true]:
		p.timeless = free_
		p.position = ball["at"]
		var from := p.position
		for k in 10:
			p.step(STEP, Vector2.RIGHT, false)
		far.append(p.position.distance_to(from))
	t.check(is_equal_approx(far[1], far[0] / w["land"].drag(ball["at"])), "balonda yavaşlamaz: %s" % str(far))
	bench._free(w)
	var db: Node = t._db()
	p = load("res://game/scripts/player/player.gd").new()
	p.setup(db.get_data(CLOCK), 9.0)
	t.check(p.timeless, "Saatçi zamansızdır")
	p.setup(db.get_data("CHR_001"), 9.0)
	t.check(not p.timeless, "Kurye değildir")
	p.setup(db.get_data(CLOCK), 9.0)
	# Duruş düğümleri uyutur; Saatçi'nin silahı ve yetenekleri uyanık kalır.
	var main := Node.new()
	main.set_script(_script("var player: Node3D\nvar arsenal_view: Node\nvar skill_view: Node\nvar swarm_view: Node"))
	var land := Node3D.new()
	land.set_script(_script("var by := {}", "Node3D"))
	var halt := RefCounted.new()
	halt.set_script(_script("func held() -> bool:\n\treturn true", "RefCounted"))
	land.by["durus"] = halt
	p.terrain = land
	main.player = p
	for name: String in ["arsenal_view", "skill_view", "swarm_view"]:
		var node := Node.new()
		node.set_process(false)
		main.set(name, node)
	Past.unbound(main)
	t.check(main.arsenal_view.is_processing() and main.skill_view.is_processing() and not main.swarm_view.is_processing(), "duruşta yalnız o vurabilir")
	for node: Node in [main.arsenal_view, main.skill_view, main.swarm_view, land, p, main]:
		node.free()
	db.free()

func _script(body: String, base := "Node") -> GDScript:
	var s := GDScript.new()
	s.source_code = "extends %s\n%s\n" % [base, body]
	s.reload()
	return s

func test_sinif_silahi_ganimet_kayit() -> void:
	var loot: RefCounted = t._loot()
	loot.class_id = CLOCK
	loot.level = 27
	loot.rng.seed = 5
	var seen := {}
	for k in 600:
		var item: Dictionary = loot.make_item(["siradan", "buyulu", "nadir", "benzersiz"][k % 4], 27, "silah")
		t.check(ClassGear.fits(loot.items[item["item"]], CLOCK), "başkasının silahı düştü: " + item["item"])
		if loot.items[item["item"]].get("sinif", "") == CLOCK:
			seen[item["item"]] = true
	t.check(seen.size() == 10, "on silahın hepsi düşebilmeli: %s" % str(seen.keys()))
	var db: Node = t._db()
	var bag: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag.items = loot.items
	bag.affixes = loot.affixes
	bag.class_id = CLOCK
	ClassGear.start(bag, db.get_data(CLOCK)["baslangic"])
	t.check(bag.belt.count("can") >= 2 and bag.belt.count("mana") >= 2 and bag.equipped.size() == 1, "başlangıç eşyası: %s" % str(bag.belt))
	bag.equipped["silah"] = {"item": "ITM_172", "nadirlik": "siradan", "ekler": [], "tanimli": true}
	t.check(ClassGear.weapon_id(bag, "WPN_016") == "WPN_017", "sarkaç silahı değiştirir")
	var save: GDScript = load("res://game/scripts/core/save.gd")
	var roster: GDScript = load("res://game/scripts/core/roster.gd")
	roster.erase(PATH)
	roster.create("Usta", CLOCK, PATH)
	t.check(save.active_class(PATH) == CLOCK, "seçilen sınıf açılmalı")
	var b: RefCounted = t._book(CLOCK)
	b.hero.base = db.get_data(CLOCK)
	b.raise("SKL_230", 2)
	b.slots = ["SKL_230", "", "", ""]
	save.write(save.snapshot(b.hero, bag, b, "t"), PATH)
	roster._cache.clear()
	var again: RefCounted = t._book(CLOCK)
	var bag2: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag2.items = bag.items
	save.apply(save.read(PATH), again.hero, bag2, again)
	t.check(again.ranks == b.ranks and again.slots == b.slots and bag2.equipped["silah"]["item"] == "ITM_172", "kayıt gidiş dönüş")
	roster.erase(PATH)
	db.free()

func test_bosslarla_sozleri() -> void:
	var words: RefCounted = load("res://game/scripts/skills/view_clock_words.gd").new()
	for boss: String in ["BOS_001", "BOS_002", "BOS_003", "BOS_004"]:
		words.said.clear()
		words._queue.clear()
		words.meet(boss, 1.0)
		words.meet(boss, 0.9)
		t.check(words._queue.size() == 1, boss + ": bir kez tanışırlar")
		words.meet(boss, 0.4)
		t.check(words._queue.size() == 2, boss + ": yarıda bir söz daha")
		words.farewell(boss)
		t.check(words._queue.size() == 1 and words._queue[0][1] == "CHR_005_%s_3" % boss, boss + ": son sözü")
		for n in [1, 2, 3]:
			for lang: String in ["en", "tr"]:
				t.check(TranslationServer.get_translation_object(lang).get_message("CHR_005_%s_%d" % [boss, n]) != "", "CHR_005_%s_%d (%s) yok" % [boss, n, lang])
	for key: String in ["CHR_005_LOW", "CHR_005_HURT", "CHR_005_INTRO", "CHR_005_CHIME", "CHR_005_ROLE"]:
		t.check(TranslationServer.get_translation_object("en").get_message(key) != "", key + " yok")

func test_ses_model_ve_agaclar() -> void:
	var db: Node = t._db()
	var res: Dictionary = db.get_data(CLOCK)["kaynak"]
	for key: String in [res["ad"], res["huy"]]:
		t.check(TranslationServer.get_translation_object("en").get_message(key) != "", key + " çevrilmemiş")
	for tree: String in db.get_data(CLOCK)["agaclar"]:
		t.check(TranslationServer.get_translation_object("en").get_message("UI_TREE_" + tree.to_upper()) != "", tree + " ağacının adı yok")
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))["olaylar"]
	for id: String in t._book(CLOCK).skills:
		if t._book(CLOCK).skills[id]["tur"] == "aktif":
			t.check(rules.has(id + "_salinir"), id + ": sesi yok")
	for id: String in ["SKL_234"]: # Yandaşın ortak sesi Tavuk'un paketindedir.
		for what: String in ["dogar", "gagalar", "yandas_olur"]:
			t.check(rules.has("%s_%s" % [id, what]), "%s_%s sesi yok" % [id, what])
	var model: Node = (load("res://assets/models/MDL_113.glb") as PackedScene).instantiate()
	var anim: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
	for name: String in db.get_data("MDL_113")["klipler"]:
		t.check(anim.has_animation(name), name + " klibi yok")
	var bones: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	for bone: String in ["saat", "koli", "akrep", "yelkovan", "sarkac", "agirlik"]:
		t.check(bones.find_bone(bone) >= 0, bone + " kemiği yok")
	model.free()
	var parts := {}
	var kit_: Node = (load("res://assets/models/MDL_116.glb") as PackedScene).instantiate()
	for m: Node in kit_.find_children("*", "MeshInstance3D", true, false):
		parts[String(m.name)] = true
	for part: String in db.get_data("MDL_116")["parcalar"]:
		t.check(parts.has(part), "MDL_116 içinde %s yok" % part)
	kit_.free()
	db.free()
