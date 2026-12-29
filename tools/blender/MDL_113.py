"""MDL_113 Saatçi (boyanmış, iskeletli). Ön yüz -Y, sağ el -X. Büyük Saat'i yaptı, dostu Halim'e nasıl durduracağını öğretti; diyara bir dakika borçlu, onu geri getirmeye yürüyor.
Kömür rengi iş ceketi (astarı ve yakasının içi kırmızı), deri önlük (cepte tornavida, cımbız, kurma anahtarı, yağ şişesi), alnında üç mercekli büyüteç, göğsünde kapağı açık köstekli saat: 11:59'da durmuş, ışık oradan. Dört gecedir uykusuz.
Sırtında dar takım rafı: çekmeceler, yedek dişliler, yarım kalmış zemberek, üstünde kayışlı koli. Silahlar modeldedir: akrep + yelkovan (WPN_016, Büyük Saat'in mavi çelik ibreleri; iki el) ve sarkac (WPN_017; ağırlığı kendi salınır).
Klipler: idle run attack run_attack cast hit die + blink wind rewind throw sweep rest. Her hareket saniye saniyedir: yumuşak geçişin üstüne ince bir tık biner."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from koylu import *
from parca import plate, ring, solid

reset(113)
HL, HR = V(.37, -.21, .84), V(-.37, -.21, .84)
C = V(0, -.055, 1.60) # Başın ortası
W = V(.02, -.205, 1.17) # Köstekli saat
PV = V(HR.x, HR.y - .17, 1.66) # Sarkacın asıldığı yer
BONES = {
    "kok": (None, (0, 0, 0)), "kalca": ("kok", (0, .02, .92)), "gogus": ("kalca", (0, .02, 1.12)), "kafa": ("gogus", (0, -.01, 1.45)), "kapak": ("kafa", (0, -.25, 1.62)), "gozluk": ("kafa", (0, -.19, 1.72)), "tutam": ("kafa", (0, .13, 1.62)), "tutam2": ("tutam", (0, .2, 1.48)),
    "kol_sol": ("gogus", (.18, .02, 1.37)), "dirsek_sol": ("kol_sol", (.33, .05, 1.10)), "el_sol": ("dirsek_sol", tuple(HL)), "yelkovan": ("el_sol", tuple(HL)),
    "kol_sag": ("gogus", (-.18, .02, 1.37)), "dirsek_sag": ("kol_sag", (-.33, .05, 1.10)), "el_sag": ("dirsek_sag", tuple(HR)), "akrep": ("el_sag", tuple(HR)), "sarkac": ("el_sag", tuple(HR)), "agirlik": ("sarkac", tuple(PV)),
    "saat": ("gogus", tuple(W)), "saatkapak": ("saat", tuple(W + V(.0, .005, .078))), "ibre": ("saat", tuple(W + V(0, -.02, 0))),
    "bacak_sol": ("kalca", (.095, .02, .88)), "diz_sol": ("bacak_sol", (.1, .0, .48)), "bacak_sag": ("kalca", (-.095, .02, .88)), "diz_sag": ("bacak_sag", (-.1, .0, .48)),
    "onluk": ("kalca", (0, -.17, .9)), "etek_sol": ("kalca", (.14, .1, .92)), "etek_sag": ("kalca", (-.14, .1, .92)), "raf": ("gogus", (0, .2, 1.2)), "koli": ("raf", (0, .27, 1.5)),
}
arm = rig(BONES)
COAT = paint("ceket", "14161e", "3a4050", "7c869c", scale=1.6, stroke=(2.4, 2.4, .4), bump=.45, edge=.9, stain="2a1c14")
RED = paint("astar", "560a10", "b41c20", "f0503a", scale=1.8, stroke=(2, 2, .5), bump=.3, edge=.7)
SHIRT = paint("gomlek", "6a5c48", "b4a684", "ece0c0", scale=2.2, stroke=(2, 2, .5), bump=.35, edge=.5)
VEST = paint("yelek", "1a2430", "3a5060", "7c9aa8", scale=2.4, bump=.3, edge=.7)
PANTS = paint("pantolon", "12131a", "2c303e", "5c6478", scale=2, stroke=(2.4, 2.4, .4), bump=.4, edge=.7)
HIDE = paint("onluk", "2a140c", "7a4422", "c88448", scale=2.2, stroke=(2, 2, .8), bump=.5, edge=.85, stain="140c08")
BOOT = paint("cizme", "0e0a0a", "34241c", "7a5a40", scale=2.4, bump=.4, edge=.9)
SKIN = paint("ten", "a8704e", "d8a27c", "f6ceaa", scale=1.6, bump=.1, edge=.1)
HAND = paint("el", "6a4834", "b88460", "ecbc94", scale=3, bump=.3, edge=.4, stain="1c1410") # Yağ lekesi çıkmaz
HAIR = paint("sac", "101018", "2c2c3e", "68687e", scale=3, stroke=(4, 4, .4), bump=.7, edge=.8)
GREY = paint("ak", "6c6c7c", "b8b8c8", "f4f4ff", scale=3, stroke=(4, 4, .4), bump=.7, edge=.8)
BRASS = paint("pirinc", "4a2a0c", "b87c2c", "ffd67c", scale=3, edge=1.0, bump=.3, stain="2c3c30")
STEEL = paint("mavi", "101a3c", "3058a0", "a8d8ff", scale=2.4, stroke=(1, 1, 3), bump=.2, edge=1.0) # Tavlanmış ibre mavisi
IRON = paint("demir", "0e1018", "383e4c", "8a94a8", scale=3, edge=.95, bump=.4)
WOOD = paint("agac", "2a160e", "78482a", "c08850", scale=3, stroke=(3, 3, .3), bump=.6, edge=.85)
PARCEL = paint("koli", "6a4a2a", "b08450", "e0ba80", scale=2.4, stroke=(.6, 3, 3), stain="6a3a20", edge=.7)
ROPE = paint("ip", "4b3a26", "9a8054", "d8c090", scale=7, edge=.6, bump=.6)
GLASS = paint("mercek", "0c4450", "3aa0ac", "c8fff8", scale=4, edge=1.0)
IVORY = paint("kadran", "a08c60", "e8d8ac", "fffbe8", scale=5, edge=.6)
FACE, SEAM = light("saat_isik", "ffc25c"), light("sizinti", "ffc868")

# ---------- Yüzey resimleri
c = Resim("silindir", (-1.0, 1.0), (.4, 1.45), merkez=(0, .02, 0), r=.24)
for s in (-1, 1):
    c.dash([(s * .13, .52), (s * .11, .95), (s * .1, 1.34)], .006, "b89a5c", .024); c.poly([(s * .27, .86), (s * .43, .85), (s * .43, .8), (s * .27, .81)], "242834", .9); c.dash([(s * .27, .86), (s * .43, .85), (s * .43, .72), (s * .27, .73), (s * .27, .86)], .006, "a88c58", .022)
c.dash([(-1, .5), (1, .5)], .006, "b89a5c", .028); c.patch(-.6, .62, .12, .11, .2, "5a3a2a", check="a07a50"); c.patch(.66, 1.0, .1, .1, -.2, "2a4450", check="6a98a8")
for k in range(8): c.line([(.5 + .03 * k, .58 + .02 * (k % 2)), (.52 + .03 * k, .6 + .02 * (k % 2))], .005, "d8c090", .8) # Uykusuz dikilmiş, eğri
isle(COAT, c, .2)
c = Resim("on", (-.2, .2), (.42, 1.3), ppm=900)
for z in (.74, .98): c.dash([(-.17, z), (.17, z)], .007, "e0b878", .022)
for x in (-.06, .06): c.dash([(x, .74), (x, .6)], .006, "e0b878", .022)
for k in range(9): c.blot(R(-.15, .15), R(.46, 1.2), R(.008, .024), "120a08", .65, k % 2)
c.line([(-.12, .56), (.1, .5)], .004, "e8c088", .5); c.line([(.03, .92), (.13, .86)], .004, "e8c088", .5) # Kaymış bıçak izi
isle(HIDE, c, .25, yon=(0, -1, 0))
soft_, sharp_ = Resim("on", (-.2, .2), (1.38, 1.82), ppm=1600), Resim("on", (-.2, .2), (1.38, 1.82), ppm=1600)
yuz_ciz((soft_, sharp_), 1.615, goz=.063, iris="4a7a8a", yas=.55, buyuk=.78, yanak="c06a4c", gulus=-.25, kapak=.45)
for s in (-1, 1): # Uykusuzluk: göz altı morarmış, yanak çökük
    soft_.oval(s * .063, 1.575, .034, .014, "5a3444", .6, .006); soft_.oval(s * .105, 1.525, .022, .05, "7a4634", .55, .012, s * .25)
soft_.poly([(.02, 1.4), (.2, 1.4), (.2, 1.82), (.05, 1.82), (.045, 1.6)], "3a2434", .36, .02) # Yüzün yarısı gölgede
soft_.oval(-.085, 1.535, .016, .011, "1c1410", .7, .003); soft_.line([(-.09, 1.54), (-.055, 1.528)], .008, "1c1410", .5, .002) # Yağlı parmak izi
sharp_.line([(.074, 1.665), (.082, 1.648)], .005, "f0c8a4") # Kaşı kesen eski iz
isle(SKIN, soft_, yon=(0, -1, 0)); isle(SKIN, sharp_, late=True, yon=(0, -1, 0))

P, L = {}, {}
def grup(n): P[n] = []; return P[n]
def kirmizi(o, sides, gap_only=True):
    """Ceketin içe dönen ön kenarı astardır."""
    me = o.data; me.materials.append(RED); c_ = sides + 2
    for f in me.polygons:
        if any(v % c_ >= sides for v in f.vertices) and len(f.vertices) < 6: f.material_index = 1
    return o
def kuyruk(co):
    """Ceket eteği iki parçadır: sol ve sağ kuyruk ayrı uçar."""
    d = soft((.94 - co.z) / .3)
    if d <= 0: w = soft((co.z - .94) / .14); return {"kalca": 1 - w, "gogus": w}
    k = soft(co.x / .24 + .5); q = {"kalca": 1 - d, "etek_sol": d * k, "etek_sag": d * (1 - k)}
    return dict(sorted(q.items(), key=lambda p: -p[1])[:2])
# ---------- Gövde
g = grup("govde"); lean = lambda z: (0, key(z, (.4, .06), (.9, .02), (1.2, .0), (1.46, .0)))
N1 = 17
coat = kumas([(.31, .42), (.285, .56), (.25, .74), (.205, .92), (.195, 1.04), (.215, 1.2), (.215, 1.32), (.15, 1.42), (.075, 1.455)], COAT, N1, 6, .07, .03, .84, gap=lambda n: .95 - .35 * n if n < .5 else .78 - .3 * (n - .5), lean=lean)
g.append(yumusat(bind(kirmizi(coat, N1), kuyruk)))
g.append(bind(kumas([(.2, .86), (.172, .98), (.178, 1.16), (.17, 1.32), (.07, 1.44)], VEST, 12, 5, .02, .0, .86, lean=lean), lambda co: {"kalca": 1 - soft((co.z - .95) / .14), "gogus": soft((co.z - .95) / .14)}))
g.append(bind(boru([(V(0, .0, 1.38), .06), (V(0, -.015, 1.5), .056)], SKIN, 7), chain(["gogus", "kafa"], .04)))
g.append(bind(kumas([(.085, 1.4), (.075, 1.45), (.068, 1.475)], SHIRT, 10, 5, .04, 0, .95, lean=lambda z: (0, -.01)), "gogus"))
def yaka():
    """Dik, dışa açılan yaka: dışı ceket, içi kırmızı. Yukarıdan bakınca başın çevresinde yarım ay."""
    bm = bmesh.new(); rows = []; n = 9
    for r, z in ((.085, 1.405), (.135, 1.475), (.185, 1.565)):
        rows.append([bm.verts.new((math.sin(a) * r * 1.05, -math.cos(a) * r + .025, z - .035 * abs(math.cos(a / 2)))) for a in [.75 + (math.tau - 1.5) * k / (n - 1) for k in range(n)]])
    for a, b in zip(rows, rows[1:]):
        for k in range(n - 1): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); out = make(bm, COAT, .002, sharp=70)
    if sum(f.normal.y * f.center.y + f.normal.x * f.center.x for f in out.data.polygons) < 0: out.data.flip_normals()
    ic = out.copy(); ic.data = out.data.copy(); bpy.context.scene.collection.objects.link(ic); ic.data.flip_normals(); ic.data.materials.clear(); ic.data.materials.append(RED)
    for v in ic.data.vertices: v.co.x *= .965; v.co.y = .025 + (v.co.y - .025) * .965; v.co.z += .004
    return [out, ic]
g += [bind(x, "gogus") for x in yaka()]
for s in (-1, 1): # Kıvrık yaka uçları: kırmızı, göğse iner
    g.append(bind(put(plate([(0, 0), (s * .085, .03), (s * .1, -.12), (s * .03, -.24)], .012, RED, .003), (s * .045, -.165, 1.385), (math.pi / 2 - .16, 0, s * .35)), "gogus"))
g.append(bind(put(solid((.08, .02, .055), RED, .002), (0, -.105, 1.405), (-.3, 0, 0)), "gogus")); [g.append(bind(put(plate([(0, -.012), (s * .075, -.04), (s * .085, .03), (0, .012)], .016, RED, .004), (0, -.115, 1.41), (math.pi / 2 - .3, 0, 0)), "gogus")) for s in (-1, 1)] # Papyon: çarpık
# Önlük: göğüsten dize, bel kuşağı, iki cep
def onluk():
    bm = bmesh.new(); rows = []
    for z, w, y in ((1.2, .085, -.158), (1.09, .12, -.172), (.95, .165, -.188), (.8, .175, -.215), (.64, .18, -.235), (.5, .165, -.245)):
        rows.append([bm.verts.new((x * w, y + .055 * abs(x) ** 2 * (1 if z > .9 else .7), z - (.02 if z < .6 and abs(x) == 1 else 0))) for x in (-1, -.5, 0, .5, 1)])
    for a, b in zip(rows, rows[1:]):
        for k in range(4): bm.faces.new((a[k], b[k], b[k + 1], a[k + 1]))
    f = bmesh.ops.solidify(bm, geom=list(bm.faces), thickness=.012); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return make(bm, HIDE, .003, sharp=60)
def onluk_ag(co): d = soft((.92 - co.z) / .2); return {"onluk": d, "kalca": 1 - d} if d > 0 else {"gogus": soft((co.z - .92) / .14), "kalca": 1 - soft((co.z - .92) / .14)}
g.append(bind(onluk(), onluk_ag)); g.append(bind(put(ring(.2, .017, HIDE, 12, 3, (1, .93, 1.4)), (0, .005, .93)), "kalca")); g.append(bind(put(solid((.06, .018, .055), BRASS, .001), (0, -.2, .93)), "kalca"))
for s in (-1, 1): g.append(bind(boru([(V(s * .08, -.165, 1.19), .011), (V(s * .1, -.15, 1.33), .011), (V(s * .075, -.05, 1.44), .011)], HIDE, 4, .5), "gogus"))
q = lambda o, b="onluk": g.append(bind(o, b))
for x in (-.095, .09): q(put(block((.13, .03, .12), HIDE, .004, 0, 0), (x, -.232, .76), (-.08, 0, 0)))
q(boru([(V(-.13, -.24, .8), .012), (V(-.135, -.245, .87), .014), (V(-.135, -.245, .885), .006)], WOOD, 5)); q(boru([(V(-.1, -.24, .8), .008), (V(-.1, -.245, .9), .007)], IRON, 4)) # tornavida sapı, biz
for s in (-1, 1): q(boru([(V(-.062 + s * .008, -.243, .8), .005), (V(-.062 + s * .014, -.245, .88), .005), (V(-.062, -.245, .915), .004)], IRON, 3)) # cımbız
q(put(ring(.026, .007, BRASS, 8, 4), (.06, -.245, .885), (math.pi / 2, 0, 0))); q(boru([(V(.06, -.245, .8), .007), (V(.06, -.245, .862), .007)], BRASS, 4)) # kurma anahtarı
q(put(lathe([(.02, 0), (.024, .05), (.012, .065), (.006, .11), (.003, .13)], GLASS, 7, 0), (.115, -.238, .8), (0, .15, 0))) # yağ şişesi
q(put(lathe([(.045, 0), (.045, .012)], BRASS, 9, 0), (0, -.258, .62), (math.pi / 2, 0, 0))) # Önlüğe asılı yedek dişli
for k in range(6): a = math.tau * k / 6; q(put(solid((.02, .012, .02), BRASS, 0), (math.cos(a) * .05, -.264, .62 + math.sin(a) * .05), (0, math.pi / 2 - a, 0)))
# ---------- Bacak: ince, dik; çizmesi cilalı ama ucu aşınmış
for s, n in ((1, "sol"), (-1, "sag")):
    x = s * .1; q_ = grup("bacak_" + n)
    q_.append(bind(boru([(V(s * .09, .02, .93), .1), (V(x, .015, .74), .088), (V(x, .0, .5), .066), (V(x, .015, .36), .06), (V(x, .02, .28), .058)], PANTS, 8, rough=.003), chain(["bacak_" + n, "diz_" + n], .06), 8))
    q_ += [bind(x_, "diz_" + n) for x_ in (put(lathe([(.058, 0), (.062, .06), (.07, .2), (.082, .24), (.078, .25), (.055, .245)], BOOT, 9, .002), (x, .02, .07)), boru([(V(x, .085, .05), .045), (V(x, .02, .06), .066), (V(x, -.07, .055), .062), (V(x + s * .004, -.15, .042), .05), (V(x + s * .006, -.2, .034), .022)], BOOT, 8, .85, .002), put(solid((.1, .3, .03), IRON, .002), (x + s * .003, -.04, .015)))]
    q_.append(bind(put(ring(.076, .01, BRASS, 7, 3), (x, .02, .25)), "diz_" + n))
# ---------- Kollar: uzun, ince; yen kıvrık, astarı görünür
for s, n in ((1, "sol"), (-1, "sag")):
    q_ = grup("kol_" + n); E_, H = iskelet._heads["dirsek_" + n], iskelet._heads["el_" + n]; w = (H - E_).normalized()
    q_.append(bind(boru([(V(s * .1, .02, 1.385), .062), (V(s * .185, .025, 1.355), .078), (V(s * .245, .035, 1.25), .066), (E_, .06), (E_ + w * .1, .058), (E_ + w * .19, .066)], COAT, 8, rough=.003), chain(["gogus", "kol_" + n, "dirsek_" + n], .07), 8))
    q_.append(bind(boru([(E_ + w * .15, .07), (E_ + w * .23, .083), (E_ + w * .232, .06)], RED, 9), "dirsek_" + n)); q_.append(bind(boru([(E_ + w * .2, .044), (E_ + w * .285, .043)], SHIRT, 7), "dirsek_" + n)); q_.append(bind(boru([(E_ + w * .27, .033), (H - w * .01, .029)], HAND, 6), "dirsek_" + n))
    q_.append(bind(put(orb(.05, HIDE, 1, .002, scale=(.8, .55, 1.1)), E_ + V(s * .015, .035, .0)), "dirsek_" + n)) # dirsek yaması
    for x_ in el(H, HAND, s, (0, -1, 0), kavra=True, buyuk=.98): q_.append(bind(x_, "el_" + n))
# ---------- Akrep ve yelkovan: Büyük Saat'ten söktüğü ibreler
def D(x, z, y=0.0): return V(x, y, z)
def ibre_yap(at, uzun, dal, bone, g):
    k_ = lambda o: g.append(bind(put(o, at), bone))
    k_(boru([(D(0, -.1), .016), (D(0, .07), .021)], HIDE, 6, rough=.002)); k_(put(ring(.034, .012, BRASS, 7, 3), D(0, -.135), (math.pi / 2, 0, 0))); k_(put(lathe([(.03, 0), (.042, .012), (.028, .042)], BRASS, 7, 0), D(0, .065)))
    k_(put(plate(dal, .02, STEEL, .007, under=True), (0, .01, .1), (math.pi / 2, 0, 0)))
    return k_
g = grup("silah")
k_ = ibre_yap(HR, .66, [(-.016, 0), (.016, 0), (.012, .16), (.05, .22), (.085, .32), (.07, .41), (.03, .47), (0, .585), (-.03, .47), (-.07, .41), (-.085, .32), (-.05, .22), (-.012, .16)], "akrep", g) # Kısa, geniş: maça biçimli
k_(put(orb(.03, BRASS, 1, 0, scale=(1, .5, 1)), D(0, .42))); k_(boru([(D(0, .16), .013), (D(0, .3), .012)], BRASS, 4))
k_ = ibre_yap(HL, .95, [(-.014, 0), (.014, 0), (.011, .36), (.03, .4), (.03, .4), (.006, .62), (.022, .66), (0, .88), (-.022, .66), (-.006, .62), (-.03, .4), (-.011, .36)], "yelkovan", g) # Uzun, ince: halkalı uç
k_(put(ring(.058, .014, STEEL, 10, 3, (1, 1, 1.0)), D(0, .555), (math.pi / 2, 0, 0))); 
# Sarkaç asa: gövdesi eski duvar saatinin kasası, başında kurt ağzı askı; ağırlık kendi dakikasını sayar
A = lambda x, z, y=0.0: V(HR.x + x, HR.y + y, z); a_ = lambda o, b="sarkac": g.append(bind(o, b))
a_(boru([(A(0, .08), .017), (A(0, .5), .02), (A(0, .84), .024), (A(0, 1.2), .02), (A(0, 1.7), .024)], WOOD, 6, rough=.002)); a_(put(lathe([(.01, 0), (.024, .03), (.026, .08), (.018, .09)], BRASS, 7, 0), A(0, .02)))
for z in (.80, 1.5): a_(put(ring(.027, .01, BRASS, 6, 3), A(0, z)))
a_(boru([(A(0, 1.64), .03), (A(0, 1.74, .01), .026), (A(0, 1.79, -.05), .02), (A(0, 1.77, -.12), .017), (V(*PV) + V(0, 0, .02), .012)], BRASS, 6)); a_(boru([(A(0, 1.72, .02), .016), (A(0, 1.79, .07), .014), (A(0, 1.86, .06), .004)], BRASS, 5)); 
a_(boru([(PV, .008), (PV - V(0, 0, .4), .008)], STEEL, 4), "agirlik"); a_(put(lathe([(.02, 0), (.09, .008), (.105, .02), (.09, .034)], BRASS, 12, 0), PV + V(0, .021, -.45), (math.pi / 2, 0, 0)), "agirlik"); a_(put(lathe([(.062, 0), (.055, .006)], IVORY, 12, 0), PV + V(0, -.021, -.45), (math.pi / 2, 0, 0)), "agirlik")
for r_, w_ in ((.0, .04), (-.12, .05)): a_(put(solid((.008, .004, w_), IRON, 0), PV + V(math.sin(r_) * w_ / 2, -.031, -.45 + w_ / 2), (0, r_, 0)), "agirlik")
# ---------- Köstekli saat: kapağı açık, 11:59
g = grup("saat"); q = lambda o, b="saat": g.append(bind(o, b)); T = (math.pi / 2, 0, 0)
q(put(lathe([(.03, 0), (.07, .008), (.082, .024), (.068, .036)], BRASS, 12, 0), W + V(0, .016, 0), T)); q(put(ring(.02, .007, BRASS, 7, 3), W + V(0, -.004, .1), T)); q(put(lathe([(.012, 0), (.015, .018)], BRASS, 6, 0), W + V(0, -.004, .078)))
q(put(lathe([(.02, 0), (.068, .006), (.078, .016), (.05, .014)], BRASS, 10, 0), W + V(0, .008, .078 + .076), (math.pi / 2 - .75, 0, 0)), "saatkapak") # Açık kapak: içinde solmuş küçük resim
q(put(lathe([(.045, 0), (.04, .004)], IVORY, 9, 0), W + V(0, -.011, .078 + .062), (math.pi / 2 - .75, 0, 0)), "saatkapak")
for a, l, w_ in ((-.05, .034, .009), (-.105, .054, .006)): q(put(solid((w_, .005, l), IRON, 0), W + V(math.sin(a) * l / 2, -.027, l / 2), (0, a, 0)))
for k in range(0, 12, 3): a = math.tau * k / 12; q(put(solid((.007, .004, .018), IRON, 0), W + V(math.sin(a) * .055, -.0255, math.cos(a) * .055), (0, a, 0)))
q(put(solid((.003, .004, .05), RED, 0), W + V(0, -.031, .02)), "ibre")
pts = [V(.02, -.205, 1.275), V(.08, -.21, 1.24), V(.13, -.19, 1.27), V(.155, -.165, 1.33)] # köstek
for a, b in zip(pts, pts[1:]): q(boru([(a, .006), ((a + b) / 2 - V(0, 0, .012), .007), (b, .006)], BRASS, 4), "gogus")
L["saat"] = [bind(put(lathe([(.066, 0), (.06, .003)], FACE, 14, 0), W + V(0, -.021, 0), T), "saat")]
# ---------- Takım rafı: çekmeceler, yarım zemberek, yedek dişli, koli
g = grup("raf"); q = lambda o, b="raf": g.append(bind(o, b)); B = V(0, .27, 1.2)
q(put(block((.27, .13, .52), WOOD, .004, 0, .014), B))
for k in range(4): z = 1.01 + k * .115; q(put(solid((.21, .016, .09), HIDE if k == 2 else WOOD, .002), (0, .342, z))); q(put(solid((.02, .02, .02), BRASS, 0), (.04 * (-1) ** k, .357, z)))
for s in (-1, 1): q(boru([(V(s * .12, .27, .93), .017), (V(s * .125, .3, .84), .015), (V(s * .1, .33, .8), .012)], WOOD, 4)); q(boru([(V(s * .13, .2, 1.4), .017), (V(s * .125, .06, 1.445), .018), (V(s * .125, -.09, 1.38), .017), (V(s * .15, -.17, 1.2), .017), (V(s * .19, -.09, 1.03), .016), (V(s * .14, .2, 1.0), .016)], HIDE, 4, .5), "gogus")
def disli(r, h, n, mat, at, rot, b="raf"):
    a_ = [plate([(math.cos(t) * r * w, math.sin(t) * r * w) for k in range(n) for t, w in ((math.tau * (k - .27) / n, .84), (math.tau * (k - .16) / n, 1.12), (math.tau * (k + .16) / n, 1.12), (math.tau * (k + .27) / n, .84))], h, mat), put(lathe([(r * .5, 0), (r * .42, .006), (r * .1, .007)], STEEL, 7, 0), (0, 0, h))]
    for o in a_: o.data.transform(Matrix.LocRotScale(V(*at), Euler(rot), None)); q(o, b)
disli(.09, .024, 9, BRASS, (.136, .27, 1.13), (0, math.pi / 2, 0)); disli(.055, .024, 7, IRON, (.136, .29, 1.29), (0, math.pi / 2, .0))
sp = [(V(-.165, .27 + math.cos(t) * (.018 + .0085 * t), 1.2 + math.sin(t) * (.018 + .0085 * t)), .009) for t in [k * .8 for k in range(12)]]; q(boru(sp, STEEL, 3)) # yarım kalmış zemberek
q(put(solid((.22, .19, .19), PARCEL, .004, .014), (.015, .275, 1.565), (.05, .05, .14)), "koli")
for rot in ((0, 0, 0), (0, math.pi / 2, 0)): o = put(ring(.5, .01, ROPE, 4, 4), (0, 0, 0), (0, 0, math.pi / 4)); o.data.transform(Matrix.LocRotScale(V(.015, .275, 1.565), Euler((.05, .05, .14)), None) @ Matrix.Diagonal((.325 if rot[1] == 0 else 1, .28, .285 if rot[1] else 1, 1)) @ Euler(rot).to_matrix().to_4x4()); q(o, "koli")
for s in (-1, 1): q(boru([(V(s * .11, .2, 1.45), .012), (V(s * .118, .235, 1.67), .012), (V(s * .1, .345, 1.67), .012), (V(s * .11, .345, 1.45), .012)], HIDE, 3, .6), "koli")
q(boru([(V(-.08, .2, 1.46), .012), (V(-.14, .21, 1.62), .01), (V(-.17, .215, 1.72), .016), (V(-.175, .215, 1.75), .004)], IRON, 5)) # rafa sokulu eğe
L["koli"] = [bind(put(solid((.11, .008, .012), SEAM, 0), (.02, .176, 1.6), (.05, .05, .14)), "koli"), bind(put(solid((.02, .11, .008), SEAM, 0), (.02, .275, 1.662), (.05, .05, .14)), "koli")]
# ---------- Kafa: uzun yüz, geriye toplanmış saç (bir tutamı o gece ağardı), alında üç mercek
face = join([bind(put(orb(.17, SKIN, 3, 0, scale=(.9, .97, 1.14)), C), "kafa"), bind(boru([(C + V(0, -.155, .035), .014), (C + V(0, -.186, -.02), .021), (C + V(0, -.19, -.043), .021), (C + V(0, -.16, -.056), .01)], SKIN, 6), "kafa"), bind(put(orb(.045, SKIN, 1, 0, scale=(1.0, .8, .7)), C + V(0, -.125, -.158)), "kafa")] + [bind(put(orb(.035, SKIN, 1, 0, scale=(.5, .8, 1.2)), C + V(s * .152, .005, -.01)), "kafa") for s in (-1, 1)], "yuz")
kapak = kapaklar(1.615, .063, ("a8704e", "d8a27c", "f6ceaa"), .78, -.172)
g = grup("kafa"); q = lambda o, b="kafa": g.append(bind(o, b))
o = orb(.19, HAIR, 2, .002, scale=(.93, .98, 1.1)); bm = bmesh.new(); bm.from_mesh(o.data)
bmesh.ops.delete(bm, geom=[f_ for f_ in bm.faces if (lambda m: (m.y < .0 and m.z < .10 - .05 * (abs(m.x) / .17) ** 2) or m.z < -.12)(f_.calc_center_median())], context='FACES'); bm.to_mesh(o.data); bm.free(); q(put(o, C + V(0, .012, .0)))
for s in (-1, 1): q(boru([(C + V(s * .03, -.163, .078), .007), (C + V(s * .073, -.156, .086), .012), (C + V(s * .115, -.122, .06), .006)], HAIR, 4)); q(boru([(C + V(s * .142, -.085, .11), .022), (C + V(s * .155, -.06, .02), .017), (C + V(s * .148, -.06, -.06), .004)], HAIR, 5)) # kaş, favori
for a, m_ in ((-.105, HAIR), (-.05, GREY), (.02, HAIR), (.085, HAIR)): q(boru([(C + V(a * .8, -.158, .115), .012), (C + V(a, -.11, .175), .03), (C + V(a * 1.05, .02, .192), .03), (C + V(a * .5, .15, .10), .016)], m_, 5, .7)) # geriye taranmış tutamlar; biri o gece ağardı
q(boru([(C + V(.07, -.14, .14), .011), (C + V(.1, -.18, .09), .008), (C + V(.108, -.175, .03), .003)], HAIR, 3)) # topuzdan kaçan tel
sac = chain(["kafa", "tutam", "tutam2"], .06)
q(boru([(C + V(0, .15, .05), .05), (C + V(0, .205, .02), .055), (C + V(0, .24, -.05), .045), (C + V(.01, .25, -.15), .036), (C + V(.01, .265, -.28), .003)], HAIR, 6, rough=.004), sac); q(put(ring(.05, .014, RED, 7, 3), C + V(0, .2, .03), (1.15, 0, 0)), "tutam")
q(put(ring(.15, .013, HIDE, 14, 3, (.95, 1.04, 1.5)), C + V(0, .008, .125), (.2, 0, 0)))
for x, y, z, r_, m_ in ((-.047, -.128, .172, .045, GLASS), (.042, -.13, .172, .036, GLASS), (.0, -.105, .222, .025, GLASS)): # Üç mercek: saat, dakika, saniye çarkı için
    t_ = (math.pi / 2 - .75, 0, 0); q(put(lathe([(r_ * 1.12, 0), (r_ * 1.12, .034), (r_ * .92, .038)], BRASS, 9, 0), C + V(x, y, z), t_), "gozluk"); q(put(lathe([(r_ * .92, 0), (r_ * .5, .012)], m_, 9, 0), C + V(x, y - .025, z + .025), t_), "gozluk")
q(boru([(C + V(-.13, -.1, .165), .01), (C + V(0, -.145, .15), .012), (C + V(.13, -.1, .165), .01)], BRASS, 4), "gozluk")
P = {n: join(v, n) for n, v in P.items()}; P["yuz"] = face; P["kapaklar"] = kapak; L = {n: join(v, n + "_i") for n, v in L.items()}
for n, x in list(P.items()) + list(L.items()): print(n, sum(len(p.vertices) - 2 for p in x.data.polygons), end=" ")
print("TOPLAM", sum(sum(len(p.vertices) - 2 for p in x.data.polygons) for x in list(P.values()) + list(L.values())), flush=True)
pisir(list(P.values()), "saatci", (face,), 1.7)
body = join(list(P.values()) + list(L.values()), "saatci")
import saatci_klip
for n, sec, f in saatci_klip.KLIPLER: clip(arm, n, sec, f)
export_rig(arm, body, "assets/models/MDL_113.glb", 6000)
