"""Ses kapsamı: koddaki olay adları <-> data/ses_olaylari.json <-> dosyalar. python3 tools/ses/kapsam.py
Üç soru: kodun söylediği her adın kuralı var mı, her kurala bir yerden ulaşılıyor mu, her sesi bir kural ya da çağrı kullanıyor mu."""
import json, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
CFG = json.loads((ROOT / "data/ses_olaylari.json").read_text(encoding="utf-8"))
RULES = CFG["olaylar"]
CODE = {p: p.read_text(encoding="utf-8") for p in (ROOT / "game").rglob("*.gd")}
ALL = "\n".join(CODE.values())
tekil_adlari = {t[0] for b in CFG["bolgeler"].values() for t in b["tekil"]}
# Bilerek sessiz anlar: gerekçesiyle.
SESSIZ = {
    "fener": "devrilen fenerin sesi yıkımdan gelir (fener_kirilir)", "uyan": "her canavar kendi `_uyanir`ıyla duyulur", "uyari": "yalnız yerdeki gölge; hamlenin kendi sesi vardır",
    "cagri_sozu": "söz yazıdır; ses `_hamle_`den gelir", "katlanir": "mudur_hamle_isinlan_vur aynı anda çalar", "etki_": "ad çalışırken kurulur", "hamle_": "ad çalışırken kurulur",
    "kuf_birakir": "trait_fx: kuf", "ayna_acik": "trait_fx: ayna_hazir uyarısında duyulur", "ikiz_ayrilir": "trait_fx: ikiz", "ikiz_olur": "trait_fx: ikiz",
    "durus": "say: zaman_durur", "dalga_indi": "say: dalga_iner", "spor_puf": "say: kese_puf", "kul_yagmuru": "say: kul_iner", "ayaz_doldu": "say: dis_takirdar",
    "suya_dustu": "say: suya_duser", "perdeden_gecti": "say: perde_gecilir", "fener_yandi": "say: fitil_tutusur", "sapka": "say: sapka_firlatir",
    "kullan": "`_salinir` aynı anda çalar", "nova": "`_salinir` aynı anda çalar", "kur": "`_salinir` aynı anda çalar", "nefes": "`_salinir` uzun nefestir", "alan_ac": "`_salinir` aynı anda çalar",
    "iz": "atılmanın sesi sürer", "toprak": "nine_kazar", "kazar": "SKL tünelinin salınması sürer", "lokma": "yarım saniyede bir iyileşme: sayı ve ışık yeter"}
YEDEK = {"yetenek_yukle"}  # Bekleyen kural: yüklenen yetenek gelirse


def data_words():
    """Veri dosyalarındaki bütün kelimeler: hamlenin `olay`ı, tuzağın `ses`i gibi adlar veriden gelir."""
    out = set()
    def walk(v):
        if isinstance(v, dict):
            for k, w in v.items(): out.add(k); walk(w)
        elif isinstance(v, list):
            for w in v: walk(w)
        elif isinstance(v, str): out.add(v)
    for p in (ROOT / "data").rglob("*.json"):
        if p.name not in ("ses_olaylari.json", "id_registry.json", "id_lock.json") and p.parent.name != "audio":
            walk(json.loads(p.read_text(encoding="utf-8")))
    return out


def said(kind):
    """`kind.emit("ad"` ile söylenen adlar -> ilk yeri."""
    out = {}
    for p, text in CODE.items():
        for m in re.finditer(r"\b%s\.emit\(\"([a-z_0-9]+)\"" % kind, text):
            out.setdefault(m[1], f"{p.name}:{text[:m.start()].count(chr(10)) + 1}")
    return out


def bak():
    out = []
    words = data_words()
    literal = set(re.findall(r'"([a-zA-Z_0-9]+)"', ALL)) | words
    stems = set(re.findall(r'"([a-zA-Z_]+_)(?:%[ds])?"', ALL))  # "bulasir_" + tür gibi kurulan adlar
    heads = [c["ad"] for c in CFG["canavarlar"].values()]
    voices = {json.loads(p.read_text(encoding="utf-8")).get("govde", {}).get("ses", "") for p in (ROOT / "data/characters").glob("*.json")} - {""}
    skills = {p.stem: json.loads(p.read_text(encoding="utf-8")).get("davranis", "") for p in (ROOT / "data/skills").glob("SKL_*.json")}
    used = set()
    # 1. Doğrudan adlar
    for p, text in CODE.items():
        for m in re.finditer(r'(?:Audio|audio|"\))\.event\("([a-z_0-9]+)"[,)]', text):
            if m[1] not in RULES: out.append(f"kural yok: event(\"{m[1]}\") {p.name}")
    for what, where in said("did").items():
        if f"canavar_{what}" not in RULES and not any(f"{h}_{what}" in RULES for h in heads) and what not in RULES and what not in SESSIZ:
            out.append(f"kural yok: did \"{what}\" {where}")
    for what, where in said("acted").items():
        if f"yetenek_{what}" not in RULES and what not in SESSIZ:
            miss = [s for s, d in skills.items() if f"{s}_{what}" not in RULES and f"{d}_{what}" not in RULES]
            if len(miss) == len(skills): out.append(f"kural yok: acted \"{what}\" {where}")
    for what, where in said("heard").items():
        if what not in RULES and not what.endswith("_"): out.append(f"kural yok: heard \"{what}\" {where}")
    # 2. Veri başvuruları
    for name, rule in RULES.items():
        for layer in rule.get("katman", []):
            used.add(layer[0])
            if layer[0] not in RULES: out.append(f"katman kuralı yok: {name} -> {layer[0]}")
        for k in rule["ses"] + rule.get("kapsar", []):
            if not (ROOT / f"data/audio/{k}.json").exists(): out.append(f"ses yok: {name} -> {k}")
    for t in tekil_adlari:
        if t not in RULES: out.append(f"tekil kuralı yok: {t}")
    for look, b in CFG["bolgeler"].items():
        if "adim_" + b["zemin"] not in RULES: out.append(f"zemin kuralı yok: {look} adim_{b['zemin']}")
        used.add("adim_" + b["zemin"])
    used |= tekil_adlari | set(CFG["kusanma"].values())
    # 3. Ulaşılmayan kurallar
    tails = {t for t in literal}
    for name in RULES:
        if name in used or name in literal: continue
        parts = name.split("_")
        ok = name in YEDEK or any(name.startswith(x) and (name[len(x):] in literal or name[len(x):].isdigit()) for x in stems)
        for n in range(1, len(parts)):
            head, tail = "_".join(parts[:n]), "_".join(parts[n:])
            if head in heads and tail in tails | {"olur", "vurulur", "acir", "uyanir", "adim", "bosta", "saldirir", "cagirir", "darbe", "evre"}: ok = True
            if head in voices and (tail in tails or tail in RULES): ok = True
            if tail.startswith(("hamle_", "etki_")) and tail.split("_", 1)[1] in tails and head in heads: ok = True
            if head in ("ekran_ac", "ekran_kapa"): ok = True  # Ekranın düğüm adı main.tscn'dedir
            if (head in skills or head in skills.values()) and tail in tails | {"salinir", "carpar"}: ok = True
            if head == "yetenek" and tail in tails: ok = True
            if head in ("kirilir", "dalga", "can", "ekran_ac", "ekran_kapa", "adim") and tail in tails | {str(k) for k in range(9)}: ok = True
        if not ok: out.append(f"ulaşılmayan kural: {name} {RULES[name]['ses']}")
    # 4. Kullanılmayan ses
    text = ALL + json.dumps(CFG) + "".join(p.read_text(encoding="utf-8") for p in (ROOT / "data").rglob("*.json") if p.parent.name != "audio" and not p.name.startswith("id_"))
    for p in sorted((ROOT / "data/audio").glob("*.json")):
        if p.stem not in text: out.append(f"kullanılmayan ses: {p.stem} {json.loads(p.read_text(encoding='utf-8'))['ad'][:50]}")
    return out


if __name__ == "__main__":
    rows = bak()
    print("\n".join(rows))
    print(f"{len(RULES)} kural, {len(rows)} uyarı")
    sys.exit(1 if rows else 0)
