extends RefCounted
## Yetenek kâğıdı = gerçek etki (0.25.3): baştan sona testte uyuşmayan davranışlar. Bütün sayıların ölçümü: tools/yetenek_sayi.gd.

const Kit := preload("res://tests/bolum_yetenek.gd")
const Resource_ := preload("res://game/scripts/player/resource.gd")
const Text := preload("res://game/scripts/skills/skill_text.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")

var t: SceneTree
var _kit: RefCounted
var _db: Node

## Kıpırdamayan kuklalarla dolu boş alan ve tek yetenekli kahraman: {s, b, p, yer}.
func _world(id: String, rank: int, spots: Array) -> Dictionary:
	if _kit == null:
		_db = t._db()
		_kit = Kit.new()
		_kit.t = t
		_kit.db = _db
	var cls: String = _db.get_data(id).get("sinif", "CHR_001")
	var s: RefCounted = _kit._swarm()
	s.defs["KUKLA"] = {"id": "KUKLA", "can": 10, "hiz": 0.0, "hasar": 0.0, "tecrube": 1}
	var b: RefCounted = load("res://game/scripts/skills/skill_book.gd").new()
	for other: String in _db.all("SKL_"):
		if _db.get_data(other).get("sinif", "CHR_001") == cls:
			b.skills[other] = _db.get_data(other)
	var h: RefCounted = load("res://game/scripts/core/hero.gd").new()
	h.setup(_db.get_data(cls), JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json")), load("res://game/scripts/player/stats.gd").new(), load("res://game/scripts/player/health.gd").new())
	b.hero = h
	b.stats = h.stats
	b.gear_rules = h.rules["savas"]
	b.swarm = s
	b.room = s.ground
	var p: Node3D = load("res://game/scripts/player/player.gd").new()
	p.setup(_db.get_data(cls), 200.0)
	p.stats = b.stats
	b.player = p
	b.vitals = p.health
	h.health = p.health
	h.level = 40
	s.world = Kit.Site.new()
	var res := Resource_.new()
	res.setup(p, _db.get_data(cls), s)
	b.engine.set_meta("kaynak", res)
	b.raise(id, rank)
	b.slots[0] = id
	h.refresh()
	p.health.setup_mana(9999.0, 0.0)
	for at: Vector3 in spots:
		s.spawn("KUKLA", at, 0.0)
		s.hp[-1] = 100000.0
	return {"s": s, "b": b, "p": p, "yer": spots}

func _run(w: Dictionary, seconds: float, dt := 1.0 / 60.0) -> void:
	for k in roundi(seconds / dt):
		w["b"].tick(dt, w["p"].position)
		for i: int in w["s"].count():
			w["s"].pos[i] = w["yer"][i]

func _lost(w: Dictionary, i := 0) -> float:
	return 100000.0 - w["s"].hp[i]

func _line(w: Dictionary, id: String, rank: int, key: String) -> String:
	for line: String in Text.lines(w["b"], id, rank):
		if line.begins_with(TranslationServer.translate(key) + ": "):
			return line.get_slice(": ", 1)
	return ""

func test_kullanilmayan_hale_islemez() -> void:
	for id: String in ["SKL_204", "SKL_157"]:
		var w := _world(id, 1, [Vector3(2, 0, 0)])
		_run(w, 4.0)
		t.check(_lost(w) == 0.0 and w["s"].fx[0].is_empty(), id + " kullanılmadan işledi: %.0f %s" % [_lost(w), w["s"].fx[0]])
		t.check(w["b"].use(0, Vector3.ZERO, Vector3.RIGHT), id + " kullanılamadı")
		_run(w, 2.0)
		t.check(_lost(w) > 0.0 or not w["s"].fx[0].is_empty(), id + " kullanınca işlemeli")
		w["p"].free()
	var glow := _world("SKL_035", 1, [Vector3(1.5, 0, 0)])
	_run(glow, 3.0)
	t.check(_lost(glow) > 0.0, "edilgen hale hep işler")
	glow["p"].free()

func test_mum_kendi_menzilinde_vurur() -> void:
	for far: float in [4.0, 6.0, 7.3]:
		var w := _world("SKL_191", 1, [Vector3(far, 0, 0)])
		w["b"].aim = Vector3(0.01, 0, 0)
		w["b"].use(0, Vector3.ZERO, Vector3.RIGHT)
		_run(w, 4.0)
		t.check(_lost(w) > 0.0, "mum %.1f m'ye yetişmedi" % far)
		w["p"].free()

func test_yaricap_kagittaki_kadar() -> void:
	for id: String in ["SKL_001", "SKL_040", "SKL_050", "SKL_124", "SKL_193", "SKL_224", "SKL_243"]:
		var spots := []
		for k in 120:
			spots.append(Vector3(0.05 * k, 0, 0))
		var w := _world(id, 1, spots)
		w["b"].stats.gear = {"alan": 0.8}
		w["b"].aim = Vector3(0.01, 0, 0)
		w["b"].use(0, Vector3.ZERO, Vector3.RIGHT)
		_run(w, 0.1)
		var far := 0.0
		for i: int in spots.size():
			if _lost(w, i) > 0.0 or w["s"].fx[i].has("isaret"):
				far = spots[i].x
		var said := _line(w, id, 1, "UI_SK_YARICAP").to_float()
		t.check(said > 0.0 and absf(far - w["s"].girth(0) - said) < 0.2, "%s yarıçapı: kâğıt %.1f, gerçek %.2f" % [id, said, far - w["s"].girth(0)])
		w["p"].free()

func test_kosu_ve_isin_her_kare_hizinda_ayni() -> void:
	for fps: float in [20.0, 30.0, 60.0, 144.0]:
		var w := _world("SKL_052", 1, [Vector3(40, 0, 0)])
		w["b"].aim = Vector3(5, 0, 0)
		w["b"].use(0, Vector3.ZERO, Vector3.RIGHT)
		_run(w, 1.0, 1.0 / fps)
		t.check(absf(w["p"].position.x - 6.0) < 0.05, "koşu %d karede %.2f m" % [fps, w["p"].position.x])
		w["p"].free()
		var b := _world("SKL_030", 1, [Vector3(3, 0, 0)])
		b["b"].aim = Vector3(3, 0, 0)
		var each: float = b["b"].damage_of("SKL_030") * b["b"].engine.n("SKL_030", "sure")
		b["b"].use(0, Vector3.ZERO, Vector3.RIGHT)
		_run(b, 4.0, 1.0 / fps)
		t.check(absf(_lost(b) / each - 1.0) < 0.1, "ışın %d karede kâğıdın %.2f katı" % [fps, _lost(b) / each])
		b["p"].free()

func test_ikinci_mum_ilkini_zayiflatmaz() -> void:
	var w := _world("SKL_191", 1, [Vector3(2, 0, 0)])
	w["b"].engine.get_meta("kaynak").soil = 5
	w["b"].aim = Vector3(0.01, 0, 0)
	w["b"].use(0, Vector3.ZERO, Vector3.RIGHT)
	var first: Dictionary = w["b"].engine.live[0]
	var strong: float = w["b"].engine.damage("SKL_191", first)
	w["b"].cooldowns.clear()
	w["b"].engine.get_meta("kaynak").soil = 0
	w["b"].aim = Vector3(-3, 0, 0)
	w["b"].use(0, Vector3.ZERO, Vector3.RIGHT)
	var second: Dictionary = w["b"].engine.live[-1]
	t.check(strong > w["b"].damage_of("SKL_191") * 1.4 and is_equal_approx(w["b"].engine.damage("SKL_191", first), strong), "ilk mum zayıfladı: %.1f -> %.1f" % [strong, w["b"].engine.damage("SKL_191", first)])
	t.check(is_equal_approx(w["b"].engine.damage("SKL_191", second), w["b"].damage_of("SKL_191")), "topraksız mum düz vurmalı")
	w["p"].free()

## Damga uzayınca ikinci hasar da damganın bitişini bekler.
func test_ikinci_dusunce_damgayla_biter() -> void:
	var w := _world("SKL_243", 1, [Vector3(2, 0, 0)])
	w["b"].raise("SKL_225", 10)
	_run(w, 0.05)
	w["b"].aim = Vector3(2, 0, 0)
	w["b"].use(0, Vector3.ZERO, Vector3.RIGHT)
	var left: float = w["s"].fx[0]["isaret"]["left"]
	var wait: Array = w["b"].engine.get_meta("dusunce")
	t.check(left > 4.5 and wait.size() == 1 and is_equal_approx(wait[0]["left"], left), "ikinci hasar %s, damga %.1f sn" % [wait, left])
	w["p"].free()

func test_kagittaki_yazilar() -> void:
	var w := _world("SKL_227", 1, [Vector3(2, 0, 0)])
	w["b"].raise("SKL_225", 10)
	t.check(_line(w, "SKL_227", 1, "UI_SK_SERSEM") == "2.5 s", "sersemliğin tavanı: " + _line(w, "SKL_227", 1, "UI_SK_SERSEM"))
	t.check(_line(w, "SKL_227", 1, "UI_SK_ZAAF") == "+50%", "bu darbe de büyür yazmalı")
	for line: String in Text.lines(w["b"], "SKL_222", 1):
		t.check(not line.contains("+-"), "iki işaret: " + line)
	w["p"].free()
	var p := _world("SKL_041", 1, [Vector3(2, 0, 0)])
	t.check(_line(p, "SKL_041", 1, "UI_SK_SURE") == "" and _line(p, "SKL_041", 1, "UI_SK_KURULU") == "" and _line(p, "SKL_041", 1, "UI_SK_FITIL") == "1.1 s", "paketin fitili yazmalı")
	t.check(Array(Text.synergies(p["b"], "SKL_041"))[0].contains("3.5%"), "bağ yuvarlanmamalı: %s" % Text.synergies(p["b"], "SKL_041"))
	t.check(_line(p, "SKL_041", 1, "UI_SK_YANIK").contains("3"), "yığın yazmalı")
	var was := Difficulty.coin
	Difficulty.coin = 7.0
	t.check(_line(p, "SKL_040", 1, "UI_SK_ODEME") == "42" and _line(p, "SKL_040", 2, "UI_SK_GERI_MANA") == "3.5", "altın bölgeye göre yazmalı: " + _line(p, "SKL_040", 1, "UI_SK_ODEME"))
	Difficulty.coin = was
	p["p"].free()

func test_edilgen_ogrenilince_haber_verir() -> void:
	var w := _world("SKL_153", 1, [])
	var heard := []
	w["b"].grew.connect(func() -> void: heard.append(1))
	w["b"].hero.skill_points = 50
	w["b"].hero.level = 50
	w["b"].raise(String(w["b"].skills["SKL_155"].get("on_kosul", "SKL_153")) if w["b"].skills["SKL_155"].get("on_kosul", "") is String and w["b"].skills["SKL_155"].has("on_kosul") else "SKL_153", 1)
	t.check(w["b"].learn("SKL_155") and heard.size() == 1, "blok öğrenilince savaş yeniden hesaplamalı: " + w["b"].blocked("SKL_155"))
	w["p"].free()
	_db.free()
