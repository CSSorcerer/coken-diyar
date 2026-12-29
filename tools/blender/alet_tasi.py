#!/usr/bin/env python3
"""Mezarcının aletlerini zindan takımından mezarlık takımına kopyalar: python3 tools/blender/alet_tasi.py
Mezarlık yalnız kendi takımıyla kurulur; bir süs için zindanın 2048 atlası yüklenmez, ana web paketi zindansız çalışır (GDD 11).
Boya adacıkları mezarlık atlasının boş ceplerine bire bir taşınır. MDL_024.py ya da MDL_030.py yeniden pişirilirse bir kez çalıştır."""
import json, pathlib, struct
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, JpegImagePlugin

K = pathlib.Path(__file__).resolve().parents[2]
PARCA, PAY, EN = "aletler", 3, 2048 # PAY: adacığın çevresindeki boya payı (nokta).
TUR = {5126: "<f4", 5123: "<u2", 5125: "<u4", 5121: "u1"}
SAYI = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}

def oku(k):
    b = (K / f"assets/models/{k}.glb").read_bytes(); n = struct.unpack_from("<I", b, 12)[0]
    return json.loads(b[20:20 + n]), bytearray(b[28 + n:])

def dizi(j, B, i):
    a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; c = SAYI[a["type"]]
    return np.frombuffer(bytes(B), TUR[a["componentType"]], a["count"] * c, v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, c).copy()

def dolu(j, B, haric=()):
    im = Image.new("L", (EN, EN)); d = ImageDraw.Draw(im)
    for x in j["nodes"]:
        if "mesh" in x and x["name"] not in haric:
            for p in j["meshes"][x["mesh"]]["primitives"]:
                if "TEXCOORD_0" in p["attributes"]:
                    for t in dizi(j, B, p["attributes"]["TEXCOORD_0"])[dizi(j, B, p["indices"])[:, 0]].reshape(-1, 3, 2) * EN:
                        d.polygon([tuple(q) for q in t], fill=255, outline=255)
    return np.array(im.filter(ImageFilter.MaxFilter(7))) > 0

hj, hB = oku("MDL_024"); kj, kB = oku("MDL_030")
if any(x["name"] == PARCA for x in hj["nodes"]): raise SystemExit("aletler zaten mezarlıkta")
dugum = next(x for x in kj["nodes"] if x["name"] == PARCA); ilk = kj["meshes"][dugum["mesh"]]["primitives"][0]
at = {a: dizi(kj, kB, i) for a, i in ilk["attributes"].items()}; ix = dizi(kj, kB, ilk["indices"])[:, 0].astype(np.uint32)
uv = at["TEXCOORD_0"] * EN
# Adacık: boyası bitişik üçgenler (aynı köşeyi ya da aynı yeri paylaşan).
ana = list(range(len(uv)))
def bul(a):
    while ana[a] != a: ana[a] = ana[ana[a]]; a = ana[a]
    return a
yer = {}
for v, q in enumerate(np.round(uv, 1)): ana[bul(v)] = bul(yer.setdefault(tuple(q), v))
for t in ix.reshape(-1, 3): ana[bul(t[0])] = bul(t[1]); ana[bul(t[1])] = bul(t[2])
kume = {}
for v in range(len(uv)): kume.setdefault(bul(v), []).append(v)
kutu = []
for vs in kume.values():
    lo = np.floor(uv[vs].min(0)).astype(int) - PAY; hi = np.ceil(uv[vs].max(0)).astype(int) + PAY
    lo -= lo % 2; hi += hi % 2; kutu.append((lo, hi, vs)) # Çift sayı: kabartma yarı boydadır.
kutu.sort(key=lambda k: -max(k[1] - k[0]))
o = dolu(hj, hB)
resim = {}
for ek in ("_renk.jpg", "_kabartma.png"):
    resim[ek] = [Image.open(K / f"assets/textures/{a}{ek}").convert("RGB") for a in ("mezarlik", "zindan")]
kuculen = 0
for lo, hi, vs in kutu:
    S = np.zeros((EN + 1, EN + 1), np.int32); S[1:, 1:] = np.cumsum(np.cumsum(o, 0, dtype=np.int32), 1)
    for olcek in (1, .85, .7, .6, .5): # Cebe sığmayan büyük yüz biraz küçülür; oyun kamerasında tek noktanın altındadır.
        w, h = (np.ceil((hi - lo) * olcek / 2) * 2).astype(int)
        bos = np.argwhere((S[h:, w:] - S[:-h, w:] - S[h:, :-w] + S[:-h, :-w])[::2, ::2] == 0) * 2
        if len(bos): break
    else: raise SystemExit(f"{w}x{h} adacığa yer yok")
    kuculen += olcek < 1
    y, x = bos[0]; o[y:y + h, x:x + w] = True; uv[vs] = (uv[vs] - lo) * (np.array([w, h]) / (hi - lo)) + [x, y]
    for hedef, kaynak in resim.values():
        r = hedef.width / EN; rk = kaynak.width / EN
        hedef.paste(kaynak.crop([int(v * rk) for v in (*lo, *hi)]).resize((int(w * r), int(h * r)), Image.LANCZOS), (int(x * r), int(y * r)))
at["TEXCOORD_0"] = (uv / EN).astype("<f4")

def ekle(d, tur, hedef):
    while len(hB) % 4: hB.append(0)
    hj["bufferViews"].append({"buffer": 0, "byteOffset": len(hB), "byteLength": d.nbytes, "target": hedef}); hB.extend(d.tobytes())
    a = {"bufferView": len(hj["bufferViews"]) - 1, "componentType": {"f": 5126, "u": 5125}[d.dtype.kind], "count": len(d), "type": tur}
    if tur == "VEC3": a |= {"min": d.min(0).tolist(), "max": d.max(0).tolist()}
    hj["accessors"].append(a); return len(hj["accessors"]) - 1

boya = next(n for n, m in enumerate(hj["materials"]) if m["name"].startswith("boya"))
hj["meshes"].append({"name": PARCA, "primitives": [{"attributes": {a: ekle(d.astype("<f4"), {2: "VEC2", 3: "VEC3", 4: "VEC4"}[d.shape[1]], 34962) for a, d in at.items()}, "indices": ekle(ix, "SCALAR", 34963), "material": boya}]})
hj["nodes"].append({**dugum, "mesh": len(hj["meshes"]) - 1}); hj["scenes"][0]["nodes"].append(len(hj["nodes"]) - 1)
while len(hB) % 4: hB.append(0)
hj["buffers"][0]["byteLength"] = len(hB)
js = json.dumps(hj, separators=(",", ":")).encode(); js += b" " * (-len(js) % 4)
(K / "assets/models/MDL_024.glb").write_bytes(b"glTF" + struct.pack("<III", 2, 28 + len(js) + len(hB), len(js)) + b"JSON" + js + struct.pack("<I", len(hB)) + b"BIN\0" + bytes(hB))
asil = Image.open(K / "assets/textures/mezarlik_renk.jpg") # Aynı sıkıştırma tabloları: dosya büyümez.
resim["_renk.jpg"][0].save(K / "assets/textures/mezarlik_renk.jpg", qtables=asil.quantization, subsampling=JpegImagePlugin.get_sampling(asil)); resim["_kabartma.png"][0].save(K / "assets/textures/mezarlik_kabartma.png", optimize=True)
print(f"{len(kutu)} adacık taşındı, {kuculen} küçüldü")
