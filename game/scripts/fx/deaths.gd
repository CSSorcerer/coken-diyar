extends RefCounted
## Canavar ölümü (GDD 15): her tür kendi gibi dağılır, parçaları kendi gövdesinden kesilir (remains.gd) ve yerde kalır.
## Parçaları yıkımın yöneticisi uçurur (wreck/debris.gd): seker, saplanır, boşluğa yuvarlanır, sınırı aşan eskisi batar.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Remains := preload("res://game/scripts/fx/remains.gd")
const Act1 := preload("res://game/scripts/fx/deaths_act1.gd")
const Act2 := preload("res://game/scripts/fx/deaths_act2.gd")
const Act3 := preload("res://game/scripts/fx/deaths_act3.gd")
const Act4 := preload("res://game/scripts/fx/deaths_act4.gd")
const Foreman := preload("res://game/scripts/fx/deaths_foreman.gd")
const Vellum := preload("res://game/scripts/fx/deaths_vellum.gd")
const Engine_ := preload("res://game/scripts/fx/deaths_engine.gd")
const Keeper := preload("res://game/scripts/fx/deaths_keeper.gd")
const StreetView := preload("res://game/scripts/enemies/stray_house_view.gd")
const House := preload("res://game/scripts/fx/deaths_house.gd")
const Act2View := preload("res://game/scripts/enemies/act2_view.gd")
const Act3View := preload("res://game/scripts/enemies/act3_view.gd")
const Act4View := preload("res://game/scripts/enemies/act4_view.gd")
const PackList := preload("res://game/scripts/core/pack_list.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const World := preload("res://game/scripts/core/world.gd")
var EYE: Color: ## Yolda kalmışın mührü; denemeler ilerledikçe altına döner.
	get: return World.eye()
const EMBER := Color(1.0, 0.45, 0.12)
const CRACK := 0.42 ## Tümsek'in kabuğu bu anda açılır (sn).

var s: Node3D
var _slots := {} ## "model:parça" -> yıkım havuzundaki sıra.
var _cooling: Array[Dictionary] = [] ## Rengi sönen parçalar: göz, fener.
var _boss := {} ## Bekçi'nin ölüm sahnesi.
var vellum := Vellum.new()
var foreman := Foreman.new()
var engine := Engine_.new() ## Ayıklama Makinesi: yaptıkları ve ölümü.
var deeds3 := Act3View.new() ## 3. bölüm canavarlarının yaptıkları.
var deeds4 := Act4View.new() ## 4. bölüm canavarlarının yaptıkları.
var street := StreetView.new() ## Adressiz Ev'nin yaptıkları.
var house := House.new()
var deeds := Act2View.new() ## 2. bölüm canavarlarının yaptıkları.

func start() -> void:
	s.main.swarm_view.swarm.removed.connect(_died)
	deeds.start(s)
	vellum.start(s)
	deeds3.start(s)
	deeds4.start(s)
	foreman.start(s)
	street.start(s)
	house.start(s)
	engine.start(s)
	_gather()

func enter() -> void:
	_cooling.clear()
	_boss.clear()
	vellum.clear()
	deeds.enter()
	foreman.clear()
	street.enter()
	house.clear()
	engine.enter()
	deeds3.enter()
	deeds4.enter()
	_gather()

## Kopan parçaların listesi: 1. perdenin canavarları hep, ileri perdelerinki yalnız kendi bölgesinde (paketi inmemiş olabilir).
func _gather() -> void:
	var swarm: RefCounted = s.main.swarm_view.swarm
	var models := {}
	for id: String in swarm.defs:
		if not PackList.is_late(swarm.defs[id]["model"]) or swarm.kind.has(id):
			models[swarm.defs[id]["model"]] = true
	var slots := {}
	var extra: Array[Mesh] = []
	for model: String in models:
		var cut := Remains.of(model)
		for part: String in cut:
			slots["%s:%s" % [model, part]] = extra.size()
			extra.append(cut[part]["ag"])
	if slots == _slots:
		return
	_slots = slots
	s.wreck.debris.extra = extra
	if s.wreck.alive:
		s.wreck.restock()

func tick(delta: float) -> void:
	deeds.tick(delta)
	vellum.tick(delta)
	deeds3.tick(delta)
	deeds4.tick(delta)
	foreman.tick(delta)
	street.tick(delta)
	house.tick(delta)
	engine.tick(delta)
	for n in range(_cooling.size() - 1, -1, -1):
		var c := _cooling[n]
		c["t"] += delta
		var t: float = clampf(c["t"] / c["life"], 0.0, 1.0)
		var debris: Node3D = s.wreck.debris
		var i: int = c["parca"]
		if debris.state[i] == debris.FREE or debris.kind[i] != c["tur"]:
			_cooling.remove_at(n)
			continue
		# Titreyerek söner; son anda bir kez parlar.
		var power := (1.0 - t) * (0.75 + 0.25 * sin(c["t"] * 23.0)) + (0.8 if t > 0.86 and t < 0.92 else 0.0)
		debris.tint(i, Color(Color.WHITE * maxf(power, 0.04), 1.0))
		if t >= 1.0:
			s.sprites.fly(Sprites.MIST, Sprites.FACE, debris.pos[i] + Vector3(0, 0.2, 0), Vector3(0.1, 0.7, 0), 1.2, 0.2, 0.7, Color(0.4, 0.6, 0.58, 0.4), 0.0, 0.0, 0.6)
			s.say("goz_soner")
			_cooling.remove_at(n)
	if not _boss.is_empty():
		Keeper.run(self, delta)

func _died(at: Vector3, data: Dictionary, fell: bool) -> void:
	var body: String = s.parts["hits"].body_of(data["id"])
	if fell: # Boşluğa düşen: aşağıdan gözünün ışığı son kez görünür.
		s.sprites.fly(Sprites.GHOST, Sprites.FACE, at + Vector3(0, -1.0, 0), Vector3(0, 1.6, 0), 0.9, 0.7, 0.3, Color(EYE, 0.6), 1.0)
		s.puff(at + Vector3(0, -0.3, 0), 3, 0.9, 0.4)
		return
	var d: Dictionary = data["look"]
	if not d.has("size") or not s.seen(at, 17.0 if not data.has("evre_esikleri") else 40.0):
		return
	d["sicak"] = 1.0
	d["yara"] = 1.0
	d["dur"] = 0.0
	s.say("olum_" + body)
	match body:
		"kabuk":
			d["sakla"] = CRACK
			d["kor"] = CRACK * 1.4
			_leak(at, d["size"])
			s.later(CRACK, _shell_opens.bind(at, d))
		"kefen":
			d["basik"] = 1.0
			d["kor"] = 0.12 # Göz artık ayrı parçadır.
			_shroud(at, d)
		"plaka":
			d["kor"] = 4.5
			_plates(at, d)
		"toprak": # Toprak onu geri ister: gözü söner, üstüne kendi mezarı kapanır.
			d["kor"] = 0.7
			Act1.returned(s, at, d["size"])
		"yas":
			d["kor"] = 0.4
			Act1.mourner(s, at, d["size"])
		"kagit":
			d["kor"] = 0.2
			Act1.moths(s, at)
		"mezar":
			d["yavas"] = 0.42
			d["kor"] = 5.2
			_boss = {"t": 0.0, "at": at, "d": d, "sira": 0}
		"kitap":
			vellum.begin(at, d)
		"asansor":
			foreman.begin(at, d)
		"ev":
			house.begin(at, d)
		"makine":
			engine.begin(at, d)
		_:
			Act4.kit(body).died(self, body, at, d)
	if d.has("kor"):
		d["kor"] *= World.linger() # Varmaya yakın olan daha uzun parlar (GDD 19).

## Parçayı gövdedeki yerinden koparır; havuz numarası döner.
func shed(d: Dictionary, part: String, at: Vector3, power: float, up: float, sticks := false, offset := Vector3.ZERO, spun := 0.0) -> int:
	var model: String = s.main.swarm_view.swarm.defs[d["id"]]["model"]
	if not s.wreck.alive or not _slots.has("%s:%s" % [model, part]):
		return -1
	var middle: Vector3 = Remains.of(model)[part]["orta"]
	var turn := Basis(Vector3.UP, d["face"] + spun)
	var from: Vector3 = at + turn * ((middle + offset) * float(d["size"]))
	var way := (turn * Vector3(middle.x + offset.x, 0, middle.z + offset.z)).normalized() + (d.get("itme", Vector3.ZERO) as Vector3)
	way += Vector3(s.rng.randf_range(-0.4, 0.4), 0, s.rng.randf_range(-0.4, 0.4))
	return s.wreck.debris.throw(_slots["%s:%s" % [model, part]], from, way * power + Vector3(0, up, 0), d["size"], d["tint"], sticks, d["face"] + spun)

func _cool(i: int, life: float) -> void:
	if i >= 0:
		_cooling.append({"parca": i, "tur": s.wreck.debris.kind[i], "t": 0.0, "life": life})

# --- Tümsek: çatlaklardan ışık sızar, kabuk açılır, dikenler saplanır, içindeki ışık kaçar ---

func _leak(at: Vector3, size: float) -> void:
	for n in 4:
		s.later(n * 0.09, func() -> void:
			s.sprites.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.5 * size, 0), 2, 2.6, 0.4, 0.4, Color(EYE, 1.0), 1.0, 1.0))
	s.flash(at + Vector3(0, 0.6, 0), EYE, 1.6, 0.6, 3.5)

func _shell_opens(at: Vector3, d: Dictionary) -> void:
	var out: Sprites = s.sprites
	var size: float = d["size"]
	shed(d, "kabuk", at, 1.9, 2.4)
	shed(d, "kabuk", at, 1.9, 2.4, false, Vector3.ZERO, PI) # Öbür yarısı
	shed(d, "yuz", at, 1.6, 1.8)
	for n in [2, 4, 6][Settings.quality()]:
		var side := Vector3(cos(n * 1.9), 0.0, sin(n * 1.9)) * 0.3
		shed(d, "diken", at, s.rng.randf_range(2.4, 4.6), s.rng.randf_range(3.6, 6.0), true, side)
	# Kaçan ışık: kabuğun içindeki yakıt değil, birinin yarım kalmış nefesi gibi yükselir ve süzülür.
	out.fly(Sprites.GHOST, Sprites.FACE, at + Vector3(0, 0.5, 0), Vector3(s.rng.randf_range(-0.3, 0.3), 2.4, 0), 1.7, 0.7 * size, 1.5 * size, Color(EYE, 0.95), 1.0, 0.0, 1.1, s.rng.randf_range(-0.5, 0.5), 0.0)
	out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 0.45, 0), Vector3.ZERO, 0.2, 0.8, 2.0 * size, Color(EYE, 0.9), 1.0)
	out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.4, 0), 4, 3.8, 5.0, 0.2, Color(0.4, 0.28, 0.3), 0.0, 14.0)
	out.burst(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 0.5, 0), 5, 1.2, 1.5, 0.2, Color(EYE, 0.9), 1.0, -0.8)
	out.mark(Sprites.CRACK, at, 1.3 * size, 2.2, Color(EYE, 0.6), s.rng.randf() * TAU, 1.0)
	out.mark(Sprites.MIST, at, 1.5 * size, 11.0, Color(0.02, 0.05, 0.04, 0.7), s.rng.randf() * TAU)
	s.flash(at + Vector3(0, 0.7, 0), EYE, 3.0, 0.5, 4.5)
	s.say("kabuk_catlar")

# --- Gözcü: kefen boşalır, göz düşer, yuvarlanır ve söner ---

func _shroud(at: Vector3, d: Dictionary) -> void:
	var out: Sprites = s.sprites
	var size: float = d["size"]
	_cool(shed(d, "goz", at, 1.5, 2.6), 3.4)
	if Settings.quality() > 0:
		shed(d, "el", at, 1.8, 1.6)
	for n in 14: # Kefen içindeki soğuk çıktıkça çöker.
		s.later(0.25 + n * 0.045, func() -> void: d["basik"] = lerpf(1.0, 0.34, (n + 1) / 14.0))
	for n in 3:
		s.later(0.12 + n * 0.16, func() -> void:
			s.puff(at + Vector3(0, (1.6 - n * 0.4) * size, 0), 2, 0.5, 0.4, Color(0.42, 0.78, 0.7), Vector3(0, 0.6, 0)))
	out.fly(Sprites.SOUL, Sprites.FACE, at + Vector3(0, 1.5 * size, 0), Vector3(0, 1.1, 0), 1.6, 0.8, 1.3, Color(0.5, 1.0, 0.85, 0.5), 1.0, 0.0, 0.7, 0.0, 0.0)
	out.burst(Sprites.CLOTH, Sprites.TUMBLE, at + Vector3(0, size, 0), 4, 2.2, 6.0, 0.34, Color.WHITE, 0.0, 3.0, Vector3.ZERO, 2.0)
	out.mark(Sprites.FROST, at, 2.0 * size, 7.0, Color(0.4, 0.85, 0.8, 0.45), s.rng.randf() * TAU, 1.0, 1.25)

# --- Toslayan: sırt plakaları patlar, korlar ağır ağır soğur ---

func _plates(at: Vector3, d: Dictionary) -> void:
	var out: Sprites = s.sprites
	var size: float = d["size"]
	var high := at + Vector3(0, 0.8 * size, 0)
	shed(d, "plaka", at, 2.6, 3.6)
	s.later(0.12, func() -> void: shed(d, "plaka", at, 2.4, 3.2, false, Vector3.ZERO, PI))
	if Settings.quality() > 0:
		shed(d, "kuyruk", at, 2.0, 2.0)
	out.burst(Sprites.SPARK, Sprites.STREAK, high, 8, 5.4, 0.8, 0.36, Color(EMBER, 1.0), 1.0, 12.0)
	s.flash(high, EMBER, 3.4, 0.5, 5.0)
	if s.wreck.alive:
		s.wreck.debris.scatter(high, 7, 4.0, Vector3.ZERO, 0.9)
		s.wreck.puffs.dust(at, 4, 1.2, Vector3.ZERO, 0.45)
	s.later(0.55, func() -> void: # Gövde yere iner.
		s.puff(at, 5, 1.3, 0.45)
		s.shaken.emit(0.1)
		s.say("plaka_duser")
		out.mark(Sprites.CRACK, at, 1.9 * size, 10.0, Color(0.0, 0.0, 0.0, 0.7), s.rng.randf() * TAU)
		if s.wreck.alive:
			s.wreck.debris.rattle(s.wreck.debris._index(at)))
	for n in 7: # Soğuyan damarlardan duman ve son kıvılcımlar.
		s.later(0.8 + n * 0.5, func() -> void:
			out.fly(Sprites.MIST_B, Sprites.FACE, at + Vector3(s.rng.randf_range(-0.4, 0.4), 0.5, 0), Vector3(0.1, 0.7, 0), 1.5, 0.25, 0.9, Color(0.35, 0.3, 0.32, 0.4), 0.0, 0.0, 0.5, 0.3)
			out.burst(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 0.5, 0), 1, 1.0, 0.8, 0.14, Color(EMBER, 1.0 - n * 0.12), 1.0, 3.0))
