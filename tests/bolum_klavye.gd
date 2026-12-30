extends RefCounted
## Menüde klavye, kolla kaydırma ve lisans ekranının hesabı. Gerçek tuşlarla yürüyüşü: tests/klavye_oyun.gd.

const Map := preload("res://game/scripts/ui/focus_map.gd")
const MenuScroll := preload("res://game/scripts/ui/menu_scroll.gd")
const Credits := preload("res://game/scripts/ui/credits_screen.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")

var t: SceneTree

func _bare(text: String) -> String:
	return "".join(text.split("\n")).replace(" ", "").replace("\t", "").replace("\r", "")

func _whole(what: String, at := 0) -> String:
	var screen := Credits.new()
	var out := ""
	for row: Array in screen.rows(what, at):
		out += row[0] + "".join(Credits.parts(row[1]))
	screen.free()
	return out

func test_lisanslar_eksiksiz() -> void:
	t.check(_bare(_whole("ENGINE")).contains(_bare(Engine.get_license_text())), "Godot lisansı eksik")
	var fonts := _bare(_whole("FONTS"))
	for font: Array in Credits.FONTS:
		var text := FileAccess.get_file_as_string(font[1])
		t.check(text.contains("SIL OPEN FONT LICENSE") and fonts.contains(_bare(text)), "%s: OFL metni eksik" % font[0])
	var info := Engine.get_license_info()
	for n in info.size():
		t.check(_bare(_whole("TEXTS", n)) == _bare(info.values()[n]), "lisans metni eksik: " + info.keys()[n])
	var parts := _whole("PARTS")
	for one: Dictionary in Engine.get_copyright_info():
		t.check(parts.contains(one["name"]), "parça yazılmadı: " + one["name"])
		for part: Dictionary in one["parts"]:
			for who: String in part["copyright"]:
				t.check(parts.contains("© " + who), "hak sahibi yazılmadı: " + who)
			for name_: String in (part["license"] as String).replace(" and ", " or ").split(" or "):
				t.check(info.has(name_) or name_ == "public-domain", "lisansın metni yok: " + name_)

func test_lisans_yazisi_cizilir() -> void:
	var missing := {}
	for what: String in Credits.PAGES:
		for n in Engine.get_license_info().size() if what == "TEXTS" else 1:
			for c in _whole(what, n):
				if c != "\n" and not Kit.font().has_char(c.unicode_at(0)):
					missing[c] = true
	t.check(missing.is_empty(), "yazı tipinde olmayan harfler: %s" % [missing.keys()])
	for text in Credits.parts(Credits.reflow(Engine.get_license_info()["MPL-2.0"])):
		t.check(text.length() < Credits.PART * 2, "tek etikete çok uzun metin: %d" % text.length())

## OFL dosyaları düz metindir: dışa aktarma süzgeci taşımazsa oyunda boş görünür.
func test_ofl_disa_aktarilir() -> void:
	var presets := ConfigFile.new()
	presets.load("res://export_presets.cfg")
	var seen := 0
	for section in presets.get_sections():
		if section.ends_with(".options"):
			continue
		seen += 1
		var held: PackedStringArray = (presets.get_value(section, "include_filter") as String).split(",")
		for font: Array in Credits.FONTS:
			t.check(Array(held).any(func(rule: String) -> bool: return (font[1] as String).trim_prefix("res://").match(rule.strip_edges())), "%s: %s taşınmıyor" % [presets.get_value(section, "name"), font[1]])
	t.check(seen == 3, "dışa aktarma ayarı sayısı: %d" % seen)
	t.check(not FileAccess.get_file_as_string("res://data/paketler.json").contains("_OFL"), "OFL metni ana pakette kalmalı")

func _button(parent: Node, rect: Rect2) -> Button:
	var b := Button.new()
	b.position = rect.position
	b.size = rect.size
	parent.add_child(b)
	return b

func test_komsu_kayan_listeyi_bitirir() -> void:
	var host := Control.new()
	var s := ScrollContainer.new()
	s.size = Vector2(300, 200)
	host.add_child(s)
	var leaf := Control.new()
	s.add_child(leaf)
	var list: Array[Control] = []
	for n in 5:
		list.append(_button(leaf, Rect2(0, n * 90, 280, 80)))
	var under := _button(host, Rect2(0, 220, 280, 60)) # Üçüncü satırın (görünmeyen) üstüne düşer.
	list.append(under)
	# Ağaçta olmayan parçanın genel yeri kendi yeridir: hepsi (0, 0) kökünde.
	t.check(Map.neighbor(list[1], Vector2.DOWN, list) == list[2], "aşağı: listenin görünmeyen satırı atlandı")
	t.check(Map.neighbor(list[4], Vector2.DOWN, list) == null or Map.neighbor(list[4], Vector2.DOWN, list) == under, "liste bitince dışarı çıkılır")
	t.check(Map.neighbor(under, Vector2.UP, list) == list[2] or Map.neighbor(under, Vector2.UP, list) == list[1], "dışarıdan görünen satıra girilir")
	t.check(not Map.seen(list[4]).has_area() and Map.seen(list[2]).size.y < 30.0, "görünen kısım yanlış")
	host.free()

func test_kaydirma_yumusak_ve_durur() -> void:
	var s := ScrollContainer.new()
	s.size = Vector2(300, 200)
	var bar := s.get_v_scroll_bar()
	bar.max_value = 1000.0
	bar.page = 200.0
	var move := MenuScroll.new()
	move.stick = 0.15
	t.check(not move.tick(0.016, s), "titreyen çubuk kaydırmamalı")
	move.stick = 1.0
	move.tick(0.016, s)
	t.check(s.scroll_vertical > 5 and s.scroll_vertical < 40, "bir karede %d birim" % s.scroll_vertical)
	move.stick = 0.0
	t.check(not move.tick(0.016, s), "bırakılan çubuk durmalı")
	var from := s.scroll_vertical
	move.by(170.0)
	move.tick(0.016, s)
	t.check(s.scroll_vertical - from < 100, "tuşla kaydırma zıpladı")
	for n in 90:
		move.tick(0.016, s)
	t.check(absi(s.scroll_vertical - from - 170) <= 1, "sayfa boyu: %d" % (s.scroll_vertical - from))
	move.by(-5000.0)
	for n in 200:
		move.tick(0.016, s)
	t.check(s.scroll_vertical == 0 and not move.busy(), "başına gelince durmalı")
	s.free()

## Gerçek tuş ve kol olaylarıyla yürüyüş ayrı süreçte koşar (run.gd'nin sahnesi yoktur).
func test_klavye_yuruyusu() -> void:
	var home := OS.get_environment("XDG_DATA_HOME")
	var temp := OS.get_cache_dir().path_join("klavye_%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(temp)
	OS.set_environment("XDG_DATA_HOME", temp)
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--fixed-fps", "60", "--quit-after", "20000", "--script", "tests/klavye_oyun.gd"], out, true)
	OS.set_environment("XDG_DATA_HOME", home)
	OS.execute("rm", ["-rf", temp])
	var said := String(out[0]) if not out.is_empty() else ""
	t.check(code == 0 and said.contains("SONUC: 0 hata") and not said.contains("SCRIPT ERROR"), "yürüyüş: " + "\n".join(Array(said.split("\n")).filter(func(l: String) -> bool: return l.contains("  - ") or l.contains("SCRIPT ERROR") or l.contains("SONUC"))))
