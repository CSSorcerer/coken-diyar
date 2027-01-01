extends Node
## Ses (GDD 09). Olay adıyla çalar: Audio.event("karo_duser", yer). Hangi olay hangi sesi, ne güçte, ne uzaklıkta
## çalar data/ses_olaylari.json'da yazılıdır. Audio.play("SFX_001") kimlikle, yersiz çalar (eski çağrılar).

const Settings := preload("res://game/scripts/core/settings.gd")
const Music := preload("res://game/scripts/core/music.gd")
const Ambience := preload("res://game/scripts/core/ambience.gd")
const Data := preload("res://game/scripts/core/db.gd")
const WebSound := preload("res://game/scripts/core/web_sound.gd")

const RULES := "res://data/ses_olaylari.json"
const GAP_MS := 60 ## Aynı ses en sık bu aralıkla.
const VOICES := 24
const NEAR := 3.0 ## Bu yakınlıkta ses tam güçte.
const SIDE := 13.0 ## Ekranın kenarı: ses tam o yandan gelir (m).
const CENTER_DB := 3.0 ## 2B çalar ortadaki sesi 6 dB kısar; yarısı kalabalık anlara pay kalır (tarayıcıda sınırlayıcı yok).

var rules := {} ## Olay adı -> kural.
var config := {} ## Dosyanın tamamı: bölgeler, canavarlar.
var region := {} ## Şimdiki bölgenin yankısı, yatağı, müziği.
var region_name := ""
var listener: Node3D ## Kahraman: uzaklık ve yön ona göredir.
var music_box := Music.new()
var ambience := Ambience.new()
var web := OS.has_feature("web")
var playback := AudioServer.PLAYBACK_TYPE_DEFAULT ## Webde örnek; ölçüm sessiz çıkarsa akış (web_sound.gd).
var heard := {} ## Olay adı -> kaç kez çaldı (sınama ve ölçüm).

var _voices: Array[AudioStreamPlayer2D] = []
var _tags: Array[Dictionary] = [] ## Her çaların işi: {"ad", "onem", "son"}.
var _streams := {} ## Dosya yolu -> ses.
var _files := {} ## Ses kimliği -> dosya yolları.
var _gain := {} ## Dosya yolu -> düzey düzeltmesi (dB).
var _turn := {} ## Ses kimliği -> son çalınan çeşit.
var _last := {} ## Kimlik ya da olay -> son an (ms).
var _later: Array[Dictionary] = [] ## Bekleyen katmanlar ve yankılar.
var _reverb: AudioEffectReverb
var _page: WebSound ## Yalnız webde: sayfanın ses kilidi ve sessizlik bekçisi.
var _cold: Array = [] ## Henüz diskten okunmamış sesler: menüdeyken kare kare ısınır, dövüşte takılma olmaz.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Yollar default_bus_layout.tres'ten gelir. add_bus() webde hepsini kapalı döngüye sokar, hiçbir ses çıkmaz (GDD 11).
	if not web: # Tarayıcıda veri yolu etkisi çalışmaz; orada yankı ayrı ses olarak çalınır.
		_reverb = AudioEffectReverb.new()
		AudioServer.add_bus_effect(AudioServer.get_bus_index("Dunya"), _reverb)
		var limiter := AudioEffectHardLimiter.new() # Kalabalık anda ses kırpılmasın.
		limiter.ceiling_db = -1.0
		AudioServer.add_bus_effect(0, limiter)
	Settings.restore()
	config = Data.read_json(RULES)
	rules = config["olaylar"]
	for i in VOICES:
		var p := AudioStreamPlayer2D.new()
		p.max_distance = 1000000.0
		p.area_mask = 0 # Alanlar yol değiştirmez; her seste fizik sorgusu olmasın.
		add_child(p)
		_voices.append(p)
		_tags.append({"ad": "", "onem": 0, "son": 0})
	if web:
		_page = WebSound.new()
		_page.audio = self
		add_child(_page)
	for part: Node in [music_box, ambience]:
		part.set("audio", self)
		add_child(part)
	enter("varsayilan")
	for rule: Dictionary in rules.values():
		_cold.append_array(rule["ses"])

## Bölgenin yankısı, çevre sesi ve müziği. Bilinmeyen bölge varsayılanı alır.
func enter(look: String) -> void:
	if look == region_name:
		return
	region_name = look
	region = config["bolgeler"].get(look, config["bolgeler"]["varsayilan"])
	if _reverb:
		_reverb.room_size = region["oda"]
		_reverb.damping = region["sonum"]
		_reverb.wet = region["islak"]
		_reverb.dry = 1.0
		_reverb.hipass = 0.15
		_reverb.predelay_msec = 25.0

## Müzik havası: sakin, savas (davul katmanı eklenir), boss. Geçiş yumuşaktır.
func music(mood: String) -> void:
	music_box.change(mood)

var voice := "" ## Kahramanın ses adı (CHR `govde.ses`): `<ad>_<olay>` varsa onun yerine o çalar.

## Olayı çalar. `at`: olduğu yer (yersizse ortada), `boost`: ek güç (dB), `pitch`: ek perde.
func event(what: String, at := Vector3.INF, boost := 0.0, pitch := 1.0) -> bool:
	if voice != "" and rules.has(voice + "_" + what):
		what = voice + "_" + what
	var rule: Dictionary = rules.get(what, {})
	if rule.is_empty():
		return false
	var now := Time.get_ticks_msec()
	for old: String in rule.get("kapsar", []):
		if now - int(_last.get("eski:" + old, -GAP_MS)) < GAP_MS / 2:
			return false # Eski çağrı bu anı zaten çaldı.
		_last[old] = now # Aynı anın eski çağrısı susar.
	if now - int(_last.get(what, -100000)) < float(rule.get("bekleme", 0.05)) * 1000.0:
		return false
	var place := locate(at, float(rule.get("uzaklik", 0.0)))
	if place.is_empty() or _count(what, now) >= int(rule.get("en_cok", 3)):
		return false
	_last[what] = now
	heard[what] = int(heard.get(what, 0)) + 1
	var spread: float = rule.get("perde", 0.06)
	var job := {"ad": what, "onem": int(rule.get("onem", 1)), "db": float(rule.get("db", 0.0)) + boost + place["db"], "yan": place["yan"],
		"perde": pitch * float(rule.get("ton", 1.0)) * randf_range(1.0 - spread, 1.0 + spread), "yol": "Efekt" if rule.has("arayuz") else "Dunya"}
	for id: String in rule["ses"]:
		job["dosya"] = _pick(id)
		_start(job)
		if web and rule.has("yanki"):
			for echo: Array in region["yankilar"]:
				_later.append({"an": now + int(echo[0] * 1000.0), "is": job.merged({"db": job["db"] + float(echo[1]), "onem": 0, "yan": -job["yan"] * 0.6, "ad": "yanki"}, true)})
	for layer: Array in rule.get("katman", []):
		_later.append({"an": now + int(float(layer[1]) * 1000.0), "olay": layer[0], "yer": at, "db": float(layer[2])})
	if rule.has("kis"):
		music_box.duck(rule["kis"][0], rule["kis"][1])
	return true

## Kahramana göre güç ve yan; duyulmayacak kadar uzaksa boş.
func locate(at: Vector3, reach: float) -> Dictionary:
	if at == Vector3.INF or listener == null:
		return {"db": 0.0, "yan": 0.0}
	var way := at - listener.position
	var far := Vector2(way.x, way.z).length()
	if reach > 0.0 and far >= reach:
		return {}
	var fade := 0.0 if reach <= NEAR else pow(maxf(far - NEAR, 0.0) / (reach - NEAR), 1.3) * -24.0
	return {"db": fade, "yan": clampf(way.x / SIDE, -1.0, 1.0) * 0.75}

func _count(what: String, now: int) -> int:
	var n := 0
	for i in VOICES:
		if _tags[i]["ad"] == what and int(_tags[i]["son"]) > now and _voices[i].playing:
			n += 1
	return n

## Boş çalar; yoksa daha önemsiz ve bitmeye en yakın olanın yeri alınır.
func _voice(rank: int, now: int) -> int:
	var best := -1
	for i in VOICES:
		if int(_tags[i]["son"]) <= now or not _voices[i].playing:
			return i
		if int(_tags[i]["onem"]) < rank and (best < 0 or [_tags[i]["onem"], _tags[i]["son"]] < [_tags[best]["onem"], _tags[best]["son"]]):
			best = i
	return best

func _start(job: Dictionary) -> void:
	var stream := load_file(job["dosya"])
	var now := Time.get_ticks_msec()
	var i := _voice(job["onem"], now)
	if stream == null or i < 0 or (_page and _page.asleep()):
		return
	var p := _voices[i]
	var wide := get_viewport().get_visible_rect().size
	p.stop()
	p.stream = stream
	p.playback_type = playback
	p.bus = job["yol"]
	p.volume_db = float(job["db"]) + float(_gain.get(job["dosya"], 0.0)) + CENTER_DB
	p.pitch_scale = job["perde"]
	p.position = wide * 0.5 + Vector2(wide.x * float(job["yan"]), 0.0)
	p.play()
	_tags[i] = {"ad": job["ad"], "onem": job["onem"], "son": now + int(stream.get_length() * 1000.0 / float(job["perde"])) + 40}

## Kimlikle çalar. `pitch`: aynı ses her seferinde biraz farklı çıksın diye perde.
func play(id: String, pitch := 1.0) -> void:
	var now := Time.get_ticks_msec()
	if now - int(_last.get(id, -GAP_MS)) < GAP_MS:
		return
	_last[id] = now
	_last["eski:" + id] = now
	_start({"ad": id, "onem": 3, "db": 0.0, "yan": 0.0, "perde": pitch, "yol": "Efekt", "dosya": _pick(id)})

## Az sonra çalınacak eski kimliği susturur: aynı anı bir olay çalıyor.
func cover(id: String) -> void:
	_last[id] = Time.get_ticks_msec()

## Sesin çeşitlerinden biri; üst üste aynısı gelmez.
func _pick(id: String) -> String:
	var all := files_of(id)
	if all.is_empty():
		return ""
	var n := 0 if all.size() == 1 else (int(_turn.get(id, 0)) + randi_range(1, all.size() - 1)) % all.size()
	_turn[id] = n
	return all[n]

func files_of(id: String) -> Array:
	if not _files.has(id):
		var data: Dictionary = Data.read_json("res://data/audio/%s.json" % id)
		var out: Array = []
		for n in int(data.get("cesit", 1)) if data.has("dosya") else 0:
			var path := "res://" + String(data["dosya"])
			out.append(path if n == 0 else path.replace(".ogg", "_%d.ogg" % (n + 1)))
			_gain[out[-1]] = float(data.get("db", 0.0))
		_files[id] = out
	return _files[id]

## Dosya yoksa sessiz geçer, oyun çökmez.
func load_file(path: String) -> AudioStream:
	if not _streams.has(path):
		_streams[path] = load(path) if path != "" and ResourceLoader.exists(path) else null
	return _streams[path]

## Sonradan inen perde paketinin sesleri: bulunamadı diye sessiz sayılanlar yeniden aranır.
func forget_missing() -> void:
	for path: String in _streams.keys():
		if _streams[path] == null:
			_streams.erase(path)

func _process(_delta: float) -> void:
	if not web:
		_wait_mixer()
	if not _cold.is_empty():
		for path: String in files_of(_cold.pop_back()):
			load_file(path)
	var now := Time.get_ticks_msec()
	for n in range(_later.size() - 1, -1, -1):
		if int(_later[n]["an"]) <= now:
			var job: Dictionary = _later.pop_at(n)
			if job.has("is"):
				_start(job["is"])
			else:
				event(job["olay"], job["yer"], job["db"])

## Motor hatasına karşı (4.7.2): sesin gücü ya da yanı değişince eski ayarı iki kare sonra silinir, ama ses ipliği onu hâlâ okuyor olabilir; o zaman
## oyun signal 11 ile çökerdi. Karede bir kez kilidi almak, süren karıştırmanın bitmesini bekler; sonraki karıştırma zaten yeni ayarı okur.
func _wait_mixer() -> void:
	AudioServer.lock()
	AudioServer.unlock()
