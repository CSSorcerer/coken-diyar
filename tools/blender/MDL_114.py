"""MDL_114 Tavuk Büyücüsü'nün çağrıları (atlas: kulucka). Ön yüz -Y.
civciv ve horoz (Old Redcomb) aynı iskelettedir, klipleri ortaktır: idle run attack hit die (skills/view_brood.gd pozları dokuya yazar, tek çizim).
yumurta · kabuk (yarım yumurta; yeni çıkan civciv şapka gibi taşır) · tuy (ağır telek) · kazik (gömülü yumurtanın toprağı)."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(114)
arm_ = rig({
    "c_kok": (None, (0, 0, 0)), "c_govde": ("c_kok", (0, 0, .11)), "c_bas": ("c_govde", (0, -.05, .21)), "c_kanat_sol": ("c_govde", (.075, 0, .17)), "c_kanat_sag": ("c_govde", (-.075, 0, .17)), "c_bacak_sol": ("c_kok", (.035, 0, .085)), "c_bacak_sag": ("c_kok", (-.035, 0, .085)),
    "h_kok": (None, (0, 0, 0)), "h_govde": ("h_kok", (0, .05, .95)), "h_boyun": ("h_govde", (0, -.3, 1.35)), "h_bas": ("h_boyun", (0, -.42, 1.85)), "h_ibik": ("h_bas", (0, -.42, 2.08)), "h_kanat_sol": ("h_govde", (.36, -.05, 1.3)), "h_kanat_sag": ("h_govde", (-.36, -.05, 1.3)), "h_kuyruk": ("h_govde", (0, .5, 1.25)), "h_kuyruk2": ("h_kuyruk", (0, .95, 1.75)),
    "h_bacak_sol": ("h_kok", (.19, .05, .8)), "h_diz_sol": ("h_bacak_sol", (.19, .08, .42)), "h_bacak_sag": ("h_kok", (-.19, .05, .8)), "h_diz_sag": ("h_bacak_sag", (-.19, .08, .42)),
})
DOWN = paint("hav", "8a6a34", "d8b468", "fff0bc", scale=6, stroke=(2.4, 2.4, 1), bump=.7, edge=.6, stain="a07038")
BEAK = paint("gaga", "5a3412", "c88a3a", "ffdc92", scale=5, edge=.7)
SHELL = paint("kabuk", "8a7a68", "d8ccb4", "fffaea", scale=2.6, crack=.35, edge=.7, stain="b08a60")
YOLK = paint("sari", "a04a0c", "f08a1c", "ffe07a", scale=3, edge=.5)
INK = paint("ic", "08070c", "14111a", "221c28", scale=2, edge=.1)
BRONZE = paint("tunc", "2a0c0a", "7a2a14", "f09040", scale=1.6, stroke=(3, 3, .6), bump=.6, edge=1.0, stain="4a1030")
MANE = paint("yele", "5a1c08", "d0701c", "ffd070", scale=1.8, stroke=(3.2, 3.2, .6), bump=.6, edge=1.0, stain="a03010")
SICKLE = paint("orak", "0a0a18", "2c2440", "a05a34", scale=1.6, stroke=(3, 3, .5), bump=.5, edge=1.0, stain="5a1a2a")
LEG = paint("bacak", "3a200c", "9a6a28", "f0c070", scale=3, stroke=(1, 1, 3), bump=.6, edge=.9)
SKIN = paint("yuz", "5a0c0c", "c02a1c", "ff8050", scale=3, edge=.8)
QUILL = paint("telek", "20222e", "686878", "e4dcc0", scale=2.4, stroke=(3, 3, .6), bump=.5, edge=.9, stain="35304a")
SOIL = paint("toprak", "140e0c", "3a2a20", "6e5238", scale=4, edge=.6, bump=.7)
WOOL = paint("atki", "6a1310", "bb3526", "f07848", scale=5, edge=.6)
EMBER, FLAME, CORE = light("alev_kok", "c8281a"), light("alev", "f8651c"), light("alev_ic", "ffd25a")
def feather(base, way, L, W, mat, up=(0, 0, 1), bend=.15, thick=.012, blunt=.75):
    d = V(*way).normalized(); u = V(*up); s = d.cross(u).normalized(); u = s.cross(d).normalized(); bm = bmesh.new(); rows = []
    for t, w in ((0, .3), (.45, 1), (.82, blunt)):
        c = V(*base) + d * L * t - u * bend * L * t * t
        rows.append([bm.verts.new(c + s * W * w * .5), bm.verts.new(c + u * thick * (1.4 - t)), bm.verts.new(c - s * W * w * .5), bm.verts.new(c - u * thick * (1 - t * .6))])
    tip = bm.verts.new(V(*base) + d * L - u * bend * L)
    for a, b in zip(rows, rows[1:]):
        for k in range(4): bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
    for k in range(4): bm.faces.new((rows[-1][k], rows[-1][(k + 1) % 4], tip))
    return make(bm, mat, sharp=85)
P, L = {}, {}
# --- Civciv: tüy topu, iri baş, küt kanat; bacağında atkıdan sökülmüş kırmızı iplik (sürü kiminse belli olsun).
def cw(co): t = soft((co.z - .185) / .05) * soft((.03 - co.y) / .05); return {"c_bas": t, "c_govde": 1 - t}
o = [bind(put(orb(.095, DOWN, 2, .008, 9, scale=(1, 1.12, .95)), (0, .012, .15)), "c_govde"), bind(put(orb(.072, DOWN, 2, .006, 9), (0, -.06, .262)), "c_bas"),
    bind(tube([(V(0, -.12, .262), .02), (V(0, -.155, .254), .012), (V(0, -.168, .248), .002)], BEAK, 5), "c_bas"), bind(feather((0, .1, .16), (0, 1, .7), .07, .05, DOWN, (0, -1, .6), .1, .012), "c_govde"), bind(feather((.0, -.05, .325), (.1, .5, 1), .05, .022, DOWN, (0, 1, 0), .4, .008), "c_bas")]
for s, n in ((1, "sol"), (-1, "sag")):
    o += [bind(put(orb(.013, INK, 1, 0), (s * .054, -.105, .275)), "c_bas"), bind(feather((s * .08, -.03, .185), (s * .35, 1, -.45), .11, .07, DOWN, (s, 0, .2), .1, .016), "c_kanat_" + n),
        bind(tube([(V(s * .035, 0, .08), .009), (V(s * .036, -.002, .012), .008)], BEAK, 4), "c_bacak_" + n)] + [bind(tube([(V(s * .036, 0, .012), .008), (V(s * .036 + dx, dy, .005), .003)], BEAK, 3), "c_bacak_" + n) for dx, dy in ((-.02, -.045), (.02, -.045), (0, .025))]
o.append(bind(put(ring(.0125, .006, WOOL, 6, 3), (.0355, 0, .045)), "c_bacak_sol"))
P["civciv"] = join(o, "civciv")
# --- Old Redcomb: ilk öten horozun ruhu. Tunçtan dökülmüş gibi, yelesi kor, kuyruğu gece; adam boyundan yüksek.
def hw(co): t = soft((-co.y - .12) / .25) * soft((co.z - 1.15) / .3); return {"h_boyun": t, "h_govde": 1 - t}
def nw(co): t = soft((co.z - 1.7) / .2); return {"h_bas": t, "h_boyun": 1 - t}
o = [bind(put(orb(.46, BRONZE, 3, .02, 2, scale=(.86, 1.25, .92)), (0, .08, 1.12), (.25, 0, 0)), hw),
    bind(tube([(V(0, -.2, 1.15), .3), (V(0, -.34, 1.4), .24), (V(0, -.4, 1.62), .175), (V(0, -.42, 1.82), .15), (V(0, -.42, 1.98), .125), (V(0, -.41, 2.06), .04)], MANE, 10, .01), nw, 10)]
for ring_, y, n in ((.36, .02, 9), (.44, .22, 9), (.42, .42, 8)): # Sırt ve böğür tüyleri kiremit gibi geriye yatar.
    for k in range(n): a = -.35 + (math.pi + .7) * k / (n - 1); d = V(math.cos(a) * .86, 0, math.sin(a)); o.append(bind(feather(V(0, y, 1.1 + y * .12) + d * ring_, d * .12 + V(0, 1, -.12), .36, .2, BRONZE if (k + n) % 3 else MANE, d, .1, .025), "h_govde"))
for z, y, n, r, l, q in ((1.42, -.33, 11, .24, .42, .45), (1.68, -.4, 9, .175, .36, .35), (1.9, -.42, 8, .15, .27, .3)):
    for k in range(n): a = math.tau * k / n + z; d = V(math.cos(a), math.sin(a), 0); o.append(bind(feather(V(0, y, z) + d * r, d * q + V(0, 0, -1), l, .17, MANE, d, -.1, .025), nw))
for k, (x, up, l, b) in enumerate(((-.22, .9, .95, .55), (.22, .9, .95, .55), (-.14, 1.5, 1.15, .6), (.14, 1.6, 1.15, .6), (-.05, 2.3, 1.2, .7), (.06, 2.2, 1.1, .7), (0, .4, .8, .3))):
    f = feather((x * .4, .55, 1.25), (x, 1, up), l, .2, SICKLE if k % 3 else MANE, (0, -1, .6), b, .03, .8); o.append(bind(f, chain(["h_kuyruk", "h_kuyruk2"], .2)))
o += [bind(tube([(V(0, -.54, 1.93), .062), (V(0, -.66, 1.91), .045), (V(0, -.76, 1.85), .02), (V(0, -.78, 1.8), .004)], BEAK, 6), "h_bas"), bind(put(orb(.045, SKIN, 1, 0, scale=(.6, .9, 2.2)), (.035, -.54, 1.76)), "h_bas"), bind(put(orb(.045, SKIN, 1, 0, scale=(.6, .9, 2.0)), (-.035, -.54, 1.77)), "h_bas")]
eyes = []
for s, n in ((1, "sol"), (-1, "sag")):
    o.append(bind(put(orb(.075, SKIN, 2, 0, scale=(.45, 1, 1)), (s * .105, -.47, 1.93)), "h_bas")); eyes.append(bind(put(orb(.028, CORE, 1, 0), (s * .14, -.485, 1.945)), "h_bas"))
    for k in range(6): o.append(bind(feather((s * (.4 + .01 * k), -.22 + k * .1, 1.38 - k * .035), (s * .12, 1, -.75 + k * .06), .62 - k * .03, .2, BRONZE if k % 2 else SICKLE, (s, 0, .3), .08, .03, .85), "h_kanat_" + n))
    x = s * .19
    o += [bind(put(orb(.17, BRONZE, 2, .01, scale=(.8, .95, 1.25)), (x, .07, .72)), "h_bacak_" + n), bind(tube([(V(x, .08, .6), .07), (V(x, .1, .42), .05), (V(x, .03, .2), .045), (V(x, .0, .05), .05)], LEG, 6), chain(["h_bacak_" + n, "h_diz_" + n], .08), 6), bind(tube([(V(x, .08, .2), .025), (V(x - s * .04, .22, .26), .003)], LEG, 4), "h_diz_" + n)]
    o += [bind(tube([(V(x, 0, .06), .042), (V(x + dx * .55, dy * .55, .07), .034), (V(x + dx, dy, .035), .024), (V(x + dx * 1.15, dy * 1.16, .0), .003)], LEG, 5), "h_diz_" + n) for dx, dy in ((0, -.34), (-.17, -.25), (.17, -.25), (0, .17))]
P["horoz"] = join(o, "horoz")
def tongue(y, h, r, back, mat, z): return tube([(V(0, y, z), r * .8), (V(0, y + back * .3, z + h * .3), r), (V(0, y + back * .75, z + h * .68), r * .55), (V(0, y + back, z + h), .004)], mat, 5)
L["horoz"] = join(eyes + [bind(tongue(y, h, r, b, m, 2.0), "h_ibik") for y, h, r, b, m in ((-.54, .2, .055, .08, FLAME), (-.48, .3, .06, .14, FLAME), (-.4, .36, .065, .22, FLAME), (-.32, .28, .055, .24, FLAME), (-.52, .1, .07, .04, EMBER), (-.44, .15, .075, .06, EMBER), (-.35, .13, .07, .1, EMBER), (-.47, .18, .035, .08, CORE), (-.39, .22, .04, .13, CORE))], "horoz_i")
# --- Eşyalar
def egg(top=1.0, jag=0):
    prof = [(math.sin(a) * .125 * (1 - .12 * math.cos(a)), .16 - math.cos(a) * .16) for a in [math.pi * k / 7 for k in range(1, 7)]]
    return lathe([(.02, 0)] + prof + [(.02, .32)], SHELL, 10, .002)
P["yumurta"] = join([egg(), put(blob(.05, WOOL, 6, .4, .004), (0, -.122, .17), (math.pi / 2, 0, 0))], "yumurta") # Hocanın balmumu mührü.
o = [lathe([(.02, 0), (.07, .015), (.108, .06), (.122, .12), (.12, .16)], SHELL, 10, .002, jag=.035), put(lathe([(.02, 0), (.1, .004)], YOLK, 10, 0), (0, 0, .085))]
P["kabuk"] = join(o, "kabuk")
P["tuy"] = join([feather((0, .3, 0), (0, -1, 0), .6, .15, QUILL, (0, 0, 1), .12, .018, .8), tube([(V(0, .42, -.01), .004), (V(0, .28, 0), .011)], BEAK, 4)], "tuy")
P["kazik"] = join([blob(.24, SOIL, 9, .3, .05)] + [put(orb(R(.03, .055), SOIL, 1, .01), (math.cos(a) * .19, math.sin(a) * .19, .035)) for a in [math.tau * k / 6 + .3 for k in range(6)]], "kazik")
SMALL = {"civciv": 3.4, "yumurta": 2.2, "kabuk": 2.2, "tuy": 1.3}
for n, k in SMALL.items(): P[n].data.transform(Matrix.Scale(k, 4)) # Küçükler atlasta büyük yer alsın.
bake(list(P.values()), "kulucka", 512 if FAST else 1024, 6 if FAST else 32)
for n, k in SMALL.items(): P[n].data.transform(Matrix.Scale(1 / k, 4))
for n in ("horoz",): P[n] = join([P[n], L[n]], n)

def legs(t, p, k=1.0):
    for n, q in (("sol", 0), ("sag", .5)): u = t + q; p["c_bacak_" + n] = (-.9 * k * wave(u * 1), 0, 0); p["h_bacak_" + n] = (-.6 * k * wave(u), 0, 0); p["h_diz_" + n] = (-.75 * k * max(0, wave(u, 1, .25)), 0, 0)
    return p
def idle(t):
    s, peck = wave(t), key(t, (.55, 0), (.6, 1), (.64, .3), (.69, 1), (.75, 0)); look = key(t, (0, 0), (.1, 1), (.4, 1), (.46, -1), (.5, 0))
    return {"c_govde.s": (1 + .03 * s, 1 + .03 * s, 1 - .03 * s), "c_govde": (.75 * peck, 0, 0), "c_bas": (.6 * peck, .15 * look, .5 * look), "c_kanat_sol": (0, -.08 * s, 0), "c_kanat_sag": (0, .08 * s, 0), "h_govde.p": (0, 0, .015 * s), "h_boyun": (.04 * s, 0, .12 * look), "h_bas": (-.05 * s, .06 * look, .3 * look), "h_kanat_sol": (0, -.06 - .03 * s, 0), "h_kanat_sag": (0, .06 + .03 * s, 0), "h_kuyruk": (.05 * wave(t, 1, -.2), 0, .05 * s), "h_kuyruk2": (.08 * wave(t, 1, -.3), 0, .08 * s), "h_ibik": (.05 * wave(t, 3), .08 * wave(t, 2), 0), "h_ibik.s": (1, 1, 1 + .1 * wave(t, 4))}
def run(t):
    b = wave(t, 2, -.05); u = (t * 2) % 1; peck = key(u, (0, 0), (.62, 1), (.82, -.35), (1, 0)); p = legs(t, {})
    p.update({"c_kok.p": (0, 0, .018 + .02 * b), "c_govde": (.12, .16 * wave(t), 0), "c_bas": (-.1, -.12 * wave(t), 0), "c_kanat_sol": (0, -.5 - .35 * b, 0), "c_kanat_sag": (0, .5 + .35 * b, 0), "h_kok.p": (0, 0, .04 + .05 * b), "h_govde": (.08, .05 * wave(t), .05 * wave(t)), "h_boyun": (-.05 + .16 * peck, 0, 0), "h_bas": (-.1 - .16 * peck, 0, 0), "h_kanat_sol": (0, -.12 - .1 * b, 0), "h_kanat_sag": (0, .12 + .1 * b, 0), "h_kuyruk": (-.1 + .08 * b, 0, .1 * wave(t)), "h_kuyruk2": (-.1 + .14 * wave(t, 2, -.2), 0, .14 * wave(t)), "h_ibik": (-.3 + .1 * b, 0, 0)})
    return p
def attack(t):
    v = key(t, (0, 0), (.25, -.6), (.45, 1), (.6, .8), (1, 0)); f = abs(v); hop = key(t, (0, 0), (.2, .3), (.42, 1), (.7, 0)); p = idle(0)
    p.update({"c_kok.p": (0, -.05 * v, .09 * hop), "c_govde": (.55 * v, 0, 0), "c_bas": (.35 * v, 0, 0), "c_kanat_sol": (0, -1.5 * hop, 0), "c_kanat_sag": (0, 1.5 * hop, 0), "h_kok.p": (0, -.18 * v, .32 * hop), "h_govde": (-.35 * hop + .2 * v, 0, 0), "h_boyun": (-.3 * hop + .5 * max(v, 0), 0, 0), "h_bas": (.35 * v, 0, 0), "h_kanat_sol": (-.2 * hop, -1.15 * hop, 0), "h_kanat_sag": (-.2 * hop, 1.15 * hop, 0), "h_bacak_sol": (-1.25 * v, 0, 0), "h_diz_sol": (.35 * v, 0, 0), "h_bacak_sag": (-.75 * v, 0, 0), "h_kuyruk": (.4 * f, 0, 0), "h_kuyruk2": (.3 * f, 0, 0), "h_ibik.s": (1.1, 1.1, 1 + .6 * hop)})
    return p
def hit(t):
    v = key(t, (0, .4), (.2, 1), (1, 0)); p = idle(0)
    p.update({"c_kok.p": (0, .05 * v, .02 * v), "c_govde": (-.45 * v, .2 * v, 0), "c_bas": (-.4 * v, 0, .3 * v), "c_kanat_sol": (0, -1.2 * v, 0), "c_kanat_sag": (0, 1.2 * v, 0), "h_govde": (-.2 * v, 0, .1 * v), "h_boyun": (-.3 * v, 0, .2 * v), "h_bas": (-.3 * v, 0, .2 * v), "h_kanat_sol": (0, -.6 * v, 0), "h_kanat_sag": (0, .6 * v, 0), "h_kuyruk": (.4 * v, 0, 0)})
    return p
def die(t):
    """Civciv tüy topu olup büzülür (yumurtaya döner). Horoz son kez öter, kanat açar, ışığa çözülür."""
    k = key(t, (.15, 0), (.8, 1)); c = key(t, (0, 0), (.3, 1), (.75, 1), (1, .8)); p = idle(0)
    p.update({"c_govde": (.5 * k, 0, 0), "c_govde.s": (1 - .3 * k, 1 - .3 * k, 1 - .55 * k), "c_bas": (.9 * k, 0, .4 * k), "c_bas.s": 1 - .3 * k, "c_bacak_sol": (1.2 * k, 0, 0), "c_bacak_sag": (1.2 * k, 0, 0), "c_kok.p": (0, 0, -.05 * k), "h_govde": (-.35 * c, 0, 0), "h_boyun": (-.3 * c, 0, 0), "h_bas": (-.65 * c, 0, 0), "h_kanat_sol": (0, -1.3 * c, 0), "h_kanat_sag": (0, 1.3 * c, 0), "h_ibik.s": (1 + .3 * c, 1 + .3 * c, 1 + 1.2 * c), "h_kuyruk": (.4 * c, 0, 0), "h_kok.p": (0, 0, .25 * k)})
    return p
for n, sec, f in (("idle", 2.4, idle), ("run", .5, run), ("attack", .45, attack), ("hit", .3, hit), ("die", .9, die)): clip(arm_, n, sec, f)
for n in ("civciv", "horoz"):
    P[n].parent = arm_; m = P[n].modifiers.new("iskelet", 'ARMATURE'); m.object = arm_
    assert not [v for v in P[n].data.vertices if not v.groups], n
total = 0
for n, o in P.items(): tris = sum(len(p.vertices) - 2 for p in o.data.polygons); total += tris; print(n, tris)
assert total <= 5200, total
for o in bpy.context.scene.objects: o.select_set(o == arm_ or o in P.values())
bpy.context.scene.render.fps = FPS
bpy.ops.export_scene.gltf(filepath=str(ROOT / "assets/models/MDL_114.glb"), export_format='GLB', export_yup=True, use_selection=True, export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_optimize_animation_size=True, export_skins=True, export_influence_nb=4, export_tangents=True, export_vertex_color='NONE', export_attributes=False)
print("assets/models/MDL_114.glb", total)
