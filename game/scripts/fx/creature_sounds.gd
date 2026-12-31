extends RefCounted
## Canavarların sesi: fark eder, homurdanır, yürür, saldırır, yaralanır. Sayılar data/ses_olaylari.json `canavarlar`.
## Hafızası canavarın görünüm sözlüğünde durur (swarm.look): sıra değişse de ses doğru canavarla kalır.

const RANGE := 16.0
const BEAT := 0.04 ## Gözleme aralığı (sn).

var main: Node
var audio: Node
var swarm: RefCounted
var rng := RandomNumberGenerator.new()
var _wait := 0.0
var _slams := 0
var _shots: Array[Dictionary] = []
var _round := 0

func setup(main_node: Node, player_of_sound: Node) -> void:
	main = main_node
	audio = player_of_sound
	swarm = main.swarm_view.swarm
	swarm.did.connect(_did)

func plan(kind: String) -> Dictionary:
	return audio.config["canavarlar"].get(kind, audio.config["canavarlar"]["varsayilan"])

## Canavarın bu haldeki olayı; kendi sesi yoksa genel canavarınki, o da yoksa "".
func of(kind: String, what: String) -> String:
	for head: String in [plan(kind)["ad"], "canavar"]:
		if audio.rules.has("%s_%s" % [head, what]):
			return "%s_%s" % [head, what]
	return ""

## Davranış anı (gömülür, çanı kaldırır, ışığı boğar...): canavarın kendi olayı, yoksa genel canavarınki.
func _did(what: String, at: Vector3, data: Dictionary) -> void:
	audio.event(of(data.get("id", ""), what), at)

## Vuruş maddeye göre; ara sıra canavar da bağırır.
func struck(at: Vector3, _amount: float) -> void:
	for i: int in swarm.count():
		if swarm.pos[i] == at:
			audio.event(of(swarm.kind[i], "vurulur"), at)
			if swarm.hp[i] > 0.0 and rng.randf() < 0.45:
				audio.event(of(swarm.kind[i], "acir"), at, 0.0, _size(i))
			return
	audio.event("canavar_vurulur", at)

## Boss'un kendi olayı (vellum_darbe); boss yoksa Bekçi'ninki.
func boss(what: String) -> String:
	var i: int = swarm.boss_index()
	return of(swarm.kind[i] if i >= 0 else "BOS_001", what)

## Şampiyon ve benzersiz daha iri: sesi kalın.
func _size(i: int) -> float:
	return [1.0, 0.86, 0.78][swarm.champion[i]] if not swarm.defs[swarm.kind[i]].has("evre_esikleri") else 1.0

func tick(delta: float) -> void:
	_fly()
	_wait += delta
	if _wait < BEAT:
		return
	var step := _wait
	_wait = 0.0
	var hero: Vector3 = main.player.position
	for i: int in swarm.count():
		var d: Dictionary = swarm.look[i]
		# Görünüm hafızasını swarm_anim.gd doldurur; boşken dokunulmaz (4. perde yön ve yeri önceden yazar: `clip` gelene dek beklenir).
		if d.has("clip") and (swarm.pos[i] as Vector3).distance_to(hero) < RANGE + swarm.girth(i) * 8.0:
			_watch(i, d, step)
	if swarm.slams.size() > _slams:
		var boss: int = swarm.boss_index()
		audio.event("bekci_kaldirir", swarm.pos[boss] if boss >= 0 else swarm.slams[-1]["pos"])
	_slams = swarm.slams.size()

func _watch(i: int, d: Dictionary, step: float) -> void:
	var kind: String = swarm.kind[i]
	var at: Vector3 = swarm.pos[i]
	var rule := plan(kind)
	if not d.has("ses_at"):
		d["ses_at"] = at
		d["ses_yol"] = rng.randf() * float(rule["adim"])
		d["ses_bos"] = rng.randf_range(1.0, rule["bosta"][1])
		d["ses_uyanik"] = 0
		d["ses_evre"] = swarm.phase[i]
		d["ses_klip"] = d["clip"]
	if swarm.falling[i] > 0.0:
		return
	if swarm.awake[i] != d["ses_uyanik"]:
		d["ses_uyanik"] = swarm.awake[i]
		if swarm.awake[i]:
			audio.event(of(kind, "uyanir"), at, 0.0, _size(i))
	var walked := at.distance_to(d["ses_at"])
	d["ses_at"] = at
	d["ses_yol"] += walked if walked < 1.5 else 0.0
	if d["ses_yol"] >= float(rule["adim"]):
		d["ses_yol"] = 0.0
		audio.event(of(kind, "adim"), at, 0.0, _size(i))
	# Uyuyan öbek kendi kendine homurdanır: yeri görülmeden duyulur. Uyanık olan daha az oyalanır.
	d["ses_bos"] -= step * (1.0 if swarm.awake[i] == 0 or kind.begins_with("BOS") else 0.5)
	if d["ses_bos"] <= 0.0:
		d["ses_bos"] = rng.randf_range(rule["bosta"][0], rule["bosta"][1])
		audio.event(of(kind, "bosta"), at, 0.0, _size(i))
	var data: Dictionary = swarm.defs[kind]
	if data.has("hucum_hizi") and swarm.phase[i] != d["ses_evre"]:
		if swarm.phase[i] > 0:
			if not data.has("sekme"): # Kütüğün kendi sesi `did`ten gelir.
				var act := "hazirlanir" if swarm.phase[i] == 1 else "hucum" # Kendi sesi yoksa Toslayan'ınki.
				audio.event("%s_%s" % [rule["ad"] if audio.rules.has("%s_%s" % [rule["ad"], act]) else "toslayan", act], at, 0.0, _size(i))
	d["ses_evre"] = swarm.phase[i]
	if d["clip"] != d["ses_klip"]:
		d["ses_klip"] = d["clip"]
		if d["clip"] == "attack" and not data.has("menzil"):
			audio.event(of(kind, "saldirir"), at, 0.0, _size(i))
		elif d["clip"] == "cast" and data.has("evre_esikleri"):
			audio.event(of(kind, "cagirir"), at)

## Gözcü mermileri: çıkışı ve bittiği yer.
func _fly() -> void:
	_round += 1
	for shot: Dictionary in swarm.shots:
		if not shot.has("ses"):
			if shot.get("cizim", "") in ["", "ses"]: # Sayfa ve zarfın sesi hamlesiyle gelir.
				audio.event("gozcu_atar", shot["pos"])
			_shots.append(shot)
		shot["ses"] = _round
	for n in range(_shots.size() - 1, -1, -1):
		if _shots[n]["ses"] != _round:
			if _shots[n]["left"] > 0.0:
				audio.event("gozcu_mermi_carpar", _shots[n]["pos"])
			_shots.remove_at(n)
