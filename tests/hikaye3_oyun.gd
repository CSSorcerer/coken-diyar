extends SceneTree
## 3. ve 4. perdenin küçük hikâyeleri (GDD 16: 24, 26-31, 34, 44) gerçek oyunda: XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/hikaye3_oyun.gd [-- tohum,tohum]
## Kahraman bölgenin girişinden hikâyenin yanına kendi adımıyla yürür (yol bulucu ve çarpma açık), düğmesine basar ya da vurur; tepkisi ve izi denetlenir.
## Canavarlar kaldırılır, can yükseltilir: savaş bu sınamanın işi değildir. Son sahne olayla başlatılır.

const PathFinder := preload("res://game/scripts/map/path_finder.gd")

var main: Node
var fails := 0
var told := {}
var walked := 0.0
var row := "" ## Hangi tohum ve bölge.

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - %s: %s" % [row, text])

func _initialize() -> void:
	_run()

func frames(count: int) -> void:
	for n in count:
		await process_frame
		var text: String = main.get_node("Emanetler").caption.text
		if text != "":
			told[text] = true

## `waits`: kendiliğinden gelen söz, süren söz bitene dek sırasını bekler.
func said(key: String, waits := false) -> void:
	for n in 1200:
		if not waits or told.has(main.tr(key)):
			break
		await frames(1)
	check(told.has(main.tr(key)) and main.tr(key) != key, "söylenmedi: " + key)

## Oraya kadar yürür; kare başına altı adım (hızlandırılmış ama aynı adım kuralı; yolu mouse_control.gd _walk gibi 0,15 sn'de bir yeniler).
func walk(to: Vector3, near: float, what: String) -> void:
	var hero: Node3D = main.player
	var next: Vector3 = hero.position
	var wait := 0.0
	for n in 1500:
		if main.traps.land.flat(hero.position, to) <= near:
			return
		for k in 6:
			wait -= 1.0 / 60.0
			if wait <= 0.0 or main.traps.land.flat(next, hero.position) < 0.2:
				wait = 0.15
				next = PathFinder.next_point(main.room, hero.position, to)
			var way := Vector2(next.x - hero.position.x, next.z - hero.position.z)
			var before := hero.position
			hero.step(1.0 / 60.0, way.normalized(), false)
			walked += before.distance_to(hero.position)
		await frames(1)
	print("    durum: duraklı %s, kasabada %s, can %s, yakında %s" % [paused, main.town.inside, main.player.health.hp, main.town.near])
	check(false, "%s yanına yürünemedi: %s, hedef %s" % [what, hero.position, to])

func tales() -> RefCounted:
	return main.traps.land.by["hikaye"]

func enter(id: String) -> void:
	main.player.health.hp = main.player.health.max_hp # Boşluğa düşmek canın beşte birini alır: uzun yürüyüşte ölüp kasabaya dönmesin.
	main.load_map(id)
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	main.swarm_view.swarm.clear()
	await frames(4)
	row = "%s tohum %d" % [id, main.map_seed]
	_apart()

## Hiçbir hikâyenin düğmesi geçide, çıkışa, görev nesnesine ya da öteki hikâyeye karışmaz.
func _apart() -> void:
	var flat: Callable = main.traps.land.flat
	var spots: Array = tales().spots
	for n in spots.size():
		var at: Vector3 = spots[n]["at"]
		check(flat.call(at, main.start_at) > 3.5, "%s girişe %.1f m" % [spots[n]["ad"], flat.call(at, main.start_at)])
		check(flat.call(at, main.exit_at) > 3.9 or main.exit_at == Vector3.INF, "%s çıkışa %.1f m" % [spots[n]["ad"], flat.call(at, main.exit_at)])
		for thing: Dictionary in main.get_node("Emanetler").things:
			check(not thing["kullan"] or flat.call(at, thing["at"]) > 3.0, "%s görev nesnesine (%s) %.1f m" % [spots[n]["ad"], thing["id"], flat.call(at, thing["at"])])
		for k in n: # Aynı yerin sırayla çıkan iki düğmesi (kayıp eşya dolabı) karışmaz.
			if [spots[n], spots[k]].any(func(s: Dictionary) -> bool: return (s["hazir"] as Callable).is_valid() and not s["hazir"].call()):
				continue
			check(flat.call(at, spots[k]["at"]) > 2.0, "%s ile %s %.1f m" % [spots[n]["ad"], spots[k]["ad"], flat.call(at, spots[k]["at"])])

## Yanına yürür, düğmesine basar.
func touch(tag: String) -> bool:
	var spots: Array = tales().spots.filter(func(s: Dictionary) -> bool: return s["ad"] == tag)
	check(not spots.is_empty(), tag + " bölgede yok")
	if spots.is_empty():
		return false
	await walk(spots[0]["at"], 1.2, tag)
	await frames(2)
	check(tales().close.get("ad", "") == tag, "%s düğmesi çıkmadı: %s" % [tag, tales().close.get("ad", "yok")])
	check(main.town.near == "hikaye" and main.town.reach.text() == main.tr("TALE_%s_DO" % tag), "%s yazısı: %s" % [tag, main.town.reach.text()])
	main.town.interact()
	await frames(2)
	return true

## Lambanın yanında, girişten varılan en yakın yer.
func beside(lamp: Dictionary) -> Vector3:
	var land: Node3D = main.traps.land
	var ways: Dictionary = (load("res://game/scripts/map/mechanics/tales_parts.gd") as GDScript).reachable(land)
	var best := Vector3.INF
	for tile: int in ways:
		var at: Vector3 = main.room.tile_center(tile)
		if main.room.solids.hit(at, 0.36).is_empty() and (best == Vector3.INF or land.flat(at, lamp["sus"]["at"]) < land.flat(best, lamp["sus"]["at"])):
			best = at
	check(land.flat(best, lamp["sus"]["at"]) < 7.5, "lamba yürünen yerden %.1f m uzak: çözülmesi görülmez" % land.flat(best, lamp["sus"]["at"]))
	return best

func _run() -> void:
	await process_frame
	(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await frames(4)
	main.player.health.setup(1e7)
	var seeds: Array = [3, 11, 27]
	for word in OS.get_cmdline_user_args():
		seeds = Array(word.split(",")).map(func(s: String) -> int: return int(s))
	seed(846365) # Harita 980416: çekmece dolabı kedinin 1,1 m dibine konuyordu.
	await enter("MAP_004")
	check(main.map_seed == 980416, "beklenen harita kurulmadı: %d" % main.map_seed)
	for n: int in seeds:
		seed(n)
		main.quests.state.clear()
		main.hero.journey.heard.clear()
		told.clear()
		await _frost_road()
		await _mine()
		await _vein()
		await _city()
		await _forge()
		print("TOHUM %d bitti, %d hata, %d m yürüdü" % [n, fails, walked])
	await _summit()
	print("SONUC: %d hata" % fails)
	quit(1 if fails else 0)

func _frost_road() -> void:
	await enter("MAP_016")
	var tale: RefCounted = tales().tale
	if await touch("KARTOPU"):
		check(tale.balls[0]["hal"] == "duser", "kartopu düşmüyor")
		await frames(60)
		check(tale.balls[0]["hal"] == "yerde" and tale.balls[0]["parca"].has("silik"), "kartopu yerde değil")
		check(main.room.painted.layers._sets.has("MDL_161:kar_cukur"), "karda çukur yok")
		said("TALE_KARTOPU")
	if await touch("ELLER"):
		check(tale.hands[0]["catlak"] == 1, "buz çatlamadı")
		await frames(40)
		said("TALE_ELLER_1")
		await walk(tales().spots.filter(func(s: Dictionary) -> bool: return s["ad"] == "ELLER")[0]["at"], 1.2, "ELLER") # Rüzgâr ve buz bu arada itmiş olabilir.
		await frames(2)
		main.town.interact()
		await frames(120)
		check(tale.hands[0]["catlak"] == 2 and tale.hands[0]["t"] == 1.0, "parmaklar değmedi")
		said("TALE_ELLER")
	for lamp: Dictionary in tale.lamps.slice(0, 1): # Makas çevrilmeden lamba buz bırakmaz.
		await walk(beside(lamp), 0.8, "donmuş lamba")
		main.traps.land.blow(lamp["sus"]["at"], 0.5)
		await frames(5)
		check(lamp["hal"] == "donuk", "lamba makassız salındı")

func _mine() -> void:
	for id: String in (["QST_015", "QST_016", "QST_017"] if main.quests.state.is_empty() else []): # Oyuncu madene görevleriyle gelir: nesneleri de bölgededir.
		main.quests.accept(id)
	await enter("MAP_003")
	var tale: RefCounted = tales().tale
	check(tale.cages.size() == 1, "kafes yok")
	for cage: Dictionary in tale.cages:
		await walk(cage["at"] * Vector3(1, 0, 1) + Vector3(0, 0, 1.4), 0.6, "kafes")
		await frames(5)
		check(not cage["hazir"] and cage["hal"] == "asili", "kafes ötmedi")
		await said("TALE_KAFES", true)
		main.traps.land.blow(cage["at"], 0.35)
		await frames(120)
		check(cage["hal"] == "kirik", "kafes kırılmadı")
		said("TALE_KAFES_SON")
		cage["t"] = 0.0
		await frames(30)
		check(cage["hal"] == "kirik", "kırık kafes kıpırdadı")
	if not tale.carts.is_empty():
		var cart: Dictionary = tale.carts[0]
		var rails: Array = main.traps.list.filter(func(r: Dictionary) -> bool: return r.has("hat"))
		if await touch("CUVAL"):
			await frames(60)
			check(cart["hal"] == "devrik" and cart["mektup"].size() >= 3, "vagon devrilmedi: %s %d" % [cart["hal"], cart["mektup"].size()])
			said("TALE_CUVAL")
			await touch("CUVAL_OKU")
			said("TALE_CUVAL_OKU")
		check(not rails.is_empty(), "raylı maden raysız")
	check(tale.lamps.size() >= 1, "sallanan lamba yok")
	if not tale.lamps.is_empty(): # Makas gerçekten çevrilir: görev nesnesi.
		var things: Node3D = main.get_node("Emanetler")
		var switch_: Dictionary = things.things.filter(func(x: Dictionary) -> bool: return x["id"] == "QST_016")[0]
		await walk(switch_["at"] + Vector3(0, 0, 0.4), 1.3, "makas")
		await frames(2)
		things.use()
		await frames(2)
		check(main.quests.progress("QST_016") == 1, "makas çevrilmedi")
		var lamp: Dictionary = tale.lamps[0]
		var frozen: Vector3 = lamp["isik"]["yer"] if lamp.has("isik") else Vector3.ZERO
		check(lamp.has("isik") and lamp.has("hale"), "lambanın ışığı bulunamadı")
		await walk(beside(lamp), 0.8, "lamba")
		await frames(10)
		check(lamp["hal"] != "donuk", "makas lambayı çözmedi")
		await frames(60 * 9)
		check(lamp["hal"] == "durdu" and lamp.get("yanar", false), "salınım bitmedi")
		check(lamp["isik"]["yer"].distance_to(frozen) > 0.4, "ışık lambayla gitmedi")
		await said("TALE_LAMBA", true)

func _vein() -> void:
	main.quests.state.clear()
	await enter("MAP_017")
	var tale: RefCounted = tales().tale
	check(not tale.dawn.is_empty(), "şafak buzu yok")
	if await touch("SAFAK"):
		check(tale.dawn["guc"] < 1.0 and tale.dawn["parla"] > 0.5, "şafak ısınmadı")
		said("TALE_SAFAK")
		await frames(150)
		check(main.skill_view.book.acted.is_connected(tale._heard), "ötüş yeteneği dinlenmiyor")
		tale._heard("kullan", main.player.position, {"id": "SKL_103"}) # Kurye'de o yetenek yok: olay doğrudan verilir.
		check(tale.dawn["guc"] == 1.0, "ötüş duyulmadı")
	if await touch("KASIK"):
		said("TALE_KASIK")
		check(not tale.table.has("cicek"), "çiçek erken açtı")
	# Çorba görevi: sofra görevin nesnesi olur, tas konunca kaşık döner, çiçek açar.
	main.quests.accept("QST_018")
	await frames(3)
	var things: Array = main.get_node("Emanetler").things.filter(func(x: Dictionary) -> bool: return x["id"] == "QST_018")
	check(things.size() == 1 and tale.table["hal"] == "bekler" and not tale.table.has("kendi"), "görevin sofrası benimsenmedi")
	if things.size() == 1:
		var rest: Transform3D = tale.table["kasik"].transform
		await walk(things[0]["at"], 1.5, "sofra")
		await frames(2)
		check(main.town.near == "nesne", "sofranın düğmesi: " + main.town.near)
		main.town.interact()
		await frames(60 * 7)
		check(main.quests.status("QST_018") == "hazir", "çorba konmadı")
		check(tale.table["kasik"].transform != rest and tale.table.has("cicek"), "kaşık kıpırdamadı ya da çiçek açmadı")
		said("TALE_CICEK")
	await enter("MAP_017") # Dönünce iz durur.
	tale = tales().tale
	check(tale.table.get("hal", "") == "icildi" and tale.table.has("cicek"), "sofranın izi kalmadı")
	if await touch("KASIK"):
		said("TALE_KASIK_SON")
	var was: String = main.class_id
	main.class_id = "CHR_002"
	await enter("MAP_017")
	if await touch("OTUS"):
		check(tales().tale.dawn["guc"] == 1.0, "tavuk ötünce şafak doğrulmadı")
		said("TALE_OTUS")
	main.class_id = was

func _city() -> void:
	main.quests.accept("QST_020")
	await enter("MAP_004")
	var wave: RefCounted = tales().tale.wave
	check(not wave.waves.is_empty(), "dalga duvarı yok")
	var sites: int = main.traps.land.by["asili_dalga"].sites.size()
	check(sites == int(main.traps.land.by["asili_dalga"].cfg["sayi"]), "asılı su sayısı %d" % sites)
	for one: Dictionary in wave.waves.slice(0, 1):
		await walk(one["yer"], 1.2, "dalga")
		for k in 2:
			main.traps.land.blow(one["sus"]["at"] + (one["sus"]["durus"] as Basis) * Vector3(0, 0, 1.2), 0.35)
			check(one["t"] > 0.0, "dalga uğuldamadı")
			await frames(130)
		check(one["damla"] == 2 and not one["ayna"].is_empty() and one["boy"] > 0.6, "su aynası kalmadı: %s" % str(one["boy"]))
		check((one["sus"]["parca"]["yer"] as Transform3D).basis.is_equal_approx(one["sus"]["durus"]), "dalga yamuk kaldı")
		said("TALE_DALGA")
		said("TALE_DALGA_AYNA")

func _forge() -> void:
	main.quests.accept("QST_022")
	await enter("MAP_006")
	var shovels: RefCounted = tales().tale.shovels
	check(not shovels.pair.is_empty(), "kürekler için duvar bulunamadı")
	if await touch("KUREK"):
		await frames(250)
		check(shovels.pair["hal"] == "bitti" and shovels.pair.has("tahta") and shovels.pair["adim"].size() >= 8, "küçük kürek yatmadı ya da seksek çıkmadı")
		var up: Vector3 = (shovels.pair["kucuk"]["yer"] as Transform3D).basis.y.normalized()
		check(up.y < 0.4, "küçük kürek hâlâ ayakta: %s" % up)
		check((shovels.pair["buyuk"]["yer"] as Transform3D).basis.y.normalized().y > 0.7, "büyük kürek saplanmadı")
		said("TALE_KUREK")
		said("TALE_SEKSEK")

func _summit() -> void:
	await enter("MAP_021")
	var post: Node3D = main.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n.get_script() != null and n.get_script().resource_path.ends_with("last_post.gd"))[0]
	var letter: Node3D = post._parts["zarf"]
	var before := letter.global_transform
	for k in 3:
		main.traps.land.blow(post.DESK, 3.0)
		main.traps.land.heat(post.DESK, 3.0)
		await frames(80)
	check(letter.global_transform == before and is_zero_approx(letter.get_node("Kapak").rotation.x), "darbe zarfı kıpırdattı")
	said("TALE_ZARF")
	post.state = post.OVER
	await frames(200)
	check(letter.get_node("Kapak").rotation.x < -2.0 and letter.global_transform == before, "zarf son sahnede açılmadı")
