extends RefCounted
## Tuzağın oynayan parçası (GDD 07). Biçimi verideki `oynama` söyler; yeni tuzak kod istemez. `w`: traps.gd.
## yuksel: [dinlenme, kurulu, vuran y, hız] yerden çıkar (diken, el, kök). `yokla`: boştayken kıpırdayan payı.
## sis: şişer, patlayınca buruşur, dinlenirken dolar. in: [asılı y] yukarıdan iner (sarkıt, pres). alev: boyu uzar. sallan: sarkaç. kapak: menteşe.
## don: [boy] kendi ekseninde döner, uyarıda yükselir (burgaç). vur: [asılı y] döngüde titrer, birden iner, ağır ağır kalkar (pres).

const Air := preload("res://game/scripts/map/air.gd")

static func pose(w: Node3D, trap: Dictionary, data: Dictionary, delta: float) -> void:
	var part: Node3D = trap["part"]
	var move: Dictionary = data["oynama"]
	trap["nabiz"] = float(trap.get("nabiz", trap["tile"])) + delta
	var beat: float = trap["nabiz"]
	match move["tur"]:
		"yuksel":
			var rows: Array = move["y"]
			var goal: float = {"kuruldu": rows[1], "cikti": rows[2]}.get(trap["phase"], rows[0])
			if move.has("yokla"): # Boştayken de parmak uçları yoklar; uyarıda bilekler çıkar.
				if goal == rows[0] and trap["phase"] == "":
					goal += float(move["yokla"]) * maxf(sin(beat * 0.9), 0.0)
				var grip := sin(beat * (22.0 if trap["phase"] == "kuruldu" else 7.0)) * (0.05 if trap["phase"] in ["kuruldu", "cikti"] else 0.0)
				part.rotation = Vector3(grip, grip * 1.5, -grip)
			part.position.y = goal if delta == 0.0 else move_toward(part.position.y, goal, delta * float(move["hiz"][1] if trap["phase"] == "cikti" else move["hiz"][0]))
			part.visible = part.position.y > float(rows[0]) + 0.02 or not move.has("yokla")
		"sis":
			var big := 1.0 + 0.025 * sin(beat * 1.6)
			match trap["phase"]:
				"kuruldu":
					var k: float = 1.0 - clampf(trap["time"] / float(data["gecikme"]), 0.0, 1.0)
					big = 1.0 + 0.4 * k * k + 0.05 * k * sin(beat * 38.0)
				"cikti":
					big = 0.34
				"dinlen":
					big = lerpf(1.0, 0.38, clampf(trap["time"] / float(data["dinlen"]), 0.0, 1.0))
			var now: float = big if delta == 0.0 else lerpf(part.scale.x, big, minf(delta * (26.0 if trap["phase"] == "cikti" else 12.0), 1.0))
			part.scale = Vector3(now, now * (0.55 if trap["phase"] == "cikti" else 1.0), now)
		"in":
			var high: float = move["y"]
			match trap["phase"]:
				"kuruldu": # Raf titrer; son anda iner.
					var left: float = trap["time"]
					part.position = Vector3(sin(beat * 47.0) * 0.035, high - (high * pow(1.0 - left / 0.16, 2.0) if left < 0.16 else 0.0), cos(beat * 53.0) * 0.03)
					part.scale = Vector3.ONE
				"cikti":
					part.position = Vector3.ZERO
				"dinlen": # Kırılıp batar, sonra rafta yeniden uzar.
					var k: float = 1.0 - clampf(trap["time"] / float(data["dinlen"]), 0.0, 1.0)
					if k < 0.35:
						part.position = Vector3(0, -k * 5.0, 0)
					else:
						part.position = Vector3(0, high, 0)
						part.scale = Vector3.ONE * smoothstep(0.35, 1.0, k)
				_:
					part.position = Vector3(0, high, 0)
					part.scale = Vector3.ONE
			part.visible = part.scale.y > 0.02 and part.position.y > -1.6
		"don":
			var quiet: float = float(data["aralik"]) - float(data["aktif"])
			var warn: float = clampf((trap["time"] - quiet + float(data["uyari"])) / float(data["uyari"]), 0.0, 1.0)
			var gone: float = clampf(trap["time"] / 0.5, 0.0, 1.0)
			var big: float = lerpf(0.0 if gone >= 1.0 else 1.0 - gone, 1.0, warn * warn)
			part.rotation.y += delta * (0.7 + 9.0 * warn)
			part.scale = Vector3(0.35 + 0.65 * big, 0.12 + 0.88 * big + (0.12 * sin(beat * 19.0) if trap["time"] >= quiet else 0.0), 0.35 + 0.65 * big) * float(move.get("boy", 1.0))
			part.position.y = float(move.get("y", 0.0)) * big
		"vur":
			var quiet: float = float(data["aralik"]) - float(data["aktif"])
			var high: float = move["y"]
			var left: float = quiet - trap["time"]
			if left <= 0.0:
				part.position = Vector3.ZERO
			elif left < 0.1:
				part.position = Vector3(0, high * left / 0.1, 0)
			elif left < float(data["uyari"]): # Son kez kalkar ve titrer.
				part.position = Vector3(sin(beat * 47.0) * 0.02, high + 0.12 * (1.0 - left / float(data["uyari"])), 0)
			else:
				part.position = Vector3(0, high * minf(trap["time"] / 1.1, 1.0), 0)
		"alev":
			if delta == 0.0 and data.get("gorunus", "") == "buhar":
				(part as MeshInstance3D).material_override = Air.shader("buhar")
			var quiet: float = float(data["aralik"]) - float(data["aktif"])
			var high := 0.0
			if trap["time"] >= quiet:
				high = 1.0 + 0.15 * sin(trap["time"] * 23.0)
			elif trap["time"] >= quiet - w.WARN and data.get("gorunus", "") != "buhar": # Buharın uyarısı sızıntı ve kıvılcımdır (traps_fx.gd).
				high = 0.18 + 0.05 * sin(trap["time"] * 40.0)
			part.visible = high > 0.0
			part.scale = Vector3(1.0, maxf(high, 0.01), 1.0)
		"sallan":
			var before := part.rotation.z
			part.rotation.z = w._angle(trap)
			if signf(before) != signf(part.rotation.z) and delta > 0.0 and data.has("gorunus"):
				w.Fx.passed(w, trap, data)
		"kapak":
			var open := 0.0
			if trap["mektup"] > 0:
				open = 1.25
			elif trap["time"] >= float(data["aralik"]) - float(data["uyari"]):
				open = 0.25 + 0.2 * absf(sin(trap["time"] * 26.0))
			part.rotation.x = move_toward(part.rotation.x, -open, maxf(delta, 0.001) * 9.0)
