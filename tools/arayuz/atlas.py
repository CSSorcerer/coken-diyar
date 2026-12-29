"""Arayüz atlası ve teması: cerceve.py + simgeler.py + figur.py çıktılarını tek 2048 atlasa toplar.
python3 tools/arayuz/atlas.py  -> assets/arayuz/atlas.webp, data/arayuz.json (ad -> yer), assets/arayuz/tema.tres
python3 tools/arayuz/atlas.py --kahraman CHR_002 -> assets/arayuz/kahraman_CHR_002.webp: o sınıfın yetenek ve silah simgeleri, yürüyen resmi (yalnız gerekince yüklenir, web'de ayrı iner).
python3 tools/arayuz/atlas.py --portre -> kahraman_portre.webp: bütün sınıfların portresi (ana pakette kalır: kahraman ekranı paketsiz de çalışır).
Eksik simge varsa önce simgeler.py çalıştırılır. Tek atlas = az çizim çağrısı (GDD 11)."""
import json, pathlib, subprocess, sys
import numpy as np
from PIL import Image
from boya import *
import cerceve

HERE = pathlib.Path(__file__).resolve().parent; ROOT = HERE.parents[1]; ART = ROOT / "build/arayuz"; OUT = ROOT / "assets/arayuz"
SIZE, PAD = 2048, 3

FRAMES = ("panel", "kagit", "tahta", "odak", "ipucu", "kemer", "etiket", "yuva", "cubuk", "cubuk_boss", "kaydir_yol", "kaydir_tut", "surgu_yol") # Uzayan parçalar: ayrı, küçültmesiz doku (döşeme dikişi görünmesin).
def is_frame(name): return name in FRAMES or name.split("_")[0] in ("dugme", "satir", "nad")

def outline(a, r=1.6, power=0.85, color="0a0710"):
    """Koyu kontur: simge her zeminde okunur."""
    al = np.clip(blur(np.pad(a[..., 3], 8), r)[8:-8, 8:-8] * 2.4, 0, 1) * power
    return over(np.dstack([np.ones(al.shape + (3,)) * rgb(color), al]), a)

def active(id_):
    return json.loads((ROOT / "data/skills" / (id_ + ".json")).read_text()).get("tur") == "aktif"

def icon(path):
    """Render -> elle boyanmış simge: küçült, tonu kıs, kontur ve gölge ver."""
    a = from_image(Image.open(path)); h, w = a.shape[:2]; a = fit(a, w // 2, h // 2)
    if path.stem.startswith("SKL_"):
        vig = np.hypot(*[g / (w / 4) - 1 for g in grid(w // 2, h // 2)]); a = grade(a, 0.95, 0.95); a[..., :3] *= np.clip(1.25 - vig * 0.55, 0.3, 1)[..., None]
        if active(path.stem): a[..., 3] *= cover(disc(*grid(w // 2, h // 2), w / 4, h / 4, w / 4 - 1)) # Aktif yetenek yuvarlak, pasif kare.
        return a
    a[..., :3] = np.clip(a[..., :3], 0, 1) ** 1.12
    a = grade(a, 0.96, 0.9, (1.0, 0.98, 0.95)); m = 3
    small = np.zeros_like(a); inner = fit(a, a.shape[1] - 2 * m, a.shape[0] - 2 * m); small[m:-m, m:-m] = inner
    return shadow(outline(small), 1.6, 1, 2, 0.5)

def hollow(a):
    """Boş yuvanın deriye basılı gölgesi."""
    g = a[..., :3].mean(-1); s = shade(blur(g * 5 + a[..., 3] * 3, 0.7), np.ones(a.shape[:2] + (3,)) * rgb("7a6350"), a[..., 3] * 0.42, 0, 1.0, wear=0.2, ambient=0.3); return s

def owner(stem):
    """Simgenin sınıfı; ortak simgede ""."""
    if "_CHR_" in stem: return stem[stem.index("CHR_"):][:7]
    f = next((ROOT / "data").glob("*/%s.json" % stem), None)
    d = json.loads(f.read_text()) if f else {}
    return d.get("resim", d.get("sinif", "")) # `resim`: ortak atlasa sığmayan eşyaların kendi atlası (ESYA).

def pieces(who=""):
    out, margin = {}, {}
    for name, make in cerceve.PARTS.items() if not who else ():
        a, m = make(); out[name] = a
        if m: margin[name] = list(m)
    for f in sorted(ART.glob("*.png")):
        if owner(f.stem) != who: continue
        if f.stem.startswith("yuruyen"):
            strip = from_image(Image.open(f)); n = strip.shape[1] // 96
            for k in range(n): out["yuruyen%s_%d" % (f.stem[7:], k)] = outline(fit(strip[:, k * 96:k * 96 + 96], 56, 56), 1.0, 0.8)
        elif f.stem.split("_CHR")[0] in ("portre", "boy"): a = from_image(Image.open(f)); out[f.stem] = outline(fit(a, a.shape[1] * 11 // 20, a.shape[0] * 11 // 20), 1.6)
        else: out[f.stem] = icon(f)
        if f.stem.startswith("yuva_"): out["bos_" + f.stem[5:]] = hollow(fit(out[f.stem], out[f.stem].shape[1] * 3 // 4, out[f.stem].shape[0] * 3 // 4))
    return out, margin

def glass(n=256):
    """Küre gölgelendiricisinin dokusu: R akan leke, G camın çatlakları (merkezden yayılan), B ince kabarcık lekesi."""
    x, y = grid(n, n); rng = np.random.default_rng(4); d = np.full((n, n), 1e9); cx, cy = n * 0.62, n * 0.36
    for k in range(11):
        a, px, py = k * 2 * np.pi / 11 + rng.random() * 0.4, cx, cy
        for s in range(10):
            a += (rng.random() - 0.5) * 0.7; L = n * (0.05 + 0.05 * rng.random()); qx, qy = px + np.cos(a) * L, py + np.sin(a) * L; d = np.minimum(d, seg(x, y, (px, py), (qx, qy)) + s * 0.3)
            if rng.random() < 0.4: b = a + rng.choice([-1, 1]) * 0.9; d = np.minimum(d, seg(x, y, (qx, qy), (qx + np.cos(b) * L * 0.9, qy + np.sin(b) * L * 0.9)) + s * 0.3 + 0.8)
            px, py = qx, qy
    to_image(np.dstack([noise(n, n, 90, 5, 5), np.clip(d / 24, 0, 1), noise(n, n, 22, 6, 3), np.ones((n, n))])).convert("RGB").save(OUT / "cam.webp", lossless=True)

def pack(parts, SIZE):
    """Raf dizilimi; kenar pikseli dışarı taşırılır (küçültmede komşu parça sızmasın)."""
    sheet, spots = np.zeros((SIZE, SIZE, 4)), {}; x = y = PAD; tall = 0
    for name in sorted(parts, key=lambda n: (-parts[n].shape[0], n)):
        a = parts[name]; h, w = a.shape[:2]
        if x + w + PAD > SIZE: x, y, tall = PAD, y + tall + 2 * PAD, 0
        if y + h + PAD > SIZE: sys.exit("ATLAS DOLDU: %s sığmadı. simgeler.py'de hücre boyunu (cell) küçült." % name)
        sheet[y - PAD:y + h + PAD, x - PAD:x + w + PAD] = np.pad(a, ((PAD, PAD), (PAD, PAD), (0, 0)), "edge"); spots[name] = [x, y, w, h]
        x += w + 2 * PAD; tall = max(tall, h)
    used = y + tall + PAD; high = -(-used // 128) * 128 # Boş alt kısım belleğe yazılmasın.
    return sheet[:high], spots, used

def theme(spots, margin):
    """Godot Theme dosyası: bütün denetimler atlastan çizilir."""
    boxes, lines = {}, []
    def box(name, pad, grow=0, tint=None, fit_=2):
        key = "k_%s_%d" % (name, len(boxes)); x, y, w, h = spots[name]; m = margin.get(name, (0, 0, 0, 0)); b = ['[sub_resource type="StyleBoxTexture" id="%s"]' % key, 'texture = ExtResource("%s")' % ("cerceve" if is_frame(name) else "atlas"), "region_rect = Rect2(%d, %d, %d, %d)" % (x, y, w, h)]
        b += ["texture_margin_%s = %.1f" % (s, v) for s, v in zip(("left", "top", "right", "bottom"), m)] + ["content_margin_%s = %.1f" % (s, v) for s, v in zip(("left", "top", "right", "bottom"), pad)]
        b += ["expand_margin_%s = %.1f" % (s, grow) for s in ("left", "top", "right", "bottom")] if grow else []
        b += ["axis_stretch_horizontal = %d" % fit_, "axis_stretch_vertical = %d" % fit_] + (["modulate_color = Color(%s)" % tint] if tint else [])
        boxes[key] = "\n".join(b); return 'SubResource("%s")' % key
    def col(h, a=1.0): r = rgb(h); return "Color(%.3f, %.3f, %.3f, %.2f)" % (*r, a)
    def put(kind, group, **kw): lines.extend("%s/%s/%s = %s" % (kind, group, k, v) for k, v in kw.items())
    cream, gold, ink = col("eadfc4"), col("ffd58a"), col("2b1a12")
    for kind, art, tones, pad in (("Button", "dugme", (cream, gold, col("ffc070"), col("9a8f80", .75)), (24, 8, 24, 10)), ("Satir", "satir", (ink, col("5a1410"), ink, col("3a3028", .85)), (18, 6, 18, 8)), ("Muhur", "muhur", (cream, gold, cream, col("8a8078")), (4, 4, 4, 4))):
        put(kind, "styles", normal=box(art + "_normal", pad), hover=box(art + "_ust", pad), pressed=box(art + "_bas", pad), disabled=box(art + "_soluk", pad), focus=box("odak", pad, 4))
        put(kind, "colors", font_color=tones[0], font_hover_color=tones[1], font_pressed_color=tones[2], font_disabled_color=tones[3], font_focus_color=tones[1], font_hover_pressed_color=tones[2])
        put(kind, "constants", outline_size=0, icon_max_width=0, h_separation=8, align_to_largest_stylebox=1)
        if kind != "Button": put(kind, "", base_type='&"Button"')
    empty = 'SubResource("bos")'; put("Duz", "", base_type='&"Button"'); put("Duz", "styles", normal=empty, hover=empty, pressed=empty, disabled=empty, focus=box("odak", (0, 0, 0, 0), 4))
    put("Label", "colors", font_color=cream, font_shadow_color=col("050308", .85)); put("Label", "constants", shadow_offset_x=1, shadow_offset_y=2, line_spacing=1)
    for name, c, size, font, sh in (("Baslik", col("f2c878"), 34, "baslik", .9), ("Murekkep", ink, 18, None, 0), ("MurekkepBaslik", col("4a140e"), 28, "baslik", 0), ("Soluk", col("b9ab92"), 15, None, .8)):
        put(name, "", base_type='&"Label"'); put(name, "colors", font_color=c, font_shadow_color=col("050308", sh)); put(name, "font_sizes", font_size=size)
        if font: put(name, "fonts", font='SubResource("baslik")')
    for name, art, pad in (("PanelContainer", "panel", (30,) * 4), ("Kagit", "kagit", (30, 26, 30, 28)), ("Tahta", "tahta", (30,) * 4), ("Ipucu", "ipucu", (22, 16, 22, 18)), ("Etiket", "etiket", (18, 4, 10, 6))):
        put(name, "styles", panel=box(art, pad))
        if name != "PanelContainer": put(name, "", base_type='&"PanelContainer"')
    put("Panel", "styles", panel=box("panel", (0,) * 4)); put("TooltipPanel", "styles", panel=box("ipucu", (16, 9, 16, 11))); put("TooltipLabel", "colors", font_color=cream); put("TooltipLabel", "font_sizes", font_size=17)
    put("PopupMenu", "styles", panel=box("ipucu", (14, 10, 14, 10)), hover=box("satir_ust", (8, 4, 8, 4))); put("PopupMenu", "colors", font_color=cream, font_hover_color=ink)
    for bar, a in (("VScrollBar", 0), ("HScrollBar", 0)): put(bar, "styles", scroll=box("kaydir_yol", (9, 8, 9, 8)), grabber=box("kaydir_tut", (0,) * 4), grabber_highlight=box("kaydir_tut", (0,) * 4, 0, "1.4, 1.2, 0.9, 1"), grabber_pressed=box("kaydir_tut", (0,) * 4, 0, "0.8, 0.7, 0.6, 1"))
    put("HSlider", "styles", slider=box("surgu_yol", (4, 9, 4, 9), 0, None, 1), grabber_area=box("surgu_yol", (4, 9, 4, 9), 0, "1.5, 1.0, 0.6, 1", 1), grabber_area_highlight=box("surgu_yol", (4, 9, 4, 9), 0, "1.7, 1.2, 0.7, 1", 1)); put("HSlider", "icons", grabber='SubResource("tut")', grabber_highlight='SubResource("tut_ust")', grabber_disabled='SubResource("tut")')
    put("LineEdit", "styles", normal=box("satir_normal", (18, 8, 18, 8)), focus=box("odak", (18, 8, 18, 8), 3), read_only=box("satir_soluk", (18, 8, 18, 8))); put("LineEdit", "colors", font_color=ink, caret_color=col("8e1f1c"), font_placeholder_color=col("5a4a38", .7), selection_color=col("8e1f1c", .35))
    put("ProgressBar", "styles", background=box("cubuk", (0,) * 4), fill=box("cubuk_dolgu", (0,) * 4)); put("HSeparator", "styles", separator=box("surgu_yol", (0,) * 4, 0, None, 1)); put("HSeparator", "constants", separation=16)
    head = ['[gd_resource type="Theme" format=3]', "", '[ext_resource type="Texture2D" path="res://assets/arayuz/atlas.webp" id="atlas"]', '[ext_resource type="Texture2D" path="res://assets/arayuz/cerceve.webp" id="cerceve"]', '[ext_resource type="FontFile" path="res://assets/arayuz/GrenzeGotisch.ttf" id="gotik"]', '[ext_resource type="FontFile" path="res://assets/arayuz/AlegreyaSans-Medium.ttf" id="duz"]', "",
        '[sub_resource type="StyleBoxEmpty" id="bos"]', "", '[sub_resource type="FontVariation" id="baslik"]', 'base_font = ExtResource("gotik")', "variation_opentype = {\n2003265652: 600\n}", "opentype_features = {\n1819178349: 1,\n1936928817: 1\n}", 'fallbacks = [ExtResource("duz")]', "", '[sub_resource type="FontVariation" id="yazi"]', 'base_font = ExtResource("duz")', "opentype_features = {\n1819178349: 1\n}", ""] # lnum: düz rakam, ss01: okunaklı büyük harf
    for key, name in (("tut", "surgu_tut"), ("tut_ust", "surgu_ust")): head += ['[sub_resource type="AtlasTexture" id="%s"]' % key, 'atlas = ExtResource("atlas")', "region = Rect2(%d, %d, %d, %d)" % tuple(spots[name]), ""]
    body = "\n\n".join(boxes.values()); rows = sorted(l.replace("//base_type", "/base_type") for l in lines)
    (OUT / "tema.tres").write_text("\n".join(head) + "\n" + body + '\n\n[resource]\ndefault_font = SubResource("yazi")\ndefault_font_size = 18\n' + "\n".join(rows) + "\n")

def hero_sheet(who):
    """Sınıfın kendi küçük atlası: ortak atlas dolmaz, başka sınıf oynanırken belleğe girmez."""
    subprocess.run([sys.executable, str(HERE / "simgeler.py"), "--kahraman", who], check=True, stdout=subprocess.DEVNULL)
    if who.startswith("CHR_") and not (ART / f"portre_{who}.png").exists(): subprocess.run([sys.executable, str(HERE / "figur.py"), who], check=True, stdout=subprocess.DEVNULL)
    parts, _ = pieces(who); parts = {n: a for n, a in parts.items() if not n.startswith(("portre_", "boy_"))}; sheet, spots, used = pack(parts, 1024)
    to_image(sheet).save(OUT / f"kahraman_{who}.webp", lossless=True, method=4)
    path = ROOT / "data/arayuz.json"; data = json.loads(path.read_text()); data.setdefault("kahraman", {})[who] = dict(sorted(spots.items())); write(data); print("ATLAS %s: %d parça, %d px" % (who, len(spots), used))

def portraits():
    """Kahraman seçme ekranındaki portreler tek küçük atlasta."""
    parts = {}
    for f in sorted(ART.glob("portre_CHR_*.png")): a = from_image(Image.open(f)); parts[f.stem] = outline(fit(a, a.shape[1] * 11 // 20, a.shape[0] * 11 // 20), 1.6)
    path = ROOT / "data/arayuz.json"; data = json.loads(path.read_text()); old = data["kahraman"].get("portre", {})
    missing = set(old) - set(parts)
    if missing: sys.exit("Portre resmi yok, önce figur.py: %s" % sorted(missing))
    sheet, spots, used = pack(parts, 512); to_image(sheet).save(OUT / "kahraman_portre.webp", lossless=True, method=4)
    data["kahraman"]["portre"] = dict(sorted(spots.items())); write(data); print("PORTRE: %d, %d px" % (len(spots), used))

def write(data):
    (ROOT / "data/arayuz.json").write_text(json.dumps(data, separators=(",", ":")).replace('"pay"', '\n"pay"').replace('"kahraman"', '\n"kahraman"').replace('],"', '],\n"') + "\n")

if __name__ == "__main__":
    if "--portre" in sys.argv: portraits(); sys.exit()
    if "--kahraman" in sys.argv: hero_sheet(sys.argv[sys.argv.index("--kahraman") + 1]); sys.exit()
    if "--simgesiz" not in sys.argv:
        for script in ("simgeler.py", "figur.py"):
            if script == "simgeler.py" or not (ART / "portre.png").exists(): subprocess.run([sys.executable, str(HERE / script)], check=True, stdout=subprocess.DEVNULL)
    parts, margin = pieces(); sheet, spots, used = pack({n: a for n, a in parts.items() if not is_frame(n)}, SIZE); edge, more, tall = pack({n: a for n, a in parts.items() if is_frame(n)}, 1024); spots.update(more)
    for name, a in (("atlas", sheet), ("cerceve", edge)): to_image(a).save(OUT / (name + ".webp"), lossless=True, method=4)
    data = {"dilim": dict(sorted(spots.items())), "pay": dict(sorted(margin.items())), "cerceve": sorted(more)}
    data["kahraman"] = json.loads((ROOT / "data/arayuz.json").read_text()).get("kahraman", {}); write(data)
    theme(spots, margin); glass(); print("ATLAS %d parça, %d / %d px dolu; çerçeve %d px" % (len(spots), used, sheet.shape[0], tall))
