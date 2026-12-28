"""MDL_079 Mother Vellum / Parşömen Ana (BOS_002): dağıtılmayan her mektubu okumuş dev mantar. Şapkası geriye yatık bir başlık gibi durur; altındaki binlerce
solungaç yazılı sayfadır ve yüzünü çevreler. Ağzı mühür mumuyla kapalıdır: konuşamaz, yalnız okur. Karnındaki cildin kapağında "To Mother," yazar, altındaki
satırlar boştur; aradığı tek satır odur. Eteği üst üste binmiş mektuplar, kuşağında yuttuğu ulakların çantaları ve sönük feneri, önünde 13 numaralı BOŞ askı
(on iki ulak geldi; on üçüncü oyuncudur). Sağ elinde iplenmiş mektup destesi, sol parmağının ucu mürekkepten kara: satırı onunla izler.
Klipler ve vuruş anı (uyarı süresiyle aynı): idle run(kayma) fan(.8 sn, 7 sayfa turuncu yanar) slam(1.0) cast(1.0) read(1.4'te cilt tam açık, 3 sn'ye dek açık) hurt stage die.
Kemik `satir` ciltteki parlayan satırdır (ortasında 2 kelimelik boşluk), `kor` fan uyarısındaki 7 turuncu çizgi; ikisi de dinlenirken gövdenin içinde küçülüp saklanır.
Atlas tek başına: assets/textures/parsomen_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from posta import *
from mathutils import Matrix, Euler, Quaternion

BT, HB = math.radians(-26), V((0, -.74, 1.30)) # Cildin geriye yatışı ve merkezi
BW, BH = .98, 1.24
KM = Matrix.Translation(V((0, .06, 2.62))) @ Matrix.Rotation(math.radians(11), 4, 'Y') @ Matrix.Rotation(math.radians(-83), 4, 'X') # Şapkanın duruşu: önü kalkık, bir yana eğik
KR, KH = 1.72, 1.15
FACE = V((0, -.36, 2.40))

def eks(axis, a): e = Quaternion(V(axis).normalized(), a).to_euler('XYZ'); return (e.x, e.y, e.z)
def kitap(p): return HB + Matrix.Rotation(BT, 3, 'X') @ V(p)
def sapkada(p): return KM @ V(p)
def at_(o, m): o.data.transform(m); return o
def ekle(*ds):
    """Pozları toplar (ölçekler çarpılır): soluk alma her klibin altında sürer."""
    out = {}
    for d in ds:
        for k, v in d.items():
            if k.endswith(".s"):
                a, b = out.get(k, 1.0), v; a = a if hasattr(a, "__len__") else (a,) * 3; b = b if hasattr(b, "__len__") else (b,) * 3; out[k] = tuple(x * y for x, y in zip(a, b))
            else: o = out.get(k, (0, 0, 0)); out[k] = tuple(x + y for x, y in zip(o, v))
    return out

def sayfa_alt(m):
    """Şapkanın altı solungaç değil, kenarı yıpranmış yazılı yapraklar; aralarından okunmamışların mavisi sızar."""
    d = Dugum(m); c, h = d.boya(); x, y, z = d.sep(d.at("yer")); G = linear(MAVI); P = linear("d8c298"); I = linear("1c1830")
    rad = d.M("SQRT", d.M("ADD", d.M("MULTIPLY", x, x), d.M("MULTIPLY", y, y))); ang = d.M("ARCTAN2", y, x); under = d.S(z, .1, -.1)
    N = 44 / math.tau; q = d.M("MULTIPLY", d.M("ADD", ang, 7.0), N); f = d.M("FRACT", q); num = d.M("FLOOR", q); tone = d.noi(d.com(num, 3.1), 1.7, 0.0)
    page = d.X(tone, [v * .34 for v in P], [min(1, v * 1.4) for v in P]); page = d.X(d.S(f, .0, .85), [v * .30 for v in P], page) # Her yaprak öncekinin altına girer
    wob = d.noi(d.com(d.M("MULTIPLY", q, 2.2), d.M("MULTIPLY", rad, 26.0)), 1.6, 3.0); line = d.M("FRACT", d.M("MULTIPLY", rad, 15.0))
    ink = d.M("MULTIPLY", d.M("MULTIPLY", d.S(d.M("ABSOLUTE", d.M("SUBTRACT", d.M("ADD", line, d.M("MULTIPLY", d.M("SUBTRACT", wob, .5), 1.0)), .5)), .20, .10), d.M("MULTIPLY", d.S(f, .2, .3), d.S(f, .92, .85))), d.M("MULTIPLY", d.S(rad, .34, .40), d.S(d.noi(d.com(num, d.M("MULTIPLY", rad, 6.0)), 2.3), .38, .5)))
    page = d.X(d.M("MULTIPLY", ink, .85), page, I); page = d.X(d.S(rad, .40, .16), page, [v * .34 for v in G]); gap = d.M("MULTIPLY", d.S(f, .13, .03), d.S(d.noi(d.com(num, 9.0), 2.1), .35, .6)); page = d.X(gap, page, G)
    return d.bitir(d.X(under, c, page), d.M("ADD", h, d.M("MULTIPLY", d.M("SUBTRACT", d.M("MULTIPLY", f, .8), d.M("MULTIPLY", gap, 1.0)), under)))

def batik(m, z0, z1, hexc="120e26", guc=.9):
    """Aşağısı mürekkebe batmış: z1'den z0'a koyulaşır, sınırı kâğıt gibi emer."""
    d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry"); z = d.sep(geo.outputs["Position"])[2]
    return d.bitir(d.X(d.M("MULTIPLY", d.S(d.M("ADD", z, d.M("MULTIPLY", d.M("SUBTRACT", d.noi(geo.outputs["Position"], 3.2, 4.0), .5), .7)), z1, z0), guc), c, linear(hexc)), h)

def mother():
    VEL = paint("b_deri", "4a3a44", "a28c7e", "ecdaba", scale=1.5, stroke=(2.2, 2.2, .5), bump=.6, edge=.7, stain="4a2a60", crack=.3)
    CAP = sayfa_alt(sapka(paint("b_sapka", "3a2a42", "8c7278", "e2c8aa", scale=1.3, edge=.8, bump=.6, stain="3a2a78", moss=.12, moss_color="3f7a56"), damar=1.0, benek=.0, kenar=.35, ust_iz=.75, ic="4a2a4c", solungac=2))
    SHEET = paint("b_etek", "5e4c40", "b29c7a", "eadbb6", scale=1.4, stroke=(1.6, 1.6, .6), bump=.45, edge=.9, stain="4a3a6a", moss=.10, moss_color="3f7a56")
    PAGE = paint("b_sayfa", "8a7654", "d0bc92", "f4e8c8", scale=2.0, edge=.8, bump=.2, stain="6a5a78")
    INNER = golgesiz(paint("b_ic_sayfa", "8a7a64", "cbb890", "ecdfc0", scale=1.6, edge=.3, bump=.2, stain="5a5a90"))
    SEAL = paint("b_muhur", "2c1006", "6a2e12", "b8703a", scale=2.4, edge=.9, bump=.3)
    LEAF = golgesiz(paint("b_yaprak", "8c7a5a", "d6c698", "f8ecce", scale=2.0, edge=.9, bump=.2, stain="6a5a78"))
    ROOT = paint("b_kok", "1e1418", "5e4644", "ae907a", scale=2.4, stroke=(1.8, 1.8, .5), bump=.85, edge=.85, moss=.2, moss_color="3a7458")
    WAX = paint("b_mum", "4e2608", "a05c1c", "f0b45a", scale=1.8, edge=1.0, bump=.3); COVER = paint("b_kapak", "1a1026", "3a2448", "7a5a80", scale=1.8, bump=.5, edge=1.0, crack=.35); IRON = paint("b_demir", "15161d", "474c5a", "a9b0bd", scale=2.4, edge=1.0)
    LEATHER = paint("b_canta", "1a100c", "5a3a24", "9e7448", scale=2.0, edge=.9, crack=.3, moss=.35, moss_color="3f7a56"); ROPE = paint("b_ip", "3a2c1c", "8a7048", "cdb684", scale=4, edge=.5); DARK = paint("b_kara", "050409", "0d0a16", "1c1628", edge=.1); INK = paint("b_murekkep", "040308", "120e20", "2c2a50", scale=3, edge=.8)
    MUSH = sapka(paint("b_mantar", "14284a", "3f6694", "a0c8dc", scale=2.2, edge=.7), kenar=.6, damar=.5, solungac=14)
    EYE, BLUE, FIRE = light("goz", "3dff9a"), light("satir", MAVI), light("kor", "ff7a2e")
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .05, .15)), "bel": ("govde", (0, .04, .95)), "gogus": ("bel", (0, .04, 1.60)), "kafa": ("gogus", (0, -.02, 2.12)), "goz": ("kafa", tuple(FACE)), "sapka": ("kafa", (0, .10, 2.50)), "kor": ("sapka", (0, .05, 2.50))}
    for n, s in (("sol", 1), ("sag", -1)):
        bones["sap_" + n] = ("sapka", tuple(sapkada((s * .75, 0, .25)))); bones["etek_" + n] = ("bel", (s * .55, .05, .95)); bones["dal_" + n] = ("kok", (s * .6, 0, .12))
        bones["kol_" + n] = ("gogus", (s * .40, -.02, 1.98)); bones["on_" + n] = ("kol_" + n, (s * 1.12, -.16, 1.62)); bones["el_" + n] = ("on_" + n, (s * 1.02, -.92, 1.10))
    bones |= {"etek_on": ("bel", (0, -.45, .95)), "etek_ark": ("bel", (0, .55, .95)), "canta": ("bel", (-.62, .12, 1.0)), "cilt": ("gogus", tuple(HB + V((0, .2, 0)))), "kapak": ("cilt", tuple(kitap((-BW / 2, -.06, 0)))), "yap1": ("cilt", tuple(kitap((-BW / 2, -.05, 0)))), "yap2": ("cilt", tuple(kitap((-BW / 2, -.045, 0)))), "satir": ("cilt", tuple(kitap((0, .06, 0))))}
    for k, a in enumerate((60, 110, 160, 20)): bones[f"say{k}"] = ("sapka", tuple(sapkada((math.cos(math.radians(-a)) * .8, math.sin(math.radians(-a)) * .8, .2))))
    b = Beden("MDL_079", bones)
    # Gövde: etekten yüze uzanan deri sap
    b.koy(tube([(V((0, .05, .05)), .62), (V((0, .05, .5)), .56), (V((.03, .06, 1.0)), .47), (V((-.02, .08, 1.5)), .43), (V((0, .05, 1.95)), .36), (V((0, .02, 2.22)), .27), (V((0, .16, 2.52)), .22), (sapkada((0, 0, KH * .22)), .25), (sapkada((0, 0, KH * .55)), .26)], VEL, 12, .03), chain(["govde", "bel", "gogus", "kafa"], .25))
    # Yüz: gerilmiş deri maske; göz çukurları mürekkep ağlar, ağız mumla mühürlü
    b.koy(put(orb(.36, VEL, 2, .015, scale=(.84, .72, 1.34)), FACE, (-.25, 0, 0)), "kafa")
    F = lambda x, y, z: FACE + Matrix.Rotation(-.25, 3, 'X') @ V((x, y, z))
    for s in (-1, 1):
        b.koy(put(orb(.13, DARK, 1, .0, scale=(1.05, .5, .95)), F(s * .135, -.195, .06), (-.25, s * .45, -s * .5)), "kafa"); b.isi(put(orb(.078, EYE, 2, 0, scale=(1.15, .5, .62)), F(s * .142, -.262, .055), (-.25, s * .5, -s * .5)), "goz")
        b.koy(tube([(F(s * .035, -.25, .23), .045), (F(s * .16, -.24, .20), .055), (F(s * .31, -.10, .06), .02)], VEL, 5), "kafa") # Kederli kaş: içi yukarıda
        b.koy(tube([(F(s * .15, -.265, -.01), .034), (F(s * .165, -.245, -.17), .022), (F(s * .15, -.20, -.34), .026), (F(s * .15, -.17, -.44), .004)], INK, 4), "kafa") # Mürekkep gözyaşı
        for k, (x, y, z, l) in enumerate(((.30, -.10, .26, .62), (.37, .02, .20, .80), (.40, .14, .10, .70))): # Saç yerine yırtık şeritler
            P = F(s * x, y, z); q = V((.055, -.045 * s, 0)) if s > 0 else V((.055, .045, 0)); b.koy(levha([P - q, P + q, P + q * 1.3 + V((s * .10, -.03, -l * .55)), P + q * .4 + V((s * .12, .0, -l)), P - q * 1.1 + V((s * .07, 0, -l * .8))], PAGE, (s * .005, -.005, 0), (s * -.005, .005, 0)), "kafa")
    damga(VEL, CIZIK, F(0, -.3, -.10), (0, -1, .25), (0, 0, 1), .40, .30, .2, guc=.7)
    b.koy(put(lathe([(.120, 0), (.115, .025), (.085, .034)], SEAL, 11, .010, 9), F(0, -.205, -.235), (math.pi / 2 - .05, 0, 0)), "kafa"); damga(SEAL, MUHUR, F(0, -.23, -.235), (0, -1, .05), (0, 0, 1), .20, .20, .14)
    for x, l in ((-.06, .12), (.045, .20)): b.koy(tube([(F(x, -.20, -.32), .024), (F(x, -.19, -.32 - l * .6), .016), (F(x, -.18, -.32 - l), .026)], SEAL, 4), "kafa")
    for k in range(11): # Yaka: omuzlarına inen mektuplar; çocukların yazdıkları öne gelir
        a = -math.pi / 2 + (k - 5) * .50 + R(-.05, .05); d = V((math.cos(a), math.sin(a), 0)); q = V((-d.y, d.x, 0)); c0 = V((0, .03, 2.10)); l = R(.50, .62) if abs(k - 5) > 1 else .34; w = R(.15, .19)
        b.koy(levha([c0 + d * .22 - q * w * .6, c0 + d * .22 + q * w * .6, c0 + d * (.22 + l) + q * w * 1.1 + V((0, 0, -l * .42)), c0 + d * (.25 + l) - q * w * .9 + V((0, 0, -l * .5))], PAGE, d * .003 + V((0, 0, .007)), d * -.003 + V((0, 0, -.007))), "gogus")
    # Şapka
    def capw(co):
        q = KM.inverted() @ co; w = soft((abs(q.x) - .55) / .7); return {"sapka": 1 - w, "sap_sol" if q.x > 0 else "sap_sag": w}
    b.koy(at_(kap(KR, KH, CAP, 24, .10, sark=.10, halka=(.96, .8, .55, .28), ic=.14, derin=.42, alt=(.78, .48)), KM), capw)
    for x, y, r in ((.55, .75, .20), (.80, .45, .13), (.30, 1.0, .12), (-.85, .1, .15), (-.7, -.6, .12)): # Üstünde çocukları: yeni bitmiş şapkacıklar
        z = KH * (1 - (math.hypot(x, y) / KR) ** 2.2); p = sapkada((x, y, z - .06)); u = (KM.to_3x3() @ V((x * .35, y * .35, 1))).normalized(); b.koy(tube([(p, r * .35), (p + u * r * 1.2, r * .28)], VEL, 4), capw(p).__class__ and (lambda co, w=capw(p): w)); b.koy(at_(kap(r, r * .7, MUSH, 7, .05, halka=(.6,), alt=()), Matrix.Translation(p + u * r * 1.1) @ u.to_track_quat('Z', 'Y').to_matrix().to_4x4()), (lambda co, w=capw(p): w))
    def leaf(a, r0, r1, w, lift, cap=.0):
        """Başlığın içinden sarkan gerçek yaprak: a yönünde, solungaca yatık, ucu ışığa kalkık."""
        d = V((math.cos(a), math.sin(a), 0)); q = V((-d.y, d.x, 0)); prof = lambda r: KH * .42 * .75 * (1 - soft((r / KR - .3) / .7)) - .10 * (r / KR)
        pts = [d * r0 - q * w * .32, d * r0 + q * w * .32, d * (r1 * .97) + q * w * .55, d * r1 + q * w * .1, d * (r1 * .98) - q * w * .5]
        return [sapkada(p + V((0, 0, prof(p.length) - .035 - lift * ((p.length - r0) / (r1 - r0)) - cap))) for p in pts]
    # Sırtında kocaman 'LOST' damgası ve ulak ipiyle dikilmiş yırtık: biri onu bir zamanlar onarmış
    U = (KM.to_3x3() @ V((0, 0, 1))).normalized(); damga(CAP, HALKA, sapkada((-.25, -.20, KH * .8)), U, KM.to_3x3() @ V((0, -1, 0)), 1.25, 1.25, .8, guc=.8, yuz=.3, don=-.35)
    ust = lambda x, y, e=.0: sapkada((x, y, KH * (1 - (math.hypot(x, y) / KR) ** 2.2) + .02 + e)); tear = [(.12, .30), (.28, .52), (.24, .78), (.42, 1.02), (.40, 1.30)]
    b.koy(tube([(ust(*p), w) for p, w in zip(tear, (.01, .05, .065, .055, .02))], DARK, 4), "sapka")
    for (x, y), t_ in zip(tear[1:] + [(.33, .90)], (.2, -.1, .25, .1, -.15)): b.koy(tube([(ust(x - .13, y + t_ * .3, -.02), .022), (ust(x, y, .05), .022), (ust(x + .13, y - t_ * .3, -.02), .022)], ROPE, 4), "sapka")
    n_ = (KM.to_3x3() @ V((0, 0, -1))).normalized(); seven = []
    for k in range(20): # Son dördü dışarı taşar: silüet testere gibi
        a = math.tau * (k + .3) / 20 + R(-.04, .04); r1 = KR * (R(1.04, 1.20) if k % 2 else R(.86, .98)); deg = math.degrees(a) % 360; bone = next((f"say{j}" for j, m in enumerate((300, 250, 200, 340)) if abs(deg - m) < 25 and k % 2), None)
        pts = leaf(a, .55, r1, R(.30, .42), R(.06, .16)); b.koy(levha(pts, LEAF, n_ * .006, n_ * -.006), bone or (lambda co, w=capw(sum(pts, V()) / 5): w))
    damga(LEAF, EL_YAZISI, sapkada((0, 0, 0)), n_, (0, 0, 1), 1, 1, 9, guc=.7, yuz=.3, tekrar=1.4)
    for k in range(7): # Yelpazenin 7 sayfası: uyarıda satırları kor gibi yanar
        a = -math.pi / 2 + (k - 3) * .42
        for r0, r1, w in ((.60, .90, .12), (.97, 1.34, .14), (1.41, KR * 1.06, .15)): b.isi(levha([p for p in leaf(a, r0, r1, w, .05, .07)], FIRE, n_ * .004, n_ * -.004), "kor")
    # Cilt: arka kapak ve sayfa bloğu gövdeye mumla yapışık; ön kapak menteşeli
    BM = Matrix.Translation(HB) @ Matrix.Rotation(BT, 4, 'X')
    b.koy(at_(put(block((BW + .10, .05, BH + .10), COVER, 0, 0, .015), (0, .17, 0)), BM), "cilt"); b.koy(at_(put(block((BW - .04, .20, BH - .06), INNER, .004, 0, .02), (.01, .045, 0)), BM), "cilt")
    b.koy(at_(tube([(V((-BW / 2 - .03, .05, -BH / 2 - .06)), .11), (V((-BW / 2 - .05, .05, 0)), .12), (V((-BW / 2 - .03, .05, BH / 2 + .06)), .11)], COVER, 6), BM), "cilt")
    b.koy(at_(put(block((BW + .08, .05, BH + .10), COVER, 0, 0, .015), (.04, -.105, 0)), BM), "kapak"); up = BM.to_3x3() @ V((0, 0, 1)); fr = BM.to_3x3() @ V((0, -1, 0)); damga(COVER, KAPAK, kitap((.04, -.13, .02)), fr, up, .92, 1.12, .09)
    b.koy(at_(levha([(-.42, -.078, -.55), (.46, -.078, -.54), (.46, -.078, .54), (-.42, -.078, .56)], INNER, (0, .0, 0), (0, .003, 0)), BM), "kapak")
    damga(INNER, EL_YAZISI, kitap((0, -.04, 0)), fr, up, .84, 1.05, .2, guc=.45); damga(INNER, EL_YAZISI, kitap((0, -.04, 0)), -fr, up, .84, 1.05, .2, guc=.8)
    for x in (-1, 1):
        for z in (-1, 1): b.koy(at_(put(block((.16, .035, .16), IRON, 0, 0, 0), (.04 + x * (BW / 2 - .035), -.125, z * (BH / 2 - .03)), (0, math.pi / 4 * 0, 0)), BM), "kapak")
    b.koy(at_(put(lathe([(.12, 0), (.11, .04), (.08, .045)], WAX, 9, .008), (BW / 2 + .03, -.13, 0), (math.pi / 2, 0, 0)), BM), "kapak"); damga(WAX, MUHUR, kitap((BW / 2 + .03, -.17, 0)), fr, up, .22, .22, .08)
    for n, y in (("yap1", -.066), ("yap2", -.061)): b.koy(at_(levha([(-BW / 2, y, -.55), (.0, y - .004, -.56), (.46, y, -.54), (.47, y, .55), (.0, y - .004, .57), (-BW / 2, y, .56)], INNER, (0, -.002, 0), (0, .002, 0)), BM), n)
    # Parlayan satırlar: dördü mavi; ortadakinin iki kelimelik boşluğu altındır (geçilecek yer)
    GOLD = light("altin", "ffc23c")
    def strip(x0, x1, z, m, h=.035): b.isi(at_(levha([(x0, -.075, z - h), (x1, -.075, z - h * .8), (x1, -.075, z + h), (x0, -.075, z + h * .8)], m, (0, -.003, 0), (0, .003, 0)), BM), "satir")
    for x0, x1, z in ((-.36, -.08, .36), (-.03, .38, .36), (-.38, .10, .18), (.15, .36, .18), (-.38, -.12, 0), (.18, .40, 0), (-.36, .02, -.18), (.07, .38, -.18), (-.38, .06, -.36)): strip(x0, x1, z, BLUE)
    strip(-.07, .13, 0, GOLD, .045)
    # Mum: ciltten ve omuzdan sızar
    for p, l, bone in ((kitap((-.35, .02, BH / 2 + .05)), .5, "cilt"), (kitap((.10, -.02, -BH / 2 - .02)), .30, "cilt"), (kitap((.34, -.02, -BH / 2 - .02)), .44, "cilt"), (kitap((-.22, -.02, -BH / 2 - .02)), .22, "cilt")):
        down = V((0, -.04, -1)); b.koy(tube([(p, .05), (p + down * l * .5, .032), (p + down * l * .9, .03), (p + down * l, .045)], WAX, 5), bone)
    # Kollar: burulmuş kökler, kâğıt yenler
    for n, s in (("sol", 1), ("sag", -1)):
        ch = chain(["gogus", "kol_" + n, "on_" + n, "el_" + n], .16); sh, el, wr = (V(bones[q + n][1]) for q in ("kol_", "on_", "el_"))
        b.koy(tube([(V((s * .18, .05, 1.95)), .16), (sh, .175), (sh.lerp(el, .55) + V((0, 0, .07)), .13), (el, .145), (el.lerp(wr, .5) + V((s * .05, 0, .03)), .11), (wr, .10)], ROOT, 7, .02), ch)
        tw = [sh.lerp(el, t) + V((0, math.sin(t * 9) * .13, .07 + math.cos(t * 9) * .13)) for t in (.1, .4, .7, 1)] + [el.lerp(wr, t) + V((math.sin(t * 8) * .11, 0, .05 + math.cos(t * 8) * .09)) for t in (.35, .7, 1)]; b.koy(tube([(p, .045 - .004 * i) for i, p in enumerate(tw)], ROOT, 4), ch)
        tw = [sh.lerp(el, t) + V((0, math.sin(t * 9 + 3.1) * .14, .05 + math.cos(t * 9 + 3.1) * .13)) for t in (.0, .35, .65, 1)] + [el.lerp(wr, t) + V((math.sin(t * 8 + 3.1) * .12, 0, .03 + math.cos(t * 8 + 3.1) * .10)) for t in (.35, .7, 1)]; b.koy(tube([(p, .055 - .005 * i) for i, p in enumerate(tw)], ROOT, 4), ch)
        for t, l in ((.25, .34), (.5, .46), (.72, .30), (.95, .38)): p = sh.lerp(el, t); b.koy(tube([(p + V((0, 0, -.08)), .03), (p + V((s * .05, -.03, -.08 - l * .6)), .018), (p + V((s * .01, -.02, -.08 - l)), .004)], ROOT, 3), ch) # Kolundan sarkan saçak kökler
        for x, z, q_ in ((.62, .11, .15), (.84, .10, .10)): p = V((s * x, .0, V(sh).lerp(el, (x - .4) / .72).z + z)); b.koy(tube([(p, q_ * .3), (p + V((s * .03, .02, q_ * .9)), q_ * .25)], VEL, 4), ch); b.koy(put(kap(q_, q_ * .7, MUSH, 7, .05, halka=(.6,), alt=()), p + V((s * .03, .02, q_ * .8)), (.1, s * .2, 0)), (lambda co, w=ch(p): w))
        b.koy(tube([(el, .05), (el + V((s * .20, .22, .16)), .035), (el + V((s * .26, .34, .38)), .004)], ROOT, 4), "on_" + n) # Dirsek dikeni
        d = (wr - el).normalized(); side = V((0, 0, 1)).cross(d).normalized(); u = d.cross(side)
        ring = lambda c, r, j=0: [c + (side * math.cos(t) + u * math.sin(t)) * r * (1 + j * math.sin(t * 5)) for t in [math.tau * k / 8 for k in range(9)]]
        b.koy(yaprak([ring(el + d * .22, .13), ring(el + d * .5, .19), ring(el + d * .78, .29, .14)], SHEET, .010), "on_" + n)
        b.koy(put(orb(.135, ROOT, 1, .02), wr + d * .04), "el_" + n); long = s > 0
        for k, (x, l) in enumerate(((-.10, .30), (-.03, .52 if long else .36), (.05, .34), (.12, .24))):
            r = wr + d * .1 + side * x; m = r + d * l * .55 + u * (.09 - .05 * (k == 3)); t = r + d * l + V((0, 0, -.12 - .10 * (not long))); dark = long and k == 1
            b.koy(tube([(r, .048), (m, .042), (t, .006)], INK if dark else ROOT, 4), "el_" + n)
    B0 = V(bones["el_sag"][1]) + V((.02, -.34, -.18)) # Sağ elde iplenmiş deste
    for k in range(3): b.koy(put(block((.42 - .03 * k, .28, .07), PAGE, .006, 0, 0), B0 + V((R(-.02, .02), R(-.02, .02), k * .078 - .08)), (.3, 0, R(-.15, .15))), "el_sag")
    b.koy(put(block((.05, .31, .25), ROPE, 0, 0, 0), B0, (.3, 0, 0)), "el_sag"); damga(PAGE, ZARF, B0 + V((0, 0, .1)), (0, -.3, 1), (0, 1, 0), .40, .28, .1)
    # Etek: mektuplardan dikilmiş, arkası kuyruklu
    cols, prof = 18, ((1.12, .54), (.80, .70), (.40, .90), (.05, 1.12)); rows = []
    for i, (z, r) in enumerate(prof):
        row = []
        for j in range(cols + 1): a = math.tau * (j % cols) / cols; f = 1 + (.09 * i / 3) * math.sin((j % cols) * 2.45); back = 1 + .30 * max(0, math.sin(a)) * i / 3; row.append(V((math.cos(a) * r * f, .05 + math.sin(a) * r * f * back, z + (.10 * (j % 2) * (1 if i == 3 else 0)))))
        rows.append(row[::-1])
    def skirt(co):
        w = soft((1.05 - co.z) / .8); a = math.atan2(co.y, co.x); side = "etek_ark" if a > .8 and a < 2.34 else "etek_on" if -2.34 < a < -.8 else "etek_sol" if abs(a) <= .8 else "etek_sag"; return {"bel": 1 - w, side: w}
    b.koy(yaprak(rows, SHEET, .012), skirt); batik(SHEET, .02, .50, guc=.85)
    for y in (-1, 1): damga(SHEET, EL_YAZISI, (0, y * .9, .5), (0, y, .35), (0, 0, 1), 1, 1, 1.2, guc=.5, yuz=.45, tekrar=1.1)
    for x in (-1, 1): damga(SHEET, EL_YAZISI, (x * .9, .1, .5), (x, 0, .35), (0, 0, 1), 1, 1, 1.2, guc=.5, yuz=.72, tekrar=1.1)
    damga(SHEET, IADE, (.62, -.72, .45), (.6, -.8, .4), (0, 0, 1), .46, .46, .3, don=.25); damga(SHEET, COCUK, (0, 1.15, .5), (0, 1, .35), (0, 0, 1), .62, .62, .5, don=-.12); damga(SHEET, HALKA, (-.75, -.6, .4), (-.7, -.7, .4), (0, 0, 1), .44, .44, .3, don=-.3)
    for k in range(13): # Bel kuşağından sarkan tek tek mektuplar; pulu ve damgası üstünde
        a = math.tau * (k + .5) / 13 + R(-.08, .08); r0, r1 = .60, .60 + R(.20, .30); z0, z1 = 1.10, R(.50, .68); w = R(.15, .19); d = V((math.cos(a), math.sin(a) + .0, 0)); q = V((-d.y, d.x, 0)); t = R(-.06, .06)
        pts = [d * r0 - q * w + V((0, .05, z0)), d * r0 + q * w + V((0, .05, z0)), d * r1 + q * (w + t) + V((0, .05, z1 + R(0, .06))), d * r1 - q * (w - t) + V((0, .05, z1))]; b.koy(levha(pts, PAGE, d * .008, d * -.008), skirt)
    # Kuşak: yutulmuş ulakların eşyası
    b.koy(tube([(V((math.cos(a) * .60, .05 + math.sin(a) * .60, 1.09 + .03 * math.sin(a * 3))), .04) for a in [math.tau * k / 14 for k in range(15)]], ROPE, 4), "bel")
    def bag(p, rz, bone, w=.36):
        m = Matrix.Translation(V(p)) @ Matrix.Rotation(rz, 4, 'Z'); b.koy(at_(block((w, .18, .30), LEATHER, .01, 0, .03), m), bone); b.koy(at_(put(block((w + .04, .21, .09), LEATHER, .006, 0, 0), (0, 0, .14)), m), bone); b.koy(at_(tube([(V((-.12, .04, .15)), .02), (V((0, .10, .30)), .02), (V((.12, .04, .15)), .02)], LEATHER, 3), m), bone)
    bag((-.80, .10, .86), -1.45, "canta"); bag((.42, .74, .86), 2.6, "etek_ark"); bag((-.36, .80, .80), 3.5, "etek_ark", .30); damga(LEATHER, ARMA, (-.90, .10, .84), (-1, 0, .2), (0, 0, 1), .26, .26, .1); damga(LEATHER, ARMA, (.48, .84, .84), (.5, .85, .2), (0, 0, 1), .26, .26, .12)
    L = V((-.70, -.42, .74)); b.koy(put(lathe([(.10, .16), (.06, .22), (.015, .28)], IRON, 6, 0), L), "canta"); b.koy(put(lathe([(.075, -.02), (.075, .16)], DARK, 6, 0), L), "canta"); b.koy(put(lathe([(.09, -.05), (.09, -.01)], IRON, 6, 0), L), "canta"); b.koy(tube([(L + V((0, 0, .27)), .014), (L + V((.06, .05, .36)), .014)], IRON, 3), "canta") # Sönük fener
    H = V((.68, -.42, .90)); b.koy(tube([(H + V((-.06, .06, .2)), .02), (H + V((.0, -.02, .10)), .018), (H + V((.05, -.05, -.06)), .018), (H + V((.0, -.08, -.10)), .015), (H + V((-.05, -.08, -.04)), .004)], IRON, 4), "bel") # 13'ün boş askısı
    q = V((.75, -.65, .1)).normalized(); b.koy(at_(lathe([(.12, 0), (.12, .025)], IRON, 10, 0), Matrix.Translation(H + V((.06, -.06, .10))) @ q.to_track_quat('Z', 'Y').to_matrix().to_4x4()), "bel"); damga(IRON, NO13, H + V((.07, -.07, .10)), q, (0, 0, 1), .23, .23, .08)
    # Eteğin altından uzanan kökler: kaymayı onlar yapar
    for k in range(11):
        a = math.tau * (k + .5) / 11; l = R(.5, .8); d = V((math.cos(a), math.sin(a) * 1.12, 0)); q = V((-d.y, d.x, 0)) * R(-.25, .25); b.koy(tube([(d * .82 + V((0, .05, .10)), .10), (d * 1.16 + q * .5 + V((0, .05, .11)), .075), (d * (1.16 + l * .6) + q + V((0, .05, .05)), .045), (d * (1.16 + l) + q * 2 + V((0, .05, .02)), .006)], ROOT, 4), "dal_sol" if (k % 2) else "dal_sag")
    for a, r in ((-2.0, 1.42), (-.9, 1.36), (.3, 1.5), (2.5, 1.55), (1.4, 1.75)): b.koy(put(levha([(-.17, -.11, 0), (.17, -.11, 0), (.17, .11, 0), (-.17, .11, 0)], PAGE, (0, 0, .006), (0, 0, -.006)), (math.cos(a) * r, math.sin(a) * r, .035), (R(-.1, .1), R(-.1, .1), R(0, 3))), "kok")
    klipler(b); return b.kapat()

AX = Matrix.Rotation(BT, 3, 'X') @ V((0, 0, 1)) # Kapağın menteşe ekseni
def cilt(o, f=0.0, lit=0.0):
    """o: kapak açıklığı 0-1; f: yaprakların titremesi; lit: parlayan satır."""
    return {"kapak": eks(AX, -2.75 * o), "yap1": eks(AX, -2.60 * max(0, o * 1.12 - .12) + .25 * f), "yap2": eks(AX, -2.40 * max(0, o * 1.3 - .3) + .4 * f), "satir.s": max(.02, lit)}
SAK = {"kor.s": .01, "satir.s": .02}
ZINCIR = ("kok", "govde", "bel", "gogus", "kafa", "sapka")
def dunya(p, chain_):
    """Pozdaki kemik zincirinin dünya dönüşümü: kopan yaprak gövdeden bağımsız yere konur."""
    M = Matrix.Identity(4)
    for n in chain_:
        h = iskelet._heads[n]; s = p.get(n + ".s", 1.0); s = s if hasattr(s, "__len__") else (s,) * 3
        M = M @ Matrix.LocRotScale(h + V(p.get(n + ".p", (0, 0, 0))), Euler(p.get(n, (0, 0, 0)), 'XYZ'), V(s)) @ Matrix.Translation(-h)
    return M
def etek(x=0.0, y=0.0, ac=0.0): return {"etek_on": (x - ac, 0, 0), "etek_ark": (x + ac, 0, 0), "etek_sol": (x * .3, y - ac, 0), "etek_sag": (x * .3, y + ac, 0)}

def klipler(b):
    def nefes(t, n=1, g=1.0):
        s = wave(t, n) * g; l = wave(t, n, -.18) * g
        return {"gogus": (.018 * s, 0, .015 * l), "kafa": (.02 * l, 0, 0), "sapka": (.025 * l, .015 * wave(t, n, -.3) * g, 0), "sap_sol": (0, -.05 * wave(t, n, -.25) * g, 0), "sap_sag": (0, .05 * wave(t, n, -.25) * g, 0), "canta": (0, .04 * l, 0), **{f"say{k}": (.05 * wave(t, 2 * n, .21 * k) * g, .04 * wave(t, n, .17 * k) * g, 0) for k in range(4)}}
    def idle(t):
        """Okur: cilt yarı aralık soluk alır, kara parmak satırı izler, sona varınca durur, başını hayır der gibi çevirir, sayfayı değiştirir."""
        line = key(t, (0, -1), (.42, 1), (.52, 1), (.66, -1), (1, -1)); no = wave(t, 8) * key(t, (.44, 0), (.48, 1), (.58, 1), (.64, 0)); turn = key(t, (.62, 0), (.74, 1), (.86, 0)); o = .24 + .05 * wave(t, 2) + .20 * turn
        p = ekle(nefes(t, 2), SAK, etek(.03 * wave(t, 2, .1), .03 * wave(t, 1)), {"govde.p": (0, 0, .02 * wave(t, 2)), "bel": (0, .02 * wave(t), 0), "kafa": (.03, 0, .10 * line + .07 * no), "sapka": (-.17, 0, 0), "goz.p": (.02 * line, 0, -.01), "kol_sag": (.04 * wave(t, 2, .1), .06, 0), "el_sag": (.05 * wave(t, 2, -.1), 0, 0), "kol_sol": (-.05 + .05 * wave(t, 2, -.1), 0, .10 * line), "on_sol": (-.10 - .12 * turn, 0, .14 * line), "el_sol": (.10 + .15 * turn, 0, .10 * line), "dal_sol": (0, 0, .02 * wave(t)), "dal_sag": (0, 0, -.02 * wave(t))}); p.update(cilt(o, turn, 0)); return p
    def run(t):
        """Yürümez, kayar: kökler sırayla uzanıp çeker, etek arkada kalır, koca başlık geç yetişir."""
        s, c = wave(t), wave(t, 1, .25); pull = wave(t, 2)
        p = ekle(nefes(t, 1, .6), SAK, etek(.16 + .06 * wave(t, 2, -.2), .05 * s), {"kok.p": (0, 0, 0), "govde.p": (.05 * s, -.05 * pull, .03 + .02 * wave(t, 2, .2)), "govde": (.05, .04 * s, .05 * c), "bel": (.05 + .03 * pull, -.03 * s, 0), "gogus": (.04, -.04 * wave(t, 1, -.1), -.05 * c), "sapka": (.05 * wave(t, 2, -.25) - .22, .06 * wave(t, 1, -.22), 0), "sap_sol": (0, .06 * wave(t, 2, -.3), 0), "sap_sag": (0, -.06 * wave(t, 2, -.3), 0), "kol_sol": (-.10 + .16 * s, 0, 0), "on_sol": (.10 * wave(t, 1, -.15), 0, 0), "kol_sag": (-.10 - .16 * s, 0, 0), "on_sag": (-.10 * wave(t, 1, -.15), 0, 0), "dal_sol": (.0, 0, .16 * s), "dal_sol.p": (0, -.16 * c, .05 * max(0, s)), "dal_sag": (.0, 0, .16 * s), "dal_sag.p": (0, .16 * c, .05 * max(0, -s)), "canta": (.10 * wave(t, 2, -.2), .10 * s, 0)}); p.update(cilt(.16 + .05 * wave(t, 2, -.2), .3 * wave(t, 2))); return p
    def fan(t):
        """1.3 sn; .8'de salar: başlığı geriye gerer, yedi yaprağın satırı kor olur; sonra boynunu öne savurup yaprakları yelpaze gibi yollar."""
        q = t * 1.3; u = key(q, (0, 0), (.62, 1), (.76, 1.12), (.86, 0)); d = key(q, (.78, 0), (.90, 1), (1.02, .75), (1.3, 0)); fire = key(q, (.10, 0), (.5, .85), (.76, 1.06), (.86, 0)); sh = wave(q, 14) * .02 * u
        p = ekle(nefes(t, 1, .4), etek(-.06 * u + .14 * d), {"satir.s": .02, "kor.s": max(.01, fire), "govde.p": (0, .16 * u - .20 * d, .05 * u - .06 * d), "bel": (-.10 * u + .12 * d, 0, 0), "gogus": (-.14 * u + .20 * d, 0, sh), "kafa": (-.10 * u + .16 * d, 0, 0), "sapka": (-.20 * u + .42 * d, sh, 0), "sap_sol": (0, -.22 * u + .34 * d, -.12 * u + .30 * d), "sap_sag": (0, .22 * u - .34 * d, .12 * u - .30 * d), "kol_sol": (.30 * u - .50 * d, -.40 * u - .10 * d, 0), "kol_sag": (.30 * u - .50 * d, .40 * u + .10 * d, 0), "on_sol": (-.30 * u + .30 * d, 0, .2 * d), "on_sag": (-.30 * u + .30 * d, 0, -.2 * d), "el_sol": (-.35 * u + .3 * d, 0, 0), "el_sag": (-.35 * u + .3 * d, 0, 0), "goz.s": 1 + .25 * u})
        p.update({k: v for k, v in cilt(.12 + .10 * d).items() if k != "satir.s"})
        for k in range(4): p[f"say{k}"] = (-.20 * u + .75 * d, 0, 0); p[f"say{k}.p"] = (0, -.35 * d, -.10 * d)
        return p
    def slam(t):
        """1.6 sn; 1.0'da vurur: iki kolu başının üstüne kalkar, gövde uzar, bir an asılı kalır, bütün ağırlığıyla iner; başlık sarsılır, etek kabarır."""
        q = t * 1.6; u = key(q, (0, 0), (.60, 1), (.86, 1.05), (1.0, 0)); d = key(q, (.88, 0), (1.0, 1), (1.22, .92), (1.6, 0)); j = yay((q - 1.0) / .6, 2.5, 4) if q > 1 else 0; sh = wave(q, 13) * .018 * u
        p = ekle(nefes(t, 1, .3), SAK, etek(.0, 0, .05 * u + .20 * max(0, j) + .10 * d), {"govde.p": (sh, .16 * u - .26 * d, .16 * u - .14 * d + .05 * j), "govde.s": (1 - .04 * u + .07 * d, 1 - .04 * u + .07 * d, 1 + .07 * u - .08 * d), "bel": (-.12 * u + .16 * d, 0, 0), "gogus": (-.20 * u + .24 * d, 0, 0), "kafa": (-.12 * u - .06 * d, 0, 0), "sapka": (-.10 * u - .06 * d + .16 * j, .05 * j, 0), "sap_sol": (0, .20 * u - .20 * d - .16 * j, 0), "sap_sag": (0, -.20 * u + .20 * d + .16 * j, 0), "kol_sol": (-1.75 * u - .15 * d, -.30 * u + .10 * d, .10 * d), "kol_sag": (-1.75 * u - .15 * d, .30 * u - .10 * d, -.10 * d), "on_sol": (-.55 * u + .42 * d, 0, 0), "on_sag": (-.55 * u + .42 * d, 0, 0), "el_sol": (-.6 * u - .35 * d, 0, 0), "el_sag": (-.6 * u - .35 * d, 0, 0), "on_sol.p": (.10 * d, -.12 * d, -.22 * d), "on_sag.p": (-.10 * d, -.12 * d, -.22 * d), "el_sol.p": (.05 * d, -.10 * d, -.26 * d), "el_sag.p": (-.05 * d, -.10 * d, -.26 * d), "el_sol.s": 1 + .15 * d, "el_sag.s": 1 + .15 * d, "goz.s": 1 + .2 * u, "canta": (.2 * j, .25 * j, 0), "dal_sol.p": (0, 0, .10 * u * 0 + .14 * max(0, j)), "dal_sag.p": (0, 0, .14 * max(0, -j))}); p.update(cilt(.10 + .22 * max(0, j), j)); return p
    def cast(t):
        """1.5 sn; 1.0'da salar: içine soluk çeker, başlık yüzüne kapanır; sonra bir şemsiye gibi açılıp sporu ve harfleri püskürtür."""
        q = t * 1.5; u = key(q, (0, 0), (.72, 1), (.90, 1.08), (1.0, 0)); d = key(q, (.90, 0), (1.03, 1), (1.2, .8), (1.5, 0)); w = wave(q, 6) * d * .06; sh = wave(q, 11) * .015 * u
        p = ekle(nefes(t, 1, .3), SAK, etek(0, 0, -.10 * u + .20 * d), {"govde.p": (0, 0, -.10 * u + .16 * d), "govde.s": (1 + .07 * u - .03 * d, 1 + .07 * u - .03 * d, 1 - .05 * u + .05 * d), "gogus": (.14 * u - .16 * d, 0, sh), "kafa": (.10 * u - .14 * d, 0, 0), "sapka": (.38 * u - .24 * d + w, w, 0), "sapka.s": 1 - .07 * u + .10 * d, "sap_sol": (0, .10 * u - .10 * d, .50 * u - .30 * d), "sap_sag": (0, -.10 * u + .10 * d, -.50 * u + .30 * d), "kol_sol": (-.30 * u - .55 * d, .30 * u - .60 * d, .30 * u), "kol_sag": (-.30 * u - .55 * d, -.30 * u + .60 * d, -.30 * u), "on_sol": (-.35 * u - .25 * d, 0, .3 * u), "on_sag": (-.35 * u - .25 * d, 0, -.3 * u), "el_sol": (.3 * u - .5 * d, 0, 0), "el_sag": (.3 * u - .5 * d, 0, 0), "goz.s": (1, 1, 1 - .55 * u + .25 * d)}); p.update(cilt(.10 + .16 * d, w * 4))
        for k in range(4): p[f"say{k}"] = (.3 * u - .5 * d + w, w * 2, 0)
        return p
    def read(t):
        """3.4 sn; 1.4'te cilt ardına dek açık ve satır yanıyor, 3.0'a dek açık kalır (satır mermisi ve kendine çekme bunu kullanır): başı cilde eğilir, parmağı boşluğu gösterir."""
        q = t * 3.4; o = key(q, (0, .07), (.25, .02), (1.25, 1.03), (1.4, 1), (3.0, 1), (3.3, .0), (3.4, .07)); lit = key(q, (.85, 0), (1.4, 1), (2.95, 1), (3.1, 0)); h = key(q, (.1, 0), (1.2, 1), (3.0, 1), (3.35, 0)); line = key(q, (1.3, -1), (2.0, 0), (2.4, 0), (2.9, 1), (3.3, 0)) * h; fl = wave(q, 5) * .22 * h; snap = key(q, (3.1, 0), (3.22, 1), (3.4, 0))
        p = ekle(nefes(t, 3, .7), etek(.04 * wave(q, 1.5) * h, 0, .06 * h), {"kor.s": .01, "govde.p": (0, .06 * h, .10 * h - .04 * snap), "bel": (-.06 * h, 0, 0), "gogus": (-.05 * h + .06 * snap, 0, 0), "kafa": (.20 * h, 0, .09 * line), "goz.s": 1 + .22 * h, "goz.p": (.025 * line, 0, -.02 * h), "sapka": (-.17 - .15 * h, .04 * wave(q, .6) * h, 0), "sap_sol": (0, -.12 * h, -.16 * h), "sap_sag": (0, .12 * h, .16 * h), "kol_sag": (-.55 * h, .75 * h, -.35 * h), "on_sag": (-.55 * h, 0, -.55 * h), "el_sag": (-.35 * h, 0, .06 * wave(q, 1)), "kol_sol": (-.20 * h, -.10 * h, -.18 * h + .05 * line), "on_sol": (-.08 * h, 0, -.22 * h + .15 * line), "el_sol": (.22 * h, 0, -.10 * h + .10 * line)}); p.update(cilt(o, fl * (o > .9), lit * (1 + .06 * wave(q, 4)))); return p
    def hurt(t):
        v = key(t, (0, .4), (.2, 1), (1, 0)); j = yay(t, 2, 3); p = ekle(SAK, etek(-.10 * v, .05 * j), {"govde.p": (0, .16 * v, -.04 * v), "bel": (-.08 * v, .05 * v, 0), "gogus": (-.14 * v, 0, .12 * v), "kafa": (-.16 * v, .16 * v, .1 * v), "sapka": (.18 * j - .1 * v, .14 * j, 0), "sap_sol": (0, .25 * j, 0), "sap_sag": (0, -.25 * j, 0), "goz.s": (1.05, 1, 1 - .65 * v), "kol_sol": (-.35 * v, -.25 * v, .35 * v), "kol_sag": (-.45 * v, .25 * v, -.45 * v), "on_sol": (-.3 * v, 0, 0), "on_sag": (-.4 * v, 0, 0), "canta": (0, .3 * j, 0)}); p.update(cilt(.07 + .16 * v, j)); return p
    def stage(t):
        """2.2 sn: cilde sarılıp büzülür (kapak çarpar), sonra doğrulup bütün sayfalarını açar; cilt boş satırını gösterir, kollar iki yana kalkar."""
        q = t * 2.2; u = key(q, (0, 0), (.45, 1), (.80, 1.05), (1.0, 0)); d = key(q, (.85, 0), (1.08, 1), (1.75, .95), (2.2, 0)); w = wave(q, 7) * d; sh = wave(q, 12) * .02 * u
        p = ekle(nefes(t, 1, .3), etek(0, 0, -.12 * u + .26 * d + .03 * w), {"kor.s": max(.01, .95 * key(q, (.9, 0), (1.1, 1), (1.7, 1), (1.95, 0))), "govde.p": (sh, -.05 * u, -.20 * u + .28 * d), "govde.s": (1 + .06 * u - .03 * d, 1 + .06 * u - .03 * d, 1 - .08 * u + .08 * d), "bel": (.12 * u - .10 * d, 0, 0), "gogus": (.22 * u - .22 * d, 0, .03 * w), "kafa": (.22 * u - .20 * d, .03 * w, 0), "sapka": (.34 * u - .28 * d + .02 * w, .04 * w, 0), "sapka.s": 1 - .05 * u + .13 * d, "sap_sol": (0, .10 * u - .16 * d + .04 * w, .4 * u - .34 * d), "sap_sag": (0, -.10 * u + .16 * d - .04 * w, -.4 * u + .34 * d), "goz.s": 1 - .6 * u + .45 * d, "kol_sol": (.10 * u - .55 * d, .35 * u - .80 * d, -.35 * u + .35 * d), "kol_sag": (.10 * u - .55 * d, -.35 * u + .80 * d, .35 * u - .35 * d), "on_sol": (-.35 * u - .60 * d, 0, -.35 * u + .75 * d), "on_sag": (-.35 * u - .60 * d, 0, .35 * u - .75 * d), "el_sol": (.2 * u - .5 * d + .08 * w, 0, 0), "el_sag": (.2 * u - .5 * d + .08 * w, 0, 0), "canta": (0, .12 * w, 0)}); p.update(cilt(max(0, .06 * (1 - u) + .85 * d), .8 * w, max(.02, d)))
        for k in range(4): p[f"say{k}"] = (.25 * u - .45 * d + .10 * w * (1 if k % 2 else -1), .1 * w, 0)
        return p
    def die(t):
        """3.4 sn: cilde bakar, satır bir kez altın yanıp söner; sayfalar tek tek kopup havada durur, gövde kendi içine iner, başlık arkaya devrilir;
        hepsi aynı anda (2.55) yere iner; en son kapak kapanır. Geriye önde mühürlü, kapalı cilt kalır."""
        q = t * 3.4; a = key(q, (0, 0), (.4, 1)); lit = key(q, (.15, 0), (.5, 1), (1.0, 1), (1.35, 0)); f = key(q, (1.0, 0), (2.1, 1)) ** 1.4; drop = key(q, (2.55, 0), (2.85, 1)) ** 1.8; sh = wave(q, 9) * .015 * (1 - f) * a; cl = key(q, (2.75, 0), (3.02, 1)); j = yay((q - 2.1) / .9, 2, 5) if q > 2.1 else 0; e = key(q, (.9, 0), (1.5, 1))
        p = {"kor.s": .01, "govde.p": (sh, .10 * f, -.02 * f), "govde.s": (1 + .22 * f, 1 + .18 * f, 1 - .50 * f), "bel": (-.05 * a, 0, 0), "gogus": (-.06 * a - .12 * f, 0, sh), "gogus.p": (0, .05 * f, -.42 * f), "kafa": (.30 * a - .30 * f, .10 * f, 0), "kafa.p": (0, .10 * f, -.30 * f), "goz.s": max(.02, 1 - e), "sapka": (.10 * a - .62 * f + .05 * j, .30 * f, 0), "sapka.p": (0, .30 * f, -.10 * f), "sap_sol": (0, .25 * f + .06 * j, 0), "sap_sag": (0, -.25 * f - .06 * j, 0),
            "kol_sag": (-.50 * a + .85 * f, .70 * a - 1.35 * f, -.30 * a * (1 - f)), "on_sag": (-.40 * a + .60 * f, -.15 * f, -.45 * a * (1 - f)), "el_sag": (.3 * f, 0, 0), "kol_sol": (-.20 * a + .45 * f, -.10 * a + .80 * f, -.18 * a * (1 - f)), "on_sol": (-.08 * a + .28 * f, .15 * f, -.2 * a * (1 - f)), "el_sol": (.22 * a, 0, 0), "cilt.p": (0, -.42 * f, .10 * f), "cilt": (-.10 * f, 0, .06 * f), "canta": (0, .5 * f, 0), "canta.p": (-.08 * f, 0, .12 * f), **etek(0, 0, .30 * f)}
        op = key(q, (0, .07), (.5, 1), (2.7, 1)) * (1 - cl); p.update(cilt(op, .3 * wave(q, 3) * (1 - f), lit))
        up_ = (KM.to_3x3() @ V((0, 0, -1))).rotation_difference(V((0, 0, 1)))
        for k, (x, y, z) in enumerate(((.95, -1.35, 2.5), (.05, -1.95, 2.9), (-1.15, -1.45, 2.3), (1.45, -.75, 2.1))): # Kopuş sırası: 0.5 sn'den başlar; havada asılı kalırlar, hepsi aynı anda iner
            g = key(q, (.5 + .33 * k, 0), (1.15 + .33 * k, 1)); hv = .05 * wave(q, .7, .25 * k) * (1 - drop); M = dunya(p, ZINCIR); head = V(iskelet._heads[f"say{k}"])
            W = (M @ head).lerp(V((x, y, z + hv)), g); W = W.lerp(V((x * 1.15, y * 1.05, .05 + .012 * k)), drop); turn = Quaternion((0, 0, 1), k * 1.9 + .5 * drop) @ up_
            Q = M.to_quaternion().slerp(Quaternion((1, 0, 0), .35 * hv * 9) @ Quaternion((1, 0, 0), .8 * (1 - drop)) @ turn, max(g * .8, drop)); L = M.inverted() @ W - head; E = (M.to_quaternion().inverted() @ Q).to_euler('XYZ')
            p[f"say{k}.p"] = tuple(L); p[f"say{k}"] = (E.x, E.y, E.z)
        return p
    for n, sec, f in (("idle", 5.0, idle), ("run", 2.0, run), ("fan", 1.3, fan), ("slam", 1.6, slam), ("cast", 1.5, cast), ("read", 3.4, read), ("hurt", .4, hurt), ("stage", 2.2, stage), ("die", 3.4, die)): b.klip(n, sec, f)

if __name__ == "__main__":
    reset(79); pisir("parsomen", [mother()], budget=6000)
