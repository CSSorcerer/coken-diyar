"""Simge tarifleri. Yeni simge = ITEMS / SKILLS / SIGNS içine birkaç satır; tarifi olmayan eşya ve yetenek yuvasına/ağacına göre kendiliğinden çizilir (auto_item, auto_skill).
Kullanım: python3 tools/arayuz/simgeler.py [ad ...]  -> build/arayuz/<ad>.png (değişmeyen simge yeniden çekilmez)."""
import hashlib, inspect, json, math, pathlib, random, sys
import parca3b as p
from parca3b import *
import simge_ek, simge_tavuk, simge_sovalye, simge_nine, simge_saatci, simge_zorluk, simge_final

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "build/arayuz"
H = math.pi / 2

# ---------- Eşya kalıpları (malzeme değişince yeni eşya olur)
def coat(cloth="bez", trim="deri", hood=False, button="pirinc", long=True):
    b = -1.45 if long else -.75
    o = [shape([(-.42, .9), (.42, .9), (.72, .62), (.66, .1), (.78, b), (.3, b - .08), (0, b), (-.3, b - .08), (-.78, b), (-.66, .1), (-.72, .62)], M(cloth), .55, .2, wrinkle=.05)]
    for s in (-1, 1): # Kol: omuzdan sarkar.
        o.append(shape([(s * .5, .84), (s * .92, .58), (s * 1.06, -.35), (s * .98, -.62), (s * .74, -.6), (s * .7, -.1), (s * .58, .3)], M(cloth), .4, .15, pos=(0, -.06, 0), wrinkle=.03))
        o.append(shape([(s * .7, -.44), (s * 1.07, -.42), (s * 1.02, -.66), (s * .72, -.64)], M(trim), .46, .08, pos=(0, -.06, 0)))
    o.append(put(tube([(Vector((0, -.3, .8)), .03), (Vector((.04, -.33, .1)), .03), (Vector((0, -.31, b + .05)), .03)], M(trim), 6), scale=(1, 1, 1)))
    if hood: o += [shape([(-.5, .78), (-.46, 1.25), (0, 1.62), (.46, 1.25), (.5, .78), (0, .62)], M(cloth), .5, .2, wrinkle=.04), shape([(-.3, .82), (-.27, 1.16), (0, 1.36), (.27, 1.16), (.3, .82), (0, .72)], M("murekkep"), .1, .04, pos=(0, -.25, 0))]
    else: o += [shape([(-.4, .98), (0, .62), (.4, .98), (.52, .74), (.12, .34), (0, .46), (-.12, .34), (-.52, .74)], M(trim), .12, .04, smooth=False, pos=(0, -.28, 0))]
    return o + rivets([(.13, z) for z in (.3, -.02, -.34, -.66)], button, .055, -.32)

def boots(mat="deri", sole="deri_koyu", cuff=None, lace="ip", extra=lambda: []):
    o = []
    for x, y, s in ((-.42, .3, 1), (.3, -.25, 1)):
        o += [shape([(-.3, .85), (.22, .88), (.2, .1), (.62, -.2), (.8, -.42), (.74, -.6), (-.34, -.6), (-.36, -.1)], M(mat), .5, .18, pos=(x, y, 0), wrinkle=.02),
            shape([(-.38, -.52), (.8, -.52), (.84, -.66), (.2, -.68), (.1, -.6), (-.06, -.6), (-.1, -.74), (-.4, -.74)], M(sole), .56, .05, smooth=False, pos=(x, y, 0)),
            shape([(-.35, .72), (.27, .75), (.28, .95), (-.35, .93)], M(cuff or sole), .56, .08, pos=(x, y, 0))]
        for k in range(4): o.append(put(tube([(Vector((.06 + k * .06, -.25, .5 - k * .2)), .025), (Vector((.26 + k * .08, -.2, .56 - k * .2)), .025)], M(lace), 5), (x, y, 0)))
        o.append(put(ring(.07, .02, M(lace)), (x + .16, y - .28, .62)))
    return o + extra()

def gloves(mat="deri", cuff="bez", extra=lambda: []):
    o = []
    for s, x, y, a in ((1, -.38, .25, .18), (-1, .4, -.15, -.2)):
        hand = [shape([(-.32, -.1), (-.34, .35), (-.2, .48), (.24, .48), (.34, .3), (.3, -.1)], M(mat), .34, .14), shape([(-.36, -.62), (-.3, -.05), (.3, -.05), (.38, -.6), (0, -.68)], M(cuff), .42, .12, wrinkle=.02)]
        for k in range(4): hand.append(tube([(Vector((-.24 + k * .16, 0, .4)), .095), (Vector((-.27 + k * .18, -.02, .66 + (.08 if k in (1, 2) else 0))), .092), (Vector((-.28 + k * .185, -.05, .84 + (.1 if k in (1, 2) else 0))), .07), (Vector((-.28 + k * .185, -.05, .9 + (.1 if k in (1, 2) else 0))), .02)], M(mat), 8))
        hand.append(tube([(Vector((.24, -.02, .05)), .11), (Vector((.46, -.05, .25)), .1), (Vector((.55, -.07, .43)), .07), (Vector((.56, -.07, .49)), .02)], M(mat), 8)); hand += stitches((-.24, .02), (.2, .02), 5, "ip", -.2)
        for q in hand: put(q, (0, 0, 0), scale=(s, 1, 1)); put(q, (x, y, 0), (0, a, 0))
        o += hand
    return o + extra()

def cap(mat="kizil", visor="deri_koyu", badge="pirinc", extra=lambda: []):
    crown = put(orb(.78, M(mat), 4, .03), (0, 0, .12), (.1, .06, 0), (1.05, 1, .55)); band = put(lathe([(.74, -.12), (.76, .1), (.7, .12)], M(visor), 28, 0), (0, 0, -.02))
    peak = shape([(-.66, 0), (-.5, -.36), (0, -.5), (.5, -.36), (.66, 0), (0, -.1)], M(visor), .09, .035); peak.data.transform(Matrix.Rotation(1.15, 4, 'X')); put(peak, (0, -.6, -.12))
    return [crown, band, peak, put(orb(.09, M(mat), 2, 0), (0, 0, .56)), put(lathe([(.17, 0), (.19, .04), (.15, .07), (.02, .07)], M(badge), 16, 0), (0, -.76, .1), (H, 0, 0))] + extra()

def belt(mat="deri", buckle="pirinc", extra=lambda: []):
    n = 30
    pts = [(Vector((math.cos(a) * .95, math.sin(a) * .5, 0)), .01) for a in [math.tau * k / n for k in range(n + 1)]]
    bm = bmesh.new(); rings = []
    for v, _ in pts[:-1]:
        d = v.normalized() * .05; rings.append([bm.verts.new(v + Vector((0, 0, z)) + d * q) for z, q in ((-.17, -1), (-.17, 1), (.17, 1), (.17, -1))])
    for a, b in zip(rings, rings[1:] + rings[:1]):
        for k in range(4): bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
    o = [make(bm, M(mat), .01), put(ring(.22, .045, M(buckle), n=4, start=math.pi / 4, sides=6), (0, -.56, 0), scale=(1.15, 1, 1)), put(tube([(Vector((-.2, -.6, 0)), .03), (Vector((.18, -.6, 0)), .025)], M(buckle), 6))]
    for k in range(-3, 4):
        if k: a = -H + k * .3; o.append(put(orb(.035, M(buckle), 2, 0), (math.cos(a) * 1.0, math.sin(a) * .55, 0)))
    return o + [put(block((.13, .14, .4), M("deri_koyu"), .005, 0, .02), (.42, -.5, 0), (0, 0, .25))] + extra()

def finger_ring(band="pirinc", top=lambda: []):
    return [put(ring(.42, .075, M(band), rot=(0, 0, 0), sides=10), (0, 0, -.18), (.95, .1, 0)), put(lathe([(.12, -.06), (.22, .02), (.27, .1), (.22, .12)], M(band), 14, 0), (0, -.02, .2), (.5, 0, 0))] + top()

def amulet(body, string="ip"):
    return [cord([(-.06, 0, .12), (-.42, .05, .36), (-.36, .1, .66), (0, .12, .8), (.36, .1, .66), (.42, .05, .36), (.06, 0, .12)], M(string), .035), put(ring(.08, .025, M("pirinc")), (0, 0, .12))] + body

def staff(head, wood="agac", grip="deri", L=4.2):
    """Uzun silah: gövde, sargı, uç demiri. head(): tepeye takılan parça (z=1.4 dolayı)."""
    o = [cord([(.04 * math.sin(k * 1.3), 0, -2.0 + k * L / 12) for k in range(11)], M(wood), .13, 10), put(lathe([(.02, -.3), (.14, 0), (.17, .26), (.14, .28)], M("demir"), 10, 0), (0, 0, -2.05))] + [put(orb(.15, M(wood), 2, .03), (0, 0, z), scale=(1, 1, .8)) for z in (-1.3, .75)]
    o += [put(ring(.145, .045, M(grip), rot=(0, .25, 0), n=14), (0, 0, -.6 + k * .085)) for k in range(12)]
    return o + head()

def shield(face="agac", rim="demir", mark=lambda: [], round_=True):
    if round_: o = [put(lathe([(.02, .22), (.4, .2), (.75, .1), (.9, 0), (.86, -.06), (.02, -.06)][::-1], M(face), 28, .012), rot=(H, 0, 0)), ring(.88, .075, M(rim)), put(lathe([(.02, .2), (.16, .15), (.22, 0)][::-1], M(rim), 14, 0), (0, -.17, 0), (H, 0, 0))]; o += rivets([(math.cos(a) * .88, math.sin(a) * .88) for a in [math.tau * k / 8 for k in range(8)]], "celik", .055, -.08)
    else:
        o = [put(block((.42, .16, 1.75), M(face), .02, 2, .025), (-.45 + k * .45, .01 * k, .03 * (k % 2))) for k in range(3)] + [put(block((1.5, .14, .2), M(rim), .01, 1, .02), (0, -.1, z)) for z in (.62, -.62)] + rivets([(x, z) for x in (-.6, 0, .6) for z in (.62, -.62)], "celik", .055, -.19)
    return o + mark()

def blade(guard="pirinc", steel="celik", grip="deri", L=1.9):
    return [shape([(-.17, -.5), (-.15, L - .4), (0, L), (.15, L - .4), (.17, -.5)], M(steel), .14, .06, smooth=False), put(tube([(Vector((-.45, 0, -.55)), .05), (Vector((0, 0, -.5)), .085), (Vector((.45, 0, -.55)), .05)], M(guard), 8)), tube([(Vector((0, 0, -.55)), .075), (Vector((0, 0, -1.3)), .08)], M(grip), 8), put(orb(.13, M(guard), 3, 0), (0, 0, -1.4))] + [put(ring(.085, .02, M("ip"), rot=(0, .3, 0), n=10), (0, 0, -.68 - k * .1)) for k in range(6)]

def axe(steel="celik"): return lambda: [shape([(-.1, 1.0), (.3, 1.0), (.75, .72), (.86, 1.3), (.75, 1.85), (.3, 1.58), (-.1, 1.58)], M(steel), .2, .07, smooth=False), put(lathe([(.14, 0), (.16, .5)], M("demir"), 10, 0), (0, 0, 1.05))]
def hammer(steel="demir"): return lambda: [put(block((1.0, .5, .55), M(steel), .02, 2, .06), (0, 0, 1.45)), put(block((.16, .56, .62), M("pirinc"), .0, 0, .03), (-.3, 0, 1.45)), put(block((.16, .56, .62), M("pirinc"), .0, 0, .03), (.3, 0, 1.45))]
def shovel(): return [shape([(-.4, 1.3), (-.44, .75), (-.3, .32), (0, .05), (.3, .32), (.44, .75), (.4, 1.3)], M("demir"), .12, .05, pos=(0, -.06, 1.0)), put(tube([(Vector((0, -.05, 1.0)), .1), (Vector((0, -.12, 1.7)), .05)], M("demir"), 8)), shape([(-.3, .2), (.3, .2), (0, -.12)], M("yesil"), .03, .01, pos=(.1, -.14, 1.45), scale=.5)]
def hook_lantern(color="ffc04a", metal="demir", wood="agac"): return lambda: [cord([(0, 0, 1.4), (.02, 0, 1.85), (.2, 0, 2.1), (.44, 0, 2.02), (.46, 0, 1.86)], M(wood), .115, 9)] + lantern((.46, -.02, .86), 1.15, color, metal)

def gem(kind="cam_k"):
    """Değerli taş (yuvalara takılır)."""
    return [make_gem(kind)]
def make_gem(kind):
    o = lathe([(.02, -.5), (.46, .08), (.34, .3), (.02, .32)], M(kind), 8, 0); return put(o, rot=(.35, 0, .2))
def rune(kind="mavi", mark=0):
    """Rün: mühürlü taş pul, üstünde ışıyan yol işareti."""
    marks = [[(0, .28), (0, -.28)], [(-.18, .22), (.18, 0), (-.18, -.22)], [(-.2, -.2), (0, .24), (.2, -.2)], [(-.2, .2), (.2, -.2), (.2, .2)], [(0, .28), (0, -.05), (-.2, -.26)], [(-.2, 0), (0, .26), (.2, 0), (0, -.26), (-.2, 0)]]
    return [shape([(-.36, .42), (.3, .48), (.42, -.3), (.1, -.52), (-.4, -.4)], M("tas"), .22, .07, wrinkle=.02), cord([(x, -.13, z) for x, z in marks[mark % len(marks)]], glow({"mavi": "6cc4ff", "kizil": "ff7a4a", "yesil": "6cf0a0", "mor": "c08aff", "altin": "ffd36b"}.get(kind, "ffd36b"), 2.6), .035)]

def envelope(seal="mum"):
    return [block((1.0, .1, .7), M("kagit"), .006, 1, .02), cord([(-.48, -.06, .33), (0, -.07, -.05), (.48, -.06, .33)], M("ip"), .014), put(lathe([(.17, 0), (.2, .04), (.16, .08), (.12, .05), (.02, .05)], M(seal), 16, .012), (0, -.06, -.04), (H, 0, 0))]
def eye(iris="d99a2a", white="beyaz", r=.27):
    return [put(orb(r, M(white), 4, 0), (0, -.1, .36)), put(orb(r * .62, glow(iris, 1.0), 3, 0), (-.03, -.1 - r * .5, .37)), put(orb(r * .34, M("murekkep"), 3, 0), (-.035, -.1 - r * .93, .375)), put(orb(r * .13, glow("ffffff", 3), 2, 0), (-.1, -.1 - r * 1.15, .45))]
def patches(): return [shape([(-.2, -.18), (.2, -.2), (.18, .18), (-.18, .2)], M(m), .05, .015, smooth=False, pos=(x, -.33, z), rot=(0, a, 0)) for x, z, a, m in ((-.36, -.2, .2, "mavi"), (.38, -.42, -.3, "hardal"), (-.3, .42, -.1, "kizil"))] + stitches((-.6, -.05), (-.14, -.02), 6, "ip", -.4) + stitches((.16, -.24), (.6, -.3), 6, "ip", -.4)
def pocket_watch(at, s=1.0): return [put(lathe([(.3, 0), (.33, .06), (.29, .1)], M("altin"), 24, 0), at, (H, 0, 0), s), put(lathe([(.27, .09), (.02, .1)][::1], M("beyaz"), 24, 0), at, (H, 0, 0), s), put(tube([(Vector((0, -.13, 0)), .022), (Vector((.04, -.13, .2)), .012)], M("murekkep"), 5), at, scale=s), put(tube([(Vector((0, -.13, 0)), .022), (Vector((-.13, -.13, .05)), .012)], M("murekkep"), 5), at, scale=s), put(ring(.07, .025, M("altin")), (at[0], at[1] - .03, at[2] + .4 * s), scale=s)]
def moon(at, s=1.0): return [shape([(.0, .2), (-.16, .1), (-.18, -.08), (-.04, -.2), (.12, -.16), (-.02, -.06), (-.02, .08), (.1, .16)], M("beyaz"), .06, .02, pos=at, scale=s)]

ITEMS = {
    "ITM_001": lambda: amulet([put(lathe([(.36, -.05), (.4, 0), (.36, .05), (.28, .03), (.02, .06)], M("pirinc"), 22, .008), (0, 0, -.3), (H, 0, 0)), put(orb(.13, glow("ffb03a", 1.6), 3, 0), (0, -.07, -.3)), ring(.24, .022, M("murekkep"), (0, -.05, -.3))]),
    "ITM_002": lambda: finger_ring("demir", lambda: eye("3f7ac8")),
    "ITM_003": lambda: coat("hardal", "deri", hood=True),
    "ITM_004": lambda: [shape([(-.3, .85), (-.1, .5), (.1, .5), (.3, .85), (.62, .7), (.56, .2), (.66, -.7), (0, -.82), (-.66, -.7), (-.56, .2), (-.62, .7)], M("deri"), .55, .2, wrinkle=.04)] + [put(tube([(Vector((0, -.29, .5)), .025), (Vector((0, -.3, -.76)), .025)], M("deri_koyu"), 5))] + patches() + rivets([(.1, z) for z in (.3, 0, -.3, -.6)], "kemik", .055, -.31),
    "ITM_005": lambda: boots("deri", "deri_koyu", lace="kizil"),
    "ITM_006": lambda: [put(q, rot=(.75, 0, 0)) for x, y, a in ((-.4, .35, .1), (.35, -.3, -.12)) for q in ([put(orb(.5, M("bez"), 3, .02), (x, y + .1, -.12), (0, 0, a), (.85, 1.7, .3)), put(orb(.46, M("kizil"), 4, .02), (x, y - .22, .06), (.25, 0, a), (.95, 1.1, .62)), put(orb(.17, M("beyaz"), 3, .05, 9), (x, y - .52, .36))])],
    "ITM_007": lambda: finger_ring("celik", lambda: [put(lathe([(r, y), (r * .98, y + .05), (.01, y + .06)], m, 24, 0), (0, -.02, .34), (H * .9, 0, 0)) for r, y, m in ((.34, 0, M("mavi")), (.23, .045, M("beyaz")), (.15, .07, glow("58b4ff", .8)), (.075, .095, M("murekkep")))]),
    "ITM_008": lambda: amulet([shape([(x, z) for x, z in [(-.42 + .12 * k, .42 - (.05 if k % 2 else 0)) for k in range(8)] + [(.42 - (.05 if k % 2 else 0), .42 - .12 * k) for k in range(8)] + [(.42 - .12 * k, -.42 + (.05 if k % 2 else 0)) for k in range(8)] + [(-.42 + (.05 if k % 2 else 0), -.42 + .12 * k) for k in range(8)]], M("kagit"), .05, .01, smooth=False, pos=(0, 0, -.36), rot=(0, .1, 0)), shape([(-.2, -.22), (-.2, .05), (0, .26), (.2, .05), (.2, -.22)], M("yesil"), .03, .01, smooth=False, pos=(0, -.04, -.36), rot=(0, .1, 0)), put(orb(.055, glow("ffc04a", 1.8), 2, 0), (0, -.08, -.38))]),
    "ITM_009": lambda: staff(hook_lantern()),
    "ITM_010": lambda: shield("agac", "demir", lambda: [put(lathe([(.24, 0), (.27, .05), (.22, .1), (.16, .06), (.02, .06)], M("mum"), 18, .015), (0, -.18, 0), (H, 0, 0)), cord([(-.62, -.13, .9), (0, -.2, 0), (.62, -.13, -.9)], M("ip"), .03), cord([(.62, -.13, .9), (0, -.2, 0), (-.62, -.13, -.9)], M("ip"), .03)], round_=False),
    "ITM_011": lambda: cap("kizil"),
    "ITM_012": lambda: gloves("deri", "bez"),
    "ITM_013": lambda: belt("deri", "pirinc", lambda: [put(block((.34, .2, .36), M("deri_koyu"), .01, 1, .05), (-.52, -.5, -.05), (0, 0, -.5))]),
    "ITM_014": lambda: staff(lambda: hook_lantern("ff6a3a", "altin")() + parcel((-.12, -.12, 1.0), (.62, .5, .52), (0, .12, .2), "kagit", "kizil"), "deri_koyu", "kizil"),
    "ITM_015": lambda: staff(shovel, "agac", "yesil"),
    "ITM_016": lambda: [shape([(-.32, 1.1), (.32, 1.1), (.75, .4), (1.02, -1.5), (.55, -1.62), (.2, -1.5), (-.2, -1.65), (-.6, -1.5), (-1.02, -1.58), (-.75, .4)], M("kizil"), .5, .2, wrinkle=.07), shape([(-.5, .8), (-.46, 1.3), (0, 1.7), (.46, 1.3), (.5, .8), (0, .6)], M("kizil"), .6, .22, wrinkle=.04), shape([(-.3, .84), (-.27, 1.2), (0, 1.42), (.27, 1.2), (.3, .84), (0, .74)], M("murekkep"), .1, .04, pos=(0, -.31, 0)), put(lathe([(.15, 0), (.18, .05), (.13, .09), (.02, .08)], M("altin"), 14, 0), (0, -.3, .62), (H, 0, 0))] + [put(orb(.055, glow("9fd0ea", .75), 3, 0), (x, -.32, z), scale=(1, .7, 1.35)) for x, z in ((-.4, .1), (.3, -.3), (-.15, -.7), (.5, -1.0), (-.6, -1.1), (.1, .2))],
    "ITM_017": lambda: boots("deri", "altin", "altin", "altin", lambda: wing((-.55, .1, .35), 1.0, "beyaz", -1) + wing((.62, -.5, .4), .7, "beyaz", 1) + pocket_watch((-.1, -.72, -.32), .95)),
    "ITM_018": lambda: finger_ring("altin", lambda: eye("ffb020", "cam_s", .3) + [put(ring(.33, .05, M("altin"), arc=.5, start=a), (0, -.12, .36)) for a in (.2, .2 + math.pi)] + [put(tube([(Vector((math.cos(a) * .33, -.12, .36 + math.sin(a) * .33)), .035), (Vector((math.cos(a) * .52, -.12, .36 + math.sin(a) * .52)), .004)], M("altin"), 5)) for a in [math.tau * k / 8 for k in range(8)]]),
    "ITM_019": lambda: amulet([put(q, (0, 0, -.3), (0, -.12, 0), .95) for q in envelope()] + [cord([(-.3, -.12, -.52), (.1, -.13, -.62), (.32, -.12, -.5)], M("mum"), .02)], "altin"),
    "ITM_020": lambda: cap("gece", "murekkep", "celik", lambda: moon((.0, -.86, .1), .7)),
    "ITM_021": lambda: gloves("gece", "murekkep", lambda: moon((-.38, .02, .15), .8) + moon((.42, -.36, .15), .8)),
    "ITM_022": lambda: belt("gece", "celik", lambda: moon((0, -.64, 0), .8)),
}
CLOTH = ["bez", "deri", "gece", "kizil", "yesil", "gri", "hardal", "mor"]; METAL = ["demir", "celik", "pirinc", "altin"]
def auto_item(data, seed):
    """Tarifi yazılmamış eşya: yuvasının kalıbı, kimliğinden seçilen malzeme. Veride `simge` ipucu varsa ona uyar (simge_ek.py)."""
    hinted = simge_ek.by_hint(data, seed, sys.modules[__name__])
    if hinted: return hinted
    r = random.Random(seed); c, c2, m = r.choice(CLOTH), r.choice(["deri", "deri_koyu", "bez"]), r.choice(METAL); slot = data.get("yuva", "")
    jewel = r.choice(["cam_k", "cam_m", "cam_y", "cam_s"]); tall = data["boyut"][1] >= 3
    return {"silah": lambda: r.choice([lambda: staff(hook_lantern("ffc04a", m)), lambda: staff(axe(r.choice(METAL))), lambda: staff(hammer(m)), lambda: staff(shovel), lambda: blade(m)])(), "yan_el": lambda: shield(r.choice(["agac", "deri", "demir"]), m, round_=r.random() < .7),
        "baslik": lambda: cap(c, c2, m), "zirh": lambda: coat(c, c2, r.random() < .5, m, tall), "eldiven": lambda: gloves(c, c2), "kemer": lambda: belt(c if c != "bez" else "deri", m), "ayakkabi": lambda: boots(r.choice(["deri", "deri_koyu", "gri", "yesil"]), c2, None, r.choice(["ip", "kizil", "altin"])),
        "yuzuk": lambda: finger_ring(m, lambda: [put(q, (0, -.05, .36), scale=.55) for q in gem(jewel)]), "muska": lambda: amulet([put(q, (0, 0, -.28), scale=.85) for q in gem(jewel)] + [ring(.42, .03, M(m), (0, .02, -.28))]),
        "tas": lambda: gem(jewel), "run": lambda: rune(r.choice(["mavi", "kizil", "yesil", "mor", "altin"]), seed)}.get(slot, lambda: parcel())()

# ---------- Yetenekler: (arka ışık, arka karanlık, parçalar)
def rays(n=12, r0=.55, r1=1.3, color="ffd36b", at=(0, .3, 0), w=.05):
    return [tube([(Vector((at[0] + math.cos(a) * r0, at[1], at[2] + math.sin(a) * r0)), w), (Vector((at[0] + math.cos(a) * r, at[1], at[2] + math.sin(a) * r)), .005)], glow(color, 1.6), 5) for a, r in [(math.tau * k / n, r1 if k % 2 else r1 * .72) for k in range(n)]]
def streaks(pts, color="ffe0a0"): return [tube([(Vector(a), .008), ((Vector(a) + Vector(b)) / 2, .04), (Vector(b), .008)], glow(color, .9), 5) for a, b in pts]
def flames(pts): return [shape([(0, .75), (.2, .3), (.26, 0), (0, -.2), (-.26, 0), (-.14, .28)], glow(c, 1.0), .12, .05, pos=(x, y, z), scale=s) for x, y, z, s, c in pts]
def one_boot(mat="deri", sole="deri_koyu"):
    return [shape([(-.3, .85), (.22, .88), (.2, .1), (.62, -.2), (.8, -.42), (.74, -.6), (-.34, -.6), (-.36, -.1)], M(mat), .5, .18, wrinkle=.02), shape([(-.38, -.52), (.8, -.52), (.84, -.66), (.2, -.68), (.1, -.6), (-.06, -.6), (-.1, -.74), (-.4, -.74)], M(sole), .56, .05, smooth=False), shape([(-.35, .72), (.27, .75), (.28, .95), (-.35, .93)], M("kizil"), .56, .08)] + [tube([(Vector((.04 + k * .06, -.27, .5 - k * .2)), .028), (Vector((.26 + k * .08, -.22, .56 - k * .2)), .028)], M("ip"), 5) for k in range(4)]
FEN, TES, YOL = ("a8641c", "160c18"), ("8a3a24", "1a0a10"), ("2c6a78", "080f1c")
SKILLS = {
    "SKL_001": (TES, lambda: parcel((.2, 0, .12), (1.0, .75, .75), (.2, .5, .35)) + streaks([((-1.25, .2, -.75), (-.35, .2, -.2)), ((-1.2, .2, -.3), (-.45, .2, .1)), ((-.8, .2, -1.05), (-.1, .2, -.5))])),
    "SKL_002": (YOL, lambda: [put(q, (.35, 0, .2), (0, -.35, 0), .85) for q in one_boot()] + flames([(-.95, .1, -.75, .75, "ff7a2e"), (-.55, 0, -.75, .95, "ffb03a"), (-.12, -.1, -.78, .7, "ff7a2e"), (-.62, -.12, -.78, .55, "fff0a0")])),
    "SKL_019": (FEN, lambda: lantern((0, -.2, -.45), 1.7) + rays(16, .75, 1.55)),
    "SKL_020": (FEN, lambda: [shape([(-.16, -.7), (-.2, .5), (0, 1.25), (.2, .5), (.16, -.7), (0, -.95)], glow("ffe9a0", 1.5), .22, .1, smooth=False, rot=(0, .6, 0)), shape([(-.06, -.5), (-.07, .5), (0, .95), (.07, .5), (.06, -.5)], glow("ffffff", 3), .28, .04, smooth=False, rot=(0, .6, 0))] + [put(q, (-.45, -.1, -.95), scale=.9) for q in lantern()] + rays(8, .2, .7, "ffb03a", (.7, .1, 1.0), .03)),
    "SKL_021": (FEN, lambda: [cord([(-1.2, 0, -.9), (-.2, 0, -.1), (.5, 0, .75), (.8, 0, .8), (.85, 0, .6)], M("agac"), .075, 8)] + lantern((.85, -.05, -.12), .85) + [put(ring(R, .022, glow("ffc860", 1.2), arc=.42, start=2.2), (.85, .2, .1)) for R in (.75, 1.1, 1.45)]),
    "SKL_022": (TES, lambda: [block((1.35, 1.0, 1.05), M("agac"), .015, 3, .03)] + [put(block((1.42, 1.07, .16), M("demir"), .008, 0, .02), (0, 0, z)) for z in (-.36, .36)] + [put(block((.16, 1.07, 1.12), M("demir"), .008, 0, .02), (x, 0, 0)) for x in (-.5, .5)] + rivets([(x, z) for x in (-.5, .5) for z in (-.36, .36)], "celik", .07, -.56) + [put(lathe([(.17, 0), (.2, .05), (.15, .09), (.02, .06)], M("mum"), 16, .012), (0, -.52, 0), (H, 0, 0))] + streaks([((-.85, .3, -.95), (-.3, .3, -.8)), ((.3, .3, -.8), (.9, .3, -.95))], "c8a070")),
    "SKL_023": (TES, lambda: parcel((-.4, .3, .35), (.85, .65, .65), (.1, -.25, .3)) + parcel((.35, -.35, -.3), (.95, .7, .7), (.1, .2, -.25))),
    "SKL_024": (YOL, lambda: one_boot("deri", "pirinc") + wing((-.3, -.32, .3), 1.35, "beyaz", -1) + streaks([((-1.3, .3, -.5), (-.5, .3, -.5)), ((-1.1, .3, -.2), (-.5, .3, -.2))], "a8e8f0")),
    "SKL_025": (YOL, lambda: [shape([(-.32, 1.1), (.05, 1.25), (.4, 1.05), (.45, .5), (.28, .05), (.32, -.6), (.2, -1.0), (-.1, -1.08), (-.34, -.85), (-.3, -.1), (-.45, .5)], M("deri"), .3, .1, rot=(0, .25, 0)), shape([(-.3, -.42), (-.31, -.8), (-.08, -1.0), (.18, -.92), (.28, -.6), (.26, -.38)], M("deri_koyu"), .2, .05, pos=(0, -.14, 0), rot=(0, .25, 0))] + [put(orb(.075, M("celik"), 2, 0), (x, -.19, z), scale=(1, .8, 1)) for x, z in [(math.cos(.25) * a + math.sin(.25) * b, -math.sin(.25) * a + math.cos(.25) * b) for a, b in ((-.25, .8), (.05, .95), (.25, .75), (-.28, .5), (.02, .6), (.28, .42), (-.12, .28), (.14, .2), (-.12, -.55), (.1, -.55), (0, -.8))]]),
}
SKILLS.update(simge_ek.skills(sys.modules[__name__])); SKILLS.update(simge_tavuk.skills(sys.modules[__name__])); ITEMS.update(simge_tavuk.items(sys.modules[__name__]))
SKILLS.update(simge_sovalye.skills(sys.modules[__name__])); ITEMS.update(simge_sovalye.items(sys.modules[__name__]))
SKILLS.update(simge_nine.skills(sys.modules[__name__])); ITEMS.update(simge_nine.items(sys.modules[__name__]))
SKILLS.update(simge_saatci.skills(sys.modules[__name__])); ITEMS.update(simge_saatci.items(sys.modules[__name__]))
ITEMS.update(simge_zorluk.items(sys.modules[__name__]))
ITEMS.update(simge_final.items(sys.modules[__name__]))
STAT_ART = {"hasar": lambda: [put(q, (0, 0, -.1), (0, .7, 0), .8) for q in blade()], "can": lambda: SIGNS["canlilik"][2](), "mana": lambda: SIGNS["enerji"][2](), "hiz": lambda: one_boot() + wing((-.3, -.32, .3), 1.2, "beyaz", -1), "savunma": lambda: shield("agac"), "sans": lambda: finger_ring("altin", lambda: eye()), "alan": lambda: lantern((0, 0, -.4), 1.4) + rays(10, .7, 1.4), "bekleme": lambda: pocket_watch((0, 0, 0), 2.6), "yansitma": lambda: shield("demir", "celik")}
def auto_skill(data, seed):
    """Tarifi yazılmamış yetenek: ağacın arka ışığı + stat ya da davranışa göre nesne."""
    back = {"fener": FEN, "teslimat": TES, "yol": YOL}.get(data.get("agac"), ("5a3a7a", "0e0a18")); act = data.get("davranis", ""); r = random.Random(seed)
    if data.get("tur") == "pasif": return back, STAT_ART.get(data.get("stat"), r.choice(list(STAT_ART.values())))
    base = {"koli": lambda: parcel((0, 0, 0), (1.1, .8, .8), (.2, r.uniform(-.5, .5), .3)), "iz": lambda: one_boot()}.get(act, {"fener": lambda: lantern((0, -.2, -.45), 1.6, r.choice(["ffc04a", "ff8a3a", "fff0b0"])), "teslimat": lambda: parcel((0, 0, 0), (1.1, .8, .8), (.2, r.uniform(-.5, .5), .3)), "yol": lambda: one_boot()}.get(data.get("agac"), lambda: rune("mor", seed)))
    return back, lambda: base() + r.choice([lambda: rays(12, .85, 1.5), lambda: flames([(-.8, .4, -.8, .9, "ff7a2e"), (.8, .4, -.8, .8, "ffb03a")]), lambda: streaks([((-1.3, .3, -.4), (-.5, .3, .1)), ((-1.2, .3, -.8), (-.4, .3, -.3))])])()

# ---------- İşaretler: (genişlik, yükseklik, parçalar)
def flask(glass, neck="mantar"): return [put(lathe([(.1, -.62), (.42, -.6), (.52, -.3), (.42, .05), (.17, .28), (.15, .5), (.2, .52), (.2, .58), (.12, .6)], M(glass), 24, .004)), put(lathe([(.13, .56), (.15, .8), (.1, .82)], M("ekmek"), 12, .01)), ring(.17, .035, M("ip"), (0, 0, .34), (0, 0, 0)), put(shape([(-.13, -.15), (.13, -.15), (.13, .12), (0, .2), (-.13, .12)], M("kagit"), .04, .012, smooth=False), (.24, -.3, .1), (0, .3, .2)), put(tube([(Vector((-.3, -.38, -.35)), .035), (Vector((-.36, -.3, -.1)), .03), (Vector((-.26, -.24, .06)), .01)], glow("ffffff", .9), 6))]
def paper_roll(mark): return [put(q, rot=(0, -.6, 0)) for q in [put(lathe([(.02, -.75), (.26, -.75), (.24, 0), (.26, .75), (.02, .75)], M("kagit"), 18, .01))] + [put(lathe([(.02, z - .06), (.3, z - .06), (.3, z + .06), (.02, z + .06)], M("agac"), 14, 0)) for z in (-.76, .76)] + [put(lathe([(.265, z - .05), (.285, z), (.265, z + .05)], M("kizil"), 18, 0)) for z in (-.3, .3)]] + mark
def sack(): return [put(orb(.62, M("deri"), 4, .04), (0, 0, -.2), scale=(1.05, .8, .95)), put(lathe([(.16, 0), (.2, .12), (.36, .34), (.3, .36), (.1, .2)], M("deri"), 16, .02), (0, 0, .32)), ring(.19, .05, M("ip"), (0, 0, .4), (0, 0, 0))]
def coins(n, spread=.5):
    r = random.Random(4); return [put(lathe([(.02, 0), (.24, 0), (.26, .035), (.24, .07), (.02, .07)], M("altin"), 18, 0), (r.uniform(-spread, spread), r.uniform(-.4, .4), -.6 + k * .06), (r.uniform(-.35, .35), r.uniform(-.35, .35), 0)) for k in range(n)]
def satchel(): return [shape([(-.75, .35), (.75, .35), (.82, -.5), (.6, -.72), (-.6, -.72), (-.82, -.5)], M("hardal"), .5, .15, wrinkle=.02), shape([(-.78, .42), (.78, .42), (.74, -.1), (.35, -.28), (-.35, -.28), (-.74, -.1)], M("deri"), .14, .05, pos=(0, -.27, 0)), cord([(-.72, 0, .3), (-.6, .1, .95), (0, .15, 1.2), (.6, .1, .95), (.72, 0, .3)], M("deri"), .075), put(ring(.12, .035, M("pirinc"), n=4, start=math.pi / 4), (0, -.38, -.25)), block((.12, .06, .4), M("deri"), 0, 0, .02)] + stitches((-.66, .3), (.66, .3), 12, "ip", -.35)
def hood_bust(): return [shape([(-.85, -.85), (-.72, -.2), (-.3, .1), (.3, .1), (.72, -.2), (.85, -.85)], M("kizil"), .7, .25, wrinkle=.05), shape([(-.58, -.1), (-.56, .5), (0, 1.12), (.56, .5), (.58, -.1), (0, -.35)], M("kizil"), .8, .3, wrinkle=.04), shape([(-.36, 0), (-.34, .42), (0, .72), (.34, .42), (.36, 0), (0, -.16)], M("murekkep"), .14, .06, pos=(0, -.4, 0))] + [put(orb(.085, glow("fff6dc", 2.2), 2, 0), (x, -.52, .22), scale=(.8, .5, 1.25)) for x in (-.15, .15)] + [put(lathe([(.13, 0), (.15, .05), (.02, .07)], M("pirinc"), 14, 0), (0, -.45, -.36), (H, 0, 0))]
def key(): return [put(ring(.32, .075, M("pirinc")), (0, 0, .6)), put(ring(.1, .05, M("pirinc")), (0, 0, .24)), tube([(Vector((0, 0, .3)), .075), (Vector((0, 0, -.85)), .07)], M("pirinc"), 10), put(block((.36, .12, .13), M("pirinc"), 0, 0, .02), (.2, 0, -.75)), put(block((.26, .12, .12), M("pirinc"), 0, 0, .02), (.16, 0, -.5)), cord([(0, -.1, .75), (.3, -.1, .3), (.45, -.1, -.1)], M("ip"), .03), put(shape([(-.12, -.3), (.12, -.3), (.12, .1), (0, .2), (-.12, .1)], M("kagit"), .04, .01, smooth=False), (.48, -.1, -.3), (0, .15, 0))]
def signpost(): return [tube([(Vector((0, .1, -1.1)), .09), (Vector((.03, .1, 1.05)), .07)], M("agac"), 8)] + [shape([(-.6, -.15), (.45, -.17), (.7, 0), (.45, .17), (-.6, .15)], M(m), .12, .03, smooth=False, pos=(x, -.05, z), rot=(0, a, 0 if s > 0 else math.pi)) for x, z, a, s, m in ((.2, .68, -.1, 1, "hardal"), (-.2, .2, .08, -1, "kizil"), (.2, -.28, .06, 1, "yesil"))]
def folded_map(): return [shape([(-.8 + k * .4, -.6 + .07 * (k % 2)), (-.4 + k * .4, -.6 + .07 * ((k + 1) % 2)), (-.4 + k * .4, .6 + .07 * ((k + 1) % 2)), (-.8 + k * .4, .6 + .07 * (k % 2))], M("kagit"), .04, .01, smooth=False, rot=(0, 0, 0), pos=(0, .02 * (k % 2), 0)) for k in range(4)] + [cord([(-.6, -.06, -.4), (-.3, -.06, .1), (.05, -.06, -.1), (.3, -.06, .3)], M("mum"), .035), cord([(.36, -.07, .16), (.58, -.07, .42)], M("mum"), .04), cord([(.36, -.07, .42), (.58, -.07, .16)], M("mum"), .04), shape([(-.12, 0), (0, .2), (.12, 0)], M("yesil"), .03, .01, smooth=False, pos=(-.35, -.05, .32)), shape([(-.12, 0), (0, .2), (.12, 0)], M("yesil"), .03, .01, smooth=False, pos=(.1, -.05, -.48))]
def letters(): return [put(q, (dx, dy, dz), (0, a, 0)) for dx, dy, dz, a, s in ((-.08, .16, .12, .2, "mavi"), (.08, .02, -.04, -.12, "yesil"), (0, -.14, -.12, .04, "mum")) for q in envelope(s)] + [ring(.4, .03, M("ip"), (0, -.12, -.05), (0, 0, 0), squash=.6), put(block((.05, .5, .8), M("ip"), 0, 0, .01), (-.33, -.1, -.08))]
def waystone(): return [put(lathe([(.9, -.12), (.95, 0), (.8, .1), (.02, .1)], M("tas"), 14, .02), (0, 0, -.7)), shape([(-.4, -.7), (-.36, .5), (0, .95), (.36, .5), (.4, -.7)], M("tas"), .4, .1, wrinkle=.02), ring(.2, .035, glow("6cc4ff", 2), (0, -.22, .32)), cord([(0, -.22, .1), (0, -.22, -.45)], glow("6cc4ff", 2), .035), cord([(-.16, -.22, -.2), (.16, -.22, -.2)], glow("6cc4ff", 2), .03)]
def gate(): return [put(block((.26, .4, 1.6), M("tas"), .03, 2, .04), (s * .68, 0, -.15)) for s in (-1, 1)] + [put(ring(.68, .17, M("tas"), arc=.5, sides=6), (0, 0, .6)), shape([(-.55, -.9), (-.55, .5), (0, 1.1), (.55, .5), (.55, -.9)], glow("2a5cc8", .8), .04, .01, pos=(0, .15, 0))] + [put(ring(R, .045, glow(c, 2.2), arc=.8, start=s), (0, 0, .1)) for R, s, c in ((.4, .3, "8ad8ff"), (.25, 2.2, "d8f6ff"), (.12, 4, "ffffff"))]
def chest(): return [block((1.5, 1.0, .75), M("agac"), .015, 3, .03)] + [put(lathe([(.5, -.75), (.5, .75)], M("agac"), 16, .012), (0, 0, .36), (0, H, 0))] + [put(block((.15, 1.08, .8), M("demir"), .006, 0, .02), (x, 0, 0)) for x in (-.55, .55)] + [put(ring(.51, .06, M("demir"), rot=(H, 0, H), sides=4), (x, 0, .36)) for x in (-.55, .55)] + [put(block((.3, .12, .34), M("pirinc"), 0, 0, .03), (0, -.54, .3)), put(orb(.05, M("murekkep"), 2, 0), (0, -.61, .3))]
def feather(): return [shape([(-.05, -.7), (-.34, -.2), (-.3, .4), (.1, 1.05), (.3, .4), (.2, -.25)], M("beyaz"), .08, .03, rot=(0, .45, 0)), put(tube([(Vector((0, -.06, -1.15)), .02), (Vector((0, -.07, .9)), .03)], M("hardal"), 6), rot=(0, .45, 0))] + stitches((-.28, .1), (-.05, -.2), 1, "murekkep", -.05)
def candle(): return [put(lathe([(.3, -.9), (.32, -.2), (.28, -.15), (.24, .2), (.18, .22), (.02, .16)], M("beyaz"), 16, .02)), put(lathe([(.6, -.98), (.62, -.86), (.36, -.84), (.02, -.84)], M("pirinc"), 20, 0)), put(ring(.16, .05, M("pirinc")), (.72, 0, -.8)), shape([(0, .6), (.17, .15), (.13, -.08), (0, -.16), (-.13, -.08), (-.15, .15)], glow("ffb03a", 2), .2, .09, pos=(0, 0, .42)), shape([(0, .3), (.08, .05), (0, -.1), (-.08, .05)], glow("ffffff", 3), .24, .04, pos=(0, 0, .38))]
def heart(): return [shape([(0, -.85), (-.72, -.05), (-.78, .45), (-.42, .74), (0, .42), (.42, .74), (.78, .45), (.72, -.05)], M("kizil"), .7, .3, wrinkle=.02)] + [tube([(Vector((-.12, -.37, .3 - k * .22)), .028), (Vector((.12, -.37, .36 - k * .22)), .028)], M("ip"), 5) for k in range(4)] + [cord([(0, -.36, .45), (.03, -.37, 0), (0, -.34, -.5)], M("murekkep"), .02)]
def anvil(): return [shape([(-1.0, .45), (-.45, .2), (-.3, -.1), (-.5, -.5), (.5, -.5), (.32, -.1), (.55, .15), (.75, .5), (.0, .56)], M("demir"), .5, .07, smooth=False), put(q := block((.62, .36, .36), M("celik"), .01, 1, .05), (.1, -.05, .95), (0, -.35, 0)), tube([(Vector((.15, -.05, .95)), .06), (Vector((.95, -.05, 1.25)), .06)], M("agac"), 8)]
def swing(head=None): return [put(q, (0, -.1, 0), (0, .75, 0), .62) for q in staff(head or hook_lantern())] + [put(ring(R, r, glow(c, 1.4), arc=.3, start=.35), (-.3, .25, -.3)) for R, r, c in ((1.5, .05, "ffd36b"), (1.7, .03, "ffb04a"), (1.32, .025, "fff0c0"))]
def dash(): return [put(q, (.25, 0, 0), (0, .22, 0), .85) for q in one_boot()] + streaks([((-1.35, .2, .55), (-.2, .2, .45)), ((-1.45, .2, .1), (-.2, .2, .05)), ((-1.3, .2, -.35), (-.25, .2, -.35))], "b8d8ff")
def nails(): return [tube([(Vector((s * .62, -.05 * s, .62)), .1), (Vector((-s * .55, -.05 * s, -.55)), .07), (Vector((-s * .72, -.05 * s, -.72)), .01)], M("demir"), 8) for s in (-1, 1)] + [put(orb(.17, M("celik"), 2, 0), (s * .66, -.05 * s, .66), (0, s * .78, 0), (1, 1, .5)) for s in (-1, 1)]
def scale_(): return [tube([(Vector((0, 0, -.95)), .07), (Vector((0, 0, .85)), .06)], M("pirinc"), 8), put(lathe([(.45, -1.02), (.4, -.92), (.02, -.88)], M("pirinc"), 18, 0)), tube([(Vector((-.8, 0, .5)), .045), (Vector((0, 0, .72)), .06), (Vector((.8, 0, .62)), .045)], M("pirinc"), 8)] + [q for x, z in ((-.8, .5), (.8, .62)) for q in [put(lathe([(.02, -.12), (.3, -.02), (.36, .06), (.32, .06)], M("pirinc"), 18, 0), (x, 0, z - .85))] + [cord([(x, 0, z), (x + d, 0, z - .8)], M("ip"), .018) for d in (-.3, .3)]] + [put(q, (-.8, 0, .05), scale=.6) for q in coins(4, .2)]
def skull(): return [put(orb(.62, M("kemik"), 4, .03), (0, 0, .25), scale=(1, .95, .95)), shape([(-.36, .1), (.36, .1), (.28, -.45), (-.28, -.45)], M("kemik"), .6, .12, pos=(0, -.12, -.15))] + [put(orb(.17, M("murekkep"), 3, 0), (x, -.52, .15), scale=(1.05, .5, 1.1)) for x in (-.25, .25)] + [put(orb(.045, glow("3dff9a", 2.2), 2, 0), (x, -.62, .13)) for x in (-.25, .25)] + [shape([(-.07, 0), (.07, 0), (0, .16)], M("murekkep"), .1, .02, smooth=False, pos=(0, -.55, -.1))] + [tube([(Vector((x, -.44, -.32)), .012), (Vector((x, -.42, -.55)), .012)], M("murekkep"), 4) for x in (-.16, -.05, .06, .17)]
SIGNS = {
    "iksir_can": (72, 96, lambda: flask("cam_k")), "iksir_mana": (72, 96, lambda: flask("cam_m")), "iksir_bos": (72, 96, lambda: flask("gri")),
    "tomar": (80, 80, lambda: paper_roll([put(q, (.5, -.25, -.95), scale=.7) for q in eye("d99a2a")])), "tomar_donus": (80, 80, lambda: paper_roll([put(ring(R, .04, glow("7ccfff", 2), arc=.8, start=s), (.42, -.4, -.45)) for R, s in ((.3, 0), (.16, 2))])),
    "altin": (72, 72, lambda: sack() + coins(9)), "guc": (80, 80, anvil), "ceviklik": (80, 80, feather), "canlilik": (80, 80, heart), "enerji": (80, 80, candle),
    "kapi": (80, 80, gate), "harita": (80, 80, folded_map), "gorev": (80, 80, letters), "anahtar": (80, 80, key), "canta": (80, 80, satchel), "karakter": (80, 80, hood_bust), "yetenek": (80, 80, signpost), "gecit": (80, 80, waystone), "menu": (80, 80, lambda: lantern((0, 0, -.3), 1.0)),
    "sandik": (96, 80, chest), "koli": (88, 80, lambda: parcel(rot=(0, 0, .45))), "saldiri": (112, 112, swing), "atilma": (96, 96, dash), "kapat": (64, 64, nails), "terazi": (80, 80, scale_), "kurukafa": (72, 72, skull)}
for slot, make_ in {"silah": lambda: staff(hook_lantern()), "yan_el": lambda: shield("agac"), "baslik": lambda: cap(), "zirh": lambda: coat(), "eldiven": lambda: gloves(), "kemer": lambda: belt(), "ayakkabi": lambda: boots(), "yuzuk": lambda: finger_ring("altin", lambda: [put(q, (0, -.05, .36), scale=.55) for q in gem()]), "muska": lambda: amulet([put(q, (0, 0, -.28), scale=.85) for q in gem()]), "tas": lambda: gem(), "run": lambda: rune()}.items():
    SIGNS["yuva_" + slot] = ({"silah": 40}.get(slot, 80), {"silah": 120, "zirh": 112, "kemer": 48}.get(slot, 80), make_)

SIGNS["saldiri_CHR_002"] = (112, 112, lambda: swing(simge_tavuk.crook("ffb347", "pirinc"))) # Sınıfın kendi vuruş düğmesi (sınıf atlasına girer).
SIGNS["saldiri_CHR_003"] = (112, 112, lambda: [put(q, (0, -.1, 0), (0, .75, 0), .62) for q in simge_sovalye.tongs("celik", "kizil")] + [put(ring(R, r, glow(c, 1.4), arc=.3, start=.35), (-.3, .25, -.3)) for R, r, c in ((1.5, .05, "9fdcff"), (1.7, .03, "6cb8ff"), (1.32, .025, "ffffff"))])
SIGNS["saldiri_CHR_004"] = (112, 112, lambda: [put(q, (.1, -.1, 0), (0, .75, 0), .6) for q in simge_nine.spade()] + [put(ring(R, r, glow(c, 1.4), arc=.3, start=.35), (-.3, .25, -.3)) for R, r, c in ((1.5, .05, "ffe0a8"), (1.7, .03, "e8a860"), (1.32, .025, "ffffff"))])
SIGNS["saldiri_CHR_005"] = (112, 112, lambda: [put(q, (.1, -.1, 0), (0, .75, 0), .6) for q in simge_saatci.hands_pair()] + [put(ring(R, r, glow(c, 1.4), arc=.3, start=.35), (-.3, .25, -.3)) for R, r, c in ((1.5, .05, "a8e4ff"), (1.7, .03, "6cb0ff"), (1.32, .025, "ffffff"))])
# ---------- Küre tutucuları: çelik el canı, kökler manayı taşır. Küre yarıçapı 1, merkezi (0,0,0).
def on_ball(phi, theta, R): return Vector((math.sin(theta) * math.sin(phi), -math.sin(theta) * math.cos(phi), math.cos(theta))) * R
def iron_hand():
    o = [put(lathe([(.34, -.5), (.5, -.42), (.42, -.1), (.55, .12), (.3, .3)], M("demir"), 16, .01), (0, 0, -1.42)), put(ring(.5, .06, M("pirinc"), rot=(0, 0, 0)), (0, 0, -1.8)), put(ring(.52, .05, M("pirinc"), rot=(0, 0, 0)), (0, 0, -1.34))]
    for phi, top, w in ((-1.15, 1.02, .15), (-1.75, .72, .16), (1.15, 1.08, .15), (1.75, .66, .16), (0.12, 2.32, .15)):
        joints = [math.pi - .12 + (top - math.pi + .12) * k / 3 for k in range(4)]
        for a, b, q in zip(joints, joints[1:], (1, .88, .74)):
            pts = [(on_ball(phi, a + (b - a) * t / 5, 1.1 + .05 * math.sin(math.pi * t / 5)), w * q * (1 - .12 * t / 5) if q > .8 or t < 3 else w * q * (1.15 - t / 5 * 1.1)) for t in range(6)]
            o += [tube(pts, M("demir"), 10), put(orb(w * q * 1.18, M("celik"), 2, 0), tuple(pts[0][0]))]
    return o
def roots():
    r = random.Random(12); o = []
    for phi, top, w in ((-1.0, 1.15, .11), (-1.45, .55, .13), (-2.0, .8, .12), (1.0, 1.35, .10), (1.5, .62, .13), (2.1, .9, .12), (.35, 2.2, .1), (-.35, 2.35, .09)):
        pts = [(on_ball(phi + .28 * math.sin(k * 1.1 + phi * 3) * (k / 12), 3.1 + (top - 3.1) * k / 12, 1.09), max(w * (1 - k / 12.5), .012)) for k in range(13)]; o.append(tube(pts, M("agac"), 8, .012))
        for k in (5, 8): q = pts[k][0]; o.append(tube([(q, .035), (q * 1.12 + Vector((r.uniform(-.1, .1), 0, .12)), .022), (q * 1.16 + Vector((r.uniform(-.25, .25), 0, .2)), .005)], M("agac"), 5))
    o += [tube([(Vector((0, 0, -1.05)), .3), (Vector((.05, 0, -1.4)), .27), (Vector((-.05, 0, -1.95)), .42)], M("agac"), 10, .04)] + [tube([(Vector((0, -.1, -1.4)), .12), (Vector((x * .6, -.2, -1.65)), .09), (Vector((x, -.2, -1.95)), .04)], M("agac"), 7, .02) for x in (-.8, .8)]
    return o + [shape([(0, .2), (.05, .1), (.08, 0), (0, -.14), (-.08, 0), (-.05, .1)], M("yesil"), .04, .012, smooth=False, pos=p_, rot=(0, a, 0)) for p_, a in (((-.62, -.95, -.75), .5), ((.7, -.92, -.62), -.6), ((-1.12, -.3, .35), .9), ((1.08, -.45, .15), -.9))]
BALL = dict(yaw=0, pitch=0, frame=(3.0, 0, -.45))
SIGNS["kure_el"] = (216, 216, iron_hand); SIGNS["kure_kok"] = (216, 216, roots)

def jobs():
    """ad -> (genişlik, yükseklik, tarif, çekim ayarı)."""
    out = {}; cell = 72 # Bütün eşyalar tek 2048 atlasa sığsın (T-F09: 140 eşya).
    for kind, art in (("items", ITEMS), ("skills", SKILLS)):
        for f in sorted((ROOT / "data" / kind).glob("*.json")):
            d = json.loads(f.read_text()); id_ = d["id"]; seed = int(hashlib.md5(id_.encode()).hexdigest()[:6], 16)
            if json.loads((ROOT / "data/id_registry.json").read_text()).get(id_, {}).get("status", "active") != "active": continue
            if kind == "items":
                w, h = d["boyut"]; long_ = h == 3 and w == 1
                out[id_] = (w * cell, h * cell, art.get(id_) or (lambda d=d, s=seed: auto_item(d, s)), dict(yaw=-14 if not long_ else -8, pitch=16 if d["yuva"] not in ("ayakkabi", "yuzuk") else 24, pad=.05), id_ not in art, d)
            else:
                back, make_ = art.get(id_) or auto_skill(d, seed); out[id_] = (96, 96, make_, dict(backdrop=back, pad=.12, yaw=-20, pitch=14), id_ not in art, d)
    for name, (w, h, make_) in SIGNS.items(): out[name] = (w, h, make_, dict(BALL) if name.startswith("kure_") else dict(pad=.05, yaw=-18, pitch=18), False, None)
    return out

def main(names):
    OUT.mkdir(parents=True, exist_ok=True); (OUT / ".gdignore").touch(); book = OUT / "izler.json"; marks = json.loads(book.read_text()) if book.exists() else {}
    lib = hashlib.md5((pathlib.Path(p.__file__).read_text()).encode()).hexdigest()[:8]
    for name, (w, h, make_, cam, auto, data) in jobs().items():
        try: src = inspect.getsource(make_)
        except OSError: src = name
        mark = hashlib.md5((lib + repr((w, h, cam, auto, data)) + (src if name in SIGNS or auto else src[max(src.find(name), 0):].split('\n    "')[0])).encode()).hexdigest()
        if (names and name not in names) or (not names and marks.get(name) == mark and (OUT / (name + ".png")).exists()): continue
        reset(sum(map(ord, name))); shoot(make_(), OUT / (name + ".png"), w, h, hold=[orb(1.0, M("cam_k"), 5, 0)] if name.startswith("kure_") else (), **cam); marks[name] = mark
        book.write_text(json.dumps(marks)); print("SIMGE", name, "(kendiliğinden)" if auto else "", flush=True)

if __name__ == "__main__":
    if "--kahraman" in sys.argv: # Yalnız bir sınıfın simgeleri (atlas.py --kahraman).
        who = sys.argv[sys.argv.index("--kahraman") + 1]; main([n for n, j in jobs().items() if (j[5] or {}).get("resim", (j[5] or {}).get("sinif")) == who or n.endswith("_" + who)])
    else: main(sys.argv[1:])
