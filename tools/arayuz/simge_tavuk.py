"""Tavuk Büyücüsü'nün simgeleri: 24 yetenek (her biri yaptığını gösterir) ve on silah. simgeler.py kullanır; atlası ayrıdır (atlas.py --kahraman CHR_002)."""
import math
import parca3b as p
from parca3b import *
H = math.pi / 2
p.TONES.update({"hav": ("8a6a34", "e0bc6c", "fff2c0", dict(scale=3, edge=.7, bump=.6)), "kabuk": ("9a8a74", "e4d8c0", "ffffff", dict(scale=2, edge=.6, bump=.3)), "telek": ("20243a", "6a7090", "e6e8f4", dict(scale=2.2, stroke=(2, 2, .5), edge=.9, bump=.4)),
    "tunc": ("3a100c", "a03a18", "ffa04a", dict(scale=1.8, edge=1.0, bump=.5)), "cubbe": ("0a0e24", "26336a", "7484c8", dict(scale=1.6, stroke=(2, 2, .5), edge=.8, bump=.4)), "toprak": ("1a120e", "4a3626", "8a6a48", dict(scale=2.6, edge=.7, bump=.7))})
DAWN, BROOD, SKY = ("b85a18", "200c14"), ("9a7634", "1a100c"), ("44569c", "0a0c20")
V = Vector

def egg(x=0, y=0, z=0, s=1.0, mat="kabuk", tilt=0.0, cut=9):
    prof = [(math.sin(a) * .5 * (1 - .13 * math.cos(a)), -math.cos(a) * .64) for a in [math.pi * k / 9 for k in range(10)]][:cut + 1]
    return put(lathe([(max(r, .02), h) for r, h in prof], M(mat), 24, 0), (x, y, z), (0, tilt, 0), s)
def shell(x, y, z, s=1.0, flip=False, tilt=0.0):
    r_ = random.Random(int(x * 97 + z * 31)); pts = [(math.sin(a) * .5, -math.cos(a) * .62) for a in [math.pi * k / 10 for k in range(1, 6)]]
    o = lathe([(.03, -.62)] + pts, M("kabuk"), 22, 0, jag=.14); return put(o, (x, y, z), (math.pi if flip else 0, tilt, 0), s)
def yolk(x, y, z, r=.36): return put(orb(r, glow("ffa21a", 1.5), 3, .015), (x, y, z), scale=(1, .7, 1))
def sun(x=0, y=0, z=0, r=.55, n=14, color="ffb43a"):
    out = [put(orb(r, glow("ffd87a", 1.7), 3, .02), (x, y, z))]
    for k in range(n): a = math.tau * k / n; l = r * (1.95 if k % 2 else 1.55); out.append(tube([(V((x + math.cos(a) * r * 1.12, y + .1, z + math.sin(a) * r * 1.12)), r * .11), (V((x + math.cos(a + .1) * l, y + .1, z + math.sin(a + .1) * l)), .005)], glow(color, 1.7), 5))
    return out
def quill(x, y, z, a, s=1.0, mat="telek"): return [shape([(-.03, -.8), (-.2, -.5), (-.3, -.1), (-.22, -.06), (-.33, .3), (-.22, .7), (-.02, 1.0), (.14, .72), (.24, .3), (.15, .24), (.22, -.12), (.14, -.5)], M(mat), .07, .02, pos=(x, y, z), rot=(0, a, 0), scale=s, smooth=False), put(tube([(V((0, -.05, -1.1)), .018), (V((-.02, -.06, .8)), .026)], M("kemik"), 5), (x, y, z), (0, a, 0), s)]
def chick(x=0, y=0, z=0, s=1.0, face=1):
    o = [put(orb(.42, M("hav"), 4, .03, 6), (0, 0, -.12), scale=(1.12, 1, .95)), put(orb(.3, M("hav"), 4, .02, 6), (.24, -.1, .36)), put(lathe([(.09, 0), (.05, .13), (.005, .2)], M("hardal"), 8, 0), (.5, -.16, .32), (0, 1.5, 0)), put(orb(.045, M("murekkep"), 2, 0), (.36, -.36, .42)), put(orb(.014, glow("ffffff", 3), 1, 0), (.375, -.4, .44)),
        shape([(-.3, .1), (.05, .08), (.1, -.06), (-.1, -.2), (-.42, -.12)], M("hav"), .1, .04, pos=(-.08, -.4, -.08)), shape([(-.06, 0), (.02, .16), (.05, 0)], M("hav"), .05, .02, pos=(.22, -.1, .64), smooth=False)]
    o += [tube([(V((dx, -.05, -.46)), .03), (V((dx, -.07, -.68)), .026)], M("hardal"), 5) for dx in (-.08, .14)] + [tube([(V((dx, -.07, -.68)), .026), (V((dx + e, -.16, -.7)), .012)], M("hardal"), 4) for dx in (-.08, .14) for e in (-.08, .06, .14)] + [put(ring(.045, .022, M("kizil"), (0, 0, 0), (0, 0, 0), n=8, sides=5), (.14, -.06, -.56))]
    for q in o: put(q, (x, y, z), scale=(s * face, s, s))
    if face < 0:
        for q in o: q.data.flip_normals()
    return o
def comb(x, y, z, s=1.0): return [shape([(0, 1.0), (.14, .45), (.2, .05), (0, -.12), (-.2, .05), (-.12, .4)], glow(c, 1.3), .16, .06, pos=(x + dx * s, y, z + dz * s), rot=(0, a, 0), scale=s * k) for dx, dz, a, k, c in ((-.28, -.04, -.45, .62, "ff6a1e"), (.26, -.05, .4, .66, "ff6a1e"), (-.1, 0, -.12, .9, "ff8a2a"), (.12, 0, .14, .84, "ffa83a"), (0, -.02, 0, .5, "fff0a0"))]
def rooster(x=0, y=0, z=0, s=1.0, body="tunc", mane="altin", call=False):
    t = .35 if call else 0
    o = [shape([(-.95, .1), (-.7, .32), (-.1, .22), (.18, .55 + t * .2), (.2, .95), (.42, 1.1), (.62, .92), (.6, .5), (.72, .1), (.5, -.35), (0, -.55), (-.55, -.4)], M(body), .5, .2, wrinkle=.02), shape([(.62, 1.02), (.95, .95 + t), (.64, .86)], M("hardal"), .16, .05, smooth=False), put(orb(.05, glow("fff0a0", 2.4), 2, 0), (.52, -.27, .98)), shape([(.58, .86), (.7, .8), (.66, .58), (.56, .66)], M("kizil"), .1, .04)]
    o += [shape([(-.75, .1), (-1.0, .75 + k * .12), (-1.25 + k * .22, 1.05 + k * .16), (-.86 + k * .1, .7 + k * .1), (-.55, .2)], M(m), .1, .03, pos=(0, .06 * k, 0)) for k, m in enumerate(("gece", mane, "gece"))]
    o += [shape([(0, .3), (.09, 0), (0, -.32), (-.09, 0)], M(mane), .06, .02, pos=(.2 + dx, -.27, dz), rot=(0, a, 0)) for dx, dz, a in ((0, .72, .2), (.16, .6, .05), (.32, .62, -.15), (.05, .42, .3), (.22, .34, .05), (.38, .38, -.2))] + [shape([(-.5, .15), (.25, .1), (.2, -.12), (-.3, -.25), (-.72, -.12)], M("gece"), .1, .04, pos=(-.02, -.3, 0))]
    o += [q for q in comb(.42, 0, 1.12, .42)] + [tube([(V((dx, -.02, -.45)), .06), (V((dx + .04, -.03, -.98)), .045)], M("hardal"), 6) for dx in (-.1, .22)] + [tube([(V((dx + .04, -.03, -.98)), .04), (V((dx + .04 + e, -.14, -1.04)), .012)], M("hardal"), 5) for dx in (-.1, .22) for e in (-.2, .1, .26)]
    for q in o: put(q, (x, y, z), scale=s)
    return o

def crook(color, trim, lantern_=False): return lambda: [cord([(0, 0, 1.3), (0, 0, 1.75), (.08, 0, 2.1), (.4, 0, 2.28), (.72, 0, 2.05), (.74, 0, 1.7), (.52, 0, 1.52), (.36, 0, 1.64)], M("agac"), .13, 10), put(orb(.2, glow(color, 1.5), 3, .01), (.42, 0, 1.94)), ring(.27, .04, M(trim), (.42, 0, 1.94)), ring(.16, .05, M(trim), (0, 0, 1.42), (0, 0, 0))]
def vane(metal, color="ffcf7a"): return lambda: [tube([(V((0, 0, 1.2)), .07), (V((0, 0, 2.15)), .045)], M(metal), 8), put(orb(.12, M(metal), 3, 0), (0, 0, 1.4))] + [q for a in (0, H) for q in [put(tube([(V((-.42, 0, 1.6)), .03), (V((.42, 0, 1.6)), .03)], M(metal), 6), rot=(0, 0, a))]] + rooster(.0, 0, 2.55, .52, metal, metal)
def flat(objs, a): return [put(q, rot=(0, a, 0)) for q in objs]

def skills(kit):
    r_, st, fl = kit.rays, kit.streaks, kit.flames
    return {
    "SKL_100": (DAWN, lambda: sun(.35, 0, .3, .42, 12) + st([((-1.35, .1, -1.0), (-.1, .1, -.05)), ((-1.2, .1, -.55), (-.05, .1, .15)), ((-.85, .1, -1.2), (.15, .1, -.15))], "ff8a3a")),
    "SKL_101": (DAWN, lambda: [shell(-.62, .1, -.15, 1.05, False, -.5), shell(.7, .1, .05, .95, False, .75), yolk(0, -.25, -.5, .5), put(orb(.95, glow("c8480e", .9), 3, .03), (0, .05, -.8), scale=(1, .7, .22))] + fl([(-.4, -.1, .1, .8, "ff7a2e"), (.3, -.05, .2, 1.0, "ffb03a"), (-.02, -.15, .1, .6, "fff0a0")])),
    "SKL_102": (DAWN, lambda: [put(q, (s * .62, 0, -.45), (0, s * -.5, 0), 1.15) for s in (-1, 1) for k in range(4) for q in [shape([(-.09, -.6), (-.13, .1), (0, .62), (.12, .1), (.08, -.6)], M("hav"), .12, .05, pos=((k - 1.5) * .17, k * .03, .04 * (1.5 - abs(k - 1.5))), rot=(0, (k - 1.5) * .22, 0))]] + fl([(0, -.2, .15, 1.0, "ff7a2e"), (0, -.3, .1, .6, "fff0a0")])),
    "SKL_103": (DAWN, lambda: rooster(-.15, 0, -.25, 1.05, "kemik", "hardal", True) + st([((.72, .1, .95), (1.45, .1, 1.5)), ((.78, .1, .8), (1.6, .1, 1.0)), ((.78, .1, .65), (1.5, .1, .5)), ((.6, .1, 1.1), (1.0, .1, 1.7))], "ffd36b") + sun(-1.05, .5, .95, .24, 10)),
    "SKL_104": (DAWN, lambda: [ring(R, w, glow(c, g), (0, 0, -.1), (1.05, 0, 0)) for R, w, c, g in ((1.35, .07, "ff7a2e", 1.6), (.95, .09, "ffc04a", 1.9))] + sun(0, 0, .05, .3, 10) + fl([(math.cos(a) * 1.3, math.sin(a) * .5, math.sin(a) * .62 - .1, .42, "ff9a3a") for a in [math.tau * k / 9 for k in range(9)]])),
    "SKL_105": (DAWN, lambda: [shape([(-1.4, -.25), (1.4, -.25), (1.2, -.85), (-1.2, -.85)], M("toprak"), .5, .12)] + [q for q in sun(0, .3, -.15, .55, 16)] + [put(q, (-.72, -.35, -.05), scale=.42) for q in rooster(0, 0, 0, 1.0, "gece", "tunc")]),
    "SKL_106": (DAWN, lambda: [tube([(V((-1.0, .1, .75)), .11), (V((1.5, -.1, -.85)), .42)], glow("ff8a2e", 1.2), 10), tube([(V((-1.0, -.1, .75)), .06), (V((1.5, -.35, -.85)), .2)], glow("fff0b0", 2.4), 10)] + sun(-1.0, -.1, .75, .34, 12)),
    "SKL_107": (DAWN, lambda: sun(0, 0, .2, .82, 20, "ff9a2a") + [put(ring(1.25, .03, glow("ffd36b", 1.2), (0, .3, .2)), scale=(1, 1, 1)), shape([(-1.5, -.95), (-.6, -.7), (.2, -.85), (1.5, -.7), (1.5, -1.3), (-1.5, -1.3)], M("toprak"), .3, .08, pos=(0, -.3, 0))]),
    "SKL_110": (BROOD, lambda: chick(-.42, .25, .28, .78) + chick(.48, -.05, -.05, .95, -1) + [shell(-.55, -.3, -.75, .62, False, -.3), shell(.1, -.45, -.95, .5, False, .5)]),
    "SKL_111": (BROOD, lambda: [egg(.3, 0, .25, .95, "kabuk", .7)] + st([((-1.35, .1, -.9), (-.3, .1, -.15)), ((-1.3, .1, -.4), (-.25, .1, .15)), ((-.8, .1, -1.25), (.0, .1, -.4))], "fff0c0") + r_(9, .75, 1.1, "ffb03a", (.3, .2, .25), .04)),
    "SKL_112": (BROOD, lambda: [q for k in range(9) for q in [cord([(math.cos(a) * 1.05, math.sin(a) * .45, -.75 + .1 * (k % 3)) for a in [k * .7 + t * .35 for t in range(5)]], M("ip"), .05)]] + [egg(-.38, 0, -.3, .7, "kabuk", -.25), egg(.36, .1, -.28, .72, "kabuk", .25), egg(0, -.3, -.42, .72)] + fl([(-.35, .3, .5, .55, "ff7a2e"), (.3, .3, .55, .62, "ffb03a"), (0, .2, .5, .4, "fff0a0")])),
    "SKL_113": (BROOD, lambda: [shape([(-1.35, -.25), (-.5, -.05), (.4, -.12), (1.35, -.28), (1.2, -1.1), (-1.2, -1.1)], M("toprak"), .7, .15, wrinkle=.05), egg(0, -.2, .1, .85), cord([(-.2, -.64, .5), (0, -.66, .2), (-.12, -.68, -.05), (.12, -.66, -.2)], glow("ffb03a", 2.6), .035), cord([(0, -.66, .2), (.25, -.6, .35)], glow("ffb03a", 2.6), .03)] + [put(orb(.12, M("toprak"), 2, .03), (x, -.4, z)) for x, z in ((-.75, .05), (.8, .02), (-.55, .2), (.6, .22))]),
    "SKL_114": (BROOD, lambda: wing((-.95, -.35, -.75), 2.6, "hav", 1, .35) + wing((-.95, -.25, -.7), 1.7, "beyaz", 1, .3) + chick(.35, .2, -.35, .75)),
    "SKL_115": (BROOD, lambda: chick(-.75, .3, .2, .62) + chick(.65, .3, .25, .62, -1) + chick(0, -.1, -.35, .82) + [egg(-.8, -.3, -.75, .42), egg(.85, -.3, -.72, .42, "kabuk", .4)]),
    "SKL_116": (BROOD, lambda: r_(18, .9, 1.65, "ff8a2e", (0, .5, .1), .05) + rooster(-.02, 0, -.12, 1.12)),
    "SKL_117": (BROOD, lambda: [q for x, z, s, a in ((-.9, .55, .5, -.3), (.85, .6, .52, .3), (-1.0, -.45, .5, -.5), (1.0, -.4, .5, .5), (0, .95, .45, 0)) for q in (egg(x, .2, z, s, "kabuk", a), cord([(x - .1, -.12, z + .18), (x + .02, -.14, z), (x - .06, -.12, z - .15)], glow("ffb03a", 2.6), .03))] + chick(0, -.2, -.35, .95) + r_(14, .85, 1.5, "ffd98a", (0, .5, .1), .04)),
    "SKL_120": (SKY, lambda: [q for k in range(5) for q in quill((k - 2) * .5, k * .04, -.05 + .18 * (2 - abs(k - 2)), (k - 2) * .36, .95)]),
    "SKL_121": (SKY, lambda: wing((-.05, 0, .1), 2.0, "telek", 1, .1) + wing((.05, 0, .1), 2.0, "telek", -1, .1) + st([((-.6, .2, -1.3), (-.4, .2, -.3)), ((0, .2, -1.45), (0, .2, -.4)), ((.6, .2, -1.3), (.4, .2, -.3))], "b8c8ff")),
    "SKL_122": (SKY, lambda: flat([tube([(V((0, 0, -.8)), .15), (V((0, 0, .8)), .15)], M("kemik"), 12)] + [put(orb(.24, M("kemik"), 3, .01), (s * .15, 0, z)) for s in (-1, 1) for z in (-.92, .92)] + [put(orb(.09, M("murekkep"), 2, 0), (0, -.13, z), scale=(.7, .5, 1.1)) for z in (-.4, 0, .4)], .7) + st([((-1.3, .2, .2), (-.5, .2, .5)), ((.3, .2, -.9), (1.2, .2, -.5))], "b8c8ff")),
    "SKL_123": (SKY, lambda: [put(orb(.5, M("beyaz"), 4, .06, 3), (x, y, z), scale=s) for x, y, z, s in ((-.55, .3, -.2, 1.0), (.5, .3, -.15, 1.1), (0, .4, .3, 1.15), (-.1, .1, -.45, .9))] + quill(-.65, -.4, .3, -.8, .6, "beyaz") + quill(.6, -.45, .4, .7, .62) + quill(0, -.5, -.35, 1.5, .6, "beyaz")),
    "SKL_124": (SKY, lambda: [put(lathe([(1.0, 0), (1.04, .08), (.95, .12), (.02, .12)], M("mum"), 30, .015), (0, .1, 0), (H, 0, 0))] + [tube([(V((0, -.06, .1)), .1), (V((x, -.08, z)), .035)], M("altin"), 7) for x, z in ((-.6, -.45), (0, -.8), (.6, -.45), (0, .62))]),
    "SKL_125": (SKY, lambda: [q for row, n in ((-.7, 4), (-.25, 5), (.2, 4), (.6, 3)) for k in range(n) for q in [shape([(-.24, .35), (-.26, -.1), (0, -.42), (.26, -.1), (.24, .35)], M("beyaz" if (k + n) % 3 else "telek"), .12, .05, pos=((k - (n - 1) / 2) * .42, -.02 * row, row))]]),
    "SKL_126": (SKY, lambda: [cord([(math.cos(t * .7) * (.25 + t * .075), math.sin(t * .7) * .4, -1.2 + t * .17) for t in range(15)], glow("c8d8ff", 1.5), .05), cord([(-math.cos(t * .7) * (.2 + t * .07), -math.sin(t * .7) * .4, -1.15 + t * .16) for t in range(14)], glow("8aa4ff", 1.2), .035)] + quill(.75, -.3, .75, .5, .55, "beyaz") + quill(-.8, -.3, .3, -.5, .55) + quill(.1, -.5, -.2, .2, .5, "beyaz")),
    "SKL_127": (SKY, lambda: [q for x, z, s in ((.0, .75, .75), (-.55, .3, .62), (.55, .3, .62), (-1.05, -.2, .52), (1.05, -.2, .52)) for q in [put(orb(.16 * s, glow("dfe8ff", 1.0), 3, 0), (x, 0, z), scale=(.8, .8, 1.9))] + [shape([(0, .08), (sd * .55 * s, .22 * s), (sd * 1.0 * s, -.18 * s), (sd * .5 * s, .05 * s), (0, -.1 * s)], glow("a8bcff", .9), .05, .02, smooth=False, pos=(x, .05, z)) for sd in (-1, 1)]] + [put(orb(.6, glow("fff4d8", .8), 3, 0), (0, 1.2, -.75))]),
    }

def items(kit):
    s = kit.staff
    return {
    "ITM_141": lambda: s(crook("ffb347", "pirinc")), "ITM_143": lambda: s(crook("d8a060", "ip"), "deri", "ip"), "ITM_144": lambda: s(crook("ffd070", "celik"), "beyaz", "kizil"), "ITM_147": lambda: s(crook("fff0a0", "altin"), "altin", "gece"), "ITM_149": lambda: s(crook("ff8a2a", "altin"), "gece", "kagit"),
    "ITM_142": lambda: s(vane("pirinc")), "ITM_145": lambda: s(vane("yesil"), "agac", "mavi"), "ITM_146": lambda: s(vane("demir"), "deri_koyu", "ip"), "ITM_148": lambda: s(vane("celik"), "gri", "mavi"), "ITM_150": lambda: s(vane("altin"), "kemik", "kizil"),
    }
