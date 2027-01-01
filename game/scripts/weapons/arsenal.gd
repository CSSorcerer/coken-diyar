extends RefCounted
## Saldırı düğmesi basılıyken silah vurur. Davranış silah verisindeki `tur` ile seçilir.

const Stats := preload("res://game/scripts/player/stats.gd")
const Swings := preload("res://game/scripts/weapons/swings.gd")
const HIT_RADIUS := 0.65
const HEIGHT := 0.8

var stats := Stats.new()
var swarm: RefCounted
var defs := {} ## Silah kimliği -> veri.
var levels := {} ## Silah kimliği -> seviye.
var shots: Array[Dictionary] = []
var aim := Vector3.INF ## Farenin gösterdiği yer; INF ise en yakına.
var fired := 0
var props: Object ## Kırılabilir süsler (wreck/breakables.gd); mermi onları kırıp geçer.
var strike := Callable() ## (sıra, mermi): darbeyi kurallarıyla vurur (combat/blows.gd); yoksa düz hasar.
var swings := Swings.new() ## Yakın dövüş (`savurma`).
var _cooldowns := {}

func give(id: String) -> void:
	levels[id] = mini(int(levels.get(id, 0)) + 1, max_level(id))

## Tek silah kuşanır (kahramanın silahı değişince).
func wield(id: String) -> void:
	if not levels.has(id):
		levels = {id: 1}

func max_level(id: String) -> int:
	return (defs[id].get("seviyeler", []) as Array).size() + 1

## Seviye satırları sırayla temel veriye uygulanır.
func weapon(id: String) -> Dictionary:
	var out: Dictionary = (defs[id] as Dictionary).duplicate()
	for i in int(levels.get(id, 1)) - 1:
		out.merge(defs[id]["seviyeler"][i], true)
	return out

## `facing` verilirse hedef yokken o yöne atılır. Ateş edilen yönü döndürür.
func tick(delta: float, from: Vector3, attacking := true, facing := Vector3.ZERO) -> Vector3:
	var aimed := Vector3.ZERO
	for id: String in levels:
		var w := weapon(id)
		_cooldowns[id] = maxf(float(_cooldowns.get(id, 0.0)) - delta, -delta) # Karenin artanı sonraki vuruştan düşer: atış hızı kare hızına bağlı değildir.
		if attacking and _cooldowns[id] <= 0.0 and w.get("tur", "") == "savurma":
			_cooldowns[id] += stats.value("bekleme", w["bekleme"])
			aimed = swings.begin(w, self, from, facing, _cooldowns[id])
			fired += 1
			continue
		if not attacking or _cooldowns[id] > 0.0 or not w.get("tur", "") in ["mermi", "yelpaze"]:
			continue
		var direction := _shoot(w, from, facing)
		if direction != Vector3.ZERO:
			aimed = direction
			fired += 1
			_cooldowns[id] += stats.value("bekleme", w["bekleme"])
	swings.tick(delta, self, from)
	_move_shots(delta, from)
	return aimed

## Hedefe bu mesafeden vurulur.
func reach() -> float:
	for id: String in levels:
		return stats.value("alan", weapon(id)["menzil"])
	return 0.0

## En yakın hedeflere birer mermi; hedef azsa hepsi en yakınlara döner.
func _shoot(w: Dictionary, from: Vector3, facing: Vector3) -> Vector3:
	var targets: Array[Vector3] = swarm.nearest(from, stats.value("alan", w["menzil"]), int(w["adet"]))
	if aim != Vector3.INF and Vector2(aim.x - from.x, aim.z - from.z).length() > 0.1:
		targets = [aim]
	if targets.is_empty():
		if facing == Vector3.ZERO:
			return Vector3.ZERO
		targets = [from + facing]
	var first := targets[0] - from
	first.y = 0.0
	if first.length() < 0.05: # Hedefin tam üstünde: yönsüz atış bekleme süresini atlatmasın.
		first = facing if facing != Vector3.ZERO else Vector3.BACK
		targets[0] = from + first
	var spread := deg_to_rad(float(w.get("aci", 0.0))) if w["tur"] == "yelpaze" else 0.0
	var count := int(w["adet"]) + int(stats.total("mermi_adet"))
	for n in count:
		var to := targets[n % targets.size()] - from
		to.y = 0.0
		# Aynı hedefe gidenler hafif yelpaze olur.
		var dir := to.normalized().rotated(Vector3.UP, 0.15 * (n / targets.size()))
		if spread > 0.0: # Yelpaze: hepsi tek yöne, eşit aralıkla.
			dir = first.normalized().rotated(Vector3.UP, spread * ((n + 0.5) / count - 0.5))
		shots.append({
			"pos": from + Vector3(0, HEIGHT, 0),
			"vel": dir * float(w["mermi_hizi"]),
			"damage": damage(w) * float(w.get("pay", 1.0)), "sira": fired, "delme": int(stats.total("delme")) + (99 if w.get("deler", false) else 0),
			"left": stats.value("alan", w["menzil"]) * 1.3 / float(w["mermi_hizi"]), "etki": w.get("etki", {}), "geri": w.get("geri_doner", false),
		})
	return first.normalized()

## Silah hasarı: (taban + eşyanın düz hasarı) x artışlar.
func damage(w: Dictionary) -> float:
	return stats.value("hasar", float(w["hasar"]) + stats.total("silah_hasari"))

## `geri` (sarkaç): menzilin sonunda döner, dönüşte herkese bir kez daha değer, ele gelince biter.
func _move_shots(delta: float, hand: Vector3) -> void:
	var i := shots.size() - 1
	while i >= 0:
		var s := shots[i]
		s["pos"] += s["vel"] * delta
		s["left"] -= delta
		if s.has("donus"):
			var home := Vector3(hand.x - s["pos"].x, 0, hand.z - s["pos"].z)
			s["vel"] = home.normalized() * (s["vel"] as Vector3).length()
			s["left"] = 0.0 if home.length() < 0.7 else s["left"]
		elif s.get("geri", false) and s["left"] <= 0.0:
			s.merge({"donus": true, "left": 3.0, "delinen": []}, true)
		var target: int = swarm.first_within(s["pos"], HIT_RADIUS)
		# Delen mermi aynı canavara iki kez vurmaz.
		if target >= 0 and (s.get("delinen", []) as Array).any(func(d: Dictionary) -> bool: return is_same(d, swarm.look[target])):
			target = -1
		if target >= 0 and swarm.Late.returns(swarm, target, s["vel"]): # Ayna açık: mermi göndericisine döner.
			s["left"] = 0.0
			target = -1
		if target >= 0:
			if s.get("delme", 0) > 0:
				s["delme"] -= 1
				s["delinen"] = s.get("delinen", []) + [swarm.look[target]]
			else:
				s["left"] = 0.0
			if strike.is_valid():
				strike.call(target, s)
			else:
				swarm.hit(target, s["damage"])
		if props:
			props.bolt(s)
		if s["left"] <= 0.0:
			shots.remove_at(i)
		i -= 1
