extends RefCounted
## Perde paketleri (GDD 11): liste her ileri perde dosyasını kapsar mı, paket yokken ana paketten bir yer kopar mı, bellekten düşüyor mu?

const PackList := preload("res://game/scripts/core/pack_list.gd")
const Packs_ := preload("res://game/scripts/core/packs.gd")
const Models := preload("res://game/scripts/map/models.gd")
const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")
const RoadScreen := preload("res://game/scripts/ui/road_screen.gd")

var t: SceneTree ## tests/run.gd

func _models_in(files: Array) -> Array:
	return files.filter(func(f: String) -> bool: return f.ends_with(".glb")).map(func(f: String) -> String: return f.get_file().get_basename())

func test_paket_listesi_tam() -> void:
	var out := []
	var code := OS.execute("python3", [ProjectSettings.globalize_path("res://tools/paketler.py"), "--denetle"], out)
	t.check(code == 0, "paket listesi eski: %s" % str(out))
	var seen := {}
	for act: String in PackList.plan():
		for path: String in PackList.plan()[act]["dosya"]:
			t.check(FileAccess.file_exists("res://" + path), path + " yok")
			t.check(not seen.has(path), path + " iki pakette")
			seen[path] = true
	# Listeyi ayrı yoldan sına: ileri perdenin haritalarının takımı ve canavarı ya pakettedir ya ilk bölgede (paket 0) de geçer.
	var db: Node = t._db()
	var looks: Dictionary = (load("res://game/scripts/map/theme.gd") as GDScript).all()
	var used := {0: {"MDL_031": true}, 1: {}, 2: {}, 3: {}, 4: {}, 5: {}, 6: {}}
	for id: String in db.registry:
		if not id.begins_with("MAP_") or not db.has_id(id):
			continue
		var map: Dictionary = db.get_data(id)
		var act := int(map.get("paket", map.get("perde", 1)))
		used[act][looks[map["gorunum"]]["takim"]] = true
		used[act][looks[map["gorunum"]].get("yikim", {}).get("takim", "")] = true
		for beast: String in map.get("dusmanlar", []) + ([map["boss"]] if map.has("boss") else []):
			if db.has_id(beast): # Verisi henüz gelmeyen canavar: core/acts.gd living.
				used[act][db.get_data(beast)["model"]] = true
	for act in [1, 2, 3, 4, 5, 6]:
		for model: String in used[act]:
			if model != "" and not used[0].has(model):
				t.check(PackList.is_late(model), "%s yalnız %d. pakette geçiyor ama ana pakette" % [model, act])
	for model: String in used[0]:
		t.check(not PackList.is_late(model), model + " ilk bölgede de geçiyor ama ayrı pakette")
	t.check(Models.SETS.has("MDL_070") and PackList.is_late("MDL_070") and PackList.is_late("MDL_081"), "orman ve maden takımı ayrı pakette olmalı")
	db.free()

## Ana paketteki modelin boyası da ana pakettedir: ileri perdenin modeli aynı atlası paylaşınca köyün geçit taşı ve ganimet webde dokusuz kalıyordu (0.25.0-0.25.3).
func test_ana_modelin_dokusu_ana_pakettedir() -> void:
	var late := {}
	for act: String in PackList.plan():
		for path: String in PackList.plan()[act]["dosya"]:
			late[path] = act
	for model: String in Models.SETS:
		if FileAccess.file_exists("res://assets/models/%s.glb" % model) and not late.has("assets/models/%s.glb" % model):
			for end: String in ["_renk.jpg", "_kabartma.png"]:
				var path: String = "assets/textures/" + Models.SETS[model] + end
				t.check(not late.has(path), "%s ana pakette, dokusu %s. pakette: %s" % [model, late.get(path, ""), path])

## Ana paketteki hiçbir sahne ve betik, paketteki dosyayı doğrudan (preload, ExtResource) istemez: paket yokken açılış kırılmaz.
func test_paketsiz_acilis_kirilmaz() -> void:
	var late: Array = []
	for act: String in PackList.plan():
		for path: String in PackList.plan()[act]["dosya"]:
			late.append(path.get_file())
	for dir: String in ["res://game/scripts", "res://game/scenes", "res://game/shaders"]:
		for sub: String in [""] + Array(DirAccess.get_directories_at(dir)):
			for file in DirAccess.get_files_at(dir.path_join(sub)):
				if file.get_extension() in ["gd", "tscn", "tres", "gdshader"]:
					var text := FileAccess.get_file_as_string(dir.path_join(sub).path_join(file))
					for name: String in late:
						t.check(not text.contains(name), "%s dosyası %s istiyor" % [file, name])
	var needed: Array = Models.at_start((load("res://game/scripts/map/theme.gd") as GDScript).of("mezarlik_yolu"))
	t.check(needed.has("MDL_024") and needed.has("MDL_031") and needed.has("MDL_025"), "açılışta gereken takım yok")
	for id: String in ["MDL_070", "MDL_080", "MDL_030"]:
		t.check(not needed.has(id), id + " açılışta yüklenmemeli")

func test_bolgeden_cikinca_atlas_duser() -> void:
	Models.mesh("MDL_070:fener")
	var atlas: WeakRef = weakref(Models.paint("orman").get_shader_parameter("renk"))
	t.check(atlas.get_ref() != null, "orman atlası yüklenmeli")
	Models.hold(["MDL_070", "MDL_071"])
	t.check(atlas.get_ref() != null, "bölgesindeyken atlas durmalı")
	Models.hold(["MDL_080", "MDL_081"])
	t.check(atlas.get_ref() == null, "bölgeden çıkınca orman atlası bellekten düşmeli")
	Models.mesh("MDL_031:ev_0")
	Models.hold([])
	t.check(Models._kits.has("MDL_031"), "kasabanın takımı durmalı")
	t.check(Models.mesh("MDL_070:fener").get_surface_count() > 0, "geri dönünce yeniden yüklenmeli")

func _bare() -> Node:
	var p: Node = Packs_.new()
	p.folder = "/tmp/yok_boyle_klasor"
	p._here = {1: true, 2: false, 3: true}
	return p

func test_indirme_dener_ve_bekler() -> void:
	var p := _bare()
	var got: Array = []
	t.check(not p.has_act(2) and not p.has_act(3) and p.has_act(1) and p.has_act(0), "hazır sayımı")
	p.fetch(2, func(at: float) -> void: got.append(at))
	p.fetch(3)
	t.check(p._queue == ([2] as Array[int]) and got == [0.5], "eksik paket bir kez sıraya girer")
	p._look = 1e9
	p._process(0.1)
	p._process(0.1)
	t.check(p.state == p.BROKEN and p.lost and p._rest == p.REST[0], "bulunamayan paket sonra yeniden denenir")
	p._process(5.0)
	p._process(0.1)
	p._process(0.1)
	t.check(p._rest == p.REST[1], "ara giderek uzar")
	p.free()

func test_bekleme_yazisi() -> void:
	var text := FileAccess.get_file_as_string("res://localization/metin.csv")
	for key: String in ["UI_ROAD_WAIT", "UI_ROAD_LOST", "UI_ROAD_BACK", "UI_ROAD_STALE", "UI_ROAD_RELOAD", "UI_HERO_WAIT", "UI_HERO_LOST"]:
		t.check(text.contains(key + ","), key + " yazısı yok")
	t.check(TranslationServer.get_translation_object("en").get_message("UI_ROAD_WAIT") % 40 == "The road ahead is still being drawn… 40%", "bekleme cümlesi")

## Kurye'den başka her açık kahramanın modeli, atlası, arayüzü ve sesi kendi paketindedir; portresi ana pakette kalır.
func test_kahraman_paketi() -> void:
	var db: Node = t._db()
	var kit: GDScript = load("res://game/scripts/ui/ui_kit.gd")
	var inside := {}
	for id: String in db.registry:
		if not id.begins_with("CHR_") or db.registry[id]["status"] != "active":
			continue
		var pack: int = PackList.pack_of(id)
		t.check((pack == 0) == (id == "CHR_001"), id + " paketi: %d" % pack)
		if pack == 0:
			continue
		var files: Array = PackList.plan()[str(pack)]["dosya"]
		inside[id] = files
		t.check(files.has("assets/models/%s.glb" % db.get_data(id)["model"]) and files.has("assets/arayuz/kahraman_%s.webp" % id), id + ": modeli ya da atlası pakette değil")
		t.check(PackList.hero_of(db.get_data(id)["model"]) == id and not PackList.is_late(db.get_data(id)["model"]), id + ": bölge değişince bellekten düşmemeli")
		t.check(kit.has("portre_" + id) and kit.sheet("portre_" + id).resource_path.ends_with("kahraman_portre.webp"), id + ": portre ana pakette olmalı")
	t.check(not Models.at_start((load("res://game/scripts/map/theme.gd") as GDScript).of("mezarlik_yolu")).has("MDL_110"), "Kurye açılırken öteki kahraman yüklenmemeli")
	t.check(Models.at_start((load("res://game/scripts/map/theme.gd") as GDScript).of("mezarlik_yolu"), "CHR_003").has("MDL_111"), "Şövalye'nin modeli açılışta hazırlanmalı")
	# Paketteki ses yalnız o kahramanın olaylarında çalar; ortak olay onu isterse paket yokken susardı.
	var voices := {}
	for id: String in inside:
		voices[id] = String(db.get_data(id)["govde"]["ses"])
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))
	for id: String in inside:
		for path: String in inside[id]:
			if path.get_extension() != "ogg":
				continue
			var sound := path.get_file().left(7)
			for event: String in rules["olaylar"]:
				if (rules["olaylar"][event]["ses"] as Array).has(sound):
					# yetenek_*: yalnız yandaşı olan sınıfın (Tavuk) olayları.
					var mine: bool = event.begins_with(voices[id] + "_") or event in ["civciv_bosta", "sovalye_savurur", "sovalye_keser", "buz_tutar", "buz_kirilir",
						"yetenek_dogar", "yetenek_gagalar", "yetenek_yandas_olur", "yetenek_perde"] or db.get_data(event.left(7)).get("sinif", "") == id
					t.check(mine, "%s sesi ortak olayda: %s" % [sound, event])
			t.check(not JSON.stringify(rules["canavarlar"]).contains(sound) and not JSON.stringify(rules["bolgeler"]).contains(sound), sound + " bölgede ya da canavarda da çalıyor")
	db.free()

## Paketi inmemiş kahraman seçilirse beklenir; hazırsa hemen geçilir.
func test_kahraman_beklenir() -> void:
	var p := _bare()
	p._here = {1: true, 2: true, 3: true, 102: false, 103: true}
	t.check(p.has_hero("CHR_001") and not p.has_hero("CHR_002") and p.has_hero("CHR_003"), "eldeki kahramanlar")
	var gone := [0]
	p.open_hero("CHR_003", func() -> void: gone[0] += 1)
	t.check(gone[0] == 1, "hazır kahraman beklemez")
	p.fetch(102)
	t.check(p._queue == ([102] as Array[int]) and p.ratio(102) == 0.0, "eksik kahraman sıraya girer")
	p.free()
