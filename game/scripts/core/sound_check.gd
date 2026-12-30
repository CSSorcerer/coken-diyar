extends Node
## Ses deneyi: sayfa ?ses=1 ile açılınca boot.gd oyun yerine bunu kurar (tools/web/ses_deney.js ölçer ve yazar).
## Her adım: ölçer sıfırlanır, bir şey çalar, süre dolunca hoparlöre gidenin gücü yazılır. Sessiz beklenen adımlar ölçerin kendisini sınar.

const ARG := "--ses-deney"
const EVENTS := ["ui_tik", "adim_tas", "canavar_vurulur", "patlama_carpar", "kirilir_vazo", "al_altin"]

static func wanted() -> bool:
	return ARG in OS.get_cmdline_user_args()

func _ready() -> void:
	if Audio._page:
		Audio._page.set_process(false) # Bekçi araya girip yolu değiştirmesin: iki yol da ayrı ayrı ölçülür.
	Audio.ambience.set_process(false)
	_quiet_ambience()
	_js("sesYaz('game ready; buses: ' + %s)" % JSON.stringify(_buses()))
	var turns := 0
	while OS.has_feature("web"):
		var state: Variant = _js("(window.sesBasildi ? 'basildi ' : 'bekle ') + diyarSes.ctx.state")
		if turns % 120 == 0:
			_say("wait loop, turn %d, saw %s (type %d), clock %d ms" % [turns, state, typeof(state), Time.get_ticks_msec()])
		if str(state) == "basildi running":
			break
		turns += 1
		await get_tree().process_frame
	_say("unlocked, steps begin")
	_say("eval true: %s (type %d)" % [_js("true"), typeof(_js("true"))])
	var born := Time.get_ticks_msec()
	get_tree().create_timer(0.2).timeout.connect(func() -> void: _say("scene timer 0.2 s fired after %d ms" % (Time.get_ticks_msec() - born)))
	await _wait(1.5) # Kilit açılırken birikenler dağılsın.
	await _step("nothing plays", false, 1.0, Callable())
	await _round("SAMPLE")
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Efekt"), true)
	await _step("Efekt muted, Dunya event", false, 1.2, _event.bind("patlama_carpar"))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Efekt"), false)
	Audio.playback = AudioServer.PLAYBACK_TYPE_STREAM # Yedek yol da duyulmalı.
	await _wait(1.5)
	await _round("STREAM")
	_js("sesBitti()")
	print("SOUND CHECK DONE")
	if not OS.has_feature("web"):
		get_tree().quit()

func _process(_delta: float) -> void: # Nabız: motorun karesi dönüyor mu?
	if Engine.get_process_frames() % 15 == 0:
		_js("window.sesKare = %d" % Engine.get_process_frames())

func _round(way: String) -> void:
	for what: String in EVENTS:
		await _step("%s: event %s (%s)" % [way, what, "Efekt" if Audio.rules[what].has("arayuz") else "Dunya>Efekt"], true, 1.2, _event.bind(what))
	await _step("%s: by id SFX_005 (Efekt)" % way, true, 1.2, func() -> void: Audio.play("SFX_005"))
	await _step("%s: music calm (Muzik)" % way, true, 4.0, func() -> void: Audio.music("sakin"))
	await _step("%s: music fight (Muzik)" % way, true, 3.0, func() -> void: Audio.music("savas"))
	_quiet_music()
	await _wait(1.0)
	await _step("%s: ambience (Efekt)" % way, true, 3.5, func() -> void:
		Audio.ambience.again()
		Audio.ambience.set_process(true))
	Audio.ambience.set_process(false)
	_quiet_ambience()
	await _wait(1.0)

func _event(what: String) -> void:
	if not Audio.event(what):
		_js("sesYaz('EVENT REFUSED: %s')" % what)

func _step(title: String, loud: bool, time: float, act: Callable) -> void:
	_js("sesAdim()")
	if act.is_valid():
		act.call()
	await _wait(time)
	var line := "sesOlcum(%s, %s, %s)" % [JSON.stringify(title), "true" if loud else "false", JSON.stringify(_buses())]
	_js(line)
	if not OS.has_feature("web"):
		print(line)

## Saat gerçek zamana bakar, kare kare bekler.
func _wait(time: float) -> void:
	var until := Time.get_ticks_msec() + int(time * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame

func _say(text: String) -> void:
	_js("sesYaz(%s)" % JSON.stringify(text))

func _quiet_music() -> void:
	Audio.music_box.mood = ""
	Audio.music_box.again()
	for layer: Dictionary in Audio.music_box._layers.values() + Audio.music_box._old:
		layer["calar"].queue_free()
	Audio.music_box._layers.clear()
	Audio.music_box._old.clear()

func _quiet_ambience() -> void:
	for bed: Dictionary in Audio.ambience._beds.values():
		bed["calar"].queue_free()
	Audio.ambience._beds.clear()

func _buses() -> String:
	var out: Array[String] = []
	for n in AudioServer.bus_count:
		out.append("%s %.1f dB%s>%s" % [AudioServer.get_bus_name(n), AudioServer.get_bus_volume_db(n), " MUTED" if AudioServer.is_bus_mute(n) else "", AudioServer.get_bus_send(n) if n > 0 else "speaker"])
	return ", ".join(out)

func _js(code: String) -> Variant:
	return JavaScriptBridge.eval(code, true) if OS.has_feature("web") else null
