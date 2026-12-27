"""MDL_026 Tümsek (boyanmış): dikenli, çatlak kabuklu; içinden yeşil ışık sızar. Klipler: idle run attack hit die."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(26)
HIDE = paint("kabuk", "0c0b12", "26222e", "5c5262", scale=2.4, crack=.8, bump=.7, edge=.9, stain="3a2a50")
HORN = paint("boynuz", "2a2028", "6b5a5c", "c9b8a0", scale=3, stroke=(3, 3, .5), edge=.8)
FACE = paint("yuz", "4a4650", "a49f9c", "e4dfd0", scale=2.6, crack=.6, edge=.7, stain="50445a")
EYE = light("goz", "3dff9a")
R = random.uniform
LEGS = {"on_sag": (-1, -1), "on_sol": (1, -1), "ark_sag": (-1, 1), "ark_sol": (1, 1)}
bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .05, .42)), "yuz": ("govde", (0, -.2, .45)), "cene": ("yuz", (0, -.3, .32)), "sirt": ("govde", (0, .12, .62))}
for n, (sx, sy) in LEGS.items(): bones[n] = ("govde", (sx * .24, sy * .22, .34)); bones[n + "2"] = (n, (sx * .37, sy * .22 - .04, .2))
arm = rig(bones)
o = [bind(put(orb(.42, HIDE, 3, .06, 3.2, scale=(1.05, 1, .85)), (0, .03, .42)), "govde")]
# Kemik maske: silüeti uzaktan okunur.
o.append(bind(put(orb(.27, FACE, 3, .012, scale=(1, .5, .82)), (0, -.31, .43), (.12, 0, 0)), "yuz"))
o += [bind(put(orb(.085, HIDE, 2, 0, scale=(.85, .5, 1.25)), (s * .11, -.425, .46), (0, s * .35, 0)), "yuz") for s in (-1, 1)]
eyes = [bind(put(orb(.05, EYE, 1, 0, scale=(.8, .5, 1.2)), (s * .11, -.462, .455), (0, s * .35, 0)), "yuz") for s in (-1, 1)]
for k in range(5):
    x = (k - 2) * .065; o.append(bind(tube([(Vector((x, -.41, .3)), .022), (Vector((x, -.43, .21 + abs(k - 2) * .015)), .003)], FACE, 4), "yuz"))
# Alt çene: saldırınca açılır.
o.append(bind(put(orb(.17, HIDE, 2, .01, scale=(1, .75, .38)), (0, -.32, .235)), "cene"))
for k in range(4):
    x = (k - 1.5) * .07; o.append(bind(tube([(Vector((x, -.41, .25)), .018), (Vector((x, -.44, .33)), .003)], FACE, 4), "cene"))
for s in (-1, 1): # Eğri boynuzlar
    o.append(bind(tube([(Vector((s * .2, -.15, .68)), .085), (Vector((s * .36, -.2, .84)), .065), (Vector((s * .4, -.3, 1.0)), .04), (Vector((s * .34, -.4, 1.1)), .006)], HORN, 6, .008), "yuz"))
for k in range(17): # Sırt dikenleri
    a, t = R(-.2, math.pi + .2), R(.25, 1.25); d = Vector((math.cos(a) * math.sin(t), math.sin(a) * math.sin(t) + .1, math.cos(t))).normalized()
    p = Vector((0, .05, .42)) + Vector((d.x * .4, d.y * .38, d.z * .33)); o.append(bind(tube([(p, .055), (p + d * .16 + Vector((0, .03, 0)), .035), (p + d * R(.24, .38) + Vector((0, .1, 0)), .003)], HORN if k % 3 == 0 else HIDE, 4), "sirt"))
for n, (sx, sy) in LEGS.items(): # Bacak ve pençe
    f = Vector((sx * .32, sy * .24 - .02, 0)); o.append(bind(tube([(f + Vector((-sx * .12, 0, .34)), .1), (f + Vector((sx * .06, -.02, .2)), .078), (f + Vector((sx * .05, -.05, .03)), .06)], HIDE, 6), chain([n, n + "2"], .05)))
    for k in (-1, 0, 1): o.append(bind(tube([(f + Vector((sx * .05 + k * .045, -.08, .05)), .024), (f + Vector((sx * .05 + k * .06, -.17, .01)), .003)], HORN, 3), n + "2"))
body = join(o, "tumsek")
bake([body], "tumsek", 512, 8 if FAST else 12)

def idle(t):
    s = wave(t); p = {"govde.p": (0, 0, .015 * s), "govde": (.02 * wave(t, 1, .2), 0, 0), "yuz": (.04 * wave(t, 1, -.2), 0, .12 * wave(t, 1, .1)), "cene": (.06 + .06 * s, 0, 0), "sirt": (.04 * s, 0, 0)}
    for n, (sx, _) in LEGS.items(): p[n] = (0, -sx * .03 * s, 0)
    return p
def run(t):
    """Çapraz adım: hızlı, sinsi koşu."""
    p = {"govde.p": (0, 0, .03 + .04 * wave(t, 2)), "govde": (.07 * wave(t, 2, .2), .08 * wave(t), .08 * wave(t, 1, .25)), "yuz": (-.06 * wave(t, 2, .2), 0, -.12 * wave(t, 1, .25)), "cene": (.1 + .08 * wave(t, 2), 0, 0), "sirt": (.08 * wave(t, 2, -.15), 0, 0)}
    for n, (sx, sy) in LEGS.items():
        q = 0 if sx * sy > 0 else .5; p[n] = (-.7 * wave(t, 1, q), -sx * .45 * max(0, wave(t, 1, q + .25)), 0); p[n + "2"] = (.25 * wave(t, 1, q + .2), 0, 0)
    return p
def attack(t):
    """Geri çekilir, ağzını açıp atılır, boynuzuyla kaldırır."""
    v = key(t, (0, 0), (.3, -.7), (.5, 1), (.68, .6), (1, 0)); m = key(t, (0, 0), (.32, 1), (.5, 1), (.56, 0), (1, 0))
    p = {"govde.p": (0, -.3 * v, .05 * abs(v)), "govde": (.35 * v, 0, 0), "yuz": (-.35 * v - .25 * key(t, (.5, 0), (.68, 1), (1, 0)), 0, 0), "cene": (.95 * m, 0, 0), "sirt": (-.2 * v, 0, 0)}
    for n, (sx, sy) in LEGS.items(): p[n] = ((-.7 if sy < 0 else .35) * v, -sx * (.5 * max(0, v) if sy < 0 else 0), 0)
    return p
def hit(t):
    v = key(t, (0, .4), (.25, 1), (1, 0)); p = {"govde.p": (0, .13 * v, .06 * v), "govde": (-.4 * v, .15 * v, .2 * v), "yuz": (-.3 * v, 0, .2 * v), "cene": (.7 * v, 0, 0), "sirt": (.35 * v, 0, 0)}
    for n, (sx, sy) in LEGS.items(): p[n] = (-.5 * v, -sx * .5 * v, 0)
    return p
def die(t):
    """Havalanıp sırtüstü devrilir, bacakları büzülür."""
    v = key(t, (0, 0), (.55, 1)); up = key(t, (0, 0), (.25, 1), (.55, 0)); j = key(t, (.55, 0), (.66, 1), (.8, 0)); c = key(t, (.5, 0), (1, 1))
    p = {"govde.p": (0, .25 * v, .28 * up + .05 * j + .02 * v), "govde": (0, 2.75 * v, .3 * v), "yuz": (-.25 * c, 0, 0), "cene": (.8 * v, 0, 0), "sirt": (.2 * j, 0, 0)}
    for n, (sx, sy) in LEGS.items(): p[n] = (-.4 * up, sx * .75 * c - sx * .6 * up, 0); p[n + "2"] = (0, sx * .8 * c, 0)
    return p
for n, sec, f in (("idle", 1.6, idle), ("run", .5, run), ("attack", .5, attack), ("hit", .27, hit), ("die", .8, die)): clip(arm, n, sec, f)
export_rig(arm, join([body] + eyes, "tumsek"), "assets/models/MDL_026.glb", 2600)
