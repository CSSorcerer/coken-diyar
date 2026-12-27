"""MDL_028 Toslayan (boyanmış): taş zırhlı, dev boynuzlu hücum canavarı. Klipler: idle run ready charge hit die."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(28)
HIDE = paint("post", "170e14", "46292f", "8a5a58", scale=2.4, stroke=(2.5, .6, 2.5), bump=.6, edge=.7, stain="4a1c28")
MANE = paint("yele", "0a0709", "2a171a", "8a4a3c", scale=4, stroke=(4, 4, .4), edge=.8)
HORN = paint("boynuz", "3a2c2a", "9c8672", "eadcbc", scale=2.6, stroke=(.6, 4, 4), edge=.8, crack=.3)
STONE = paint("levha", "23222f", "565a70", "9aa3ba", scale=2.2, crack=.9, moss=.5, bump=.6, edge=.9)
HOOF = paint("toynak", "0b0a0d", "24202a", "5e5866", scale=4, edge=.8)
IRON = paint("demir", "1c1414", "4a3832", "9a7a62", scale=4, edge=.9)
EYE, EMBER = light("goz", "3dff9a"), light("kor", "ff7a2e")
R = random.uniform
LEGS = {"on_sol": (.33, -.3), "on_sag": (-.33, -.3), "ark_sol": (.27, .5), "ark_sag": (-.27, .5)}
bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .3, .62)), "gogus": ("govde", (0, -.02, .7)), "kafa": ("gogus", (0, -.42, .66)), "cene": ("kafa", (0, -.55, .5)), "kuyruk": ("govde", (0, .72, .72)), "kuyruk2": ("kuyruk", (0, .95, .6))}
for n, (x, y) in LEGS.items(): bones[n] = ("gogus" if y < 0 else "govde", (x, y, .52)); bones[n + "2"] = (n, (x * 1.05, y + (.03 if y > 0 else -.03), .27))
arm = rig(bones)
o = [bind(put(orb(.4, HIDE, 3, .035, 2.6, scale=(1, 1.15, .95)), (0, .33, .64)), chain(["govde", "gogus"], .2)), # sağrı
    bind(put(orb(.5, HIDE, 3, .04, 2.6, scale=(1.02, .95, .98)), (0, -.1, .74)), chain(["govde", "gogus"], .2)), # iri omuz
    bind(put(orb(.27, HIDE, 3, .015, 3, scale=(.95, 1.1, 1)), (0, -.56, .64)), "kafa"),
    bind(put(orb(.19, HIDE, 2, .01, scale=(1.05, 1, .8)), (0, -.79, .54)), "kafa"), # burun
    bind(put(orb(.16, HIDE, 2, .008, scale=(1, 1.15, .45)), (0, -.71, .41)), "cene")]
o.append(bind(put(block((.4, .13, .26), STONE, .015, 1, .04, taper=.15), (0, -.72, .82), (-.75, 0, 0)), "kafa")) # alın levhası
for s in (-1, 1): # Yanlara açılıp öne kıvrılan boynuz
    o.append(bind(tube([(Vector((s * .16, -.6, .8)), .1), (Vector((s * .36, -.6, .87)), .105), (Vector((s * .56, -.68, .88)), .088), (Vector((s * .66, -.86, .86)), .066), (Vector((s * .62, -1.06, .92)), .04), (Vector((s * .54, -1.2, 1.02)), .005)], HORN, 7, .006), "kafa"))
    o.append(bind(put(lathe([(.108, 0), (.112, .05)], IRON, 7, 0), (s * .33, -.6, .865), (0, s * math.pi / 2, 0)), "kafa"))
    o.append(bind(tube([(Vector((s * .1, -.82, .4)), .03), (Vector((s * .13, -.9, .5)), .022), (Vector((s * .12, -.92, .6)), .003)], HORN, 4), "cene"))
    o.append(bind(tube([(Vector((s * .2, -.46, .74)), .05), (Vector((s * .33, -.4, .7)), .045), (Vector((s * .4, -.36, .6)), .004)], HIDE, 4), "kafa"))
# Burun halkası
o.append(bind(tube([(Vector((math.cos(a) * .065, -.965 - .02 * abs(math.sin(a)), .47 + math.sin(a) * .065)), .014) for a in [math.tau * k / 8 for k in range(9)]], IRON, 4), "kafa"))
# Sırt boyunca taş levhalar; aralarından kor sızar.
glow = []
for k, (y, z, w, h) in enumerate(((-.36, 1.21, .46, .34), (-.1, 1.32, .6, .46), (.17, 1.25, .54, .42), (.42, 1.1, .42, .34), (.62, .93, .3, .26))):
    b = "gogus" if y < .1 else "govde"
    o.append(bind(put(block((w, .15, h), STONE, .035, 1, .035, taper=.55), (R(-.02, .02), y, z), (-.45, R(-.06, .06), R(-.1, .1))), b))
    if k < 4: glow.append(bind(put(orb(.1, EMBER, 1, 0, scale=(2.0, .75, .6)), (0, y + .14, z - .135)), b))
for k in range(13): # Yele
    a = math.pi * k / 12; d = Vector((math.cos(a), 0, math.sin(a))); p = Vector((0, -.42, .72)) + d * .38
    o.append(bind(tube([(p, .1), (p + d * .16 + Vector((0, .04, -.01)), .07), (p + d * R(.24, .36) + Vector((0, .2, -.05)), .003)], MANE, 4), "gogus"))
for n, (x, y) in LEGS.items():
    front = y < 0; big = 1.12 if front else 1; knee = .03 if y > 0 else -.03
    o.append(bind(tube([(Vector((x * .85, y, .68)), .17 * big), (Vector((x, y, .46)), .145 * big), (Vector((x * 1.05, y + knee, .28)), .1 * big), (Vector((x * 1.05, y, .1)), .085 * big)], HIDE, 7, .008), chain([n, n + "2"], .06)))
    o.append(bind(put(lathe([(.125 * big, 0), (.105 * big, .13)], HOOF, 8, .006), (x * 1.05, y - .02, 0)), n + "2"))
    if front: o.append(bind(put(block((.2, .09, .2), STONE, .012, 0, .03), (x * 1.08, y - .15, .42), (.1, 0, 0)), n))
o.append(bind(tube([(Vector((0, .68, .76)), .06), (Vector((0, .84, .72)), .04), (Vector((0, .95, .6)), .03), (Vector((0, 1.02, .46)), .028)], HIDE, 5), chain(["kuyruk", "kuyruk2"], .06)))
o.append(bind(tube([(Vector((0, 1.0, .5)), .03), (Vector((0, 1.05, .4)), .07), (Vector((0, 1.06, .24)), .004)], MANE, 5), "kuyruk2"))
eyes = [bind(put(orb(.07, EYE, 1, 0, scale=(.7, .8, .65)), (s * .185, -.75, .665)), "kafa") for s in (-1, 1)]
body = join(o, "toslayan")
bake([body], "toslayan", 512 if FAST else 1024, 8 if FAST else 12)

def idle(t):
    s = wave(t); return {"gogus": (.02 * s, 0, 0), "gogus.p": (0, 0, .015 * s), "govde.p": (0, 0, -.01 + .01 * s), "kafa": (.08 + .05 * wave(t, 1, -.15), 0, .1 * wave(t, 1, .1)), "cene": (.05 + .05 * s, 0, 0), "kuyruk": (.1, .3 * wave(t, 2), 0), "kuyruk2": (0, .4 * wave(t, 2, -.15), 0)}
def step(p, t, amp, bend, phase):
    for n in LEGS:
        u = t + phase[n]; p[n] = (-amp * wave(u), 0, 0); p[n + "2"] = (bend * max(0, wave(u, 1, .25)) * (1 if n[0] == "a" else 1.1), 0, 0)
def run(t):
    """Ağır tırıs."""
    p = {"govde.p": (0, 0, .025 + .03 * wave(t, 2)), "govde": (.03 * wave(t, 2, .2), .05 * wave(t), 0), "gogus": (.03 * wave(t, 2), -.03 * wave(t), 0), "kafa": (.1 + .09 * wave(t, 2, -.1), 0, .06 * wave(t)), "cene": (.06, 0, 0), "kuyruk": (.35, .25 * wave(t), 0), "kuyruk2": (.2, .3 * wave(t, 1, -.2), 0)}
    step(p, t, .5, .75, {"on_sol": 0, "ark_sag": .05, "on_sag": .5, "ark_sol": .55}); return p
def ready(t):
    """Başını eğer, ön ayağıyla yeri eşeler; döngüdür."""
    s = wave(t); b = key(t, (0, 0), (.3, 1), (.7, -.6), (1, 0)); p = {"govde": (.10, 0, 0), "govde.p": (0, .14 + .02 * s, -.02), "gogus": (.14 + .02 * s, 0, 0), "kafa": (.38 + .05 * wave(t, 2), 0, .05 * s), "cene": (.15, 0, 0), "kuyruk": (.9, .2 * s, 0), "kuyruk2": (.4, .2 * s, 0)}
    p.update({"on_sag": (-.55 * b - .1, 0, 0), "on_sag2": (.9 * max(0, b), 0, 0), "on_sol": (-.32, 0, 0), "ark_sol": (-.3, 0, 0), "ark_sag": (-.3, 0, 0), "ark_sol2": (.3, 0, 0), "ark_sag2": (.3, 0, 0)}); return p
def charge(t):
    """Dörtnala: gövde yay gibi gerilir, boynuz hep önde."""
    s = wave(t); p = {"govde.p": (0, 0, .07 + .07 * wave(t, 1, .1)), "govde": (.16 * s + .04, 0, 0), "gogus": (.1 - .14 * s, 0, 0), "kafa": (.36 - .08 * s, 0, 0), "cene": (.3, 0, 0), "kuyruk": (1.1 + .2 * s, 0, 0), "kuyruk2": (.3 + .3 * wave(t, 1, -.2), 0, 0)}
    step(p, t, .95, 1.1, {"on_sol": 0, "on_sag": .08, "ark_sol": .5, "ark_sag": .58}); return p
def hit(t):
    v = key(t, (0, .4), (.25, 1), (1, 0)); p = {"govde.p": (0, .1 * v, 0), "gogus": (-.16 * v, 0, .12 * v), "gogus.p": (0, 0, .05 * v), "kafa": (-.45 * v, .15 * v, .35 * v), "cene": (.4 * v, 0, 0), "kuyruk": (.6 * v, 0, 0), "on_sol": (-.4 * v, 0, 0), "on_sag": (-.25 * v, 0, 0)}
    return p
def die(t):
    """Ön dizleri çözülür, sonra yana devrilir."""
    k = key(t, (0, 0), (.35, 1)); f = key(t, (.35, 0), (.75, 1)); j = key(t, (.75, 0), (.83, 1), (.95, 0)); p = {}
    for n, (x, y) in LEGS.items(): front = y < 0; p[n] = ((-.7 if front else -.1) * k * (1 - .4 * f), (.3 if x > 0 else -.15) * f, 0); p[n + "2"] = ((1.5 if front else .3) * k * (1 - .5 * f), 0, 0)
    p.update({"govde": (.28 * k * (1 - f), 1.4 * f, .1 * f), "govde.p": (.2 * f, 0, -.14 * k - .10 * f + .03 * j), "gogus": (.12 * k * (1 - f), .1 * f, 0), "kafa": (-.35 * k + .3 * f, .2 * f + .1 * j, .25 * f), "cene": (.45 * k, 0, 0), "kuyruk": (.5 * k - .5 * f, .3 * j, 0)}); return p
for n, sec, f in (("idle", 2.0, idle), ("run", .8, run), ("ready", .5, ready), ("charge", .4, charge), ("hit", .27, hit), ("die", 1.0, die)): clip(arm, n, sec, f)
export_rig(arm, join([body] + eyes + glow, "toslayan"), "assets/models/MDL_028.glb", 3200)
