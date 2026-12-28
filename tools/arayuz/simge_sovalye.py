"""Buzdolabı Şövalyesi'nin simgeleri: 24 yetenek (her biri yaptığını gösterir) ve on silah (maşa, satır). simgeler.py kullanır; atlası ayrıdır (atlas.py --kahraman CHR_003)."""
import math
import parca3b as p
from parca3b import *
H = math.pi / 2
p.TONES.update({"emaye": ("6a665c", "cfc8b4", "fffdf0", dict(scale=1.3, crack=.6, edge=.9, bump=.25, stain="8a4a24")), "buz": ("1e5a90", "8accf4", "ffffff", dict(scale=1.8, crack=.5, edge=1.0, bump=.4)), "kar": ("8ab0d0", "dcecf8", "ffffff", dict(scale=2, edge=.7)),
    "teneke": ("39404e", "8e98a8", "f2f6fa", dict(scale=2.4, stroke=(1, 1, 3), edge=1.0, stain="7a3a1c")), "pas": ("2c1410", "7a3c1e", "c8803c", dict(scale=2.2, edge=.8, bump=.6)), "recel": ("1c0c28", "5a2a68", "b070c0", dict(scale=2, edge=.7))})
COLD, DOOR, LARD = ("2a6c9c", "08101e"), ("6c7484", "10121c"), ("b06c22", "1c0f10")
V = lambda *a: Vector(a)
ICY, HOT = "bfe6ff", "ffc25a"

def shard(x, z, l, a, w=.16, y=0.0, mat="buz"): return put(lathe([(w * .7, 0), (w, l * .35), (w * .55, l * .75), (.005, l)], M(mat), 6, .01), (x, y, z), (0, a, 0))
def door(x=0, y=0, z=0, s=1.0, a=0.0, crest=True):
    """Göğüs kapağı: emaye yastık, demir pervaz, kapalı ocak arması, krom sürgü."""
    o = [put(block((1.5, .28, 1.75), M("emaye"), .004, 0, .11)), put(block((1.6, .14, 1.85), M("demir"), .004, 0, .07), (0, .04, 0)), tube([(V(.55, -.24, .34), .05), (V(.55, -.3, .16), .075), (V(.55, -.3, -.12), .075), (V(.55, -.24, -.3), .05)], M("celik"), 8)]
    o += [put(block((.34, .06, .16), M("demir"), 0, 0, .03), (-.6, -.17, h)) for h in (-.58, .58)] + [put(orb(.045, M("celik"), 2, 0), (-.6, -.22, h)) for h in (-.58, .58)]
    if crest: o += [put(ring(.4, .045, M("demir")), (-.08, -.17, .1)), put(ring(.2, .04, M("demir"), arc=.5), (-.08, -.18, .1)), tube([(V(-.28, -.18, .1), .04), (V(-.28, -.18, -.14), .04)], M("demir"), 6), tube([(V(.12, -.18, .1), .04), (V(.12, -.18, -.14), .04)], M("demir"), 6), tube([(V(-.34, -.18, -.15), .04), (V(.18, -.18, -.15), .04)], M("demir"), 6), put(orb(.07, glow("ff7a3a", 2.4), 2, 0), (-.08, -.2, .0))]
    for q in o: put(q, (0, 0, 0), (0, 0, a)); put(q, (x, y, z), scale=s)
    return o
def flake(x=0, y=0, z=0, s=1.0, color=ICY, power=1.6):
    o = []
    for k in range(6):
        a = math.tau * k / 6 + .26; d = V(math.cos(a), 0, math.sin(a)); o.append(tube([(d * .06, .07), (d * 1.0, .035)], glow(color, power), 6))
        for t in (.45, .72):
            for q in (-.7, .7): e = V(math.cos(a + q), 0, math.sin(a + q)); o.append(tube([(d * t, .045), (d * t + e * .3, .02)], glow(color, power), 5))
    return [put(q, (x, y, z), scale=s) for q in o]
def plate(x=0, y=0, z=0, s=1.0, lid=None):
    o = [put(lathe([(.5, -.1), (.62, -.08), (1.15, .06), (1.2, .1), (1.1, .1), (.6, -.01), (.02, -.01)], M("beyaz"), 30, .004)), put(orb(.42, M("ekmek"), 4, .06, 3), (-.2, 0, .16), scale=(1.1, .9, .7)), put(orb(.22, M("ekmek"), 3, .03), (.42, -.2, .12)), put(orb(.2, M("yesil"), 3, .05, 5), (.3, .3, .14), scale=(1.4, 1, .8)), put(orb(.15, M("yesil"), 3, .04, 5), (.1, -.5, .1))]
    if lid is not None: o += [put(q, (.2 * lid, 0, .15 + .75 * lid), (0, .35 * lid, 0)) for q in (lathe([(1.0, 0), (1.03, .06), (.96, .4), (.66, .72), (.2, .86), (.02, .88)], M("pirinc"), 30, .004), put(lathe([(.08, 0), (.06, .12), (.15, .2), (.1, .32), (.02, .34)], M("altin"), 14, 0), (0, 0, .86)))]
    return [put(q, (x, y, z), scale=s) for q in o]
def tin(x=0, y=0, z=0, s=1.0, a=0.0): return [put(q, (x, y, z), (0, a, 0), s) for q in (lathe([(.5, -.68), (.56, -.62), (.5, -.55), (.5, .55), (.56, .62), (.5, .68), (.02, .68)], M("teneke"), 24, .004), lathe([(.52, -.4), (.525, .4)], M("kizil"), 24, .003), put(block((.5, .05, .4), M("kagit"), .004, 0, .01), (0, -.52, 0)), put(ring(.16, .03, M("celik")), (.1, 0, .74), (.4, 0, 0)))]
def jar(x=0, y=0, z=0, s=1.0, a=0.0): return [put(q, (x, y, z), (0, a, 0), s) for q in (lathe([(.44, -.75), (.56, -.62), (.56, .3), (.42, .52), (.38, .6), (.02, .6)], M("cam_y"), 24, .004), lathe([(.57, -.55), (.575, .05)], M("recel"), 24, .01), lathe([(.46, .56), (.48, .78), (.4, .84), (.02, .85)], M("kizil"), 20, .012), put(ring(.46, .04, M("pirinc")), (0, 0, .62), (H, 0, 0)), put(block((.5, .05, .34), M("kagit"), .004, 0, .01), (0, -.57, -.2)))]
def mug(): return [lathe([(.5, -.7), (.56, -.62), (.62, .6), (.66, .66), (.56, .64), (.5, .5), (.02, .5)], M("mavi"), 26, .004), put(lathe([(.54, 0), (.02, .03)], M("beyaz"), 24, .01), (0, 0, .52)), put(ring(.36, .1, M("mavi"), n=22), (.78, 0, 0))] + [put(orb(r, M("beyaz"), 3, .02), (x, -.3, z)) for x, z, r in ((-.3, .72, .12), (-.42, .5, .08), (-.4, .25, .06))]
def cubes(at): return [put(block((.62 * s,) * 3, M("buz"), .02, 1, .08), (x, y, z), (a, a * .7, a * 1.3)) for x, y, z, s, a in at]
def tongs(metal, trim):
    o = []
    for s in (-1, 1):
        o += [tube([(V(s * .16, s * .04, 1.9), .07), (V(s * .34, s * .04, 1.4), .09), (V(s * .24, s * .04, .7), .1), (V(0, s * .06, .1), .12), (V(-s * .55, s * .04, -.4), .12), (V(-s * .78, s * .04, -1.0), .11), (V(-s * .6, s * .04, -1.55), .09), (V(-s * .16, s * .04, -1.95), .06), (V(-s * .02, s * .04, -1.92), .01)], M(metal), 9), put(ring(.22, .06, M(metal)), (s * .26, s * .04, 2.1))]
        o += [put(ring(.13, .05, M(trim), rot=(0, .2 * s, 0), n=12), (s * (.34 - k * .008), s * .04, 1.36 - k * .1)) for k in range(5)]
    return o + [put(lathe([(.17, -.12), (.17, .12)], M("pas"), 14, 0), (0, 0, .1), (H, 0, 0)), put(block((.62, .5, .62), M("buz"), .02, 1, .08), (0, 0, -1.35), (0, .5, .3))]
def cleaver(metal, wood, trim, notch=False):
    face = [(-.72, -1.35), (.78, -1.45), (.95, -.9), (.92, .35), (.62, .72), (-.5, .72), (-.72, .5)]
    o = [shape(face, M(metal), .14, .05, smooth=False), shape([(.74, -1.42), (.98, -.9), (.95, .33), (.84, .36), (.84, -.9), (.66, -1.4)], M("celik"), .06, .02, smooth=False), put(ring(.13, .05, M(trim)), (-.42, -.08, -1.0)), tube([(V(-.45, 0, .7), .12), (V(-.46, 0, .95), .13), (V(-.5, 0, 1.4), .17), (V(-.42, 0, 1.9), .15), (V(-.38, 0, 2.15), .2)], M(wood), 12), put(lathe([(.2, 0), (.22, .1), (.17, .2)], M(trim), 14, 0), (-.45, 0, .72))] + rivets([(-.49, z) for z in (1.2, 1.5, 1.8)], trim, .055, -.16)
    return o + ([put(orb(.05, M("murekkep"), 1, 0), (.8, -.1, z)) for z in (-.5, .05)] if notch else [])
def tilt(objs, a): return [put(q, rot=(0, a, 0)) for q in objs]
def table():
    o = [shape([(-1.45, -.5), (1.45, -.5), (1.05, .3), (-1.05, .3)], M("beyaz"), .1, .03, smooth=False, pos=(0, .2, -.25))]
    for i in range(6):
        for j in range(3):
            if (i + j) % 2: k = 1 - j * .14; o.append(shape([(-.2, -.11), (.2, -.11), (.18, .11), (-.18, .11)], M("kizil"), .03, .008, smooth=False, pos=((i - 2.5) * .46 * k, .13, -.63 + j * .27), scale=k))
    return o

def skills(kit):
    r_, st, fl = kit.rays, kit.streaks, kit.flames
    return {
    "SKL_140": (COLD, lambda: [put(ring(R, w, glow(c, g), arc=.42, start=2.85), (-.2, .1, -.55)) for R, w, c, g in ((1.7, .1, "eaf7ff", 2.0), (1.45, .06, "7cc8ff", 1.5), (1.88, .04, "7cc8ff", 1.2))] + [put(q, (.15, -.2, .15), (0, -.8, 0), .8) for q in tongs("celik", "deri")]),
    "SKL_141": (COLD, lambda: door(-.62, .1, .05, .82, -.75) + [put(block((.1, .3, 1.35), glow("ffd070", 2.2), 0, 0, .02), (.0, .2, .05))] + st([((.1, 0, .5), (1.6, 0, 1.0)), ((.1, 0, .2), (1.75, 0, .35)), ((.1, 0, -.1), (1.7, 0, -.3)), ((.1, 0, -.4), (1.5, 0, -.95))], ICY) + flake(1.1, -.3, .05, .38)),
    "SKL_142": (COLD, lambda: [shape([(-1.2, -.95), (1.2, -.95), (1.1, -.35), (.75, -.1), (.3, .02), (-.3, -.02), (-.8, -.15), (-1.15, -.4)], M("buz"), .7, .2, wrinkle=.04), shard(-.3, -.2, 1.25, -.12, .3), shard(.3, -.25, 1.5, .1, .34, -.15), shard(-.78, -.35, .85, -.35, .22), shard(.85, -.35, .9, .4, .24)]),
    "SKL_143": (COLD, lambda: cubes(((-.55, .2, .5, 1.0, .5), (.5, 0, .15, 1.15, .9), (-.35, -.25, -.5, .95, 1.4), (.75, .3, -.75, .7, .3), (.15, .4, 1.0, .6, 1.0))) + st([((-1.4, .4, 1.3), (-.8, .4, .8)), ((-1.5, .4, -.1), (-.7, .4, -.35)), ((-.4, .4, 1.6), (.25, .4, .7))], ICY)),
    "SKL_144": (COLD, lambda: [put(lathe([(1.4, -.12), (1.45, 0), (1.3, .06), (.02, .06)], M("buz"), 26, .03), (0, 0, -.6))] + [shard(math.cos(a) * 1.12, -.6, .75 + .25 * (k % 3), math.cos(a) * .35, .17, math.sin(a) * .7) for k, a in enumerate([math.tau * k / 9 for k in range(9)])] + flake(0, -.6, .1, .5)),
    "SKL_145": (COLD, lambda: [put(ring(.78, .1, M("demir")), (0, 0, 0)), put(lathe([(.72, 0), (.02, .02)], M("kar"), 28, 0), (0, .05, 0), (H, 0, 0)), tube([(V(0, -.12, 0), .06), (V(0, -.12, .5), .035)], M("murekkep"), 6), tube([(V(0, -.12, 0), .06), (V(-.32, -.12, -.2), .035)], M("murekkep"), 6)] + [shard(x, z, l, math.pi, .13, -.1) for x, z, l in ((-.6, -.45, .7), (-.2, -.72, .85), (.25, -.7, .65), (.62, -.42, .8))] + [shape([(-.8, .3), (-.5, .75), (0, .95), (.5, .75), (.8, .3), (.55, .6), (0, .78), (-.55, .6)], M("kar"), .3, .1)]),
    "SKL_146": (COLD, lambda: [shard(math.cos(a) * .3, math.sin(a) * .3, .75 + .35 * (k % 3), H - a, .22 + .05 * (k % 2), .1 * (k % 4) - .15) for k, a in enumerate([math.tau * k / 11 for k in range(11)])] + r_(10, .5, 1.5, "eaf7ff", (0, .4, 0), .035) + [put(orb(.26, glow("ffffff", 2.4), 3, .02), (0, -.2, 0))]),
    "SKL_147": (COLD, lambda: door(0, .3, -.1, .8, .0, False) + [put(block((.95, .3, 1.15), glow("cfeeff", 1.8), 0, 0, .05), (0, .1, -.1))] + flake(0, -.35, -.05, .95, "ffffff", 2.4) + [put(orb(.42, M("kar"), 4, .05, 3), (x, -.1, -1.15), scale=(1.4, 1, .6)) for x in (-.9, 0, .9)] + [put(orb(.06, glow("ffffff", 2), 1, 0), (x, -.5, z)) for x, z in ((-1.1, .8), (1.15, .5), (-1.2, .1), (.9, 1.1), (-.6, 1.25))]),
    "SKL_150": (DOOR, lambda: door(.35, 0, 0, .95, -.55) + st([((-1.6, .2, .6), (-.6, .2, .5)), ((-1.75, .2, .1), (-.6, .2, .05)), ((-1.6, .2, -.45), (-.6, .2, -.45))], "fff2d0") + r_(7, .3, .7, "ffd890", (1.25, .1, .1), .05)),
    "SKL_151": (DOOR, lambda: door(0, 0, 0, .95) + [put(q, (0, -.42, z), (0, a, 0)) for z, a in ((.0, .75), (.0, -.75)) for q in [ring(.13, .045, M("demir"), (k * .24 - 1.08, 0, 0), (0 if k % 2 else H, 0, 0), squash=.75, n=14) for k in range(10)]] + [put(block((.42, .2, .4), M("pirinc"), .004, 0, .05), (0, -.55, -.05)), put(ring(.15, .05, M("celik"), arc=.5), (0, -.55, .16))]),
    "SKL_152": (DOOR, lambda: [shape([(-.95, .95), (0, 1.15), (.95, .95), (.9, .0), (.55, -.75), (0, -1.2), (-.55, -.75), (-.9, 0)], M("emaye"), .3, .12), cord([(-.95, -.05, .95), (0, -.05, 1.15), (.95, -.05, .95), (.9, -.05, 0), (.55, -.05, -.75), (0, -.05, -1.2), (-.55, -.05, -.75), (-.9, -.05, 0), (-.95, -.05, .95)], M("demir"), .07), shape([(.2, .5), (.5, .65), (.62, .3), (.35, .15)], M("pas"), .06, .02, pos=(0, -.17, 0), smooth=False), shape([(-.62, -.1), (-.42, .02), (-.36, -.3), (-.55, -.34)], M("pas"), .06, .02, pos=(0, -.17, 0), smooth=False)] + rivets([(math.cos(a) * .72, math.sin(a) * .74 + .05) for a in [math.tau * k / 8 + .3 for k in range(8)]], "celik", .05, -.2)),
    "SKL_153": (DOOR, lambda: [put(block((2.3, .7, .12), M("agac"), .01, 0, .02), (0, .1, z), (0, a, 0)) for z, a in ((-.75, .06), (.35, -.07))] + tin(-.65, -.1, -.12, .62, -.25) + jar(.2, -.05, -.1, .62, .15) + tin(.9, 0, .0, .5, .45) + tin(-.3, 0, .95, .55, .35) + jar(.55, 0, .98, .52, -.3) + st([((-1.55, .2, .9), (-1.2, .2, .6)), ((-1.6, .2, -.2), (-1.25, .2, -.3)), ((1.25, .2, .8), (1.6, .2, 1.1)), ((1.3, .2, -.2), (1.65, .2, -.05))], "fff2d0")),
    "SKL_154": (DOOR, lambda: [put(ring(1.45, .07, glow("fff2d0", 1.8), arc=.72, start=.6), (0, .1, -.15), (.95, 0, 0)), put(ring(1.18, .04, glow("9fd8ff", 1.5), arc=.6, start=.3), (0, .1, -.15), (.95, 0, 0))] + door(.42, -.05, .1, .72, -.35) + [tube([(V(-.2, -.05, -.7), .09), (V(-.2, -.05, .9), .09)], M("demir"), 10)]),
    "SKL_155": (DOOR, lambda: [shape([(-.1, .55), (.6, .5), (1.2, .2), (1.35, 0), (1.2, -.2), (.6, -.5), (-.1, -.55)], M("demir"), .2, .06), shape([(-.3, .55), (-.75, .5), (-1.3, .22), (-1.3, -.22), (-.75, -.5), (-.3, -.55)], M("demir"), .2, .06)] + [put(lathe([(.22, -.2), (.22, .2)], M("pirinc" if k % 2 else "celik"), 16, .004), (-.2, -.08, -.6 + k * .4)) for k in range(4)] + rivets([(.4, .22), (.4, -.22), (.95, 0), (-.8, .2), (-.8, -.2)], "celik", .09, -.14)),
    "SKL_156": (DOOR, lambda: door(-.1, .1, 0, .95, .15, False) + [shape([(-.55, -.75), (-.3, -.75), (.5, .75), (.22, .75)], glow("ffffff", 1.6), .04, .01, pos=(-.15, -.12, 0), smooth=False), shape([(-.18, -.75), (-.08, -.75), (.72, .75), (.62, .75)], glow("ffffff", 1.3), .04, .01, pos=(-.15, -.12, 0), smooth=False)] + st([((1.55, -.4, 1.2), (.45, -.4, .25)), ((.45, -.4, .2), (1.6, -.4, -.7))], "3dff9a") + r_(7, .15, .45, "ffffff", (.42, -.35, .22), .04)),
    "SKL_157": (DOOR, lambda: r_(18, 1.05, 1.7, HOT, (0, .5, 0), .05) + door(0, 0, 0, .95) + [put(ring(1.3, .045, glow(HOT, 1.8)), (0, .3, 0))]),
    "SKL_160": (LARD, lambda: plate(0, 0, -.45, .95) + [cord([(x + .12 * math.sin(k * 1.1 + x), -.1, .1 + k * .17) for k in range(8)], glow("ffe2b0", 1.1), .045) for x in (-.5, 0, .5)]),
    "SKL_161": (LARD, lambda: tin(.35, 0, .2, 1.1, .5) + st([((-1.5, .2, -1.0), (-.35, .2, -.25)), ((-1.45, .2, -.5), (-.3, .2, .05)), ((-.95, .2, -1.35), (.0, .2, -.6))], "ffd89a")),
    "SKL_162": (LARD, lambda: [put(block((2.4, .8, .14), M("agac"), .01, 0, .02), (0, .1, z)) for z in (-1.15, .1, 1.25)] + [put(block((.14, .8, 2.5), M("agac"), .01, 0, .02), (x, .1, .05)) for x in (-1.2, 1.2)] + tin(-.75, 0, -.62, .58) + jar(0, 0, -.55, .62) + tin(.75, 0, -.62, .58) + jar(-.65, 0, .7, .62) + [put(orb(.4, M("ekmek"), 4, .03), (.4, 0, .45), scale=(1.5, .9, .75))]),
    "SKL_163": (LARD, lambda: mug() + r_(12, 1.0, 1.55, "fff2d0", (0, .5, 0), .045)),
    "SKL_164": (LARD, lambda: jar(0, 0, -.1, 1.15, .22) + [put(orb(r, glow("8ac83a", .9), 3, .06, 3), (x, .35, z)) for x, z, r in ((-.95, .2, .4), (.95, .45, .45), (-.6, .95, .38), (.55, 1.15, .3), (1.0, -.4, .34), (-1.05, -.5, .3))] + [cord([(-.35, -.7, .3), (-.1, -.72, .05), (-.25, -.72, -.2), (.05, -.72, -.45)], glow("d8ff8a", 2.2), .035)]),
    "SKL_165": (LARD, lambda: [put(orb(.35, M("ekmek"), 4, .05, 4), (.5, 0, -.25), scale=(1.5, .9, .9))] + [tube([(V(-1.1, -.05, .75), .11), (V(.15, -.05, -.05), .1)], M("kemik"), 10)] + [put(orb(.17, M("kemik"), 3, .01), (-1.15 + a, -.05, .8 + b)) for a, b in ((-.05, .12), (-.12, -.06))] + [put(lathe([(.6, -.06), (1.3, .08), (1.35, .13), (1.25, .13), (.6, .02), (.02, .02)], M("beyaz"), 28, .004), (0, .05, -.8)), put(orb(.12, M("yesil"), 2, .02), (-.5, -.3, -.6)), put(orb(.09, M("ekmek"), 2, .02), (-.2, -.45, -.62)), put(orb(.08, M("ekmek"), 2, .02), (-.8, -.2, -.62))]),
    "SKL_166": (LARD, lambda: table() + plate(-.62, -.35, -.18, .42) + plate(.62, -.35, -.18, .42) + [put(q, (0, -.1, -.1), scale=.5) for q in (put(lathe([(.4, 0), (.42, .08), (.14, .14), (.14, .3)], M("pirinc"), 16, 0)), put(lathe([(.13, .28), (.12, 1.5), (.02, 1.52)], M("beyaz"), 12, .01)))] + fl([(0, -.15, .66, .55, "ffb03a"), (0, -.25, .68, .32, "fff0a0")]) + r_(9, .35, .75, HOT, (0, .1, .95), .03)),
    "SKL_167": (LARD, lambda: r_(18, .6, 1.75, "ffd98a", (.05, .7, .15), .05) + plate(0, 0, -.65, .98, .95)),
    }

def items(kit):
    c = cleaver
    return {
    "ITM_151": lambda: tongs("demir", "deri"), "ITM_153": lambda: tongs("mavi", "ip"), "ITM_155": lambda: tongs("yesil", "bez"), "ITM_157": lambda: tongs("celik", "mavi"), "ITM_159": lambda: tongs("altin", "gece"),
    "ITM_152": lambda: tilt(c("celik", "agac", "pas"), .35), "ITM_154": lambda: tilt(c("kizil", "agac", "pirinc", True), .35), "ITM_156": lambda: tilt(c("demir", "deri_koyu", "celik"), .35), "ITM_158": lambda: tilt(c("altin", "kemik", "altin"), .35), "ITM_160": lambda: tilt(c("celik", "kizil", "altin", True), .35),
    }
