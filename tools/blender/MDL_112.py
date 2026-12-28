"""MDL_112 Mezarcı Nine (boyanmış, iskeletli). Ön yüz -Y, sağ el -X. Köyde herkesi gömdü; kocası Mezar Bekçisi'ni eve götürmeye çıktı.
Kocasının çamurlu çizmesi, cepleri dolu yün palto (ip, çivi, kâğıtlı şeker, mum), hardal örgü atkı, kırmızı çiçekli yazma, bilekte nazarlık. Sırtında sepet: koli, demlik, topladığı toprak (kemik: toprak; dolulukla büyür).
Küreğin sapında fener asılı. İki silah da modeldedir: kurek (WPN_014) ve mizrak (WPN_015 mezarlık kapısının demiri); ikisi `sap` kemiğinin çocuğu. bardak: çay bardağı, yalnız rest klibinde görünür.
Klipler: idle run attack run_attack cast hit die + dig emerge tunnel scold thrust touch rest."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from koylu import *
from parca import plate, ring, solid

reset(112)
HL, HR = V(.33, -.34, .74), V(-.40, -.34, .86)
SX, SY = HR.x, HR.y # Sapın ekseni
FN = V(SX - .17, SY, 1.36) # Fenerin kancası
C = V(0, -.2, 1.2) # Başın ortası
BONES = {
    "kok": (None, (0, 0, 0)), "kalca": ("kok", (0, .05, .5)), "gogus": ("kalca", (0, .05, .74)), "kafa": ("gogus", (0, -.12, 1.06)), "kapak": ("kafa", (0, -.42, 1.2)), "yazma": ("kafa", (0, .05, 1.12)), "yazma2": ("yazma", (0, .12, .96)), "dugum": ("kafa", (0, -.33, 1.0)),
    "kol_sol": ("gogus", (.2, -.04, .98)), "dirsek_sol": ("kol_sol", (.36, -.12, .77)), "el_sol": ("dirsek_sol", tuple(HL)), "bardak": ("el_sol", tuple(HL + V(-.02, -.07, .0))),
    "kol_sag": ("gogus", (-.2, -.04, .98)), "dirsek_sag": ("kol_sag", (-.37, -.09, .79)), "el_sag": ("dirsek_sag", tuple(HR)),
    "sap": ("el_sag", tuple(HR)), "kurek": ("sap", tuple(HR)), "mizrak": ("sap", tuple(HR)), "fener": ("sap", tuple(FN)),
    "bacak_sol": ("kalca", (.13, .03, .46)), "diz_sol": ("bacak_sol", (.14, .0, .25)), "bacak_sag": ("kalca", (-.13, .03, .46)), "diz_sag": ("bacak_sag", (-.14, .0, .25)),
    "etek_on": ("kalca", (0, -.2, .54)), "etek_ark": ("kalca", (0, .26, .54)), "sepet": ("gogus", (0, .3, .86)), "toprak": ("sepet", (0, .42, .9)), "koli": ("sepet", (.03, .44, .92)),
}
arm = rig(BONES)
COAT = paint("palto", "22261f", "4f5846", "929b7c", scale=1.5, stroke=(2.2, 2.2, .4), bump=.45, edge=.7, stain="4a3420", moss=.0)
DRESS = paint("entari", "241826", "54344c", "94647c", scale=2, stroke=(2, 2, .5), bump=.3, edge=.5)
SCARF = paint("yazma", "6a0f10", "c22a22", "f4603c", scale=1.7, stroke=(2, 2, .6), bump=.3, edge=.6)
KNIT = paint("atki", "6a4712", "c08a30", "f0c870", scale=5, stroke=(1, 1, 2.6), bump=.9, edge=.7)
HAIR = paint("sac", "8a8898", "d2d0d8", "ffffff", scale=3, stroke=(4, 4, .4), bump=.7, edge=.7)
SKIN = paint("ten", "c87c5c", "eaa684", "fccba8", scale=1.6, bump=.1, edge=.1)
HAND = paint("el", "9a5a44", "d49676", "f6c09c", scale=2.8, bump=.3, edge=.4)
BOOT = paint("cizme", "140d0b", "3e2a20", "7c5a42", scale=2.2, bump=.5, edge=.8, stain="6a4a2a", moss=.45, moss_color="6e5030") # Çamur, yosun gibi üstte birikir
WOOD = paint("sap", "2a1810", "76502f", "bc8c58", scale=3, stroke=(3, 3, .3), bump=.6, edge=.8)
STEEL = paint("agiz", "39404e", "9aa6b4", "f6fbff", scale=2.2, stroke=(1, 1, 3), bump=.25, edge=1.0, stain="6a4a2c")
IRON = paint("demir", "0e1018", "333846", "808a9e", scale=3, edge=.95, bump=.5, stain="5a2e1a")
WICKER = paint("hasir", "3a2412", "8c6232", "d2a25c", scale=5, stroke=(1, 1, 4), bump=1.0, edge=.9)
SOIL = paint("toprak", "100b0a", "33241b", "6c5038", scale=5, bump=.9, edge=.6)
PARCEL = paint("koli", "6a4a2a", "b08450", "e0ba80", scale=2.4, stroke=(.6, 3, 3), stain="6a3a20", edge=.7)
ROPE = paint("ip", "4b3a26", "9a8054", "d8c090", scale=7, edge=.6, bump=.6)
COPPER = paint("bakir", "3a1408", "a04c22", "f0a060", scale=3, edge=1.0, bump=.3, stain="1c4a3c")
WAX = paint("mum", "a89058", "eadcae", "fffbe6", scale=4, edge=.6)
CANDY = paint("seker", "8a1a30", "e04a58", "ffd0c8", scale=6, edge=.7)
BLUE = paint("nazar", "0c2a7a", "2a62d0", "9accff", scale=5, edge=.9)
GLASS = paint("bardak", "7a2408", "d0581a", "ffc070", scale=5, edge=1.0)
FIRE, CORE, SEAM = light("alev", "ffb24a"), light("alev_ic", "fff0b0"), light("sizinti", "ffc868")

# ---------- Yüzey resimleri
c = Resim("silindir", (-1.3, 1.3), (.14, 1.08), merkez=(0, .06, 0), r=.34)
for k in range(60): c.oval(R(-1.3, 1.3), R(.14, .3) ** 1.0, R(.015, .05), R(.012, .04), "4a3420", R(.4, .8), .004) # etekte çamur
c.patch(.62, .42, .17, .15, .12, "7a4a3a", check="c09060"); c.patch(-.75, .62, .13, .12, -.2, "3a4a62", check="8a9ab8"); c.patch(-.95, .3, .16, .13, .1, "6a5a32")
for s in (-1, 1): # Cep kapağı ve dikişi
    c.poly([(s * .2, .6), (s * .46, .585), (s * .46, .42), (s * .2, .43)], "394032", .8); c.dash([(s * .2, .6), (s * .46, .585), (s * .46, .42), (s * .2, .43), (s * .2, .6)], .008, "c8c49a", .024)
    c.dash([(s * .09, .22), (s * .075, .7), (s * .05, .95)], .007, "b8b48c", .026)
c.dash([(-1.3, .235), (1.3, .235)], .007, "b8b48c", .03)
isle(COAT, c, .2)
def cicek(c, u, v, r, a=0.0, renk="fff2dc"):
    """Yazmanın el baskısı çiçeği: beş yaprak, sarı göbek, iki yeşil yaprak."""
    for q in (a + .6, a + 3.6): c.oval(u + math.cos(q) * r * 1.35, v + math.sin(q) * r * 1.35, r * .55, r * .22, "2c5a34", 1, 0, q)
    for k in range(5): q = a + math.tau * k / 5; c.oval(u + math.cos(q) * r * .62, v + math.sin(q) * r * .62, r * .46, r * .36, renk, 1, 0, q)
    c.oval(u, v, r * .3, r * .3, "f0b030"); c.oval(u, v, r * .13, r * .13, "8a3010")
c = Resim("silindir", (-.8, .8), (.72, 1.5), merkez=(0, -.12, 0), r=.25, ppm=900)
for k in range(8):
    for j in range(6): cicek(c, -.72 + k * .2 + (.1 if j % 2 else 0), .8 + j * .12, .042 if (k + j) % 3 else .032, k + j * 2, "fff2dc" if (k + j) % 4 else "f6b8a0")
isle(SCARF, c, .2)
c = Resim("ust", (-.3, .3), (-.5, .2), ppm=900)
for x, y, r_, a in ((-.1, -.2, .042, 0), (.09, -.17, .038, 1), (.0, -.05, .042, 2), (-.12, -.0, .034, 3), (.13, -.02, .036, 4), (0, -.31, .034, 5)): cicek(c, x, y, r_, a)
isle(SCARF, c, .2, yon=(0, 0, 1), esik=.75)
soft_, sharp_ = Resim("on", (-.24, .24), (.94, 1.44), ppm=1500), Resim("on", (-.24, .24), (.94, 1.44), ppm=1500)
yuz_ciz((soft_, sharp_), 1.205, goz=.078, iris="5a7a52", yas=1.0, buyuk=.86, yanak="d8604a", gulus=.7, kapak=.34)
for k in range(5): soft_.line([(-.03 + k * .015, 1.045), (-.034 + k * .017, 1.062)], .004, "7a3a28", .6, .001) # dudak üstü ince çizgiler
for q in ((-.14, 1.13), (.155, 1.24), (.13, 1.1), (-.12, 1.28)): soft_.oval(*q, .011, .009, "a8603e", .6, .002)
sharp_.oval(.075, 1.075, .009, .009, "7a3a22") # ben
isle(SKIN, soft_, yon=(0, -1, 0)); isle(SKIN, sharp_, late=True, yon=(0, -1, 0))
c = Resim("silindir", (-.7, .7), (.56, .98), merkez=(0, .42, 0), r=.2) # Hasır örgü: üstten alttan geçen şeritler
for j in range(11):
    for k in range(24): u, v = -.7 + k * .06 + (.03 if j % 2 else 0), .575 + j * .036; c.line([(u - .02, v), (u + .02, v)], .018, "d8aa62", .55); c.line([(u - .022, v - .013), (u + .022, v - .013)], .006, "1c1008", .8)
isle(WICKER, c, .7)

P, L = {}, {}
def grup(n): P[n] = []; return P[n]
# ---------- Gövde: kambur ama dik; paltonun önü hafif açık, altında mor entari.
def lean(z): return (0, key(z, (0, .02), (.45, .05), (.72, .085), (.9, .035), (1.0, -.05), (1.08, -.11)))
g = grup("govde")
coat = kumas([(.40, .2), (.385, .3), (.36, .42), (.335, .55), (.33, .7), (.315, .84), (.25, .97), (.15, 1.05)], COAT, 22, 7, .075, .025, .95, gap=lambda n: .17 * (1 - n) ** .6 if n < .45 else .012, lean=lean)
g.append(yumusat(bind(coat, etek(.54, .2))))
g.append(bind(kumas([(.33, .13), (.33, .26), (.31, .42), (.28, .56)], DRESS, 14, 7, .06, .02, .93, lean=lean), etek(.54, .15)))
for z in (.5, .62, .74): g.append(bind(put(lathe([(.024, 0), (.022, .012), (.01, .016)], COPPER, 7, 0), (.035, lean(z)[1] - .325 * .95 - .008, z), (math.pi / 2, 0, 0)), "kalca" if z < .7 else "gogus"))
g.append(bind(kumas([(.345, .73), (.352, .8), (.33, .9), (.255, .99), (.16, 1.06)], KNIT, 18, 9, .06, .035, .98, lean=lean), "gogus")) # Omuz atkısı
for s, y1 in ((1, .55), (-1, .6)): g.append(bind(boru([(V(s * .1, -.27, .93), .05), (V(s * .04, -.31, .82), .055), (V(-s * .05, -.3, .7), .05), (V(-s * .075, -.31, y1), .03)], KNIT, 6, .5, .004), "gogus")) # Önde çaprazlanan uçlar
for k in range(5): g.append(bind(boru([(V(-.105 + k * .014, -.312, .57), .006), (V(-.11 + k * .017, -.318, .5), .004)], KNIT, 3), "gogus"))
# Cepler: ip kangalı, üç çivi, kâğıtlı iki şeker, mum
for s in (-1, 1): g.append(bind(put(block((.17, .07, .15), COAT, .006, 0, .028), (s * .265, -.235, .50), (0, 0, s * .75)), "kalca"))
g += [bind(put(ring(r_, .013, ROPE, 9, 4), (.275, -.262, .555 + k * .012), (1.2, .1, .7 + .15 * k)), "kalca") for k, r_ in enumerate((.052, .046))] + [bind(boru([(V(.25, -.285, .56), .012), (V(.24, -.3, .47), .011), (V(.255, -.29, .4), .012)], ROPE, 4), "kalca")]
g += [bind(boru([(V(-.23 - k * .022, -.265, .55), .006), (V(-.232 - k * .026, -.275, .625 + .012 * (k % 2)), .006), (V(-.232 - k * .026, -.276, .632 + .012 * (k % 2)), .015)], IRON, 4), "kalca") for k in range(3)]
for x, y, z, a in ((-.305, -.215, .585, .5), (-.33, -.19, .57, -.4)): g += [bind(put(orb(.022, CANDY, 1, 0), (x, y, z)), "kalca")] + [bind(put(lathe([(.004, 0), (.018, .024)], CANDY, 5, 0), (x + d * .018, y, z + .006), (0, d * 1.4 + a, 0)), "kalca") for d in (-1, 1)]
g.append(bind(boru([(V(.33, -.2, .53), .015), (V(.345, -.2, .63), .014)], WAX, 6), "kalca")); g.append(bind(boru([(V(.345, -.2, .63), .003), (V(.35, -.2, .65), .002)], IRON, 3), "kalca"))
# Bacak: kocasının çizmesi, iki numara büyük; bağcığı farklı renk
for s, n in ((1, "sol"), (-1, "sag")):
    x = s * .14; q = grup("bacak_" + n)
    q += [bind(boru([(V(s * .13, .03, .48), .075), (V(x, .01, .34), .07), (V(x, .0, .25), .068), (V(x, .01, .19), .085)], DRESS, 7), chain(["bacak_" + n, "diz_" + n], .05), 7)]
    q += [bind(x_, "diz_" + n) for x_ in (put(lathe([(.082, 0), (.092, .05), (.088, .13), (.104, .15), (.1, .165), (.075, .162)], BOOT, 10, .004), (x, .02, .07)), boru([(V(x, .07, .06), .07), (V(x, -.04, .066), .08), (V(x + s * .008, -.15, .058), .083), (V(x + s * .01, -.225, .045), .055), (V(x + s * .01, -.245, .04), .02)], BOOT, 8, .8, .004), put(plate([(-.07, -.24), (-.045, -.262), (.045, -.262), (.07, -.24), (.085, -.12), (.07, .02), (.075, .12), (-.075, .12), (-.07, .02), (-.085, -.12)], .03, IRON, .006), (x + s * .008, 0, 0)))]
    q += [bind(boru([(V(x - .035, -.075 - k * .032, .142 - k * .014), .007), (V(x + .035, -.082 - k * .032, .144 - k * .014), .007)], ROPE if s > 0 else CANDY, 3), "diz_" + n) for k in range(3)]
# ---------- Kollar
for s, n in ((1, "sol"), (-1, "sag")):
    q = grup("kol_" + n); E_, H = iskelet._heads["dirsek_" + n], iskelet._heads["el_" + n]; w = (H - E_).normalized()
    q.append(bind(boru([(V(s * .12, -.03, 1.0), .075), (V(s * .23, -.05, .95), .092), (V(s * .31, -.08, .86), .094), (E_, .09), (E_ + w * .1, .088), (E_ + w * .17, .098), (E_ + w * .2, .1), (E_ + w * .205, .07)], COAT, 8, rough=.004), chain(["gogus", "kol_" + n, "dirsek_" + n], .07), 8))
    q.append(bind(boru([(E_ + w * .165, .104), (E_ + w * .205, .107)], KNIT, 9), "dirsek_" + n)); q.append(bind(boru([(E_ + w * .15, .04), (H - w * .02, .034)], HAND, 6), "dirsek_" + n))
    for x_ in el(H, HAND, s, (0, -1, 0) if s < 0 else (-.25, -1, .1), kavra=True, buyuk=1.02): q.append(bind(x_, "el_" + n))
    if s > 0: # Nazarlık: kızının taktığı
        W = H - w * .055; r_ = put(ring(.042, .007, CANDY, 9, 3), (0, 0, 0)); r_.data.transform(w.to_track_quat('Z', 'Y').to_matrix().to_4x4()); q.append(bind(put(r_, W), "dirsek_sol")); q.append(bind(put(orb(.022, BLUE, 2, 0, scale=(1, .5, 1)), W + V(.015, -.048, -.008)), "dirsek_sol")); q.append(bind(put(orb(.011, WAX, 1, 0, scale=(1, .5, 1)), W + V(.015, -.057, -.008)), "dirsek_sol"))
P["kol_sol"].append(bind(put(lathe([(.02, 0), (.028, .012), (.021, .04), (.027, .072), (.024, .072), (.004, .066)], GLASS, 8, 0), HL + V(-.02, -.07, -.03)), "bardak")); P["kol_sol"].append(bind(put(lathe([(.045, 0), (.05, .007)], BLUE, 9, 0), HL + V(-.02, -.07, -.038)), "bardak"))
# ---------- Sap, kürek, kapı demiri, fener
def A(x, z, y=0.0): return V(SX + x, SY + y, z)
g = grup("silah"); k_ = lambda o: g.append(bind(o, "kurek")); m_ = lambda o: g.append(bind(o, "mizrak"))
k_(boru([(A(0, .05), .021), (A(.006, .5), .024), (A(-.005, .95), .022), (A(0, 1.45), .025)], WOOD, 6, rough=.002))
k_(boru([(A(-.075, .03), .017), (A(0, .022), .02), (A(.075, .03), .017)], WOOD, 5)); [k_(boru([(A(s * .07, .03), .014), (A(s * .05, .09), .014), (A(0, .15), .02)], IRON, 4)) for s in (-1, 1)]
k_(put(lathe([(.034, 0), (.036, .02), (.032, .03), (.032, .17), (.02, .2)], IRON, 7, .001), A(0, 1.33)))
bm = bmesh.new(); pts = [(-.125, 1.47), (.125, 1.47), (.132, 1.62), (.115, 1.75), (.05, 1.845), (0, 1.865), (-.05, 1.845), (-.115, 1.75), (-.132, 1.62)] # Ağız: her akşam taşa çekilir, ay gibi parlar
for y0 in (0, 1): globals()["f%d" % y0] = [bm.verts.new((SX + x, SY - .012 + y0 * .022 - .05 * (abs(x) / .13) ** 2, z)) for x, z in pts]
mid = [bm.verts.new((SX, SY - .004 + d, 1.6)) for d in (0, .03)]; n_ = len(pts)
for k in range(n_): bm.faces.new((f0[k], f0[(k + 1) % n_], mid[0])); bm.faces.new((f1[(k + 1) % n_], f1[k], mid[1])); bm.faces.new((f0[k], f1[k], f1[(k + 1) % n_], f0[(k + 1) % n_]))
k_(make(bm, STEEL, 0, sharp=30)); k_(boru([(A(-.128, 1.475, -.03), .012), (A(0, 1.478, .01), .013), (A(.128, 1.475, -.03), .012)], IRON, 4)); k_(boru([(A(0, 1.48, .018), .024), (A(0, 1.62, .016), .012), (A(0, 1.72, .008), .003)], IRON, 5))
# Kapı demiri: burma çubuk, bilezik, iki kıvrım, zambak uç; altında kırık kaynak
bar = lathe([(.022, 0)] + [(.022, .1 * j) for j in range(1, 16)], IRON, 4, 0); [setattr(v, "co", Matrix.Rotation(v.co.z * 7, 3, 'Z') @ v.co) for v in bar.data.vertices]; m_(put(bar, A(0, .02)))
m_(put(solid((.13, .03, .04), IRON, .004), A(.03, .3), (0, .2, 0))); m_(put(lathe([(.03, 0), (.04, .02), (.03, .05), (.036, .07), (.02, .09)], COPPER, 7, 0), A(0, 1.46)))
for s in (-1, 1): m_(boru([(A(s * .015, 1.5), .014), (A(s * .09, 1.56), .015), (A(s * .13, 1.65), .013), (A(s * .1, 1.72), .01), (A(s * .06, 1.69), .008)], IRON, 5)); m_(boru([(A(s * .015, 1.43), .01), (A(s * .06, 1.4), .011), (A(s * .06, 1.34), .009), (A(s * .025, 1.35), .007)], IRON, 4))
m_(put(plate([(0, -.02), (.04, .06), (.052, .16), (.03, .28), (0, .42), (-.03, .28), (-.052, .16), (-.04, .06)], .03, STEEL, .011, under=True), A(0, 1.54, .015), (math.pi / 2, 0, 0)))
f = lambda o: g.append(bind(o, "sap")); f(boru([(A(0, 1.3), .012), (A(-.09, 1.4), .011), (FN + V(0, 0, .015), .01), (FN + V(-.025, 0, -.01), .008)], IRON, 4)); f(boru([(A(0, 1.24), .03), (A(0, 1.29), .031)], ROPE, 6))
F_ = FN + V(-.01, 0, -.27); q = lambda o: g.append(bind(o, "fener"))
q(put(ring(.028, .006, IRON, 7, 3), FN + V(-.01, 0, -.02), (math.pi / 2, 0, 0))); q(put(lathe([(.085, 0), (.088, .02), (.06, .03)], COPPER, 8, 0), F_)); q(put(lathe([(.088, 0), (.08, .018), (.045, .055), (.018, .07), (.016, .085)], COPPER, 8, 0), F_ + V(0, 0, .145)))
for k in range(4): a = math.pi / 4 + k * math.pi / 2; q(boru([(F_ + V(math.cos(a) * .07, math.sin(a) * .07, .02), .007), (F_ + V(math.cos(a) * .07, math.sin(a) * .07, .15), .007)], IRON, 4))
L["fener"] = [bind(put(lathe([(.02, 0), (.052, .035), (.045, .075), (.012, .115)], FIRE, 7, 0), F_ + V(0, 0, .025)), "fener"), bind(put(lathe([(.012, 0), (.03, .02), (.02, .05), (.004, .08)], CORE, 6, 0), F_ + V(0, -.03, .04)), "fener")]
# ---------- Sepet: koli, demlik, toprak, yedek mumlar; iki kayış
g = grup("sepet"); B = V(0, .42, .56); q = lambda o, b="sepet": g.append(bind(o, b))
q(put(lathe([(.13, 0), (.165, .08), (.185, .2), (.2, .33), (.212, .38), (.2, .4), (.175, .36), (.165, .3)], WICKER, 12, .003), B, scale=(1, .86, 1))); q(put(ring(.206, .017, WICKER, 12, 4, (1, .86, 1)), B + V(0, 0, .39)))
q(put(lathe([(.165, 0), (.15, .035), (.09, .075), (.02, .09)], SOIL, 10, .012), (0, .42, .9), scale=(1, .84, 1)), "toprak"); [q(put(orb(R(.018, .03), SOIL, 1, .006), (math.cos(a) * .1, .42 + math.sin(a) * .08, .95)), "toprak") for a in (.4, 2.2, 4.2)]
q(put(solid((.23, .17, .2), PARCEL, .004, .014), (.045, .45, 1.0), (.12, .2, .25)), "koli"); q(put(ring(.5, .011, ROPE, 4, 4), (0, 0, 0), (0, 0, math.pi / 4), (.345, .26, 1)), "koli"); g[-1].data.transform(Matrix.LocRotScale(V(.045, .45, 1.0), Euler((.12, .2, .25)), None))
o = put(ring(.5, .011, ROPE, 4, 4), (0, 0, 0), (0, 0, math.pi / 4), (.3, .26, 1)); o.data.transform(Matrix.LocRotScale(V(.045, .45, 1.0), Euler((.12, .2, .25)) .to_matrix().to_4x4().to_euler(), None) @ Matrix.Rotation(math.pi / 2, 4, 'Y')); q(o, "koli")
D = V(-.235, .43, .70) # Demlik: isli bakır, kapağı ipli
q(put(lathe([(.045, 0), (.07, .03), (.072, .07), (.045, .11), (.048, .12), (.02, .135), (.012, .155)], COPPER, 9, .002), D)); q(boru([(D + V(-.06, -.02, .05), .014), (D + V(-.105, -.035, .08), .01), (D + V(-.125, -.04, .115), .008)], COPPER, 5)); q(boru([(D + V(0, 0, .13), .006), (D + V(.02, 0, .2), .006), (D + V(.05, 0, .24), .006)], ROPE, 3)); q(boru([(D + V(.0, .06, .1), .008), (D + V(.0, .105, .08), .009), (D + V(.0, .068, .03), .008)], IRON, 4))
for k in range(3): q(boru([(V(.235, .4 + k * .032, .72), .014), (V(.238, .4 + k * .032, .84 + .015 * (k % 2)), .013)], WAX, 5))
q(boru([(V(.2, .38, .78), .008), (V(.258, .42, .78), .009), (V(.215, .5, .78), .008)], CANDY, 4))
for s in (-1, 1): # Kayışlar omuzdan öne iner
    for x_, how in ((boru([(V(s * .13, .3, .92), .022), (V(s * .15, .14, 1.04), .022), (V(s * .155, -.06, 1.04), .022), (V(s * .17, -.24, .93), .022), (V(s * .2, -.3, .78), .021), (V(s * .27, -.2, .66), .02), (V(s * .31, .06, .63), .02), (V(s * .17, .31, .64), .02)], BOOT, 5, .45), "gogus"),): g.append(bind(x_, how))
L["koli"] = [bind(put(solid((.12, .008, .012), SEAM, 0), (.055, .355, 1.03), (.12, .2, .25)), "koli"), bind(put(solid((.02, .1, .008), SEAM, 0), (.06, .45, 1.104), (.12, .2, .25)), "koli")]
# ---------- Kafa ve yazma
face = join([bind(put(orb(.205, SKIN, 3, 0, scale=(1, .97, 1.04)), C), "kafa"), bind(boru([(C + V(0, -.185, .03), .02), (C + V(0, -.235, -.015), .034), (C + V(0, -.252, -.05), .037), (C + V(0, -.2, -.072), .012)], SKIN, 6), "kafa"), bind(put(orb(.055, SKIN, 1, 0, scale=(1.1, .8, .8)), C + V(0, -.165, -.165)), "kafa")], "yuz")
kapak = kapaklar(1.205, .078, ("c87c5c", "eaa684", "fccba8"), .86, -.352)
g = grup("kafa"); q = lambda o, b="kafa": g.append(bind(o, b))
for s in (-1, 1):
    q(boru([(C + V(s * .03, -.2, .115), .009), (C + V(s * .08, -.2, .122), .017), (C + V(s * .135, -.165, .095), .008)], HAIR, 5)) # kaş
    q(boru([(C + V(0, -.17, .175), .03), (C + V(s * .07, -.185, .165), .036), (C + V(s * .14, -.155, .115), .03), (C + V(s * .172, -.125, .03), .016), (C + V(s * .165, -.13, -.03), .004)], HAIR, 6)) # ortadan ayrılmış ak saç
o = orb(.248, SCARF, 3, .004, scale=(1, 1.0, 1.02)); bm = bmesh.new(); bm.from_mesh(o.data)
bmesh.ops.delete(bm, geom=[f_ for f_ in bm.faces if f_.calc_center_median().y < -.13 and (f_.calc_center_median().x / .19) ** 2 + ((f_.calc_center_median().z + .02) / .205) ** 2 < 1.0], context='FACES'); bm.to_mesh(o.data); bm.free(); q(put(o, C + V(0, .02, .012)))
q(boru([(C + V(math.sin(a) * .19, -.14 - .02 * math.cos(a), -.012 + math.cos(a) * .213), .024) for a in [math.tau * k / 18 for k in range(19)]], SCARF, 4, 1.0, .003))
q(put(orb(.04, SCARF, 1, .003, scale=(1.1, .8, .9)), (0, -.355, 1.0)), "dugum"); 
def bez(rows, mat, how):
    """Sarkan bez: rows (nokta, yarı en)."""
    bm = bmesh.new(); r = []
    for p_, w in rows: p_ = V(*p_); r.append([bm.verts.new(p_ + V(-w, 0, 0)), bm.verts.new(p_ + V(0, -.014, .004)), bm.verts.new(p_ + V(w, 0, 0)), bm.verts.new(p_ + V(0, .014, 0))])
    for a, b in zip(r, r[1:]):
        for k in range(4): bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
    bm.faces.new(r[-1]); bm.faces.new(list(reversed(r[0]))); return bind(make(bm, mat, .004, sharp=70), how)
g.append(bez([((-.01, -.36, 1.0), .02), ((-.05, -.385, .93), .045), ((-.075, -.39, .85), .05), ((-.09, -.385, .78), .008)], SCARF, "dugum")); g.append(bez([((.01, -.36, 1.0), .02), ((.05, -.385, .95), .04), ((.085, -.385, .88), .046), ((.11, -.38, .83), .006)], SCARF, "dugum"))
g.append(bez([((0, .02, 1.34), .16), ((0, .07, 1.22), .2), ((0, .1, 1.1), .19), ((0, .14, 1.0), .14), ((0, .17, .9), .07), ((0, .185, .82), .008)], SCARF, chain(["kafa", "yazma", "yazma2"], .06)))
P = {n: join(v, n) for n, v in P.items()}; P["yuz"] = face; P["kapaklar"] = kapak; L = {n: join(v, n + "_i") for n, v in L.items()}
pisir(list(P.values()), "nine", (face,), 1.7)
for n, x in {**P, **L}.items(): print(n, sum(len(p.vertices) - 2 for p in x.data.polygons), end=" ")
body = join(list(P.values()) + list(L.values()), "nine")

# ---------- Klipler. uzan(): el hedefe gider; `sap` elin dünyadaki yönünü alır, sap.p ile avuçta kayar.
def tut(p, at, rot=(0, 0, 0), kay=0.0, sol=None):
    """Sağ el `at`te, sap `rot` yönünde; `sol`: öbür elin sap boyunca yeri (m)."""
    uzan(p, "sag", at, rot, (-1, .3, -.4)); p["sap.p"] = (0, 0, kay)
    if sol is not None: uzan(p, "sol", V(*at) + Euler(rot, 'XYZ').to_matrix() @ V(0, 0, sol), rot, (1, .3, -.4))
    return p
def yumusak(t, turns, amp, lag=0.0):
    a, b, c_ = wave(t, turns, -.1), wave(t, turns, -.25), wave(t, turns, -.4)
    return {"etek_on": (lag * .4 + amp * a, 0, 0), "etek_ark": (lag * .5 + amp * b, 0, 0), "yazma": (lag * .5 + amp * b, 0, amp * a), "yazma2": (lag + amp * 1.6 * c_, 0, amp * 1.5 * b), "dugum": (lag * .3 + amp * a, 0, amp * b), "fener": (amp * 2.0 * b + lag * .3, amp * 2.2 * c_, 0), "sepet": (amp * .4 * b, 0, 0), "koli": (0, amp * .5 * a, 0), "bardak.s": .001}
def idle(t):
    s = wave(t); look = key(t, (.55, 0), (.64, 1), (.8, 1), (.9, 0)); fix = key(t, (.12, 0), (.2, 1), (.36, 1), (.46, 0)); p = yumusak(t, 1, .035) # Yazmasını düzeltir, sonra omzunun üstünden bakar.
    p.update({"kalca.p": (0, 0, -.004 + .004 * s), "gogus": (.012 * s, 0, .02 * look), "gogus.p": (0, 0, .005 * s), "kafa": (-.14 + .02 * s + .05 * fix, 0, .42 * look - .08 * fix), "kapak.p": kirp(t, .1, .52, .93)})
    tut(p, HR + V(0, 0, .004 * s)); uzan(p, "sol", yol(t, (.1, tuple(HL)), (.2, (.24, -.36, 1.1)), (.36, (.2, -.38, 1.13 + .02)), (.48, tuple(HL))), (-.9 * fix, 0, .4 * fix), (1, .2, -.2)); return p
def run(t):
    s, b = wave(t), wave(t, 2, -.05); p = yumusak(t, 2, .09, .3) # Kürek omuzda; yaşına göre fazla hızlı.
    for n, q in (("sol", 0), ("sag", .5)): u = t + q; p["bacak_" + n] = (-.72 * wave(u), 0, 0); p["diz_" + n] = (.1 + .95 * max(0, wave(u, 1, .25)), 0, 0)
    p.update({"kalca.p": (0, 0, .02 + .035 * b), "kalca": (.12, .04 * s, .1 * s), "gogus": (.1 + .02 * b, -.03 * s, -.14 * s), "kafa": (-.38 - .03 * b, 0, .06 * s), "kapak.p": kirp(t, .5, sure=.08), "etek_on": (.05 - .3 * abs(s), 0, 0), "etek_ark": (.28 + .08 * b, 0, 0), "sepet": (-.05 * b, .05 * s, 0), "fener": (.95 + .25 * b, .2 * s, 0)})
    tut(p, (-.27, -.3, .9 + .015 * b), (-.98 + .04 * b, .16, 0), -.12); uzan(p, "sol", (.33, -.2 - .2 * s, .74 + .06 * abs(s)), (-.3, 0, 0)); return p
def bic(t, p, full=1.0):
    """Küreğin düzü: sağdan geriye gerilir, %45'te önünden geçer, solda durur."""
    r_ = key(t, (0, 0), (.24, -1), (.45, .3), (.62, 1), (1, 0)); up = key(t, (0, 0), (.18, 1), (.66, 1), (1, 0)); v = key(t, (0, 0), (.26, -.3), (.45, 1), (.66, .7), (1, 0))
    a = tuple(HR); at = tuple(x + (y - x) * up for x, y in zip(a, (-.16 + .1 * r_, -.42, .88 + .08 * max(0, -r_))))
    p.update({"gogus": (.06 * v, 0, .5 * r_ * full), "kalca": (.04 * v, 0, .22 * r_ * full), "kafa": (-.16, 0, -.5 * r_ * full), "kapak.p": (0, 0, 0), "fener": (.4 * up - .9 * up, .9 * r_, 0), "yazma2": (.2 * up, 0, -.6 * r_), "yazma": (.1 * up, 0, -.35 * r_), "dugum": (0, 0, -.5 * r_)})
    return tut(p, at, (1.42 * up, .25 * up * max(0, -r_), .85 * r_), .45 * up, .32 * up if up > .5 else None), v
def attack(t):
    p, v = bic(t, idle(0)); p.update({"kalca.p": (0, -.07 * v, -.03 * abs(v)), "bacak_sol": (-.4 * v, 0, 0), "diz_sol": (.3 * abs(v), 0, 0), "bacak_sag": (.32 * v, 0, 0), "diz_sag": (.12 * abs(v), 0, 0)})
    if key(t, (0, 0), (.18, 1), (.66, 1), (1, 0)) <= .5: uzan(p, "sol", HL)
    return p
def run_attack(t):
    p = bic(t, run(t), .7)[0]
    if key(t, (0, 0), (.18, 1), (.66, 1), (1, 0)) <= .5: uzan(p, "sol", HL)
    return p
def thrust(t):
    """Kapı demiriyle saplama: geri çekilir, tek adımda bütün ağırlığıyla iter."""
    v = key(t, (0, 0), (.28, -.6), (.45, 1), (.6, .85), (1, 0)); up = key(t, (0, 0), (.16, 1), (.72, 1), (1, 0)); p = idle(0)
    p.update({"kalca.p": (0, -.13 * v, -.05 * abs(v)), "gogus": (.12 * v, 0, -.35 * v), "kalca": (.05 * v, 0, -.15 * v), "kafa": (-.2, 0, .45 * v), "bacak_sol": (-.6 * v, 0, 0), "diz_sol": (.4 * abs(v), 0, 0), "bacak_sag": (.45 * v, 0, 0), "fener": (-1.4 * up, 0, 0), "yazma2": (.5 * v, 0, 0), "etek_ark": (.3 * v, 0, 0)})
    at = tuple(x + (y - x) * up for x, y in zip(tuple(HR), (-.2, -.3 - .18 * v, .82))); tut(p, at, (1.5 * up, 0, .3 * v), .42 * up, .3 if up > .5 else None)
    return p
def cast(t):
    """Küreği kaldırır, dibini yere vurur: aşağıdakiler duyar."""
    u = key(t, (0, 0), (.26, 1), (.42, -.12), (.5, 0), (1, 0)); v = key(t, (.3, 0), (.44, 1), (.7, 1), (1, 0)); p = idle(0)
    p.update({"kalca.p": (0, 0, .02 * u - .04 * v), "gogus": (-.12 * u + .1 * v, 0, .1 * v), "kafa": (-.2 - .2 * u, 0, 0), "bacak_sol": (-.2 * v, 0, 0), "diz_sol": (.3 * v, 0, 0), "diz_sag": (.2 * v, 0, 0), "fener": (.4 * u - .3 * wave(t, 3) * v, .3 * wave(t, 4) * v, 0), "yazma": (-.3 * u, 0, 0), "yazma2": (-.6 * u + .2 * v, 0, 0), "etek_on": (-.15 * v, 0, 0)})
    tut(p, tuple(HR + V(.1, 0, .26 * u)), (.08 * v, -.12 * u, 0)); uzan(p, "sol", tuple(HL + V(.05 * v, -.12 * v, .22 * v)), (-1.2 * v, 0, .5 * v)); return p
def hit(t):
    v = key(t, (0, .4), (.2, 1), (1, 0)); q = v * wave(t, 5); p = idle(0)
    p.update({"kalca.p": (0, .05 * v, -.02 * v), "gogus": (-.16 * v, 0, -.14 * v), "kafa": (-.24 * v - .1, .04 * q, .2 * v), "kapak.p": (0, -.05 * min(1, v * 1.5), 0), "bacak_sag": (.2 * v, 0, 0), "yazma": (.5 * v, 0, .2 * q), "yazma2": (.6 * v, 0, .3 * q), "fener": (.5 * v, .4 * q, 0), "koli": (.1 * q, .1 * q, 0), "etek_on": (-.25 * v, 0, 0)})
    tut(p, HR, (.12 * v, .1 * q, 0)); uzan(p, "sol", tuple(HL + V(-.08 * v, -.04 * v, .2 * v)), (-.6 * v, 0, 0)); return p
def otur(p, k):
    p.update({"kalca.p": (0, .06 * k, -.34 * k), "bacak_sol": (-1.4 * k, 0, .16 * k), "diz_sol": (.3 * k, 0, 0), "bacak_sag": (-1.3 * k, 0, -.14 * k), "diz_sag": (.22 * k, 0, 0), "etek_on": (-1.15 * k, 0, 0), "etek_ark": (-.3 * k, 0, 0)}); return p
def die(t):
    """Oturur: ağır ağır, küreğe tutunarak. Kürek dik kalır; "Not yet" der gibi başını sallar, sonra eğer."""
    k = key(t, (.05, 0), (.5, 1)); no = key(t, (.5, 0), (.58, 1), (.78, 1), (.86, 0)) * wave((t - .5) / .28, 1.5); bow = key(t, (.8, 0), (1, 1)); thud = key(t, (.44, 0), (.52, 1), (.64, 0)); p = otur(idle(0), k)
    p.update({"gogus": (.03 * thud, 0, 0), "kafa": (-.14 + .42 * bow + .08 * thud, 0, .3 * no), "kapak.p": (0, -.05 * key(t, (.84, 0), (.94, 1)), 0), "yazma2": (-.2 * thud, 0, .2 * no), "koli": (.08 * thud, 0, 0), "sepet.p": (0, 0, .04 * k)})
    tut(p, tuple(HR + V(.05 * k, 0, .24 * k)), (0, 0, 0), .10 * k); uzan(p, "sol", tuple(HL + V(-.02 * k, -.1 * k, -.02 * k))); return p
def dig(t):
    """Tek hamle: küreği çevirir, saplar (%45), kanırtır, toprağı savurur."""
    up = key(t, (0, 0), (.2, 1), (.78, 1), (1, 0)); st = key(t, (.22, 0), (.45, 1), (.55, 1), (.66, 0)); lift = key(t, (.54, 0), (.72, 1), (.86, .3), (1, 0)); p = idle(0)
    p.update({"kalca.p": (0, -.04 * st, -.1 * st), "gogus": (.28 * st - .12 * lift - .08 * up, 0, .35 * lift), "kafa": (-.16 - .1 * st, 0, -.3 * lift), "bacak_sol": (-.35 * st, 0, 0), "diz_sol": (.6 * st, 0, 0), "bacak_sag": (.2 * st, 0, 0), "diz_sag": (.35 * st, 0, 0), "etek_on": (-.3 * st, 0, 0), "fener": (-2.2 * up + .3 * lift, 0, 0), "yazma2": (.4 * st - .4 * lift, 0, -.4 * lift), "sepet": (-.1 * st, 0, 0)})
    at = tuple(x + (y - x) * up for x, y in zip(tuple(HR), (-.1, -.34 - .06 * st, .98 - .18 * st + .1 * lift))); tut(p, at, (2.55 * up - .95 * lift, 0, .5 * lift), .1 * up + .1 * lift, .34 if up > .5 else None)
    return p
def tunnel(t): # Yerin altında: atılırken döner. Gövde görünmez, kürek önde kazar.
    p = idle(0); p.update(yumusak(t, 2, .1, .3)); p["kok.p"] = (0, 0, -2.3); tut(p, (-.1, -.4, .9), (.5, 0, 0), 0, -.3); return p
def emerge(t):
    """Önce kürek çıkar, sonra yazma, sonra kendisi; üstünü silkeler."""
    k = key(t, (0, 1), (.42, 0)); v = key(t, (.0, 1), (.4, 1), (.62, 0)); land = key(t, (.36, 0), (.5, 1), (.7, 0)); sh = key(t, (.6, 0), (.7, 1), (.86, 1), (1, 0)) * wave(t, 9); p = idle(0)
    p.update({"kok.p": (0, 0, -1.75 * k + .1 * key(t, (.25, 0), (.4, 1), (.52, 0))), "kalca.p": (0, 0, -.1 * land), "gogus": (-.15 * v + .2 * land, .05 * sh, .06 * sh), "kafa": (-.3 * v - .1, 0, .12 * sh), "bacak_sol": (-.3 * land, 0, 0), "diz_sol": (.6 * land, 0, 0), "diz_sag": (.5 * land, 0, 0), "yazma": (-.5 * v, 0, .2 * sh), "yazma2": (-.8 * v, 0, .3 * sh), "etek_on": (.3 * v - .3 * land, 0, 0), "etek_ark": (.3 * v, 0, 0), "fener": (.5 * land, .3 * sh, 0), "kapak.p": (0, -.05 * v, 0)})
    tut(p, tuple(HR + V(.14 * v, .0, .42 * v)), (0, 0, 0), .0, -.32 if v > .5 else None)
    if v <= .5: uzan(p, "sol", HL)
    return p
def scold(t):
    """Azar: belden eğilir, parmağını sallar; kürek öbür elde bekler."""
    v = key(t, (0, 0), (.22, 1), (.84, 1), (1, 0)); w_ = v * wave(t, 4); p = idle(0)
    p.update({"kalca.p": (0, -.04 * v, -.02 * v), "gogus": (.2 * v + .02 * w_, 0, -.12 * v), "kafa": (-.3 * v - .1 + .05 * w_, 0, .1 * v), "bacak_sol": (-.25 * v, 0, 0), "yazma2": (0, 0, .2 * w_), "dugum": (.1 * w_, 0, 0), "fener": (.12 * w_, 0, 0), "kapak.p": (0, -.018 * v, 0)})
    tut(p, tuple(HR + V(-.03 * v, .06 * v, 0)), (-.2 * v, 0, 0)); uzan(p, "sol", tuple(x + (y - x) * v for x, y in zip(tuple(HL), (.2 + .05 * w_, -.52, 1.1 + .05 * w_))), (-1.5 * v + .3 * w_, 0, .25 * w_), (1, .2, -.3)); return p
def touch(t):
    """Mezar taşının yanından geçerken: elini taşa koyar, adını söyler."""
    v = key(t, (0, 0), (.3, 1), (.72, 1), (1, 0)); p = idle(0)
    p.update({"gogus": (.12 * v, 0, .3 * v), "kafa": (.08 * v - .14, 0, .25 * v), "kapak.p": (0, -.05 * key(t, (.35, 0), (.45, 1), (.65, 1), (.72, 0)), 0)}); tut(p, HR); uzan(p, "sol", tuple(x + (y - x) * v for x, y in zip(tuple(HL), (.42, -.5, .68))), (0, 0, .3 * v)); return p
def rest(t):
    """Yirmi saniye beklerse: küreğe yaslanır, paltosundan çay bardağını çıkarır, üfler, iki yudum içer."""
    v = key(t, (0, 0), (.1, 1), (.92, 1), (1, 0)); c_ = key(t, (.12, 0), (.18, 1), (.86, 1), (.9, .001)); sip = max(key(t, (.36, 0), (.42, 1), (.5, 1), (.56, 0)), key(t, (.68, 0), (.73, 1), (.79, 1), (.84, 0))); blow = key(t, (.24, 0), (.28, 1), (.33, 1), (.36, 0)); s = wave(t, 4); p = yumusak(t, 3, .03)
    p.update({"kalca.p": (-.05 * v, 0, -.015 * v), "kalca": (0, -.06 * v, 0), "gogus": (.02 * s * v, -.08 * v, -.1 * v), "kafa": (-.12 - .26 * sip + .1 * blow, -.05 * v, .06 * v), "bacak_sag": (-.18 * v, 0, .1 * v), "kapak.p": (0, -.05 * max(sip, 0), 0), "bardak.s": max(.001, c_)})
    tut(p, tuple(HR + V(.02 * v, .0, .16 * v)), (0, .1 * v, 0)); q = yol(t, (0, tuple(HL)), (.12, (.16, -.33, .7)), (.2, (.2, -.44, .92)), (.35, (.14, -.46, .98)), (.42, (.05, -.5, 1.09)), (.5, (.05, -.5, 1.1)), (.58, (.2, -.44, .92)), (.68, (.2, -.44, .92)), (.74, (.05, -.5, 1.09)), (.79, (.05, -.5, 1.1)), (.86, (.16, -.36, .74)), (1, tuple(HL)))
    uzan(p, "sol", q, (-.7 * sip, 0, 0), (1, .1, -.5)); return p
for n, sec, f in (("idle", 4.0, idle), ("run", .56, run), ("attack", .5, attack), ("run_attack", .56, run_attack), ("thrust", .5, thrust), ("cast", .55, cast), ("hit", .3, hit), ("die", 1.9, die), ("dig", .6, dig), ("tunnel", .3, tunnel), ("emerge", .55, emerge), ("scold", .9, scold), ("touch", 1.6, touch), ("rest", 8.0, rest)): clip(arm, n, sec, f)
export_rig(arm, body, "assets/models/MDL_112.glb", 6000)
