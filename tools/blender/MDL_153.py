#!/usr/bin/env python3
"""MDL_153 yol kenarı: on iki ulağın çizmeleri ve boş zarf (GDD 16, satır 1, 2, 6). Doku yok, esya atlası. python3 tools/blender/MDL_153.py
Kahramandan büyük durur: oyun kamerası uzaktır. Ön yüz -Y; çizme topuğundan devrilir."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *
from esya_boya import *
reset(153)
M = boya()

def cizme(high, ana, kat, lean):
    o = []
    leg = [(V(0, .05, .10), .085), (V(0, .05, .2), .078), (V(lean * .4, .055, high * .62), .092), (V(lean, .06, high), .112)]
    o.append(renk(tube(leg, M, 8, .008), ana))
    foot = renk(put(orb(1, M, 2, .06, scale=(.088, .2, .1)), (0, -.075, .1)), ana); o.append(foot)
    o.append(renk(put(solid((.17, .40, .045), M, .004, .012), (0, -.055, .022)), "koyu"))       # taban
    o.append(renk(put(solid((.15, .12, .05), M, .004, .01), (0, .09, .05)), "koyu"))            # topuk
    cuff = renk(put(lathe([(.108, 0), (.126, .012), (.122, .075), (.108, .085)], M, 8, .008), (lean, .06, high - .06)), kat); o.append(cuff)
    o.append(renk(put(ring(.092, .014, M, 8, 4), (lean * .3, .053, high * .42)), "koyu"))        # kayış
    o.append(renk(put(solid((.05, .02, .045), M, 0), (lean * .3, -.045, high * .42)), "pirinc"))  # toka
    for k in range(3): o.append(renk(put(solid((.10, .012, .014), M, 0), (0, -.045 - k * .035, .195 - k * .018), (.35, 0, .3 * (-1) ** k)), "ip"))
    o.append(renk(put(solid((.09, .05, .01), M, 0), (lean, .06, high + .018)), "koyu"))           # içi karanlık
    return o

def zarf(acik):
    w, h = .30, .20; o = [renk(plate([(-w, -h), (w, -h), (w, h), (-w, h)], .022, M, .006, under=True), "kagit")]
    if acik: # Kapağı kalkmış, içi boş.
        o.append(renk(put(plate([(-w * .96, 0), (w * .96, 0), (0, .24)], .01, M, under=True), (0, h, .016), (.75, 0, 0)), "sari_kagit"))
        o.append(renk(put(solid((w * 1.7, .03, .006), M, 0), (0, h - .02, .024)), "koyu"))
        o.append(renk(put(lathe([(.04, 0), (.035, .012)], M, 7, .004), (.02, -.03, .022)), "muhur"))
    else:
        for s in (-1, 1): o.append(renk(put(solid((.36, .012, .006), M, 0), (s * w * .5, h * .42, .023), (0, 0, s * .55)), "deri"))
        o.append(renk(put(lathe([(.055, 0), (.046, .016)], M, 8, .004), (0, .0, .022)), "muhur"))
    return o

parca = [join(cizme(.46, "deri", "deri_koyu", .015), "cizme_0"), join(cizme(.33, "deri_koyu", "keten", -.02), "cizme_1"), join(cizme(.40, "koyu", "deri", .01), "cizme_2"), join(zarf(True), "zarf_bos"), join(zarf(False), "zarf")]
export(parca, "assets/models/MDL_153.glb", 3200)
