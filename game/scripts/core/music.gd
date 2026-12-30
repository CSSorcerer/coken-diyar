extends Node
## Müzik katmanları (GDD 09). Bir takımın bütün katmanları aynı anda başlar ve hep eş zamanlı kalır;
## hava değişince yalnız güçleri değişir. Takım değişince eskisi söner, yenisi yükselir.

const RISE := 1.4 ## Katmanın yükselme süresi (sn).
const FALL := 2.6
const BOSS := "arena" ## Kendi boss müziği olmayan bölgede bununki çalar.

var audio: Node ## core/audio.gd
var stage := 1 ## Boss evresi: her evre bir katman ekler.
var mood := "" ## Boşken müzik başlamamıştır.
var _set: Array = [] ## Şimdiki takım: MUS kimlikleri.
var _layers := {} ## MUS kimliği -> {"calar", "guc"}.
var _old: Array[Dictionary] = [] ## Sönen eski takım.
var _busy := false
var _duck := 0.0 ## Büyük sesin altında kısılma (dB).
var _duck_goal := 0.0
var _duck_left := 0.0
var _sting: AudioStreamPlayer
var _sting_left := 0.0

func _ready() -> void:
	_sting = AudioStreamPlayer.new()
	_sting.bus = "Muzik"
	add_child(_sting)

func change(wanted: String) -> void:
	if wanted != "boss":
		stage = 1
	mood = wanted
	_choose()

## Havanın katmanları.
func layers_of(what: String) -> Array:
	var plan: Dictionary = audio.region["muzik"]
	if what == "boss":
		return _boss_plan().get("boss%d" % stage, _boss_plan()["boss1"])
	return plan.get(what, plan["sakin"])

func _boss_plan() -> Dictionary:
	return audio.region["muzik"] if audio.region["muzik"].has("boss1") else audio.config["bolgeler"][BOSS]["muzik"]

func _set_of(what: String) -> Array:
	var plan: Dictionary = _boss_plan() if what == "boss" else audio.region["muzik"]
	var out: Array = []
	for key: String in plan:
		if key.begins_with("boss") == (what == "boss"):
			for id: String in plan[key]:
				if not out.has(id):
					out.append(id)
	return out

func _choose() -> void:
	if _busy or mood == "":
		return
	var wanted := _set_of(mood)
	if wanted == _set:
		return
	_set = wanted
	for id: String in _layers:
		_old.append(_layers[id])
	_layers = {}
	_busy = true
	# Tarayıcı uzun sesi ilk çalışta çözer: kareler arasına bölünür.
	for id: String in wanted:
		var files: Array = audio.files_of(id)
		var stream: AudioStream = null if files.is_empty() else audio.load_file(files[0])
		if stream == null:
			continue
		stream.set("loop", true)
		if audio.web and audio.playback != AudioServer.PLAYBACK_TYPE_STREAM and not AudioServer.is_stream_registered_as_sample(stream):
			AudioServer.register_stream_as_sample(stream)
			await get_tree().process_frame
		var p := AudioStreamPlayer.new()
		p.stream = stream
		p.playback_type = audio.playback
		p.bus = "Muzik"
		p.volume_db = -80.0
		add_child(p)
		_layers[id] = {"calar": p, "guc": 0.0}
	for id: String in _layers:
		_layers[id]["calar"].play()
	_busy = false

## Çalma yolu değişti (web_sound.gd): takım baştan kurulur.
func again() -> void:
	_set = []

## Büyük ses duyulsun diye müziği kısar.
func duck(db: float, time: float) -> void:
	_duck_goal = minf(_duck_goal, db)
	_duck_left = maxf(_duck_left, time)

## Tek seferlik ezgi (zafer, yenilgi): öbür müzik altında susar.
func sting(id: String) -> void:
	var files: Array = audio.files_of(id)
	var stream: AudioStream = null if files.is_empty() else audio.load_file(files[0])
	if stream == null:
		return
	_sting.stream = stream
	_sting.playback_type = audio.playback
	_sting.volume_db = 0.0
	_sting.play()
	_sting_left = stream.get_length()

func hush() -> void:
	_sting.stop()
	_sting_left = 0.0

func _process(delta: float) -> void:
	if mood == "":
		return
	_choose()
	_sting_left -= delta
	_duck_left -= delta
	if _duck_left <= 0.0:
		_duck_goal = 0.0
	var low := _duck_goal if _sting_left <= 2.0 else minf(_duck_goal, -22.0)
	_duck = move_toward(_duck, low, delta * (60.0 if low < _duck else 12.0))
	var loud: Array = layers_of(mood)
	for id: String in _layers:
		_fade(_layers[id], loud.has(id), delta)
	for n in range(_old.size() - 1, -1, -1):
		if _fade(_old[n], false, delta) <= 0.0:
			_old[n]["calar"].queue_free()
			_old.remove_at(n)

## Eşit güçlü geçiş: iki takım kesişirken ses çukuru olmaz.
func _fade(layer: Dictionary, up: bool, delta: float) -> float:
	layer["guc"] = move_toward(layer["guc"], 1.0 if up else 0.0, delta / (RISE if up else FALL))
	(layer["calar"] as AudioStreamPlayer).volume_db = linear_to_db(maxf(sin(float(layer["guc"]) * PI * 0.5), 0.0001)) + _duck
	return layer["guc"]
