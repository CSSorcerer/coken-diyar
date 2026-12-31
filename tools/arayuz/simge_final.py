"""Final Notice eşyalarının simgeleri (ITM_240-245, yalnız Hell'den düşer). Hepsinde siyah kenarlı kâğıt ya da kara mum vardır.
Ayrı küçük atlasta durur (atlas.py --kahraman SON -> kahraman_SON.webp); simgeler.py kullanır."""
from simge_zorluk import *

def card(w=.6, h=.42, mat="beyaz"):
    """Siyah kenarlı kart: merkezde, öne bakar."""
    return [block((w, .06, h), M(mat), .003, 1, .01), put(block((w * 1.12, .05, h * .13), M("murekkep"), 0, 0, .006), (0, -.02, h / 2)), put(block((w * 1.12, .05, h * .13), M("murekkep"), 0, 0, .006), (0, -.02, -h / 2)),
        put(block((w * .1, .05, h * 1.1), M("murekkep"), 0, 0, .006), (w / 2, -.02, 0)), put(block((w * .1, .05, h * 1.1), M("murekkep"), 0, 0, .006), (-w / 2, -.02, 0))]
def ink(pts, r=.02, mat="murekkep"): return cord(pts, M(mat), r)

def items(kit):
    knock = lambda x, y, z, r: [put(ring(r, .02, glow("ffb050", 1.5), arc=.3, start=2.2), (x, y, z)), put(ring(r * 1.5, .018, glow("ffb050", 1.0), arc=.26, start=2.3), (x, y, z))]
    return {
    "ITM_240": lambda: at([put(block((1.3, .8, .78), M("demir"), .012, 2, .08), (0, 0, 1.3)), put(lathe([(.46, 0), (.48, .12), (.43, .2), (.02, .2)], M("murekkep"), 26, .012), (-.68, 0, 1.3), (0, -H, 0))] + [put(block((.2, .9, .86), M("kagit"), .002, 0, .03), (x, 0, 1.3)) for x in (-.18, .1, .38)] + [ink([(x - .05, -.47, 1.5), (x + .05, -.47, 1.36), (x - .04, -.47, 1.12)], .03) for x in (-.18, .1, .38)]
        + [put(ring(.5, .03, glow("ff5030", 1.8), rot=(0, H, 0)), (-.9, 0, 1.3)), cord([(0, 0, .95), (.03, 0, .2), (0, 0, -.7), (.02, 0, -1.75)], M("agac"), .12, 10)] + [put(ring(.14, .045, M("murekkep"), rot=(0, .25, 0), n=14), (0, 0, -.5 + k * .09)) for k in range(9)] + [put(lathe([(.02, -.2), (.16, 0), (.15, .14)], M("celik"), 12, 0), (0, 0, -1.78))] + at(card(.5, .36), (.42, -.3, .45), (0, .3, 0)), (0, 0, 0), (0, .42, 0)),
    "ITM_241": lambda: kit.coat("gri", "murekkep", False, "celik", True) + [put(block((.1, .05, .035), M("beyaz"), 0, 0, .006), (-.4 + k * .15, -.42, -.02)) for k in range(6)] + [ink([(-.36, -.44, .04), (-.28, -.45, .2), (-.2, -.44, .02), (-.1, -.45, .14), (-.04, -.44, .02)], .022, "kizil")] + at(card(.44, .56), (.36, -.44, -.62), (0, .14, 0)) + [ink([(.26, -.5, -.76), (.48, -.5, -.72)], .016)] + seal(-.38, -.42, .42, .13, "murekkep"),
    "ITM_242": lambda: kit.finger_ring("celik", lambda: at([lathe([(.33, 0), (.35, .06), (.3, .1), (.02, .1)], M("celik"), 26, .02)] + [put(block((.44, .05, .03), M("murekkep"), 0, 0, .006), (0, -.02 + d, .115), (0, 0, .25)) for d in (-.12, 0, .12)] + [put(block((.62, .06, .035), M("kizil"), 0, 0, .008), (0, 0, .13), (0, 0, -.6))], (0, -.1, .3), (H * .85, 0, 0), 1.15) + [put(ring(.62, .016, glow("9ab8f0", 1.6), arc=.6, start=.4), (0, .1, .1))]),
    "ITM_243": lambda: kit.boots("deri", "deri_koyu", "murekkep", "beyaz", lambda: [q for s, x, y in ((1, .98, .32), (1, 1.36, -.25)) for q in [put(orb(.11, M("kemik"), 2, .04), (x - .62, y - .3, -.38), scale=(1.3, .6, .8))]] + knock(1.2, -.6, -.3, .22) + at(card(.42, .3), (-.42, -.18, .98), (0, -.2, 0), .9) + number("3", .02, -.56, .55, .7, "beyaz")),
    "ITM_244": lambda: kit.amulet(at(card(.86, .6, "kagit"), (0, 0, -.32)) + [ink([(-.36, -.08, -.06), (0, -.11, -.36), (.36, -.08, -.06)], .018)] + at([put(ring(.17, .022, M("kizil")), (0, 0, 0)), put(ring(.11, .014, M("kizil")), (0, 0, 0))], (.2, -.1, -.42)) + at([shape([(-.3, .05), (.12, .05), (.12, .13), (.3, 0), (.12, -.13), (.12, -.05), (-.3, -.05)], M("kizil"), .04, .008, smooth=False)], (-.12, -.12, -.46), (0, math.pi + .15, 0), .8) + [put(ring(.56, .02, glow("ff6a40", 1.3)), (0, .08, -.32))], "ip"),
    "ITM_245": lambda: kit.cap("gece", "murekkep", "altin", lambda: at(card(.42, .3), (.5, -.62, .32), (0, .2, .5)) + [put(ring(.13, .02, M("murekkep")), (0, -.84, .1)), tube([(V(0, -.87, .1), .018), (V(0, -.87, .19), .012)], M("murekkep"), 5), tube([(V(0, -.87, .1), .018), (V(.06, -.87, .06), .012)], M("murekkep"), 5), put(ring(.27, .02, glow("ffc060", 1.8)), (0, -.8, .1))]),
    }
