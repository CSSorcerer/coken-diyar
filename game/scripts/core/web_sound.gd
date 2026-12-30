extends Node
## Webde sesin iki bekçisi (GDD 11 "Web sesi"; sayfadaki yarısı tools/web/kabuk.html: diyarSes).
## 1) Oyuncu dokunmadan tarayıcı ses çıkarmaz: o ana dek gelen tek seferlik sesler çalınmaz, kilit açılınca yığılmaz.
##    Müzik ve çevre yatağı beklemeden başlar: kilit açılınca kaldığı yerden duyulur.
## 2) Sayfa hoparlöre gidenin gücünü ölçer. Sesler başladığı halde çıkış bomboşsa öbür çalma yoluna (akış) geçilir.

const ASK := 2.0 ## Sayfaya kaç saniyede bir sorulur.

var audio: Node ## core/audio.gd
var _locked := true
var _wait := ASK

static func ask(code: String) -> Variant:
	return JavaScriptBridge.eval("window.diyarSes ? diyarSes.%s : null" % code, true)

func asleep() -> bool:
	if _locked:
		_locked = str(ask("kapali() ? 'kapali' : 'acik'")) == "kapali"
	return _locked

func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = ASK
	if _silent_by_choice():
		ask("sayma()") # Oyuncunun kıstığı ses arıza sayılmaz.
		return
	match ask("karar()"):
		"var", null:
			set_process(false)
		"sessiz":
			set_process(false)
			to_stream()

func _silent_by_choice() -> bool:
	for bus: String in ["Muzik", "Efekt"]:
		if AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus)) < -40.0:
			return true
	return false

## Örnek yolu susuyorsa: ses motorun içinde karışır, tek düğümden çıkar.
func to_stream() -> void:
	print("Sound: output silent, switched to stream playback.")
	audio.playback = AudioServer.PLAYBACK_TYPE_STREAM
	audio.music_box.again()
	audio.ambience.again()
