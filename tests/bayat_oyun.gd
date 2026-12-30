extends SceneTree
## H6: sayfa açıkken yeni sürüm yayınlandı, kayıttaki kahramanın paketi artık inmez. Açılış sessizce beklememeli, sayfanın yenilenmesi gerektiğini söylemeli.
## Paket sonradan gelirse (sınamada elle) açılış yine sürer. `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/bayat_oyun.gd`

const Save := preload("res://game/scripts/core/save.gd")
const PackList := preload("res://game/scripts/core/pack_list.gd")
const WHO := "CHR_002"

var frame := 0
var fails := 0
var packs: Node

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("  - " + what)

func _process(_delta: float) -> bool:
	frame += 1
	match frame:
		1:
			packs = root.get_node("Packs")
			packs.folder = "/tmp/yok_boyle_klasor"
			_check(PackList.pack_of(WHO) > 0, "sınama ayrı paketli kahraman ister")
			packs._here[PackList.pack_of(WHO)] = false
			Save.Roster.create("Ada", WHO, Save.PATH)
			change_scene_to_file("res://game/scenes/boot.tscn")
		10:
			_check(current_scene._line.text.contains("%"), "önce bekleme yazısı: " + current_scene._line.text)
			packs.state = packs.STALE
		20:
			_check(current_scene._line.text == tr("UI_ROAD_STALE"), "bayat paket söylenmedi: " + current_scene._line.text)
			_check(current_scene._kept.is_empty(), "kahramansız sürdü")
			packs._here[PackList.pack_of(WHO)] = true
		40:
			_check(not current_scene._kept.is_empty(), "paket gelince sürmedi")
			print("BAYAT: %d hata" % fails)
			quit(1 if fails else 0)
	return false
