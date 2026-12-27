"""MDL_025 Kurye (boyanmış). Parça adları MDL_001 ile aynı: animasyonlar ortak. Ön yüz -Y, sağ el -X."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *

FAST = "--hizli" in sys.argv
reset(25)
CLOAK = paint("pelerin", "2e0a10", "85201f", "c74a30", scale=1.6, stroke=(2.2, 2.2, 0.35), bump=.3, edge=.55, stain="5a1030")
INNER = paint("ic", "08070c", "14111a", "221c28", scale=2, edge=.1)
WOOL = paint("atki", "7a2216", "c0492a", "ef8a4a", scale=3, stroke=(3, 3, .5), edge=.5)
LEATHER = paint("deri", "1f1512", "4a3226", "7d5a40", scale=3, edge=.7)
PARCEL = paint("koli", "5e4126", "a87c49", "d8b077", scale=2, stroke=(.6, 3, 3), stain="6a3a20", edge=.7)
ROPE = paint("ip", "4b3a26", "8f7750", "cbb588", scale=6, edge=.5)
WOOD = paint("asa", "2a1c18", "5b4133", "927056", scale=3, stroke=(3, 3, .3), edge=.7)
IRON = paint("demir", "0f1016", "2b2d38", "74727c", scale=3, edge=.9)
SEAL = paint("muhur", "6a0f14", "b02024", "e8605a", scale=5, edge=.6)
EYE, FIRE = light("goz", "ffe9b0"), light("alev", "ffc861")
R = random.uniform

def cloth(prof, folds, deep, mat, sides=30, hem=.07, squash=.9, open_front=0.0):
    """Kıvrımlı kumaş: alt kenar yırtık."""
    bm = bmesh.new(); rings = []; tear = [R(-hem, hem * .6) for _ in range(sides)]
    for n, (r, z) in enumerate(prof):
        k_ = 1 - n / (len(prof) - 1); ring = []
        for k in range(sides):
            a = math.tau * k / sides
            w = 1 + deep * k_ * math.sin(a * folds + n * .3) + deep * .5 * k_ * math.sin(a * (folds * 2 + 1))
            front = max(0, -math.sin(a)) ** 6 * open_front * k_
            ring.append(bm.verts.new((math.cos(a) * r * w, math.sin(a) * r * w * squash, z + (tear[k] if n == 0 else 0) + front)))
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for k in range(sides): bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    bm.faces.new(rings[-1]); bm.faces.new(list(reversed(rings[0])))
    return make(bm, mat, .006, sharp=75)

P, L = {}, {}
P["govde"] = join([
    cloth([(.47, .2), (.43, .38), (.36, .62), (.29, .86), (.22, 1.06), (.15, 1.14)], 7, .1, CLOAK, open_front=.16),
    cloth([(.37, .74), (.35, .86), (.27, 1.0), (.17, 1.13)], 6, .09, CLOAK, 26, .05),
    put(lathe([(.33, .2), (.3, .5)], INNER, 14, 0), (0, 0, .05)),
    put(lathe([(.2, 0), (.25, .05), (.24, .12), (.17, .17)], WOOL, 14, .015, 5), (0, 0, 1.03)),
    tube([(Vector((.12, .2, 1.1)), .06), (Vector((.2, .42, 1.0)), .07), (Vector((.24, .62, .82)), .075), (Vector((.22, .78, .7)), .02)], WOOL, 5),
    tube([(Vector((.02, .22, 1.08)), .05), (Vector((.05, .4, .9)), .06), (Vector((.02, .52, .66)), .065), (Vector((.05, .6, .5)), .015)], WOOL, 5),
    put(orb(.05, IRON, 2, 0), (0, -.24, 1.08)),
], "govde")
# Kukuleta: sivri ve geriye düşen uç; içi karanlık, yalnız gözler görünür.
rim = [Vector((math.cos(a) * .215, -.215 - .02 * math.sin(a), 1.33 + math.sin(a) * .235)) for a in [math.tau * k / 14 for k in range(15)]]
P["kafa"] = join([
    put(orb(.31, CLOAK, 4, .02, 3, scale=(.98, 1.0, 1.0)), (0, .03, 1.36)),
    tube([(Vector((0, .08, 1.58)), .2), (Vector((0, .2, 1.72)), .12), (Vector((.02, .36, 1.76)), .07), (Vector((.05, .5, 1.68)), .03), (Vector((.06, .56, 1.58)), .008)], CLOAK, 9),
    put(orb(.225, INNER, 3, 0, scale=(.95, .55, 1.05)), (0, -.17, 1.33)),
    tube([(p, .035) for p in rim], CLOAK, 6),
], "kafa")
L["kafa"] = join([put(orb(.045, EYE, 2, 0, scale=(.8, .5, 1.5)), (s * .085, -.287, 1.35), (0, s * -.12, 0)) for s in (-1, 1)], "kafa_i")
for s, n in ((1, "sol"), (-1, "sag")):
    P["ayak_" + n] = join([put(lathe([(.075, .1), (.085, .3), (.07, .45)], LEATHER, 8, .008), (s * .13, 0, 0)), put(block((.17, .3, .15), LEATHER, .012, 1, .045), (s * .13, -.05, .08)), put(block((.18, .32, .035), INNER, 0, 0, .01), (s * .13, -.05, .02))], "ayak_" + n)
def arm(s):
    return [tube([(Vector((s * .2, 0, 1.02)), .1), (Vector((s * .32, -.02, .88)), .115), (Vector((s * .4, -.06, .72)), .145), (Vector((s * .41, -.07, .69)), .13)], CLOAK, 10, .008), put(orb(.075, LEATHER, 2, .006), (s * .42, -.09, .65))]
P["kol_sol"] = join(arm(1), "kol_sol")
cage = [put(lathe([(.1, 0), (.11, .02), (.1, .035)], IRON, 6, 0), (-.5, -.3, 1.36)), put(lathe([(.125, 0), (.09, .07), (.03, .13), (.015, .17)], IRON, 6, 0), (-.5, -.3, 1.6))]
for k in range(6):
    a = math.tau * k / 6; p = Vector((-.5 + math.cos(a) * .09, -.3 + math.sin(a) * .09, 1.38)); cage.append(tube([(p, .009), (p + Vector((0, 0, .23)), .009)], IRON, 4))
P["kol_sag"] = join(arm(-1) + cage + [
    tube([(Vector((-.45, -.1, .02)), .03), (Vector((-.47, -.11, .5)), .034), (Vector((-.45, -.1, 1.0)), .032), (Vector((-.48, -.1, 1.45)), .036), (Vector((-.46, -.08, 1.8)), .034), (Vector((-.47, -.14, 1.98)), .032), (Vector((-.49, -.26, 1.99)), .026), (Vector((-.5, -.31, 1.9)), .015)], WOOD, 7, .012),
    tube([(Vector((-.5, -.3, 1.92)), .009), (Vector((-.5, -.3, 1.76)), .009)], IRON, 4), put(lathe([(.045, 0), (.045, .1)], LEATHER, 8, .004), (-.46, -.105, .6))], "kol_sag")
L["kol_sag"] = put(orb(.065, FIRE, 2, 0, scale=(1, 1, 1.35)), (-.5, -.3, 1.485)); 
def rope(pts): return tube([(Vector(p), .016) for p in pts], ROPE, 5)
x, y0, y1, z0, z1 = .325, .235, .625, .62, 1.18
P["koli"] = join([put(block((.62, .37, .54), PARCEL, .014, 2, .025), (0, .43, .9), (.04, 0, .03)),
    rope([(-x, y0, .9), (x, y0, .9), (x, y1, .91), (-x, y1, .91), (-x, y0, .9)]), rope([(.02, y0, z0), (.02, y0, z1), (.03, y1, z1), (.03, y1, z0), (.02, y0, z0)]),
    put(lathe([(.055, 0), (.05, .02)], SEAL, 10, .006), (.03, .63, .92), (-math.pi / 2, 0, 0)), put(block((.16, .012, .11), WOOL, 0, 0, .004), (-.17, .622, 1.03), (0, .15, 0)),
    put(block((.34, .2, .14), LEATHER, .01, 1, .02), (.05, .42, 1.25), (0, 0, .15)), rope([(-.09, .31, 1.3), (.05, .45, 1.33), (.2, .53, 1.3)]),
    tube([(Vector((-.2, .24, 1.12)), .03), (Vector((-.24, .02, 1.12)), .03), (Vector((-.2, -.18, .95)), .028)], LEATHER, 5), tube([(Vector((.2, .24, 1.12)), .03), (Vector((.24, .02, 1.12)), .03), (Vector((.2, -.18, .95)), .028)], LEATHER, 5)], "koli")
bake(list(P.values()), "kurye", 512 if FAST else 1024, 8 if FAST else 12)
for n, l in L.items(): P[n] = join([P[n], l], n)
for n, p in {"govde": (0, 0, .45), "kafa": (0, 0, 1.12), "ayak_sol": (.13, 0, .45), "ayak_sag": (-.13, 0, .45), "kol_sol": (.26, 0, 1.04), "kol_sag": (-.26, 0, 1.04), "koli": (0, .25, .9)}.items(): pivot(P[n], p)
export(list(P.values()), "assets/models/MDL_025.glb", 9000)
