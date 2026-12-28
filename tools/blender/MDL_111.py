"""MDL_111 Buzdolabı Şövalyesi (boyanmış, iskeletli). Ön yüz -Y, sağ el -X. Soğuk Ocak Tarikatı'nın son zırhı: gövdesi krem emaye bir soğuk dolap;
menteşeli göğüs kapağı (kapi), krom sürgüsünde kırmızı kurdele, aralığından sıcak sarı ışık. Kapağın ardında raflar ve kapaklı bir tabak: saklanan yemek.
Kapakta "Back by evening" notu ve kapalı ocak arması, yanda PERISHABLE. KEEP UPRIGHT. levhası, sırtta dövme demir kangal, tepede baca sorguçlu buzluk miğfer, kayışla bağlı koli.
İki silah da modeldedir: masa (WPN_012 buz maşası; masa_cene öbür kolu) ve satir (WPN_013 kiler satırı). Silah elden aşağı uzar: kol kalkınca kolun devamıdır.
Klipler: idle run attack run_attack cast hit die + guard breath shoulder open rest."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *
from iskelet import *
from mathutils import Euler
import posta
from PIL import Image, ImageDraw, ImageFont

FAST = "--hizli" in sys.argv
reset(111)
HR = V(-.6, -.12, .8) # Silahı tutan el.
BONES = {
    "kok": (None, (0, 0, 0)), "kalca": ("kok", (0, .03, .62)), "gogus": ("kalca", (0, .03, .72)), "kapi": ("gogus", (-.37, -.21, 1.03)), "surgu": ("kapi", (.27, -.36, 1.06)),
    "kurdele": ("kapi", (.27, -.385, 1.0)), "kurdele2": ("kurdele", (.29, -.41, .76)), "kafa": ("gogus", (0, .0, 1.53)), "siper": ("kafa", (0, -.17, 1.84)), "koli": ("gogus", (0, .2, 1.52)),
    "kol_sol": ("gogus", (.45, .02, 1.3)), "dirsek_sol": ("kol_sol", (.56, .02, 1.03)), "el_sol": ("dirsek_sol", (.59, -.09, .83)),
    "kol_sag": ("gogus", (-.45, .02, 1.3)), "dirsek_sag": ("kol_sag", (-.56, .02, 1.03)), "el_sag": ("dirsek_sag", (-.59, -.09, .83)),
    "masa": ("el_sag", tuple(HR)), "masa_cene": ("masa", (HR.x, HR.y, HR.z - .3)), "satir": ("el_sag", tuple(HR)),
    "bacak_sol": ("kalca", (.19, .03, .58)), "diz_sol": ("bacak_sol", (.2, .0, .33)), "bacak_sag": ("kalca", (-.19, .03, .58)), "diz_sag": ("bacak_sag", (-.2, .0, .33)),
    "etek_on": ("kalca", (0, -.2, .62)), "etek_ark": ("kalca", (0, .26, .62)), "etek_sol": ("kalca", (.36, .03, .62)), "etek_sag": ("kalca", (-.36, .03, .62)),
}
arm_ = rig(BONES)

def resimler():
    """Zırhın üstündeki yazılar: arma, levha, not, etiket. posta.damga ile boyaya izdüşer."""
    c = 384; sheet = Image.new("RGBA", (c * 4, c * 4), (0, 0, 0, 0)); F = lambda s: ImageFont.truetype(str(ROOT / "assets/arayuz/GrenzeGotisch.ttf"), s)
    def cell(n, f): im = Image.new("RGBA", (c, c), (0, 0, 0, 0)); f(ImageDraw.Draw(im)); sheet.paste(im, ((n % 4) * c, (n // 4) * c))
    def arma(d): # Kapalı ocak: kemerli ağız, iki kanat kapı, sönmüş ama saklanmış tek kor.
        k = (52, 60, 84, 255); d.ellipse([10, 10, 374, 374], outline=k, width=15); d.arc([92, 74, 292, 274], 180, 360, fill=k, width=24); d.line([(104, 172), (104, 306)], fill=k, width=24); d.line([(280, 172), (280, 306)], fill=k, width=24); d.line([(76, 306), (308, 306)], fill=k, width=24)
        d.line([(192, 90), (192, 300)], fill=k, width=9)
        for x in (128, 216): d.rectangle([x, 176, x + 40, 214], outline=k, width=8); d.rectangle([x, 232, x + 40, 284], outline=k, width=8)
        d.ellipse([178, 206, 206, 234], fill=(196, 60, 36, 255))
    def levha(d):
        d.rectangle([0, 0, 384, 384], fill=(226, 212, 176, 255)); d.rectangle([14, 14, 370, 370], outline=(120, 28, 24, 255), width=12)
        d.text((192, 34), "PERISHABLE", font=F(70), fill=(120, 28, 24, 255), anchor="ma", stroke_width=3); d.text((192, 116), "KEEP", font=F(96), fill=(30, 26, 40, 255), anchor="ma", stroke_width=4); d.text((192, 196), "UPRIGHT", font=F(92), fill=(30, 26, 40, 255), anchor="ma", stroke_width=4)
        for x in (110, 274): d.polygon([(x, 300), (x - 30, 334), (x + 30, 334)], fill=(120, 28, 24, 255)); d.line([(x, 330), (x, 356)], fill=(120, 28, 24, 255), width=14)
    def notu(d):
        d.rectangle([0, 0, 384, 384], fill=(236, 226, 196, 255)); d.text((192, 60), "Back by", font=F(112), fill=(36, 34, 70, 255), anchor="ma", stroke_width=3); d.text((192, 176), "evening.", font=F(112), fill=(36, 34, 70, 255), anchor="ma", stroke_width=3); d.line([(60, 320), (300, 306)], fill=(36, 34, 70, 255), width=9)
    def yara(d): # Emayenin eski çentikleri: her biri bir kış.
        for k in range(12): x = 40 + (k % 6) * 56 + (k // 6) * 8; y = 60 + (k // 6) * 160; d.line([(x, y), (x + 8, y + 110)], fill=(70, 46, 38, 255), width=11)
    def akinti(d): # Perçinden ve menteşeden inen pas.
        for k in range(26):
            x = R(20, 364); h = R(90, 360); w_ = R(5, 16); a = int(R(90, 210))
            for q in range(12): d.line([(x + math.sin(q) * 2, 6 + h * q / 12), (x + math.sin(q + 1) * 2, 6 + h * (q + 1) / 12)], fill=(112, 52, 24, int(a * (1 - q / 12))), width=int(w_ * (1 - q / 16)) + 1)
    def cizik(d): # Kırık emaye: altından koyu demir.
        for k in range(9):
            x, y = R(30, 350), R(30, 350); r = R(10, 36); pts = [(x + math.cos(a_) * r * R(.5, 1.2), y + math.sin(a_) * r * R(.5, 1.2)) for a_ in [math.tau * j / 8 for j in range(8)]]
            d.polygon(pts, fill=(58, 34, 28, 255), outline=(250, 240, 214, 255)); d.line([(x, y), (x + R(-90, 90), y + R(-90, 90))], fill=(58, 34, 28, 220), width=5)
    for n, f in enumerate((arma, levha, notu, yara, akinti, cizik)): cell(n, f)
    import tempfile
    p = pathlib.Path(tempfile.mkdtemp()) / "sovalye.png"; sheet.save(p); posta._sheet[0] = str(p)
resimler()

E = dict(scale=1.3, stroke=(1.3, 1.3, 1.3), crack=.5, bump=.25, edge=.8, stain="8a4a24", moss=.28, moss_color="cfe4f4")
ENAMEL = paint("emaye", "666460", "b2b0a4", "e8e8de", **E)
DOOR = paint("kapak", "72706a", "bebcb0", "f2f2ea", **{**E, "crack": .3, "moss": .1})
RUST = paint("pas", "2c1410", "70381e", "b8713a", scale=3, edge=.7, bump=.6)
IRON = paint("demir", "0c0e18", "2c3142", "76809a", scale=2.4, stroke=(1, 1, 2), stain="4a2a1c", edge=.95, bump=.5)
CHROME = paint("krom", "2e3648", "8c98ac", "f2f6ff", scale=3, stroke=(1, 1, 2.5), edge=1.0, bump=.2)
MAIL = paint("zincir", "0a0c14", "343a4c", "8a94aa", scale=9, stroke=(1, 1, 1.6), edge=.5, bump=1.0)
LEATHER = paint("kayis", "1e120e", "4e3222", "94683e", scale=4, edge=.7)
WOOL = paint("kurdele", "6a1310", "c02a20", "ff7a50", scale=3, stroke=(3, 3, .6), edge=.5)
PARCEL = paint("koli", "5e4126", "a87c49", "d8b077", scale=2, stroke=(.6, 3, 3), stain="6a3a20", edge=.7)
ROPE = paint("ip", "4b3a26", "8f7750", "cbb588", scale=6, edge=.5)
STEEL = paint("celik", "20283a", "6c7a92", "e6eefc", scale=2.6, stroke=(3, 1, 1), stain="3a2218", edge=1.0, bump=.3)
WOOD = paint("sap", "1c1210", "54362a", "966a4a", scale=4, stroke=(3, 3, .4), edge=.7)
SIGN = paint("levha", "b8a884", "e0d2ac", "f8f0d4", scale=2, edge=.5)
NOTE = paint("not", "c8b88e", "eadfba", "fff8e0", scale=3, edge=.3)
SHELF = posta.golgesiz(paint("ic", "3a2410", "7a5024", "d89a48", scale=3, edge=.6))
DISH = posta.golgesiz(paint("tabak", "5a5c6c", "b4bccc", "ffffff", scale=4, edge=.9))
ICE = paint("buz", "4a7ea8", "a4d4f0", "f4fcff", scale=3, edge=1.0, bump=.4)
WARM, CORE, SEAM, COLD = light("ic_isik", "ffc054"), light("ic_cekirdek", "fff0b8"), light("sizinti", "ffc868"), light("soguk", "9fdcff")

def rounded(hx, hy, r, seg):
    out = []
    for cx, cy, a0 in ((hx - r, hy - r, 0), (r - hx, hy - r, .5), (r - hx, r - hy, 1), (hx - r, r - hy, 1.5)):
        for k in range(seg + 1): a = math.pi * (a0 + .5 * k / seg); out.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
    return out
def rbox(rows, mat, seg=2, rough=.0, sharp=42, caps=(True, True)):
    """Köşesi yuvarlak kutu: rows [(yarı en, yarı derin, merkez y, z, köşe)] aşağıdan yukarı."""
    bm = bmesh.new(); rings = [[bm.verts.new((x, y + cy, z)) for x, y in rounded(hx, hy, r, seg)] for hx, hy, cy, z, r in rows]; n = len(rings[0])
    for a, b in zip(rings, rings[1:]):
        for k in range(n): bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    if caps[0]: bm.faces.new(list(reversed(rings[0])))
    if caps[1]: bm.faces.new(rings[-1])
    return make(bm, mat, rough, 3, sharp=sharp)
def slab_y(rows, mat, at, seg=2, sharp=42, caps=(True, True)):
    """Ön yüze bakan yastık: rows [(yarı en, yarı boy, öne çıkış, köşe)] arkadan öne."""
    return put(rbox([(hx, hz, 0, out, r) for hx, hz, out, r in rows], mat, seg, 0, sharp, caps), at, (math.pi / 2, 0, 0))
def rivet(at, n, r=.014, mat=IRON): q = Vector(n).to_track_quat('Z', 'Y').to_euler(); return put(lathe([(r, 0), (r * .55, r * .7)], mat, 5, 0), at, q)
def quad(w, h, at, mat, rot=(math.pi / 2, 0, 0)):
    bm = bmesh.new(); f = [bm.verts.new((x * w / 2, y * h / 2, 0)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; bm.faces.new(f); return put(make(bm, mat), at, rot)

P, L = {}, {}
# ---------- Dolabın gövdesi: yuvarlak köşeli emaye, iki demir kuşak, perçin.
o = [rbox([(.33, .21, .03, .585, .1), (.385, .245, .03, .63, .12), (.4, .255, .03, .9, .13), (.4, .255, .03, 1.28, .13), (.385, .245, .03, 1.42, .14), (.32, .2, .03, 1.505, .14), (.2, .13, .03, 1.54, .1)], ENAMEL, 2, .004)]
for z in (.655, 1.385): o.append(rbox([(.4, .257, .03, z - .024, .13), (.418, .272, .03, z - .018, .135), (.418, .272, .03, z + .018, .135), (.4, .257, .03, z + .024, .13)], IRON, 2, .002, caps=(False, False)))
for z in (.655, 1.385):
    for x in (-.3, .3): o.append(rivet((x, .302, z), (0, 1, 0)))
    for s in (-1, 1): o += [rivet((s * .419, y, z), (s, 0, 0)) for y in (-.09, .15)]
# Sırt: dövme demir kangal (soğuğun döndüğü yer), pas akmış.
coil = []
for k in range(6): z = .78 + k * .1; coil += [(V(-.24 if k % 2 == 0 else .24, .318, z), .014), (V(.24 if k % 2 == 0 else -.24, .318, z), .014)]
o.append(tube(coil, RUST, 4)); o += [tube([(V(x, .3, .74), .012), (V(x, .3, 1.32), .012)], IRON, 4) for x in (-.15, .15)]
o += [put(lathe([(.05, 0), (.075, .02), (.06, .05)], IRON, 8, 0), (.415, .03, 1.18), (0, math.pi / 2, 0)), put(solid((.012, .012, .07), RUST, 0), (.47, .03, 1.2), (.5, 0, 0))] # Yanındaki ayar düğmesi: hep "biraz soğuk"ta.
o.append(quad(.27, .27, (.4085, .03, .95), SIGN, (math.pi / 2, 0, math.pi / 2))); o += [rivet((.409, .03 + y, .95 + z), (1, 0, 0), .011, CHROME) for y in (-.115, .115) for z in (-.115, .115)]
o.append(rbox([(.13, .13, 0, 1.525, .06), (.17, .16, 0, 1.55, .08), (.15, .15, 0, 1.585, .07)], IRON, 1)) # Boyunluk
P["dolap"] = bind(join(o, "dolap"), "gogus")
posta.damga(SIGN, 1, (.41, .03, .95), (1, 0, 0), (0, 0, 1), .25, derin=.03, yuz=.5)
# İçi: ışıklı oyuk, iki raf, kavanoz, konserve ve kapaklı tabak.
o = [slab_y([(.34, .375, 0, .07), (.34, .375, .006, .07)], IRON, (0, -.223, 1.03), 2, caps=(False, True))]
for z in (.9, 1.12): o.append(put(solid((.6, .07, .016), SHELF, 0), (0, -.262, z)))
o += [put(lathe([(.13, 0), (.14, .012), (.1, .014)], DISH, 10, 0), (0, -.262, 1.13), (0, 0, 0), (1, .5, 1)), put(lathe([(.1, 0), (.092, .05), (.05, .09), (.012, .098), (.018, .12)], DISH, 9, 0), (0, -.262, 1.143), (0, 0, 0), (1, .5, 1))]
o += [put(lathe([(.036, 0), (.036, .08), (.024, .095)], m, 6, 0), (x, -.262, z)) for x, z, m in ((-.2, .908, ICE), (-.11, .908, RUST), (.14, .908, SHELF), (.23, .908, DISH), (-.22, .7, RUST), (.0, .7, DISH), (.2, .7, SHELF))]
P["ic"] = bind(join(o, "ic"), "gogus")
L["ic"] = bind(join([quad(.62, .69, (0, -.232, 1.03), WARM), quad(.4, .16, (0, -.234, 1.2), CORE)], "ic_i"), "gogus")
L["sizinti"] = bind(slab_y([(.374, .409, 0, .09), (.374, .409, .012, .09)], SEAM, (0, -.212, 1.03), 2), "gogus")
# ---------- Kapak: kabarık emaye, demir pervaz, arma, menteşe, krom sürgü, not.
D = (0, -.222, 1.03)
o = [slab_y([(.35, .385, 0, .08), (.362, .397, .02, .09), (.362, .397, .075, .09), (.335, .37, .11, .09), (.2, .24, .13, .08)], DOOR, D, 2)]
o.append(slab_y([(.365, .4, .028, .09), (.374, .409, .036, .09), (.374, .409, .058, .09), (.365, .4, .066, .09)], IRON, D, 2, caps=(False, False)))
for z in (.78, 1.28): # Yelpaze biçimli dövme menteşe.
    o.append(put(plate([(-.02, -.035), (.1, -.03), (.2, -.012), (.23, 0), (.2, .012), (.1, .03), (-.02, .035)], .014, IRON, .004), (-.345, -.334, z), (math.pi / 2, 0, 0))); o.append(tube([(V(-.372, -.29, z - .05), .024), (V(-.372, -.29, z + .05), .024)], IRON, 6)); o += [rivet((x, -.35, z), (0, -1, 0), .011, CHROME) for x in (-.3, -.2)]
o += [rivet((.3, -.336, z), (0, -1, 0)) for z in (.72, 1.35)]
P["kapak"] = bind(join(o, "kapak"), "kapi")
posta.damga(DOOR, 0, (-.02, -.35, 1.12), (0, -1, 0), (0, 0, 1), .33, derin=.06, yuz=.6); posta.damga(DOOR, 3, (-.12, -.35, .74), (0, -1, 0), (0, 0, 1), .16, .08, derin=.06, guc=.8)
for at, w_, h_ in (((-.22, -.35, 1.16), .3, .22), ((-.22, -.35, .7), .3, .14), ((.24, -.35, .82), .2, .2)): posta.damga(DOOR, 4, at, (0, -1, 0), (0, 0, 1), w_, h_, derin=.07, yuz=.5, guc=.9)
posta.damga(DOOR, 5, (.12, -.35, 1.31), (0, -1, 0), (0, 0, 1), .3, .16, derin=.07, yuz=.5); posta.damga(DOOR, 5, (-.2, -.35, .92), (0, -1, 0), (.4, 0, 1), .22, .22, derin=.07, yuz=.5)
for at, n_, w_, h_ in (((0, .29, 1.2), (0, 1, 0), .7, .34), ((0, .29, .86), (0, 1, 0), .7, .4), ((.4, .03, 1.24), (1, 0, 0), .4, .24), ((-.4, .03, 1.2), (-1, 0, 0), .4, .4), ((.5, .03, 1.38), (1, 0, .5), .3, .2), ((-.5, .03, 1.38), (-1, 0, .5), .3, .2), ((0, .17, 1.76), (0, 1, 0), .34, .2)): posta.damga(ENAMEL, 4, at, n_, (0, 0, 1), w_, h_, derin=.12, yuz=.35, guc=.9)
for at, n_ in (((-.14, .29, 1.34), (0, 1, 0)), ((.42, .03, .8), (1, 0, 0)), ((-.42, .0, .84), (-1, 0, 0)), ((.08, -.1, 1.88), (0, 0, 1)), ((.5, -.05, 1.42), (.5, -.4, 1)), ((-.5, .1, 1.42), (-.5, .4, 1))): posta.damga(ENAMEL, 5, at, n_, (.2, .3, 1) if abs(n_[2]) < .9 else (0, 1, 0), .26, derin=.1, yuz=.35)
P["surgu"] = bind(join([put(lathe([(.032, 0), (.026, .03)], CHROME, 7, 0), (.27, -.335, 1.06), (math.pi / 2, 0, 0)), tube([(V(.27, -.37, 1.2), .012), (V(.27, -.385, 1.12), .021), (V(.27, -.385, .98), .021), (V(.27, -.37, .9), .012)], CHROME, 6), tube([(V(.27, -.34, 1.17), .012), (V(.27, -.38, 1.17), .012)], CHROME, 4)], "surgu"), "surgu")
P["not"] = bind(join([put(plate([(-.075, -.062), (.07, -.066), (.075, .06), (-.07, .064)], .004, NOTE), (.09, -.348, .78), (math.pi / 2 + .05, .1, 0)), put(lathe([(.017, 0), (.012, .012)], WOOL, 6, 0), (.085, -.355, .83), (math.pi / 2, 0, 0))], "not"), "kapi")
posta.damga(NOTE, 2, (.09, -.352, .78), (0, -1, 0), (.1, 0, 1), .13, .11, derin=.03, yuz=.5)
def ribbon(rows, how): # rows: (nokta, yarı en)
    bm = bmesh.new(); r = []
    for p, w in rows: q = V(*p); r.append([bm.verts.new(q + V(-w, 0, 0)), bm.verts.new(q + V(0, -.012, 0)), bm.verts.new(q + V(w, 0, 0)), bm.verts.new(q + V(0, .012, 0))])
    for a, b in zip(r, r[1:]):
        for k in range(4): bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
    bm.faces.new(r[-1]); bm.faces.new(list(reversed(r[0]))); return bind(make(bm, WOOL, .003), how)
ends = chain(["kurdele", "kurdele2"], .1)
P["kurdele"] = join([ribbon([((.27, -.40, 1.0), .025), ((.31, -.42, .88), .05), ((.29, -.42, .74), .058), ((.34, -.43, .6), .062), ((.31, -.42, .5), .05)], ends), ribbon([((.27, -.40, 1.0), .025), ((.21, -.41, .9), .045), ((.23, -.415, .79), .05), ((.19, -.42, .68), .045)], ends)]
    + [bind(tube([(V(.27, -.4, 1.0), .014), (V(.27 + s * .07, -.42, 1.05), .034), (V(.27 + s * .115, -.41, 1.03), .03), (V(.27 + s * .07, -.4, .98), .022), (V(.27, -.4, 1.0), .012)], WOOL, 4), "kurdele") for s in (-1, 1)] + [bind(put(orb(.028, WOOL, 1, 0), (.27, -.41, 1.0)), "kurdele")], "kurdele")
# ---------- Miğfer: buzluk gözü. Ön kapağı ızgaralı; ızgaranın ardı soğuk ışık. Tepesinde tarikatın bacası.
o = [rbox([(.15, .14, .0, 1.565, .06), (.185, .17, .0, 1.6, .07), (.19, .175, .0, 1.78, .08), (.175, .16, .0, 1.86, .09), (.11, .1, .0, 1.905, .07)], ENAMEL, 2, .003), rbox([(.188, .173, 0, 1.6, .07), (.2, .185, 0, 1.607, .075), (.2, .185, 0, 1.632, .075), (.188, .173, 0, 1.64, .07)], IRON, 2, caps=(False, False)),
    tube([(V(0, -.185, 1.8), .012), (V(0, -.13, 1.9), .02), (V(0, 0, 1.93), .024), (V(0, .13, 1.88), .02), (V(0, .18, 1.72), .012)], IRON, 5),
    tube([(V(0, .03, 1.9), .042), (V(0, .035, 2.02), .038)], IRON, 7), put(lathe([(.065, 0), (.05, .018), (.012, .05)], IRON, 7, 0), (0, .035, 2.035))] + [tube([(V(math.cos(a) * .034, .035 + math.sin(a) * .034, 2.015), .006), (V(math.cos(a) * .04, .035 + math.sin(a) * .04, 2.04), .006)], IRON, 3) for a in (.8, 2.9, 5.0)]
o += [put(lathe([(.04, 0), (.05, .012), (.03, .028)], IRON, 7, 0), (s * .192, -.01, 1.73), (0, s * math.pi / 2, 0)) for s in (-1, 1)]
o += [put(lathe([(.016, 0), (.011, -.035), (.002, -l)], ICE, 4, 0), (x, y, 1.612)) for x, y, l in ((-.14, -.17, .09), (-.05, -.185, .06), (.1, -.18, .1), (.17, -.1, .07), (.19, .06, .1), (-.19, .03, .08))] # Buz sarkıtları
P["migfer"] = bind(join(o, "migfer"), "kafa")
bars = [slab_y([(.15, .125, 0, .04), (.158, .133, .012, .045), (.158, .133, .034, .045), (.14, .115, .045, .04)], ENAMEL, (0, -.168, 1.735), 1)]
bars += [put(solid((.25, .02, .02), IRON, 0), (0, -.222, 1.765 - k * .042), (.5, 0, 0)) for k in range(4)] + [put(solid((.022, .03, .2), IRON, 0), (0, -.222, 1.72)), put(solid((.29, .024, .026), CHROME, 0), (0, -.218, 1.822)), put(lathe([(.016, 0), (.012, .03)], CHROME, 6, 0), (.135, -.205, 1.72), (math.pi / 2, 0, 0))]
P["siper"] = bind(join(bars, "siper"), "siper")
L["goz"] = bind(join([quad(.095, .016, (s * .062, -.2165, 1.746), COLD) for s in (-1, 1)] + [quad(.24, .009, (0, -.2155, 1.704), COLD), quad(.2, .007, (0, -.2155, 1.662), COLD)], "goz_i"), "siper")
# ---------- Kollar: zincir zırh, emaye omuzluk, demir eldiven.
def arm(s, n):
    how = chain(["gogus", "kol_" + n, "dirsek_" + n], .07); out = [bind(tube([(V(s * .36, .03, 1.31), .1), (V(s * .46, .03, 1.27), .105), (V(s * .53, .03, 1.13), .088), (V(s * .56, .02, 1.03), .08), (V(s * .58, -.03, .93), .078), (V(s * .59, -.08, .85), .068)], MAIL, 8, .004), how, 8)]
    out += [bind(put(lathe([(.17, -.1), (.2, -.05), (.185, .03), (.12, .1), (.03, .13)], ENAMEL, 10, .003), (s * .47, .03, 1.33), (0, s * .5, 0), (1, 1.1, 1)), "kol_" + n), bind(put(ring(.192, .014, IRON, 10, 3, (1, 1.1, 1)), (s * .45, .03, 1.275), (0, s * .5, 0)), "kol_" + n), bind(put(lathe([(.13, -.03), (.15, .0), (.13, .02)], RUST, 9, 0), (s * .515, .03, 1.215), (0, s * .42, 0)), "kol_" + n)]
    out += [bind(put(orb(.075, IRON, 1, 0, scale=(1, 1, .9)), (s * .575, .04, 1.03)), "dirsek_" + n), bind(put(lathe([(.082, 0), (.095, .02), (.105, .12)], ENAMEL, 8, .002), (s * .59, -.085, .84), (.45, 0, 0)), "dirsek_" + n), bind(put(ring(.1, .012, IRON, 8, 3), (s * .59, -.034, .945), (.45, 0, 0)), "dirsek_" + n)]
    out += [bind(put(block((.115, .13, .12), IRON, .004, 0, .03), (s * .6, -.115, .79), (.3, 0, 0)), "el_" + n), bind(tube([(V(s * .55, -.15, .82), .024), (V(s * .53, -.2, .78), .018)], IRON, 5), "el_" + n)]
    return out
P["kol_sol"] = join(arm(1, "sol"), "kol_sol")
hx, hy, hz = HR
def claw(s): # Maşanın bir kolu: halka sap, mile çapraz gelir, geniş yay çizip içeri kapanır.
    return [tube([(V(hx + s * .02, hy, hz + .15), .015), (V(hx + s * .062, hy, hz + .08), .02), (V(hx + s * .045, hy, hz - .08), .022), (V(hx, hy + s * .012, hz - .3), .032), (V(hx - s * .14, hy, hz - .42), .032), (V(hx - s * .22, hy, hz - .58), .03), (V(hx - s * .18, hy, hz - .75), .025), (V(hx - s * .06, hy, hz - .84), .013), (V(hx - s * .005, hy, hz - .83), .002)], STEEL, 5), put(ring(.045, .012, STEEL, 7, 3), (hx + s * .035, hy, hz + .18), (math.pi / 2, 0, 0))]
P["kol_sag"] = join(arm(-1, "sag") + [bind(x, "masa") for x in claw(1) + [put(lathe([(.034, -.03), (.034, .03)], RUST, 7, 0), (hx, hy, hz - .3), (math.pi / 2, 0, 0))]] + [bind(x, "masa_cene") for x in claw(-1)]
    + [bind(x, "satir") for x in (tube([(V(hx, hy, hz + .17), .026), (V(hx, hy, hz + .05), .021), (V(hx, hy, hz - .12), .023)], WOOD, 6), put(lathe([(.03, 0), (.034, .03)], RUST, 6, 0), (hx, hy, hz - .13)), put(ring(.028, .007, IRON, 6, 3), (hx, hy, hz + .2), (math.pi / 2, 0, 0)),
        put(plate([(-.055, 0), (.075, .0), (.27, -.09), (.285, -.3), (.26, -.52), (.2, -.555), (.075, -.535), (.045, -.5), (-.055, -.5)], .024, STEEL, .008, under=True), (hx, hy + .012, hz - .13), (math.pi / 2, 0, 0)), put(lathe([(.03, 0), (.03, .032)], IRON, 7, 0), (hx, hy + .016, hz - .57), (math.pi / 2, 0, 0)))], "kol_sag")
L["silah"] = join([bind(put(orb(.02, COLD, 1, 0, scale=(1, 1, 1.6)), (hx + s * .012, hy, hz - .84)), "masa" if s < 0 else "masa_cene") for s in (-1, 1)], "silah_i")
# ---------- Bacak: dövme demir, emaye dizlik, küt dolap ayağı. Belde zincir etek, yanlarda emaye kapaklar.
for s, n in ((1, "sol"), (-1, "sag")):
    x = s * .2
    P["bacak_" + n] = join([bind(tube([(V(s * .18, .03, .64), .12), (V(x, .02, .48), .11), (V(x, .0, .35), .09), (V(x, .01, .2), .095), (V(x, .02, .08), .085)], IRON, 8, .004), chain(["bacak_" + n, "diz_" + n], .05), 8), bind(put(orb(.09, ENAMEL, 2, .003, scale=(1, .8, 1.05)), (x, -.045, .345)), "diz_" + n), bind(put(ring(.1, .013, RUST, 8, 3), (x, .015, .14)), "diz_" + n),
        bind(put(rbox([(.115, .17, -.03, 0, .05), (.12, .175, -.03, .03, .05), (.105, .15, -.015, .085, .05), (.08, .09, .01, .13, .04)], IRON, 1, .003), (x, 0, 0)), "diz_" + n), bind(put(solid((.16, .05, .05), RUST, .002, .012), (x, -.18, .045)), "diz_" + n)], "bacak_" + n)
o = [bind(rbox([(.3, .2, .03, .54, .1), (.345, .225, .03, .6, .11)], LEATHER, 2), "kalca")]
o += [bind(put(plate([(-.13, 0), (.13, 0), (.12, -.2), (.06, -.27), (0, -.29), (-.06, -.27), (-.12, -.2)], .02, MAIL, 0, under=True), (0, y, .62), (math.pi / 2 + t, 0, 0)), b) for y, t, b in ((-.2, -.12, "etek_on"), (.29, .12, "etek_ark"))]
for s, n in ((1, "sol"), (-1, "sag")):
    for k, (z, w) in enumerate(((.61, .17), (.52, .15))): o.append(bind(put(plate([(-w, 0), (w, 0), (w * .85, -.13), (w * .3, -.155), (-w * .3, -.155), (-w * .85, -.13)], .024, ENAMEL if k == 0 else RUST, .008, under=True), (s * (.36 if s > 0 else .36) - (0 if s > 0 else 0), .03, z), (math.pi / 2, 0, s * math.pi / 2)), "etek_" + n))
    o.append(bind(rivet((s * .385, .03, .575), (s, 0, 0)), "etek_" + n))
P["bel"] = join(o, "bel")
# ---------- Koli: miğferin arkasında, dolabın üstünde; iki kırmızı kayış gövdeyi dolanır.
cy, cz, w, d, h = .235, 1.655, .4, .24, .25
o = [put(block((w, d, h), PARCEL, .006, 1, .016), (0, cy, cz), (0, 0, .05))] + [tube([(V(x, cy - d * .54, cz - h * .4), .01), (V(x, cy - d * .54, cz + h * .54), .012), (V(x, cy + d * .54, cz + h * .54), .012), (V(x, cy + d * .54, cz - h * .4), .01)], ROPE, 4) for x in (-.03, .04)] + [tube([(V(-w * .53, cy, cz + h * .53), .011), (V(w * .53, cy, cz + h * .53), .011)], ROPE, 4)]
P["koli"] = bind(join(o, "koli_"), "koli")
belt = []
for s in (-1, 1):
    rows = [((s * .15, -.12, 1.535), 0), ((s * .15, .03, 1.565), 0), ((s * .15, cy - d * .5, 1.57), 0), ((s * .15, cy - d * .53, cz + h * .5), 0), ((s * .15, cy + d * .53, cz + h * .53), 0), ((s * .15, cy + d * .56, cz - h * .3), 0), ((s * .17, .315, 1.42), 0), ((s * .2, .305, 1.3), 0)]
    bm = bmesh.new(); r = [[bm.verts.new(V(*p) + V(q, 0, 0)) for q in (-.026, .026)] for p, _ in rows]
    for a, b in zip(r, r[1:]): bm.faces.new((a[0], a[1], b[1], b[0]))
    m = make(bm, WOOL); bpy.context.view_layer.objects.active = m; sm = m.modifiers.new("k", 'SOLIDIFY'); sm.thickness = .014; sm.offset = 0; [x.select_set(x == m) for x in bpy.context.scene.objects]; bpy.ops.object.modifier_apply(modifier="k"); belt.append(m); belt.append(put(ring(.03, .008, CHROME, 6, 3), (s * .185, .322, 1.36), (math.pi / 2, 0, 0)))
P["kayis"] = bind(join(belt, "kayis_"), "gogus")
L["koli"] = bind(join([put(solid((w * .5, .006, .012), SEAM, 0), (-.0, cy + d * .515, cz + .05), (0, 0, .05)), put(solid((w * .62, .012, .006), SEAM, 0), (0, cy + .03, cz + h * .512), (0, 0, .05))], "koli_i"), "koli")
bake(list(P.values()), "sovalye", 512 if FAST else 1024, 6 if FAST else 32)
for n, x in {**P, **L}.items(): print(n, sum(len(p.vertices) - 2 for p in x.data.polygons), end=" ")
body = join(list(P.values()) + list(L.values()), "sovalye")

# ---------- Klipler. Uzuv -x öne kalkar. Kapak -z ile açılır (menteşe sağ elin yanında). Silah kolun devamıdır; masa -x ile yukarı kalkar.
def soft_parts(t, turns, amp, lag=0.0):
    a, b, c = wave(t, turns, -.1), wave(t, turns, -.25), wave(t, turns, -.4)
    return {"etek_on": (lag * .5 + amp * a, 0, 0), "etek_ark": (lag * .3 + amp * b, 0, 0), "etek_sol": (0, -.04 - amp * abs(a), 0), "etek_sag": (0, .04 + amp * abs(b), 0), "kurdele": (lag + amp * 1.5 * b, 0, amp * 2.2 * a), "kurdele2": (lag * .7 + amp * 2 * c, 0, amp * 3 * b), "koli": (.4 * amp * b, .5 * amp * a, 0)}
def aim(parents, frm, to):
    """Üst kemiklerin dönüşünden sonra `frm` yönünü dünyada `to` yönüne çeviren dönüş."""
    m = Matrix.Identity(3)
    for e in parents: m = m @ Euler(e, 'XYZ').to_matrix()
    return tuple((m.inverted() @ V(*frm).rotation_difference(V(*to)).to_matrix()).to_euler('XYZ'))
def hands(upper=-1.3, fore=(-.72, -.62, -.2), blade=(.1, -.22, -1)):
    """İki el kapağın önünde birleşir; silahın ucu yere bakar."""
    out = {}
    for s, n in ((1, "sol"), (-1, "sag")):
        u = (upper, 0, -.12 * s); f = aim([u], (s * .04, -.14, -.24), (fore[0] * s, fore[1], fore[2])); out["kol_" + n] = u; out["dirsek_" + n] = f
        if s < 0: out["masa"] = out["satir"] = aim([u, f], (0, 0, -1), blade)
    return out
def blend(p, q, k):
    for n, e in q.items(): a = p.get(n, (0, 0, 0)); p[n] = tuple(x + (y - x) * k for x, y in zip(a, e))
HOLD, SIT = hands(), hands(-1.25, (-.74, -.6, -.25), (.35, -1, -.42))
def idle(t):
    s = wave(t); hum = wave(t, 24) * key(t, (0, 1), (.7, 1), (.74, 0), (.9, 0), (.94, 1), (1, 1)) # Uğultu: ince titreşim; arada kesilir, dinler.
    look = key(t, (.72, 0), (.8, 1), (.88, 1), (.96, 0)); p = soft_parts(t, 1, .03)
    p.update({"kalca.p": (0, 0, -.005 + .005 * s), "gogus": (.012 * s, .002 * hum, 0), "gogus.p": (.0012 * hum, 0, .004 * s), "kafa": (.02 * s, 0, .3 * look), "kapi": (0, 0, -.02 - .012 * s), "siper": (.03 * max(0, s), 0, 0), "kol_sol": (-.12 - .02 * s, -.1, 0), "dirsek_sol": (-.35, 0, -.25), "kol_sag": (-.15 + .02 * s, .14, 0), "dirsek_sag": (-.45, 0, .1), "masa": (-.55 + .03 * s, 0, 0), "satir": (-.75 + .03 * s, 0, 0), "masa_cene": (0, .05 + .04 * wave(t, 2), 0)})
    return p
def run(t):
    s, b = wave(t), wave(t, 2, -.05); p = soft_parts(t, 2, .09, .2) # Ağır koşu: adım kısa, gövde dimdik, her basışta raflar sallanır.
    for n, q in (("sol", 0), ("sag", .5)): u = t + q; p["bacak_" + n] = (-.62 * wave(u), 0, 0); p["diz_" + n] = (.08 + .8 * max(0, wave(u, 1, .25)), 0, 0)
    p.update({"kalca.p": (.02 * s, 0, .01 + .035 * b), "kalca": (.06, .05 * s, .10 * s), "gogus": (.07 + .02 * b, -.05 * s, -.12 * s), "kafa": (-.08 - .02 * b, .02 * s, .05 * s), "kapi": (0, 0, -.05 - .04 * max(0, b)), "siper": (.06 * max(0, b), 0, 0), "kol_sol": (.5 * s, -.12, 0), "dirsek_sol": (-.7, 0, -.1), "kol_sag": (-.42 * s - .1, .14, 0), "dirsek_sag": (-.7, 0, .1), "masa": (-.35, 0, 0), "satir": (-.5, 0, 0), "masa_cene": (0, .08 + .05 * b, 0), "etek_on": (.2 - .22 * abs(s), 0, 0), "kurdele": (.35 + .1 * b, 0, -.35 + .16 * s), "kurdele2": (.25 + .16 * b, 0, -.25 + .2 * wave(t, 2, .3))})
    return p
def swing(t, p, full=1.0):
    """Sağdan sola ağır biçiş: önce gerilir, %45'te önünden geçer; gövde kütle gibi döner."""
    r_ = key(t, (0, 0), (.24, -1), (.45, .35), (.62, 1), (1, 0)); up = key(t, (0, 0), (.2, 1), (.62, 1), (1, 0)); v = key(t, (0, 0), (.26, -.3), (.45, 1), (.66, .7), (1, 0))
    p.update({"gogus": (.05 * v, 0, .55 * r_ * full), "kalca": (.03 * v, 0, .22 * r_ * full), "kafa": (0, 0, -.5 * r_ * full), "kol_sag": (-1.3 * up, .14 * (1 - up), .75 * r_), "dirsek_sag": (-.45 + .33 * up, 0, .1 + .25 * r_), "masa": (-.55 + .4 * up, 0, 0), "satir": (-.75 + .6 * up, 0, 0), "masa_cene": (0, .05 + .45 * max(0, -r_) - .1 * max(0, v), 0), "kol_sol": (-.12 - .35 * up, -.35 * up - .1, 0), "dirsek_sol": (-.35 - .6 * up, 0, -.25), "kapi": (0, 0, -.02 - .10 * max(0, r_)), "kurdele": (.1 * up, 0, -.7 * r_), "kurdele2": (.1, 0, -.6 * r_)})
    return p, v
def attack(t):
    p, v = swing(t, idle(t)); p.update({"kalca.p": (0, -.05 * v, -.03 * abs(v)), "bacak_sol": (-.32 * v, 0, 0), "diz_sol": (.28 * abs(v), 0, 0), "bacak_sag": (.26 * v, 0, 0), "diz_sag": (.1 * abs(v), 0, 0)})
    return p
def run_attack(t): return swing(t, run(t), .7)[0]
def cast(t):
    """Sol eli sürgüye gider, kapağı bir karış açar: önce ışık, sonra soğuk."""
    v = key(t, (0, 0), (.2, .25), (.42, 1), (.64, 1), (1, 0)); p = idle(t)
    p.update({"kapi": (0, 0, -.02 - .95 * v), "surgu": (0, 0, 0), "kol_sol": (-.9 * v - .1, -.25 * v, .35 * v), "dirsek_sol": (-.35 - .5 * v, 0, -.25 - .3 * v), "gogus": (-.10 * v, 0, .10 * v), "kafa": (.10 * v, 0, -.08 * v), "siper": (.3 * v, 0, 0), "kol_sag": (-.15 + .1 * v, .14 + .4 * v, 0), "kalca.p": (0, .02 * v, -.03 * v), "bacak_sag": (.18 * v, 0, 0), "bacak_sol": (-.16 * v, 0, 0), "kurdele": (-.5 * v, 0, .3 * v), "kurdele2": (-.6 * v, 0, .3 * v)})
    return p
def hit(t):
    v = key(t, (0, .4), (.2, 1), (1, 0)); q = v * wave(t, 6); p = idle(0) # Sarsılmaz; tangırdar.
    p.update({"kalca.p": (0, .035 * v, -.015 * v), "gogus": (-.09 * v, .03 * q, -.08 * v), "kafa": (-.14 * v, .05 * q, .1 * v), "kapi": (0, 0, -.02 - .14 * v), "siper": (.35 * v, 0, 0), "kol_sol": (-.12 - .3 * v, -.1 - .2 * v, 0), "dirsek_sol": (-.35 - .5 * v, 0, -.4 * v), "kol_sag": (-.15 + .15 * v, .14 + .15 * v, 0), "bacak_sag": (.12 * v, 0, 0), "koli": (.05 * q, .05 * q, 0), "kurdele": (-.4 * v, 0, .3 * q), "etek_on": (-.2 * v, 0, 0)})
    return p
def die(t):
    """Diz çöker, iki eliyle kapağı tutar, başını eğer. Kapak açılmaz; ışığı içeride kalır."""
    k = key(t, (.05, 0), (.42, 1)); thud = key(t, (.4, 0), (.46, 1), (.56, 0)); hold = key(t, (.25, 0), (.6, 1)); bow = key(t, (.5, 0), (.95, 1)); p = idle(0)
    p.update({"kalca.p": (0, -.05 * k, -.3 * k - .015 * thud), "kalca": (.06 * k, 0, 0), "bacak_sol": (-1.35 * k, 0, 0), "diz_sol": (1.42 * k, 0, 0), "bacak_sag": (.22 * k, 0, 0), "diz_sag": (1.3 * k, 0, 0), "gogus": (.13 * bow + .04 * thud, 0, 0), "kafa": (.42 * bow, 0, .08 * bow), "siper": (.25 * thud, 0, 0), "kapi": (0, 0, -.02 * (1 - hold)), "etek_on": (-.75 * k, 0, 0), "etek_ark": (.35 * k, 0, 0), "kurdele": (.1 * bow, 0, .12 * wave(t, 3) * (1 - bow)), "koli": (.05 * thud, 0, 0)}); blend(p, HOLD, hold)
    return p
def guard(t):
    """Sıkı Kapalı: kollar içeri, baş omuzların arasına; dolap kapanır, buz tutar. Döner."""
    q, s = wave(t, 8), wave(t); p = soft_parts(t, 1, .015)
    p.update({"kalca.p": (.002 * q, 0, -.12), "kalca": (.03, 0, 0), "bacak_sol": (-.5, 0, .1), "diz_sol": (.85, 0, 0), "bacak_sag": (-.42, 0, -.1), "diz_sag": (.8, 0, 0), "gogus": (.03 + .004 * q, 0, 0), "gogus.s": (1.02 + .006 * s, 1.02 + .006 * s, 1), "kafa.p": (0, 0, -.13), "kafa": (.18, 0, 0), "kapi": (0, 0, 0), "etek_on": (-.35, 0, 0)}); p.update(HOLD)
    return p
def breath(t):
    """Kapıyı Arala: kapak aralık, sol eli kenarında; içeriden kış üfler. Döner."""
    q, s = wave(t, 4), wave(t); p = soft_parts(t, 2, .10)
    p.update({"kalca.p": (0, .03, -.05 + .004 * q), "kalca": (-.05, 0, .05), "bacak_sol": (-.35, 0, 0), "diz_sol": (.3, 0, 0), "bacak_sag": (.34, 0, 0), "diz_sag": (.12, 0, 0), "gogus": (-.04 + .008 * q, 0, .04), "kafa": (.08, 0, 0), "siper": (.45 + .05 * q, 0, 0), "kapi": (0, 0, -.85 - .07 * s - .02 * q), "kol_sol": (-1.05, -.15, .3), "dirsek_sol": (-.6, 0, -.35), "kol_sag": (.05, .5, 0), "dirsek_sag": (-.6, 0, .2), "masa": (-.5, 0, 0), "satir": (-.6, 0, 0), "kurdele": (-1.0 + .12 * q, 0, .3 * s), "kurdele2": (-.6 + .2 * wave(t, 4, -.2), 0, .4 * s), "etek_on": (.18, 0, 0)})
    return p
def shoulder(t):
    """Omuz atılışı ve Kapı Çarpması: bütün kütle sol omzun arkasında, baş eğik."""
    q, s = wave(t, 2), wave(t); p = soft_parts(t, 2, .12, .3)
    for n, k in (("sol", 0), ("sag", .5)): u = t + k; p["bacak_" + n] = (-.75 * wave(u) - .1, 0, 0); p["diz_" + n] = (.35 + .7 * max(0, wave(u, 1, .25)), 0, 0)
    p.update({"kalca.p": (0, -.08, -.08 + .02 * q), "kalca": (.3, 0, -.35), "gogus": (.16, 0, -.35), "kafa": (.1, 0, .6), "kapi": (0, 0, 0), "kol_sol": (-1.0, .1, -.65), "dirsek_sol": (-1.25, 0, -.5), "kol_sag": (.45, .3, 0), "dirsek_sag": (-.75, 0, 0), "masa": (-.2, 0, 0), "satir": (-.3, 0, 0), "kurdele": (.7 + .12 * q, 0, -.6), "kurdele2": (.4 + .2 * q, 0, -.4 + .2 * s)})
    return p
def open_(t):
    """Ardına kadar: sürgü düşer, kapak sonuna savrulur, ışık patlar; sonra ağır ağır kapanır."""
    d = key(t, (0, 0), (.16, 1), (.28, 0)); v = key(t, (.18, 0), (.36, 1), (.7, 1), (.95, 0)); jolt = key(t, (.32, 0), (.38, 1), (.5, 0)) * wave(t, 9); p = idle(0)
    p.update({"kalca.p": (0, .05 * v, -.08 * d - .04 * v), "gogus": (.14 * d - .16 * v, .01 * jolt, .1 * v), "kafa": (.2 * d - .22 * v, 0, 0), "siper": (.7 * v, 0, 0), "kapi": (0, 0, -.02 - 2.15 * v - .1 * jolt), "kol_sol": (-.12 - .7 * d - .55 * v, -.1 - 1.15 * v, -.4 * d), "dirsek_sol": (-.35 - .6 * d, 0, -.6 * d), "kol_sag": (-.15 - .4 * v, .14 + 1.1 * v, 0), "dirsek_sag": (-.45 + .2 * v, 0, .1), "bacak_sol": (-.28 * v, 0, .08 * v), "diz_sol": (.2 * v + .15 * d, 0, 0), "bacak_sag": (.26 * v, 0, -.08 * v), "etek_on": (-.4 * v, 0, 0), "etek_sol": (0, -.3 * v, 0), "etek_sag": (0, .3 * v, 0), "kurdele": (-1.1 * v, 0, .5 * v), "kurdele2": (-.8 * v, 0, .5 * v), "koli": (-.08 * v, 0, 0)})
    return p
def rest(t):
    """Yirmi saniye beklerse: yere oturur, kapağını iki eliyle tutar; bir kez aralar, içine bakar, kapatır."""
    v = key(t, (0, 0), (.13, 1), (.88, 1), (1, 0)); peek = key(t, (.42, 0), (.5, 1), (.62, 1), (.7, 0)); s = wave(t, 4); p = soft_parts(t, 2, .02)
    p.update({"kalca.p": (0, .1 * v, -.42 * v + .004 * s), "kalca": (-.06 * v, 0, 0), "bacak_sol": (-1.38 * v, 0, .22 * v), "diz_sol": (.35 * v, 0, 0), "bacak_sag": (-1.38 * v, 0, -.22 * v), "diz_sag": (.35 * v, 0, 0), "gogus": (.05 * v + .01 * s, 0, 0), "kafa": (.25 * v + .22 * peek, 0, .1 * s * v * (1 - peek)), "siper": (.2 * peek, 0, 0), "kapi": (0, 0, -.02 - .4 * peek), "kol_sol": (-.12, -.1, 0), "dirsek_sol": (-.35, 0, -.25), "kol_sag": (-.15, .14, 0), "dirsek_sag": (-.45, 0, .1), "masa": (-.55, 0, 0), "satir": (-.75, 0, 0), "etek_on": (-1.2 * v, 0, 0), "etek_ark": (-.5 * v, 0, 0), "etek_sol": (0, -.7 * v, 0), "etek_sag": (0, .7 * v, 0), "kurdele": (-.35 * v, 0, .15 * s)}); blend(p, SIT, v)
    return p
for n, sec, f in (("idle", 3.4, idle), ("run", .66, run), ("attack", .5, attack), ("run_attack", .66, run_attack), ("cast", .55, cast), ("hit", .3, hit), ("die", 1.5, die), ("guard", .8, guard), ("breath", .7, breath), ("shoulder", .4, shoulder), ("open", .9, open_), ("rest", 6.5, rest)): clip(arm_, n, sec, f)
export_rig(arm_, body, "assets/models/MDL_111.glb", 6000)
