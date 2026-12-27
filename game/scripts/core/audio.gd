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
	"SFX_010": [300.0, 80.0, 0.12, 0.6, 0.25],
	"SFX_012": [700.0, 500.0, 0.08, 0.1, 0.3],
}

var _players: Array[AudioStreamPlayer] = []
var _streams := {}
var _last := {}
var _next := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

func play(id: String) -> void:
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
