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
	_js("sesYaz('oyun hazır; veri yolları: ' + %s)" % JSON.stringify(_buses()))
	while OS.has_feature("web") and _js("!!window.sesBasildi && diyarSes.ctx.state === 'running'") != true:
		await get_tree().create_timer(0.2).timeout
	await _wait(1.5) # Kilit açılırken birikenler dağılsın.
	await _step("sessizlik (hiçbir şey çalmaz)", false, 1.0, Callable())
	await _round("örnek")
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Efekt"), true)
	await _step("Efekt kapalıyken Dunya sesi", false, 1.2, _event.bind("patlama_carpar"))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Efekt"), false)
	Audio.playback = AudioServer.PLAYBACK_TYPE_STREAM # Yedek yol da duyulmalı.
	await _wait(1.5)
	await _round("akış")
	_js("sesBitti()")
	print("SES DENEYİ BİTTİ")
	if not OS.has_feature("web"):
		get_tree().quit()

func _round(way: String) -> void:
	for what: String in EVENTS:
		await _step("%s: olay %s (%s)" % [way, what, "Efekt" if Audio.rules[what].has("arayuz") else "Dunya>Efekt"], true, 1.2, _event.bind(what))
	await _step("%s: kimlikle SFX_005 (Efekt)" % way, true, 1.2, func() -> void: Audio.play("SFX_005"))
	await _step("%s: müzik sakin (Muzik)" % way, true, 4.0, func() -> void: Audio.music("sakin"))
	await _step("%s: müzik savaş (Muzik)" % way, true, 3.0, func() -> void: Audio.music("savas"))
	_quiet_music()
	await _wait(1.0)
	await _step("%s: çevre yatağı (Efekt)" % way, true, 3.5, func() -> void:
		Audio.ambience.again()
		Audio.ambience.set_process(true))
	Audio.ambience.set_process(false)
	_quiet_ambience()
	await _wait(1.0)

func _event(what: String) -> void:
	if not Audio.event(what):
		_js("sesYaz('OLAY REDDEDİLDİ: %s')" % what)

func _step(title: String, loud: bool, time: float, act: Callable) -> void:
	_js("sesAdim()")
	if act.is_valid():
		act.call()
	await _wait(time)
	var line := "sesOlcum(%s, %s, %s)" % [JSON.stringify(title), "true" if loud else "false", JSON.stringify(_buses())]
	_js(line)
	if not OS.has_feature("web"):
		print(line)

func _wait(time: float) -> void:
	await get_tree().create_timer(time).timeout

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
		out.append("%s %.1f dB%s>%s" % [AudioServer.get_bus_name(n), AudioServer.get_bus_volume_db(n), " KAPALI" if AudioServer.is_bus_mute(n) else "", AudioServer.get_bus_send(n) if n > 0 else "hoparlör"])
	return ", ".join(out)

func _js(code: String) -> Variant:
	return JavaScriptBridge.eval(code, true) if OS.has_feature("web") else null
