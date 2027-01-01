extends SceneTree
## Yetenek kâğıdındaki her sayı, kuklaya karşı ölçülen gerçek etkiyle yan yana yazılır. Oyun kodunu değiştirmez.
## `XDG_DATA_HOME=$(mktemp -d) godot --headless --script tools/yetenek_sayi.gd -- <kip> [CHR] [fps]`  kip: tablo | esya | kare | ozel
const Kit := preload("res://tests/bolum_yetenek.gd")
const Resource_ := preload("res://game/scripts/player/resource.gd")
const Text := preload("res://game/scripts/skills/skill_text.gd")
const Harm := preload("res://game/scripts/enemies/harm.gd")
const Eng := preload("res://game/scripts/skills/engine.gd")
const LIMITED := ["yagmur", "mayin", "kapan", "taret", "isaret", "isinlan", "cark", "alan"]
var fails := 0
var kit: RefCounted
var dt := 1.0 / 60.0
var gear := {}

func check(_a: bool, _b: String) -> void: pass
func _db() -> Node:
	var db: Node = load("res://game/scripts/core/db.gd").new()
	db.reload()
	return db

var _dbs: Node
func _book(cls: String) -> RefCounted:
	var b: RefCounted = load("res://game/scripts/skills/skill_book.gd").new()
	for id: String in _dbs.registry:
		if id.begins_with("SKL_") and _dbs.has_id(id) and _dbs.registry[id]["status"] == "active" and _dbs.get_data(id).get("sinif", "CHR_001") == cls:
			b.skills[id] = _dbs.get_data(id)
	var h: RefCounted = load("res://game/scripts/core/hero.gd").new()
	h.setup(_dbs.get_data(cls), JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json")), load("res://game/scripts/player/stats.gd").new(), load("res://game/scripts/player/health.gd").new())
	b.hero = h
	b.stats = h.stats
	b.gear_rules = h.rules["savas"]
	return b

## Dönen: w = {s, b, p, log}. log: [zaman, sıra, miktar, sureli mi]
func world(cls: String, id: String, rank: int) -> Dictionary:
	seed(5)
	var s: RefCounted = kit._swarm()
	s.limit = 900
	s.defs["KUKLA"] = {"id": "KUKLA", "can": 10, "hiz": 0.0, "hasar": 0.0, "tecrube": 1}
	var b := _book(cls)
	b.swarm = s
	b.room = s.ground
	var p: Node3D = load("res://game/scripts/player/player.gd").new()
	p.setup(_dbs.get_data(cls), 200.0)
	p.stats = b.stats
	b.player = p
	b.vitals = p.health
	b.hero.health = p.health
	b.hero.level = 40
	s.world = Kit.Site.new()
	var res := Resource_.new()
	res.setup(p, _dbs.get_data(cls), s)
	b.engine.set_meta("kaynak", res)
	b.stats.gear = gear.duplicate()
	if id != "":
		b.raise(id, rank)
		b.slots[0] = id
	b.hero.refresh()
	p.health.setup_mana(999.0, 0.0)
	b.auras.clear() if OS.has_environment("HALESIZ") else null
	b.tick(dt, p.position)
	var w := {"s": s, "b": b, "p": p, "log": [], "t": 0.0, "dot": false, "pin": [], "olay": []}
	s.struck.connect(func(at: Vector3, n: float) -> void:
		var i: int = s.pos.find(at)
		w["log"].append([w["t"], i, n, w["dot"]]))
	b.acted.connect(func(what: String, at: Vector3, d: Dictionary) -> void: w["olay"].append([w["t"], what, at, d]))
	return w

func dummy(w: Dictionary, at: Vector3, hp := 100000.0) -> void:
	w["s"].spawn("KUKLA", at, 0.0)
	w["s"].hp[-1] = hp
	w["pin"].append(at)

func run(w: Dictionary, secs: float, each := Callable()) -> void:
	var s: RefCounted = w["s"]
	for k in roundi(secs / dt):
		w["t"] += dt
		w["dot"] = true
		for i in range(s.count() - 1, -1, -1):
			if not s.fx[i].is_empty(): Harm.tick(s, i, dt)
		w["dot"] = false
		w["b"].tick(dt, w["p"].position)
		if w["pin"].size() == s.count():
			for i: int in s.count(): s.pos[i] = w["pin"][i]
		if each.is_valid(): each.call()

func end(w: Dictionary) -> void:
	w["b"].engine.clear()
	w["p"].free()

func spot(d: Dictionary, rank := 1) -> Vector3:
	match d["davranis"]:
		"tunel": return Vector3(6, 0, 0)
		"isinlan", "geri": return Vector3(1.0, 0, 0)
	return Vector3(2, 0, 0)

func cast(w: Dictionary) -> bool: return w["b"].use(0, w["p"].position, Vector3.RIGHT)

func dir(w: Dictionary, i := 0, dot := false) -> Array: return w["log"].filter(func(r: Array) -> bool: return r[1] == i and r[3] == dot)
func sum(a: Array) -> float: return a.reduce(func(x: float, r: Array) -> float: return x + r[2], 0.0)

func measure(cls: String, id: String, rank: int) -> Dictionary:
	var d: Dictionary = _dbs.get_data(id)
	var out := {}
	var kind: String = d["davranis"]
	# 1: mana, bekleme, ilk darbe, darbe sayısı, toplam, süre, etki süreleri
	var w := world(cls, id, rank)
	var b: RefCounted = w["b"]
	dummy(w, spot(d))
	b.aim = spot(d) if kind != "geri" else Vector3.INF
	if kind == "iz": b.aim = Vector3.INF
	var before: float = b.vitals.mana
	w["ok"] = cast(w)
	out["mana"] = before - b.vitals.mana
	out["haste"] = w["p"].haste
	out["brief"] = b.stats.brief.duplicate()
	w["bekle"] = -1.0
	w["fxson"] = {}
	w["fxilk"] = {}
	w["guc"] = {}
	w["yas"] = 0.0
	w["cok"] = 0
	var first: bool = true
	run(w, 42.0, func() -> void:
		if w["bekle"] < 0.0 and float(b.cooldowns.get(id, 0.0)) <= 0.0: w["bekle"] = w["t"]
		var n := 0
		for e: Dictionary in b.engine.live:
			if e["id"] == id:
				n += 1
				w["yas"] = w["t"]
		w["cok"] = maxi(w["cok"], n)
		for k: String in w["s"].fx[0]:
			if k[0] != "_":
				if not w["fxilk"].has(k): w["fxilk"][k] = w["t"]
				w["fxson"][k] = w["t"]
				var f: Dictionary = w["s"].fx[0][k]
				w["guc"][k] = [f["guc"], maxi(int(f["yigin"]), int(w["guc"].get(k, [0, 0])[1]))]
		)
	out["bekle"] = w["bekle"]
	out["sure"] = w["yas"]
	out["parca"] = w["cok"]
	out["hitler"] = dir(w)
	out["dot"] = dir(w, 0, true)
	out["fx"] = {}
	for k: String in w["fxson"]: out["fx"][k] = [w["fxson"][k] - w["fxilk"][k] + dt, w["guc"][k]]
	end(w)
	return out

func far(cls: String, id: String, rank: int) -> Dictionary:
	# 2: uzaklıklar. merkezden +x yönünde 0.05 aralıklı kuklalar.
	var d: Dictionary = _dbs.get_data(id)
	var kind: String = d["davranis"]
	var out := {}
	var w := world(cls, id, rank)
	w["b"].aim = Vector3(60, 0, 0)
	if kind in LIMITED and d.has("menzil") or kind in LIMITED and kind != "alan":
		cast(w)
		for e: Array in w["olay"]:
			if e[1] == "kullan": out["menzil"] = (e[3]["yer"] as Vector3).length()
	elif kind in ["atil", "tunel"]:
		cast(w)
		w["b"].tick(0.0, w["p"].position)
		for k in 200:
			w["b"].tick(dt, w["p"].position)
		out["mesafe"] = w["p"].position.length()
	end(w)
	if kind in ["mermi", "zincir", "kanal", "nefes", "kur", "taret", "cagir", "yoldas", "sicra"]:
		var at := 1.0
		var best := 0.0
		while at < 22.0: # tek kukla, her uzaklık ayrı
			w = world(cls, id, rank)
			dummy(w, Vector3(at, 0, 0))
			w["b"].aim = Vector3(60, 0, 0) if kind != "taret" else Vector3(0.01, 0, 0)
			cast(w)
			run(w, 3.5 if kind in ["taret", "cagir", "yoldas", "kur"] else 2.5)
			if not w["log"].is_empty(): best = at
			end(w)
			at += 0.25
		out["uzak"] = best
	if d.has("yaricap") or d.has("patla_yaricap"):
		w = world(cls, id, rank)
		var c := Vector3.ZERO
		if kind in ["koli", "yagmur", "mayin", "kapan", "isaret", "cark", "mermi"] or kind == "alan" and d.has("menzil"): c = Vector3(3, 0, 0) if d.get("menzil", 6) > 3 else Vector3(1, 0, 0)
		if kind == "tunel": c = Vector3(float(d["mesafe"]), 0, 0)
		w["b"].aim = c if c != Vector3.ZERO else Vector3(5, 0, 0)
		if kind in ["geri"]: w["b"].aim = Vector3.INF
		w["p"].position = Vector3.ZERO
		for k in 200: dummy(w, c + Vector3(0.05 * k, 0, 0))
		if kind == "mermi": # merkez = patlama yeri
			w["s"].clear(); w["pin"].clear()
			for k in 200: dummy(w, c + Vector3(0, 0, 0.05 * k))
		if kind in ["sicra", "iz"]: 
			end(w)
			return out
		if kind == "yoldas":
			end(w)
			return out
		cast(w)
		run(w, 8.0)
		var r := 0.0
		if kind == "yagmur":
			for e: Array in w["olay"]:
				if e[1] == "patla":
					for h: Array in w["log"]:
						if h[0] == e[0]: r = maxf(r, 0.0)
		elif kind == "isaret":
			for i: int in w["s"].count(): pass
		for h: Array in w["log"]:
			if not h[3]: r = maxf(r, 0.05 * h[1])
		if kind == "isaret" or float(d.get("hasar", 0)) <= 0.0: r = -1.0
		out["yaricap"] = r
		if kind == "mermi":
			for e: Array in w["olay"]:
				if e[1] == "patla": out["patla_yer"] = e[2]
		end(w)
	return out

## İşaretin ve hasarsız halkanın yarıçapı.
func mark_radius(cls: String, id: String, rank: int) -> float:
	var d: Dictionary = _dbs.get_data(id)
	var w := world(cls, id, rank)
	var c := Vector3(3, 0, 0) if d["davranis"] == "isaret" else Vector3.ZERO
	w["b"].aim = Vector3(3, 0, 0)
	for k in 200: dummy(w, c + Vector3(0.05 * k, 0, 0))
	cast(w)
	run(w, 0.3)
	var r := -1.0
	for i: int in w["s"].count():
		if not w["s"].fx[i].is_empty(): r = 0.05 * i
	end(w)
	return r

func f(x: float) -> String: return String.num(x, 2)

func _init() -> void:
	TranslationServer.set_locale("en")
	kit = Kit.new()
	kit.t = self
	_dbs = _db()
	kit.db = _dbs
	var args := OS.get_cmdline_user_args()
	var mode: String = args[0]
	var only: String = args[1] if args.size() > 1 else ""
	if args.size() > 2: dt = 1.0 / float(args[2])
	if mode == "ozel":
		for m in get_method_list():
			if str(m.name).begins_with("o_") and (only == "" or only in str(m.name)):
				print("-- " + str(m.name))
				call(m.name)
		_dbs.free()
		quit()
		return
	if mode == "esya":
		gear = {"alan": 0.3, "hasar": 0.2, "etki_sure": 0.3, "yetenek_bekleme": -0.2, "yetenek_hasar": 0.1, "yetenek_gucu": 0.15, "cagri_adet": 1, "cagri_hasar": 0.25, "tuzak_hasar": 0.25, "koli_adet": 1, "koli_hasar": 0.1, "nara": 0.2, "ates_yuzde": 0.1, "buz_yuzde": 0.1, "isik_hasar": 10}
	for cls: String in ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]:
		if only.begins_with("CHR") and cls != only: continue
		for id: String in _book(cls).skills:
			if only.begins_with("SKL") and id != only: continue
			var d: Dictionary = _dbs.get_data(id)
			if d["tur"] != "aktif" : continue
			var most := int(d["en_cok"])
			for rank: int in ([1, int(ceil(most / 2.0)), most] if mode != "kare" else [1]):
				var m := measure(cls, id, rank)
				if mode == "kare":
					print("KARE\t%s\t%s\t%d\t%d\t%s\t%s\t%s\t%s" % [id, d["davranis"], roundi(1.0 / dt), m["hitler"].size(), f(sum(m["hitler"])), f(sum(m["dot"])), f(m["sure"]), f(m["bekle"])])
					var g := far(cls, id, rank) if d["davranis"] in ["atil", "tunel"] else {}
					if not g.is_empty(): print("YOL\t%s\t%d\t%s" % [id, roundi(1.0 / dt), str(g)])
					continue
				var g := far(cls, id, rank)
				var w := world(cls, id, rank)
				var lines := Text.lines(w["b"], id, rank)
				end(w)
				print("## %s %s (%s) sv%d" % [id, TranslationServer.translate(id + "_NAME"), d["davranis"], rank])
				print("  YAZI  | " + " | ".join(lines))
				var hits: Array = m["hitler"]
				var span: float = hits[-1][0] - hits[0][0] if hits.size() > 1 else 0.0
				print("  GERCEK| mana %s | bekleme %s | ilk darbe %s, 2. %s, en son %s | %d darbe, toplam %s, aralık %s | süre %s, parça %d | dot toplam %s (%d) | uzak %s | haste %s brief %s" % [f(m["mana"]), f(m["bekle"]), f(hits[0][2]) if hits else "-", f(hits[1][2]) if hits.size() > 1 else "-", f(hits[-1][2]) if hits else "-", hits.size(), f(sum(hits)), f(span / maxf(hits.size() - 1, 1)), f(m["sure"]), m["parca"], f(sum(m["dot"])), m["dot"].size(), str(g), f(m["haste"]), str(m["brief"])])
				print("  ETKI  | %s | isaret yarıçapı %s" % [str(m["fx"]), f(mark_radius(cls, id, rank)) if d["davranis"] in ["isaret", "aura", "nova"] and float(d.get("hasar", 0)) <= 0.0 else "-"])
	_dbs.free()
	quit()

# --- Özel ölçümler (kip: ozel) ---

func say(id: String, text: String, real: String) -> void: print("%s | yazı %s | gerçek %s" % [id, text, real])
func cls_of(id: String) -> String: return _dbs.get_data(id).get("sinif", "CHR_001")
func one(id: String, rank := 1, at := Vector3(2, 0, 0)) -> Dictionary:
	var w := world(cls_of(id), id, rank)
	if at != Vector3.INF:
		dummy(w, at)
		w["b"].aim = at
	return w
func line(w: Dictionary, id: String, rank := 1) -> String: return " | ".join(Text.lines(w["b"], id, rank))

## Öğrenilmiş ama HİÇ KULLANILMAMIŞ halka yetenekleri.
func o_hale_bedava() -> void:
	for id: String in ["SKL_204", "SKL_157", "SKL_035"]:
		for rank: int in [1, int(_dbs.get_data(id)["en_cok"])]:
			var w := one(id, rank)
			run(w, 10.0)
			say(id + " sv%d" % rank, line(w, id, rank), "kullanılmadan 10 sn: hasar %s, mana %s, etkiler %s" % [f(sum(dir(w))), f(w["b"].vitals.mana), str(w["s"].fx[0].keys())])
			end(w)
	var c := one("SKL_204", 1)
	cast(c)
	run(c, 12.0)
	say("SKL_204", "12/sn x 12 sn = 144 (x1.1 işaret)", "kullanınca 12 sn: %s" % f(sum(dir(c))))
	end(c)
	var h := one("SKL_157", 1)
	var frozen := 0
	for k in 1200:
		run(h, dt)
		if h["s"].fx[0].has("donma"): frozen += 1
	say("SKL_157", "-", "kullanılmadan 20 sn'nin %s sn'si donuk" % f(frozen * dt))
	end(h)

func o_fren_izi() -> void:
	for rank: int in [1, 5, 10]:
		for walk: bool in [false, true]:
			var w := one("SKL_002", rank, Vector3(3, 0, 0) if walk else Vector3(0.5, 0, 0))
			w["b"].aim = Vector3.INF
			cast(w)
			var n: Array = [0.0]
			run(w, 7.0, func() -> void:
				if walk: w["p"].position.x += 6.0 * dt
				if w["b"].trail.size() > 0: n[0] = w["t"])
			var h := dir(w)
			say("SKL_002 sv%d %s" % [rank, "yürürken" if walk else "dururken"], line(w, "SKL_002", rank), "%d vuruş, her biri %s, ilk %s son %s, iz %s sn'ye dek var" % [h.size(), f(h[0][2]) if h else "-", f(h[0][0]) if h else "-", f(h[-1][0]) if h else "-", f(n[0])])
			end(w)

func o_odeme() -> void:
	var D := preload("res://game/scripts/core/difficulty.gd")
	for tier: String in D.order():
		for m: String in ["MAP_001", "MAP_004", "MAP_008"]:
			if not _dbs.has_id(m): continue
			D.now = tier
			D.coin = float(_dbs.get_data(m)["guc"]) * D.loot_factor("altin")
			var w := one("SKL_040", 1)
			cast(w)
			w["b"].vitals.mana = 100.0
			w["s"].hit(0, 1e6)
			var got := 0
			for e: Array in w["olay"]:
				if e[1] == "tahsil": got = e[3]["altin"]
			say("SKL_040 %s %s" % [tier, m], Text.lines(w["b"], "SKL_040", 1)[4], "altın %d, mana +%s (kâğıtta mana yok)" % [got, f(w["b"].vitals.mana - 100.0)])
			end(w)
	D.now = "normal"
	D.coin = 1.0

func o_iade() -> void:
	for rank: int in [1, 5, 10]:
		var w := one("SKL_043", rank, Vector3(3, 0, 0))
		cast(w)
		var back := 0
		for k in 12:
			if w["p"].guard.is_valid() and w["p"].guard.call(20.0, {}): back += 1
			run(w, 0.3)
		var h := dir(w)
		say("SKL_043 sv%d" % rank, line(w, "SKL_043", rank), "%d darbe döndü, her biri %s (20'lik darbeye)" % [back, f(h[0][2]) if h else "-"])
		end(w)

## azalt: 100'lük darbeden geçen; süresi de.
func o_azalt() -> void:
	for id: String in ["SKL_052", "SKL_151", "SKL_153", "SKL_157", "SKL_166", "SKL_180", "SKL_201", "SKL_220", "SKL_221"]:
		for rank: int in [1, int(_dbs.get_data(id)["en_cok"])]:
			var w := one(id, rank, Vector3.INF)
			w["b"].aim = Vector3(0.1, 0, 0) if id in ["SKL_166", "SKL_221"] else Vector3.INF
			var v: RefCounted = w["b"].vitals
			v.armor = 0.0
			v.max_hp = 1000.0
			cast(w)
			run(w, 0.5)
			var last := 0.0
			var share := -1.0
			for k in 200:
				v.hp = 1000.0
				v.invulnerable = 0.0
				v.damage(100.0, 0.0)
				var took: float = 1000.0 - v.hp
				if share < 0.0: share = 1.0 - took / 100.0
				if took < 99.9: last = w["t"]
				run(w, 0.05)
			say("%s sv%d" % [id, rank], line(w, id, rank), "azalan pay %s, %s sn'ye dek" % [f(share), f(last)])
			end(w)

func o_perde() -> void:
	for rank: int in [1, 5, 10]:
		var w := one("SKL_114", rank, Vector3.INF)
		var v: RefCounted = w["b"].vitals
		v.armor = 0.0
		v.max_hp = 1000.0
		v.hp = 1000.0
		cast(w)
		v.damage(900.0, 0.0)
		say("SKL_114 sv%d" % rank, line(w, "SKL_114", rank), "1000 canda karşılanan %s" % f(900.0 - (1000.0 - v.hp)))
		end(w)
	var r := one("SKL_116", 1, Vector3.INF)
	cast(r)
	run(r, 1.0)
	var v2: RefCounted = r["b"].vitals
	v2.armor = 0.0
	v2.max_hp = 1000.0
	v2.hp = 1000.0
	v2.damage(100.0, 0.0)
	say("SKL_116", "Harm taken for you 35%", "100'den geçen %s" % f(1000.0 - v2.hp))
	end(r)

func o_iyilesme() -> void:
	for id: String in ["SKL_036", "SKL_117", "SKL_160", "SKL_166", "SKL_167", "SKL_200", "SKL_247"]:
		for rank: int in [1, int(_dbs.get_data(id)["en_cok"])]:
			var w := one(id, rank, Vector3.INF)
			w["b"].aim = Vector3(0.1, 0, 0)
			var v: RefCounted = w["b"].vitals
			v.max_hp = 1000.0
			v.hp = 1.0
			cast(w)
			v.mana = 100.0
			run(w, 20.0)
			say("%s sv%d" % [id, rank], line(w, id, rank), "1000 azami canda +%s can, +%s kaynak" % [f(v.hp - 1.0), f(v.mana - 100.0)])
			end(w)

func o_gom() -> void:
	for rank: int in [1, 3, 5]:
		var best := 0.0
		for pct in range(10, 60, 1):
			var w := world("CHR_004", "SKL_187", rank)
			dummy(w, Vector3(2, 0, 0), 1e6)
			w["s"].defs["KUKLA"]["can"] = 1e6
			w["s"].hp[0] = 1e6 * pct / 100.0
			w["b"].aim = Vector3(2, 0, 0)
			cast(w)
			run(w, 3.0)
			if w["s"].count() == 0: best = pct
			w["s"].defs["KUKLA"]["can"] = 10
			end(w)
		var t := world("CHR_004", "SKL_187", rank)
		say("SKL_187 sv%d" % rank, line(t, "SKL_187", rank), "gömülen en yüksek can %%%s" % f(best))
		end(t)

func o_toprak() -> void:
	for id: String in ["SKL_190", "SKL_191", "SKL_194", "SKL_196", "SKL_197"]:
		for soil: int in [0, 1, 5]:
			var w := one(id)
			w["b"].engine.get_meta("kaynak").soil = soil
			cast(w)
			run(w, 3.0)
			var h := dir(w)
			say(id + " toprak %d" % soil, "+12% her biri", "ilk darbe %s, kalan toprak %d" % [f(h[0][2]) if h else "-", w["b"].engine.get_meta("kaynak").soil])
			end(w)
	# İki mum: birincisi 5 toprakla, ikincisi topraksız.
	var w2 := one("SKL_191")
	w2["b"].engine.get_meta("kaynak").soil = 5
	cast(w2)
	run(w2, 2.0)
	var first: float = dir(w2)[0][2]
	w2["b"].cooldowns.clear()
	w2["b"].aim = Vector3(-60, 0, 0)
	cast(w2)
	run(w2, 3.0)
	say("SKL_191 iki mum", "1. mum 5 toprakla kuruldu", "önce %s, topraksız 2. mumdan sonra %s" % [f(first), f(dir(w2)[-1][2])])
	end(w2)

func o_rahat_uyu() -> void:
	var w := one("SKL_193", 1)
	w["b"].vitals.max_hp = 1000.0
	w["b"].vitals.hp = 100.0
	cast(w)
	run(w, 0.2)
	var s0: int = w["b"].engine.get_meta("kaynak").soil
	w["s"].hit(0, 1e6)
	say("SKL_193", line(w, "SKL_193"), "+%s can (1000'de), toprak %d -> %d (yakında ölenin kendi 1 toprağı dahil)" % [f(w["b"].vitals.hp - 100.0), s0, w["b"].engine.get_meta("kaynak").soil])
	end(w)

func o_dirilt() -> void:
	for rank: int in [1, 5]:
		var w := one("SKL_207", rank, Vector3.INF)
		var v: RefCounted = w["b"].vitals
		v.max_hp = 1000.0
		v.hp = 10.0
		cast(w)
		run(w, 1.0)
		v.damage(5000.0, 0.5)
		say("SKL_207 sv%d" % rank, line(w, "SKL_207", rank), "can %s" % f(v.hp))
		end(w)

func o_buz() -> void:
	# Üçüncü nefes, sekme, kırma
	for rank: int in [1, 10]:
		var w := one("SKL_141", rank)
		cast(w)
		var at: Array = [0.0, 0]
		run(w, 1.5, func() -> void:
			if w["s"].fx[0].has("donma") and at[0] == 0.0:
				at[0] = w["s"].fx[0]["donma"]["left"]
				at[1] = dir(w).size())
		say("SKL_141 sv%d" % rank, line(w, "SKL_141", rank), "%d. nefeste dondu, süre %s (kâğıtta donma süresi yok)" % [at[1], f(at[0])])
		end(w)
		var k := one("SKL_146", rank)
		Harm.afflict(k["s"], 0, "donma", 1.0, 2.0)
		dummy(k, Vector3(2, 0, 1.0))
		cast(k)
		say("SKL_146 sv%d" % rank, line(k, "SKL_146", rank), "donmuşa %s (taban %s: %s kat), yanındakine %s (kendi payı %s + kıymık)" % [f(sum(dir(k, 0))), f(k["b"].damage_of("SKL_146")), f(sum(dir(k, 0)) / k["b"].damage_of("SKL_146")), f(sum(dir(k, 1))), f(k["b"].damage_of("SKL_146"))])
		end(k)
	for id: String in ["SKL_143", "SKL_161"]:
		var w := world("CHR_003", id, 1)
		if id == "SKL_143": w["b"].skills[id] = w["b"].skills[id].merged({"adet": 1}, true)
		for q in 6: dummy(w, Vector3(2 + q * 1.5, 0, 0.0 if q % 2 == 0 else 1.2))
		w["b"].aim = Vector3(2, 0, 0)
		cast(w)
		run(w, 4.0)
		say(id, line(w, id), "tek mermi %d kişiye değdi: %s" % [w["log"].size(), str(w["log"].map(func(r: Array) -> String: return f(r[2])))])
		end(w)

func o_ayna() -> void:
	var w := one("SKL_156", 1, Vector3(3, 0, 0))
	cast(w)
	w["s"].shots.append({"pos": Vector3(1.5, 0.9, 0), "dir": Vector3(-1, 0, 0), "speed": 8.0, "left": 2.0, "damage": 20.0})
	run(w, 1.0)
	say("SKL_156", line(w, "SKL_156"), "20'lik mermi %s olarak döndü; yansitma %s" % [f(sum(dir(w))), f(w["b"].stats.total("yansitma"))])
	end(w)

func o_yavas_an() -> void:
	var w := one("SKL_221", 1, Vector3.INF)
	w["b"].aim = Vector3(0.1, 0, 0)
	cast(w)
	run(w, 0.1)
	var shot := {"pos": Vector3(1.5, 0.9, 0), "dir": Vector3(-1, 0, 0), "speed": 4.0, "left": 5.0, "damage": 1.0}
	w["s"].shots.append(shot)
	for k in 30:
		shot["pos"] += shot["dir"] * 4.0 * dt
		run(w, dt)
	say("SKL_221", "Speed of shots inside: 40%", "%s" % f((1.5 - shot["pos"].x) / 2.0))
	end(w)

func o_yanki() -> void:
	for rank: int in [1, 5, 10]:
		var w := one("SKL_240", rank)
		cast(w)
		run(w, 0.1)
		w["s"].hit(0, 100.0)
		run(w, 1.0)
		say("SKL_240 sv%d" % rank, line(w, "SKL_240", rank), "100'lük darbenin yankısı %s" % f(sum(dir(w)) - 100.0))
		end(w)

func o_geri_al() -> void:
	for rank: int in [1, 10]:
		var w := one("SKL_241", rank, Vector3.INF)
		w["b"].aim = Vector3.INF
		var v: RefCounted = w["b"].vitals
		v.max_hp = 1000.0
		v.hp = 1000.0
		run(w, 5.0, func() -> void: w["p"].position.x += 1.0 * dt)
		v.hp = 400.0
		var was: float = w["p"].position.x
		cast(w)
		say("SKL_241 sv%d" % rank, line(w, "SKL_241", rank), "600 kayıptan +%s, geri %s m (1 m/sn yürürken)" % [f(v.hp - 400.0), f(was - w["p"].position.x)])
		end(w)

func o_bir_daha() -> void:
	for rank: int in [1, 10]:
		for extra: int in [0, 10]:
			var w := one("SKL_243", rank)
			if extra: w["b"].raise("SKL_225", extra)
			cast(w)
			run(w, 0.2)
			w["s"].hit(0, 100.0)
			var mark: float = w["s"].fx[0]["isaret"]["left"] + w["t"]
			run(w, 9.0)
			var h := dir(w)
			say("SKL_243 sv%d, SKL_225 sv%d" % [rank, extra], line(w, "SKL_243", rank), "çekilen %s, yeniden %s, saniye %s; işaret %s sn'de biter" % [f(h[0][2]), f(h[1][2]) if h.size() > 1 else "-", f(h[1][0]) if h.size() > 1 else "-", f(mark)])
			end(w)

func o_dakika_once() -> void:
	var w := one("SKL_247", 1, Vector3.INF)
	w["b"].cooldowns["SKL_220"] = 50.0
	w["b"].vitals.mana = 60.0
	w["b"].vitals.debt = 30.0
	cast(w)
	say("SKL_247", line(w, "SKL_247"), "SKL_220 beklemesi %s, kaynak %s" % [f(w["b"].cooldowns["SKL_220"]), f(w["b"].vitals.mana)])
	end(w)

## Etki süresi edilgeni (kendi ağacında) ile üst sınır.
func o_etki_tavani() -> void:
	for row: Array in [["SKL_227", "SKL_225", "sersem"], ["SKL_223", "SKL_225", "sersem"], ["SKL_190", "SKL_195", "bagli"], ["SKL_187", "SKL_195", "bagli"], ["SKL_147", "SKL_145", "donma"], ["SKL_151", "SKL_145", "donma"], ["SKL_164", "SKL_145", "zehir"], ["SKL_193", "SKL_195", "isaret"]]:
		for p: int in [0, 5, 10]:
			var w := one(row[0], 1)
			if p: w["b"].raise(row[1], p)
			cast(w)
			var top: Array = [0.0]
			run(w, 4.0, func() -> void:
				if w["s"].fx[0].has(row[2]): top[0] = maxf(top[0], w["s"].fx[0][row[2]]["left"]))
			var l := Text.lines(w["b"], row[0], 1)
			say("%s + %s sv%d" % [row[0], row[1], p], l[-1], "en uzun %s" % f(top[0] + (dt if top[0] else 0.0)))
			end(w)

## Uzun Menzil edilgeni (SKL_021) ve her `alan` eşyası: kâğıttaki yarıçap ile gerçek.
func o_uzun_menzil() -> void:
	for id: String in ["SKL_001", "SKL_040", "SKL_050", "SKL_056", "SKL_019", "SKL_041", "SKL_051"]:
		var w := world("CHR_001", id, 1)
		w["b"].raise("SKL_021", 10)
		var c := {"SKL_019": Vector3.ZERO, "SKL_050": Vector3.ZERO}.get(id, Vector3(3, 0, 0)) as Vector3
		w["b"].aim = Vector3(3, 0, 0)
		if id == "SKL_056": # tek hedef + yanındakiler
			dummy(w, c)
			for k in 60: dummy(w, c + Vector3(0, 0, 0.1 * k + 0.1))
			w["b"].skills[id] = w["b"].skills[id].merged({"adet": 1, "adet_seviye": 0}, true)
		else:
			for k in 200: dummy(w, c + Vector3(0.05 * k, 0, 0))
		cast(w)
		run(w, 2.0)
		var r := 0.0
		for i: int in w["s"].count():
			if w["s"].hp[i] < 99999.0 or w["s"].fx[i].has("isaret"): r = maxf(r, w["pin"][i].distance_to(c))
		var words := ""
		for l in Text.lines(w["b"], id, 1):
			if l.begins_with("Radius") or l.begins_with("Range"): words += l + " "
		say(id + " + SKL_021 sv10", words, "yarıçap %s" % f(r))
		end(w)
	var far_ := 0.0
	for q in 80:
		var w := world("CHR_001", "SKL_001", 1)
		w["b"].raise("SKL_021", 10)
		dummy(w, Vector3(q * 0.25, 0, 0))
		w["b"].aim = Vector3(q * 0.25, 0, 0)
		cast(w)
		if not w["log"].is_empty(): far_ = q * 0.25
		end(w)
	say("SKL_001 + SKL_021 sv10", "Range: 10 m", "%s m'ye atar" % f(far_))

func o_mum_menzili() -> void:
	for id: String in ["SKL_191", "SKL_033", "SKL_230"]:
		for q: float in [3.0, 4.5, 5.0, 5.25, 6.0, 7.0, 7.4]:
			var w := one(id, 1, Vector3(q, 0, 0))
			w["b"].aim = Vector3(0.01, 0, 0)
			cast(w)
			run(w, 6.0)
			var shots_: int = w["olay"].filter(func(e: Array) -> bool: return e[1] == "taret").size()
			print("%s uzaklık %s: %d atış, %d isabet" % [id, f(q), shots_, dir(w).size()])
			end(w)

## Sinerji: kâğıttaki yüzde ile ölçülen artış. Bütün bağlar.
func o_bag() -> void:
	var n := 0
	var bad := 0
	for cls: String in ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]:
		for id: String in _book(cls).skills:
			var s: Dictionary = _dbs.get_data(id)
			for other: String in s.get("sinerji", {}):
				n += 1
				var per := float(s["sinerji"][other])
				var v: Array = []
				for r: int in [0, 1, 4]:
					var w := world(cls, id, 1)
					if r: w["b"].raise(other, r)
					v.append(w["b"].damage_of(id))
					if r == 4:
						var own: Dictionary = _dbs.get_data(other)
						var text := "%s: +%d%% per level" % [TranslationServer.translate(other + "_NAME"), roundi(per * 100.0)]
						var side := 1.0 # Kaynağın kendi edilgen katkısı ayrıca çarpılır.
						if own.get("stat", "") == "hasar" : side = 1.0 + float(own["artis"]) * 4
						if own.get("stat", "") == "koli_hasar" and s.get("etiket", "") == "koli": side = 1.0 + float(own["artis"]) * 4
						if absf(v[2] / v[0] / side - (1.0 + per * 4)) > 0.001:
							bad += 1
							print("UYMUYOR %s <- %s: %s" % [id, text, f(v[2] / v[0])])
						if absf(per * 100.0 - roundf(per * 100.0)) > 0.01: print("YUVARLAMA %s <- %s yazar, gerçek %%%s" % [id, text, f(per * 100.0)])
					end(w)
	print("bağ sayısı %d, uymayan %d" % [n, bad])

## Edilgenler: nitelik toplamı ve oyundaki sonucu.
func o_edilgen() -> void:
	for cls: String in ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]:
		for id: String in _book(cls).skills:
			var d: Dictionary = _dbs.get_data(id)
			if d["tur"] != "pasif" or not d.has("stat"): continue
			for rank: int in [1, int(ceil(int(d["en_cok"]) / 2.0)), int(d["en_cok"])]:
				var w0 := world(cls, "", 1)
				var w := world(cls, id, rank)
				var probe := ""
				var b: RefCounted = w["b"]
				var b0: RefCounted = w0["b"]
				match d["stat"]:
					"can": probe = "azami can x%s" % f(b.vitals.max_hp / b0.vitals.max_hp)
					"mana": probe = "azami kaynak x%s" % f(b.stats.value("mana", 1.0))
					"mana_dolum": probe = "dolum x%s" % f(b.stats.value("mana_dolum", 1.0))
					"savunma": probe = "zırh +%s" % f(b.vitals.armor - b0.vitals.armor)
					"hiz":
						for x: Dictionary in [w0, w]:
							x["p"].position = Vector3.ZERO
							for k in 60: x["p"].step(dt, Vector2.RIGHT, false)
						probe = "1 sn yürüyüş x%s" % f(w["p"].position.x / w0["p"].position.x)
					"blok": probe = "vitals.block %s" % f(b.vitals.block)
					"kacinma":
						b.tick(dt, Vector3.ZERO)
						probe = "kaçınma %s" % f(b.vitals.dodge)
					_: probe = "toplam %s" % f(b.stats.total(d["stat"]))
				if d["stat"] in ["hasar", "ates_yuzde", "buz_yuzde", "cagri_hasar", "tuzak_hasar", "koli_hasar"]:
					var who: String = {"hasar": {"CHR_001": "SKL_019", "CHR_004": "SKL_180"}.get(cls, ""), "ates_yuzde": "SKL_100", "buz_yuzde": "SKL_140", "cagri_hasar": "SKL_110" if cls == "CHR_002" else "SKL_234", "tuzak_hasar": "SKL_190", "koli_hasar": "SKL_001"}[d["stat"]]
					b.ranks[who] = 1
					b0.ranks[who] = 1
					var syn := 1.0 + float(_dbs.get_data(who).get("sinerji", {}).get(id, 0.0)) * rank
					probe += ", %s hasarı x%s" % [who, f(b.damage_of(who) / b0.damage_of(who) / syn)]
				if rank == 1 or rank == int(d["en_cok"]): say("%s sv%d %s" % [id, rank, d["stat"]], Text.lines(b, id, rank)[0], probe)
				end(w)
				end(w0)

func o_edilgen_etki() -> void:
	for rank: int in [1, 10]:
		var w := one("SKL_019", 1)
		w["b"].raise("SKL_034", rank)
		cast(w)
		run(w, 4.0)
		say("SKL_034 sv%d" % rank, Text.lines(w["b"], "SKL_034", rank)[0], "darbe %s, yanık toplam %s (pay %s)" % [f(sum(dir(w))), f(sum(dir(w, 0, true))), f(sum(dir(w, 0, true)) / sum(dir(w)))])
		end(w)
		w = one("SKL_001", 1)
		w["b"].raise("SKL_045", rank)
		cast(w)
		run(w, 5.0)
		say("SKL_045 sv%d" % rank, Text.lines(w["b"], "SKL_045", rank)[0], "darbe %s, kanama toplam %s (pay %s)" % [f(sum(dir(w))), f(sum(dir(w, 0, true))), f(sum(dir(w, 0, true)) / sum(dir(w)))])
		end(w)
		w = one("SKL_051", 1)
		w["b"].raise("SKL_055", rank)
		cast(w)
		run(w, 0.6)
		say("SKL_055 sv%d" % rank, Text.lines(w["b"], "SKL_055", rank)[0], str(w["s"].fx[0].get("yavas", w["s"].fx[0])))
		end(w)
		w = one("SKL_002", 1, Vector3(0.5, 0, 0))
		w["b"].aim = Vector3.INF
		w["b"].raise("SKL_055", rank)
		cast(w)
		run(w, 1.0)
		say("SKL_055 sv%d (SKL_002)" % rank, "-", str(w["s"].fx[0]))
		end(w)
		w = one("SKL_030", 1)
		w["b"].raise("SKL_034", rank)
		cast(w)
		run(w, 6.0)
		say("SKL_034 sv%d (ışın SKL_030)" % rank, Text.lines(w["b"], "SKL_034", rank)[0], "darbe %s, yanık toplam %s (pay %s)" % [f(sum(dir(w))), f(sum(dir(w, 0, true))), f(sum(dir(w, 0, true)) / sum(dir(w)))])
		end(w)
		w = one("SKL_019", 1)
		w["b"].raise("SKL_044", rank)
		w["b"].vitals.mana = 50.0
		w["s"].hit(0, 1e6)
		say("SKL_044 sv%d" % rank, Text.lines(w["b"], "SKL_044", rank)[0], "+%s mana" % f(w["b"].vitals.mana - 50.0))
		end(w)
	for rank: int in [0, 1, 2]:
		for id: String in ["SKL_001", "SKL_110", "SKL_116", "SKL_234", "SKL_230", "SKL_231", "SKL_237"]:
			var cls := cls_of(id)
			var p: String = {"CHR_001": "SKL_023", "CHR_002": "SKL_115", "CHR_005": "SKL_235"}[cls]
			var w := world(cls, id, 1)
			if rank: w["b"].raise(p, rank)
			w["b"].aim = Vector3(3, 0, 0)
			for k in 7:
				w["b"].cooldowns.clear()
				cast(w)
				if id == "SKL_001": break
				run(w, 0.05)
			var n: int = w["olay"].size() if id == "SKL_001" else w["b"].engine.live.filter(func(e: Dictionary) -> bool: return e["id"] == id).size()
			var words := ""
			for l in Text.lines(w["b"], id, 1):
				if l.begins_with("Targets") or l.begins_with("Companions") or l.begins_with("At once"): words = l
			say("%s + %s sv%d" % [id, p, rank], words, "%d%s" % [n, "" if id != "SKL_001" else " (olay)"])
			end(w)

## Ağaç kuralları: 126 yetenek.
func o_puan() -> void:
	var bad := 0
	for cls: String in ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]:
		var b := _book(cls)
		for id: String in b.skills:
			var s: Dictionary = b.skills[id]
			b.ranks.clear()
			b.slots = ["", "", "", ""]
			b.hero.skill_points = 50
			b.hero.level = int(s["gerekli_seviye"]) - 1
			var needs: Variant = s.get("on_kosul", [])
			if needs is String: needs = [needs]
			for q: String in needs: b.ranks[q] = 1
			if b.hero.level >= 1 and b.learn(id): print("SEVİYESİZ ", id); bad += 1
			b.hero.level += 1
			for q: String in needs:
				b.ranks[q] = 0
				if b.learn(id): print("KOŞULSUZ ", id); bad += 1
				b.ranks[q] = 1
			b.hero.skill_points = 0
			if b.learn(id): print("PUANSIZ ", id); bad += 1
			b.hero.skill_points = 50
			var k := 0
			while b.learn(id): k += 1
			if k != int(s["en_cok"]) or b.hero.skill_points != 50 - k or b.blocked(id) != "dolu": print("SINIR ", id, " ", k); bad += 1
			if (s["tur"] == "aktif") != b.slots.has(id): print("YUVA ", id, b.slots); bad += 1
			b.assign(id, 2)
			if (s["tur"] == "aktif") != (b.slots[2] == id) : print("ATAMA ", id, b.slots); bad += 1
			for q: String in needs:
				if int(b.skills[q]["gerekli_seviye"]) > int(s["gerekli_seviye"]): print("KOŞUL SEVİYESİ ", id, " < ", q); bad += 1
		end({"b": b, "p": Node3D.new()})
	print("ağaç kuralı hatası %d" % bad)

class Purse:
	signal changed
	var gold := 0

func o_sifirla() -> void:
	for tier: String in ["normal", "kabus", "cehennem"]:
		var w := world("CHR_004", "", 1)
		var b: RefCounted = w["b"]
		b.hero.difficulty = tier
		b.hero.level = 20
		b.hero.skill_points = 30
		b.hero.points = 10
		print("boşken sıfırlama: ", b.reset(Purse.new()))
		for id: String in ["SKL_180", "SKL_182", "SKL_182", "SKL_200", "SKL_202", "SKL_204", "SKL_190", "SKL_194", "SKL_196"]: print(id, " ", b.learn(id)) if not b.learn(id) else null
		b.hero.spend("canlilik"); b.hero.spend("ceviklik")
		for k in 4:
			b.cooldowns.clear()
			b.use(k, Vector3.ZERO, Vector3.RIGHT)
		run(w, 1.0)
		var hp: float = b.vitals.max_hp
		print("%s: bedel %d" % [tier, b.reset_price()])
		var purse := Purse.new()
		print("  ilk: ", b.reset(purse), " puan ", b.hero.skill_points, " nitelik ", b.hero.points, " can ", hp, "->", b.vitals.max_hp, " hasar ", b.stats.total("hasar"), " hale ", b.auras, " haste ", w["p"].haste, " brief ", b.stats.brief)
		run(w, 0.1)
		print("  kalan parça ", b.engine.live.size(), " yuvalar ", b.slots)
		b.learn("SKL_180")
		var price: int = b.reset_price()
		purse.gold = price - 1
		print("  ikinci bedel ", price, " | bir eksikle: ", b.reset(purse), " altın ", purse.gold, " | tam parayla: ", (func() -> bool: purse.gold = price; return b.reset(purse)).call(), " altın ", purse.gold)
		end(w)

## Ölü, uyuyan, dokunulmaz, gizli, duvar arkası, mana yok, donuk kahraman.
func o_hedef() -> void:
	var wall: Array = []
	var hidden: Array = []
	var immune: Array = []
	var asleep: Array = []
	var poor: Array = []
	var dead: Array = []
	for cls: String in ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]:
		for id: String in _book(cls).skills:
			var d: Dictionary = _dbs.get_data(id)
			if d["tur"] != "aktif": continue
			var at := spot(d)
			if d["davranis"] not in ["tunel", "isinlan", "geri"]: at = Vector3(2.5, 0, 0.5)
			for c in 6:
				var w := world(cls, id, 1)
				w["b"].auras.clear()
				dummy(w, at)
				w["b"].aim = at if d["davranis"] != "geri" else Vector3.INF
				match c:
					0:
						w["s"].ground.walls[Vector2i(1, 0)] = true
						w["s"].ground.walls[Vector2i(1, -1)] = true
					1: w["s"].mind[0]["gizli"] = true
					2: w["s"].mind[0]["dokunulmaz"] = true
					3:
						w["s"].pack[0] = 3
						w["s"].awake[0] = 0
					4: w["b"].vitals.mana = w["b"].mana_of(id) - 0.5
					5: w["s"].falling[0] = 99.0
				var ok := cast(w)
				if c == 4:
					w["b"].vitals.debt = 0.0
					if ok and cls != "CHR_005" or w["b"].vitals.mana < -30.0: poor.append(id)
					end(w)
					continue
				run(w, 3.0)
				var hurt: bool = w["s"].count() == 0 or w["s"].hp[0] < 99999.9
				if hurt: [wall, hidden, immune, asleep, poor, dead][c].append(id)
				if c == 3 and hurt and w["s"].count() and w["s"].awake[0] == 0: print("UYANMADI ", id)
				end(w)
	print("duvar arkasına hasar veren (%d): %s" % [wall.size(), " ".join(wall)])
	print("gizliye hasar veren (%d): %s" % [hidden.size(), " ".join(hidden)])
	print("dokunulmaza hasar veren: %s" % " ".join(immune))
	print("uyuyana hasar veren (%d)" % asleep.size())
	print("mana yetmezken çalışan: %s" % " ".join(poor))
	print("düşene hasar veren: %s" % " ".join(dead))

## Boss'ta etki payları ve sersemin kendi darbesine katkısı.
func o_sersem_kati() -> void:
	for cls: String in ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]:
		for id: String in _book(cls).skills:
			var d: Dictionary = _dbs.get_data(id)
			if d["tur"] != "aktif" or float(d.get("hasar", 0)) <= 0.0: continue
			var w := world(cls, id, 1)
			w["b"].auras.clear()
			dummy(w, spot(d))
			w["b"].aim = spot(d) if d["davranis"] != "geri" else Vector3.INF
			cast(w)
			run(w, 4.0)
			var h := dir(w)
			if h.is_empty(): print(id, " darbe yok"); end(w); continue
			var per: float = w["b"].damage_of(id)
			var steady: bool = d["davranis"] in ["kanal", "aura", "alan", "nefes"] and not d.has("tek")
			if not steady and absf(h[0][2] / per - 1.0) > 0.01: print("%s %s: yazı %d, kuklaya ilk darbe %s (x%s)" % [id, d["davranis"], roundi(per), f(h[0][2]), f(h[0][2] / per)])
			end(w)

func o_kisa_yol() -> void:
	for alan: float in [0.0, 0.8]:
		var w := world("CHR_001", "SKL_056", 1)
		w["b"].stats.gear["alan"] = alan
		w["b"].skills["SKL_056"] = w["b"].skills["SKL_056"].merged({"adet": 1, "adet_seviye": 0, "adet_tavan": 1}, true)
		for k in 60: dummy(w, Vector3(3, 0, 0.05 * k))
		w["b"].aim = Vector3(3, 0, 0)
		cast(w)
		run(w, 1.0)
		var hit_: Array = []
		for i in 60:
			if w["s"].hp[i] < 99999.0: hit_.append(0.05 * i)
		say("SKL_056 alan +%s" % f(alan), Text.lines(w["b"], "SKL_056", 1)[3], "sıçranan noktadan en uzak değen %s" % (f(hit_[-1]) if hit_ else "-"))
		end(w)

func o_adet() -> void:
	for id: String in ["SKL_032", "SKL_206", "SKL_246", "SKL_056", "SKL_033", "SKL_041", "SKL_051", "SKL_113", "SKL_190", "SKL_191", "SKL_046", "SKL_001", "SKL_042"]:
		for rank: int in [1, 5, 10]:
			var w := world(cls_of(id), id, rank)
			var real := ""
			if id in ["SKL_032", "SKL_206", "SKL_246", "SKL_056"]:
				for k in 14: dummy(w, Vector3(2 + k * 1.5, 0, 0))
				w["b"].aim = Vector3(2, 0, 0)
				cast(w)
				run(w, 2.0)
				var who := {}
				for h: Array in w["log"]: who[h[1]] = h[2]
				real = "%d hedef, darbeler %s" % [who.size(), str(who.values().map(func(x: float) -> String: return f(x)))]
			else:
				var most := 0
				w["b"].aim = Vector3(3, 0, 0)
				if id == "SKL_042": dummy(w, Vector3(3, 0, 0))
				cast(w)
				for q in 400: # Beklemesi doldukça yeniden kur.
					run(w, 0.05)
					if id != "SKL_046" and id != "SKL_042" and float(w["b"].cooldowns.get(id, 0.0)) <= 0.0:
						w["b"].vitals.mana = 999.0
						cast(w)
					most = maxi(most, w["b"].engine.live.filter(func(e: Dictionary) -> bool: return e["id"] == id).size())
				real = "gerçek beklemeyle aynı anda en çok %d" % most
				if id == "SKL_046": real = "%d koli düştü" % w["olay"].filter(func(e: Array) -> bool: return e[1] == "patla").size()
			say("%s sv%d" % [id, rank], line(w, id, rank), real)
			end(w)

func o_gizli_hale_ve_zorluk() -> void:
	var w := one("SKL_035", 1, Vector3(1, 0, 0))
	w["s"].mind[0]["gizli"] = true
	run(w, 2.0)
	say("SKL_035", "gömülüye de değer", f(sum(dir(w))))
	end(w)
	w = one("SKL_123", 1, Vector3.INF)
	w["b"].aim = Vector3(0.1, 0, 0)
	cast(w)
	run(w, 0.5)
	say("SKL_123", "Chance that blows miss you: 40%", f(w["b"].vitals.dodge))
	end(w)
	var D := preload("res://game/scripts/core/difficulty.gd")
	for tier: String in D.order():
		D.now = tier
		var row := ""
		for id: String in ["SKL_001", "SKL_019", "SKL_100", "SKL_140", "SKL_164"]:
			w = one(id, 1)
			cast(w)
			run(w, 0.4)
			row += "%s %s (yazı %s)  " % [id, f(dir(w)[0][2]), f(w["b"].damage_of(id) * (0.5 if id == "SKL_164" else 1.0))]
			end(w)
		print("%s: %s" % [tier, row])
	D.now = "normal"

func o_civciv() -> void:
	var born := 0
	var w := one("SKL_111", 1)
	for k in 800:
		w["b"].cooldowns.clear()
		w["b"].vitals.mana = 999.0
		cast(w)
		run(w, 0.25)
		born += w["b"].engine.live.filter(func(e: Dictionary) -> bool: return e["tur"] == "yoldas").size()
		w["b"].engine.live.clear()
	say("SKL_111", "Chance to hatch a chick: 25%", "800 atışta %%%s" % f(born / 8.0))
	end(w)
	for id: String in ["SKL_117", "SKL_110", "SKL_234"]:
		w = one(id, 1, Vector3.INF)
		cast(w)
		var mates: Array = w["b"].engine.live.filter(func(e: Dictionary) -> bool: return e["tur"] == "yoldas")
		if id == "SKL_117":
			var gone: Array = [0.0]
			run(w, 15.0, func() -> void:
				if not w["b"].engine.live.is_empty(): gone[0] = w["t"])
			say(id, line(w, id), "%d civciv, %s sn yaşadı" % [mates.size(), f(gone[0])])
		else:
			run(w, 1.0)
			w["b"].engine.Kinds.Mates.wound(w["b"].engine, mates[0], 9999.0)
			var t0: float = w["t"]
			var up: Array = [0.0]
			run(w, 10.0, func() -> void:
				if up[0] == 0.0 and mates[0]["hal"] == "gez": up[0] = w["t"] - t0)
			say(id, "Hatches again after: 6 s", "öldükten %s sn sonra yeniden yürüyor" % f(up[0]))
		end(w)

## T15: merminin uçtuğu yol ve değdiği en uzak kukla.
func o_t15_menzil() -> void:
	for id: String in ["SKL_043", "SKL_100", "SKL_111", "SKL_120", "SKL_143", "SKL_161", "SKL_220", "SKL_233", "SKL_244"]:
		var best := 0.0
		var fly: Array = [0.0]
		for k in 60:
			var at := 6.0 + 0.15 * k
			var w := world(cls_of(id), id, 1)
			dummy(w, Vector3(at, 0, 0))
			w["b"].engine.shoot(id, Vector3(0, 0.8, 0), Vector3.RIGHT, 1, 5.0)
			run(w, 1.2, func() -> void:
				for e: Dictionary in w["b"].engine.live:
					if e["tur"] in ["mermi", "ibre"]: fly[0] = maxf(fly[0], e["pos"].x))
			if not dir(w).is_empty(): best = at - w["s"].girth(0)
			end(w)
		var b := world(cls_of(id), id, 1)
		say(id, line(b, id), "uçuş %s, en uzak değen (gövde payı düşülmüş) %s" % [f(fly[0]), f(best)])
		end(b)

## T15: her yandaşın ve kuşun iki vuruşu arası.
func o_t15_ara() -> void:
	for id: String in ["SKL_042", "SKL_110", "SKL_116", "SKL_196", "SKL_197", "SKL_234"]:
		for rank: int in [1, 10]:
			for at: float in [2.0, 5.0]:
				var w := one(id, rank, Vector3(at, 0, 0))
				w["s"].awake[0] = 1
				cast(w)
				var was := {}
				var gaps := []
				run(w, 40.0, func() -> void:
					for e: Dictionary in w["b"].engine.live:
						var key := "%s%d" % [e["tur"], e["sira"]]
						var old: Array = was.get(key, [e["bekle"], -1.0]) # Doğuş bekleyişi sayılmaz.
						if float(e["bekle"]) > float(old[0]) + 0.1:
							if old[1] > 0.0: gaps.append(w["t"] - old[1])
							old[1] = w["t"]
						was[key] = [e["bekle"], old[1]])
				say("%s sv%d %dm" % [id, rank, at], line(w, id, rank), "ara %s (%d ölçüm)" % [f(gaps.reduce(func(x: float, y: float) -> float: return x + y, 0.0) / maxf(gaps.size(), 1)), gaps.size()])
				end(w)

## T15: SKL_034 yanığının ışık hasarına oranı; her yetenek beklemesi doldukça kullanılır.
func o_t15_yanik() -> void:
	for id: String in ["SKL_019", "SKL_030", "SKL_031", "SKL_032", "SKL_033", "SKL_035"]:
		for loops: bool in [false, true]:
			var w := one(id, 1)
			w["b"].raise("SKL_034", 10)
			cast(w)
			run(w, 30.0, func() -> void:
				if loops and w["t"] < 24.0 and float(w["b"].cooldowns.get(id, 0.0)) <= 0.0: cast(w))
			if id == "SKL_035": w["b"].auras.clear()
			if id == "SKL_035": w["b"].ranks.erase(id)
			run(w, 6.0)
			say("%s %s" % [id, "art arda" if loops else "tek"], Text.lines(w["b"], "SKL_034", 10)[0], "darbe %s, yanık %s, oran %%%s" % [f(sum(dir(w))), f(sum(dir(w, 0, true))), f(100.0 * sum(dir(w, 0, true)) / maxf(sum(dir(w)), 0.01))])
			end(w)
