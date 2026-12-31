extends RefCounted
## Her canavarın hangi klipte ve karede olduğunu seçer. Yalnız görünüm; oyun kuralına dokunmaz.

const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")
const BLEND := 0.12 ## Klipler arası geçiş (sn).
const SHOT_LEAD := 0.5 ## Gözcü'nün patlatma anı, klibin başından (sn).
const LOOPS := ["idle", "run", "ready", "charge", "yer", "pervane", "circle", "stunned", "crawl", "rush", "wait", "stay", "daze", "bare", "bare_run", "jam"]
const HOLDS := ["hide", "freeze"] ## Karşılığı yoksa durulan klipler; ötekiler saldırıya döner.

## `d`: canavarın görünüm hafızası; ilk çağrıda dolar.
static func advance(d: Dictionary, s: RefCounted, i: int, delta: float, player_pos: Vector3) -> void:
	var clips: Dictionary = PoseBank.of(s.defs[s.kind[i]]["model"])["clips"]
	var at: Vector3 = s.pos[i]
	var to := player_pos - at
	var data: Dictionary = s.defs[s.kind[i]]
	if not d.has("clip"):
		d.merge({"clip": "idle", "t": randf() * 1.5, "from": 0.0, "mix": 1.0, "at": at, "speed": 0.0, "face": atan2(to.x, to.z) + (PI if s.mind[i].has("arkadan") else 0.0), "timer": s.timer[i]})
		if s.mind[i].has("klip"): # Kılıkta doğan, yerine oturmuş başlar.
			d.merge({"clip": fit(s.mind[i]["klip"], clips, data), "t": 9.0}, true)
	if d.get("dur", 0.0) > 0.0: # Vuruş donması: yalnız duruş bekler, oyun akar.
		d["dur"] -= delta
		d["at"] = at
		d["timer"] = s.timer[i]
		return
	var step := at - (d["at"] as Vector3)
	step.y = 0.0
	d["at"] = at
	if delta > 0.0:
		d["speed"] = lerpf(d["speed"], step.length() / delta, minf(delta * 12.0, 1.0))
	d["face"] = lerp_angle(d["face"], _facing(d, s, i, to, step), minf(delta * 10.0, 1.0))
	if s.fx[i].has("donma"): # Donan, olduğu karede kalır.
		return
	d["t"] += delta * (_pace(d, s, i) if d["clip"] in ["run", "crawl"] else 1.0)
	var wanted := fit(_wanted(d, s, i, to, clips), clips, data)
	d["timer"] = s.timer[i]
	var again: bool = s.mind[i].erase("klip_bas") and wanted == d["clip"] # Aynı klip baştan.
	if wanted != d["clip"] or again:
		d["from"] = row(d, clips)
		d["mix"] = 0.0
		d["clip"] = wanted
		d["t"] = 0.0
	if s.mind[i].has("klip_an"): # Pusuda tek karede durur.
		d["t"] = s.mind[i]["klip_an"]
	d["mix"] = minf(d["mix"] + delta / BLEND, 1.0)

## Türün kendi klibi (`model_klip`: yarım vardiyacı sürünür); modelde yoksa en yakını: saldırı ya da duruş.
static func fit(clip: String, clips: Dictionary, data: Dictionary) -> String:
	clip = data.get("model_klip", {}).get(clip, clip)
	if clips.has(clip):
		return clip
	return "attack" if clips.has("attack") and not clip in LOOPS and not clip in HOLDS else "idle"

static func _facing(d: Dictionary, s: RefCounted, i: int, to: Vector3, step: Vector3) -> float:
	if s.phase[i] > 0 and s.defs[s.kind[i]].has("hucum_hizi"):
		return atan2(s.aim[i].x, s.aim[i].z)
	if s.mind[i].has("yon"): # Hamlesinin yönüne kilitli.
		return atan2(s.mind[i]["yon"].x, s.mind[i]["yon"].z)
	if s.mind[i].has("arkadan"): # Arkadan bakınca bir meslektaş.
		return atan2(-to.x, -to.z)
	if s.awake[i]:
		return atan2(to.x, to.z)
	return atan2(step.x, step.z) if d["speed"] > 0.3 else float(d["face"])

## Adımlar gerçek hıza uysun, ayak kaymasın.
static func _pace(d: Dictionary, s: RefCounted, i: int) -> float:
	return clampf(d["speed"] / float(s.defs[s.kind[i]]["hiz"]), 0.5, 1.8)

static func _wanted(d: Dictionary, s: RefCounted, i: int, to: Vector3, clips: Dictionary) -> String:
	var data: Dictionary = s.defs[s.kind[i]]
	var busy: bool = not LOOPS.has(d["clip"]) and d["t"] < clips[d["clip"]]["length"]
	if s.falling[i] > 0.0:
		return "run"
	if s.mind[i].has("klip"): # Davranışın kendi klibi (act1.gd).
		return s.mind[i]["klip"]
	if s.fx[i].has("sersem") or s.fx[i].has("donma"):
		return "hit" if s.fx[i].has("donma") else ("stunned" if clips.has("stunned") else "idle")
	if data.get("beyin", "") == "hamle":
		if s.flash[i] > 0.0 and not busy and clips.has("hurt") and randf() < 0.08:
			return "hurt"
		return d["clip"] if busy else _stride(d)
	if data.has("evre_esikleri"):
		if not s.slams.is_empty() and float(s.slams[0]["left"]) > 0.4 and d["clip"] != "slam":
			return "slam"
		if s.timer[i] > d["timer"] + 0.5 and s.slams.is_empty():
			return "cast"
		return d["clip"] if busy else _stride(d)
	if data.has("hucum_hizi") and s.phase[i] > 0:
		return "ready" if s.phase[i] == 1 else "charge"
	if s.flash[i] > 0.0 and not (d["clip"] == "hit" and busy):
		if d["clip"] == "hit":
			d["t"] = 0.0
		return "hit"
	if busy:
		return d["clip"]
	if data.has("menzil"):
		if s.awake[i] and s.timer[i] > 0.0 and s.timer[i] <= SHOT_LEAD and to.length() <= float(data["menzil"]) * 1.1:
			return "attack"
	elif clips.has("attack") and to.length() < s.TOUCH + 0.4:
		if d["clip"] == "attack":
			d["t"] = 0.0
		return "attack"
	return _stride(d)

static func _stride(d: Dictionary) -> String:
	return "run" if d["speed"] > (0.25 if d["clip"] in ["run", "crawl"] else 0.5) else "idle"

## Poz dokusundaki satır; kesirli kısım iki kare arasıdır.
static func row(d: Dictionary, clips: Dictionary) -> float:
	var clip: Dictionary = clips[d["clip"]]
	var t: float = fmod(d["t"], clip["length"]) if LOOPS.has(d["clip"]) else minf(d["t"], clip["length"])
	return clip["row"] + t * PoseBank.FPS

## Gölgelendiricinin beklediği dörtlü: önceki satır, şimdiki satır, geçiş, göz ışığı.
static func custom(d: Dictionary, clips: Dictionary, glow := 1.0) -> Color:
	return Color(d["from"], row(d, clips), smoothstep(0.0, 1.0, d["mix"]), glow)

## Gövdedeki ışık yarası, tek sayıya sığar: derinlik (0-7) x 256 + geldiği yön (0-15) x 16 + sıcaklık (0-15). Gölgelendirici boya.gdshaderinc çözer.
static func wound(d: Dictionary) -> float:
	var deep: float = d.get("yara", 0.0)
	if deep <= 0.0:
		return 0.0
	var side := int(fposmod(d.get("yara_yon", 0.0), TAU) / TAU * 16.0) % 16
	return ceilf(deep * 7.0) * 256.0 + side * 16.0 + roundf(clampf(d.get("sicak", 0.0), 0.0, 1.0) * 15.0)
