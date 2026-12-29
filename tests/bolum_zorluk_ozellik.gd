extends RefCounted
## Zorlukla gelen yedi canavar özelliği (GDD 19): kuralı, önceden belli oluşu, haksız çiftlerin yasağı.

const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const Traits := preload("res://game/scripts/enemies/traits.gd")
const Late := preload("res://game/scripts/enemies/late_traits.gd")

var t: SceneTree ## tests/run.gd
var said := []

class Ground:
	func is_walkable(_p: Vector3) -> bool: return true
	func is_blocked(_p: Vector3) -> bool: return false
	func spawn_point(_r: RandomNumberGenerator, _f: Vector3, _d: float) -> Vector3: return Vector3(6, 0, 0)

func _swarm(gifts: Array, at := Vector3(4, 0, 0), mates := 0, rank := 1) -> RefCounted:
	var s: RefCounted = t._swarm()
	s.ground = Ground.new()
	s.rng.seed = 7
	s.spawn("ENM_001", at, 0.0, 0, rank)
	s.traits[0] = gifts
	for n in mates:
		s.spawn("ENM_001", at + Vector3(1.0 + n, 0, 1), 0.0, 0)
	for i in s.count():
		s.awake[i] = 1
	said = []
	s.did.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: said.append(what))
	return s

func _run(s: RefCounted, seconds: float, hero := Vector3.ZERO) -> float:
	var worst := 0.0
	for n in int(seconds * 60.0):
		worst = maxf(worst, s.tick(1.0 / 60.0, hero, 0.0))
	return worst

func test_ozellik_dagilimi() -> void:
	var s: RefCounted = t._swarm()
	s.rng.seed = 3
	for row: Array in [["normal", 1, 2, []], ["kabus", 2, 3, ["buzlu", "zehirli", "yansitan", "kalkanli"]], ["cehennem", 3, 4, Traits.LATE]]:
		Difficulty.now = row[0]
		var seen := {}
		for n in 900:
			for rank: int in [1, 2]:
				var gifts := Traits.pick(s, "ENM_001", rank)
				t.check(gifts.size() == row[rank], "%s rütbe %d: %s" % [row[0], rank, gifts])
				for gift: String in gifts:
					seen[gift] = true
					t.check(not (Traits.CLASH.get(gift, []) as Array).any(func(ban: String) -> bool: return gifts.has(ban)), "haksız çift: %s" % [gifts])
		for gift: String in Traits.LATE:
			t.check(seen.has(gift) == (row[3] as Array).has(gift), "%s: %s" % [row[0], gift])
		var plain := 0
		for n in 1000:
			plain += Traits.pick(s, "ENM_001", 0).size()
		t.check(plain == 0 if row[0] != "cehennem" else (plain > 80 and plain < 165), "%s sıradan özellikli: %d / 1000" % [row[0], plain])
	Difficulty.now = "normal"
	for gift: String in Traits.CLASH: # Yasak iki yönlüdür.
		for ban: String in Traits.CLASH[gift]:
			t.check((Traits.CLASH[ban] as Array).has(gift), "%s - %s tek yönlü" % [gift, ban])

func test_ozellik_buzlu() -> void:
	var s := _swarm(["buzlu"], Vector3(0.6, 0, 0))
	_run(s, 0.05)
	t.check(s.blow.get("etki", {}).has("yavas"), "buzlu vurunca yavaşlatır: %s" % s.blow)
	s.hit(0, 1e6)
	t.check(said.has("buz_kurulur") and s.omens.size() == 1 and s.signs.size() == 1, "halka önceden belli")
	t.check(_run(s, 1.0) == 0.0, "1 sn boyunca vurmaz")
	t.check(_run(s, 0.4) > 0.0 and s.blow["etki"].has("donma"), "sonra dondurur: %s" % s.blow)
	s = _swarm(["buzlu"], Vector3(0.6, 0, 0))
	s.hit(0, 1e6)
	t.check(_run(s, 2.0, Vector3(4, 0, 0)) == 0.0, "halkadan çıkan kurtulur")

func test_ozellik_zehirli() -> void:
	var s := _swarm(["zehirli"], Vector3(9, 0, 0))
	_run(s, 1.5)
	var spots: Array = Late.mould(s)["iz"]
	t.check(spots.size() >= 3, "iz %d" % spots.size())
	var at: Vector3 = spots[0]["pos"]
	s.breath.clear()
	_run(s, 0.6, at)
	t.check(s.breath.size() >= 1 and s.breath.size() <= 2 and s.breath[0].has("zehir"), "üstüne basan zehirlenir: %s" % [s.breath])
	s.hit(0, 1e6)
	_run(s, 5.0, Vector3(50, 0, 0))
	t.check(Late.mould(s)["iz"].is_empty(), "iz kurur")

func test_ozellik_yansitan() -> void:
	var s := _swarm(["yansitan"], Vector3(4, 0, 0))
	t.check(not Late.returns(s, 0, Vector3.RIGHT), "kapalıyken geçirir")
	var opened := -1.0
	var warned := -1.0
	var shut := -1.0
	for n in 330:
		s.tick(1.0 / 60.0, Vector3(-7, 0, 0), 0.0)
		if warned < 0.0 and said.has("ayna_hazir"): warned = n / 60.0
		if opened < 0.0 and s.mind[0].has("ayna"): opened = n / 60.0
		if opened >= 0.0 and shut < 0.0 and not s.mind[0].has("ayna"): shut = n / 60.0
	t.check(opened - warned > 0.35 and absf(shut - opened - 1.0) < 0.1, "uyarı %.2f, açık %.2f, kapandı %.2f" % [warned, opened, shut])
	s.mind[0]["ayna"] = true
	var a: RefCounted = t._arsenal(s)
	var hp: float = s.hp[0]
	a.shots.append({"pos": s.pos[0] + Vector3(-0.2, 0.8, 0), "vel": Vector3(5, 0, 0), "damage": 50.0, "left": 1.0})
	a._move_shots(0.016, Vector3.ZERO)
	t.check(s.hp[0] == hp and a.shots.is_empty() and s.shots.size() == 1 and s.shots[0]["dir"].x < 0.0, "mermi geri döner")
	t.check(s.shots[0]["damage"] <= s.damage_of(0), "dönenin gücü canavarınki")

func test_ozellik_kalkanli() -> void:
	var s := _swarm(["kalkanli"], Vector3(4, 0, 0), 2)
	var hp: float = s.hp[0]
	s.hit(0, 10.0)
	var guarded: float = hp - s.hp[0]
	s.hit(2, 1e6)
	s.hit(1, 1e6)
	hp = s.hp[0]
	s.hit(0, 10.0)
	t.check(is_equal_approx(guarded, (hp - s.hp[0]) * 0.5) and Late.kin(s, 0).is_empty(), "taahhüt: %.1f sonra %.1f" % [guarded, hp - s.hp[0]])

func test_ozellik_zamansiz() -> void:
	var s := _swarm(["zamansiz"])
	s.Harm.afflict(s, 0, "sersem", 1.0, 2.0)
	t.check(is_equal_approx(s.fx[0]["sersem"]["left"], 1.0) and said.has("silkinir"), "yarı süre: %s" % s.fx[0])
	s.Harm.afflict(s, 0, "zehir", 1.0, 2.0)
	t.check(is_equal_approx(s.fx[0]["zehir"]["left"], 2.0), "zehir etkilenmez")

func test_ozellik_ikiz() -> void:
	var gone := []
	var s := _swarm(["ikiz"], Vector3(6, 0, 0))
	s.removed.connect(func(_a: Vector3, data: Dictionary, _f: bool) -> void: gone.append(data.has("ganimetsiz")))
	_run(s, 0.1)
	t.check(s.count() == 2 and s.champion[1] == 1 and s.traits[1] == ["ikiz"] and s.hp[0] == s.hp[1], "iki nüsha")
	var hp: float = s.hp[0]
	s.hit(1, 5.0)
	s.hit(0, 3.0)
	_run(s, 0.02)
	t.check(is_equal_approx(s.hp[0], hp - 8.0) and is_equal_approx(s.hp[1], hp - 8.0), "ortak can: %.1f %.1f / %.1f" % [s.hp[0], s.hp[1], hp])
	s.hit(1, 1e6)
	_run(s, 0.05)
	t.check(s.count() == 0 and gone == [false, true], "birlikte ölür, ganimet bir kez: %s" % [gone])

func test_ozellik_golgeli() -> void:
	var s := _swarm(["golgeli"])
	t.check(Late.hidden(s, 0) and not Late.hidden(_swarm(["hizli"]), 0), "adı ve canı karartılır")

func test_ozellik_adlari() -> void:
	var s := _swarm(["buzlu", "hizli"])
	t.check(Traits.full_name(s, 0).contains(TranslationServer.translate("UI_TRAIT_BUZLU")) and Traits.full_name(s, 0).contains(TranslationServer.translate("UI_TRAIT_HIZLI")), Traits.full_name(s, 0))
