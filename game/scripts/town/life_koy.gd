extends Node3D
## Fenerli Köy'ün dünyayla değişen ayrıntıları (GDD 19, 16 satır 8): nüfus tahtası, Rıfat'ın takvimi, ilan tahtasına çivilenen lonca kâğıtları,
## doğuya bakan köylüler, son'a göre kapıdaki levha. Beş katman: tahta uzaktan okunur (hazırlık), sayı değiştiyse yaklaşınca tebeşir dökülür (an),
## kişiler ona göre konuşur (çevre), kâğıtlar ve çentikler birikir (iz), tebeşir gıcırtısı (ses).

const World := preload("res://game/scripts/core/world.gd")
const Chalk := preload("res://game/scripts/town/chalk.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const BOARD := Transform3D(Basis(Vector3(0.978, 0, 0.208), Vector3(0.07, 0.94, -0.334), Vector3(-0.196, 0.341, 0.919)), Vector3(-2.3, 0.62, 3.1)) ## Kara tahta: geçit taşıyla meydan arasında; köye her dönen önce bunu görür, dokunmatik düğmeler örtmez.
const DIARY := Transform3D(Basis(Vector3(0.966, 0, 0.259), Vector3(0.09, 0.94, -0.335), Vector3(-0.243, 0.34, 0.908)), Vector3(-5.0, 0.46, 4.5)) ## Rıfat'ın takvimi, kürsünün önünde.
const NOTICE := Transform3D(Basis(Vector3(0.99, 0, 0.139), Vector3.UP, Vector3(-0.139, 0, 0.99)), Vector3(3.0, 1.35, -6.72)) ## İlan tahtasının yüzü.
const DOOR := Vector3(0.05, 2.05, -7.86) ## Ortadaki evin kapı üstü.
const NIGHTS := [0, 4, 23] ## Takvimdeki gece sayısı, denemeye göre; üçüncüsü vardiyanın sayısıdır.
const EAST := PI * 0.5
const DUST := 3.0 ## Tahtaya bu kadar yaklaşınca tebeşir dökülür (m).

var home: Node3D ## settlement.gd
var _main: Node
var _fresh := false ## Sayı son gelişten beri değişti.
var _left := 0.0

func _ready() -> void:
	_main = home.get_parent().main
	var art := Chalk.new()
	art.put("tahta", BOARD, 1.5)
	art.number(World.population(), BOARD.translated_local(Vector3(0, -0.02, 0.012)), 0.5)
	home.floor_room.solids.add(BOARD.origin * Vector3(1, 0, 1), 0.5)
	home.signs.append({"anahtar": "SIGN_01" if World.people_saved() == 0 else ("SIGN_01_END" if World.son != "" else "SIGN_01_UP"), "yer": BOARD.origin})
	var papers := mini(maxi(World.done, World.tier), 3)
	for n in papers: # Yenisi eskisinin üstüne, biraz yana.
		art.put("kagit_%d" % (n + 1), NOTICE.translated_local(Vector3(-0.52 + n * 0.5, 0.04 * (n % 2), 0.02 + n * 0.012)).rotated_local(Vector3.BACK, [0.05, -0.07, 0.03][n]), 0.5)
	if papers > 0:
		home.signs.append({"anahtar": "SIGN_SLIP_%d" % papers, "yer": NOTICE.origin})
	if World.tier > 0 or World.son != "":
		art.put("tahta", DIARY, 1.05)
		art.tally(NIGHTS[2 if World.son != "" else World.tier], DIARY.translated_local(Vector3(0, 0.2, 0.012)), 0.26)
		home.signs.append({"anahtar": "SIGN_DIARY_" + World.voice(), "yer": DIARY.origin})
	if World.son == "iade":
		art.put("levha", Transform3D(Basis.IDENTITY, DOOR), 1.5)
		var plate := Label3D.new()
		plate.text = _main.hero.title if _main.hero.title != "" else tr(_main.class_id + "_NAME")
		plate.font_size = 40
		plate.pixel_size = 0.0055
		plate.outline_size = 0
		plate.modulate = Color(0.13, 0.07, 0.02)
		plate.render_priority = 2 # Levhanın üstünde: ikisi de saydam çizilir.
		plate.text += "\n" + tr("END_DOOR_TITLE")
		plate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		plate.line_spacing = -8.0
		plate.position = DOOR + Vector3(0, 0, 0.012)
		add_child(plate)
		home.signs.append({"anahtar": "SIGN_DOOR", "yer": DOOR * Vector3(1, 0, 1)})
	add_child(art.done())
	if World.tier == 2 or World.son == "teslim": # Herkes doğuya bakar.
		for person: Dictionary in home.people:
			if person["veri"]["gorev"] != "sandik":
				person["dugum"].face(EAST)
	var journey: RefCounted = _main.hero.journey
	_fresh = World.people_saved() > 0 and not journey.heard.has(_mark())

static func _mark() -> String:
	return "NUFUS_%d" % World.population()

func _process(delta: float) -> void:
	if _main == null or not _main.town.inside or not _fresh:
		return
	if _left > 0.0: # Sayının altından ince toz iner.
		_left -= delta
		_fresh = _left > 0.0
		if randf() < delta * 14.0:
			_main.get_node("Olaylar").sprites.fly(Sprites.MIST, Sprites.FACE, BOARD * Vector3(randf_range(-0.4, 0.4), -0.1, 0.08), Vector3(0.05, -0.5, 0.05), 0.9, 0.06, 0.2, Color(0.9, 0.9, 0.85, 0.5))
	elif _main.player.position.distance_to(BOARD.origin * Vector3(1, 0, 1)) < DUST:
		_left = 1.6
		_main.hero.journey.mark(_main.hero.journey.heard, _mark())
		Audio.event("tebesir", BOARD.origin)
