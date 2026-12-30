extends Node
## Çevre (GDD 09): bölgenin sürekli yatağı ve arada bir gelen, her biri dünyadaki bir şeye ait sesler.
## Tekil ses: [olay, en az sn, en çok sn, nereden, susar mı]. "fener": en yakın yanan fenerin yerinden gelir.

const FADE := 2.5
const LAMP_REACH := 13.0

var audio: Node ## core/audio.gd
var lamps := Callable() ## Yanan fenerlerin yerleri.
var danger := Callable() ## Yakında canavar var mı: hayvanlar susar.
var rng := RandomNumberGenerator.new()
var _name := ""
var _beds := {} ## MUS kimliği -> {"calar", "guc"}.
var _wait: Array[float] = []

func _process(delta: float) -> void:
	if audio.region_name != _name:
		_name = audio.region_name
		_wait.clear()
		for item: Array in audio.region["tekil"]:
			_wait.append(rng.randf_range(0.3, 1.0) * float(item[1]))
		_open(audio.region["yatak"])
	for id: String in _beds.keys():
		var bed: Dictionary = _beds[id]
		var up: bool = id == audio.region["yatak"]
		bed["guc"] = move_toward(bed["guc"], 1.0 if up else 0.0, delta / FADE)
		if bed["guc"] <= 0.0 and not up:
			bed["calar"].queue_free()
			_beds.erase(id)
		else:
			bed["calar"].volume_db = linear_to_db(maxf(sin(float(bed["guc"]) * PI * 0.5), 0.0001)) + float(audio.region["yatak_db"])
	if audio.listener == null:
		return
	for n in _wait.size():
		_wait[n] -= delta
		if _wait[n] <= 0.0:
			var item: Array = audio.region["tekil"][n]
			_wait[n] = rng.randf_range(item[1], item[2])
			if not (item.size() > 4 and danger.is_valid() and danger.call()):
				call_out(item)

func _open(id: String) -> void:
	var files: Array = audio.files_of(id)
	if _beds.has(id) or files.is_empty():
		return
	var stream: AudioStream = audio.load_file(files[0])
	if stream == null:
		return
	stream.set("loop", true)
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = "Efekt"
	p.playback_type = audio.playback
	p.volume_db = -80.0
	add_child(p)
	p.play(rng.randf() * stream.get_length() * 0.9)
	_beds[id] = {"calar": p, "guc": 0.0}

## Çalma yolu değişti (web_sound.gd): yatak yeniden açılır.
func again() -> void:
	for bed: Dictionary in _beds.values():
		bed["calar"].queue_free()
	_beds.clear()
	_name = ""

func call_out(item: Array) -> void:
	var hero: Vector3 = audio.listener.position
	match item[3]:
		"fener":
			var best := Vector3.INF
			for at: Vector3 in lamps.call() if lamps.is_valid() else []:
				if at.distance_to(hero) < minf(LAMP_REACH, best.distance_to(hero) if best != Vector3.INF else INF) and (best == Vector3.INF or rng.randf() < 0.7):
					best = at
			if best != Vector3.INF:
				audio.event(item[0], best)
		"cevre":
			audio.event(item[0], hero + Vector3.RIGHT.rotated(Vector3.UP, rng.randf() * TAU) * rng.randf_range(3.0, 13.0))
		_: # Uzak: güç uzaklıkla değişmez, yalnız yönü bellidir.
			audio.event(item[0], hero + Vector3(rng.randf_range(-13, 13), 0, -4), rng.randf_range(-3.0, 1.0))
