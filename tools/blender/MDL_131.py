"""MDL_131 No Fixed Address / Adressiz (BOS_006): düşen bir köyün evi. Kimse yazmayınca nerede olduğunu unuttu; temelinden kalktı, adresini arıyor. Canavardan çok kaybolmuş bir yaşlı.
Fenerli Köy'ün evleriyle aynı elden çıkmıştır (sıva, kiriş, kayrak). Yüzü: iki üst pencere yeşil göz, üstlerinde kederli iki saçak kaş; ortada sökülmüş kapı numarasının yeri burun; kapı ağız,
sarkan "WIPE YOUR FEET" paspası dil. Kapının ardında ocak yanar, sofra kurulu, sandalyesi yok (MDL_132 kaçtı). Çatının ucundaki yel oku durmadan döner: yönünü bulamaz; ölünce kapının baktığı yönde durur.
Posta kutusu boş sallanır. Yan duvarda denediği adresler çizilmiş, arkasında "ADDRESS UNKNOWN", kapı yanında bir çocuğun boy çizgileri. Dört bacağı temel kazığıdır: ayaklarında söktüğü toprak ve kökler,
altında kopmuş temel taşları.
Klipler ve darbe anı (%70 = uyarı sonu): idle run stomp(.9) breath(1.0'da açılır, 2.5 sn'ye dek açık) tiles(1.0) invite(2.4: göz, göz, çatı penceresi altın yanar; zil) cast(1.0) stamp(1.1) rush(döngü) daze(döngü)
hurt stage(2.0) die(8.0) stay(döngü). die: 1.2-3.4 kazıklar girer ve oturur, 3.9/4.6/5.2 pencereler altın, 5.7 baca, 6.2 kapı aralanır, 6.9 eşikte fener, 7.4 yel oku durur.
Kemikler: `goz`, `goz_sag` yeşil; `altin`, `altin_sag`, `altin_cati` (çatı ve yan pencereler) altın. Atlas MDL_132 ile ortak: assets/textures/adressiz_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from adressiz import *

ZT = 1.10 # Taban
def W(p):
    """Evin çarpıklığı: yukarı çıktıkça yana yatar, biraz döner, saçakları eşit değildir."""
    p = V(p); t = max(0, p.z - ZT); a = .035 * t; x, y = p.x * math.cos(a) - p.y * math.sin(a), p.x * math.sin(a) + p.y * math.cos(a)
    return V((x + .05 * t + .05 * math.sin(t * 1.7), y - .02 * t, p.z + .055 * math.sin(p.x * 1.5 + .7) * min(t, 1)))
FL, FR, BL, BR = 1, 2, 3, 4 # Ön sol(+x), ön sağ(-x), arka
YON = {1: (1, -1), 2: (-1, -1), 3: (1, 1), 4: (-1, 1)}
KALCA = {n: V((s * .74, (-.52 if f < 0 else .60), 1.12)) for n, (s, f) in YON.items()}
DIZ = {n: V((s * 1.16, (-.74 if f < 0 else .80), .86)) for n, (s, f) in YON.items()}
AYAK = {n: V((s * 1.08, (-.86 if f < 0 else .92), .15)) for n, (s, f) in YON.items()}
ATES = V((.12, .02, 1.16)); GX, GZ = .47, 2.50

def ev():
    M = boyalar(); SIVA, KIRIS, KAPLAMA, ACIK, KAYRAK, TAS, BACA, DEMIR, PIRINC, KUTU, KARA, KOK, TOPRAK, PASPASI, KURU, IP, IC, SOFRA = (M[k] for k in ("SIVA", "KIRIS", "KAPLAMA", "ACIK", "KAYRAK", "TAS", "BACA", "DEMIR", "PIRINC", "KUTU", "KARA", "KOK", "TOPRAK", "PASPAS", "KURU", "IP", "IC", "SOFRA"))
    ALT = paint("e_alt", "14100f", "3a2a20", "6c5038", scale=1.8, stroke=(2, .6, 2), bump=.6, edge=.6)
    KAPI_IC = golgesiz(paint("e_kapi_ic", "4a2614", "a8642c", "e8ac5c", scale=2.0, stroke=(3, 1, .4), edge=.5, bump=.6)) # Ocağın ışığını almış arka yüz
    NUM = paint("e_numara", "5a4226", "c09a62", "ecd09c", scale=2.4, edge=.9, bump=.3); LEVHA_ = paint("e_levha", "101c34", "2c4a78", "7a98bc", scale=2.2, edge=1.0, stain="a0582c")
    YESIL, YESIL2, ALTIN, ALTIN2, ALEV, KOR_, OZ = light("goz", "17a862"), light("goz2", "4cec8e"), light("altin", "e8921e"), light("altin2", "ffcf70"), light("alev", "f0641a"), light("kor", "ffa62e"), light("oz", "ffe8a8")
    g = lambda *a: W(a)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .04, ZT)), "kat": ("govde", g(0, .04, 2.08)), "cati": ("kat", g(0, .04, 2.90)), "baca": ("cati", g(.60, .34, 3.25)), "yon": ("cati", g(0, -1.02, 4.12)), "kir1": ("cati", g(0, 0, 3.3)), "kir2": ("cati", g(0, 0, 3.3)),
        "kas": ("kat", g(0, -.95, 2.84)), "goz": ("kat", g(GX, -.90, GZ)), "goz_sag": ("kat", g(-GX, -.90, GZ)), "altin": ("kat", g(GX, -.90, GZ)), "altin_sag": ("kat", g(-GX, -.90, GZ)), "altin_cati": ("kat", g(0, -.80, 3.25)), "posta": ("kat", g(1.40, -1.02, 2.40)),
        "kapi": ("govde", g(-.34, -.78, 1.55)), "zil": ("govde", g(-.64, -.88, 2.04)), "esik": ("govde", g(0, -.76, 1.08)), "ates": ("govde", tuple(ATES)), "fener": ("govde", g(.22, -.98, 1.12))}
    for n in YON: bones |= {f"but{n}": ("govde", KALCA[n]), f"diz{n}": (f"but{n}", DIZ[n]), f"ayak{n}": (f"diz{n}", AYAK[n])}
    bones = {k: (p, tuple(h)) for k, (p, h) in bones.items()}; b = Beden("MDL_131", bones)
    def egri(o):
        if not o.data.attributes.get("yer"): yer_ver(o, [tuple(v.co) for v in o.data.vertices])
        for v in o.data.vertices: v.co = W(v.co)
        return o
    K = lambda o, h: b.koy(egri(o), h); I = lambda o, h: b.isi(egri(o), h)
    def kutu(size, at, mat, h, rot=(0, 0, 0), rough=.004, bevel=0, cuts=0, taper=0.0): return K(put(block(size, mat, rough, cuts, bevel, taper=taper), at, rot), h)
    def kiris(p, q, w, h, mat, bone, up=(0, 0, 1)): return K(cubuk(p, q, w, h, mat, up, .004), bone)
    def cam(mat, x0, x1, z0, z1, y): bm = bmesh.new(); bm.faces.new([bm.verts.new(p) for p in ((x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1))]); bm.normal_update(); return kabuk(bm, mat)
    def don(o, a): o.data.transform(Matrix.Rotation(a, 4, 'Z')); return o
    D = lambda m, c, at, n, up, w, h=None, derin=.14, **k: damga(m, c, W(at), n, up, w, h, derin, **k)
    # Yazılar ve izler (üçgen harcamaz)
    D(NUM, NUMARA, (0, -.98, 2.46), (0, -1, 0), (0, 0, 1), .33, .33, .2); D(PASPASI, PASPAS, (0, -.99, 1.13), (0, 0, 1), (0, 1, 0), .56, .38, .10); D(KUTU, POSTA_Y, (1.40, -1.14, 1.93), (0, -1, 0), (0, 0, 1), .27, .27, .2)
    D(SIVA, ADRES, (.93, .16, 1.60), (1, 0, 0), (0, 0, 1), .95, .80, .2, guc=.9); D(SIVA, ADRES, (-.93, .06, 1.62), (-1, 0, 0), (0, 0, 1), .95, .80, .2, guc=.9); D(SIVA, BOY, (.66, -.76, 1.60), (0, -1, 0), (0, 0, 1), .30, .62, .14)
    D(SIVA, BILINMIYOR, (.05, .84, 1.60), (0, 1, 0), (0, 0, 1), 1.15, .90, .2, guc=.9, don=.10); D(SIVA, CATLAK, (-.68, -.78, 1.28), (0, -1, 0), (0, 0, 1), .34, .34, .14); D(SIVA, CATLAK, (.93, .60, 1.32), (1, 0, 0), (0, 0, 1), .42, .40, .2); D(SIVA, CATLAK, (-.93, .60, 1.40), (-1, 0, 0), (0, 0, 1), .46, .42, .2); D(KAPLAMA, SU_, (0, -.92, 3.25), (0, -1, 0), (0, 0, 1), 1.9, .9, .2, guc=.45)
    D(SOFRA, EKOSE, (-.42, -.30, 1.42), (0, 0, 1), (0, 1, 0), .5, .5, .3, tekrar=1); D(ACIK, KALP_, (-.03, -.82, 1.52), (0, -1, 0), (0, 0, 1), .17, .17, .06)
    # ---- Alt kat: bindirme tahta, köşe dikmeleri, içi gerçek bir oda
    kutu((.60, .07, .98), (.62, -.74, 1.59), SIVA, "govde"); kutu((.60, .07, .98), (-.62, -.74, 1.59), SIVA, "govde"); kutu((.66, .07, .12), (0, -.74, 2.02), SIVA, "govde")
    for s in (-1, 1): kutu((.07, 1.52, .98), (s * .89, .04, 1.59), SIVA, "govde", cuts=0)
    kutu((1.78, .07, .98), (0, .80, 1.59), SIVA, "govde")
    for s in (-1, 1):
        for y in (-.76, .81): kiris((s * .91, y, 1.06), (s * .93, y, 2.10), .15, .15, KIRIS, "govde", (0, 1, 0))
        kiris((s * .40, -.80, 1.10), (s * .39, -.80, 2.04), .11, .11, KIRIS, "govde", (0, 1, 0)); kiris((s * .92, -.84, 1.08), (s * .92, .88, 1.08), .16, .17, KIRIS, "govde")
        kiris((s * .62, -.80, 1.86), (s * .62, -.98, 2.08), .10, .10, KIRIS, "govde") # Çıkma payandası
    for s in (-1, 1): kiris((s * .93, -.70, 1.14), (s * .93, -.40, 2.04), .09, .10, KIRIS, "govde", (0, 1, 0)); kiris((s * .93, .36, 1.12), (s * .93, .36, 2.06), .10, .11, KIRIS, "govde", (0, 1, 0))
    kiris((-.52, -.81, 2.00), (.52, -.81, 2.03), .13, .13, KIRIS, "govde"); kiris((-.98, -.80, 1.07), (.98, -.80, 1.07), .16, .17, KIRIS, "govde"); kiris((-.98, .84, 1.08), (.98, .84, 1.08), .14, .17, KIRIS, "govde")
    def duz(a, u, v, n, m): # Odanın içe bakan tek yüzü
        bm = bmesh.new(); G = [[bm.verts.new(V(a) + V(u) * i / n + V(v) * j / m) for j in range(m + 1)] for i in range(n + 1)]
        for i in range(n):
            for j in range(m): bm.faces.new((G[i][j], G[i + 1][j], G[i + 1][j + 1], G[i][j + 1]))
        bm.normal_update(); return kabuk(bm, IC)
    ic = [duz((-.82, -.76, 1.115), (1.64, 0, 0), (0, 1.1, 0), 5, 4), duz((-.82, .33, 1.10), (1.64, 0, 0), (0, 0, .95), 5, 3), duz((-.82, -.72, 1.10), (0, 1.06, 0), (0, 0, .95), 3, 2), duz((.82, .34, 1.10), (0, -1.06, 0), (0, 0, .95), 3, 2)]
    # Ocak: taş kemer, içinde ateş; önünde dört kişilik kurulu sofra (sandalyeleri kaçmış)
    for s in (-1, 1): ic.append(put(block((.12, .18, .42), IC, .01, 0, 0), (ATES.x + s * .30, .24, 1.32)))
    ic.append(put(block((.80, .22, .10), IC, .01, 0, 0), (ATES.x, .23, 1.58)))
    sofra = [put(block((.42, .40, .03), SOFRA, 0, 0, 0), (-.44, -.34, 1.40)), put(block((.40, .015, .16), SOFRA, 0, 0, 0), (-.44, -.55, 1.32))] + [put(block((.05, .05, .28), IC, 0, 0, 0), (-.44 + sx * .16, -.34 - .14, 1.25)) for sx in (-1, 1)]
    sofra += [put(lathe([(.035, 0), (.075, .025)], SOFRA, 6, 0), (-.44 + dx, -.34 + dy, 1.415)) for dx, dy in ((-.12, .1), (.12, .1), (-.12, -.11), (.12, -.11))]
    for o in ic + sofra: egri(o)
    nur(ic + sofra, W(ATES + V((0, -.05, .16))), 1.25, KEHRI, 1.9)
    for o in ic + sofra: b.koy(o, "govde")
    for dx, dy, r, h, eg, m in ((0, .02, .13, .46, .03, ALEV), (-.13, .03, .085, .30, -.06, ALEV), (.13, .03, .09, .34, .05, ALEV), (-.06, -.05, .07, .22, -.02, KOR_), (.07, -.05, .075, .27, .03, KOR_), (0, -.08, .065, .19, .0, OZ)): p = ATES + V((dx, dy, 0)); I(tube([(p + V((0, 0, -.02)), r * .75), (p + V((-eg * .4, -.01, h * .26)), r), (p + V((eg * .5, 0, h * .60)), r * .50), (p + V((eg, .01, h)), .003)], m, 5), "ates")
    # ---- Kapı: ağız. Aralığından ocak sızar
    for k in range(4): x = -.255 + k * .165; kutu((.158, .05, .86 + .02 * (k % 2)), (x, -.795, 1.55), ACIK, "kapi", (0, .004 * (k - 1.5), 0), .004)
    for z in (1.28, 1.72): kutu((.58, .025, .055), (-.03, -.832, z), DEMIR, "kapi", rough=0)
    K(put(orb(.034, PIRINC, 1, 0), (.24, -.85, 1.52)), "kapi")
    kutu((.62, .02, .80), (-.01, -.762, 1.55), KAPI_IC, "kapi", rough=0)
    # Kapı camı ve kapının altı: ocak kapalı ağızdan da sızar
    kutu((.24, .035, .17), (-.03, -.825, 1.885), KIRIS, "kapi", rough=0)
    for x0, x1, m in ((-.115, -.035, KOR_), (-.022, .058, ALTIN2)): I(cam(m, x0, x1, 1.82, 1.95, -.846), "kapi")
    I(cam(KOR_, -.30, .30, 1.108, 1.142, -.80), "govde")
    # ---- Eşik ve paspas: sarkan dil
    kutu((.98, .44, .07), (0, -1.01, 1.075), ACIK, "esik", rough=.008); kutu((.80, .30, .06), (.02, -1.34, .88), ACIK, "esik", (.05, 0, .03), .008)
    for s in (-1, 1): kiris((s * .36, -.86, 1.02), (s * .33, -1.44, .80), .06, .14, KIRIS, "esik")
    K(yaprak([[(x * .30 + dx, y, z) for x in (-1, -.33, .33, 1)] for dx, y, z in ((0, -.81, 1.122), (0, -1.0, 1.124), (0, -1.19, 1.124), (.01, -1.262, 1.095), (.02, -1.285, .97), (.045, -1.265, .80))], PASPASI, .012), "esik")
    for k in range(6): x = -.25 + .1 * k + .045; K(ikiyuz([(x - .03, -1.268, .80), (x + .03, -1.268, .80), (x + .012, -1.27, .72)], PASPASI), "esik")
    # ---- Üst kat: çıkmalı sıva, kiriş iskelet
    kutu((2.12, 1.86, .84), (0, 0, 2.50), KAPLAMA, "kat", rough=.004)
    kiris((-1.12, -.95, 2.11), (1.12, -.95, 2.11), .16, .17, KIRIS, "kat"); kiris((-1.12, .95, 2.11), (1.12, .95, 2.11), .12, .16, KIRIS, "kat"); kiris((-1.12, -.96, 2.90), (1.12, -.96, 2.90), .13, .14, KIRIS, "kat")
    for s in (-1, 1):
        kiris((s * 1.08, -1.0, 2.11), (s * 1.08, 1.0, 2.11), .15, .17, KIRIS, "kat")
        for y in (-.95, .95): kiris((s * 1.07, y, 2.16), (s * 1.07, y, 2.92), .14, .13, KIRIS, "kat", (0, 1, 0))
        kiris((s * .14, -.955, 2.18), (s * .175, -.955, 2.86), .085, .08, KIRIS, "kat", (0, 1, 0)); kiris((s * 1.07, -.30, 2.18), (s * 1.07, .10 - .72, 2.88), .09, .10, KIRIS, "kat", (0, 1, 0)); kiris((s * 1.07, .85, 2.20), (s * 1.07, .46, 2.86), .09, .10, KIRIS, "kat", (0, 1, 0))
    bm = bmesh.new(); A = [bm.verts.new(p) for p in ((-1.10, -.92, 2.88), (1.10, -.92, 2.88), (0, -.92, 4.0), (-1.10, .92, 2.88), (1.10, .92, 2.88), (0, .92, 4.0))]
    for f in ((0, 1, 2), (4, 3, 5)): bm.faces.new([A[i] for i in f])
    bm.normal_update(); K(kabuk(bm, KAPLAMA), "kat"); kiris((-.62, -.95, 3.34 - .02), (-.05, -.95, 3.86), .10, .09, KIRIS, "kat", (0, 1, 0)); kiris((.62, -.95, 3.32), (.05, -.95, 3.86), .10, .09, KIRIS, "kat", (0, 1, 0)); kiris((0, -.955, 3.46), (0, -.955, 3.92), .10, .09, KIRIS, "kat", (0, 1, 0))
    def pencere(cx, w, h, z, y, isik, bone, m1, m2, yan=0, carpi=True):
        """Bölmeli pencere: koyu cam, önünde ışık. yan: 0 ön yüz, ±1 yan yüz."""
        f = (lambda o: o) if not yan else (lambda o: tr(o, Matrix.Rotation(yan * math.pi / 2, 4, 'Z')))
        P = lambda o, h_="kat": K(f(o), h_)
        P(cam(KARA, cx - w / 2, cx + w / 2, z - h / 2, z + h / 2, y - .02)); t = .06
        for s in (-1, 1): P(cubuk((cx + s * (w / 2 + .02), y - .04, z - h / 2 - .02), (cx + s * (w / 2 + .02), y - .04, z + h / 2 + .02), t, .08, ACIK, (0, 1, 0)))
        P(cubuk((cx - w / 2 - .07, y - .045, z + h / 2 + .03), (cx + w / 2 + .07, y - .045, z + h / 2 + .03), .09, t, ACIK)); P(cubuk((cx - w / 2 - .09, y - .06, z - h / 2 - .03), (cx + w / 2 + .09, y - .06, z - h / 2 - .03), .13, t, ACIK))
        if carpi: P(cubuk((cx, y - .045, z - h / 2), (cx, y - .045, z + h / 2), .028, .03, KIRIS, (0, 1, 0))); P(cubuk((cx - w / 2, y - .045, z + h * .06), (cx + w / 2, y - .045, z + h * .06), .03, .028, KIRIS))
        for bn, a_, c_ in isik: # Dört cam: üsttekiler koyu (ağır göz kapağı), alttakiler açık
            for x0, x1, z0, z1, q in ((-.5, 0, .06, .5, 0), (0, .5, .06, .5, 0), (-.5, 0, -.5, .06, 1), (0, .5, -.5, .06, 1)): b.isi(egri(f(cam(c_ if q else a_, cx + x0 * w, cx + x1 * w, z + z0 * h, z + z1 * h, y - .03))), bn)
    pencere(GX, .48, .50, GZ, -.93, (("goz", YESIL, YESIL2), ("altin", ALTIN, ALTIN2)), "kat", 0, 0); pencere(-GX, .48, .50, GZ, -.93, (("goz_sag", YESIL, YESIL2), ("altin_sag", ALTIN, ALTIN2)), "kat", 0, 0)
    pencere(0, .27, .30, 3.22, -.925, (("altin_cati", ALTIN, ALTIN2),), "kat", 0, 0); 
    for s in (-1, 1): pencere(s * .02, .40, .44, 2.52, -1.055, (("altin_cati", ALTIN, ALTIN2),), "kat", 0, 0, s)
    # Panjurlar: dışta kalanı sarkmış
    for s, x, a in ((1, .87, .07), (-1, -.87, -.03)): kutu((.20, .04, .56), (x, -.975, GZ - .02 * s), LEVHA_, "kat", (0, a, 0), .003); [kutu((.21, .02, .04), (x, -1.0, GZ + z), LEVHA_, "kat", (0, a, 0), 0) for z in (-.16, .16)]
    kutu((.31, .04, .25), (0, -.985, 2.455), NUM, "kat", (0, .05, 0), .002) # Burun: numaranın boş yeri
    # Kaşlar: iki saçak, iç uçları yukarıda (kederli); üstleri kayrak
    for s in (-1, 1):
        r = [[V((s * x, y, z + (.17 if x < .3 else 0) - dz)) for x in ((.17, .80) if s > 0 else (.80, .17))] for y, z, dz in ((-.93, 2.80, 0), (-1.16, 2.72, .02))]; K(yaprak(r, KIRIS, .022), "kas")
        for k in range(3): t0, t1 = k / 3 + .01, (k + 1) / 3 - .01; q = lambda t, y: V((s * (.15 + .69 * t), y, 2.80 + .19 * (1 - t) + (y + .93) * .40 + .035)); o = levha([q(t0, -.93), q(t1, -.93), q(t1, -1.20 - .02 * (k % 2)), q(t0, -1.20 - .02 * (k % 2))][::-s], KAYRAK, (0, 0, .012), (0, 0, -.012)); yer_ver(o, [(R(0, 1), 0, .4)] * len(o.data.vertices)); K(o, "kas")
    # Göz altında kurumuş saksılar: sarkan otlar gözyaşı gibi
    for s in (-1, 1):
        kutu((.52, .13, .10), (s * GX, -1.055, 2.175), KIRIS, "kat")
        for k in range(5): x = s * GX - .20 + .10 * k + R(-.02, .02); l = R(.10, .30); p = V((x, -1.10, 2.23)); K(tube([(p, .012), (p + V((R(-.02, .02), -.07, .06)), .011), (p + V((R(-.04, .04), -.12, -.02)), .010), (p + V((R(-.05, .05), -.125, -l)), .003)], KURU, 3), "kat")
        K(put(orb(.035, KUTU, 0, 0), (s * GX + .1, -1.225, 2.16)), "kat")
    # ---- Çatı: eğri, çökük, ucu öne kıvrık
    def yuzey(u, v, s, kalk=0.0):
        y = -1.17 + 2.31 * u; zr = 3.99 - .17 * math.sin(math.pi * min(1, u * 1.05)) + .26 * (1 - u) ** 4; zs = 2.62 + .07 * math.sin(u * 5 + s) + .05 * (1 - u) ** 3; xs = 1.47 + .05 * math.sin(u * 4 - s)
        p = V((0, y - .10 * (1 - u) ** 3 * (1 - v), zr)).lerp(V((s * xs, y, zs)), v); n = V((s * .69, 0, .72)); return p + n * (kalk - .13 * math.sin(math.pi * min(v * .95, 1)) + .07 * v ** 4)
    for s in (-1, 1): K(yaprak([[yuzey(u, v, s, -.045) for v in ((0, .3, .65, 1) if s > 0 else (1, .65, .3, 0))] for u in (0, .33, .66, 1)], ALT, .028), "cati")
    SUT, SIR = 8, 8; eksik = {(1, 2, 5), (1, 3, 5), (1, 3, 4), (-1, 6, 3), (-1, 1, 6), (1, 7, 2)}; oynak = {(1, 1, 3): 1, (1, 5, 6): 1, (-1, 2, 2): 1, (-1, 4, 5): 1, (-1, 7, 6): 1, (1, 6, 3): 1, (1, 4, 1): 2, (1, 0, 6): 2, (1, 7, 5): 2, (-1, 0, 4): 2, (-1, 5, 1): 2, (-1, 3, 6): 2, (-1, 6, 5): 2}
    def kiremit(s, c, r):
        off = .5 * (r % 2); u0, u1 = max((c - off) / SUT, 0), min((c + 1 - off) / SUT, 1); v0, v1 = max(r - .3, 0) / SIR, (r + 1 + R(-.06, .16)) / SIR
        if u1 - u0 < .02: return
        tw = R(-.012, .012) if R(0, 1) < .75 else R(-.05, .05); k = .042 * R(.8, 1.5); g_ = .004; bm = bmesh.new()
        A, B = yuzey(u0 + g_, v0, s, .0), yuzey(u1 - g_, v0, s, .0); C, D_ = yuzey(u1 - g_, v1 + tw, s, k), yuzey(u0 + g_, v1 - tw, s, k); n = V((s * .69, 0, .72)) * .040; vs = [bm.verts.new(p) for p in (A, B, C, D_, C - n, D_ - n)]
        for f in ((3, 2, 1, 0), (5, 4, 2, 3), (0, 5, 3), (1, 2, 4)): bm.faces.new([vs[i] for i in (f if s < 0 else f[::-1])])
        bm.normal_update()
        if bm.faces[:][0].normal.z < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
        bm.normal_update(); o = kabuk(bm, KAYRAK, 25); t = R(0, 1); yer_ver(o, [(t, 1.0 if i < 2 and r else 0, r / SIR) for i in range(6)]); a = oynak.get((s, c, r)); K(o, f"kir{a}" if a else "cati")
    for s in (-1, 1):
        for r in range(SIR):
            for c in range(SUT + r % 2):
                if (s, c, r) not in eksik: kiremit(s, c, r)
    for k in range(9): # Mahya
        a, c_ = yuzey(k / 9 - .01, 0, 1, .05), yuzey((k + 1) / 9, 0, 1, .05); o = cubuk((0, a.y, a.z + .02), (0, c_.y, c_.z + .035), .20, .075, KAYRAK, rough=.006); yer_ver(o, [(R(0, 1), 0, 0)] * len(o.data.vertices)); K(o, "cati")
    for s in (-1, 1): # Alınlık tahtaları
        for v0, v1 in ((0, .36), (.34, .7), (.68, 1.03)): kiris(yuzey(0, v0, s, -.03) + V((0, -.02, 0)), yuzey(0, v1, s, -.03) + V((0, -.02, 0)), .06, .15, ACIK, "cati", (0, 1, 0) if 0 else (-s * .7, 0, .7))
        kiris(yuzey(1, 0, s, -.03), yuzey(1, 1, s, -.03), .05, .13, ACIK, "cati", (-s * .7, 0, .7))
    # Baca: dört eğri kat, üstünde başlık ve bakır boru
    x, z = .60, 2.95; yat_ = 0
    for k, (w, h, dx, a) in enumerate(((.46, .62, 0, .02), (.42, .40, .035, .10), (.39, .36, .115, .17), (.37, .30, .21, .22))): kutu((w, w, h), (x + dx, .34, z + h / 2), BACA, "baca", (.03 * (k % 2), a, .06 * k), .012); z += h * .95
    kutu((.47, .47, .09), (x + .245, .34, z + .02), TAS, "baca", (0, .24, .2), .012); K(put(lathe([(.13, 0), (.10, .10), (.115, .22), (.13, .24)], DEMIR, 8, .004), (x + .25, .34, z + .05), (0, .22, 0)), "baca"); K(put(lathe([(.10, 0), (.10, .012)], KARA, 8, 0), (x + .305, .34, z + .285), (0, .22, 0)), "baca")
    # Yel oku: ucu zarf biçimli
    y0 = V((0, -1.02, 4.10)); K(tube([(y0 + V((0, 0, -.14)), .022), (y0 + V((0, 0, .40)), .015)], DEMIR, 5), "yon"); K(put(orb(.045, PIRINC, 1, 0), y0 + V((0, 0, .10))), "yon")
    zz = y0.z + .34; kiris((0, -1.02 + .34, zz), (0, -1.02 - .30, zz), .030, .036, DEMIR, "yon"); K(levha([(0, -1.02 - .54, zz), (0, -1.02 - .28, zz + .13), (0, -1.02 - .28, zz - .13)], PIRINC, (.012, 0, 0), (-.012, 0, 0)), "yon"); K(levha([(0, -1.02 + .20, zz), (0, -1.02 + .30, zz + .14), (0, -1.02 + .50, zz + .14), (0, -1.02 + .42, zz), (0, -1.02 + .50, zz - .14), (0, -1.02 + .30, zz - .14)], PIRINC, (.012, 0, 0), (-.012, 0, 0)), "yon")
    kiris((-.20, -1.02, zz - .13), (.20, -1.02, zz - .13), .022, .022, DEMIR, "yon")
    # ---- Posta kutusu: kolundan sarkar, ağzı açık, içi boş
    kiris((1.08, -.98, 2.38), (1.46, -1.02, 2.43), .05, .05, DEMIR, "kat"); kiris((1.10, -.98, 2.14), (1.34, -1.02, 2.40), .035, .035, DEMIR, "kat")
    for s in (-1, 1): K(tube([(V((1.40 + s * .02, -1.02, 2.41)), .011), (V((1.40 + s * .10, -1.02, 2.11)), .011)], DEMIR, 3), "posta")
    kutu((.30, .22, .30), (1.40, -1.02, 1.94), KUTU, "posta", rough=0); K(put(lathe([(.15, -.115), (.15, .115)], KUTU, 10, 0), (1.40, -1.02, 2.085), (math.pi / 2, 0, 0)), "posta")
    kiris((1.56, -1.02, 1.96), (1.60, -1.02, 2.24), .022, .03, PIRINC, "posta", (0, 1, 0)); kutu((.03, .13, .09), (1.605, -1.08, 2.24), PIRINC, "posta", rough=0); kutu((.24, .02, .10), (1.40, -1.165, 1.80), DEMIR, "posta", (.75, 0, 0), 0)
    # Zil
    zl = V((-.64, -.90, 2.02)); K(put(lathe([(.030, -.04), (.075, -.08), (.095, -.17), (.135, -.22), (.135, -.24)], PIRINC, 9, 0), zl), "zil"); K(put(orb(.035, DEMIR, 1, 0), zl + V((0, 0, -.27))), "zil"); K(tube([(zl + V((0, 0, .05)), .016), (zl + V((0, 0, -.05)), .016)], DEMIR, 4), "zil"); K(tube([(zl + V((0, 0, -.28)), .010), (zl + V((.02, -.01, -.52)), .010)], IP, 3), "zil"); K(put(orb(.030, IP, 0, 0), zl + V((.02, -.01, -.54))), "zil")
    # Eşikteki fener (yalnız sonunda)
    f0 = V((.24, -1.03, 1.12)); K(put(lathe([(.09, 0), (.09, .03), (.06, .04)], DEMIR, 6, 0), f0), "fener"); K(put(lathe([(.10, .22), (.05, .30), (.02, .34)], DEMIR, 6, 0), f0), "fener"); [K(tube([(f0 + V((math.cos(a) * .075, math.sin(a) * .075, .03)), .010), (f0 + V((math.cos(a) * .080, math.sin(a) * .080, .23)), .010)], DEMIR, 3), "fener") for a in (.78, 2.35, 3.93, 5.5)]
    I(put(lathe([(.045, .04), (.062, .12), (.02, .21)], ALTIN2, 6, 0), f0), "fener"); K(tube([(f0 + V((math.cos(a) * .07, 0, .33 + math.sin(a) * .08)), .009) for a in [math.pi * k / 4 for k in range(5)]], DEMIR, 3), "fener")
    # ---- Kopmuş temel: taban altında taşlar, toprak, sarkan kökler
    K(put(orb(.80, TOPRAK, 2, .06, 3, scale=(1.02, .92, .24)), (0, .04, 1.00)), "govde")
    for k in range(15):
        a = math.tau * k / 15 + R(-.1, .1); e = max(abs(math.cos(a)), abs(math.sin(a))); px, py = math.cos(a) / e * .84, math.sin(a) / e * .76 + .03
        if abs(px) > .60 and abs(py) > .45 and k % 2: continue
        kutu((R(.20, .32), R(.18, .26), R(.13, .24)), (px, py, .93 + R(-.02, .03)), TAS, "govde", (R(-.2, .2), R(-.2, .2), R(-.5, .5)), .02)
    for x, y, l in ((-.55, -.62, .34), (.50, -.60, .40), (.80, .10, .30), (-.82, .2, .36), (.2, .62, .40), (-.3, .5, .3), (.1, -.35, .36)): p = V((x, y, .92)); K(tube([(p, .040), (p + V((R(-.06, .06), R(-.06, .06), -l * .5)), .026), (p + V((R(-.14, .14), R(-.12, .12), -l)), .004)], KOK, 4), "govde")
    # ---- Bacaklar: temel kazıkları; dizlerinde kök düğümü, ayaklarında söktüğü toprak
    for n, (s, f) in YON.items():
        H, Z, A_ = KALCA[n], DIZ[n], AYAK[n]; bt, dz, ay = f"but{n}", f"diz{n}", f"ayak{n}"; T_ = lambda o, h: b.koy(o, h)
        T_(tube([(H + (H - Z) * .30, .175), (H.lerp(Z, .4), .195), (Z.lerp(H, -.06), .175)], KIRIS, 8, .010), bt); T_(tube([(Z + V((0, 0, .10)), .165), (Z.lerp(A_, .35), .190), (Z.lerp(A_, .7), .180), (A_ + V((0, 0, -.06)), .215)], KIRIS, 8, .010), dz)
        T_(put(orb(.225, KOK, 1, .02, 4, scale=(1, 1, .85)), Z + V((s * .02, 0, .01))), dz); d = (Z - H).normalized(); p = H.lerp(Z, .40); T_(tube([(p - d * .045, .217), (p + d * .045, .213)], DEMIR, 8), bt); p = Z.lerp(A_, .40); T_(tube([(p + V((0, 0, .04)), .211), (p + V((0, 0, -.04)), .211)], DEMIR, 8), dz)
        for q in (0,): # Kazığa sarılı kök
            a0 = R(0, 6); pts = [(Z.lerp(A_, .95 - .22 * k) + V((math.cos(a0 + 1.25 * k) * (.215 + .01 * k), math.sin(a0 + 1.25 * k) * (.215 + .01 * k), 0)), .042 - .009 * k) for k in range(5 - q)]; T_(tube(pts, KOK, 4), dz)
        T_(put(orb(.37, TOPRAK, 1, .06, 4, scale=(1.0, 1.0, .55)), A_ + V((0, 0, -.02))), ay)
        for k in range(7): # Ayak parmağı gibi açılan kökler
            a = math.tau * (k + R(-.2, .2)) / 7 + .4; u = V((math.cos(a), math.sin(a), 0)); l = R(.44, .66); w = u.cross(V((0, 0, 1))) * R(-.20, .20); T_(tube([(A_ + u * .17 + V((0, 0, .10)), .060), (A_ + u * l * .66 - w * .5 + V((0, 0, -.04)), .044), (A_ + u * l + w + V((0, 0, -.135)), .008)], KOK, 4), ay)
        for k in range(3): a = R(0, 6.28); T_(put(block((R(.10, .17), R(.09, .15), R(.07, .12)), TAS, .012, 0, 0), A_ + V((math.cos(a) * .28, math.sin(a) * .28, .09)), (R(-.4, .4), R(-.4, .4), R(0, 3))), ay)
        for k in range(4): a = R(0, 6.28); p = A_ + V((math.cos(a) * .22, math.sin(a) * .22, .12)); T_(diken(p, p + V((math.cos(a) * .09, math.sin(a) * .09, R(.14, .24))), .025, M["OT"], 3), ay)
    # Sol ön bacağa çivili sokak levhası
    c = DIZ[1].lerp(AYAK[1], .30) + V((.02, -.185, 0)); damga(LEVHA_, SOKAK, c, (0, -1, .05), (0, 0, 1), .56, .56, .10, don=.14); o = tr(put(block((.50, .03, .22), LEVHA_, 0, 0, 0), (0, 0, 0), (0, -.14, 0)), Matrix.Translation(c)); b.koy(o, "diz1")
    if "--say" in sys.argv:
        from collections import Counter; C = Counter()
        for o in b.o + b.g: C[o.data.materials[0].name, o.vertex_groups[0].name[:4]] += sum(len(p.vertices) - 2 for p in o.data.polygons)
        print(sum(C.values()), C.most_common(12))
    klipler(b); return b.kapat()

UST = ("kok", "govde")
def bas(p, adim=None, don=None):
    """Gövde nasıl durursa dursun ayaklar yerde kalır; kazıklar dışa ve yukarı kırılır. adim: {bacak: kayma}, don: {bacak: ayağın dönüşü}."""
    adim, don = adim or {}, don or {}
    for k in ("altin.s", "altin_sag.s", "altin_cati.s", "fener.s"): p.setdefault(k, .02)
    for n, (s, f) in YON.items(): uzuv(p, UST, (f"but{n}", f"diz{n}", f"ayak{n}"), AYAK[n] + V(adim.get(n, (0, 0, 0))), (s * 1.0, f * .45, .40), don.get(n, (0, 0, 0)))
    return p

def klipler(b):
    T = math.tau
    def nefes(t, n=1, g=1.0):
        """Her klipte süren küçük hayat: soluk, ocak titremesi, sallanan kutu ve zil, yönünü arayan ok."""
        s = wave(t, n) * g; l = wave(t, n, -.15) * g; f = .5 * wave(t, 7 * n) + .5 * wave(t, 11 * n, .3)
        return {"kat": (.012 * s, .016 * wave(t, 1, .1) * g, 0), "cati": (.010 * l, -.012 * wave(t, 1) * g, 0), "ates.s": (1 + .06 * f, 1, 1 + .13 * f), "baca": (0, .02 * l, 0), "posta": (.05 * l, .13 * wave(t, n, -.1) * g, 0), "zil": (.03 * l, .06 * wave(t, n, -.2) * g, 0), "esik": (.03 * s, 0, 0)}
    def ara(t, k=1.0): return .95 * wave(t) * k + .5 * wave(t, 3, .2) * k # Yel okunun arayışı (döngüye uyar)
    def isiklar(y1=1.0, y2=1.0, a1=0.0, a2=0.0, a3=0.0):
        m = lambda v: max(.02, v); return {"goz.s": (1, 1, m(y1)) if y1 > .02 else .02, "goz_sag.s": (1, 1, m(y2)) if y2 > .02 else .02, "altin.s": m(a1), "altin_sag.s": m(a2), "altin_cati.s": m(a3)}
    def idle(t):
        """5.6 sn: sokağa bakar, üst katını baş gibi iki yana çevirir, bir numara arar; bulamaz, iç çeker, çöker. Arada ön ayağını kaldırıp yerini tartar."""
        s = wave(t, 2); lk = key(t, (.06, 0), (.18, 1), (.30, 1), (.44, -1), (.56, -1), (.66, 0)); ic = key(t, (.64, 0), (.74, 1), (.82, -.9), (1, 0)); up = key(t, (.30, 0), (.36, 1), (.42, 1), (.48, 0)); kr = goz_kirp(t, .13) * goz_kirp(t, .37) * goz_kirp(t, .70)
        p = ekle(nefes(t, 2), {"govde.p": (-.045 * up - .02 * lk, 0, .016 * s + .04 * ic), "govde": (.015 * s - .02 * ic, -.03 * up + .012 * lk, .03 * lk), "kat": (-.02 * ic, .02 * lk, .13 * lk), "cati": (0, -.015 * lk, .03 * lk), "yon": (0, 0, ara(t)), "kapi": (0, 0, -.30 - .10 * s - .12 * ic), "kas.p": (0, 0, .025 * ic + .02 * abs(lk)), "zil": (0, .06 * lk, 0)}, isiklar(kr, kr))
        return bas(p, {1: (.03 * up, -.10 * up, .20 * up)}, {1: (.25 * up, 0, 0)})
    def adimla(t, ph, L, H, oran=.70):
        q = (t + ph) % 1
        if q < oran: return (0, -L / 2 + L * q / oran, 0), 0
        w = (q - oran) / (1 - oran); return (0, L / 2 - L * soft(w), H * math.sin(math.pi * w)), math.sin(math.pi * w)
    def run(t):
        """1.8 sn: dört vuruşlu ağır yürüyüş; her kazıkta bütün ev gıcırdayıp o yana yatar, çatı bir an geç gelir."""
        A = {n: adimla(t, ph, .72, .30) for n, ph in ((1, 0), (4, .25), (2, .5), (3, .75))}; s, c = wave(t), wave(t, 1, .25); v = wave(t, 4, -.05)
        p = ekle(nefes(t, 1, .5), {"govde.p": (-.09 * s, 0, .02 * v - .02), "govde": (.03 + .02 * wave(t, 2), -.055 * s, .04 * c), "kat": (.02 * wave(t, 2, -.1), -.035 * wave(t, 1, -.08), -.03 * c), "cati": (.02 * wave(t, 2, -.2), -.05 * wave(t, 1, -.16), 0), "kir1.p": (0, 0, .015 + .015 * v), "kir2.p": (0, 0, .015 - .015 * v), "baca": (.03 * wave(t, 2, -.25), -.06 * wave(t, 1, -.2), 0), "yon": (0, 0, ara(t, 1.4)), "kapi": (0, 0, -.38 - .22 * wave(t, 2, -.1)), "posta": (.20 * wave(t, 2, -.2), .32 * wave(t, 1, -.2), 0), "zil": (.10 * wave(t, 2, -.2), .24 * wave(t, 1, -.25), 0), "esik": (.10 * v, 0, 0)}, isiklar(goz_kirp(t, .5), goz_kirp(t, .5)))
        return bas(p, {n: a for n, (a, _) in A.items()}, {n: (.35 * w, 0, 0) for n, (_, w) in A.items()})
    def sars(t, a, n=2.5, son=4): return yay((t - a) * n, 2.5, son) if t > a else 0.0
    def stomp(t):
        """1.286 sn, .9'da: geri yaslanır, sol ön kazığını toprağıyla söküp kaldırır, bir an tutar, bütün ağırlığıyla çakar; kiremitler hoplar, kapı çarpar."""
        u = key(t, (0, 0), (.42, 1), (.60, 1.05), (.70, 0)); d = key(t, (.62, 0), (.70, 1), (.86, .9), (1, 0)); j = sars(t, .7); sh = .010 * wave(t, 15) * u
        p = ekle(nefes(t, 1, .3), {"govde.p": (-.16 * u + .06 * d + sh, .14 * u - .16 * d, .10 * u - .20 * d + .03 * j), "govde": (-.17 * u + .13 * d, -.10 * u + .05 * d, .10 * u - .06 * d), "kat": (-.06 * u + .10 * d + .03 * j, 0, .08 * u), "cati": (-.05 * u + .08 * d + .04 * j, 0, 0), "kir1.p": (0, 0, .16 * d * (1 - soft((t - .7) / .16))), "kir2.p": (0, 0, .10 * d * (1 - soft((t - .72) / .2))), "baca": (.05 * j, .08 * j, 0), "yon": (0, 0, 1.6 * j), "kapi": (0, 0, -.15 - .10 * u - .85 * d), "posta": (.35 * u - .4 * d, .35 * j, 0), "zil": (.4 * j, .3 * j, 0), "esik": (-.2 * u + .25 * j, 0, 0), "kas.p": (0, 0, .05 * u - .03 * d), "ates.s": 1 + .3 * u}, isiklar(1 + .08 * u, 1 + .08 * u))
        return bas(p, {1: (-.12 * u - .28 * d, -.34 * u - .50 * d, 1.02 * u)}, {1: (-.45 * u, 0, 0)})
    def breath(t):
        """2.5 sn; 1.0'da (%40) açılır: kapıyı içeri çekip soluk alır, pencereleri büyür, çatısı kabarır; kapı savrulur, ocağı eşiğe dek kükrer. 2.35'e dek ağzı açık kalır (vur!), sonra yavaşça örter."""
        u = key(t, (0, 0), (.26, 1), (.36, 1.08), (.40, 0)); d = key(t, (.36, 0), (.41, 1), (.58, .9), (.94, .35), (1, 0)); a = key(t, (.36, 0), (.405, 1), (.93, 1), (1, .14)); pf = key(t, (.37, 0), (.42, 1), (.60, .85), (.76, .22), (.95, 0)); fl = 1 + .10 * wave(t, 19) + .06 * wave(t, 31); sh = .012 * wave(t, 26) * (u * (t > .2) + pf); so = key(t, (.62, 0), (.72, 1), (.82, -.6), (.92, .4), (1, 0))
        p = ekle(nefes(t, 2, .4), {"govde.p": (sh, .18 * u - .20 * d, .07 * u - .10 * d + .03 * so), "govde": (-.13 * u + .06 * d, 0, 0), "kat": (-.07 * u + .04 * d, sh, 0), "kat.s": (1 + .025 * u, 1 + .025 * u, 1 + .04 * u - .02 * d), "cati": (-.05 * u + .02 * d + .02 * so, 0, 0), "cati.p": (0, 0, .05 * u), "kir1.p": (0, 0, .05 * u + .03 * pf), "kir2.p": (0, 0, .03 * u + .05 * pf), "baca": (0, -.05 * u + .05 * so, 0), "yon": (0, 0, ara(t)), "kapi": (0, 0, -.30 * (1 - u) * (t < .4) - 2.15 * a + .10 * so * a), "kas.p": (0, 0, .06 * u + .02 * d), "posta": (.25 * u - .45 * d, .1 * so, 0), "zil": (.2 * u - .35 * d + .1 * so, 0, 0), "esik": (-.15 * u + .22 * d + .06 * so, 0, 0), "ates.p": (-.10 * pf, -.50 * pf, .02 * pf)}, isiklar(1.05 + .1 * u - .3 * pf, 1.05 + .1 * u - .3 * pf)); k = 1 + .35 * u + .85 * pf
        p["ates.s"] = (k, k * (1 + .5 * pf), (1 + .30 * u + .75 * pf) * fl); return bas(p, {1: (.04 * d, -.12 * d, 0), 2: (-.04 * d, -.12 * d, 0)})
    def tiles(t):
        """1.429 sn, 1.0'da: silkelenen ıslak köpek gibi; çatısı omuz omuza çalkalanır, sonunda kiremitlerini havaya atar."""
        g_ = key(t, (0, 0), (.16, 1), (.60, 1), (.72, .6), (.92, 0)); u = key(t, (.50, 0), (.64, 1), (.70, 0)); d = key(t, (.64, 0), (.70, 1), (.82, .5), (1, 0)); w = wave(t, 9); w2 = wave(t, 9, -.12); f1 = key(t, (.62, 0), (.76, 1)); hid = key(t, (.74, 1), (.80, .02), (.90, .02), (1, 1)); fp = f1 if t < .84 else 0
        p = ekle(nefes(t, 1, .3), {"govde.p": (.02 * w * g_, 0, -.10 * g_ - .06 * u + .14 * d), "govde": (.03 * g_ - .05 * d, .035 * w * g_, 0), "kat": (0, .06 * w2 * g_, .04 * w * g_), "cati": (-.10 * d, .13 * wave(t, 9, -.2) * g_, .05 * w2 * g_), "cati.p": (0, 0, -.05 * u + .13 * d), "kir1.p": (.1 * fp, 0, .05 * abs(w) * g_ + .95 * fp), "kir2.p": (-.1 * fp, -.05 * fp, .05 * abs(w2) * g_ + .75 * fp), "baca": (0, .16 * wave(t, 9, -.3) * g_, 0), "yon": (0, 0, T * 2 * soft(t)), "kapi": (0, 0, -.35 - .25 * w2 * g_), "posta": (0, .55 * wave(t, 4.5) * g_, 0), "zil": (0, .5 * wave(t, 4.5, .1) * g_, 0), "kas.p": (0, 0, -.05 * g_ + .06 * d), "esik": (.12 * w * g_, 0, 0)}, isiklar(1 - .55 * g_ * (1 - d), 1 - .55 * g_ * (1 - d))); p["kir1.s"] = p["kir2.s"] = hid; return bas(p)
    def invite(t):
        """3.429 sn, zil 2.4'te: toparlanır, kendine çeki düzen verir; gözleri tek tek altına döner, çatı penceresi yanar, kapı aralanır. Eğilir ve zilini kendi çalar: "Kimse var mı?" Kimse yok; pencereler söner."""
        k = key(t, (0, 0), (.12, 1), (.80, 1), (1, 0)); a = [key(t, (x, 0), (x + .035, 1.12), (x + .07, 1), (.86 + .02 * i, 1), (.94 + .02 * i, .02)) for i, x in enumerate((.12, .28, .44))]; hop = sum(math.sin(math.pi * max(0, min(1, (t - x) / .09))) for x in (.12, .28, .44)); z = sars(t, .68, 3.4, 2.2) + .25 * wave(t, 40) * key(t, (.60, 0), (.64, 1), (.68, 0)); bow = key(t, (.54, 0), (.68, 1), (.82, .8), (.95, 0)); g1 = 1 - key(t, (.10, 0), (.13, 1), (.90, 1), (.96, 0)); g2 = 1 - key(t, (.26, 0), (.29, 1), (.92, 1), (.98, 0))
        return bas(ekle(nefes(t, 2, .5), {"govde.p": (0, .03 * k - .10 * bow, .05 * k + .02 * hop - .07 * bow), "govde": (-.05 * k + .08 * bow, .02 * (a[0] - a[1]) * k, 0), "kat": (-.03 * k + .05 * bow, .02 * (a[0] - a[1]) * k, .05 * (a[0] - a[1])), "cati": (.05 * bow, 0, 0), "yon": (0, 0, ara(t)), "kapi": (0, 0, -.20 - .55 * key(t, (.46, 0), (.60, 1), (.84, 1), (.97, .1))), "kas.p": (0, 0, .055 * k + .02 * hop), "zil": (.35 * z, .95 * z, 0), "posta": (0, .10 * hop + .15 * z, 0), "ates.s": 1 + .25 * bow, "esik": (.1 * bow, 0, 0)}, isiklar(g1, g2, *a)))
    def cast(t):
        """1.429 sn, 1.0'da: içinde bir şey takırdar, iki kez hıçkırır, kapı açılır; sofra sandalyeleri eşikten fırlar."""
        h = [math.sin(math.pi * max(0, min(1, (t - x) / .13))) for x in (.10, .30)]; hs = h[0] + 1.3 * h[1]; u = key(t, (.44, 0), (.60, 1), (.70, 0)); d = key(t, (.62, 0), (.70, 1), (.84, .7), (1, 0)); j = sars(t, .7)
        return bas(ekle(nefes(t, 1, .3), {"govde.p": (.03 * wave(t, 13) * (hs + u) * .5, .12 * u - .24 * d, .07 * hs + .08 * u - .12 * d), "govde": (-.04 * hs - .12 * u + .20 * d, .05 * (h[0] - h[1]), 0), "kat": (.05 * hs - .05 * u + .10 * d, 0, .06 * (h[0] - h[1])), "cati": (.04 * hs + .06 * j, 0, 0), "cati.p": (0, 0, .05 * hs), "kir1.p": (0, 0, .06 * hs + .05 * d), "kir2.p": (0, 0, .05 * hs), "baca": (0, .10 * (h[0] - h[1]) + .08 * j, 0), "yon": (0, 0, ara(t)), "kapi": (0, 0, -.20 - .30 * hs - 1.85 * d + .15 * j), "kas.p": (0, 0, .04 * hs + .05 * u), "posta": (.3 * hs - .3 * d, .2 * j, 0), "zil": (.4 * j, .4 * hs, 0), "esik": (.15 * hs + .25 * d, 0, 0), "ates.s": 1 + .3 * hs + .5 * d}, isiklar(1 - .5 * min(1, hs) + .1 * u, 1 - .5 * min(1, hs) + .1 * u)))
    def stamp(t):
        """1.571 sn, 1.1'de fırlar: dört kazığını sırayla yere vurur (taşınıyoruz), sonra alçalıp öne yüklenir."""
        X = {2: .03, 1: .18, 4: .33, 3: .46}; U = {n: math.sin(math.pi * max(0, min(1, (t - x) / .14))) for n, x in X.items()}; im = sum(max(0, 1 - abs(t - x - .145) / .035) for x in X.values()); c = key(t, (.52, 0), (.66, 1), (1, 1)); yk = U[1] + U[3] - U[2] - U[4]
        p = ekle(nefes(t, 1, .3), {"govde.p": (-.07 * yk, .16 * c, .02 * sum(U.values()) - .06 * im - .18 * c), "govde": (-.05 * (U[1] + U[2]) + .04 * (U[3] + U[4]) + .10 * c, -.045 * yk, 0), "kat": (.03 * im + .06 * c, -.03 * yk, 0), "cati": (.04 * im - .04 * c, -.03 * yk, 0), "kir1.p": (0, 0, .06 * im), "kir2.p": (0, 0, .05 * im), "baca": (.05 * im, -.05 * yk, 0), "yon": (0, 0, ara(t)), "kapi": (0, 0, -.25 - .35 * im + .15 * c), "posta": (.25 * im, .30 * yk, 0), "zil": (.25 * im, .25 * yk, 0), "esik": (.2 * im - .1 * c, 0, 0), "kas.p": (0, 0, -.055 * c), "kas": (.10 * c, 0, 0), "ates.s": 1 + .2 * im + .2 * c}, isiklar(1 - .30 * c, 1 - .30 * c))
        return bas(p, {n: (0, -.05 * u, .42 * u) for n, u in U.items()}, {n: (.3 * u, 0, 0) for n, u in U.items()})
    def rush(t):
        """.7 sn döngü: kapısını kapayıp başını eğer, dört kazıkla dörtnala; çatısı geriye savrulur, kutusu arkadan uçar."""
        A = {n: adimla(t, ph, 1.05, .40, .5) for n, ph in ((1, 0), (2, .12), (3, .5), (4, .62))}; c = wave(t, 1, .2)
        p = ekle(nefes(t, 1, .5), {"govde.p": (0, -.05, -.10 + .07 * c), "govde": (.15 + .07 * wave(t), .02 * wave(t, 2), 0), "kat": (.06 + .03 * wave(t, 1, -.1), 0, .02 * wave(t, 2)), "cati": (-.07 + .05 * wave(t, 1, -.2), .02 * wave(t, 2, .1), 0), "cati.p": (0, .03, .02 + .02 * wave(t, 1, -.15)), "kir1.p": (0, .03, .06 + .05 * wave(t, 2)), "kir2.p": (0, .03, .06 - .05 * wave(t, 2)), "baca": (-.14 + .06 * wave(t, 1, -.25), 0, 0), "yon": (0, 0, T * t), "kapi": (0, 0, -.16 - .13 * wave(t, 2)), "posta": (.75 + .25 * wave(t, 1, -.2), .15 * wave(t, 2), 0), "zil": (.6 + .3 * wave(t, 2), .3 * wave(t, 2, .2), 0), "esik": (-.10 + .22 * wave(t, 2, -.1), 0, 0), "kas.p": (0, 0, -.055), "kas": (.10, 0, 0)}, isiklar(.70, .70)); p["ates.s"] = (1.2, 1.2, 1.35 + .1 * wave(t, 3))
        return bas(p, {n: a for n, (a, _) in A.items()}, {n: (.5 * w, 0, 0) for n, (_, w) in A.items()})
    def daze(t):
        """2.5 sn döngü: çarpmanın sersemliği; bacakları açılmış, ev kendi çevresinde yalpalar, gözleri ayrı ayrı kırpışır, ağzı açık, yel oku fırıldak."""
        s, c = wave(t), wave(t, 1, .25); g1 = .55 + .35 * wave(t, 3); g2 = .55 + .35 * wave(t, 3, .4)
        p = ekle(nefes(t, 2, .5), {"govde.p": (.09 * s, .06 * c + .05, -.26 + .02 * wave(t, 2)), "govde": (.05 * c - .05, .085 * s, .05 * c), "kat": (.05 * wave(t, 1, .1), .06 * wave(t, 1, -.12), .05 * s), "cati": (.05 * wave(t, 1, 0), .07 * wave(t, 1, -.22), .03 * c), "kir1.p": (0, 0, .03 + .02 * wave(t, 4)), "kir2.p": (0, 0, .03 - .02 * wave(t, 4)), "baca": (0, .11 * wave(t, 1, -.3), 0), "yon": (0, 0, T * 3 * t), "kapi": (0, 0, -1.75 + .35 * wave(t, 1, -.15)), "posta": (.2 * c, .5 * wave(t, 1, -.2), 0), "zil": (.15 * c, .5 * wave(t, 2, -.1), 0), "esik": (.10 + .08 * wave(t, 1, .4), 0, 0), "kas.p": (0, 0, .05 * wave(t, 2)), "kas": (0, .05 * s, 0)}, isiklar(g1, g2))
        return bas(p, {n: (s_ * .20, f * .14, 0) for n, (s_, f) in YON.items()})
    def hurt(t):
        v = key(t, (0, .4), (.2, 1), (1, 0)); j = yay(t, 2, 3); return bas(ekle(nefes(t, 1, .2), {"govde.p": (.03 * v, .12 * v, -.05 * v), "govde": (-.07 * v, .05 * v, .03 * v), "kat": (-.05 * v, .05 * v, .05 * v), "cati": (-.05 * v + .03 * j, .05 * j, 0), "kir1.p": (0, 0, .10 * v), "kir2.p": (0, 0, .06 * v), "baca": (0, .10 * j, 0), "yon": (0, 0, 1.2 * v), "kapi": (0, 0, -.30 - .5 * v), "posta": (.3 * j, .4 * j, 0), "zil": (0, .4 * j, 0), "kas.p": (0, 0, .05 * v), "ates.s": 1 - .3 * v, "esik": (.2 * j, 0, 0)}, isiklar(1 - .6 * v, 1 - .6 * v)))
    def stage(t):
        """2.0 sn: bir parçası daha koptu. Büzülür, kaşlarını indirir, kapısını örter; sonra bütün boyuyla doğrulur, sarsılır, kapısı açılır: "Yarın da burada olacağım!" Kiremitleri havalanır, ocağı kükrer."""
        c = key(t, (0, 0), (.24, 1), (.36, 1), (.48, 0)); r = key(t, (.36, 0), (.50, 1), (.78, 1), (1, 0)); w = wave(t, 21) * r; j = sars(t, .5, 2, 3)
        p = ekle(nefes(t, 1, .4), {"govde.p": (.016 * w, .06 * c + .05 * r, -.34 * c + .16 * r), "govde": (.10 * c - .15 * r, .010 * w, 0), "kat": (.09 * c - .09 * r, .014 * w, 0), "cati": (.07 * c - .07 * r, .018 * w, 0), "cati.p": (0, 0, -.05 * c + .10 * r), "kir1.p": (0, 0, .30 * r + .05 * w), "kir2.p": (0, 0, .20 * r - .05 * w), "baca": (0, .05 * w + .08 * j, 0), "yon": (0, 0, T * 2 * key(t, (.3, 0), (1, 1))), "kapi": (0, 0, -.30 + .22 * c - 1.6 * r - .06 * w), "posta": (.3 * c - .3 * r, .25 * wave(t, 6) * r, 0), "zil": (.2 * r, .55 * wave(t, 6) * r, 0), "esik": (.12 * c - .15 * r + .05 * w, 0, 0), "kas.p": (0, 0, -.06 * c + .07 * r), "ates.p": (-.06 * r, -.28 * r, 0)}, isiklar(1 - .75 * c + .10 * r, 1 - .75 * c + .10 * r)); k = 1 - .4 * c + .55 * r; p["ates.s"] = (k, k, k * (1 + .08 * wave(t, 17)))
        return bas(p, {1: (.10 * r, -.06 * r, 0), 2: (-.10 * r, -.06 * r, 0), 3: (.10 * r, .06 * r, 0), 4: (-.10 * r, .06 * r, 0)})
    IN = -1.0 # Oturunca tabanın indiği yer
    GOMULU = {n: (-s * .32, -f * .30, -1.02) for n, (s, f) in YON.items()}
    def die(t):
        """8 sn. Durur, sokağa son kez bakar. Kazıklarını birer birer toprağa sokar, ev kat kat iner ve oturur; tozu silkelenir. Pencereleri yeşilden altına tek tek döner, bacası doğrulur, kapısı kendiliğinden
        aralanır, eşiğine feneri çıkar. Yel oku en son durur: kapının baktığı yön. Artık bir adresi var."""
        q = t * 8; lk = key(q, (.1, 0), (.45, 1), (.7, 1), (1.05, -1), (1.3, 0)); X = {1: 1.10, 4: 1.55, 2: 2.0, 3: 2.45}; G = {n: key(q, (x, 0), (x + .75, 1)) for n, x in X.items()}; L = {n: math.sin(math.pi * max(0, min(1, (q - x + .20) / .40))) for n, x in X.items()}
        dn = .13 * (G[1] + G[4] + G[2]) + .61 * key(q, (2.55, 0), (3.35, 1)) ** 1.6; ot = q > 3.35; j = yay(q - 3.35, 1.6, 2.6) if ot else 0; eg = 1 - key(q, (2.6, 0), (3.35, 1)); sn = 1 - key(q, (3.3, 0), (4.2, 1)); ic = key(q, (7.0, 0), (7.45, 1), (7.95, 0))
        a = [key(q, (x, .02), (x + .22, 1.15), (x + .45, 1)) for x in (3.9, 4.6, 5.2)]; g1 = 1 - key(q, (.9, 0), (2.4, .45), (3.6, .5), (3.86, 1)); g2 = 1 - key(q, (.9, 0), (2.4, .45), (4.3, .5), (4.56, 1)); kp = key(q, (6.2, 0), (6.9, 1)) + .08 * math.sin(math.pi * key(q, (6.9, 0), (7.3, 1))); fn = key(q, (6.85, .02), (7.15, 1.1), (7.35, 1)); bc = key(q, (5.6, 0), (6.0, 1)); bh = math.sin(math.pi * key(q, (5.6, 0), (6.05, 1))); hf = 1 + .06 * wave(q, 2.5) + .05 * wave(q, 4.1, .2)
        ok = (1 - key(q, (6.4, 0), (7.6, 1))); yn = (.95 * wave(q, .28) + .55 * wave(q, .8, .2)) * ok
        p = ekle(kat(nefes(t, 5), sn), {"govde.p": (.05 * (G[4] - G[1] + G[2] * 0) * eg, 0, IN * dn + .035 * j), "govde": ((.07 * (G[1] - .3 * G[4])) * eg, (.05 * (G[1] - G[2])) * eg, .02 * lk), "kat": (.05 * eg * G[1] - .02 * ic, .03 * j, .15 * lk), "cati": (.03 * eg * G[1] + .03 * j, .04 * j, .03 * lk), "cati.p": (0, 0, .05 * max(0, -j) + .012 * ic), "kir1.p": (0, 0, .10 * max(0, j)), "kir2.p": (0, 0, .07 * max(0, -j)), "baca": (0, .10 * j - .13 * bc, 0), "baca.s": (1 + .04 * bh, 1 + .04 * bh, 1 - .06 * bh), "yon": (0, 0, yn), "kapi": (0, 0, -.30 * (1 - key(q, (2.4, 0), (3.4, 1))) - .20 * max(0, j) - 2.05 * kp), "posta": (.1 * j, .40 * j, 0), "zil": (.1 * j, .5 * j, 0), "esik": (.07 * dn, 0, 0), "kas.p": (0, 0, -.045 * key(q, (1, 0), (2.4, 1), (3.8, 1), (4.7, 0)) + .03 * bc)}, isiklar(g1, g2, *a))
        p["ates.s"] = (hf * (1 - .25 * sn * 0), 1, (1 - .35 * key(q, (1, 0), (3, 1), (5.5, 1), (6.4, 0))) * hf); p["fener.s"] = max(.02, fn); p["fener.p"] = (0, .30 * (1 - key(q, (6.85, 0), (7.3, 1))), 0)
        return bas(p, {n: tuple(V(GOMULU[n]) * G[n] + V((0, 0, .16)) * L[n] * (1 - G[n])) for n in YON})
    def stay(t):
        """4 sn döngü: oturmuş ev. Ocağı ve feneri titrer, kapısı esintide oynar, çatısı uyuyan birinin göğsü gibi kalkar iner."""
        p = die(1.0); s = wave(t); f = 1 + .06 * wave(t, 9) + .05 * wave(t, 14, .3)
        p = ekle(p, {"cati.p": (0, 0, .010 * s), "kat.s": (1, 1, 1 + .004 * s), "kapi": (0, 0, .07 * wave(t, 1, .2)), "posta": (0, .06 * wave(t, 1, .1), 0), "zil": (0, .04 * wave(t, 1, .3), 0), "yon": (0, 0, .03 * wave(t, 2)), "ates.s": (f, 1, f), "fener.s": (1, 1, 1 + .03 * wave(t, 7))}); return p
    for n, sec, f in (("idle", 5.6, idle), ("run", 1.8, run), ("stomp", 1.286, stomp), ("breath", 2.5, breath), ("tiles", 1.429, tiles), ("invite", 3.429, invite), ("cast", 1.429, cast), ("stamp", 1.571, stamp), ("rush", .7, rush), ("daze", 2.5, daze), ("hurt", .4, hurt), ("stage", 2.0, stage), ("die", 8.0, die), ("stay", 4.0, stay)): b.klip(n, sec, f)

def uret():
    from MDL_132 import sandalye
    reset(131); pisir("adressiz", [ev(), sandalye()], budget=6000, yogun={"e_numara": 1.5, "e_paspas": 1.5, "e_kutu": 1.5, "e_levha": 1.3, "e_sofra": 1.2, "e_alt": .45, "e_kayrak": 1.15, "e_kara": .3, "e_ic": .75, "e_toprak": .7, "s_agac": 1.5, "s_minder": 1.8, "s_bez": 1.6, "s_kara": .5})
    f = ROOT / "assets/textures/adressiz_kabartma.png"; Image.open(f).convert("RGB").save(f, optimize=True) # Kayıpsız, dosya küçülür
if __name__ == "__main__":
    if "--say" in sys.argv: reset(131); ev()
    else: uret()
