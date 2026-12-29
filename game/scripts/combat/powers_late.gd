extends RefCounted
## 2., 3. ve 4. perdenin benzersizlerinin özel güçleri (GDD 17, T-F15): fısıltı, spor adımı, okur lambası, on ikinci yuva, yirmi dördüncü lamba,
## onuncu vuruş, sıcak çorba, düdük, on üçüncü emir, su perdesi, çeyrek kala, kara zarf. powers.gd'nin yanında durur; aynı `active` sözlüğünü okur.
## Geçici artışlar `stats.brief`e ödünç yazılır, güç gidince geri alınır.

signal whispered(at: Vector3, line: int)
signal parted(at: Vector3) ## Su perdesi bir mermiyi yana itti.
signal chimed ## Çeyrek kala: sıradaki yetenek beklemesiz.
signal grown(steps: int) ## Kara zarf bir satır daha doldu.

const LINES := 8 ## UI_WHISPER_n
const HEALTH := 0.5 ## Kara zarf canı en çok bu kadar kısar.

var p: RefCounted ## powers.gd
var wake_health := Callable() ## Azami can değişti (hero.refresh).
var ready_skill := false
var _clock := false ## Çeyrek kala takılı mı; takılınca sayım baştan başlar.
var steps := 0 ## Kara zarfın satırları.
var _lent := {}
var _kills := 0
var _skill_wait := 0.0
var _water_wait := 0.0
var _look := 0.0

func _num(kind: String, key: String) -> float:
	return float(p.active.get(kind, {}).get(key, 0.0))

## Geçici artış: aynı stata ikinci kez yazmak eskisinin yerine geçer.
func lend(what: String, stat: String, amount: float) -> void:
	var key := what + ":" + stat
	var old: float = _lent.get(key, 0.0)
	if is_equal_approx(old, amount):
		return
	p.stats.brief[stat] = float(p.stats.brief.get(stat, 0.0)) + amount - old
	_lent[key] = amount

## Silah darbesine eklenen pay ve çarpan. `i`: vurulan canavar; bilinmiyorsa -1.
func more(i: int) -> float:
	return _num("emir", "hasar") if i >= 0 and p.has("emir") and p.swarm.fx[i].has("isaret") else 0.0

func times(shot: Dictionary) -> float:
	var every := int(_num("onuncu", "her"))
	return _num("onuncu", "kat") if every > 0 and int(shot.get("sira", 0)) % every == every - 1 else 1.0

## Kuşanılan değişince: sürekli olanlar yazılır.
func refresh() -> void:
	lend("okur", "mektup_sonmez", 1.0 if p.has("okur_lamba") else 0.0)
	lend("corba", "ayaz_yok", 1.0 if p.has("sicak_corba") else 0.0)
	lend("yirmi", "gorus", _num("yirmi_dort", "oran"))
	lend("duduk", "nara", _num("duduk", "oran"))
	if not p.has("kara_zarf"):
		steps = 0
		_kills = 0
	_letter()
	if p.has("ceyrek_kala") != _clock:
		_clock = not _clock
		ready_skill = false
		_skill_wait = _num("ceyrek_kala", "her")

func _letter() -> void:
	lend("zarf", "hasar", steps * _num("kara_zarf", "basamak"))
	var less := -minf(steps * _num("kara_zarf", "can"), HEALTH)
	if not is_equal_approx(_lent.get("zarf:can", 0.0), less):
		lend("zarf", "can", less)
		if wake_health.is_valid():
			wake_health.call()

func on_kill(at: Vector3) -> void:
	if p.has("fisilti") and p.rng.randf() < _num("fisilti", "sans"):
		p.vitals.mana = minf(p.vitals.mana + _num("fisilti", "mana"), p.vitals.max_mana)
		whispered.emit(at, p.rng.randi_range(1, LINES))
	if p.has("kara_zarf") and steps < int(_num("kara_zarf", "en_cok")):
		_kills += 1
		if _kills >= int(_num("kara_zarf", "her")):
			_kills = 0
			steps += 1
			_letter()
			grown.emit(steps)

## Yetenek kullanıldı: çeyrek dolmuşsa beklemesi silinir.
func on_cast(cooldowns: Dictionary, id: String) -> void:
	if ready_skill:
		ready_skill = false
		_skill_wait = _num("ceyrek_kala", "her")
		cooldowns[id] = 0.0

## Yeni bölge: zarf baştan okunur.
func clear() -> void:
	steps = 0
	_kills = 0
	_letter()

func tick(delta: float, at: Vector3) -> void:
	if p.has("su_perdesi"):
		_water_wait -= delta
		if _water_wait <= 0.0:
			_part(at)
	if p.has("ceyrek_kala") and not ready_skill:
		_skill_wait -= delta
		if _skill_wait <= 0.0:
			ready_skill = true
			chimed.emit()
	_look -= delta
	if _look > 0.0:
		return
	_look = 0.25
	lend("spor", "hiz", _num("spor_adimi", "hiz") if p.has("spor_adimi") and in_spores(at) else 0.0)
	var lit: bool = p.swarm.world != null and not (p.swarm.world.light_near(at, 5.0) as Dictionary).is_empty()
	lend("okur", "hasar", _num("okur_lamba", "hasar") if p.has("okur_lamba") and lit else 0.0)
	lend("yirmi", "hasar", _num("yirmi_dort", "hasar") if p.has("yirmi_dort") and not lit else 0.0)

## Yaklaşan ilk mermiyi yana iter: su perdesi bir kez kapanır, sonra dolar.
func _part(at: Vector3) -> void:
	for shot: Dictionary in p.swarm.shots:
		var gap := Vector3(at.x - shot["pos"].x, 0, at.z - shot["pos"].z)
		if gap.length() <= _num("su_perdesi", "yaricap") and gap.dot(shot["dir"]) > 0.0:
			var side: Vector3 = (shot["dir"] as Vector3).cross(Vector3.UP).normalized()
			shot["dir"] = side if side.dot(gap) < 0.0 else -side
			_water_wait = _num("su_perdesi", "bekleme")
			parted.emit(shot["pos"])
			return

func in_spores(at: Vector3) -> bool:
	for c: Dictionary in p.swarm.clouds:
		if Vector2(c["pos"].x - at.x, c["pos"].z - at.z).length() <= float(c["yari"]):
			return true
	return p.swarm.land != null and p.swarm.land.affects(at).has("spor")
