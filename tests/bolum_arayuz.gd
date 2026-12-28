extends RefCounted
## Arayüz derisi sınamaları (T-F07): her içeriğin simgesi, temanın parçaları, yazıların iki dili, yetenek yollarının dizilişi.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Routes := preload("res://game/scripts/ui/skill_routes.gd")
const Pad := preload("res://game/scripts/ui/pad.gd")

func run(tree: SceneTree) -> void:
	var check: Callable = tree.check
	_icons(check)
	_theme(check)
	_routes(check)
	_words(check)

func _read(folder: String) -> Array:
	var out := []
	for file in DirAccess.get_files_at("res://data/" + folder):
		out.append(JSON.parse_string(FileAccess.get_file_as_string("res://data/%s/%s" % [folder, file])))
	return out

func _icons(check: Callable) -> void:
	var size := Vector2(Kit.ATLAS.get_size())
	for data: Dictionary in _read("items"):
		var name := Kit.item_icon(data["id"], data["yuva"])
		check.call(Kit.has(name), "%s: simge ya da yuva simgesi yok" % data["id"])
		var box := Kit.slice(name)
		check.call(Rect2(Vector2.ZERO, size).encloses(box), "%s: simge atlasın dışında" % data["id"])
		if name == data["id"]:
			var grid := Vector2(data["boyut"][0], data["boyut"][1])
			check.call(is_equal_approx(box.size.aspect(), grid.aspect()), "%s: simge çantadaki yerini doldurmuyor" % data["id"])
	for data: Dictionary in _read("skills"):
		if data.has("agac"):
			check.call(Kit.has(Kit.skill_icon(data["id"])), "%s: yetenek simgesi yok" % data["id"])
	check.call(Kit.item_icon("ITM_YOK", "zirh") == "yuva_zirh", "çizilmemiş eşya yuvasının simgesini almalı")
	check.call(Kit.item_icon("ITM_YOK", "bilinmez") == "koli", "bilinmeyen yuva koli simgesine düşmeli")
	for name: String in ["iksir_can", "iksir_mana", "tomar", "tomar_donus", "altin", "kapi", "harita", "gorev", "menu", "canta", "karakter", "yetenek", "saldiri", "atilma", "kapat", "sandik", "yuruyen_0", "yuruyen_7", "kure_el", "kure_kok"]:
		check.call(Kit.has(name), "arayüz parçası yok: " + name)

func _theme(check: Callable) -> void:
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		for kind: String in ["Button", "Satir", "Muhur"]:
			check.call(Kit.THEME.has_stylebox(state, kind), "temada eksik: %s/%s" % [kind, state])
	check.call(ProjectSettings.get_setting("gui/theme/custom") == Kit.THEME.resource_path, "oyun kendi temasını kullanmalı")
	for letter in "ĞÜŞİÖÇığüşöç−…·—":
		check.call(Kit.font().has_char(letter.unicode_at(0)), "yazı tipinde yok: " + letter)

func _routes(check: Callable) -> void:
	var skills := {}
	for data: Dictionary in _read("skills"):
		if data.has("agac") and data.get("sinif", "CHR_001") == "CHR_001":
			skills[data["id"]] = data
	# Ağaç büyüse de duraklar birbirine binmez, kâğıttan taşmaz.
	for k in 4:
		skills["SKL_9%02d" % k] = {"agac": "yol", "satir": 5 + k / 2, "sutun": k % 2, "tur": "pasif"}
	var routes := Routes.new(skills, ["fener", "teslimat", "yol"])
	check.call(routes.spots.size() == skills.size(), "her yeteneğin durağı olmalı")
	for id: String in routes.spots:
		check.call(Rect2(26, 60, 856, 640).has_point(routes.spots[id]), id + ": durak kâğıdın dışında")
		for other: String in routes.spots:
			if other != id:
				check.call(routes.spots[id].distance_to(routes.spots[other]) > routes.node_size * 0.6, "%s ile %s üst üste" % [id, other])

func _words(check: Callable) -> void:
	for key: String in ["UI_BAG_HINT", "UI_BAG_HINT_TOUCH", "UI_LEVEL_UP", "UI_GATE", "UI_BELT", "UI_STASH_STORY", "UI_SKILL_HINT", "UI_UNDELIVERED", "UI_DEATH_NOTE"]:
		for language: String in ["en", "tr"]:
			var table := TranslationServer.get_translation_object(language)
			check.call(table != null and String(table.get_message(key)) != "", "%s: %s yazısı yok" % [key, language])
