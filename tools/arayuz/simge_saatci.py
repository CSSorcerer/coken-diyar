"""Saatçi'nin simgeleri: 24 yetenek (her biri yaptığını gösterir) ve on silah (ibre çifti, sarkaç asa). simgeler.py kullanır; atlası ayrıdır (atlas.py --kahraman CHR_005).
Seconds soğuk mavi ışık, Springs pirinç, Regret mor. Durmuş olan her saat 11:59'u gösterir."""
import math
import parca3b as p
from parca3b import *
H = math.pi / 2
p.TONES.update({"mavi_c": ("0c1840", "2c5cb0", "b4e0ff", dict(scale=1.8, stroke=(1, 1, 3), edge=1.0, bump=.2)), "kadran_s": ("a08a58", "ecdcae", "fffbe6", dict(scale=1.4, edge=.5, bump=.1)), "teneke": ("4a5460", "a4b2be", "f6fcff", dict(scale=2, edge=1.0, bump=.3, stain="7a4a2a")),
    "ten_s": ("7a4c32", "cc9470", "f8cca4", dict(scale=1.6, edge=.5, bump=.2)), "komur": ("10121a", "363c4c", "7a849a", dict(scale=1.6, stroke=(2, 2, .5), edge=.8)), "gumus": ("5a6270", "bcc6d2", "ffffff", dict(scale=1.8, edge=1.0, bump=.2))})
SAN, ZEM, KES = ("2a5c8c", "08101e"), ("9a6420", "1c0e06"), ("5c3a8a", "120a20")
V = lambda *a: Vector(a)
ICE, GOLD, SOR = "a8e4ff", "ffd078", "cfa0ff"

def place(objs, pos=(0, 0, 0), rot=(0, 0, 0), s=1.0): return [put(q, pos, rot, s) for q in objs]
def hand(l=1.0, w=.12, mat="mavi_c", loop=False, a=0.0, y=-.2, tail=.25):
    """Saat ibresi: kökü ortada, ucu yukarı; a: saat yönünde açı."""
    o = [shape([(-w * .3, -tail * l), (w * .3, -tail * l), (w * .25, l * .5), (w, l * .66), (w * .5, l * .8), (0, l), (-w * .5, l * .8), (-w, l * .66), (-w * .25, l * .5)], M(mat), .09, .03, smooth=False)]
    if loop: o.append(put(ring(w * 1.1, w * .35, M(mat)), (0, 0, l * .52)))
    return [put(q, (0, y, 0), (0, a, 0)) for q in o]
def dial(R=1.15, h=-.05, m=-.105, face="kadran_s", rim="pirinc", numbers=True, bow=True):
    """Köstekli saat. h, m: akrep ve yelkovanın açısı."""
    o = [put(lathe([(.02, .0), (R, .0), (R * 1.08, .1), (R * 1.04, .22), (R * .93, .24), (R * .92, .16), (.02, .16)], M(rim), 40, 0), (0, .1, 0), (H, 0, 0)), put(lathe([(R * .92, 0), (.02, .001)], M(face), 36, 0), (0, -.075, 0), (H, 0, 0))]
    if numbers: o += [put(block((.05 if k % 3 else .085, .04, .13 if k % 3 else .24), M("murekkep" if k else "kizil"), 0, 0, 0), (math.sin(q) * R * .76, -.1, math.cos(q) * R * .76), (0, q, 0)) for k, q in enumerate([math.tau * k / 12 for k in range(12)])]
    if h is not None: o += hand(R * .52, .13, a=h, y=-.14)
    if m is not None: o += hand(R * .78, .085, a=m, y=-.19)
    o.append(put(orb(.085, M("pirinc"), 2, 0), (0, -.2, 0)))
    if bow: o += [put(ring(.2, .06, M(rim)), (0, .02, R * 1.36)), put(block((.2, .18, .2), M(rim), 0, 0, .03), (0, .02, R * 1.13))]
    return o
def gear(R=.8, n=10, mat="pirinc", hub="mavi_c", thick=.22, pos=(0, 0, 0), rot=(0, 0, 0), hole=True):
    pts = [(math.cos(t) * R * w, math.sin(t) * R * w) for k in range(n) for t, w in ((math.tau * (k - .29) / n, .8), (math.tau * (k - .17) / n, 1.0), (math.tau * (k + .17) / n, 1.0), (math.tau * (k + .29) / n, .8))]
    o = [shape(pts, M(mat), thick, .035, smooth=False), put(ring(R * .52, R * .07, M(mat)), (0, -thick * .5, 0)), put(lathe([(R * .24, 0), (R * .2, .08), (.01, .1)], M(hub), 16, 0), (0, -thick * .5, 0), (H, 0, 0))]
    return place(o, pos, rot)
def coil(turns=3.4, a=.09, b=.055, r=.05, mat="mavi_c", n=70): return tube([(V(math.cos(t) * (a + b * t), 0, math.sin(t) * (a + b * t)), r) for t in [math.tau * turns * k / n for k in range(n + 1)]], M(mat), 8)
def spring(h=1.4, R=.42, turns=4.5, mat="mavi_c", r=.075): return tube([(V(math.cos(t) * R, math.sin(t) * R, -h / 2 + h * t / (math.tau * turns)), r) for t in [math.tau * turns * k / 90 for k in range(91)]], M(mat), 8)
def key(s=1.0): return [tube([(V(0, 0, -.5), .08), (V(0, 0, .1), .07)], M("demir"), 10)] + [put(ring(.22, .085, M("pirinc")), (q * .24, 0, .3), scale=(1.1, 1, .9)) for q in (-1, 1)]
def sparrow(s=1.0, a=0.0):
    o = [put(orb(.5, M("teneke"), 4, .01), (0, 0, 0), (0, .35, 0), (1.35, .8, .85)), put(orb(.34, M("teneke"), 4, .01), (.68, -.05, .42)), put(lathe([(.13, 0), (.0, .36)], M("altin"), 12, 0), (.95, -.05, .45), (0, 1.75, 0)), put(orb(.065, M("murekkep"), 2, 0), (.78, -.36, .5)), put(ring(.33, .05, M("kizil"), rot=(0, .9, 0)), (.42, -.02, .24)),
        shape([(-.5, .05), (-1.35, .1), (-1.25, -.12), (-1.42, -.3), (-.5, -.25)], M("teneke"), .08, .02, smooth=False), shape([(.15, .1), (-.2, .95), (-.55, 1.25), (-.6, .8), (-.85, .8), (-.6, .4), (-.8, .25), (-.3, -.1)], M("mavi_c"), .1, .03, smooth=False, pos=(0, -.36, 0)), put(orb(.06, M("pirinc"), 2, 0), (.02, -.46, .1))]
    return place(o + place(key(), (.1, .1, .62), s=.55), (0, 0, 0), (0, a, 0), s)
def turret(s=1.0, aim=-.35):
    o = [put(lathe([(.1, -.35), (.5, -.3), (.58, .0), (.52, .28), (.3, .5), (.05, .56)], M("pirinc"), 26, .003), (0, 0, .25)), put(ring(.57, .05, M("kizil"), rot=(0, 0, 0)), (0, 0, .02)), put(lathe([(.2, 0), (.22, .16), (.17, .4), (.2, .55), (.13, .56), (.12, .3)], M("demir"), 18, 0), (-.18, -.45, .2), (H, 0, aim))] + place(gear(.3, 8, thick=.12), (.55, -.1, .25), (0, 0, 1.1)) + place(key(), (.1, .3, .95), s=.6)
    o += [put(orb(.075, glow(GOLD, 3), 2, 0), (-.18 + q * .22, -.5, .5)) for q in (-1, 1)] + [tube([(V(0, 0, -.1), .09), (V(math.sin(t) * .55, -math.cos(t) * .3, -.45), .08), (V(math.sin(t) * .75, -math.cos(t) * .4, -1.1), .06)], M("pirinc"), 8) for t in (0, 2.1, 4.2)]
    return place(o, s=s)
def hands_pair(short="mavi_c", long_="mavi_c", trim="pirinc", grip="deri", extra=None):
    """WPN_016: akrep ve yelkovan yan yana, uçları yukarı; boy ~4,2."""
    def blade(x, l, w, loop, a):
        o = [shape([(-w * .22, -.9), (w * .22, -.9), (w * .2, l * .25), (w, l * .55), (w * .8, l * .75), (0, l), (-w * .8, l * .75), (-w, l * .55), (-w * .2, l * .25)] if not loop else [(-.06, -.9), (.06, -.9), (.05, .7), (.13, .85), (.05, 1.0), (.04, 1.45), (.1, 1.6), (0, l), (-.1, 1.6), (-.04, 1.45), (-.05, 1.0), (-.13, .85), (-.05, .7)], M(long_ if loop else short), .12, .04, smooth=False),
            tube([(V(0, 0, -.85), .085), (V(0, 0, -1.75), .08)], M(grip), 10, .004), put(lathe([(.1, 0), (.17, .06), (.17, .14), (.1, .2)], M(trim), 16, 0), (0, 0, -.98)), put(ring(.13, .055, M(trim), n=16), (0, 0, -1.9))]
        if loop: o.append(put(ring(.17, .055, M(long_), n=18), (0, -.02, .55)))
        else: o.append(put(orb(.1, M(trim), 2, 0), (0, -.08, l * .55)))
        return place(o, (x, -.05 if loop else .1, 0), (0, a, 0))
    return blade(-.2, 1.5, .3, False, -.1) + blade(.2, 2.15, .1, True, .07) + (extra or [])
def staff(pole="agac", trim="pirinc", bob="pirinc", face="kadran_s", extra=None):
    """WPN_017: sarkaç asa; boy ~4,2."""
    o = [tube([(V(-.12, .05, -2.05), .06), (V(-.12, .05, -.6), .075), (V(-.12, .05, .2), .065), (V(-.12, .05, 1.6), .085)], M(pole), 10, .006), cord([(-.12, 0, 1.55), (-.1, 0, 1.95), (.12, 0, 2.08), (.3, 0, 1.92), (.32, 0, 1.7)], M(trim), .075, 10), cord([(-.14, 0, 1.75), (-.3, 0, 1.95), (-.34, 0, 2.15)], M(trim), .05, 6)]
    o += [put(lathe([(.09, 0), (.13, .05), (.09, .1)], M(trim), 12, 0), (-.12, .05, z)) for z in (-.55, .15, 1.35)] + [tube([(V(.32, -.02, 1.7), .025), (V(.2, -.1, .72), .025)], M("mavi_c"), 6)]
    o += place([put(lathe([(.02, 0), (.3, .02), (.36, .07), (.3, .13), (.02, .16)], M(bob), 26, 0), (0, .08, 0), (H, 0, 0)), put(lathe([(.22, 0), (.02, .002)], M(face), 22, 0), (0, -.09, 0), (H, 0, 0))] + hand(.18, .05, "murekkep", a=-.1, y=-.12), (.17, -.12, .52))
    return o + (extra or [])

def skills(kit):
    r_, st, fl = kit.rays, kit.streaks, kit.flames
    back = lambda R=1.35, c=SOR, w=.05, a0=1.0, arc=.7: [put(ring(R, w, glow(c, 1.8), arc=arc, start=a0)), shape([(-.26, 0), (.26, 0), (0, .38)], glow(c, 2.2), .08, .02, smooth=False, pos=(math.cos(a0) * R, 0, math.sin(a0) * R), rot=(0, H - a0 + .15, 0))] # Geriye dönen ok
    big_hand = lambda s=1.0, a=0.0, m="mavi_c": place(hand(1.6, .2, m, True, tail=.35, y=0) + [put(ring(.17, .07, M("pirinc")), (0, 0, -.6)), put(orb(.12, M("pirinc"), 2, 0), (0, -.08, 0))], (0, 0, 0), (0, a, 0), s)
    return {
    "SKL_220": (SAN, lambda: place(big_hand(1.05), (-.35, 0, -.35), (0, .8, 0)) + st([((-1.45, .2, -.6), (-.6, .2, .0)), ((-1.0, .2, -1.25), (-.2, .2, -.5))], ICE) + [put(ring(1.25, .035, glow(ICE, 1.6), arc=.3, start=4.3))]),
    "SKL_221": (SAN, lambda: dial(.95, -.05, 1.9, bow=False) + [put(ring(R, w, glow(ICE, g)), (0, .2, 0)) for R, w, g in ((1.2, .03, 1.6), (1.42, .02, 1.0))] + [put(orb(r, glow("ffffff", 2.2), 2, 0), (x, -.5, z)) for x, z, r in ((-.95, .9, .05), (1.1, .5, .06), (.9, -1.0, .045), (-1.2, -.5, .055), (.2, 1.3, .04))]),
    "SKL_222": (SAN, lambda: [shape([(-1.4, -.75), (-.6, -.55), (.05, -.45), (.35, -.1), (.3, .2), (-.2, .25), (-.7, .1), (-1.45, .1)], M("ten_s"), .5, .2), shape([(-1.5, -.95), (-.95, -.8), (-.95, .3), (-1.5, .35)], M("komur"), .62, .15), put(block((.16, .7, 1.15), M("kizil"), 0, 1, .04), (-.92, 0, -.25)), tube([(V(.1, -.2, .1), .15), (V(.55, -.25, .2), .12), (V(.85, -.25, .02), .08)], M("ten_s"), 10), tube([(V(.1, -.2, -.35), .15), (V(.55, -.25, -.3), .12), (V(.85, -.25, -.08), .08)], M("ten_s"), 10)]
        + [tube([(V(.55, -.3, .75), .02), (V(.88, -.3, -.02), .035), (V(1.0, -.3, -.35), .008)], M("celik"), 6)] + place(gear(.26, 8, thick=.08), (1.05, -.3, -.62)) + [put(ring(.42, .02, glow(ICE, 1.4)), (1.05, -.1, -.62))]),
    "SKL_223": (SAN, lambda: dial(.95, None, 0.0) + r_(12, 1.15, 1.6, ICE, (0, .2, 0), .045) + [put(ring(1.3, .04, glow(ICE, 2)), (0, .15, 0)), tube([(V(0, -.05, 1.85), .2), (V(0, -.08, 1.5), .17)], M("ten_s"), 12)]),
    "SKL_224": (SAN, lambda: person((.55, -.2, 0), "komur", "kizil", False) + person((-.75, .5, 0), None, None, False) + st([((-.75, .1, .9), (.2, .1, .9)), ((-.6, .1, .3), (.15, .1, .3)), ((-.75, .1, -.3), (.1, .1, -.3)), ((-.6, .1, -.8), (.1, .1, -.8))], "ffffff")),
    "SKL_225": (SAN, lambda: dial(.85, None, None, bow=False) + hand(.65, .09, "kizil", a=.0, y=-.19) + hand(.62, .06, a=.32, y=-.15) + [put(ring(1.18, .06, glow(ICE, 2), arc=.09, start=1.0)), shape([(-.09, -.28), (.09, -.28), (.09, -.09), (.28, -.09), (.28, .09), (.09, .09), (.09, .28), (-.09, .28), (-.09, .09), (-.28, .09), (-.28, -.09), (-.09, -.09)], glow("ffffff", 2.2), .1, .02, smooth=False, pos=(.95, -.35, -.9), scale=1.15)]),
    "SKL_226": (SAN, lambda: dial(.9, .8, 2.4) + wing_pair(kit) + st([((-1.5, .3, -.9), (-.6, .3, -.9)), ((-1.4, .3, -1.2), (-.3, .3, -1.2)), ((.5, .3, -1.1), (1.4, .3, -1.1))], "ff8a78")),
    "SKL_227": (SAN, lambda: dial(1.2, bow=False) + [put(ring(1.45, .05, glow(ICE, 2.2)))] + r_(24, 1.5, 1.72, ICE, (0, .2, 0), .03) + [shape([(-.75, .95), (-.3, .4), (-.5, .1), (.02, -.3), (-.12, -.62), (.3, -1.05), (.05, -.6), (.2, -.25), (-.3, .12), (-.12, .42)], M("murekkep"), .05, .01, smooth=False, pos=(0, -.26, 0))]),
    "SKL_230": (ZEM, lambda: turret(1.25) + place(gear(.22, 8, thick=.09), (-1.15, -.6, -.2)) + st([((-.55, -.5, .1), (-.95, -.55, -.1))], GOLD)),
    "SKL_231": (ZEM, lambda: place(gear(1.15, 16, "demir", thick=.18), (0, 0, -1.0), (H * .82, 0, 0)) + [put(spring(1.25, .4), (0, 0, -.3))] + place([put(lathe([(.02, 0), (.75, 0), (.82, .08), (.75, .16), (.02, .18)], M("pirinc"), 30, 0)), put(ring(.5, .05, M("kizil"), rot=(0, 0, 0)), (0, 0, .18))], (.05, 0, .4), (.35, .18, 0)) + st([((-.8, .1, .6), (-1.0, .1, 1.4)), ((0, .1, .95), (0, .1, 1.65)), ((.85, .1, .6), (1.1, .1, 1.4))], GOLD)),
    "SKL_232": (ZEM, lambda: place(gear(.85, 12), (-.45, 0, -.45)) + place(gear(.5, 8, "demir", "pirinc"), (.72, -.02, .32), (0, .2, 0)) + place([put(lathe([(.02, 0), (.32, .02), (.34, .4), (.2, .55), (.05, .95), (.02, .95)], M("bakir_s" if "bakir_s" in p.TONES else "kizil"), 20, 0))], (.95, -.3, 1.75), (0, 3.6, 0), .8) + [put(orb(.12, glow("ffb84a", 1.4), 3, 0), (.32, -.45, .62), scale=(.8, .8, 1.3)), put(orb(.08, glow("ffb84a", 1.4), 3, 0), (.18, -.45, .2), scale=(.8, .8, 1.4))]),
    "SKL_233": (ZEM, lambda: [q for a, d, s in ((-.95, 1.25, .34), (-.5, 1.4, .4), (0, 1.45, .46), (.5, 1.4, .4), (.95, 1.25, .34)) for q in place(gear(s, 8, thick=.1), (math.sin(a) * d, -.1, math.cos(a) * d - .75), (0, a * 2, .3 * a))] + [put(orb(.3, M("ten_s"), 3, .02), (0, .1, -1.15), scale=(1.1, .9, .9)), shape([(-.45, -1.65), (.45, -1.65), (.36, -1.25), (-.36, -1.25)], M("kizil"), .5, .1)] + st([((math.sin(a) * .35, .1, math.cos(a) * .35 - .85), (math.sin(a) * .85, .1, math.cos(a) * .85 - .75)) for a in (-.9, -.45, 0, .45, .9)], GOLD)),
    "SKL_234": (ZEM, lambda: sparrow(1.0) + place(sparrow(.5, -.2), (-.95, .5, -1.0)) + [put(ring(.3, .04, glow("ff8a6a", 2)), (1.2, .1, -.85)), put(ring(.12, .04, glow("ff8a6a", 2)), (1.2, .1, -.85))]),
    "SKL_235": (ZEM, lambda: [put(block((2.4, 1.1, .16), M("agac"), .01, 1, .03), (0, 0, -1.15))] + [put(block((.14, 1.1, .7), M("agac"), .01, 1, .03), (s * 1.15, 0, -.85)) for s in (-1, 1)] + place(gear(.55, 10), (-.55, 0, -.35), (.2, .1, .2)) + place(gear(.36, 8, "demir", "pirinc"), (.35, -.15, -.6), (.1, 0, -.2)) + [put(spring(.9, .22, 4, r=.05), (.8, 0, -.2), (0, .25, 0))] + place(key(), (-.05, -.1, .55), (0, -.5, 0), .9) + place(hand(.8, .1, y=0), (.6, .1, .55), (0, .7, 0))),
    "SKL_236": (ZEM, lambda: [put(coil(3.6, .06, .057, .062), (0, 0, 0)), put(orb(.17, M("pirinc"), 3, 0)), put(ring(1.4, .08, M("pirinc")))] + r_(10, .15, .5, GOLD, (0, -.15, 0), .04) + place(key(), (0, -.35, 0), (0, .6, 0), .75)),
    "SKL_237": (ZEM, lambda: place(gear(1.2, 16, "demir", "pirinc", .2), (0, .3, -.35)) + [shape([(-1.2, .35), (-1.05, .15), (-.7, .75), (0, 1.0), (.7, .75), (1.05, .15), (1.2, .35), (.95, 1.1), (.25, 1.4), (-.25, 1.4), (-.95, 1.1)], M("pirinc"), .24, .06, smooth=False, pos=(0, -.1, 0), rot=(0, .12, 0))] + [put(block((.2, .3, .32), M("kizil"), 0, 1, .03), (x, -.12, z), (0, q, 0)) for x, z, q in ((-1.1, .38, -.3), (1.14, .1, .5))] + place(hand(1.5, .2, tail=.1, y=0), (0, -.3, 1.05), (0, math.pi + .35, 0)) + [put(ring(1.35, .05, glow(GOLD, 1.8), arc=.24, start=3.7), (0, -.2, .3))]),
    "SKL_240": (KES, lambda: person((.4, -.2, 0), "komur", "kizil") + person((-.5, .5, .1), None, None) + [put(ring(R, .035, glow(SOR, 1.4), arc=.3, start=2.6), (-.3, .4, .1)) for R in (1.1, 1.35)]),
    "SKL_241": (KES, lambda: back(1.25, a0=.6) + dial(.8, .3, -1.2, bow=False) + [put(orb(r, glow(SOR, 1.6), 2, 0), (math.cos(a) * 1.25, 0, math.sin(a) * 1.25)) for a, r in ((.25, .07), (.0, .05), (-.2, .035))]),
    "SKL_242": (KES, lambda: [q for dx, dz, a, m in ((-.15, .35, .16, "yesil"), (.1, 0, -.1, "mavi"), (0, -.35, .03, "mum")) for q in place(kit.envelope(m), (dx, -.25 * (1 - dz), dz), (0, a, 0), 1.15)] + [put(ring(.6, .045, M("kizil"), rot=(0, 0, 0), squash=.8), (0, -.2, 0), (0, H, 0)), put(ring(.17, .05, M("kizil")), (-.18, -.75, .05)), put(ring(.17, .05, M("kizil")), (.18, -.75, .05))]),
    "SKL_243": (KES, lambda: place(kit.skull(), (0, 0, -.1), s=1.1) + back(1.4, a0=1.2, arc=.8) + [shape([(-.05, 1.0), (.18, .5), (.0, .45), (.3, -.1), (-.1, .35), (.05, .42)], glow("ff6a4a", 2), .06, .01, smooth=False, pos=(.3, -.8, .0), scale=1.2)]),
    "SKL_244": (KES, lambda: place(big_hand(.95), (0, -.2, -.45)) + place(big_hand(.85, m="mor"), (-.35, .2, -.45), (0, -.62, 0)) + place(big_hand(.85, m="mor"), (.35, .2, -.45), (0, .62, 0)) + [put(orb(.16, glow(SOR, 2.4), 3, 0), (0, -.35, -1.1))] + r_(9, .2, .5, SOR, (0, -.3, -1.1), .03)),
    "SKL_245": (KES, lambda: [q for x, y, z, s in ((0, 0, .45, 2.4),) for q in place(kit.eye("6a4aa0"), (x, y, z), s=s)] + place(back(.55, a0=.9), (0, -.1, -.95)) + place(hand(.42, .08, "gumus", a=-.4, y=0), (0, -.15, -.95))),
    "SKL_246": (KES, lambda: [put(lathe([(.78, -.55), (.7, -.45), (.62, 0), (.5, .35), (.2, .55), (.08, .6), (.06, .72)], M("altin"), 30, 0), (0, 0, .05)), put(ring(.77, .05, M("pirinc"), rot=(0, 0, 0)), (0, 0, -.5)), put(orb(.15, M("demir"), 3, 0), (0, -.1, -.68)), put(ring(.16, .05, M("pirinc")), (0, 0, .9))] + [put(ring(R, .04, glow(SOR, 1.9 - .4 * k), arc=.2, start=s)) for k, R in enumerate((1.05, 1.3, 1.52)) for s in (-.62, 2.5)]),
    "SKL_247": (KES, lambda: r_(20, 1.0, 1.75, GOLD, (0, .5, 0), .045) + dial(1.0, -.05, -.21, bow=False) + [put(ring(1.2, .06, glow(SOR, 2), arc=.8, start=1.75)), shape([(-.24, 0), (.24, 0), (0, .36)], glow(SOR, 2.4), .08, .02, smooth=False, pos=(math.cos(1.75) * 1.2, -.05, math.sin(1.75) * 1.2), rot=(0, H, 0))]),
    }

def wing_pair(kit): return kit.wing((-.95, .1, .35), 1.0, "beyaz", -1) + [put(q, (0, 0, 0), (0, 0, math.pi)) for q in kit.wing((-.95, -.1, .35), 1.0, "beyaz", -1)]
def person(at, cloth, trim, armed=True):
    """Uzun ceketli silüet; cloth yoksa gölge."""
    m = M(cloth) if cloth else glow("6a48a8" if armed else "3a7ac0", 1.0)
    o = [put(orb(.33, M("ten_s") if cloth else m, 3, 0), (0, 0, 1.0), scale=(.9, .9, 1.1)), shape([(-.42, .6), (.42, .6), (.5, .0), (.75, -1.2), (.2, -1.0), (0, -1.25), (-.2, -1.0), (-.75, -1.2), (-.5, 0)], m, .34, .12), tube([(V(.4, 0, .5), .13), (V(.72, -.1, .0), .11), (V(.8, -.25, -.3), .08)], m, 8)]
    if cloth: o += [put(orb(.35, M("komur"), 3, .01), (0, .05, 1.08), scale=(.95, .95, 1.05)), shape([(-.16, .62), (.16, .62), (.06, -.2), (-.06, -.2)], M(trim), .4, .05), put(orb(.09, glow("ffd078", 2.4), 2, 0), (.02, -.27, .22))]
    if armed: o += place(hand(1.1, .13, "mavi_c" if cloth else "mor", tail=.1, y=0), (.82, -.3, -.3), (0, .5, 0))
    return place(o, at)

def items(kit):
    ribbon = lambda x=.0, z=-1.2: [shape([(-.06, 0), (-.3, -.55), (-.12, -.5), (0, -.12), (.14, -.55), (.3, -.48), (.06, 0)], M("kizil"), .05, .015, pos=(x, -.12, z)), put(ring(.1, .04, M("kizil"), rot=(0, 0, 0), n=14), (x, 0, z))]
    return {
    "ITM_171": lambda: hands_pair("demir", "demir", "demir"), "ITM_173": lambda: hands_pair("celik", "celik", "pirinc", "bez"), "ITM_175": lambda: hands_pair(), "ITM_177": lambda: hands_pair("gumus", "mavi_c", "gumus", "deri_koyu"),
    "ITM_179": lambda: hands_pair("mavi_c", "altin", "altin", "kizil", ribbon(.28, -1.0)),
    "ITM_172": lambda: staff(), "ITM_174": lambda: staff("deri_koyu", "celik", "agac"), "ITM_176": lambda: staff("demir", "demir", "demir", "pirinc"), "ITM_178": lambda: staff("gumus", "altin", "gumus", "mavi_c"),
    "ITM_180": lambda: staff("agac", "altin", "altin", "kadran_s", ribbon(-.12, .1) + [put(ring(.5, .025, glow(GOLD, 1.8)), (.17, .05, .52))]),
    }
