extends RefCounted
## Saatçi'nin zamanı bozmadığı yerler: ağır alan boss'ta ve çöken karoda, geri sarma boss dövüşünde, duran anda bölge değişimi, borçluyken ve hızlıyken kayıt.

const Base := preload("res://tests/bolum_saatci.gd")
const STEP := 1.0 / 60.0

var t: SceneTree
var base: RefCounted

func _world(id: String, rank := 1) -> Array:
	base = Base.new()
	base.t = t
	return base._world(id, rank)

func _room(w: Array) -> Node3D:
	var room: Node3D = load("res://game/scripts/map/tile_room.gd").new()
	room.build(t._field(15), JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["karo"], 5.0, 3)
	w[1].room = room
	return room

func _done(w: Array, room: Node3D) -> void:
	w[1].room = w[0].ground
	room.free()
	base._end(w)

func test_agir_alan_karoyu_sonsuza_dek_tutmaz() -> void:
	var w := _world("SKL_221", 10)
	var room := _room(w)
	var at: Vector3 = room.tile_center(room.tile_at(Vector3(2.5, 0, 0)))
	var i: int = room.tile_at(at)
	var took: Array = []
	for slow: bool in [false, true]:
		room.crack(at, 0.5)
		if slow:
			w[1].aim = at
			t.check(w[1].use(0, Vector3.ZERO, Vector3.RIGHT), "alan kurulmalı")
		var time := 0.0
		while time < 20.0 and room.grid.state[i] == room.grid.UYARI:
			time += STEP
			room.grid.tick(STEP)
			w[1].tick(STEP, w[2].position)
		took.append(time)
		while room.grid.state[i] != room.grid.SAGLAM and time < 200.0:
			time += STEP
			room.grid.tick(STEP)
			w[1].tick(STEP, w[2].position)
		w[1].engine.clear()
	t.check(took[1] > took[0] * 1.5 and took[1] < 8.0, "karo ağırlaşır ama düşer: %s" % str(took))
	_done(w, room)

func test_agir_alan_ve_bossla() -> void:
	var w := _world("SKL_221", 1)
	w[0].spawn("BOS_001", Vector3(3, 0, 0), 0.0)
	base._dummy(w[0], Vector3(3, 0, 1))
	w[1].aim = Vector3(3, 0, 0)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	base._run(w, 0.1)
	var boss: float = w[0].fx[0].get("yavas", {}).get("guc", 0.0)
	var plain: float = w[0].fx[1].get("yavas", {}).get("guc", 0.0)
	t.check(plain > 0.0 and boss <= plain, "boss sıradan canavardan çok yavaşlamaz: %f / %f" % [boss, plain])
	w[0].wound(0, w[0].hp[0] + 1.0) # Alan sürerken ölür: ardında asılı bir şey kalmaz.
	base._run(w, 12.0)
	t.check(w[1].engine.live.is_empty(), "alan süresinde biter")
	base._end(w)

func test_duran_anda_boss_olur() -> void:
	var w := _world("SKL_227", 1)
	w[1].raise("SKL_243", 1)
	w[1].slots[1] = "SKL_243"
	w[0].spawn("BOS_001", Vector3(3, 0, 0), 0.0)
	w[1].vitals.mana = 200.0
	w[1].aim = Vector3(3, 0, 0)
	w[1].use(1, Vector3.ZERO, Vector3.RIGHT)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	var fell := [0]
	w[0].removed.connect(func(_at: Vector3, _d: Dictionary, _f: bool) -> void: fell[0] += 1)
	w[0].wound(0, w[0].hp[0] + 1.0)
	base._run(w, 6.0)
	t.check(fell[0] == 1 and w[0].count() == 0 and w[1].engine.live.is_empty(), "duran anda ölen boss bir kez ölür: %d" % fell[0])
	base._end(w)

func test_geri_al_bossun_canina_dokunmaz() -> void:
	var w := _world("SKL_241", 1)
	var room := _room(w)
	w[0].spawn("BOS_001", Vector3(4, 0, 0), 0.0)
	var h: RefCounted = w[2].health
	h.setup(100.0)
	for k in 200:
		w[1].tick(STEP, w[2].position)
	w[0].wound(0, 500.0)
	var left: float = w[0].hp[0]
	h.hp = 30.0
	room.crack(w[2].position, 0.5) # Durduğu yer de çöküyor.
	for k in 240:
		room.grid.tick(STEP)
	w[1].use(0, w[2].position, Vector3.RIGHT)
	t.check(w[0].hp[0] <= left, "boss'un canı geri gelmez")
	t.check(room.is_solid(w[2].position) and is_equal_approx(h.hp, 65.0), "sağlam yere döner, canı yarım gelir: %s %f" % [str(w[2].position), h.hp])
	w[1].cooldowns.clear()
	w[1].vitals.mana = 60.0
	w[1].use(0, w[2].position, Vector3.RIGHT)
	t.check(is_equal_approx(h.hp, 65.0), "arka arkaya sarılınca aynı can ikinci kez gelmez: %f" % h.hp)
	_done(w, room)

func test_duran_anda_bolge_degisir() -> void: # Yeni haritada ne duruş, ne hız, ne asılı mermi sürer.
	var w := _world("SKL_227", 1)
	w[1].raise("SKL_226", 1)
	w[1].slots[1] = "SKL_226"
	w[1].vitals.mana = 200.0
	w[1].use(1, Vector3.ZERO, Vector3.RIGHT)
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	base._run(w, 0.2)
	w[1].clear()
	var room := _room(w)
	var at: Vector3 = room.tile_center(room.tile_at(Vector3(2.5, 0, 0)))
	room.crack(at, 0.5)
	for k in 300:
		room.grid.tick(STEP)
		w[1].tick(STEP, w[2].position)
	t.check(room.grid.state[room.tile_at(at)] != room.grid.UYARI, "yeni bölgenin karosu düşer")
	t.check(absf(w[1].stats.total("hiz")) < 0.001 and absf(w[2].haste) < 0.001, "ödünç hız kalmaz: %f %f" % [w[1].stats.total("hiz"), w[2].haste])
	_done(w, room)

func test_borcluyken_kayit() -> void:
	var w := _world("SKL_226", 1)
	var save: GDScript = load("res://game/scripts/core/save.gd")
	var bag: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	var plain := JSON.stringify(save.snapshot(w[1].hero, bag, w[1], "t"))
	w[1].use(0, Vector3.ZERO, Vector3.RIGHT)
	w[1].vitals.mana = -22.0
	base._run(w, 0.5)
	t.check(JSON.stringify(save.snapshot(w[1].hero, bag, w[1], "t")) == plain, "borç ve ödünç hız kayda girmez")
	var again: RefCounted = t._book(Base.CLOCK)
	again.hero.base = base.kit.db.get_data(Base.CLOCK)
	save.apply(JSON.parse_string(plain), again.hero, bag, again)
	t.check(again.vitals.mana >= 0.0 and absf(again.stats.total("hiz")) < 0.001 and again.ranks == w[1].ranks, "açılan kayıt borçsuz başlar")
	base._end(w)
