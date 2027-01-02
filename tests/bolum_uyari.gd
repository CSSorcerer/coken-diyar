extends RefCounted
## Kayıt uyarısının kararları (0.23, save_notice.gd): ne zaman ne yazar, çıkışı ne zaman tutar. Görüntüsü sahnede denenir (tests/uyari_oyun.gd).

const Notice := preload("res://game/scripts/ui/save_notice.gd")
const Roster := preload("res://game/scripts/core/roster.gd")
const PATH := "user://sinama_uyari.json"

var t: SceneTree

func _reset() -> void:
	Roster.erase(PATH)
	Roster.fault = ""
	Roster.aside.clear()
	Notice._queue.clear()
	Notice._read = false
	Notice._web = false
	Notice._fault = ""
	Notice.late = ""
	Notice._small = false
	Notice._warned = false
	Notice._good = 0.0
	Notice._told = -INF

func _sees(keys: String, when: String) -> void:
	Notice.look(PATH)
	t.check(Notice.wanted() == keys, "%s: '%s' beklenirken '%s'" % [when, keys, Notice.wanted()])

func test_yazilamayan_kayit_soylenir() -> void:
	_reset()
	_sees("", "sorun yokken")
	Roster.fault = "yazma"
	_sees("UI_SAVE_FAILED", "yazılamayınca")
	Notice.pass_time(Notice.LONG + 1.0)
	for k in 5: # Her başarısız denemede yeniden büyümez ama damga hep durur.
		_sees("UI_SAVE_BADGE", "süre dolunca")
	Roster.fault = "kenar"
	_sees("UI_SAVE_HELD", "sebep değişince")
	Notice.dismiss()
	_sees("UI_SAVE_BADGE", "kapatılınca")
	Roster.fault = ""
	_sees("UI_SAVE_AGAIN", "düzelince")
	Notice.pass_time(Notice.SAVED + 0.1)
	_sees("", "kısa yazıdan sonra")
	Roster.fault = "yazma"
	_sees("UI_SAVE_BADGE", "hemen yeniden bozulunca")
	_reset()

## Web: dosya belleğe yazıldı ama tarayıcı depoya indiremedi.
func test_tarayici_saklayamazsa_soylenir() -> void:
	_reset()
	Notice.late = "QuotaExceededError"
	_sees("UI_SAVE_STORE", "depo dolunca")
	t.check(TranslationServer.translate("UI_SAVE_STORE") != "UI_SAVE_STORE" or FileAccess.get_file_as_string("res://localization/metin.csv").contains("UI_SAVE_STORE,"), "yazısı yok")
	Roster.fault = "yazma"
	_sees("UI_SAVE_FAILED", "diske de yazılamayınca o söylenir")
	Roster.fault = ""
	Notice.late = ""
	_sees("UI_SAVE_AGAIN", "depo yeniden yazınca")
	_reset()

func test_cikis_bir_kez_tutulur() -> void:
	_reset()
	t.check(not Notice.hold_quit(), "kayıt sağlamken çıkış tutuldu")
	Roster.fault = "yazma"
	t.check(Notice.hold_quit(), "ilk çıkış tutulmalı")
	_sees("UI_SAVE_FAILED UI_SAVE_QUIT", "çıkarken")
	t.check(not Notice.hold_quit(), "ikinci çıkış geçmeli")
	Notice.dismiss()
	t.check(Notice.hold_quit(), "uyarı kapandıysa yeniden söylenmeli")
	_reset()

func test_kenara_alinan_dosya_soylenir() -> void:
	_reset()
	Roster.aside.append_array([{"dosya": "a", "neden": "broken"}, {"dosya": "b", "neden": "broken"}])
	_sees("UI_SAVE_BROKEN UI_SAVE_FRESH UI_SAVE_KEPT", "iki dosya da bozukken")
	t.check(Roster.aside.is_empty() and Notice._queue.size() == 1, "bir kez söylenmeli")
	Notice.dismiss()
	_sees("", "kapatılınca")
	Roster.aside.append({"dosya": "c", "neden": "broken"})
	_sees("UI_SAVE_SPARE UI_SAVE_KEPT", "oyun sırasında bulununca")
	_reset()
	Roster.create("Ada", "CHR_001", PATH)
	Roster.aside.append({"dosya": "a", "neden": "newer"})
	_sees("UI_SAVE_NEWER UI_SAVE_BACKUP UI_SAVE_KEPT", "yeni sürüm, yedek açık")
	Roster.fault = "yazma" # Yazılamayan kayıt önce gelir, haber sırasını bekler.
	_sees("UI_SAVE_FAILED", "ikisi birden")
	Notice.dismiss()
	_sees("UI_SAVE_NEWER UI_SAVE_BACKUP UI_SAVE_KEPT", "hata küçülünce")
	_reset()

func test_kayit_tutmayan_tarayici() -> void:
	_reset()
	Notice.ask_browser(false, false)
	Notice.ask_browser(true, true)
	_sees("", "kayıt tutuluyorken")
	Notice.ask_browser(true, false)
	Notice.ask_browser(true, false)
	_sees("UI_SAVE_BROWSER", "gizli pencerede")
	Notice.dismiss()
	Notice.ask_browser(true, false) # Sahne yeniden kuruldu.
	_sees("", "bir kez söylenmeli")
	_reset()
