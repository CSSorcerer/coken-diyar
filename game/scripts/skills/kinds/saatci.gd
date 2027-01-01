extends RefCounted
## Saatçi'nin yetenek kuralları (GDD 18). Türler: `ibre` (`geri_doner` mermi: gider, döner, dönüşte yeniden vurur), `kur` (basılı tuttukça kurulan ana yay), `cark` (yatan dev çark), `durus` (duran an).
## Ek alanlar, hangi yetenekte yazılıysa orada işler: mermi_yavas (alanda düşman mermisinin hızı) · mermi_dondur (nova: yarıçapta mermi, çöken karo ve hortlayan darbe `etki.sersem` kadar durur; duran mermi sonra yere düşer)
## yanki (güçlenmede: her darbenin bu payı az sonra yeniden iner) · tekrar (işaret bitince aldığının bu payı yeniden iner) · bitince {tur: yavas_kendi} (bedeli) · bekleme_sifirla · kurma (1: `cagri_hasar` ve `cagri_adet` işler, 0: yalnız hasar)
## Geri sarma tamponu saatci_iz.gd'dedir.
const Past := preload("res://game/scripts/skills/kinds/saatci_iz.gd")
const ECHO_WAIT := 0.38 ## Gölge bu kadar geriden gelir.
const CATCH := 0.7 ## Dönen ibre bu yakınlıkta ele gelir.
const TURN := 0.06 ## Yolun bitmesine bu kadar saniye kala döner.
const HOME := 1.25 ## Dönüş hızının katı.
const WEAK := 0.3 ## Hiç kurulmadan bırakılan yayın gücü.

static func cast(w: RefCounted, id: String, s: Dictionary, from: Vector3, spot: Vector3, way: Vector3) -> void:
	match s["davranis"]:
		"kur":
			w.live.append({"tur": "kur", "id": id, "pos": from, "yon": way, "left": w.n(id, "kur_sn") + 0.35, "yas": 0.0, "guc": 0.0, "tik": 0.0, "yuva": w.book.slots.find(id)})
			if _mouse(w.live[-1]["yuva"]): # Kısa tık ilk kareden önce bırakılabilir.
				w.live[-1]["tuttu"] = true
			w._slow_hero(w.n(id, "agir", 0.5))
		"cark":
			if w.book.room and not w.book.room.is_solid(spot):
				spot = w.book.room.nearest_safe(spot)
			for e: Dictionary in w.live.duplicate():
				if e["id"] == id:
					w.live.erase(e)
					w.Live.close(w, e, "sokul")
			w.live.append({"tur": "cark", "id": id, "pos": spot, "left": w.n(id, "sure"), "yas": 0.0, "sonraki": 0.7, "vurus": 0})
			w.book.acted.emit("kur", spot, {"id": id, "sey": w.live[-1]})
		"geri":
			Past.take_back(w, id)

static func step(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> bool:
	match e["tur"]:
		"ibre":
			return _hand(w, e, delta, hero)
		"kur":
			return _wind(w, e, delta, hero)
		"cark":
			e["yas"] += delta
			e["sonraki"] -= delta
			if e["sonraki"] <= 0.0:
				e["sonraki"] += w.n(e["id"], "ara")
				e["vurus"] += 1
				var hits: int = w.strike(e["id"], e["pos"], w.book.reach(e["id"]), w.damage(e["id"], e))
				w.book.acted.emit("salinir", e["pos"], {"id": e["id"], "yari": w.book.reach(e["id"]), "vurulan": hits, "sey": e})
				w.book.landed.emit(e["pos"], w.book.reach(e["id"]) * 0.6, "koli")
		"durus":
			hold(w, e, delta)
	return true

static func close(w: RefCounted, e: Dictionary, why: String) -> void:
	match e["tur"]:
		"kur":
			w._slow_hero(-w.n(e["id"], "agir", 0.5))
			if why == "bit" or why == "birak":
				_release(w, e)
		"durus": # Zaman yetişir: havada kalan mermi yere düşer.
			var shots: Array = w.book.swarm.shots
			for k in range(shots.size() - 1, -1, -1):
				if shots[k].get("asili") == e["id"]:
					w.book.acted.emit("duser", shots[k]["pos"], {"id": e["id"]})
					shots.remove_at(k)

# --- Giden ve dönen ---

static func _hand(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> bool:
	if not e.has("donus"):
		if w.Live._bolt(w, e, delta) and e["left"] > maxf(TURN, delta): # Kare uzunsa menzil bir sonraki karede biter: şimdi dön.
			return true
		e["donus"] = true # Menzil ya da duvar: geri döner, herkese bir kez daha uğrar.
		e["left"] = 4.0
		e["vurulan"] = []
		e["delme"] = 99
		e.erase("patla")
		w.book.acted.emit("doner", e["pos"], {"id": e["id"]})
		return true
	var pace: float = w.n(e["id"], "hiz", 14.0) * HOME
	var gap := Vector3(hero.x - e["pos"].x, 0, hero.z - e["pos"].z)
	if gap.length() < CATCH:
		w.book.acted.emit("yakalar", e["pos"], {"id": e["id"]})
		return false
	e["vel"] = gap.normalized() * pace
	var free: Object = w.book.room
	w.book.room = null # Dönüş yolunda duvar aranmaz: ibre sahibini bilir.
	w.Live._bolt(w, e, delta)
	w.book.room = free
	return true

# --- Ana yay ---

## Sağ tık 1. yuvayı kullanır (player/mouse_control.gd); tuş atamasında yoktur, ayrıca bakılır.
static func _mouse(slot: int) -> bool:
	return slot == 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)

static func _held(slot: int) -> bool:
	return _mouse(slot) or slot >= 0 and InputMap.has_action("skill_%d" % (slot + 1)) and Input.is_action_pressed("skill_%d" % (slot + 1))

## Tuş bırakılınca (ya da yay dolunca) boşalır. Dokunmatik ve sınama tuşu tutmaz: orada kendiliğinden sonuna dek kurulur.
static func _wind(w: RefCounted, e: Dictionary, delta: float, hero: Vector3) -> bool:
	e["yas"] += delta
	e["pos"] = hero
	if w.book.aim != Vector3.INF:
		var want := Vector3(w.book.aim.x - hero.x, 0, w.book.aim.z - hero.z)
		if want.length() > 0.2:
			e["yon"] = (e["yon"] as Vector3).slerp(want.normalized(), minf(delta * 7.0, 1.0)).normalized()
	e["guc"] = clampf(e["yas"] / w.n(e["id"], "kur_sn"), 0.0, 1.0)
	e["tik"] -= delta
	if e["tik"] <= 0.0 and e["guc"] < 1.0:
		e["tik"] = lerpf(0.24, 0.10, e["guc"])
		w.book.acted.emit("kurar", hero, {"id": e["id"], "guc": e["guc"]})
	var down := _held(e["yuva"])
	if down:
		e["tuttu"] = true
	elif e.has("tuttu") and e["yas"] > 0.15:
		e["left"] = 0.0
		_release(w, e)
		e["bitti"] = true
		return false
	return true

static func _release(w: RefCounted, e: Dictionary) -> void:
	if e.has("bitti"):
		return
	var id: String = e["id"]
	var s: Dictionary = w.book.skills[id]["birak"]
	var hero: Vector3 = e["pos"]
	var way: Vector3 = e["yon"]
	var reach: float = w.book.stats.value("alan", float(s["uzunluk"]))
	var power: float = lerpf(WEAK, 1.0, e["guc"] * e["guc"])
	var long := 0.0
	while long < reach and not (w.book.room and w.book.room.is_blocked(hero + way * (long + 0.5))):
		long += 0.5
	var swarm: RefCounted = w.book.swarm
	for i in range(swarm.count() - 1, -1, -1):
		var to: Vector3 = swarm.pos[i] - hero
		var along := to.dot(way)
		if swarm.falling[i] <= 0.0 and along > -0.3 and along < long + 0.4 and Vector2(to.x - way.x * along, to.z - way.z * along).length() < float(s["genislik"]) * 0.5 + swarm.girth(i):
			w.touch(id, i, w.damage(id) * power, hero)
	w.book.acted.emit("bosalir", hero, {"id": id, "yon": way, "uzun": long, "guc": e["guc"]})
	w.book.landed.emit(hero + way * minf(long, 2.0), 1.6, "patlama")

# --- Yavaşlayan ve duran an ---

## Alanın ek huyu: içindeki düşman mermisi ağırlaşır, çöken karo da.
static func field(w: RefCounted, e: Dictionary, delta: float) -> void:
	if w.book.skills[e["id"]].has("mermi_yavas"):
		var pace: float = w.n(e["id"], "mermi_yavas")
		_stall(w, e["pos"], w.book.reach(e["id"]), delta * (1.0 - pace), "")
		_tiles(w, e["pos"], w.book.reach(e["id"]), delta * (1.0 - pace))

static func hold(w: RefCounted, e: Dictionary, delta: float) -> void:
	_stall(w, e["pos"], e["yari"], delta, e["id"])
	_tiles(w, e["pos"], e["yari"], delta)

static func _stall(w: RefCounted, at: Vector3, radius: float, back: float, name: String) -> void:
	for shot: Dictionary in w.book.swarm.shots:
		if Vector2(shot["pos"].x - at.x, shot["pos"].z - at.z).length() < radius:
			shot["pos"] -= shot["dir"] * float(shot["speed"]) * back
			shot["left"] += back
			if name != "":
				shot["asili"] = name

## Sarsılan ve düşen karonun saati geriye itilir; yerine oturan karoya dokunulmaz.
static func _tiles(w: RefCounted, at: Vector3, radius: float, back: float) -> void:
	if w.book.room == null or not "grid" in w.book.room:
		return
	var grid: RefCounted = w.book.room.grid
	for i: int in grid.active:
		if grid.state[i] in [grid.UYARI, grid.DUSUYOR] and w.book.room.tile_center(i).distance_to(at) < radius:
			grid.time_left[i] = minf(grid.time_left[i] + back, float(grid.cfg["uyari_sn" if grid.state[i] == grid.UYARI else "dusme_sn"]))

## Halka vuruşunun ardından (kinds.gd after_nova).
static func after_nova(w: RefCounted, id: String, from: Vector3) -> void:
	var s: Dictionary = w.book.skills[id]
	if s.has("mermi_dondur"):
		w.live.append({"tur": "durus", "id": id, "pos": from, "left": w.num(s["etki"]["sersem"], "sure", w.book.rank(id)) * (1.0 + w.book.stats.total("etki_sure")), "yari": w.book.reach(id)})

# --- Yankı, ikinci düşünce, bedel ---

## Her kare, motorla birlikte: geçmiş yazılır, yankılar ve ikinci düşünceler iner.
static func pulse(w: RefCounted, delta: float, hero: Vector3) -> void:
	if not w.has_meta("saatci"):
		w.set_meta("saatci", w.book.skills.values().any(func(s: Dictionary) -> bool: return s.has("geri_sar")))
		if w.get_meta("saatci"):
			w.set_meta("yanki", [])
			w.set_meta("dusunce", [])
			w.book.swarm.struck.connect(_heard.bind(w))
			w.book.acted.connect(_acted.bind(w))
	if not w.get_meta("saatci"):
		return
	Past.note(w, delta, hero)
	var swarm: RefCounted = w.book.swarm
	var echoes: Array = w.get_meta("yanki")
	for k in range(echoes.size() - 1, -1, -1):
		echoes[k]["left"] -= delta
		if echoes[k]["left"] <= 0.0:
			var blow: Dictionary = echoes.pop_at(k)
			_again(w, blow["kim"], blow["hasar"], blow["id"], "yanki")
	var marks: Array = w.get_meta("dusunce")
	for k in range(marks.size() - 1, -1, -1):
		var m: Dictionary = marks[k]
		var i: int = swarm.mind.find_custom(func(d: Dictionary) -> bool: return is_same(d, m["kim"]))
		m["left"] -= delta
		if i < 0:
			marks.remove_at(k)
		elif m["left"] <= 0.0:
			marks.remove_at(k)
			_again(w, m["kim"], maxf(m["can"] - swarm.hp[i], 0.0) * w.n(m["id"], "tekrar"), m["id"], "yeniden")

static func _again(w: RefCounted, who: Dictionary, amount: float, id: String, what: String) -> void:
	var swarm: RefCounted = w.book.swarm
	var i: int = swarm.mind.find_custom(func(d: Dictionary) -> bool: return is_same(d, who))
	if i < 0 or amount <= 0.0 or swarm.falling[i] > 0.0:
		return
	w.set_meta("sus", true) # Yankının yankısı olmaz. Darbe ilk inişinde dirençten geçmişti.
	w.book.acted.emit(what, swarm.pos[i], {"id": id, "hasar": amount})
	swarm.wound(i, amount)
	w.remove_meta("sus")

## Vuruş duyuldu; süreli hasar (yanık, kanama) canavarı parlatmaz, ondan ayrılır.
static func _heard(at: Vector3, amount: float, w: RefCounted) -> void:
	if w.has_meta("sus"):
		return
	for e: Dictionary in w.live:
		if e["tur"] == "guclen" and w.book.skills[e["id"]].has("yanki"):
			var swarm: RefCounted = w.book.swarm
			for i: int in swarm.count():
				if swarm.pos[i] == at and swarm.flash[i] >= 0.0999:
					w.get_meta("yanki").append({"left": ECHO_WAIT, "kim": swarm.mind[i], "hasar": amount * w.n(e["id"], "yanki"), "id": e["id"]})
					return

static func _acted(what: String, at: Vector3, data: Dictionary, w: RefCounted) -> void:
	var s: Dictionary = w.book.skills.get(data.get("id", ""), {})
	if what == "kullan" and s.has("tekrar"):
		var swarm: RefCounted = w.book.swarm
		for i: int in swarm.count():
			if swarm.fx[i].has("isaret") and swarm.pos[i].distance_to(data["yer"]) <= w.book.reach(data["id"]) + swarm.girth(i):
				w.get_meta("dusunce").append({"kim": swarm.mind[i], "can": swarm.hp[i], "left": swarm.fx[i]["isaret"]["left"], "id": data["id"]})
	elif what == "isinlan" and s.has("iz_etki"): # Atlanan saniye yerde kalır: üstüne basan ağırlaşır.
		w.Kinds.trail(w, data["id"], at)

## Güçlenme başlarken: geri gelen dakika.
static func arm(w: RefCounted, id: String) -> void:
	var s: Dictionary = w.book.skills[id]
	if s.has("bekleme_sifirla"):
		for other: String in w.book.cooldowns:
			if other != id:
				w.book.cooldowns[other] = 0.0
		w.book.vitals.mana = maxf(w.book.vitals.mana, 0.0) # Borç silinir.
		w.book.vitals.heal(w.book.vitals.max_hp * w.n(id, "can_geri"))

## Süre dolunca: ödünç alınan zaman geri ödenir.
static func pay(w: RefCounted, id: String) -> void:
	var price: Dictionary = w.book.skills[id]["bitince"]
	if w.book.player:
		w.book.player.afflict("yavas", float(price["guc"]), float(price["sure"]))
		w.book.acted.emit("oder", w.book.player.position, {"id": id})
