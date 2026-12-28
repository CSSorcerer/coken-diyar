"""MDL_115 Mezarcı Nine'nin çağrıları ve eşyaları (atlas: gomu). Ön yüz -Y.
Dört ruh aynı iskelettedir, klipleri ortaktır: idle run attack hit die (skills/view_grave_folk.gd pozları dokuya yazar).
fenerci (SKL_196: kukuletalı, yüzü ışık, uzun sırıkta fener) · komsu_a (197: kasketli amca, bastonu) · komsu_b (yazmalı teyze, süpürgesi) · komsu_c (önlüklü fırıncı, oklavası). Ayakları yoktur, etekleri sise karışır.
eller (194: topraktan çıkan el, yeni ağı lastikli) · mum (191: çay tabağında mezar mumu) · tas (183: elle oyulmuş mezar taşı, papatyalı) · set (190, 187: çukurun kenarındaki toprak) · kesek · kanat (204: güvenin tek kanadı) · cay (200) · cicek (193, 206: yatanın üstünde açan papatya)."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(115)
arm_ = rig({"kok": (None, (0, 0, 0)), "etek": ("kok", (0, 0, .55)), "govde": ("kok", (0, 0, .72)), "bas": ("govde", (0, -.02, 1.24)), "kol_sol": ("govde", (.2, 0, 1.1)), "kol_sag": ("govde", (-.2, 0, 1.1)), "fener": ("kol_sag", (-.2, -.62, 1.72))})
MIST = paint("kefen", "3a5270", "86a8c0", "e4f4fa", scale=2, stroke=(2.4, 2.4, .5), bump=.4, edge=.8)
CLOAK = paint("pelerin", "1c2a48", "4c6a92", "b0d0ee", scale=2, stroke=(2.4, 2.4, .5), bump=.4, edge=.8)
PALE = paint("ten", "7a98aa", "bcd4dc", "f4fcff", scale=2.4, edge=.5, bump=.2)
CAP = paint("kasket", "2a3440", "5c6c78", "a8bcc4", scale=4, edge=.8)
KERCHIEF = paint("ortu", "5a3a52", "a06c84", "e8b8c4", scale=3, edge=.7)
APRON = paint("onluk", "8a94a0", "ccd6dc", "ffffff", scale=3, edge=.6)
WOOD = paint("agac", "2a1a12", "7a5636", "c89a68", scale=4, stroke=(2, 2, .4), edge=.8, bump=.5)
STRAW = paint("saman", "5a4420", "b08c48", "f0d890", scale=6, stroke=(3, 3, .4), edge=.8, bump=.8)
IRON = paint("demir", "12141c", "3a4050", "8c98ac", scale=4, edge=1.0)
COPPER = paint("bakir", "4a1c0c", "b05a28", "f4ac68", scale=4, edge=1.0)
SOIL = paint("toprak", "120d0b", "3a291e", "72543a", scale=4, bump=.9, edge=.7)
STONE = paint("tas", "3a3e48", "747a80", "bcc0b8", scale=2, crack=.45, bump=.6, edge=1.0, moss=.45, moss_color="5a7038")
CARVE = paint("oyma", "14161c", "2a2e34", "4a5054", scale=3, edge=.3)
SLEEVE = paint("yen", "2c2a34", "5a5664", "9c98a8", scale=3, stroke=(2, 2, .6), edge=.7, stain="4a3422")
HAND = paint("el", "6a6258", "a89c8a", "e0d8c4", scale=3, bump=.4, edge=.6, stain="4a3422")
WAX = paint("mum", "a88e58", "ecdcac", "fffbe6", scale=4, edge=.6)
CHINA = paint("tabak", "8890a0", "d4dae0", "ffffff", scale=3, crack=.3, edge=.9)
GLASS = paint("cay", "6a1c06", "c44c14", "ffb868", scale=5, edge=1.0)
RED = paint("kirmizi", "6a1010", "c42c22", "f47048", scale=5, edge=.8)
WING = paint("kanat", "8a5a20", "e8b45a", "fff4c0", scale=4, stroke=(1, 4, 1), edge=1.0, bump=.3)
EYE = paint("benek", "3a1c10", "7a4020", "c07838", scale=5, edge=.5)
PETAL = paint("yaprak", "b8b0a0", "f4efe0", "ffffff", scale=5, edge=.6)
YOLK = paint("gobek", "8a5008", "eca824", "ffe880", scale=6, edge=.7)
GREEN = paint("sap", "1c3a1c", "4c7c3c", "98c070", scale=5, edge=.7)
FACE, FLAME, CORE = light("yuz", "ffd890"), light("alev", "ffae48"), light("alev_ic", "fff0b4")
P, L = {}, {}
skirt = lambda co: {"etek": soft((.62 - co.z) / .3), "govde": 1 - soft((.62 - co.z) / .3)}

def folk(robe, head, arms, wide=1.0):
    """Ortak ruh gövdesi: yere değmeyen, ucu yırtık etek; omuz; baş; iki kol."""
    c = cloth([(.33 * wide, .10), (.25 * wide, .34), (.21 * wide, .66), (.215 * wide, .95), (.17, 1.12), (.07, 1.2)], 5, .16, robe, 14, .86)
    for v in c.data.vertices: # Ucu yırtık: aşağısı sis.
        if v.co.z < .2: a = math.atan2(v.co.y, v.co.x); v.co.z += .11 * math.sin(a * 5) + .06 * math.sin(a * 8 + 1)
    o = [bind(c, skirt)]
    return o + [bind(q, "bas") for q in head] + [bind(q, "kol_" + n) for n, q in arms]
def arm_of(s, robe, hand, thick=.062):
    n = "sol" if s > 0 else "sag"
    return [(n, tube([(V(s * .17, 0, 1.1), .07), (V(s * .26, -.06, .94), thick), (V(s * .2, -.26, .9), thick * 1.15)], robe, 6)), (n, put(orb(.045, hand, 1, 0), (s * .19, -.3, .91)))]
def held(o): return [("sag", q) for q in o]

# --- Fenerci: alayın önündeki. Kukuletasının içi boş değil: ev ışığı.
hood = [put(orb(.17, CLOAK, 2, .004, scale=(1, 1.05, 1.1)), (0, .02, 1.36)), tube([(V(0, .08, 1.48), .1), (V(0, .2, 1.44), .055), (V(0, .28, 1.33), .008)], CLOAK, 6), put(ring(.115, .028, CLOAK, 9, 4, (1, 1, 1.15)), (0, -.125, 1.35), (math.pi / 2, 0, 0))]
pole = [tube([(V(-.2, -.2, .5), .016), (V(-.2, -.32, .95), .018), (V(-.2, -.42, 1.5), .016), (V(-.2, -.52, 1.78), .014), (V(-.2, -.62, 1.78), .01)], WOOD, 5)]
lamp = [put(lathe([(.075, 0), (.078, .02), (.05, .03)], IRON, 7, 0), (-.2, -.62, 1.46)), put(lathe([(.08, 0), (.05, .05), (.012, .08)], IRON, 7, 0), (-.2, -.62, 1.63))] + [tube([(V(-.2 + math.cos(a) * .062, -.62 + math.sin(a) * .062, 1.48), .008), (V(-.2 + math.cos(a) * .062, -.62 + math.sin(a) * .062, 1.64), .008)], IRON, 3) for a in (.8, 2.4, 3.9, 5.5)]
P["fenerci"] = join(folk(CLOAK, hood, arm_of(1, CLOAK, PALE) + arm_of(-1, CLOAK, PALE) + held(pole)) + [bind(q, "fener") for q in lamp], "fenerci")
L["fenerci"] = join([bind(put(orb(.09, FACE, 1, 0, scale=(1, .5, 1.15)), (0, -.105, 1.35)), "bas"), bind(put(lathe([(.02, 0), (.045, .05), (.004, .13)], FLAME, 6, 0), (-.2, -.62, 1.49)), "fener"), bind(put(lathe([(.012, 0), (.024, .03), (.003, .08)], CORE, 5, 0), (-.2, -.65, 1.5)), "fener")], "fenerci_i")
def yuz(extra): return [put(orb(.125, PALE, 2, 0, scale=(1, .98, 1.12)), (0, -.02, 1.34)), put(orb(.026, PALE, 1, 0, scale=(1, 1.3, 1)), (0, -.15, 1.325))] + extra
def goz(): return [bind(put(orb(.017, CORE, 1, 0, scale=(1.2, .6, .8)), (s * .047, -.13, 1.36)), "bas") for s in (-1, 1)]
# Kasketli amca: bıyığı var, bastonunu artık vurmak için kullanıyor.
P["komsu_a"] = join(folk(MIST, yuz([put(lathe([(.135, 0), (.14, .05), (.1, .1), (.02, .11)], CAP, 9, .002), (0, .0, 1.40)), put(plate([(-.1, -.04), (.1, -.04), (.07, -.13), (-.07, -.13)], .018, CAP), (0, -.08, 1.405)), tube([(V(-.07, -.13, 1.285), .008), (V(0, -.155, 1.30), .02), (V(.07, -.13, 1.285), .008)], APRON, 4)]),
    arm_of(1, MIST, PALE) + arm_of(-1, MIST, PALE) + held([tube([(V(-.19, -.3, .3), .013), (V(-.19, -.3, 1.0), .016), (V(-.19, -.36, 1.08), .016), (V(-.19, -.42, 1.03), .015)], WOOD, 5)])), "komsu_a")
# Yazmalı teyze: süpürgesi.
P["komsu_b"] = join(folk(MIST, yuz([put(orb(.155, KERCHIEF, 2, .003, scale=(1, 1, 1.05)), (0, .035, 1.36)), tube([(V(0, .12, 1.3), .1), (V(0, .17, 1.14), .09), (V(0, .19, 1.0), .01)], KERCHIEF, 6), put(orb(.03, KERCHIEF, 1, 0), (0, -.115, 1.215))]),
    arm_of(1, MIST, PALE) + arm_of(-1, MIST, PALE) + held([tube([(V(-.19, -.3, .5), .014), (V(-.19, -.3, 1.5), .014)], WOOD, 5), put(lathe([(.02, .3), (.045, .24), (.05, .18), (.1, 0), (.02, .0)], STRAW, 7, .006), (-.19, -.3, 1.8), (math.pi, 0, 0), (1.3, .7, 1)), put(ring(.05, .008, RED, 7, 3, (1.3, .7, 1)), (-.19, -.3, 1.6))]), 1.12), "komsu_b")
# Fırıncı: boneli, önlüklü; oklavası hep yanındaydı.
P["komsu_c"] = join(folk(CLOAK, yuz([put(orb(.13, APRON, 2, .008, scale=(1.1, 1.1, .7)), (0, .0, 1.5)), put(lathe([(.125, 0), (.13, .06)], APRON, 9, 0), (0, -.0, 1.41))]),
    arm_of(1, CLOAK, PALE, .07) + arm_of(-1, CLOAK, PALE, .07) + held([tube([(V(-.19, -.3, .86), .014), (V(-.19, -.3, 1.0), .014)], WOOD, 5), put(lathe([(.03, 0), (.036, .02), (.036, .36), (.03, .38)], WOOD, 7, 0), (-.19, -.3, 1.0)), tube([(V(-.19, -.3, 1.38), .014), (V(-.19, -.3, 1.46), .016)], WOOD, 5)]), 1.18)
    + [bind(put(plate([(-.14, -.42), (.14, -.42), (.12, .0), (.08, .32), (-.08, .32), (-.12, .0)], .02, APRON, .006), (0, -.252, .74), (math.pi / 2 - .10, 0, 0)), "govde")], "komsu_c")
for n in "abc": L["komsu_" + n] = join(goz(), "k_i" + n)
# --- Eşyalar
def finger(a, l, tilt, x): return tube([(V(x, 0, .5), .022), (V(x + a * l * .5, -tilt * l * .4, .5 + l * .6), .02), (V(x + a * l * .7, -tilt * l, .5 + l), .008)], HAND, 5)
P["eller"] = join([tube([(V(0, .03, -.06), .062), (V(0, .01, .14), .058), (V(0, 0, .26), .07)], SLEEVE, 8), tube([(V(0, 0, .2), .04), (V(0, 0, .38), .034), (V(0, 0, .44), .05), (V(0, 0, .51), .055)], HAND, 7), finger(-.25, .15, .6, -.043), finger(-.08, .18, .5, -.015), finger(.08, .17, .55, .014), finger(.28, .14, .7, .042), tube([(V(.045, -.01, .44), .022), (V(.1, -.03, .5), .02), (V(.12, -.07, .55), .008)], HAND, 5)]
    + [put(orb(R(.04, .07), SOIL, 1, .012), (math.cos(a) * .1, math.sin(a) * .1, .01)) for a in (0, 1.3, 2.5, 3.8, 5.1)], "eller")
P["mum"] = join([lathe([(.02, 0), (.12, .01), (.17, .04), (.16, .045), (.05, .02)], CHINA, 12, 0), put(ring(.168, .008, RED, 12, 3), (0, 0, .044)), put(lathe([(.062, 0), (.055, .05), (.05, .5), (.04, .53), (.02, .52)], WAX, 9, .004), (0, 0, .02))] + [tube([(V(math.cos(a) * .045, math.sin(a) * .045, .54), .012), (V(math.cos(a) * .058, math.sin(a) * .058, h), .017), (V(math.cos(a) * .06, math.sin(a) * .06, h - .04), .006)], WAX, 4) for a, h in ((.3, .36), (2.2, .24), (4.1, .42))] + [tube([(V(0, 0, .53), .008), (V(.008, 0, .59), .006)], IRON, 3)], "mum")
L["mum"] = join([put(lathe([(.012, 0), (.038, .05), (.02, .12), (.003, .19)], FLAME, 6, 0), (0, 0, .56)), put(lathe([(.008, 0), (.022, .03), (.003, .1)], CORE, 5, 0), (0, -.02, .57))], "mum_i")
o = [put(plate([(-.36, 0), (.36, 0), (.36, .82), (.27, 1.02), (.12, 1.13), (0, 1.16), (-.12, 1.13), (-.27, 1.02), (-.36, .82)], .2, STONE, .02), (0, .1, 0), (math.pi / 2, 0, 0)), put(solid((.86, .34, .14), STONE, .012), (0, 0, .05)), put(plate([(-.27, 0), (.27, 0), (.27, .62), (.19, .78), (0, .85), (-.19, .78), (-.27, .62)], .012, STONE, .005), (0, -.105, .2), (math.pi / 2, 0, 0))]
for k, w in enumerate((.34, .4, .26)): o.append(put(solid((w, .012, .028), CARVE, 0), (0, -.122, .62 - k * .085))) # ad, tarih, "dinleniyor"
o += [put(solid((.03, .012, .1), CARVE, 0), (math.cos(a) * .065, -.122, .84 + math.sin(a) * .065), (0, math.pi / 2 - a, 0)) for a in [math.tau * k / 6 for k in range(6)]] + [put(orb(.03, CARVE, 1, 0, scale=(1, .5, 1)), (0, -.122, .84))]
P["tas"] = join(o + [put(orb(R(.05, .09), SOIL, 1, .02), (x, y, .01)) for x, y in ((-.42, -.1), (.4, -.16), (.1, -.24), (-.2, -.22), (.45, .1))], "tas")
o = []
for k in range(14): # Yığılan toprak: arkada ve solda yüksek, önü açık.
    a = math.tau * k / 14; h = .10 + .13 * max(0, math.sin(a + .4)); o.append(put(orb(1, SOIL, 1, .08, scale=(R(.19, .24), R(.27, .33), h * 1.4)), (math.cos(a) * .92, math.sin(a) * .92, h * .15), (0, 0, a)))
P["set"] = join(o + [put(orb(R(.03, .06), STONE, 1, .01), (math.cos(a) * 1.12, math.sin(a) * 1.12, .02)) for a in (.5, 2.1, 3.3, 4.9)] + [tube([(V(-.7, .72, .16), .018), (V(-.76, .8, .3), .012), (V(-.7, .86, .36), .004)], WOOD, 4)], "set")
P["kesek"] = join([orb(.09, SOIL, 1, .025, scale=(1.2, 1, .8)), tube([(V(0, 0, .04), .012), (V(.02, 0, .13), .007), (V(.06, .01, .18), .002)], GREEN, 3)], "kesek")
o = [plate([(0, -.02), (.10, -.13), (.24, -.15), (.31, -.06), (.27, .02), (.14, .035), (0, .02)], .012, WING, 0), plate([(0, .0), (.14, .03), (.21, .1), (.17, .18), (.07, .17), (0, .06)], .01, WING, 0)]
P["kanat"] = join(o + [put(lathe([(.036, 0), (.03, .008)], EYE, 7, 0), (.2, -.07, .006)), put(lathe([(.02, 0), (.016, .008)], EYE, 6, 0), (.13, .1, .005)), tube([(V(0, -.1, .012), .008), (V(0, -.03, .012), .022), (V(0, .08, .008), .018), (V(0, .17, .004), .004)], EYE, 5), tube([(V(0, -.09, .015), .005), (V(.035, -.17, .03), .002)], EYE, 3)], "kanat")
P["cay"] = join([lathe([(.02, 0), (.11, .008), (.15, .03), (.14, .034), (.05, .016)], CHINA, 11, 0), put(ring(.15, .007, RED, 11, 3), (0, 0, .032)), put(lathe([(.045, 0), (.06, .03), (.045, .1), (.058, .19), (.05, .188), (.01, .175)], GLASS, 9, 0), (0, 0, .015)), put(ring(.056, .006, CHINA, 9, 3), (0, 0, .204)), put(solid((.035, .035, .03), PETAL, 0), (.095, -.04, .045), (0, 0, .5)), put(solid((.035, .035, .03), PETAL, 0), (.1, .02, .045), (0, 0, .1)), tube([(V(-.09, -.06, .035), .008), (V(-.02, -.12, .035), .006), (V(.04, -.13, .036), .012)], IRON, 4)], "cay")
o = [tube([(V(0, 0, 0), .014), (V(.02, 0, .16), .011), (V(0, -.02, .3), .01)], GREEN, 4), put(orb(.04, YOLK, 1, 0, scale=(1, 1, .6)), (0, -.03, .325), (.5, 0, 0))]
o += [put(plate([(0, -.022), (.07, -.03), (.12, 0), (.07, .03), (0, .022)], .008, PETAL, 0), (0, -.03, .315), (.5, 0, math.tau * k / 8)) for k in range(8)] + [put(plate([(0, -.015), (.07, -.035), (.15, 0), (.07, .035), (0, .015)], .008, GREEN, 0), (.01, 0, .05), (0, -.6, a)) for a in (.4, 2.6, 4.4)]
P["cicek"] = join(o, "cicek")
UNITS = ("fenerci", "komsu_a", "komsu_b", "komsu_c")
BIG = {"eller": 1.5, "mum": 1.6, "tas": .9, "set": .55, "kesek": 1.6, "kanat": 2.4, "cay": 2.4, "cicek": 1.8}
for n, k in BIG.items(): shrink(P[n], k)
bake(list(P.values()), "gomu", 512 if FAST else 1024, 6 if FAST else 32)
for n, k in BIG.items(): shrink(P[n], 1 / k)
for n, x in L.items(): P[n] = join([P[n], x], n)

def idle(t):
    s = wave(t); look = key(t, (.2, 0), (.35, 1), (.55, 1), (.7, 0))
    return {"kok.p": (0, 0, .03 + .035 * s), "etek": (.07 * wave(t, 1, -.2), .06 * wave(t, 2, -.1), 0), "govde": (.02 * s, 0, .03 * s), "bas": (.05 - .03 * s, 0, .22 * look), "kol_sol": (.05 * s, 0, 0), "kol_sag": (.03 * wave(t, 1, -.1), 0, 0), "fener": (.12 * wave(t, 1, -.3), .10 * wave(t, 2), 0)}
def run(t): # Yürümezler; sırayla, adım adım kayarlar.
    b = wave(t, 2, -.05); s = wave(t)
    return {"kok.p": (0, 0, .05 + .03 * b), "kok": (.13, .05 * s, .05 * s), "etek": (.32 + .1 * b, .1 * wave(t, 2, -.2), 0), "govde": (.05 * b, 0, .06 * s), "bas": (-.12, 0, -.05 * s), "kol_sol": (.12 * s, 0, 0), "kol_sag": (.05 * b, 0, 0), "fener": (.25 + .15 * b, .15 * s, 0)}
def attack(t):
    v = key(t, (0, 0), (.24, -.8), (.45, 1), (.62, .7), (1, 0)); f = max(v, 0); p = idle(0)
    p.update({"kok.p": (0, -.2 * f, .04 + .05 * f), "etek": (-.3 * v, 0, 0), "govde": (.28 * v, 0, .3 * v), "bas": (.1 * v, 0, -.2 * v), "kol_sag": (-1.0 * (v < 0) * -v + .95 * f - .6 * abs(min(v, 0)), 0, .2 * v), "kol_sol": (-.7 * f, 0, .2 * f), "fener": (-.8 * v, 0, 0)})
    return p
def hit(t):
    v = key(t, (0, .4), (.2, 1), (1, 0)); p = idle(0); p.update({"kok.p": (0, .1 * v, .04), "govde": (-.25 * v, .1 * v, 0), "bas": (-.25 * v, 0, .2 * v), "etek": (.35 * v, 0, 0), "fener": (.6 * v, .3 * v, 0)}); return p
def die(t):
    """Eğilir, elini göğsüne koyar, toprağa iner: işi bitti, dinlenmeye döner."""
    k = key(t, (.1, 0), (.5, 1)); d = key(t, (.4, 0), (1, 1)); p = idle(0)
    p.update({"kok.p": (0, 0, .04 - 1.7 * d), "govde": (.35 * k, 0, 0), "bas": (.4 * k, 0, 0), "kol_sol": (-.5 * k, 0, -.5 * k), "etek.s": (1 + .3 * d, 1 + .3 * d, 1 - .3 * d), "fener": (.3 * k, 0, 0)}); return p
for n, sec, f in (("idle", 2.6, idle), ("run", 1.0, run), ("attack", .45, attack), ("hit", .3, hit), ("die", .9, die)): clip(arm_, n, sec, f)
total = 0
for n in UNITS:
    P[n].parent = arm_; m = P[n].modifiers.new("iskelet", 'ARMATURE'); m.object = arm_
    assert not [v for v in P[n].data.vertices if not v.groups], n
for n, o in P.items(): tris = sum(len(p.vertices) - 2 for p in o.data.polygons); total += tris; print(n, tris, end=" ")
assert total <= 5000, total
for o in bpy.context.scene.objects: o.select_set(o == arm_ or o in P.values())
bpy.context.scene.render.fps = FPS
bpy.ops.export_scene.gltf(filepath=str(ROOT / "assets/models/MDL_115.glb"), export_format='GLB', export_yup=True, use_selection=True, export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_optimize_animation_size=True, export_skins=True, export_influence_nb=4, export_tangents=True, export_vertex_color='NONE', export_attributes=False)
print("\nassets/models/MDL_115.glb", total)
