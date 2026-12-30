extends RefCounted
## Webde sesin çıkması (GDD 11 "Web sesi"): 0.20.0'a dek oyun içinde kurulan veri yolları tarayıcıda bütün sesi susturuyordu.

const WebSound := preload("res://game/scripts/core/web_sound.gd")

var check: Callable

func run(tree: SceneTree) -> void:
	check = tree.check
	_layout()
	_no_run_time_buses("res://game")
	_fallback()

func _layout() -> void:
	var names: Array[String] = []
	for n in AudioServer.bus_count:
		names.append(AudioServer.get_bus_name(n))
	check.call(names == ["Master", "Muzik", "Efekt", "Dunya"], "veri yolları default_bus_layout.tres'ten gelmeli: %s" % [names])
	for n in range(1, AudioServer.bus_count): # Motor dosyayı sırayla kurar: sonraki yola giden yol Master'a düşer.
		var to := AudioServer.get_bus_index(AudioServer.get_bus_send(n))
		check.call(to >= 0 and to < n, "%s kendinden önceki bir yola gitmeli" % names[n])
	check.call(AudioServer.get_bus_send(3) == &"Efekt", "Dunya Efekt'e gitmeli")
	check.call(int(ProjectSettings.get_setting("audio/general/default_playback_type.web")) == 1, "webde çalma yolu örnek olmalı")

func _no_run_time_buses(folder: String) -> void:
	var banned := RegEx.create_from_string("AudioServer\\.(add_bus|move_bus|remove_bus|set_bus_count|bus_count\\s*=)[ (\\d]")
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			for line in FileAccess.get_file_as_string(folder.path_join(file)).split("\n"):
				check.call(banned.search(line) == null, "%s: veri yolu oyun içinde kurulamaz (webde sessizlik): %s" % [file, line.strip_edges()])
	for sub in DirAccess.get_directories_at(folder):
		_no_run_time_buses(folder.path_join(sub))

## Bekçi "sessiz" derse sonraki her çalar akış yoluyla açılır.
func _fallback() -> void:
	var audio: Node = load("res://game/scripts/core/audio.gd").new()
	check.call(audio._page == null, "ses bekçisi yalnız webde kurulmalı")
	var page := WebSound.new()
	page.audio = audio
	page.to_stream()
	check.call(audio.playback == AudioServer.PLAYBACK_TYPE_STREAM and audio.music_box._set.is_empty() and audio.ambience._beds.is_empty(), "yedek yola geçiş müziği ve yatağı baştan kurmalı")
	page.free()
	audio.music_box.free()
	audio.ambience.free()
	audio.free()
