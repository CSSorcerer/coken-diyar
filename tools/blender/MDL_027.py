"""MDL_027 Gözcü (boyanmış): süzülen yırtık kefen, kukuletada tek göz, uzun kemik eller. Klipler: idle run attack hit die."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(27)
SHROUD = paint("kefen", "0b1a20", "1f4048", "4f8583", scale=2, stroke=(2.4, 2.4, .3), bump=.35, edge=.7, stain="16304a")
DARK = paint("ic", "05070a", "0c1216", "182226", scale=2, edge=.1)
BONE = paint("kemik", "4a4650", "a49f9c", "e4dfd0", scale=3.4, crack=.5, edge=.7, stain="50445a")
IRON = paint("demir", "14161c", "383c46", "8a8a8c", scale=4, edge=.9)
EYE, PUPIL = light("goz", "3dff9a"), light("bebek", "062013")
R = random.uniform
arm = rig({
    "kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, .95)), "kafa": ("govde", (0, .02, 1.2)), "goz": ("kafa", (0, -.24, 1.4)), "uc": ("kafa", (0, .2, 1.68)),
    "kol_sol": ("govde", (.24, 0, 1.12)), "dirsek_sol": ("kol_sol", (.5, -.06, .92)), "el_sol": ("dirsek_sol", (.56, -.26, .68)),
    "kol_sag": ("govde", (-.24, 0, 1.12)), "dirsek_sag": ("kol_sag", (-.5, -.06, .92)), "el_sag": ("dirsek_sag", (-.56, -.26, .68)),
    "etek": ("govde", (0, .03, .72)), "etek2": ("etek", (0, .08, .46)),
})
def shroud(prof, folds, deep, sides, hem, back):
    """Aşağı indikçe daralan ve geriye savrulan yırtık kumaş. back: alt ucun geriye kayması."""
    bm = bmesh.new(); rings = []; tear = [R(-hem, hem) * (1 if k % 2 else .2) for k in range(sides)]; low, high = prof[0][1], prof[-1][1]
    for n, (r, z) in enumerate(prof):
        d = 1 - (z - low) / (high - low); ring = []
        for k in range(sides):
            a = math.tau * k / sides; w = 1 + deep * d * math.sin(a * folds + n * .4)
            ring.append(bm.verts.new((math.cos(a) * r * w, math.sin(a) * r * w * .85 + back * d * d, z + (tear[k] if n == 0 else 0))))
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for k in range(sides): bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    bm.faces.new(rings[-1]); bm.faces.new(list(reversed(rings[0])))
    return make(bm, SHROUD, .008, sharp=70)
o = [bind(shroud([(.13, .1), (.2, .28), (.27, .46), (.31, .66), (.33, .84), (.31, 1.0), (.24, 1.14), (.15, 1.22)], 5, .2, 18, .13, .2), chain(["govde", "etek", "etek2"], .12)),
    bind(shroud([(.4, .84), (.38, .95), (.3, 1.09), (.17, 1.22)], 6, .12, 18, .07, .03), "govde"),
    # Kukuleta ve geriye kıvrılan ucu.
    bind(put(orb(.3, SHROUD, 3, .02, 3, scale=(.95, 1, 1.05)), (0, .04, 1.42)), "kafa"),
    bind(tube([(Vector((0, .08, 1.6)), .2), (Vector((0, .2, 1.74)), .13), (Vector((-.02, .38, 1.8)), .07), (Vector((-.05, .54, 1.74)), .008)], SHROUD, 7), chain(["kafa", "uc"], .08)),
    bind(put(orb(.225, DARK, 2, 0, scale=(.95, .55, 1.08)), (0, -.16, 1.4)), "kafa")]
rim = [Vector((math.cos(a) * .215, -.2 - .03 * math.sin(a), 1.4 + math.sin(a) * .245)) for a in [math.tau * k / 12 for k in range(13)]]
o.append(bind(tube([(p, .034) for p in rim], SHROUD, 5), "kafa"))
for s in (-1, 1): # Kukuletadan çıkan kırık boynuz dallar
    o.append(bind(tube([(Vector((s * .2, .02, 1.6)), .05), (Vector((s * .34, .04, 1.76)), .038), (Vector((s * .37, -.02, 1.95)), .024), (Vector((s * .3, -.06, 2.08)), .004)], BONE, 5), "kafa"))
    o.append(bind(tube([(Vector((s * .35, .03, 1.79)), .026), (Vector((s * .47, .05, 1.89)), .003)], BONE, 4), "kafa"))
for s, n in ((1, "sol"), (-1, "sag")):
    o.append(bind(tube([(Vector((s * .16, .02, 1.12)), .09), (Vector((s * .34, -.02, 1.04)), .1), (Vector((s * .5, -.06, .92)), .105), (Vector((s * .54, -.15, .8)), .13), (Vector((s * .555, -.2, .74)), .115)], SHROUD, 8, .01), chain(["govde", "kol_" + n, "dirsek_" + n], .07), 8))
    o.append(bind(put(orb(.06, BONE, 1, .005), (s * .56, -.27, .67)), "el_" + n))
    for k in range(4): # Uzun parmaklar
        x = s * (.56 + (k - 1.5) * .04); o.append(bind(tube([(Vector((x, -.29, .66)), .02), (Vector((x + s * (k - 1.5) * .02, -.38, .56)), .017), (Vector((x + s * (k - 1.5) * .025, -.38, .42)), .003)], BONE, 4), "el_" + n))
# Boynunda zincir ve asma kilit
for k in range(9):
    a = math.pi + math.pi * k / 8; o.append(bind(put(block((.05, .022, .032), IRON, 0, 0, .008), (math.cos(a) * .29, math.sin(a) * .3 - .03, 1.12 - .1 * math.sin(math.pi * k / 8)), (0, 0, a + math.pi / 2)), "govde"))
o.append(bind(put(block((.1, .045, .1), IRON, .004, 0, .014), (0, -.36, .97)), "govde"))
eye = [bind(put(orb(.125, EYE, 2, 0, scale=(1, .55, 1)), (0, -.25, 1.4)), "goz"), bind(put(orb(.05, PUPIL, 1, 0, scale=(.55, .4, 1.5)), (0, -.312, 1.4)), "goz")]
body = join(o, "gozcu")
bake([body], "gozcu", 512, 8 if FAST else 12)

def float_(t, up=0.0, lag=0.0):
    s = wave(t); return {"govde.p": (0, 0, up + .06 * s), "govde": (0, .03 * wave(t, 1, .2), 0), "kafa": (.03 * s, 0, 0), "uc": (lag * .6 + .1 * wave(t, 1, -.2), 0, .1 * s), "etek": (lag + .10 * wave(t, 1, -.15), .06 * s, 0), "etek2": (lag + .2 * wave(t, 1, -.3), .1 * wave(t, 1, -.2), 0)}
def idle(t):
    s = wave(t, 1, -.1); p = float_(t); g = key(t, (.1, 0), (.25, 1), (.45, 1), (.6, -1), (.8, -1), (.95, 0))
    p.update({"kafa": (.03 * s, 0, .22 * g), "goz.p": (.03 * g, 0, 0)})
    for n, k in (("sol", 1), ("sag", -1)): p["kol_" + n] = (.08 * s, -k * .06 * s, 0); p["dirsek_" + n] = (-.12 * s, 0, 0); p["el_" + n] = (.2 * wave(t, 1, -.3), 0, 0)
    return p
def run(t):
    s = wave(t); p = float_(t, .03, .42); p["govde"] = (.24, .05 * s, 0); p["kafa"] = (-.2, 0, 0)
    for n, k in (("sol", 1), ("sag", -1)): p["kol_" + n] = (-.5 + .12 * k * s, 0, 0); p["dirsek_" + n] = (-.2, 0, 0); p["el_" + n] = (.5 + .15 * wave(t, 1, -.2), 0, 0)
    return p
def attack(t):
    """Kolları açılıp göz büyür, sonra öne patlatır."""
    c = key(t, (0, 0), (.5, 1), (.62, 0)); v = key(t, (.5, 0), (.64, 1), (1, 0)); p = float_(t)
    p.update({"govde": (-.22 * c + .32 * v, 0, 0), "govde.p": (0, .1 * c - .16 * v, .12 * c), "kafa": (-.12 * c + .1 * v, 0, 0), "goz.s": 1 + .45 * c - .25 * v, "uc": (.4 * c - .5 * v, 0, 0), "etek": (-.2 * c + .4 * v, 0, 0), "etek2": (-.2 * c + .6 * v, 0, 0)})
    for n, k in (("sol", 1), ("sag", -1)): p["kol_" + n] = (-.5 * c - 1.35 * v, -k * .75 * c, 0); p["dirsek_" + n] = (-.7 * c, 0, 0); p["el_" + n] = (-.6 * c - .7 * v, 0, 0)
    return p
def hit(t):
    v = key(t, (0, .4), (.25, 1), (1, 0)); p = {"govde.p": (0, .16 * v, .05 * v), "govde": (-.42 * v, 0, .3 * v), "kafa": (-.3 * v, 0, .2 * v), "goz.s": 1 - .45 * v, "uc": (.6 * v, 0, 0), "etek": (-.5 * v, 0, 0), "etek2": (-.4 * v, 0, 0)}
    for n, k in (("sol", 1), ("sag", -1)): p["kol_" + n] = (-.6 * v, -k * .6 * v, 0); p["el_" + n] = (-.6 * v, 0, 0)
    return p
def die(t):
    """Göz söner, kefen içi boşalmış gibi yere serilir."""
    up = key(t, (0, 0), (.22, 1), (.45, 0)); d = key(t, (.2, 0), (.75, 1)); tip = key(t, (.45, 0), (.95, 1))
    p = {"govde.p": (0, -.1 * tip, .14 * up - .62 * d - .1 * tip), "govde": (-.25 * up + 1.15 * tip, 0, .2 * tip), "kafa": (-.4 * up + .35 * tip, 0, .3 * tip), "goz.s": max(.05, 1 + .5 * up - d), "uc": (.5 * up - .5 * tip, 0, 0), "etek": (.9 * d, 0, 0), "etek2": (.7 * d - .2 * tip, 0, 0)}
    for n, k in (("sol", 1), ("sag", -1)): p["kol_" + n] = (-1.0 * up - 1.3 * tip, -k * (.9 * up + .35 * tip), 0); p["dirsek_" + n] = (.3 * tip, 0, 0); p["el_" + n] = (-.7 * tip, 0, 0)
    return p
for n, sec, f in (("idle", 2.4, idle), ("run", 1.0, run), ("attack", .8, attack), ("hit", .27, hit), ("die", .9, die)): clip(arm, n, sec, f)
export_rig(arm, join([body] + eye, "gozcu"), "assets/models/MDL_027.glb", 2200)
