#!/usr/bin/env bash
# Ses günlüğü tutan kopyayı kurar ve bir betiği onda koşturur (asıl ağaca dokunmaz):
#   bash tools/ses/gunluk.sh /tmp/gunluk/k1.log tools/ses/gez.gd -- 30 MAP_009 MAP_001     (KAHRAMAN=CHR_002 seçilebilir)
#   python3 tools/ses/gunluk.py /tmp/gunluk/k1.log ; python3 tools/ses/gunluk.py --karis /tmp/k.wav 40 25 /tmp/gunluk/k1.log
# Kopyadaki audio.gd oyun saatiyle (kare / 60) çalışır: --fixed-fps ile hızlı koşsa da beklemeler gerçek oyundaki gibidir.
S=$(cd "$(dirname "$0")/../.." && pwd); D=${SES_KOPYA:-/tmp/ses_kopya}; L=$1; shift
mkdir -p "$D" "$(dirname "$L")"
(cd "$S" && tar cf - --exclude=./.git $([ -d "$D/.godot" ] && echo "game data tests tools localization assets/audio" || echo .)) | tar xf - -C "$D"
cd "$D" || exit 1
python3 - <<'P'
import re
p='game/scripts/core/audio.gd'; t=open(p).read()
t=t.replace("Time.get_ticks_msec()","int(Engine.get_process_frames()*1000.0/60.0)")
t=t.replace("func event(what: String","func event(what: String, at := Vector3.INF, boost := 0.0, pitch := 1.0) -> bool:\n\tvar ok := _event(what, at, boost, pitch)\n\tvar full := what\n\tif voice != \"\" and rules.has(voice + \"_\" + what):\n\t\tfull = voice + \"_\" + what\n\tnote([\"E\", what if full == what else full, 1 if ok else (0 if rules.has(full) else -1), snappedf(at.distance_to(listener.position), 0.1) if listener and at != Vector3.INF else -1.0])\n\treturn ok\n\nvar _log: FileAccess\nfunc note(row: Array) -> void:\n\tif _log == null and OS.has_environment(\"SES_LOG\"):\n\t\t_log = FileAccess.open(OS.get_environment(\"SES_LOG\"), FileAccess.WRITE)\n\tif _log:\n\t\t_log.store_line(JSON.stringify([Engine.get_process_frames(), region_name, music_box.mood] + row))\n\nfunc _event(what: String",1)
t=t.replace("\tif stream == null or i < 0:\n\t\treturn\n","\tif stream == null or i < 0:\n\t\tnote([\"X\", job[\"ad\"], job[\"dosya\"], stream == null])\n\t\treturn\n",1)
t=t.replace("\tp.play()\n\t_tags[i]","\tp.play()\n\tnote([\"V\", job[\"ad\"], job[\"dosya\"], snappedf(p.volume_db, 0.1), snappedf(float(job[\"yan\"]), 0.01), snappedf(p.pitch_scale, 0.001), i, int(_tags[i][\"son\"]) > now])\n\t_tags[i]",1)
t=t.replace("func play(id: String, pitch := 1.0) -> void:\n","func play(id: String, pitch := 1.0) -> void:\n\tnote([\"P\", id, files_of(id).size()])\n",1)
t=t.replace("func _process(_delta: float) -> void:\n","func _process(_delta: float) -> void:\n\tif Engine.get_process_frames() % 6 == 0:\n\t\tvar m := {}\n\t\tfor id: String in music_box._layers:\n\t\t\tm[id] = snappedf(music_box._layers[id][\"calar\"].volume_db, 0.1)\n\t\tfor o: Dictionary in music_box._old:\n\t\t\tm[\"eski:\" + o[\"calar\"].stream.resource_path.get_file().get_basename()] = snappedf(o[\"calar\"].volume_db, 0.1)\n\t\tfor id: String in ambience._beds:\n\t\t\tm[\"y:\" + id] = snappedf(ambience._beds[id][\"calar\"].volume_db, 0.1)\n\t\tnote([\"M\", m, snappedf(music_box._sting_left, 0.1)])\n",1)
t=t.replace(' and _voices[i].playing','').replace(' or not _voices[i].playing','')
open(p,'w').write(t)
P
XDG_DATA_HOME=$(mktemp -d) SES_LOG=$L timeout 900 godot --headless --fixed-fps 60 --script "$@" 2>&1 | grep -E "SCRIPT ERROR|SES GEZİSİ|SONUC"
