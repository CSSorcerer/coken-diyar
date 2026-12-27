extends RefCounted
## Olay katmanları (T-F06): havuz sınırları, ortak bütçe, kesilen parçalar, yara sayısı, veri. Oyun içi hâli: tests/olay_oyun.gd.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Remains := preload("res://game/scripts/fx/remains.gd")
const Sounds := preload("res://game/scripts/fx/sounds.gd")
const Anim := preload("res://game/scripts/enemies/swarm_anim.gd")
const SkillFx := preload("res://game/scripts/fx/skill_fx.gd")

var t: SceneTree ## tests/run.gd

func _init(runner: SceneTree) -> void:
	t = runner

func _cfg() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/olay.json"))

func test_olay_havuzu_siniri_asmaz() -> void:
	var totals: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["yikim"]["sinir"]["ucan"]
	for level in 3:
		var pool := Sprites.new()
		pool.setup(_cfg()["sinir"], level, int(totals[level]))
		pool.begin(0.016)
		pool.rival = (load("res://game/scripts/wreck/debris.gd") as GDScript).new()
		pool.rival.flying.resize(int(totals[level]) - 30)
		for n in 2000:
			pool.fly(Sprites.SPARK, Sprites.FACE, Vector3.ZERO, Vector3.UP, 1.0, 0.2, 0.1)
			pool.mark(Sprites.SOLE, Vector3.ZERO, 0.4, 5.0, Color.WHITE)
		t.check(pool.live == 30, "yıkımla ortak bütçe aşıldı: %d" % pool.live)
		pool.rival.free()
		pool.rival = null
		for n in 2000:
			pool.fly(Sprites.SPARK, Sprites.FACE, Vector3.ZERO, Vector3.UP, 1.0, 0.2, 0.1)
		t.check(pool.live == pool.fly_cap and pool.live <= int(totals[level]), "uçan sınırı: %d" % pool.live)
		var shown := 0
		for n in 1000:
			shown += int(pool.now(Sprites.GLOW, Sprites.FACE, Vector3.ZERO, 1.0, 1.0, Color.WHITE))
		t.check(shown == pool.now_cap, "anlık sınırı: %d" % shown)
		pool.finish()
		pool.begin(1.5)
		t.check(pool.live == 0, "ömrü biten yer boşalmalı")
		t.check(pool.fly(Sprites.SPARK, Sprites.FACE, Vector3.ZERO, Vector3.UP, 1.0, 0.2, 0.1), "boşalan yer yeniden kullanılmalı")
		pool.free()

func test_kopan_parcalar_kendi_govdesinden() -> void:
	for model: String in Remains.CUTS:
		var cut := Remains.of(model)
		for part: String in cut:
			var mesh: Mesh = cut[part]["ag"]
			t.check(mesh.get_surface_count() > 0, "%s:%s boş kesildi" % [model, part])
			var box := mesh.get_aabb()
			t.check(box.size.length() > 0.08 and box.get_center().length() < 0.05, "%s:%s ortalı değil: %s" % [model, part, box])

func test_yara_tek_sayiya_sigar() -> void:
	t.check(Anim.wound({}) == 0.0, "yarasız gövde 0 olmalı")
	for deep: float in [0.15, 0.5, 1.0]:
		for turn: float in [-7.0, -0.1, 0.0, 3.0, 6.28, 9.0]:
			for hot: float in [0.0, 0.4, 1.0]:
				var code := int(Anim.wound({"yara": deep, "yara_yon": turn, "sicak": hot}))
				# Renk 16 bit saklanır: 2048'e kadar tam sayılar kayıpsızdır.
				t.check(code > 0 and code < 2048 and code / 256 == ceili(deep * 7.0) and code % 16 == roundi(hot * 15.0), "yara sayısı bozuk: %d" % code)

func test_diken_saplanir_ve_butce_ortak() -> void:
	var w: Dictionary = t._ruin(t._field(8))
	var d: Node3D = w["ruin"].debris
	d.extra.append(BoxMesh.new())
	w["ruin"].reset(3)
	var i: int = d.throw(0, Vector3(0, 0.5, 0), Vector3(1, 3, 0), 1.0, Color.RED, true)
	t.check(i >= 0 and d.kind[i] == d._own, "kopan parça kendi ağıyla uçmalı")
	t._run(w["ruin"], 1.5)
	t.check(d.state[i] == d.RESTING and d.pos[i].y < 0.05, "diken yere saplanmalı")
	t.check(d._colors[i] == Color.RED, "parça rengini korumalı")
	d.guests = Sprites.new()
	d.guests.live = d.fly_cap
	t.check(not d.launch(Vector3.ZERO, Vector3.UP) and d.throw(0, Vector3.ZERO, Vector3.UP, 1.0) == -1, "bütçe doluyken parça çıkmamalı")
	d.guests.free()
	t._end(w)

func test_olay_verisi_ve_sesleri_tam() -> void:
	var cfg := _cfg()
	for story: Array in cfg["koli_oykuleri"]:
		for thing: String in story:
			t.check(SkillFx.cell_of(thing) >= 0, "koli öyküsünde bilinmeyen eşya: " + thing)
	var db: Node = t._db()
	for id: String in db.registry:
		if (id.begins_with("ENM_") or id.begins_with("BOS_")) and db.registry[id]["status"] == "active":
			t.check(cfg["beden"].has(id), "canavarın gövde türü yazılmamış (data/olay.json): " + id)
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ses_olaylari.json"))["olaylar"]
	for event: String in Sounds.MAP:
		t.check(rules.has(Sounds.MAP[event]), "olayın sesi yok: " + event)
	db.free()
	# Kodda istenen her düz adın karşılığı tabloda durmalı.
	var ask := RegEx.create_from_string("s\\.say\\(\"([a-z_]+)\"\\)")
	for file in DirAccess.get_files_at("res://game/scripts/fx"):
		if file.ends_with(".gd"):
			for found in ask.search_all(FileAccess.get_file_as_string("res://game/scripts/fx/" + file)):
				t.check(Sounds.MAP.has(found.get_string(1)) or found.get_string(1) in Sounds.COVERED, "ses tablosunda yok: " + found.get_string(1))
