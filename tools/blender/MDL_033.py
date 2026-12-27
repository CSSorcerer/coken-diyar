"""MDL_033 Şifacı Nermin (boyanmış, iskeletli). Ön yüz -Y, sağ el -X. Klipler: idle work greet.
Ot toplar, kaynatır, önce kendinde dener: sol elindeki sargı bundandır. Önlükteki her leke bir hastadır."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from koylu import *

reset(33)
HL, HR = (.25, -.33, .8), (-.27, -.38, .84)
arm = rig({
    "kok": (None, (0, 0, 0)), "kalca": ("kok", (0, 0, .6)), "gogus": ("kalca", (0, .01, .8)), "kafa": ("gogus", (0, 0, 1.08)), "kapak": ("kafa", (0, -.18, 1.3)), "ortu": ("kafa", (0, .2, 1.18)), "ortu2": ("ortu", (0, .3, 1.0)), "dal": ("kafa", (.2, -.12, 1.42)),
    "kol_sol": ("gogus", (.19, .01, .98)), "dirsek_sol": ("kol_sol", (.34, -.05, .78)), "el_sol": ("dirsek_sol", HL), "sargi": ("el_sol", (.27, -.3, .77)),
    "kol_sag": ("gogus", (-.19, .01, .98)), "dirsek_sag": ("kol_sag", (-.34, -.05, .79)), "el_sag": ("dirsek_sag", HR), "iksir": ("el_sag", (-.27, -.43, .87)), "sivi_a": ("iksir", (-.27, -.43, .87)), "sivi_b": ("iksir", (-.27, -.43, .87)), "kabarcik": ("iksir", (-.27, -.43, .9)),
    "siseler": ("gogus", (0, -.22, .95)), "etek_on": ("kalca", (0, -.2, .66)), "etek_ark": ("kalca", (0, .2, .66)), "onluk": ("kalca", (0, -.25, .7)), "canta": ("kalca", (-.3, -.05, .76)), "ot_a": ("kalca", (.24, -.2, .72)), "ot_b": ("kalca", (.33, -.06, .72)), "fiyonk": ("kalca", (0, .26, .74)),
})
DRESS = paint("elbise", "12343a", "2a6a68", "5aa598", scale=1.6, stroke=(2.4, 2.4, .35), bump=.3, edge=.5, stain="1a3050")
APRON = paint("onluk", "9a8868", "eadcb8", "fff8e4", scale=1.6, stroke=(2, 2, .4), bump=.3, edge=.4)
SCARF = paint("ortu", "b09a94", "f2e4cc", "fffaee", scale=1.7, stroke=(1.6, 1.6, .7), bump=.3, edge=.5)
BLOUSE = paint("yen", "8a7a66", "dccdb0", "fff4dc", scale=2, stroke=(2, 2, .5), edge=.4)
WRAP = paint("sargi", "a89878", "efe6cc", "fffaf0", scale=3, stroke=(1, 1, 5), bump=.5, edge=.4)
SKIN = paint("ten", "ea9c74", "ffc39c", "ffe0c0", scale=1.6, bump=.06, edge=.1)
HAND = paint("el", "a85a3e", "e89e74", "ffc8a0", scale=2.4, bump=.12, edge=.3)
HAIR = paint("sac", "6a6468", "b4aeb0", "eeeae6", scale=5, stroke=(3, 1, 1), bump=.5, edge=.5)
LEATHER = paint("deri", "2a160e", "6e4228", "ad7650", scale=3, edge=.8)
CLOG = paint("takunya", "2c1a12", "6e4a30", "ab7f55", scale=3, edge=.8)
HERB = paint("ot", "1c3a1c", "4f7f38", "a4c468", scale=5, stroke=(1, 1, 3), bump=.7, edge=.7)
LAV = paint("lavanta", "3a2458", "7c58ac", "c4a4e4", scale=6, stroke=(1, 1, 2), bump=.8, edge=.8)
STRAW = paint("sap", "5a4424", "ae8e52", "e8d090", scale=5, stroke=(3, 3, .5), edge=.5)
CORK = paint("mantar", "5a3a20", "b08050", "e4bc86", scale=6, edge=.6)
BRASS = paint("pirinc", "5e3f10", "c89632", "ffe08a", scale=4, edge=1.0)
AQUA, AMBER, LILAC = light("sifa", "7fe8ff"), light("bal", "ffc861"), light("ham", "c79bff")

# ---------- Yüzey resimleri
c = Resim("silindir", (-1.15, 1.15), (.02, .7), r=.36)
c.poly([(-1.15, .13), (1.15, .13), (1.15, .2), (-1.15, .2)], "16323e", .9)
for k in range(-11, 12): # Etek bordürü: köyün lale deseni, her yaprak bir ev
    x = k * .1; c.poly([(x - .02, .15), (x + .02, .15), (x + .026, .185), (x + .01, .175), (x, .195), (x - .01, .175), (x - .026, .185)], "f0b070"); c.oval(x + .05, .165, .007, .007, "f4e4c0")
for z in (.125, .208): c.dash([(-1.15, z), (1.15, z)], .007, "f4d8a0", .03)
for k in range(40): c.oval(R(-1.15, 1.15), R(.02, .1), R(.01, .035), R(.006, .02), "20261c", .45, .003)
for k in range(5): c.patch(R(.5, 1.0) * (-1) ** k, R(.3, .5), .1, .1, R(-.3, .3), ("3f7f86", "7a5a96", "8a9a4a", "c88a5a", "3a5a86")[k])
isle(DRESS, c, .35)
c = Resim("on", (-.3, .3), (.2, 1.05), ppm=900)
for s in (-1, 1): c.dash([(s * .17, .24), (s * .135, .7), (s * .1, .98)], .006, "b08a5a", .024)
c.poly([(-.2, .255), (.2, .255), (.2, .275), (-.2, .275)], "4a8a84", .9); c.poly([(-.2, .285), (.2, .285), (.2, .292), (-.2, .292)], "c8705a", .9)
for k in range(-4, 5): c.star(k * .042, .312, .014, "4a8a84", 4, .4)
for u, z, r, col, d in ((.09, .44, .034, "6a8a2a", 2), (-.12, .36, .03, "8a4a1c", 1), (-.05, .56, .022, "b8782a", 2), (.13, .6, .018, "7a5a9a", 1), (.02, .34, .018, "5a7a3a", 0), (.05, .88, .016, "a85a2a", 1)): c.blot(u, z, r, col, .62, d) # ezilmiş ot, tentür, merhem
c.poly([(-.1, .53), (.06, .53), (.06, .43), (.045, .415), (-.085, .415), (-.1, .43)], "d8c69a"); c.dash([(-.09, .525), (-.09, .435), (-.075, .425), (.035, .425), (.05, .435), (.05, .525)], .006, "8a5a3a", .02); c.line([(-.1, .53), (.06, .53)], .009, "a87a52")
c.poly([(-.03, .455), (-.01, .455), (-.01, .435), (.01, .435), (.01, .455), (.03, .455), (.03, .475), (.01, .475), (.01, .495), (-.01, .495), (-.01, .475), (-.03, .475)], "4a8a84") # cepte şifacı işareti
isle(APRON, c, .25)
def cicek(c, u, v, r, col): # Yazma çiçeği
    for k in range(5): c.oval(u + math.cos(k * 1.257) * r * .6, v + math.sin(k * 1.257) * r * .6, r * .42, r * .42, col)
    c.oval(u, v, r * .3, r * .3, "ffe49a"); c.oval(u + r * 1.2, v - r * .7, r * .45, r * .2, "5a8a58", rot=.6)
c = Resim("silindir", (-.86, .86), (.85, 1.52), r=.275); cols = ("c8485e", "3f7f9a", "e08a3a", "8a5aa8")
for i in range(6):
    for k in range(-6, 7): cicek(c, k * .13 + (i % 2) * .065, .9 + i * .1, .031, cols[(k + i) % 4])
c2 = Resim("ust", (-.2, .2), (-.18, .26)); [cicek(c2, x, y, .03, cols[k]) for k, (x, y) in enumerate(((-.08, -.06), (.08, -.04), (0, .06), (-.1, .13)))]; cicek(c2, .11, .14, .03, cols[0])
isle(SCARF, c, .1); isle(SCARF, c2, .1, yon=(0, 0, 1), esik=.72)
soft_, sharp_ = Resim("on", (-.25, .25), (1.04, 1.54), ppm=1500), Resim("on", (-.25, .25), (1.04, 1.54), ppm=1500)
yuz_ciz((soft_, sharp_), 1.305, goz=.078, iris="3a5a4a", yas=.4, kirpik=True, buyuk=1.05, yanak="ee6a5a", gulus=1.35)
for s in (-1, 1): sharp_.line([(s * .042, 1.376), (s * .078, 1.392), (s * .118, 1.378)], .011, "7a6a68")
soft_.oval(0, 1.255, .03, .022, "e2705a", .5, .008)
isle(SKIN, soft_, yon=(0, -1, 0)); isle(SKIN, sharp_, late=True, yon=(0, -1, 0))
c = Resim("silindir", (-1.2, 1.2), (.6, 1.1), merkez=(.25, -.25, 0), r=.3)
for k in range(14): c.line([(-1.2, .62 + k * .03), (1.2, .66 + k * .03)], .005, "9a8a68", .8)
c.blot(0, .8, .02, "a8542a", .5); isle(WRAP, c, .3)

# ---------- Gövde
P = []
def b(o, how, ring=0): P.append(bind(o, how, ring)); return o
dress = kumas([(.4, .09), (.385, .2), (.35, .34), (.31, .48), (.265, .62), (.232, .74), (.245, .87), (.215, .98), (.12, 1.07)], DRESS, 22, 8, .09, .025, .92)
P.append(yumusat(bind(dress, etek(.7, .25))))
# Önlük: öne sarılan kavisli parça, göğüslüğüyle
def panel(rows, out, mat, n=6):
    """rows: [(z, yarım açı, yarıçap)]; ince ama kapalı."""
    bm = bmesh.new(); f, k_ = [], []
    for z, a, r in rows:
        f.append([bm.verts.new((math.sin(t) * (r + out + .008 * math.sin(t * 9 + z * 5)), -math.cos(t) * (r + out) * .93, z)) for t in [a * (2 * q / n - 1) for q in range(n + 1)]])
    for x, y in zip(f, f[1:]):
        for q in range(n): bm.faces.new((x[q], x[q + 1], y[q + 1], y[q]))
    top, bot = f[-1], f[0]; inner = [bm.verts.new(v.co * .9 + V(0, .0, v.co.z * .1)) for v in bot]
    for q in range(n): bm.faces.new((bot[q + 1], bot[q], inner[q], inner[q + 1]))
    o = make(bm, mat, .003, sharp=70)
    me = o.data # yüzler dışa baksın (açık yüzey)
    if sum(p.normal.y for p in me.polygons) > 0: me.flip_normals()
    return o
def on(co): d = soft((.7 - co.z) / .4); return {"onluk": d, "kalca": 1 - d} if co.z < .72 else {"kalca": 1 - soft((co.z - .7) / .14), "gogus": soft((co.z - .7) / .14)}
b(panel([(.19, .62, .4), (.34, .62, .365), (.48, .64, .325), (.62, .68, .28), (.73, .72, .243)], .03, APRON, 8), on)
b(panel([(.74, .5, .24), (.86, .46, .252), (.98, .42, .222)], .022, APRON, 4), "gogus")
b(put(lathe([(.248, -.028), (.258, 0), (.25, .028)], APRON, 16, .003), (0, 0, .735), scale=(1.02, .97, 1)), "kalca")
for s in (-1, 1): # Arkadaki fiyonk: tepeden bakınca onu tanıtır
    b(boru([(V(0, .25, .74), .03), (V(s * .1, .3, .8), .062), (V(s * .19, .32, .77), .066), (V(s * .2, .32, .72), .05), (V(s * .06, .28, .72), .03)], APRON, 6, .45), "fiyonk")
    b(boru([(V(s * .02, .27, .73), .03), (V(s * .06, .33, .6), .04), (V(s * .1, .37, .42), .048), (V(s * .1, .37, .38), .03)], APRON, 5, .3), "fiyonk")
b(put(orb(.045, APRON, 1, 0), (0, .275, .745)), "fiyonk")
for s, n in ((1, "sol"), (-1, "sag")):
    b(put(block((.13, .26, .1), CLOG, .004, 0, .03), (s * .11, -.13, .05)), "kok")
    E, H = iskelet._heads["dirsek_" + n], iskelet._heads["el_" + n]; w = (H - E).normalized()
    b(boru([(V(s * .13, .01, 1.02), .07), (V(s * .22, .0, .96), .094), (V(s * .29, -.02, .87), .1), (E + V(0, 0, .02), .1), (E + w * .08, .1), (E + w * .1, .08)], DRESS, 9, rough=.004), chain(["gogus", "kol_" + n, "dirsek_" + n], .07), 9)
    b(boru([(E + w * .07, .108), (E + w * .13, .112), (E + w * .135, .07)], BLOUSE, 8), "dirsek_" + n) # kolları hep sıvalı
    b(boru([(E + w * .1, .056), (E + w * .32, .05)], WRAP if s > 0 else HAND, 7), "dirsek_" + n)
    for q in el(H, WRAP if s > 0 else HAND, s, (0, -1, 0) if s < 0 else (-.35, -1, .05), kavra=s < 0, buyuk=1.12): b(q, "el_" + n)
b(boru([(V(.27, -.29, .765), .022), (V(.3, -.3, .7), .022), (V(.29, -.29, .62), .024), (V(.31, -.3, .57), .012)], WRAP, 4, .35), "sargi") # çözülen sargı ucu
# ---------- Kafa ve yazma
C = V(0, -.005, 1.31)
face = join([bind(put(orb(.235, SKIN, 3, 0, scale=(1, .97, 1.04)), C), "kafa"), bind(put(orb(.036, SKIN, 1, 0, scale=(1, 1, .95)), (0, -.243, 1.262)), "kafa")], "yuz")
kapak = kapaklar(1.305, .078, ("ea9c74", "ffc39c", "ffe0c0"), 1.0, -.165)
D, t0 = V(0, .058, .018).normalized(), .118; q_ = V(1, 0, 0); r_ = D.cross(q_); rad = .207 # yüz açıklığının kenarı
bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=.271) # yüz açıklığı kesik
bmesh.ops.translate(bm, vec=C + V(0, .058, .018), verts=bm.verts); bmesh.ops.delete(bm, geom=[v for v in bm.verts if (v.co - C).dot(-D) > t0 + .012], context='VERTS')
o = make(bm, SCARF, .004, 4, sharp=80)
if sum(p.normal.dot(p.center - C) for p in o.data.polygons) < 0: o.data.flip_normals()
b(o, "kafa")
ringp = [C - D * t0 + (q_ * math.cos(a) + r_ * math.sin(a)) * rad for a in [math.tau * k / 14 for k in range(15)]]
b(boru([(p, .02) for p in ringp], DRESS, 5), "kafa")
for k in range(3, 12): # oya boncukları: her biri iyileşen bir çocuk
    a = math.pi + math.pi * (k - 1.5) / 11.5; p = C - D * (t0 + .012) + (q_ * math.cos(a) + r_ * -math.sin(a)) * (rad - .012)
    if p.z > 1.3: b(put(orb(.0125, BRASS if k % 2 else APRON, 1, 0), p), "kafa")
for s in (-1, 1): b(boru([(V(s * .01, -.215, 1.485), .02), (V(s * .07, -.232, 1.462), .026), (V(s * .14, -.2, 1.41), .018), (V(s * .175, -.165, 1.34), .006)], HAIR, 5, .6), "kafa") # iki yana ayrılmış kır saç
b(put(lathe([(.265, .0), (.25, .05), (.19, .12), (.14, .16)], SCARF, 14, .008), (0, .015, .955), scale=(1, .92, 1)), "gogus")
b(put(orb(.04, SCARF, 1, 0, scale=(1.2, .8, .9)), (0, -.225, 1.055)), "gogus")
for s in (-1, 1): b(boru([(V(0, -.225, 1.055), .022), (V(s * .05, -.262, 1.02), .034), (V(s * .085, -.268, .96), .012)], SCARF, 5, .4), "gogus")
b(boru([(V(0, .22, 1.24), .12), (V(0, .3, 1.1), .15), (V(.01, .33, .95), .12), (V(.0, .335, .82), .05), (V(.0, .34, .76), .008)], SCARF, 7, .28), chain(["ortu", "ortu2"], .1))
b(boru([(V(.21, -.13, 1.4), .008), (V(.25, -.15, 1.5), .02), (V(.27, -.14, 1.58), .006)], LAV, 5), "dal"); b(boru([(V(.215, -.12, 1.42), .006), (V(.27, -.08, 1.47), .024), (V(.31, -.06, 1.5), .004)], HERB, 4, .3), "dal")
# ---------- Şişe kayışı (sağ omuz -> sol kalça) ve küçük çanta kayışı (sol omuz -> sağ kalça)
def surf(a, z, out): r = key(z, (.6, .3), (.74, .262), (.87, .272), (.98, .245), (1.05, .17)) + out; return V(math.sin(a) * r, -math.cos(a) * r * .94, z)
strap = [(-1.75, 1.0), (-1.05, 1.03), (-.55, .97), (-.1, .89), (.35, .81), (.8, .73), (1.35, .68)]
b(boru([(surf(a, z, .012), .03) for a, z in strap] + [(surf(2.2, .72, .02), .03), (surf(math.pi, .84, .02), .03), (surf(3.9, .95, .02), .03), (surf(-1.75, 1.0, .012), .03)], LEATHER, 4, .4), "gogus")
vials = []
for k, (a, z, m) in enumerate(((-.72, .985, AMBER), (-.38, .93, AQUA), (-.02, .87, LILAC), (.34, .81, AQUA), (.68, .75, AMBER))):
    p = surf(a, z, .05); h = (.075, .09, .07, .085, .075)[k]; tilt = V(math.sin(a) * .1, -.12, 1).normalized()
    vials.append(bind(boru([(p - tilt * h * .55, .018), (p - tilt * h * .4, .025), (p + tilt * h * .35, .025), (p + tilt * h * .55, .013)], m, 6), "siseler"))
    b(boru([(p + tilt * h * .5, .014), (p + tilt * h * .82, .018)], CORK, 5), "siseler"); b(boru([(p - tilt * .012, .031), (p + tilt * .012, .031)], LEATHER, 6), "siseler")
b(boru([(surf(1.9, .98, .015), .016), (surf(1.0, 1.02, .02), .016), (surf(.3, .92, .03), .016), (surf(-.5, .8, .03), .016), (surf(-1.2, .72, .04), .016), (V(-.33, -.06, .7), .016)], LEATHER, 4, .5), "gogus")
b(put(block((.1, .2, .17), LEATHER, .006, 0, .025), (-.34, -.05, .6), (0, .12, .1)), "canta"); b(put(block((.115, .21, .07), LEATHER, .003, 0, .015), (-.345, -.05, .665), (0, .12, .1)), "canta"); b(put(orb(.018, BRASS, 1, 0), (-.402, -.055, .635)), "canta")
b(boru([(V(-.33, -.02, .69), .02), (V(-.35, .0, .76), .03), (V(-.38, .01, .8), .005)], HERB, 5, .6), "canta"); b(put(lathe([(.03, 0), (.03, .05)], WRAP, 7, 0), (-.33, -.1, .68), (.5, 0, 0)), "canta") # kapaktan taşan ot ve sargı bezi
# Baş aşağı kuruyan demetler
for (x, y), m, n, l in (((.255, -.23), LAV, "ot_a", .25), ((.35, -.08), HERB, "ot_b", .28)):
    t = V(x, y, .72); d = V(x * .25, y * .2, -1).normalized()
    b(boru([(t + d * -.02, .028), (t + d * .05, .013), (t + d * .11, .026)], STRAW, 5), n)
    for q in range(3): e = V(math.cos(q * 2.1), math.sin(q * 2.1), 0) * .035; b(boru([(t + d * .09, .014), (t + d * (.16 + q * .01) + e * .7, .032), (t + d * l + e * 1.4, .006)], m, 5), n)
# ---------- Elindeki yuvarlak şişe
F = V(-.27, -.44, .87)
b(boru([(F + V(0, 0, .05), .02), (F + V(0, 0, .105), .017), (F + V(0, 0, .11), .026), (F + V(0, 0, .122), .025)], BRASS, 7), "iksir"); b(boru([(F + V(0, 0, .118), .015), (F + V(0, 0, .15), .02)], CORK, 6), "iksir"); b(put(lathe([(.02, 0), (.034, .006), (.045, .016)], BRASS, 8, 0), F - V(0, 0, .066)), "iksir")
glow = vials + [bind(put(orb(.062, LILAC, 2, 0), F), "sivi_a"), bind(put(orb(.062, AQUA, 2, 0), F), "sivi_b")]
glow += [bind(put(orb(.011, AQUA, 1, 0), F + V(x, y, z)), "kabarcik") for x, y, z in ((.0, -.02, .09), (.03, 0, .13), (-.025, .01, .17))]

AYRI = ("kol_", "dirsek_", "el_", "sargi", "iksir")
if FAST: print("en cok:", sorted([(len(o.data.polygons), n) for n, o in enumerate(P)], reverse=True)[:30], sum(len(o.data.polygons) for o in P + glow + [face]))
def kume(o): n = [g.name for g in o.vertex_groups]; return "kollar" if any(x.startswith(AYRI) for x in n) else "kafalik" if any(x in ("kafa", "kapak", "dal", "ortu") for x in n) else "govde"
rest = [join(v, k) for k, v in {k: [o for o in P if kume(o) == k] for k in ("govde", "kollar", "kafalik")}.items()] + [kapak]
pisir(rest + [face], "sifaci", [face], 1.6)
body = join(rest + [face] + glow, "sifaci")

# ---------- Klipler
def idle(t):
    """Nefes alır, omzunun üstünden ormana kulak verir; otlar, örtü ve sargı ucu sallanır."""
    s, z = wave(t), wave(t, 2, -.1); look = key(t, (0, 0), (.15, -.25), (.38, -.25), (.55, .38), (.82, .38), (.97, 0))
    p = {"kalca.p": (.012 * s, 0, -.004 + .004 * z), "kalca": (0, .015 * s, 0), "gogus": (.018 * z, 0, .15 * look), "gogus.p": (0, 0, .006 * z), "kafa": (.03 * wave(t, 1, .1), .10 * look, look), "kapak.p": kirp(t, .13, .45, .5, .88, sure=.028),
        "ortu": (.05 * wave(t, 1, -.15), 0, .06 * s), "ortu2": (.08 * wave(t, 1, -.25), 0, .10 * wave(t, 1, -.1)), "dal": (.05 * z, .08 * s, 0), "siseler": (.03 * z, .02 * s, 0), "onluk": (-.02 + .025 * wave(t, 1, -.1), 0, 0), "etek_on": (.02 * s, 0, 0), "etek_ark": (.03 * wave(t, 1, -.1), 0, 0),
        "canta": (.04 * wave(t, 1, -.1), .04 * s, 0), "ot_a": (.08 * wave(t, 2, .1), .08 * s, 0), "ot_b": (.07 * wave(t, 2, .3), .09 * wave(t, 1, -.1), 0), "fiyonk": (.05 * wave(t, 1, -.2), 0, .04 * s), "sargi": (.12 * wave(t, 2), .12 * s, 0), "sivi_b.s": .02, "kabarcik.s": .02, "sivi_a.s": 1 + .02 * z}
    uzan(p, "sol", arti(HL, (0, 0, .01 * z))); uzan(p, "sag", arti(HR, (0, 0, .012 * z)), (0, .08 * s, 0)); return p
def work(t):
    """Ham iksiri çalkalar, renk mordan maviye döner; ışığa tutup bakar, başını sallar, çantaya koyup yenisini alır."""
    p = idle(t); sh = key(t, (.08, 0), (.13, 1), (.30, 1), (.35, 0)); q = wave(t, 26) * sh; up = key(t, (.36, 0), (.48, 1), (.70, 1), (.78, 0)); bag = key(t, (.76, 0), (.84, 1), (.90, 1), (1, 0)); ok = key(t, (.24, 0), (.34, 1)) if t < .87 else 0.0
    nod = darbe(t, .60, .65) + darbe(t, .65, .70); e = key(t, (0, 0), (.08, 1), (.92, 1), (1, 0))
    h = yol(t, (0, HR), (.10, (-.24, -.42, .95)), (.34, (-.24, -.42, .95)), (.48, (-.2, -.40, 1.27)), (.70, (-.2, -.40, 1.27)), (.84, (-.36, -.18, .74)), (.90, (-.36, -.18, .74)), (1, HR))
    h = arti(h, (.02 * q, 0, .045 * q)); turn = up * wave(key(t, (.48, 0), (.62, 1)), 1)
    p.update({"gogus": (-.06 * up + .10 * bag, .04 * bag, -.08 * up - .15 * bag), "kafa": (.12 * sh - .30 * up + .12 * nod + .22 * bag, -.08 * up, -.12 * e - .35 * bag), "kapak.p": kirp(t, .07, .37, .57, .76, .93, sure=.02),
        "sivi_a.s": max(.02, 1 - ok) if t < .87 else 1.0, "sivi_b.s": max(.02, ok) * (1 + .08 * up * wave(t, 5)), "kabarcik.s": max(.02, darbe(t, .33, .74)), "kabarcik.p": (0, 0, .05 * ((t * 8) % 1) * up), "siseler": (.12 * q, .05 * q, 0), "ot_a": (.10 * q, .08 * wave(t), 0), "dal": (.12 * q, .1 * nod, 0), "ortu": (.05 * q + .15 * up, 0, .06 * wave(t)), "canta": (.2 * bag, .12 * bag, 0), "sargi": (.2 * q, .15 * wave(t, 2), 0)})
    # Şişe çantanın içindeyken görünmez
    p["iksir.s"] = 1 - .98 * key(t, (.83, 0), (.855, 1), (.885, 1), (.91, 0))
    uzan(p, "sag", h, (.25 * q + .5 * bag, .35 * turn + .25 * q, 0), kutup=(-.8, .3, -.4)); uzan(p, "sol", yol(t, (0, HL), (.12, (.10, -.42, .84)), (.34, (.10, -.42, .84)), (.48, (.16, -.36, .84)), (.78, HL), (1, HL)), (0, 0, .5 * sh + .2 * up)); return p
def greet(t):
    """Sargılı elini sallar, başını yana eğip gözlerini kısarak güler."""
    v = key(t, (0, 0), (.24, 1), (.74, 1), (1, 0)); w = wave(t, 3.5, -.1) * key(t, (.2, 0), (.3, 1), (.7, 1), (.8, 0)); p = idle(0)
    p.update({"kalca.p": (0, 0, .015 * abs(w)), "kalca": (0, -.03 * v, 0), "gogus": (.03 * v, -.03 * w, -.06 * v), "kafa": (.08 * v, .16 * v + .03 * w, .05 * v), "kapak.p": (0, -.05 * key(t, (.3, 0), (.38, 1), (.6, 1), (.68, 0)), 0),
        "ortu": (.1 * v, 0, .1 * w), "ortu2": (.15 * v, 0, .2 * w), "dal": (.1 * w, .2 * w, 0), "siseler": (.05 * w, .05 * w, 0), "ot_a": (.1 * w, .2 * w, 0), "ot_b": (.1 * w, .15 * w, 0), "canta": (0, .08 * w, 0), "fiyonk": (0, 0, .1 * w), "sargi": (.3 * v, .8 * w, 0), "onluk": (-.05 * v, 0, .03 * w), "etek_ark": (.04 * v, 0, 0)})
    uzan(p, "sol", yol(t, (0, HL), (.24, (.40, -.24, 1.24)), (.74, (.40, -.24, 1.24)), (1, HL)) if not v else arti(yol(t, (0, HL), (.24, (.40, -.24, 1.24)), (.74, (.40, -.24, 1.24)), (1, HL)), (.05 * w, 0, 0)), (-1.35 * v, .4 * w, 0), kutup=(.8, .2, -.5)); uzan(p, "sag", arti(HR, (.02, -.01, .03), v)); return p
for n, sec, f in (("idle", 3.4, idle), ("work", 4.6, work), ("greet", 1.3, greet)): clip(arm, n, sec, bas(f, -.13))
export_rig(arm, body, "assets/models/MDL_033.glb", 9000 if FAST else 4500)
