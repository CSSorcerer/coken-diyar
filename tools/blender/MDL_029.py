"""MDL_029 Mezar Bekçisi (boyanmış boss): sırtında mezar taşı, elinde kürek, kukuletalı dev. Klipler: idle run slam cast die."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(29)
CLOTH = paint("cuppe", "0f0e1c", "2f2b4a", "6a6590", scale=1.1, stroke=(2.2, 2.2, .3), bump=.4, edge=.7, stain="3a2030")
HOODC = paint("kukuleta", "14122a", "3d3764", "7f78ad", scale=1.3, stroke=(2, 2, .4), edge=.8)
DARK = paint("ic", "030306", "09090f", "14131f", scale=1.5, edge=.1)
STONE = paint("tas", "2b2c40", "666d8a", "a9b2ca", scale=1.2, crack=1.0, moss=.8, bump=.6, edge=.9)
SKIN = paint("el", "23242e", "5a5f6e", "9ea6ac", scale=2.4, crack=.5, edge=.7)
WOOD = paint("sap", "1d1410", "4d3524", "8a6844", scale=2, stroke=(3, 3, .3), edge=.7)
IRON = paint("demir", "15161d", "474c5a", "a9b0bd", scale=1.8, crack=.3, edge=1.0, stain="6a3a20")
ROPE = paint("ip", "3a2c1c", "7d6442", "bda678", scale=4, edge=.5)
BONE = paint("kemik", "4a4650", "a49f9c", "e4dfd0", scale=2.4, crack=.5, edge=.7)
EYE, FIRE = light("goz", "3dff9a"), light("alev", "ff7a2e")
R = random.uniform
arm = rig({
    "kok": (None, (0, 0, 0)), "kalca": ("kok", (0, 0, 1.2)), "gogus": ("kalca", (0, .02, 1.75)), "kafa": ("gogus", (0, -.12, 2.45)), "uc": ("kafa", (0, .3, 3.2)), "cene": ("kafa", (0, -.3, 2.5)),
    "kol_sol": ("gogus", (.85, 0, 2.3)), "dirsek_sol": ("kol_sol", (1.12, -.12, 1.72)), "kol_sag": ("gogus", (-.85, 0, 2.3)), "dirsek_sag": ("kol_sag", (-1.12, -.12, 1.72)), "kurek": ("dirsek_sag", (-1.18, -.5, 1.25)),
    "bacak_sol": ("kalca", (.42, 0, 1.05)), "bacak_sag": ("kalca", (-.42, 0, 1.05)), "etek_on": ("kalca", (0, -.6, 1.25)), "etek_ark": ("kalca", (0, .6, 1.25)), "fener": ("kalca", (.55, -.78, 1.32)),
})
def robe(prof, folds, deep, sides, hem, squash=.88):
    bm = bmesh.new(); rings = []; tear = [R(-hem, hem * .5) for _ in range(sides)]
    for n, (r, z) in enumerate(prof):
        d = 1 - n / (len(prof) - 1)
        rings.append([bm.verts.new((math.cos(a) * r * (1 + deep * d * math.sin(a * folds + n * .3)), math.sin(a) * r * squash * (1 + deep * d * math.sin(a * folds + n * .3)), z + (tear[k] if n == 0 else 0))) for k, a in enumerate(math.tau * k / sides for k in range(sides))])
    for a, b in zip(rings, rings[1:]):
        for k in range(sides): bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    bm.faces.new(rings[-1]); bm.faces.new(list(reversed(rings[0])))
    return make(bm, CLOTH, .015, sharp=70)
def skirt(co):
    down = soft((1.3 - co.z) / .8)
    if down <= 0: w = soft((co.z - 1.45) / .5); return {"kalca": 1 - w, "gogus": w}
    return {"kalca": 1 - down, ("etek_on" if co.y < 0 else "etek_ark"): down * min(1, abs(co.y) / .35)} if abs(co.y) > .02 else {"kalca": 1.0}
o = [bind(robe([(1.12, .22), (1.08, .5), (1.0, .8), (.92, 1.1), (.86, 1.38), (.9, 1.7), (.95, 2.0), (.8, 2.3), (.5, 2.5)], 8, .09, 34, .16), skirt),
    bind(robe([(1.12, 1.92), (1.08, 2.1), (.9, 2.35), (.5, 2.58)], 7, .07, 28, .12), "gogus"),
    bind(put(lathe([(.62, .32), (.6, .8)], DARK, 14, 0), (0, 0, 0), scale=(1, .85, 1)), skirt),
    bind(put(orb(.6, HOODC, 3, .03, 1.8, scale=(.95, 1, 1)), (0, -.08, 2.72)), "kafa"),
    bind(tube([(Vector((0, .02, 3.05)), .42), (Vector((0, .22, 3.3)), .27), (Vector((.03, .5, 3.45)), .15), (Vector((.06, .8, 3.36)), .06), (Vector((.07, .95, 3.18)), .01)], HOODC, 9), chain(["kafa", "uc"], .15)),
    bind(put(orb(.45, DARK, 3, 0, scale=(.93, .55, 1.02)), (0, -.53, 2.66)), "kafa")]
rim = [Vector((math.cos(a) * .43, -.52 - .05 * math.sin(a), 2.67 + math.sin(a) * .47)) for a in [math.tau * k / 16 for k in range(17)]]
o.append(bind(tube([(p, .07) for p in rim], HOODC, 6), "kafa"))
# Karanlıkta kafatasının altı: dişli çene.
o.append(bind(put(orb(.24, BONE, 2, .01, scale=(1, .6, .45)), (0, -.66, 2.38)), "cene"))
for k in range(6): x = (k - 2.5) * .07; o.append(bind(tube([(Vector((x, -.79, 2.42)), .03), (Vector((x, -.82, 2.52)), .006)], BONE, 4), "cene"))
for s in (-1, 1): # Taş omuzluk ve kırık dikenleri
    o.append(bind(put(orb(.42, STONE, 2, .05, 2, scale=(1.05, 1, .72)), (s * .93, .02, 2.38), (0, s * .3, 0)), "gogus"))
    for a, h in ((-.5, .34), (.1, .5), (.65, .36)): o.append(bind(tube([(Vector((s * 1.0, a * .5, 2.6)), .11), (Vector((s * 1.1, a * .6, 2.6 + h * .6)), .07), (Vector((s * 1.12, a * .75, 2.6 + h)), .008)], STONE, 5), "gogus"))
for s, n in ((1, "sol"), (-1, "sag")):
    o.append(bind(tube([(Vector((s * .75, .02, 2.32)), .27), (Vector((s * .98, -.04, 2.02)), .27), (Vector((s * 1.1, -.12, 1.74)), .27), (Vector((s * 1.17, -.3, 1.45)), .32), (Vector((s * 1.18, -.38, 1.34)), .28)], CLOTH, 10, .02), chain(["gogus", "kol_" + n, "dirsek_" + n], .14), 10))
    o.append(bind(put(orb(.19, SKIN, 2, .015), (s * 1.18, -.48, 1.25)), "dirsek_" + n))
    for k in range(4): z = 1.33 - k * .055; o.append(bind(tube([(Vector((s * 1.28, -.54, z)), .042), (Vector((s * 1.2, -.68, z - .01)), .042), (Vector((s * 1.07, -.62, z - .02)), .025)], SKIN, 5), "dirsek_" + n))
    o.append(bind(put(block((.42, .74, .3), DARK, .02, 1, .08), (s * .42, -.12, .15)), "bacak_" + n))
    o.append(bind(put(block((.46, .3, .12), IRON, .01, 0, .03), (s * .42, -.36, .3), (.3, 0, 0)), "bacak_" + n))
# Kürek
H = Vector((-1.18, -.5, 0))
def sh(o_): return bind(o_, "kurek")
o += [sh(tube([(H + Vector((0, 0, .15)), .06), (H + Vector((.02, 0, 1.2)), .065), (H + Vector((-.01, .01, 2.2)), .06), (H + Vector((0, 0, 3.15)), .062)], WOOD, 7, .01)),
    sh(put(block((.36, .09, .09), WOOD, .008, 0, .02), H + Vector((0, 0, .14)))), sh(put(lathe([(.09, 0), (.085, .34)], IRON, 8, .006), H + Vector((0, 0, 2.95))))]
bm = bmesh.new(); pts = [(-.33, 3.22), (.33, 3.22), (.36, 3.7), (.27, 3.98), (.08, 4.17), (-.05, 4.2), (-.25, 4.0), (-.36, 3.66)] # Ağzı çentikli demir
front = [bm.verts.new((H.x + x, H.y - .03 - .10 * (abs(x) / .36) ** 2, z)) for x, z in pts]; back = [bm.verts.new((H.x + x, H.y + .035 - .10 * (abs(x) / .36) ** 2, z)) for x, z in pts]
bm.faces.new(front); bm.faces.new(list(reversed(back)))
for k in range(len(pts)): bm.faces.new((front[k], back[k], back[(k + 1) % len(pts)], front[(k + 1) % len(pts)]))
o.append(sh(make(bm, IRON, .01, sharp=30)))
# Sırtına halatla bağlı mezar taşı
bm = bmesh.new(); prof = [(-.55, 1.35), (.55, 1.35), (.56, 2.6)] + [(math.cos(a) * .56, 2.6 + math.sin(a) * .42) for a in [math.pi * k / 6 for k in range(1, 6)]] + [(-.56, 2.6)]
f, b = [bm.verts.new((x, .86, z)) for x, z in prof], [bm.verts.new((x, 1.1, z)) for x, z in prof]
bm.faces.new(f); bm.faces.new(list(reversed(b)))
for k in range(len(prof)): bm.faces.new((f[k], b[k], b[(k + 1) % len(prof)], f[(k + 1) % len(prof)]))
o.append(bind(make(bm, STONE, .02, 2, sharp=30, bevel=.045), "gogus"))
o += [bind(put(block((.13, .08, .72), DARK, .008, 0, .02), (0, 1.12, 2.3)), "gogus"), bind(put(block((.48, .08, .13), DARK, .008, 0, .02), (0, 1.12, 2.45)), "gogus")]
for z, rx, ry in ((1.62, 1.03, .92), (2.1, 1.17, 1.04)):
    way = [(math.cos(a) * rx, math.sin(a) * ry) for a in [math.pi + math.pi * k / 12 for k in range(13)]] + [(.64, .8), (.6, 1.13), (-.6, 1.13), (-.64, .8), (-rx, 0)]
    o.append(bind(tube([(Vector((x, y, z + .05 * math.sin(k))), .035) for k, (x, y) in enumerate(way)], ROPE, 5), "gogus"))
# Kemer, bel feneri ve kemik muskalar
o.append(bind(put(lathe([(.93, 0), (.95, .08), (.92, .16)], WOOD, 20, .006), (0, 0, 1.3), scale=(1, .88, 1)), "kalca"))
o.append(bind(put(block((.26, .07, .24), IRON, .008, 0, .03), (0, -.83, 1.38)), "kalca"))
def lamp(o_): return bind(o_, "fener")
o += [lamp(tube([(Vector((.55, -.78, 1.36)), .018), (Vector((.55, -.88, 1.14)), .018)], IRON, 4)), lamp(put(lathe([(.18, 0), (.13, .08), (.03, .16)], IRON, 6, 0), (.55, -.9, 1.02))), lamp(put(lathe([(.15, 0), (.16, .05)], IRON, 6, 0), (.55, -.9, .68)))]
for k in range(6): a = math.tau * k / 6; p = Vector((.55 + math.cos(a) * .135, -.9 + math.sin(a) * .135, .72)); o.append(lamp(tube([(p, .014), (p + Vector((0, 0, .31)), .014)], IRON, 4)))
for k, x in enumerate((-.62, -.42, -.2)): o.append(bind(put(orb(.09, BONE, 2, .008, scale=(.9, .9, 1.05)), (x, -.84 - .06 * k, 1.14 - .05 * (k % 2))), "etek_on")); o.append(bind(tube([(Vector((x, -.8 - .06 * k, 1.32)), .012), (Vector((x, -.84 - .06 * k, 1.2)), .012)], ROPE, 4), "etek_on"))
glow = [bind(put(orb(.095, FIRE, 2, 0, scale=(1, 1, 1.4)), (.55, -.9, .86)), "fener")] + [bind(put(orb(.095, EYE, 2, 0, scale=(1.15, .5, .85)), (s * .17, -.75, 2.75), (0, s * .3, 0)), "kafa") for s in (-1, 1)]
body = join(o, "bekci")
bake([body], "bekci", 512 if FAST else 1024, 8 if FAST else 12)

def idle(t):
    s = wave(t); return {"kalca.p": (0, 0, -.02 + .02 * s), "gogus": (.03 * s, 0, 0), "gogus.p": (0, 0, .02 * s), "kafa": (.05 * wave(t, 1, -.15), 0, .14 * wave(t, 1, .1)), "cene": (.1 + .08 * s, 0, 0), "uc": (.06 * wave(t, 1, -.25), 0, .06 * s), "kol_sol": (-.04 * s, -.04 * s, 0), "dirsek_sol": (-.06 * s, 0, 0), "kol_sag": (-.03 * s, 0, 0), "kurek": (.03 * s, 0, 0),
        "etek_on": (.03 * s, 0, 0), "etek_ark": (.03 * wave(t, 1, -.1), 0, 0), "fener": (.08 * wave(t, 2), .10 * wave(t, 1, .2), 0)}
def run(t):
    """Ağır yürüyüş: her adımda gövde çöker."""
    s = wave(t); drop = abs(wave(t, 1, .25)); return {"kalca.p": (.06 * s, 0, .07 * drop - .05), "kalca": (.05, .07 * s, .10 * s), "gogus": (.10, -.05 * s, -.16 * s), "kafa": (-.05 + .05 * drop, -.03 * s, .06 * s), "cene": (.15, 0, 0), "uc": (-.12 + .1 * wave(t, 2), 0, .1 * s), "bacak_sol": (-.5 * s, 0, 0), "bacak_sag": (.5 * s, 0, 0), "bacak_sol.p": (0, 0, .16 * max(0, wave(t, 1, .25))), "bacak_sag.p": (0, 0, .16 * max(0, wave(t, 1, .75))),
        "etek_on": (-.10 - .12 * abs(s), 0, 0), "etek_ark": (.12 + .10 * abs(s), 0, 0), "kol_sol": (.4 * s, 0, 0), "dirsek_sol": (-.25, 0, 0), "kol_sag": (-.16 * s, 0, 0), "kurek": (.12 + .10 * s, 0, 0), "fener": (-.15 + .25 * wave(t, 2, .2), .2 * s, 0)}
def slam(t):
    """0-0.7 küreği başının üstüne kaldırır; 0.7'de yere iner; sonra doğrulur. Oyun 0.7'yi darbe anına denk getirir."""
    u = key(t, (0, 0), (.42, 1), (.58, 1.08), (.7, 0)); d = key(t, (.58, 0), (.7, 1), (.84, 1), (1, 0)); j = key(t, (.7, 0), (.74, 1), (.84, 0)); p = idle(0)
    p.update({"kalca.p": (0, .12 * u - .2 * d, .06 * u - .26 * d), "kalca": (-.08 * u + .22 * d, 0, 0), "gogus": (-.32 * u + .5 * d, 0, -.15 * u), "kafa": (-.1 * u - .25 * d + .08 * j, 0, 0), "cene": (.5 * u + .3 * d, 0, 0), "uc": (.4 * u - .5 * d + .3 * j, 0, 0),
        "kol_sag": (-2.0 * u - .95 * d, .15 * u, 0), "dirsek_sag": (-.5 * u - .1 * d, 0, 0), "kurek": (1.5 * u + 1.55 * d, .25 * u, 0), "kol_sol": (-1.9 * u - 1.0 * d, .25 * u, .3 * d), "dirsek_sol": (-.6 * u - .3 * d, 0, 0),
        "bacak_sol": (-.3 * d, 0, 0), "bacak_sag": (.25 * d, 0, 0), "etek_on": (-.2 * d, 0, 0), "etek_ark": (.25 * d - .1 * u, 0, 0), "fener": (.4 * u - .8 * d + .3 * j, 0, 0)}); return p
def cast(t):
    """Boş elini kaldırıp ölüleri çağırır."""
    v = key(t, (0, 0), (.35, 1), (.7, 1), (1, 0)); s = wave(t, 4) * v; p = idle(0)
    p.update({"kalca.p": (0, 0, .06 * v), "gogus": (-.22 * v, 0, .25 * v), "kafa": (-.32 * v + .04 * s, 0, 0), "cene": (.75 * v + .1 * s, 0, 0), "uc": (.3 * v, 0, 0), "kol_sol": (-2.3 * v, -.35 * v, 0), "dirsek_sol": (-.35 * v + .08 * s, 0, 0), "kol_sag": (.2 * v, .3 * v, 0), "kurek": (-.15 * v, 0, 0), "fener": (.3 * s, .3 * v, 0), "etek_on": (-.12 * v, 0, 0), "etek_ark": (.15 * v, 0, 0)}); return p
def die(t):
    """Küreğe yaslanır, dizleri çözülür, sırtındaki taşın altında yüzüstü yıkılır."""
    k = key(t, (0, 0), (.4, 1)); f = key(t, (.45, 0), (.78, 1)); j = key(t, (.78, 0), (.84, 1), (.95, 0)); p = {}
    p.update({"kalca.p": (0, -.1 * k - .75 * f, -.5 * k - .22 * f + .06 * j), "kalca": (.05 * k + 1.2 * f, 0, .08 * f), "gogus": (.22 * k + .05 * f, 0, .1 * f), "gogus.p": (0, 0, .03 * j), "kafa": (.35 * k - .5 * f + .1 * j, 0, .3 * f), "cene": (.6 * k, 0, 0), "uc": (-.3 * f, 0, .2 * f),
        "bacak_sol": (.5 * k - .6 * f, 0, 0), "bacak_sag": (.4 * k - .5 * f, 0, 0), "etek_on": (-.5 * k + .5 * f, 0, 0), "etek_ark": (.45 * k - .3 * f, 0, 0), "kol_sol": (-.6 * k - 1.5 * f, -.5 * f, 0), "kol_sag": (-.5 * k - 1.3 * f, .4 * f, 0), "kurek": (.3 * k + 1.3 * f, .5 * f, 0), "fener": (-.3 * k - .8 * f, 0, 0)}); return p
for n, sec, f in (("idle", 2.4, idle), ("run", 1.2, run), ("slam", 1.35, slam), ("cast", 1.0, cast), ("die", 1.8, die)): clip(arm, n, sec, f)
export_rig(arm, join([body] + glow, "bekci"), "assets/models/MDL_029.glb", 7000)
