extends RefCounted
## Hata taramasının sınamaları (0.20.1): her biri oyunda bulunan bir hatanın geri gelmesini önler.

const Kit := preload("res://tests/bolum_yetenek.gd")
const Save := preload("res://game/scripts/core/save.gd")
const Powers := preload("res://game/scripts/combat/powers.gd")
const PATH := "user://sinama_hata.json"
const STEP := 1.0 / 60.0

var t: SceneTree

func _clock() -> Array:
	var kit := Kit.new()
	kit.t = t
	kit.db = t._db()
	var s: RefCounted = kit._swarm()
	var b: RefCounted = t._book("CHR_005")
	b.swarm = s
	b.room = s.ground
	b.hero.level = 30
	return [s, b, kit._walker(b), kit.db]

func _end(w: Array) -> void:
	w[1].engine.clear()
	w[2].free()
	w[3].free()

## Bölge değişirken, sahne daha eskisiyken gelen kayıt yeni seçilen kahramanın üstüne yazılıyordu.
func test_secim_degisince_eski_kahraman_yazilmaz() -> void:
	Save.erase(PATH)
	var hero := {"sinif": "CHR_001", "seviye": 20, "zorluk": "normal", "sandik": []}
	Save.Roster.create("Ada", "CHR_001", PATH)
	Save.bind(PATH)
	t.check(Save.write({"kahraman": hero.duplicate()}, PATH), "sahnedeki kahraman yazılmalı")
	Save.Roster.create("Bora", "CHR_002", PATH)
	t.check(not Save.write({"kahraman": hero.duplicate()}, PATH), "eski kahraman yenisinin üstüne yazdı")
	t.check(Save.active_class(PATH) == "CHR_002", "yeni kahramanın sınıfı bozuldu")
	Save.Roster.select(1, PATH)
	Save.bind(PATH)
	Save.change_tier("kabus", PATH)
	t.check(not Save.write({"kahraman": hero.duplicate()}, PATH) and Save.active_tier(PATH) == "kabus", "eski deneme yeni denemenin üstüne yazdı")
	Save._bound_path = ""
	Save.erase(PATH)

## Zehir ya da yanık öldürürken kaldıran güç (Son Nefes, Daha Değil) dokunulmazlık veriyor, ama hemen siliniyordu.
func test_etkiyle_olurken_kalkan_dokunulmaz_kalir() -> void:
	var p: Node3D = t._player()
	p.health.setup(100.0)
	p.health.hp = 1.0
	p.health.cheat = func() -> bool:
		p.health.hp = 40.0
		p.health.invulnerable = 2.0
		return true
	p.afflict("zehir", 90.0, 3.0)
	for k in 40:
		p._suffer(STEP, false)
	t.check(p.health.hp > 30.0 and p.health.invulnerable >= 1.9, "kalkan kahraman: can %s, dokunulmaz %s" % [p.health.hp, p.health.invulnerable])
	p.free()

## Düşünce eski darbenin dikeni yeniden vuruyordu.
func test_dusmek_diken_calistirmaz() -> void:
	var p: Node3D = t._player()
	p.health.setup(100.0)
	p.health.damage(20.0, 0.0001)
	p.health.invulnerable = 0.0
	p.health.damage(20.0, 0.5, true)
	t.check(p.health.raw == 0.0, "düşme darbesi dikene %s veriyor" % p.health.raw)
	p.free()

## Can azken eşyayı çıkarıp takmak bedava iyileştiriyor, her eşya değişimi Saatçi'nin borcunu siliyordu.
func test_esya_degisince_can_ve_borc() -> void:
	var h: RefCounted = t._hero()
	h.refresh()
	h.health.hp = 10.0
	h.stats.gear = {"can": 1.0}
	h.refresh()
	var worn: float = h.health.hp
	t.check(worn > 50.0, "takınca azami canla birlikte artmalı")
	h.health.hp = 5.0
	for k in 3:
		h.stats.gear = {}
		h.refresh()
		t.check(h.health.hp == 1.0, "çıkarınca 1 canda kalmalı: %s" % h.health.hp)
		h.stats.gear = {"can": 1.0}
		h.refresh()
		t.check(absf(h.health.hp - 5.0) < 0.01, "çıkarıp takmak iyileştirdi: %s" % h.health.hp)
	h.health.mana = -12.0
	h.refresh()
	t.check(h.health.mana == -12.0, "eşya borcu sildi: %s" % h.health.mana)

## Borçtayken mana kalkanı darbeyi büyütüyordu.
func test_borctaki_mana_kalkan_olmaz() -> void:
	var powers := Powers.new()
	powers.vitals = t._hero().health
	powers.active = {"mana_kalkani": {"tur": "mana_kalkani", "oran": 0.5, "verim": 2.0}}
	powers.vitals.mana = -20.0
	t.check(powers.absorb(30.0) == 0.0 and powers.vitals.mana == -20.0, "eksi mana hasarı değiştirdi")

## Kare uzunken (yavaş telefon) ibre dönmeden kayboluyordu.
func test_ibre_yavas_karede_de_doner() -> void:
	var lost := 0
	for k in 40:
		var w := _clock()
		var b: RefCounted = w[1]
		var id: String = b.skills.keys().filter(func(x: String) -> bool: return b.skills[x].has("geri_doner"))[0]
		b.raise(id, 1)
		b.slots[0] = id
		var back := [0]
		b.engine.book.acted.connect(func(what: String, _at: Vector3, _d: Dictionary) -> void: back[0] += int(what == "doner"))
		var beat := 0.05 + 0.002 * k
		b.use(0, Vector3.ZERO, Vector3.RIGHT)
		for n in int(3.0 / beat):
			b.tick(beat, w[2].position)
		lost += int(back[0] == 0)
		_end(w)
	t.check(lost == 0, "40 kare süresinin %d tanesinde ibre dönmedi" % lost)

## Efendisini sağ bırakıp yavrularını biçmek sonsuz altın ve tecrübe veriyordu.
func test_cagrilan_yavru_sonsuz_kazanc_degil() -> void:
	var kit := Kit.new()
	kit.t = t
	kit.db = t._db()
	var s: RefCounted = kit._swarm()
	s.spawn("ENM_001", Vector3.ZERO, 0.0, 0, 2)
	s.traits[0] = ["cagiran"]
	var gain := [0, 0]
	s.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void:
		gain[1] += 1
		gain[0] += int(float(data["tecrube"]) > 0.0 and not data.has("ganimetsiz")))
	for k in 60:
		s.Traits._summon(s, 0)
		while s.count() > 1:
			s.hit(s.count() - 1, 1e6)
	t.check(gain[1] > 60 and gain[0] <= 12, "%d yavrudan %d tanesi kazanç verdi" % [gain[1], gain[0]])
	kit.db.free()

## Bölgeyi temizledikten sonra görevi alan, aynı bölgeye dönünce kesecek canavar bulamıyordu.
func test_bosalmis_bolge_gorev_icin_dolar() -> void:
	var kit := Kit.new()
	kit.t = t
	kit.db = t._db()
	var s: RefCounted = kit._swarm()
	var q: RefCounted = load("res://game/scripts/quests/quests.gd").new()
	q.defs = q.ready(kit.db.all("QST_"), kit.db.has_id)
	var types: Array = kit.db.get_data("MAP_001")["dusmanlar"]
	t.check(not q.starved("MAP_001", types, s), "görevsiz bölge dolmamalı")
	q.accept("QST_008")
	t.check(q.starved("MAP_001", types, s) and not q.starved("MAP_007", types, s), "hedefi kalmayan bölge dolmalı, başka bölge dolmamalı")
	s.spawn("ENM_003", Vector3.ZERO, 0.0)
	t.check(not q.starved("MAP_001", types, s), "hedef duruyorsa bölge bırakıldığı gibi kalmalı")
	q.on_kill("x", false)
	kit.db.free()

## Dökülen çorbanın boş tası sofraya konup görev bitiyordu.
func test_bos_tas_gorevi_bitirmez() -> void:
	var db: Node = t._db()
	var q: RefCounted = load("res://game/scripts/quests/quests.gd").new()
	q.defs = q.ready(db.all("QST_"), db.has_id)
	q.place = "MAP_017"
	q.accept("QST_018")
	q.spill("QST_018")
	q.on_found("QST_018")
	t.check(q.status("QST_018") == "aktif", "boş tas görevi bitirdi")
	q.refill("QST_018")
	q.on_found("QST_018")
	t.check(q.status("QST_018") == "hazir", "dolu tas görevi bitirmeli")
	db.free()

## Kuşanılan bekleme, koli sayısı ve etki süresi yeteneğe işliyor ama yazısında görünmüyordu.
func test_yetenek_yazisi_kusami_sayar() -> void:
	TranslationServer.set_locale("en")
	var Text: GDScript = load("res://game/scripts/skills/skill_text.gd")
	var b: RefCounted = t._book("CHR_001")
	b.raise("SKL_001", 1)
	var number := func(key: String) -> float:
		for line: String in Text.lines(b, "SKL_001", 1):
			if line.begins_with(TranslationServer.translate(key) + ": "):
				return line.get_slice(": ", 1).to_float()
		return -1.0
	var wait: float = number.call("UI_SK_BEKLEME")
	var count: float = number.call("UI_SK_ADET")
	b.stats.gear = {"yetenek_bekleme": -0.25, "koli_adet": 1.0}
	t.check(absf(number.call("UI_SK_BEKLEME") - b.wait_of("SKL_001")) < 0.06 and b.wait_of("SKL_001") < wait, "bekleme yazısı %s, gerçek %s" % [number.call("UI_SK_BEKLEME"), b.wait_of("SKL_001")])
	t.check(number.call("UI_SK_ADET") == count + 1.0, "koli sayısı yazısı %s" % number.call("UI_SK_ADET"))
	TranslationServer.set_locale("tr")

## Fren İzi iri canavarın gövdesine değil, listedeki son canavarın gövdesine bakıyordu.
func test_iz_iri_canavari_yakar() -> void:
	var kit := Kit.new()
	kit.t = t
	kit.db = t._db()
	var s: RefCounted = kit._swarm()
	var b: RefCounted = t._book("CHR_001")
	b.swarm = s
	b.room = s.ground
	b.raise("SKL_002", 1)
	s.spawn("BOS_002", Vector3(0.9 + s.defs["BOS_002"]["yaricap"] - 0.6, 0, 0), 0.0)
	s.spawn("ENM_001", Vector3(8, 0, 8), 0.0)
	b.trail.append({"pos": Vector3.ZERO, "left": 5.0})
	var full: float = s.hp[0]
	b.tick(STEP, Vector3(0, 0, 3))
	t.check(s.hp[0] < full, "iz boss'un gövdesine değdi ama yakmadı")
	b.engine.clear()
	kit.db.free()

# --- H1-H5 (2026-12-30): docs/SYSTEM_INVENTORY.md "Bilinen hatalar"

## H1: tamamlanmış rün sözlü eşyaya yeni yuva açılınca söz kalıcı bozuluyor, adı ekranda kalıyordu.
func test_run_sozu_yeni_yuvayla_bozulmaz() -> void:
	var sockets: GDScript = load("res://game/scripts/items/sockets.gd")
	var inv: RefCounted = (load("res://game/scripts/items/inventory.gd") as GDScript).new()
	var db: Node = t._db()
	inv.items = db.all("ITM_")
	var prices: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["fiyat"]
	inv.words = JSON.parse_string(FileAccess.get_file_as_string("res://data/run_sozleri.json"))["sozler"]
	inv.gold = 100000
	for word: Dictionary in inv.words:
		var wide: Array = inv.items.keys().filter(func(id: String) -> bool: return inv.items[id]["yuva"] in word["yuvalar"] and int(inv.items[id].get("yuva_sayisi", 0)) > word["runler"].size())
		if wide.is_empty():
			continue
		var item := {"item": wide[0], "nadirlik": "siradan", "ekler": [], "tanimli": true, "yuvalar": (word["runler"] as Array).duplicate(), "soz": word["anahtar"]}
		t.check(not sockets.open(inv, item, prices) and inv.gold == 100000, "%s uyanıkken yuva açıldı" % word["anahtar"])
		t.check(sockets.word_of(item, inv.items, inv.words) == word, "%s bozuldu" % word["anahtar"])
		item["yuvalar"].append("") # Eski sürümde bozulmuş kayıt: sözü geri gelir.
		t.check(sockets.word_of(item, inv.items, inv.words) == word, "%s eski kayıtta bozuk kaldı" % word["anahtar"])
		item["yuvalar"][-1] = "ITM_082"
		t.check(sockets.word_of(item, inv.items, inv.words) == word, "%s fazla yuvaya taş takılınca bozuldu" % word["anahtar"])
		item.erase("soz")
		t.check(sockets.word_of(item, inv.items, inv.words).is_empty(), "%s fazla yuvayla kendiliğinden uyandı" % word["anahtar"])
	var plain := {"item": inv.items.keys().filter(func(id: String) -> bool: return int(inv.items[id].get("yuva_sayisi", 0)) > 0)[0], "nadirlik": "siradan", "ekler": [], "tanimli": true}
	t.check(sockets.open(inv, plain, prices), "sözsüz eşyaya yuva açılmalı")
	db.free()

## H2, H3: kaçınılan ya da bloklanan darbe zehirliyor, vampiri iyileştiriyordu. Tuzakta da öyleydi.
func test_bosa_giden_darbe_iz_birakmaz() -> void:
	var w := _clock()
	var s: RefCounted = w[0]
	var p: Node3D = w[2]
	for how: String in ["dodge", "block", ""]:
		for trap: bool in [false, true]:
			var who := {"vampir": 0.5}
			p.fx.clear()
			p.health.setup(1000.0)
			p.health.invulnerable = 0.0
			p.health.dodge = 1.0 if how == "dodge" else 0.0
			p.health.block = 1.0 if how == "block" else 0.0
			if trap:
				var traps: Node3D = (load("res://game/scripts/map/traps.gd") as GDScript).new()
				traps.player = p
				traps.swarm = s
				traps.hurt_hero({"hasar": 20.0, "etki": {"zehir": [3.0, 3.0]}})
				traps.free()
			else:
				s.blow = {"tur": "fiziksel", "etki": {"zehir": [3.0, 3.0]}, "kim": who}
				Kit.Harm.strike_hero(p, s, 20.0, 0.5)
			var name := "%s, %s" % [how if how else "isabet", "tuzak" if trap else "canavar"]
			t.check(p.fx.has("zehir") == (how == ""), name + ": zehir yanlış")
			t.check((p.health.hp < 1000.0) == (how == ""), name + ": can yanlış")
			if not trap:
				t.check(who.has("sifa") == (how == ""), name + ": vampir yanlış")
	_end(w)

## H4: dokunulmaz boss yanıktan can kaybediyor, ona vurmak can veriyordu.
func test_dokunulmaz_boss_can_vermez() -> void:
	var w := _clock()
	var s: RefCounted = w[0]
	s.spawn("BOS_001", Vector3(2, 0, 0), 0.0)
	s.hp[0] = 5000.0
	var blows: RefCounted = (load("res://game/scripts/combat/blows.gd") as GDScript).new()
	blows.cfg = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["savas"]
	blows.stats = w[1].stats
	blows.stats.gear = {"can_calma": 0.05, "mana_calma": 0.05}
	blows.vitals = w[2].health
	blows.swarm = s
	blows.vitals.setup(1000.0)
	blows.vitals.setup_mana(1000.0, 0.0)
	for shielded: bool in [true, false]:
		if shielded:
			s.mind[0]["dokunulmaz"] = true
		else:
			s.mind[0].erase("dokunulmaz")
		blows.vitals.hp = 100.0
		blows.vitals.mana = 100.0
		blows.strike(0, {"damage": 100.0})
		t.check((blows.vitals.hp > 100.0) == not shielded and (blows.vitals.mana > 100.0) == not shielded, "can çalma, dokunulmaz %s: %s" % [shielded, blows.vitals.hp])
		var before: float = s.hp[0]
		s.fx[0].clear()
		Kit.Status.apply(s.fx[0], "yanik", 50.0, 2.0)
		for k in 60:
			Kit.Harm.tick(s, 0, STEP)
		t.check((s.hp[0] < before) == not shielded, "yanık, dokunulmaz %s: %s -> %s" % [shielded, before, s.hp[0]])
		t.check(float(s.fx[0]["yanik"]["left"]) < 1.1, "yanığın süresi yine akmalı")
	_end(w)

func _right(down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_RIGHT
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

## H5: Ana Zemberek sağ tık bırakılınca boşalmıyor, hep sonuna dek kuruluyordu.
func test_zemberek_sag_tikla_birakilir() -> void:
	for quick: bool in [false, true]: # quick: ilk kareden önce bırakılan kısa tık.
		var w := _clock()
		var b: RefCounted = w[1]
		b.raise("SKL_236", 1)
		b.slots[0] = "SKL_236"
		b.vitals.setup_mana(999.0, 0.0)
		var loose := []
		b.acted.connect(func(what: String, _at: Vector3, data: Dictionary) -> void:
			if what == "bosalir":
				loose.append(data["guc"]))
		_right(true)
		t.check(b.use(0, Vector3.ZERO, Vector3.RIGHT), "kullanılmalı")
		if quick:
			_right(false)
		for k in 20:
			b.engine.tick(STEP, Vector3.ZERO)
		t.check(loose.is_empty() == not quick, "kısa tık %s, basılıyken boşaldı: %s" % [quick, loose])
		_right(false)
		for k in 3:
			b.engine.tick(STEP, Vector3.ZERO)
		t.check(loose.size() == 1 and loose[0] < 0.9, "kısa tık %s, bırakınca boşalmalı: %s" % [quick, loose])
		_end(w)
