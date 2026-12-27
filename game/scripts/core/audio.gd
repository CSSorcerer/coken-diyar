extends Node
## Sesi kimlikle çalar: Audio.play("SFX_001"). OGG dosyası yoksa geçici sentez ses.

const RATE := 22050
const GAP_MS := 60 ## Aynı ses en sık bu aralıkla.
## Geçici sesler: [başlangıç Hz, bitiş Hz, süre sn, gürültü oranı, ses].
const TEMP := {
	"SFX_001": [520.0, 240.0, 0.07, 0.3, 0.22],
	"SFX_002": [180.0, 60.0, 0.25, 0.5, 0.6],
	"SFX_003": [300.0, 900.0, 0.14, 0.6, 0.3],
	"SFX_004": [110.0, 140.0, 0.45, 0.35, 0.4],
	"SFX_005": [200.0, 40.0, 0.5, 0.7, 0.45],
	"SFX_006": [440.0, 1320.0, 0.45, 0.0, 0.4],
	"SFX_007": [900.0, 1400.0, 0.06, 0.0, 0.18],
	"SFX_008": [520.0, 1560.0, 0.9, 0.0, 0.5],
	"SFX_009": [1200.0, 300.0, 0.16, 0.5, 0.3],
	"SFX_010": [300.0, 80.0, 0.12, 0.6, 0.25],
	"SFX_012": [700.0, 500.0, 0.08, 0.1, 0.3],
}

const MOODS := {"sakin": ["MUS_001"], "savas": ["MUS_001", "MUS_002"], "boss": ["MUS_003"]}
const Settings := preload("res://game/scripts/core/settings.gd")

var _music := {} ## MUS kimliği -> AudioStreamPlayer.
var _mood := "" ## Boşken müzik başlamamıştır.
var _players: Array[AudioStreamPlayer] = []
var _streams := {}
var _last := {}
var _next := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: String in ["Muzik", "Efekt"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	Settings.restore()
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.bus = "Efekt"
		add_child(p)
		_players.append(p)

## Müzik havası: sakin, savas (davul katmanı eklenir), boss. Geçiş yumuşaktır.
func music(mood: String) -> void:
	if mood == _mood:
		return
	if _mood == "":
		for id: String in ["MUS_001", "MUS_002", "MUS_003"]:
			var stream := stream_for(id) as AudioStreamOggVorbis
			if stream == null:
				continue
			stream.loop = true
			var p := AudioStreamPlayer.new()
			p.stream = stream
			p.bus = "Muzik"
			p.volume_db = -60.0
			add_child(p)
			_music[id] = p
		# Sakin ve savaş katmanı aynı anda başlar: hep eş zamanlı kalırlar.
		for id: String in _music:
			_music[id].play()
	if mood == "boss" and _music.has("MUS_003"):
		_music["MUS_003"].play()
	_mood = mood

func _process(delta: float) -> void:
	for id: String in _music:
		var goal := 0.0 if (MOODS[_mood] as Array).has(id) else -60.0
		var p: AudioStreamPlayer = _music[id]
		p.volume_db = move_toward(p.volume_db, goal, delta * (90.0 if goal == 0.0 else 30.0))

## `pitch`: aynı ses her seferinde biraz farklı çıksın diye perde.
func play(id: String, pitch := 1.0) -> void:
	var now := Time.get_ticks_msec()
	if now - int(_last.get(id, -GAP_MS)) < GAP_MS:
		return
	_last[id] = now
	var stream := stream_for(id)
	if stream == null:
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = stream
	p.pitch_scale = pitch
	p.play()

func stream_for(id: String) -> AudioStream:
	if not _streams.has(id):
		var db := get_node("/root/Db")
		var data: Dictionary = db.get_data(id) if db.has_id(id) else {}
		var path := "res://" + String(data.get("dosya", ""))
		if data.has("dosya") and ResourceLoader.exists(path):
			_streams[id] = load(path)
		else:
			_streams[id] = synth(TEMP[id]) if TEMP.has(id) else null
	return _streams[id]

static func synth(def: Array) -> AudioStreamWAV:
	var samples := int(RATE * float(def[2]))
	var data := PackedByteArray()
	data.resize(samples * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(def[0])
	var angle := 0.0
	for i in samples:
		var t := float(i) / samples
		angle += TAU * lerpf(def[0], def[1], t) / RATE
		var v := lerpf(sin(angle), rng.randf_range(-1.0, 1.0), def[3])
		# Hızlı giriş, yumuşak sönüş.
		v *= minf(i / 100.0, 1.0) * (1.0 - t) * float(def[4])
		data.encode_s16(i * 2, int(v * 32000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	return wav
