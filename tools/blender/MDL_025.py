"""MDL_025 Kurye (boyanmış, iskeletli). Ön yüz -Y, sağ el -X. Klipler: idle run attack run_attack cast hit die."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(25)
arm_ = rig({
    "kok": (None, (0, 0, 0)), "kalca": ("kok", (0, 0, .5)), "gogus": ("kalca", (0, .01, .82)), "kafa": ("gogus", (0, .02, 1.13)), "uc": ("kafa", (0, .16, 1.66)), "uc2": ("uc", (.02, .36, 1.76)),
    "kol_sol": ("gogus", (.2, 0, 1.02)), "dirsek_sol": ("kol_sol", (.33, -.03, .86)), "kol_sag": ("gogus", (-.2, 0, 1.02)), "dirsek_sag": ("kol_sag", (-.33, -.03, .86)),
    "asa": ("dirsek_sag", (-.43, -.09, .68)), "fener": ("asa", (-.5, -.3, 1.92)),
    "bacak_sol": ("kalca", (.13, 0, .5)), "diz_sol": ("bacak_sol", (.13, 0, .27)), "bacak_sag": ("kalca", (-.13, 0, .5)), "diz_sag": ("bacak_sag", (-.13, 0, .27)),
    "etek_on": ("kalca", (0, -.2, .72)), "etek_ark": ("kalca", (0, .2, .72)), "etek_sol": ("kalca", (.2, 0, .72)), "etek_sag": ("kalca", (-.2, 0, .72)),
    "atki_a": ("gogus", (.12, .2, 1.1)), "atki_a2": ("atki_a", (.22, .5, .95)), "atki_b": ("gogus", (.02, .22, 1.08)), "atki_b2": ("atki_b", (.05, .45, .8)),
    "koli": ("gogus", (0, .25, .9)),
})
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

def skirt(co):
    """Etek: yukarısı gövdeye, aşağısı yönüne göre dört etek kemiğine bağlı."""
    down = soft((.84 - co.z) / .5); a = math.atan2(co.y, co.x)
    if down <= 0: return {"gogus": soft((co.z - .74) / .3), "kalca": 1 - soft((co.z - .74) / .3)}
    side = {n: max(0, math.cos(a - t)) ** 2 for n, t in (("etek_sol", 0), ("etek_ark", math.pi / 2), ("etek_sag", math.pi), ("etek_on", -math.pi / 2))}
    top = sorted(side.items(), key=lambda p: -p[1])[:2]
    # En çok iki kemik: üstte gövde + en yakın yön, altta iki yön.
    if down < .5: return {"kalca": 1 - down, top[0][0]: down * top[0][1] + down * top[1][1]}
    return dict(top)
def smooth_groups(o):
    """Kumaşta ağırlık sınırları yumuşasın (Kurye tek kişidir, dört ağırlık taşıyabilir)."""
    bpy.context.view_layer.objects.active = o
    for x in bpy.context.scene.objects: x.select_set(x == o)
    bpy.ops.object.mode_set(mode='WEIGHT_PAINT')
    bpy.ops.object.vertex_group_smooth(group_select_mode='ALL', factor=.5, repeat=6, expand=0)
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    return o

P, L = {}, {}
P["govde"] = join([
    smooth_groups(bind(cloth([(.47, .2), (.45, .3), (.42, .42), (.385, .54), (.35, .66), (.31, .8), (.27, .93), (.22, 1.06), (.15, 1.14)], 7, .1, CLOAK, open_front=.16), skirt)),
    smooth_groups(bind(cloth([(.38, .73), (.365, .82), (.32, .92), (.26, 1.02), (.17, 1.13)], 6, .09, CLOAK, 26, .05), "gogus")),
    bind(put(lathe([(.33, .2), (.32, .35), (.3, .5)], INNER, 14, 0), (0, 0, .05)), skirt),
    bind(put(lathe([(.2, 0), (.25, .05), (.24, .12), (.17, .17)], WOOL, 14, .015, 5), (0, 0, 1.03)), "gogus"),
    bind(tube([(Vector((.12, .2, 1.1)), .06), (Vector((.17, .32, 1.06)), .066), (Vector((.21, .45, .98)), .072), (Vector((.24, .62, .82)), .075), (Vector((.22, .78, .7)), .02)], WOOL, 5), chain(["atki_a", "atki_a2"], .1)),
    bind(tube([(Vector((.02, .22, 1.08)), .05), (Vector((.05, .36, .95)), .058), (Vector((.05, .45, .8)), .062), (Vector((.02, .52, .66)), .065), (Vector((.05, .6, .5)), .015)], WOOL, 5), chain(["atki_b", "atki_b2"], .1)),
    bind(put(orb(.05, IRON, 2, 0), (0, -.24, 1.08)), "gogus"),
], "govde")
# Kukuleta: sivri ve geriye düşen uç; içi karanlık, yalnız gözler görünür.
rim = [Vector((math.cos(a) * .215, -.215 - .02 * math.sin(a), 1.33 + math.sin(a) * .235)) for a in [math.tau * k / 14 for k in range(15)]]
P["kafa"] = join([
    bind(put(orb(.31, CLOAK, 4, .02, 3, scale=(.98, 1.0, 1.0)), (0, .03, 1.36)), "kafa"),
    bind(tube([(Vector((0, .08, 1.58)), .2), (Vector((0, .14, 1.66)), .155), (Vector((0, .22, 1.73)), .115), (Vector((.02, .36, 1.76)), .07), (Vector((.05, .5, 1.68)), .03), (Vector((.06, .56, 1.58)), .008)], CLOAK, 9), chain(["kafa", "uc", "uc2"], .07)),
    bind(put(orb(.225, INNER, 3, 0, scale=(.95, .55, 1.05)), (0, -.17, 1.33)), "kafa"),
    bind(tube([(p, .035) for p in rim], CLOAK, 6), "kafa"),
], "kafa")
L["kafa"] = bind(join([put(orb(.045, EYE, 2, 0, scale=(.8, .5, 1.5)), (s * .085, -.287, 1.35), (0, s * -.12, 0)) for s in (-1, 1)], "kafa_i"), "kafa")
for s, n in ((1, "sol"), (-1, "sag")):
    P["ayak_" + n] = join([bind(put(lathe([(.075, .1), (.083, .22), (.085, .3), (.075, .4), (.07, .5)], LEATHER, 8, .008), (s * .13, 0, 0)), chain(["bacak_" + n, "diz_" + n], .06)),
        bind(put(block((.17, .3, .15), LEATHER, .012, 1, .045), (s * .13, -.05, .08)), "diz_" + n), bind(put(block((.18, .32, .035), INNER, 0, 0, .01), (s * .13, -.05, .02)), "diz_" + n)], "ayak_" + n)
def arm(s, n):
    return [bind(tube([(Vector((s * .17, .01, 1.06)), .085), (Vector((s * .24, 0, .98)), .108), (Vector((s * .3, -.02, .9)), .115), (Vector((s * .35, -.035, .82)), .126), (Vector((s * .4, -.06, .72)), .147), (Vector((s * .41, -.07, .69)), .13)], CLOAK, 10, .008), chain(["gogus", "kol_" + n, "dirsek_" + n], .07), 10),
        bind(put(orb(.075, LEATHER, 2, .006), (s * .42, -.09, .65)), "dirsek_" + n)]
P["kol_sol"] = join(arm(1, "sol"), "kol_sol")
cage = [put(lathe([(.1, 0), (.11, .02), (.1, .035)], IRON, 6, 0), (-.5, -.3, 1.36)), put(lathe([(.125, 0), (.09, .07), (.03, .13), (.015, .17)], IRON, 6, 0), (-.5, -.3, 1.6)), tube([(Vector((-.5, -.3, 1.92)), .009), (Vector((-.5, -.3, 1.76)), .009)], IRON, 4)]
for k in range(6):
    a = math.tau * k / 6; p = Vector((-.5 + math.cos(a) * .09, -.3 + math.sin(a) * .09, 1.38)); cage.append(tube([(p, .009), (p + Vector((0, 0, .23)), .009)], IRON, 4))
for o in cage: bind(o, "fener")
P["kol_sag"] = join(arm(-1, "sag") + cage + [
    bind(tube([(Vector((-.45, -.1, .02)), .03), (Vector((-.47, -.11, .5)), .034), (Vector((-.45, -.1, 1.0)), .032), (Vector((-.48, -.1, 1.45)), .036), (Vector((-.46, -.08, 1.8)), .034), (Vector((-.47, -.14, 1.98)), .032), (Vector((-.49, -.26, 1.99)), .026), (Vector((-.5, -.31, 1.9)), .015)], WOOD, 7, .012), "asa"),
    bind(put(lathe([(.045, 0), (.045, .1)], LEATHER, 8, .004), (-.46, -.105, .6)), "asa")], "kol_sag")
L["kol_sag"] = bind(put(orb(.065, FIRE, 2, 0, scale=(1, 1, 1.35)), (-.5, -.3, 1.485)), "fener")
def rope(pts): return tube([(Vector(p), .016) for p in pts], ROPE, 5)
x, y0, y1, z0, z1 = .325, .235, .625, .62, 1.18
P["koli"] = join([put(block((.62, .37, .54), PARCEL, .014, 2, .025), (0, .43, .9), (.04, 0, .03)),
    rope([(-x, y0, .9), (x, y0, .9), (x, y1, .91), (-x, y1, .91), (-x, y0, .9)]), rope([(.02, y0, z0), (.02, y0, z1), (.03, y1, z1), (.03, y1, z0), (.02, y0, z0)]),
    put(lathe([(.055, 0), (.05, .02)], SEAL, 10, .006), (.03, .63, .92), (-math.pi / 2, 0, 0)), put(block((.16, .012, .11), WOOL, 0, 0, .004), (-.17, .622, 1.03), (0, .15, 0)),
    put(block((.34, .2, .14), LEATHER, .01, 1, .02), (.05, .42, 1.25), (0, 0, .15)), rope([(-.09, .31, 1.3), (.05, .45, 1.33), (.2, .53, 1.3)]),
    tube([(Vector((-.2, .24, 1.12)), .03), (Vector((-.24, .02, 1.12)), .03), (Vector((-.2, -.18, .95)), .028)], LEATHER, 5), tube([(Vector((.2, .24, 1.12)), .03), (Vector((.24, .02, 1.12)), .03), (Vector((.2, -.18, .95)), .028)], LEATHER, 5)], "koli")
bind(P["koli"], "koli")
bake(list(P.values()), "kurye", 512 if FAST else 1024, 8 if FAST else 12)
body = join(list(P.values()) + list(L.values()), "kurye")

# ---------- Klipler
def cloth_sway(t, turns, front, back, side, lag=0.0):
    """Etek, atkı ve kukuleta ucu gövdeyi geriden izler."""
    a, b = wave(t, turns, -.1), wave(t, turns, -.25)
    return {"etek_on": (front * a, 0, 0), "etek_ark": (lag + back * a, 0, 0), "etek_sol": (lag * .4, side * a, 0), "etek_sag": (lag * .4, side * a, 0),
        "uc": (lag * .5 + back * a, 0, side * b), "uc2": (lag * .8 + back * 1.5 * b, 0, side * 2 * b),
        "atki_a": (lag * 1.2 + back * b, 0, side * a * 2), "atki_a2": (lag + back * 2 * a, 0, side * 3 * b), "atki_b": (lag + back * a, 0, -side * b * 2), "atki_b2": (lag + back * 2 * b, 0, -side * 3 * a)}
def idle(t):
    s = wave(t); p = cloth_sway(t, 1, .03, .05, .05)
    p.update({"kalca.p": (0, 0, -.008 + .008 * s), "gogus": (.02 * s, 0, 0), "gogus.p": (0, 0, .012 * s), "kafa": (.03 * wave(t, 1, -.15), 0, .10 * wave(t, 1, .1)), "kol_sol": (-.03 * s, -.04 - .03 * s, 0), "kol_sag": (-.03 * s, 0, 0),
        "asa": (.03 * s, 0, 0), "fener": (.06 * wave(t, 2), .07 * wave(t, 1, .2), 0), "koli": (.02 * wave(t, 1, -.2), 0, 0)})
    return p
def run(t):
    s, b = wave(t), wave(t, 2, -.05); p = cloth_sway(t, 2, .10, .12, .07, -.32); p["etek_on"] = (-.16 + .14 * abs(s), 0, 0)
    for n, q in (("sol", 0), ("sag", .5)):
        u = t + q; p["bacak_" + n] = (-.85 * wave(u), 0, 0); p["diz_" + n] = (.15 + .95 * max(0, wave(u, 1, .25)), 0, 0)
    p.update({"kalca.p": (0, 0, .035 + .045 * b), "kalca": (.1, .05 * s, .10 * s), "gogus": (.12, -.04 * s, -.18 * s), "kafa": (-.12 + .03 * b, 0, .10 * s), "kol_sol": (.75 * s, -.12, 0), "dirsek_sol": (-.6 - .25 * s, 0, 0),
        "kol_sag": (-.12 - .22 * s, .06, 0), "dirsek_sag": (-.25, 0, 0), "asa": (.22 + .12 * s, 0, 0), "asa.p": (0, 0, .13), "fener": (-.2 + .3 * wave(t, 2, .2), .12 * s, 0), "koli": (.05 * wave(t, 2, -.2), .04 * s, 0), "koli.p": (0, 0, .025 * wave(t, 2, -.2))})
    return p
def swing(t, p, full=1.0):
    """Asayı geriye alıp öne savurur; ışık feneri savrulur."""
    v = key(t, (0, 0), (.24, -.35), (.46, 1), (.62, .85), (1, 0)); g = key(t, (0, 0), (.3, -.25), (.55, 1), (.75, -.3), (1, 0))
    p.update({"kol_sag": (-.95 * v, .12 * v, 0), "dirsek_sag": (-.25 - .25 * v, 0, 0), "asa": (.2 * (1 if full < 1 else abs(v)) + .95 * v, 0, .15 * v), "asa.p": (0, 0, .13 if full < 1 else .13 * abs(v)), "fener": (-1.0 * g, 0, 0), "kol_sol": (.45 * v, -.25 * abs(v), 0), "dirsek_sol": (-.5, 0, 0),
        "gogus": (.18 * v, 0, .32 * v * full), "kafa": (-.08 * v, 0, -.22 * v * full), "koli": (.08 * g, 0, 0), "uc": (-.3 * g, 0, 0), "uc2": (-.5 * g, 0, 0), "atki_a": (-.3 * g, 0, .3 * g), "atki_b": (-.3 * g, 0, .2 * g)})
    return p, v
def attack(t):
    p, v = swing(t, idle(t)); p.update({"kalca": (.10 * v, 0, .12 * v), "kalca.p": (0, -.05 * v, -.03 * abs(v)), "bacak_sol": (-.35 * v, 0, 0), "diz_sol": (.3 * abs(v), 0, 0), "bacak_sag": (.25 * v, 0, 0), "etek_ark": (-.12 * v, 0, 0), "etek_on": (-.18 * max(0, v), 0, 0)})
    return p
def run_attack(t): return swing(t, run(t), .6)[0]
def cast(t):
    v = key(t, (0, 0), (.18, -.3), (.42, 1), (.62, 1), (1, 0)); g = key(t, (0, 0), (.4, .3), (.6, 1), (1, 0)); p = idle(t)
    p.update({"kalca.p": (0, 0, .10 * v), "gogus": (-.16 * v, 0, 0), "kafa": (-.26 * v, 0, 0), "kol_sol": (-2.1 * v, -.35 * v, 0), "dirsek_sol": (-.35 * v, 0, 0), "kol_sag": (-1.45 * v, .3 * v, 0), "dirsek_sag": (-.2 * v, 0, 0), "asa": (1.35 * v, 0, 0), "fener": (.3 * g, 0, 0),
        "koli.p": (0, .03 * v, .2 * v), "koli": (0, 0, .25 * v), "etek_on": (-.35 * g, 0, 0), "etek_ark": (.35 * g, 0, 0), "etek_sol": (0, -.35 * g, 0), "etek_sag": (0, .35 * g, 0), "uc": (-.25 * g, 0, 0), "uc2": (-.5 * g, 0, 0), "atki_a": (-.7 * g, 0, .4 * g), "atki_b": (-.6 * g, 0, -.4 * g),
        "bacak_sol": (.15 * v, 0, 0), "bacak_sag": (-.1 * v, 0, 0)})
    return p
def hit(t):
    v = key(t, (0, .3), (.2, 1), (1, 0)); p = idle(t)
    p.update({"kalca": (-.22 * v, 0, -.12 * v), "kalca.p": (0, .07 * v, -.03 * v), "gogus": (-.22 * v, 0, -.2 * v), "kafa": (-.3 * v, .12 * v, .15 * v), "kol_sol": (-.8 * v, -.5 * v, 0), "dirsek_sol": (-.6 * v, 0, 0), "kol_sag": (-.35 * v, .25 * v, 0), "asa": (.4 * v, 0, 0), "fener": (.7 * v, 0, 0),
        "koli": (.12 * v, 0, .1 * v), "bacak_sol": (-.3 * v, 0, 0), "bacak_sag": (.35 * v, 0, 0), "uc": (.45 * v, 0, 0), "uc2": (.6 * v, 0, 0), "etek_on": (-.25 * v, 0, 0), "etek_ark": (.2 * v, 0, 0)})
    return p
def die(t):
    """Dizlerinin üstüne çöker, sonra yüzüstü yıkılır; koli ve asa devrilir."""
    kneel = key(t, (0, 0), (.35, 1)); fall = key(t, (.32, 0), (.72, 1)); jolt = key(t, (.7, 0), (.78, 1), (.9, 0)); p = {}
    for n, s in (("sol", 1), ("sag", -1)): p["bacak_" + n] = (-.35 * kneel + .5 * fall, 0, s * .1 * fall); p["diz_" + n] = (1.45 * kneel - 1.0 * fall, 0, 0)
    p.update({"kalca.p": (0, -.1 * kneel - .18 * fall, -.2 * kneel - .09 * fall + .02 * jolt), "kalca": (-.12 * kneel * (1 - fall) + 1.32 * fall, .06 * fall, 0), "gogus": (.3 * kneel * (1 - fall) + .1 * fall, 0, .1 * fall), "kafa": (.4 * kneel * (1 - fall) - .3 * fall + .1 * jolt, 0, .5 * fall),
        "kol_sol": (-.3 * kneel - 1.7 * fall, -.5 * fall, 0), "dirsek_sol": (-.4 * kneel, 0, 0), "kol_sag": (-.5 * kneel - .9 * fall, .7 * fall, 0), "asa": (.5 * kneel + .9 * fall, .5 * fall, .7 * fall), "fener": (-.4 * kneel + .3 * jolt - .5 * fall, 0, 0),
        "koli": (.2 * fall + .12 * jolt, .1 * fall, .22 * fall), "etek_on": (-.3 * kneel + .25 * fall, 0, 0), "etek_ark": (.35 * kneel - .2 * fall, 0, 0), "etek_sol": (0, -.3 * kneel - .1 * fall, 0), "etek_sag": (0, .3 * kneel + .1 * fall, 0),
        "uc": (-.3 * fall, 0, .4 * fall), "uc2": (-.5 * fall - .3 * jolt, 0, .5 * fall), "atki_a": (-.5 * fall, 0, .5 * fall), "atki_b": (-.4 * fall, 0, -.4 * fall)})
    return p
for n, sec, f in (("idle", 2.0, idle), ("run", .6, run), ("attack", .4, attack), ("run_attack", .6, run_attack), ("cast", .5, cast), ("hit", .3, hit), ("die", .95, die)): clip(arm_, n, sec, f)
export_rig(arm_, body, "assets/models/MDL_025.glb", 9000)
