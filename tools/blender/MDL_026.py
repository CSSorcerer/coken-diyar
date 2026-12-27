"""MDL_026 Tümsek (boyanmış): dikenli, çatlak kabuklu; içinden yeşil ışık sızar."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *

FAST = "--hizli" in sys.argv
reset(26)
HIDE = paint("kabuk", "0c0b12", "26222e", "5c5262", scale=2.4, crack=.8, bump=.7, edge=.9, stain="3a2a50")
HORN = paint("boynuz", "2a2028", "6b5a5c", "c9b8a0", scale=3, stroke=(3, 3, .5), edge=.8)
FACE = paint("yuz", "4a4650", "a49f9c", "e4dfd0", scale=2.6, crack=.6, edge=.7, stain="50445a")
EYE = light("goz", "3dff9a")
R = random.uniform
o = [put(orb(.42, HIDE, 3, .06, 3.2, scale=(1.05, 1, .85)), (0, .03, .42))]
# Kemik maske: silüeti uzaktan okunur.
o.append(put(orb(.27, FACE, 3, .012, scale=(1, .5, .82)), (0, -.31, .43), (.12, 0, 0)))
o += [put(orb(.085, HIDE, 2, 0, scale=(.85, .5, 1.25)), (s * .11, -.425, .46), (0, s * .35, 0)) for s in (-1, 1)]
eyes = [put(orb(.05, EYE, 1, 0, scale=(.8, .5, 1.2)), (s * .11, -.462, .455), (0, s * .35, 0)) for s in (-1, 1)]
for k in range(5):
    x = (k - 2) * .065; o.append(tube([(Vector((x, -.41, .3)), .022), (Vector((x, -.43, .21 + abs(k - 2) * .015)), .003)], FACE, 4))
for s in (-1, 1): # Eğri boynuzlar
    o.append(tube([(Vector((s * .2, -.15, .68)), .085), (Vector((s * .36, -.2, .84)), .065), (Vector((s * .4, -.3, 1.0)), .04), (Vector((s * .34, -.4, 1.1)), .006)], HORN, 6, .008))
for k in range(17): # Sırt dikenleri
    a, t = R(-.2, math.pi + .2), R(.25, 1.25); d = Vector((math.cos(a) * math.sin(t), math.sin(a) * math.sin(t) + .1, math.cos(t))).normalized()
    p = Vector((0, .05, .42)) + Vector((d.x * .4, d.y * .38, d.z * .33)); o.append(tube([(p, .055), (p + d * .16 + Vector((0, .03, 0)), .035), (p + d * R(.24, .38) + Vector((0, .1, 0)), .003)], HORN if k % 3 == 0 else HIDE, 4))
for sx, sy in ((-1, -1), (1, -1), (-1, 1), (1, 1)): # Bacak ve pençe
    f = Vector((sx * .3, sy * .22 - .02, 0)); o.append(tube([(f + Vector((-sx * .08, 0, .3)), .1), (f + Vector((sx * .07, -.02, .18)), .075), (f + Vector((sx * .04, -.05, .03)), .06)], HIDE, 6))
    for k in (-1, 0, 1): o.append(tube([(f + Vector((sx * .04 + k * .045, -.08, .05)), .024), (f + Vector((sx * .04 + k * .06, -.17, .01)), .003)], HORN, 3))
body = join(o, "tumsek")
bake([body], "tumsek", 512, 8 if FAST else 12)
export([join([body] + eyes, "tumsek")], "assets/models/MDL_026.glb", 2400)
