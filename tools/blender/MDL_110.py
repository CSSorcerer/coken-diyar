"""MDL_110 Tavuk Büyücüsü (boyanmış, iskeletli). Ön yüz -Y, sağ kanat -X. Dik duran yaşlı tavuk: lacivert medrese cübbesi (içi yıldız haritası, bazı yıldızı sökük),
kırmızı atkı, boynunda söndürülmemiş fener, alev gibi yanan düşük ibik, kanat altında koli.
Asanın iki başı da modeldedir: asa_tas (WPN_010, sönük güneş taşı) ve asa_horoz (WPN_011, rüzgâr horozu); kuşanılmayan gizlenir (player/hero_rig.gd).
Klipler: idle run attack run_attack cast hit die + glide call channel rest scratch."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(110)
def lift(p):
    """Baş gövdeye göre iri ve yukarıda: 256 pikselde yüzü okunsun."""
    v = Vector(p); t = soft((v.z - .95) / .15); c = Vector((0, -.08, 1.1)); return v.lerp(c + (v - c) * 1.3 + Vector((0, -.012, .075)), t)
HEAD = ("kafa", "cene", "ibik", "ibik2")
HAND = V(-.47, -.27, .63) # Asayı tutan kanat ucu.
BONES = {
    "kok": (None, (0, 0, 0)), "kalca": ("kok", (0, .02, .4)), "gogus": ("kalca", (0, 0, .66)), "boyun": ("gogus", (0, -.03, .92)), "kafa": ("boyun", (0, -.08, 1.12)), "cene": ("kafa", (0, -.17, 1.135)),
    "ibik": ("kafa", (0, -.06, 1.26)), "ibik2": ("ibik", (0, .03, 1.38)), "kuyruk": ("kalca", (0, .27, .62)),
    "kanat_sol": ("gogus", (.27, .0, .88)), "dirsek_sol": ("kanat_sol", (.4, -.02, .7)), "el_sol": ("dirsek_sol", (.42, -.2, .6)),
    "kanat_sag": ("gogus", (-.27, .0, .88)), "dirsek_sag": ("kanat_sag", (-.4, -.04, .7)), "el_sag": ("dirsek_sag", (-.45, -.2, .63)),
    "asa": ("el_sag", tuple(HAND)), "asa_tas": ("asa", (HAND.x, HAND.y, 1.42)), "asa_horoz": ("asa", (HAND.x, HAND.y, 1.42)),
    "bacak_sol": ("kalca", (.12, .02, .34)), "diz_sol": ("bacak_sol", (.12, .0, .19)), "bacak_sag": ("kalca", (-.12, .02, .34)), "diz_sag": ("bacak_sag", (-.12, .0, .19)),
    "etek_on": ("kalca", (0, -.26, .58)), "etek_ark": ("kalca", (0, .26, .58)), "etek_sol": ("kalca", (.28, 0, .58)), "etek_sag": ("kalca", (-.28, 0, .58)),
    "atki_a": ("gogus", (.1, .17, .99)), "atki_a2": ("atki_a", (.2, .4, .86)), "fener": ("boyun", (0, -.24, .93)), "koli": ("gogus", (.32, .02, .6)),
}
arm_ = rig({n: (up, tuple(lift(at)) if n in HEAD else at) for n, (up, at) in BONES.items()})
PLUME = paint("tuy", "3f3a3a", "8f8574", "dccca4", scale=2.4, stroke=(3, 3, .8), bump=.5, edge=.75, stain="6a4a2a")
HACKLE = paint("yele", "4a3218", "b08a48", "f4d894", scale=2.6, stroke=(3.2, 3.2, .7), bump=.5, edge=.85, stain="8a5a20")
QUILL = paint("telek", "1c1e2a", "555464", "a7a08c", scale=2.6, stroke=(3, 3, .6), bump=.5, edge=.8, stain="35304a")
ROBE = paint("cubbe", "0a0c20", "212a56", "5464a0", scale=1.7, stroke=(2.2, 2.2, .4), bump=.35, edge=.75, stain="3a1f45")
LINING = paint("astar", "0a0a24", "20245c", "5058a8", scale=2.6, stroke=(1.5, 1.5, 1.5), edge=.3, stain="5a2a70")
WORN = paint("yipranmis", "2a2c3a", "6a6c80", "b4b0a8", scale=4, stroke=(3, 3, .5), edge=.6) # Ağarmış etek ucu.
GILT = paint("sirma", "4a3110", "b08430", "ffdf88", scale=4, edge=1.0, bump=.4)
WOOL = paint("atki", "6a1310", "bb3526", "f07848", scale=3, stroke=(3, 3, .5), edge=.6)
SCALE_ = paint("ayak", "4a2c12", "b07c34", "f2c878", scale=5, stroke=(1, 1, 3), edge=.8, bump=.6)
BEAK = paint("gaga", "5a3412", "c48a3a", "ffdc92", scale=4, edge=.8)
SKIN = paint("yuz", "5e0f12", "b02a22", "f0705a", scale=5, edge=.6) # İbik kökü, sakal, göz çevresi.
WOOD = paint("asa", "1c1418", "4c3a34", "8a7058", scale=3, stroke=(3, 3, .3), edge=.8, bump=.5)
BRASS = paint("pirinc", "33200e", "8a6428", "e8b858", scale=3, stain="2f6b52", edge=1.0)
PARCEL = paint("koli", "5e4126", "a87c49", "d8b077", scale=2, stroke=(.6, 3, 3), stain="6a3a20", edge=.7)
ROPE = paint("ip", "4b3a26", "8f7750", "cbb588", scale=6, edge=.5)
DARK = paint("ic", "08070c", "14111a", "221c28", scale=2, edge=.1)
EMBER, FLAME, CORE, LAMP, STONE, EYE, STAR, SEAM = light("alev_kok", "c8281a"), light("alev", "f8651c"), light("alev_ic", "ffd25a"), light("fener", "ffcf6b"), light("tas", "ffb347"), light("goz", "ffdf8a"), light("yildiz", "a9b4e8"), light("sizinti", "ffb85a")

def feather(base, way, L, W, mat, up=(0, 0, 1), bend=.15, thick=.012, blunt=.75):
    """Tek tüy: orta damarı kabarık, ucu yuvarlak, hafif kıvrık (22 üçgen)."""
    d = V(*way).normalized(); u = V(*up); s = d.cross(u).normalized(); u = s.cross(d).normalized(); bm = bmesh.new(); rows = []
    for t, w in ((0, .3), (.45, 1), (.82, blunt)):
        c = V(*base) + d * L * t - u * bend * L * t * t
        rows.append([bm.verts.new(c + s * W * w * .5), bm.verts.new(c + u * thick * (1.4 - t)), bm.verts.new(c - s * W * w * .5), bm.verts.new(c - u * thick * (1 - t * .6))])
    tip = bm.verts.new(V(*base) + d * L - u * bend * L)
    for a, b in zip(rows, rows[1:]):
        for k in range(4): bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
    for k in range(4): bm.faces.new((rows[-1][k], rows[-1][(k + 1) % 4], tip))
    return make(bm, mat, sharp=85)

def star(at, r, mat, face=(0, -1, 0)):
    """Cübbeye işlenmiş dört uçlu yıldız."""
    n = V(*face).normalized(); s = n.cross(V(0, 0, 1)).normalized(); u = s.cross(n); bm = bmesh.new(); c = V(*at)
    pts = [bm.verts.new(c + (s * math.cos(a) + u * math.sin(a)) * (r if k % 2 == 0 else r * .34)) for k, a in enumerate([math.tau * k / 8 for k in range(8)])]
    top = bm.verts.new(c + n * .008)
    for k in range(8): bm.faces.new((top, pts[k], pts[(k + 1) % 8]))
    return make(bm, mat, sharp=80)

# ---------- Cübbe: önü açık, içi görünen kalın kumaş. Yarıçap (x, y) ve merkez kayması aşağıdan yukarı.
GOWN = [(.47, .49, .045, .13), (.45, .465, .04, .24), (.415, .43, .035, .38), (.375, .4, .03, .52), (.345, .365, .02, .66), (.31, .31, .01, .8), (.24, .235, 0, .92), (.16, .16, -.02, .99)]
OPEN = (.62, .56, .47, .4, .33, .3, .34, .5) # Ön açıklığın yarı açısı.
SIDES = 24
tear = [R(-.05, .04) for _ in range(SIDES + 1)]
def gown(mat, inner=False):
    bm = bmesh.new(); rows = []
    for n, ((rx, ry, cy, z), gap) in enumerate(zip(GOWN, OPEN)):
        k_ = 1 - n / (len(GOWN) - 1); row = []
        for k in range(SIDES + 1):
            a = -math.pi / 2 + gap + (math.tau - 2 * gap) * k / SIDES
            w = 1 + .075 * k_ * math.sin(a * 8 + n * .25) + .03 * k_ * math.sin(a * 17)
            if inner: w -= .035
            row.append(bm.verts.new((math.cos(a) * rx * w, cy + math.sin(a) * ry * w, z + (tear[k] if n == 0 else 0))))
        rows.append(row)
    for a, b in zip(rows, rows[1:]):
        for k in range(SIDES): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]) if not inner else (a[k + 1], a[k], b[k], b[k + 1]))
    edge = [[tuple(r[e].co) for r in rows] for e in (0, -1)]; low = [tuple(v.co) for v in rows[0]]
    bmesh.ops.triangulate(bm, faces=bm.faces)
    for f in bm.faces: f.smooth = True
    me = bpy.data.meshes.new("m"); bm.to_mesh(me); bm.free()
    at = me.attributes.new("kayma", 'FLOAT_VECTOR', 'POINT'); at.data.foreach_set("vector", [R(-9, 9)] * 3 * len(me.vertices))
    me.materials.append(mat); o = bpy.data.objects.new("p", me); bpy.context.scene.collection.objects.link(o)
    return o, edge, low

def skirt(co):
    """Cübbe: yukarısı gövdeye, aşağısı yönüne göre dört etek kemiğine bağlı."""
    down = soft((.62 - co.z) / .42)
    if down <= 0: return {"gogus": soft((co.z - .56) / .24), "kalca": 1 - soft((co.z - .56) / .24)}
    a = math.atan2(co.y, co.x); side = {n: max(0, math.cos(a - t)) ** 2 for n, t in (("etek_sol", 0), ("etek_ark", math.pi / 2), ("etek_sag", math.pi), ("etek_on", -math.pi / 2))}
    top = sorted(side.items(), key=lambda p: -p[1])[:2]
    return {"kalca": 1 - down, top[0][0]: down} if down < .5 else dict(top)
def body_w(co): t = soft((co.z - .5) / .26); return {"gogus": t, "kalca": 1 - t}
def neck_w(co): t = soft((co.z - .88) / .16); return {"boyun": t, "gogus": 1 - t} if co.z < 1.06 else {"kafa": soft((co.z - 1.04) / .1), "boyun": 1 - soft((co.z - 1.04) / .1)}
def smooth_groups(o, times=4):
    bpy.context.view_layer.objects.active = o
    for x in bpy.context.scene.objects: x.select_set(x == o)
    bpy.ops.object.mode_set(mode='WEIGHT_PAINT')
    bpy.ops.object.vertex_group_smooth(group_select_mode='ALL', factor=.5, repeat=times, expand=0)
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    return o

P, L = {}, {}
outer, edges, low = gown(ROBE); lining, _, _ = gown(LINING, True)
trim = [bind(tube([(V(*p) * 1.0, .013) for p in e], GILT, 4), skirt) for e in edges]
hem = bind(tube([(V(*p) + V(0, 0, .012), .014) for p in low], WORN, 3), skirt)
collar = bind(tube([(V(math.cos(a) * .185, -.01 + math.sin(a) * .17, .985 + .03 * math.sin(a)), .04) for a in [-1.0 + (math.pi + 2.0) * k / 10 for k in range(11)]], ROBE, 5), "gogus")
stars = []
for a, z, r in ((1.05, .3, .035), (1.45, .4, .026), (1.85, .27, .04), (2.2, .42, .024), (.6, .36, .03), (2.7, .33, .032), (.25, .46, .022), (3.05, .5, .024), (1.55, .56, .02)): # Sırtta küçük bir takımyıldız.
    k = min(range(len(GOWN) - 1), key=lambda n: abs(GOWN[n][3] - z)); rx, ry, cy, _ = GOWN[k]; f = 1.075; n_ = (math.cos(a), math.sin(a), .15)
    stars.append(bind(star((math.cos(a) * rx * f, cy + math.sin(a) * ry * f, z), r, GILT, n_), skirt))
# Gövde: tüylü geniş göğüs, bacak paçası; önde iki sıra göğüs tüyü.
belly = bind(put(orb(.31, PLUME, 2, .008, 3, scale=(1.0, 1.08, 1.16)), (0, 0, .62)), body_w)
chest = []
for z, n, r, l in ((.44, 5, .3, .17), (.56, 5, .325, .17), (.68, 5, .315, .16), (.8, 4, .275, .16)):
    for k in range(n):
        a = -math.pi / 2 + (k - (n - 1) / 2) * .27; o = V(math.cos(a), math.sin(a), 0)
        chest.append(bind(feather(o * r + V(0, .0, z + .1), o * .25 + V(R(-.06, .06), 0, -1), l, .12, PLUME if (k + int(z * 50)) % 3 else HACKLE, o, .12, .02), body_w))
tail = []
for k, (x, up, l, m) in enumerate(((-.17, .9, .34, QUILL), (.17, .9, .34, QUILL), (-.1, 1.5, .42, HACKLE), (.1, 1.4, .42, QUILL), (0, 2.1, .47, QUILL), (-.05, 2.6, .36, HACKLE), (.06, 2.5, .33, PLUME))):
    tail.append(bind(feather((x * .5, .3, .62), (x * 1.6, 1, up), l, .13, m, (0, -1, .6), .3, .02, .9), "kuyruk"))
P["govde"] = join([smooth_groups(bind(outer, skirt)), smooth_groups(bind(lining, skirt)), hem, collar, belly] + trim + stars + chest + tail, "govde")
# Boyun ve baş: yele tüyleri iki kat, yüz kırmızı deri, kalın kaş tüyü (kıdemli bakış).
neck = bind(tube([(V(0, .01, .84), .17), (V(0, -.03, .96), .135), (V(0, -.07, 1.08), .112), (V(0, -.085, 1.17), .118), (V(0, -.085, 1.235), .09), (V(0, -.08, 1.275), .03)], HACKLE, 12, .004), neck_w, 12)
hackle = []
for z, n, r, l, q, g in ((1.045, 12, .124, .17, .45, .35), (1.12, 9, .114, .15, .35, 1.15), (1.2, 7, .1, .13, .3, 1.75)):
    for k in range(n):
        a = -math.pi / 2 + g + (math.tau - 2 * g) * k / (n - 1); o = V(math.cos(a), math.sin(a), 0)
        hackle.append(bind(feather(V(0, -.07 if z > 1.1 else -.055, z) + o * r, o * q + V(0, 0, -1), l, .085, HACKLE if k % 3 else PLUME, o, -.1, .012), neck_w))
face = [put(orb(.06, SKIN, 2, .003, scale=(.5, 1, .95)), (s * .09, -.13, 1.165)) for s in (-1, 1)]
brow = [feather((s * .05, -.2, 1.2), (s * .75, .75, .42), .15, .05, PLUME, (0, 0, 1), .1, .014) for s in (-1, 1)]
upper = tube([(V(0, -.165, 1.165), .046), (V(0, -.225, 1.158), .034), (V(0, -.275, 1.135), .017), (V(0, -.29, 1.112), .004)], BEAK, 7)
beard = [put(orb(.03, SKIN, 1, 0, scale=(.55, .7, 1.7)), (s * .026, -.17, 1.075), (.1, s * .1, 0)) for s in (-1, 1)]
comb = put(tube([(V(0, -.16, 1.25), .02), (V(0, -.09, 1.285), .03), (V(0, .0, 1.275), .025), (V(0, .05, 1.22), .012)], SKIN, 5), (0, 0, 0))
P["bas"] = join([neck] + hackle + [bind(o, "kafa") for o in face + brow + [upper, comb]] + [bind(o, "cene") for o in beard + [tube([(V(0, -.16, 1.135), .03), (V(0, -.215, 1.125), .02), (V(0, -.25, 1.115), .004)], BEAK, 5)]], "bas")
L["goz"] = bind(join([put(orb(.025, EYE, 2, 0, scale=(.6, 1, 1)), (s * .113, -.15, 1.177)) for s in (-1, 1)], "goz_i"), "kafa")
P["bebek"] = bind(join([put(orb(.0135, DARK, 1, 0, scale=(.7, 1, 1)), (s * .1225, -.163, 1.175)) for s in (-1, 1)], "bebek"), "kafa")
def tongue(y, h, r, back, mat, z=1.265, x=0.0): return tube([(V(x * .5, y, z), r * .7), (V(x, y + back * .3, z + h * .3), r), (V(x * 1.25, y + back * .75, z + h * .68), r * .55), (V(x * 1.1, y + back, z + h), .003)], mat, 5)
flames = [(-.15, .1, .03, .05), (-.1, .16, .036, .09), (-.045, .2, .038, .13), (.01, .15, .032, .15), (.05, .1, .024, .14)]
L["alev"] = join([bind(tongue(y, h * .55, r * 1.12, b * .55, EMBER, 1.262), chain(["ibik", "ibik2"], .06)) for y, h, r, b in flames[:4]] + [bind(tongue(y, h, r, b, FLAME), chain(["ibik", "ibik2"], .06)) for y, h, r, b in flames] + [bind(tongue(y, h, r, .09, FLAME, 1.255, x), chain(["ibik", "ibik2"], .06)) for x, y, h, r in ((-.035, -.07, .13, .03), (.037, -.035, .14, .03))] + [bind(tongue(y - .012, h * .62, r * .62, b * .6, CORE, 1.27), chain(["ibik", "ibik2"], .06)) for y, h, r, b in flames[1:4]], "alev_i")
for o in [L["alev"]]:
    for v in o.data.vertices: v.co.x *= 1.3
for o in (P["bas"], L["goz"], P["bebek"], L["alev"]):
    for v in o.data.vertices: v.co = lift(v.co)
# Atkı, boyundaki fener.
P["atki"] = join([bind(put(lathe([(.17, 0), (.205, .035), (.19, .075), (.14, .1)], WOOL, 14, .012, 5), (0, -.025, .965)), "gogus"),
    bind(tube([(V(.1, .15, .99), .045), (V(.15, .27, .95), .056), (V(.2, .4, .86), .062), (V(.23, .53, .72), .066), (V(.21, .65, .62), .016)], WOOL, 5), chain(["atki_a", "atki_a2"], .1)),
    bind(tube([(V(-.03, .18, .97), .04), (V(-.05, .28, .86), .052), (V(-.07, .35, .72), .056), (V(-.06, .39, .6), .014)], WOOL, 5), chain(["atki_a", "atki_a2"], .16))], "atki")
fx, fy = 0, -.275
cage = [put(lathe([(.045, 0), (.052, .012), (.046, .02)], BRASS, 6, 0), (fx, fy, .775)), put(lathe([(.056, 0), (.04, .03), (.012, .055)], BRASS, 6, 0), (fx, fy, .872)), put(ring(.018, .005, BRASS, 6, 3), (fx, fy, .94), (math.pi / 2, 0, 0))]
for k in range(4): a = math.tau * k / 4 + .78; cage.append(tube([(V(fx + math.cos(a) * .043, fy + math.sin(a) * .043, .79), .005), (V(fx + math.cos(a) * .043, fy + math.sin(a) * .043, .876), .005)], BRASS, 3))
P["fener"] = join([bind(o, "fener") for o in cage] + [bind(tube([(V(0, fy, .95), .007), (V(s * .1, -.21, 1.0), .007), (V(s * .16, -.08, 1.03), .007)], ROPE, 3), "gogus") for s in (-1, 1)], "fener_")
L["fener"] = bind(put(orb(.034, LAMP, 2, 0, scale=(1, 1, 1.3)), (fx, fy, .83)), "fener")
# Bacak: tüylü paça, pullu ayak, üç uzun parmak, bir arka tırnak.
for s, n in ((1, "sol"), (-1, "sag")):
    x = s * .12; toes = [tube([(V(x, .0, .035), .022), (V(x + dx * .5, dy * .5, .042), .019), (V(x + dx, dy, .022), .015), (V(x + dx * 1.16, dy * 1.17, .006), .003)], SCALE_, 5) for dx, dy in ((0, -.19), (-.1, -.145), (.1, -.145), (-s * .02, .1))]
    P["ayak_" + n] = join([bind(put(orb(.1, PLUME, 2, .008, scale=(.9, .95, 1.25)), (x, .01, .31)), "bacak_" + n), bind(tube([(V(x, .01, .27), .034), (V(x, .015, .18), .026), (V(x, .0, .1), .024), (V(x, -.005, .03), .028)], SCALE_, 7), chain(["bacak_" + n, "diz_" + n], .05), 7), bind(tube([(V(x, .02, .1), .012), (V(x - s * .035, .06, .105), .003)], SCALE_, 4), "diz_" + n)] + [bind(t, "diz_" + n) for t in toes], "ayak_" + n)
# Kanat-kol: geniş yenli kol, yenden çıkan telekler el gibi.
def wing(s, n, tip):
    sleeve = tube([(V(s * .2, .02, .93), .085), (V(s * .29, .01, .86), .115), (V(s * .36, -.01, .77), .125), (V(s * .405, -.05, .69), .14), (V(s * .425, -.12, .64), .16), (V(s * .43, -.155, .62), .15)], ROBE, 10, .006)
    cuff = put(ring(.15, .016, GILT, 10, 3, (1, 1, 1)), (s * .43, -.155, .62), (1.05, 0, s * .1)); inside = put(lathe([(.02, 0), (.145, .01)], LINING, 10, 0), (s * .43, -.16, .615), (1.05, 0, 0))
    out = [bind(sleeve, chain(["gogus", "kanat_" + n, "dirsek_" + n], .07), 10), bind(cuff, "dirsek_" + n), bind(inside, "dirsek_" + n)]
    for k in range(5): # Üç kısa parmak öne, iki uzun telek aşağı sarkar.
        a = (k - 2) * .34; way = V(s * .02 + math.sin(a) * .5, -.75, -.25 - .1 * abs(k - 2)) if k < 4 else V(s * .5, .1, -1)
        out.append(bind(feather(V(s * .43, -.14, .63) + V(math.sin(a) * .05, 0, .02 * math.cos(a)), way, .2 if k < 4 else .26, .07, QUILL if k % 2 else HACKLE, (0, 0, 1), .3, .014, .85), "el_" + n))
    for k in range(3): out.append(bind(feather((s * (.42 + .02 * k), -.08 + k * .055, .66), (s * .25, .25 + k * .12, -1), .27 - k * .02, .085, QUILL if k % 2 else PLUME, (s, 0, .2), .08, .014, .85), "dirsek_" + n))
    return out
P["kanat_sol"] = join(wing(1, "sol", None), "kanat_sol"); hx, hy = HAND.x, HAND.y
P["kanat_sag"] = join(wing(-1, "sag", None) + [
    bind(tube([(V(hx + .02, hy, .01), .02), (V(hx - .008, hy - .005, .35), .026), (V(hx + .008, hy, .7), .026), (V(hx - .006, hy, 1.05), .028), (V(hx, hy, 1.42), .025)], WOOD, 6, .006), "asa"),
    bind(put(lathe([(.034, 0), (.038, .03), (.034, .12), (.03, .13)], WOOL, 7, .003), (hx, hy, .57)), "asa"), bind(put(lathe([(.012, -.02), (.03, .0), (.034, .07)], BRASS, 6, 0), (hx + .02, hy, .02)), "asa"),
    bind(tube([(V(hx, hy, 1.4), .026), (V(hx, hy + .01, 1.5), .027), (V(hx, hy - .02, 1.61), .027), (V(hx, hy - .1, 1.66), .025), (V(hx, hy - .19, 1.62), .022), (V(hx, hy - .215, 1.53), .019), (V(hx, hy - .165, 1.465), .014), (V(hx, hy - .115, 1.485), .006)], WOOD, 6, .004), "asa_tas"),
    bind(put(ring(.052, .009, BRASS, 7, 3), (hx, hy - .1, 1.555), (0, math.pi / 2, 0)), "asa_tas"), bind(put(ring(.03, .01, BRASS, 7, 3), (hx, hy, 1.43)), "asa_tas"),
    # Rüzgâr horozu: medresenin çatısından sökülmüş; yön kolları ve tenekeden horoz.
    bind(tube([(V(hx, hy, 1.4), .014), (V(hx, hy, 1.63), .009)], BRASS, 5), "asa_horoz"), bind(put(lathe([(.03, 0), (.045, .02), (.03, .04)], BRASS, 7, 0), (hx, hy, 1.42)), "asa_horoz"),
    bind(tube([(V(hx, hy - .13, 1.49), .007), (V(hx, hy + .13, 1.49), .007)], BRASS, 4), "asa_horoz"), bind(tube([(V(hx - .13, hy, 1.49), .007), (V(hx + .13, hy, 1.49), .007)], BRASS, 4), "asa_horoz"),
    bind(put(plate([(-.19, .02), (-.135, .035), (-.12, .085), (-.095, .12), (-.06, .085), (-.045, .03), (.03, .02), (.075, .07), (.1, .135), (.14, .1), (.15, .03), (.11, -.03), (.04, -.07), (.0, -.075), (-.06, -.05), (-.12, .0)], .016, BRASS, .003, under=True), (hx + .008, hy, 1.7), (math.pi / 2, 0, math.pi / 2)), "asa_horoz")], "kanat_sag")
L["tas"] = bind(put(orb(.034, STONE, 2, 0), (hx, hy - .1, 1.555)), "asa_tas")
# Koli kanat altında: ipinin arasından ışık sızar.
cx, cy, cz, w, d, h = .335, .06, .6, .15, .3, .21
def rope(pts): return tube([(V(*p), .011) for p in pts], ROPE, 4)
P["koli"] = bind(join([put(block((w, d, h), PARCEL, .008, 1, .016), (cx, cy, cz), (0, .12, 0)), rope([(cx - w * .53, cy, cz - h * .55), (cx + w * .5, cy, cz - h * .52), (cx + w * .56, cy, cz + h * .5), (cx - w * .46, cy, cz + h * .55), (cx - w * .53, cy, cz - h * .55)]), rope([(cx + .0, cy - d * .53, cz + h * .54), (cx + .02, cy + d * .53, cz + h * .54), (cx, cy + d * .53, cz - h * .54), (cx - .01, cy - d * .53, cz - h * .54), (cx, cy - d * .53, cz + h * .54)]),
    put(lathe([(.032, 0), (.028, .012)], SKIN, 8, .003), (cx + w * .56, cy, cz), (0, math.pi / 2, 0))], "koli_"), "koli")
L["koli"] = bind(join([put(solid((.006, d * .62, .012), SEAM, 0), (cx + w * .56, cy + .02, cz + h * .22)), put(solid((w * .6, .006, .01), SEAM, 0), (cx, cy - d * .515, cz + .03))], "koli_i"), "koli")
bake(list(P.values()), "tavuk", 512 if FAST else 1024, 6 if FAST else 14)
body = join(list(P.values()) + list(L.values()), "tavuk")

# ---------- Klipler. Uzuv -x öne kalkar; kanat y ekseninde yana açılır (sol -y, sağ +y yukarı).
def soft_parts(t, turns, front, back, side, lag=0.0):
    a, b = wave(t, turns, -.1), wave(t, turns, -.25)
    return {"etek_on": (front * a, 0, 0), "etek_ark": (lag + back * a, 0, 0), "etek_sol": (lag * .4, side * a, 0), "etek_sag": (lag * .4, side * a, 0), "atki_a": (lag * 1.2 + back * b, 0, side * a * 2), "atki_a2": (lag + back * 2 * a, 0, side * 3 * b),
        "kuyruk": (back * .8 * b + lag * .2, 0, side * .8 * a), "ibik": (.10 * wave(t, 3) + lag * .5, .08 * wave(t, 2, .3), 0), "ibik2": (.2 * wave(t, 4, .1) + lag * .5, .16 * wave(t, 3, .2), 0), "ibik.s": (1, 1, 1 + .1 * wave(t, 4, .4)), "fener": (.07 * wave(t, 2), .06 * wave(t, 1, .2), 0)}
def idle(t):
    s = wave(t); p = soft_parts(t, 1, .025, .045, .04); look = key(t, (0, 0), (.3, 0), (.36, 1), (.62, 1), (.68, -.6), (.92, -.6), (1, 0)) # Kuş gibi: baş kesik kesik döner.
    p.update({"kalca.p": (0, 0, -.006 + .006 * s), "gogus": (.02 * s, 0, 0), "gogus.s": (1 + .012 * s, 1 + .016 * s, 1), "boyun": (.03 * wave(t, 1, -.1), 0, .06 * look), "kafa": (.02 * s, .10 * look, .30 * look), "kanat_sol": (0, -.04 - .03 * s, 0), "kanat_sag": (-.02 * s, .02 * s, 0), "asa": (.02 * s, 0, 0)})
    return p
def run(t):
    s, b = wave(t), wave(t, 2, -.05); p = soft_parts(t, 2, .08, .14, .07, -.30); u2 = (t * 2) % 1
    peck = key(u2, (0, 0), (.62, 1), (.82, -.35), (1, 0)) # Baş geride kalır, sonra yetişir.
    for n, q in (("sol", 0), ("sag", .5)): u = t + q; p["bacak_" + n] = (-.75 * wave(u), 0, 0); p["diz_" + n] = (.1 + .9 * max(0, wave(u, 1, .25)), 0, 0)
    p.update({"kalca.p": (0, 0, .03 + .035 * b), "kalca": (.12, .07 * s, .09 * s), "gogus": (.10, -.05 * s, -.14 * s), "boyun": (-.06 + .16 * peck, 0, .05 * s), "boyun.p": (0, .05 * peck, 0), "kafa": (-.14 - .16 * peck, 0, .06 * s), "etek_on": (-.3 + .10 * abs(s), 0, 0), "etek_sol": (-.12, -.16 + .06 * s, 0), "etek_sag": (-.12, .16 + .06 * s, 0),
        "kanat_sol": (-.25 + .10 * s, -.12, 0), "dirsek_sol": (-.5, 0, 0), "el_sol": (-.3, 0, 0), "kanat_sag": (-.1 - .16 * s, .06, 0), "dirsek_sag": (-.2, 0, 0), "asa": (.32 + .1 * s, 0, 0), "asa.p": (0, 0, .1), "kuyruk": (-.12 + .1 * b, 0, -.16 * s), "fener": (-.15 + .3 * wave(t, 2, .2), .12 * s, 0), "koli": (.03 * b, .03 * s, 0)})
    return p
def swing(t, p, full=1.0):
    """Asayı bir öğretmen gibi işaret eder: geri çeker, hedefe uzatır; öbür kanat dengeler."""
    v = key(t, (0, 0), (.24, -.4), (.45, 1), (.62, .85), (1, 0)); g = key(t, (0, 0), (.3, -.25), (.55, 1), (.75, -.3), (1, 0))
    p.update({"kanat_sag": (-.85 * v, .10 * v, 0), "dirsek_sag": (-.3 * max(v, -.3), 0, 0), "el_sag": (-.15 * v, 0, 0), "asa": (.32 * (1 - full) + 1.0 * v, 0, .1 * v), "asa.p": (0, 0, .1 if full < 1 else .1 * abs(v)), "kanat_sol": (.5 * max(v, 0) - .3 * max(-v, 0), -.6 * abs(v), 0), "el_sol": (0, -.3 * abs(v), 0),
        "gogus": (.14 * v, 0, .26 * v * full), "boyun": (.2 * v, 0, -.12 * v * full), "kafa": (-.28 * v, 0, -.12 * v * full), "cene": (.35 * max(0, v), 0, 0), "ibik.s": (1 + .25 * max(0, v), 1 + .2 * max(0, v), 1 + .5 * max(0, v)), "kuyruk": (.35 * v, 0, 0), "atki_a": (-.3 * g, 0, .3 * g), "fener": (-.6 * g, 0, 0)})
    return p, v
def attack(t):
    p, v = swing(t, idle(t)); p.update({"kalca": (.08 * v, 0, .10 * v), "kalca.p": (0, -.04 * v, -.02 * abs(v)), "bacak_sol": (-.3 * v, 0, 0), "diz_sol": (.25 * abs(v), 0, 0), "bacak_sag": (.2 * v, 0, 0), "etek_ark": (-.12 * v, 0, 0), "etek_on": (-.16 * max(0, v), 0, 0)})
    return p
def run_attack(t): return swing(t, run(t), .6)[0]
def cast(t):
    v = key(t, (0, 0), (.18, -.35), (.42, 1), (.64, 1), (1, 0)); g = key(t, (0, 0), (.4, .3), (.6, 1), (1, 0)); up = max(0, v); p = idle(t)
    p.update({"kalca.p": (0, 0, .08 * v), "gogus": (-.14 * v, 0, 0), "gogus.s": (1 + .08 * up, 1 + .1 * up, 1 + .03 * up), "boyun": (-.12 * v, 0, 0), "kafa": (-.25 * v, 0, 0), "cene": (.4 * up, 0, 0), "kanat_sol": (-.7 * v, -1.35 * v, 0), "dirsek_sol": (-.2 * v, -.35 * v, 0), "el_sol": (0, -.5 * v, 0), "kanat_sag": (-1.35 * v, .35 * v, 0), "dirsek_sag": (-.2 * v, 0, 0), "asa": (1.3 * v, 0, 0),
        "ibik.s": (1 + .3 * up, 1 + .3 * up, 1 + .9 * up), "kuyruk": (-.5 * v, 0, 0), "kuyruk.s": 1 + .15 * up, "etek_on": (-.35 * g, 0, 0), "etek_ark": (.35 * g, 0, 0), "etek_sol": (0, -.35 * g, 0), "etek_sag": (0, .35 * g, 0), "atki_a": (-.7 * g, 0, .4 * g), "fener": (.3 * g, 0, 0), "bacak_sol": (.12 * v, 0, 0), "bacak_sag": (-.1 * v, 0, 0)})
    return p
def hit(t):
    v = key(t, (0, .3), (.2, 1), (1, 0)); p = idle(t)
    p.update({"kalca": (-.2 * v, 0, -.12 * v), "kalca.p": (0, .06 * v, -.03 * v), "gogus": (-.18 * v, 0, -.2 * v), "boyun": (.35 * v, 0, .1 * v), "kafa": (-.6 * v, .15 * v, .2 * v), "cene": (.5 * v, 0, 0), "kanat_sol": (-.4 * v, -1.0 * v, 0), "el_sol": (0, -.4 * v, 0), "kanat_sag": (-.25 * v, .4 * v, 0), "asa": (.35 * v, 0, 0), "kuyruk": (.5 * v, 0, .2 * v), "kuyruk.s": 1 + .2 * v,
        "bacak_sol": (-.28 * v, 0, 0), "bacak_sag": (.3 * v, 0, 0), "etek_on": (-.25 * v, 0, 0), "etek_ark": (.2 * v, 0, 0), "ibik.s": (1 - .3 * v, 1 - .3 * v, 1 - .5 * v)})
    return p
def die(t):
    """Yavaşça oturur, kanatlarını toplar, başını eğer; sonra yana devrilir. İbiği kısılır, cübbe en son iner."""
    sit = key(t, (0, 0), (.38, 1)); bow = key(t, (.2, 0), (.55, 1)); fall = key(t, (.5, 0), (.86, 1)); late = key(t, (.55, 0), (1, 1)); air = key(t, (0, 0), (.25, 1), (.6, .7), (1, 0)); p = {}
    for n, s in (("sol", 1), ("sag", -1)): p["bacak_" + n] = (-1.0 * sit, 0, s * .15 * sit); p["diz_" + n] = (1.7 * sit, 0, 0)
    p.update({"kalca.p": (.06 * fall, 0, -.2 * sit - .1 * fall), "kalca": (.15 * sit, 1.05 * fall, .1 * fall), "gogus": (.2 * bow, .15 * fall, 0), "boyun": (.6 * bow, .25 * fall, 0), "kafa": (.5 * bow, .2 * fall, .3 * fall), "cene": (.25 * fall, 0, 0), "kanat_sol": (-.3 * sit, -.9 * air - .2 * late, 0), "kanat_sag": (-.6 * sit - .2 * fall, .5 * air + .5 * fall, 0), "asa": (.5 * sit + .5 * fall, .7 * fall, .4 * fall),
        "etek_on": (-.5 * air, 0, 0), "etek_ark": (.55 * air, 0, 0), "etek_sol": (0, -.55 * air, 0), "etek_sag": (0, .55 * air - .2 * late, 0), "atki_a": (-.8 * air, 0, .5 * late), "atki_a2": (-.6 * air, 0, .4 * late), "kuyruk": (-.4 * air + .3 * late, 0, .2 * late), "ibik.s": (1 - .5 * bow, 1 - .5 * bow, 1 - .8 * late), "ibik": (.3 * bow, 0, 0), "koli": (0, -.15 * fall, 0), "fener": (.3 * bow - .4 * fall, 0, 0)})
    return p
def glide(t):
    """Süzülme: kanatlar açık, ayaklar toplanmış, cübbe yelken."""
    f = wave(t, 2); a = wave(t, 1, -.1); p = soft_parts(t, 2, .12, .2, .12, -.75)
    for n in ("sol", "sag"): p["bacak_" + n] = (.55, 0, 0); p["diz_" + n] = (.9, 0, 0)
    p.update({"kalca.p": (0, 0, .24 + .02 * f), "kalca": (.62, 0, .04 * a), "gogus": (.08, 0, 0), "boyun": (-.35, 0, 0), "kafa": (-.4, 0, .05 * a), "kanat_sol": (-.5, -1.15 - .22 * f, 0), "dirsek_sol": (0, -.3 - .2 * f, 0), "el_sol": (0, -.35 - .25 * f, 0), "kanat_sag": (-.5, 1.15 + .22 * f, 0), "dirsek_sag": (0, .3 + .2 * f, 0), "el_sag": (0, .2, 0), "asa": (.9, -1.1, 0), "kuyruk": (-.7, 0, .06 * a), "kuyruk.s": 1.18, "etek_on": (.1 + .1 * f, 0, 0), "etek_sol": (-.3, -.35 - .1 * f, 0), "etek_sag": (-.3, .35 + .1 * f, 0), "fener": (-.7 + .1 * f, 0, 0)})
    return p
def call(t):
    """Ötüş: göğüs iner, dolar, şişer; boyun göğe uzar; ses bitince mahcup toparlanır."""
    d = key(t, (0, 0), (.2, 1), (.34, 0)); v = key(t, (.2, 0), (.36, 1), (.74, 1), (.9, 0)); q = v * wave(t, 9); shy = key(t, (.8, 0), (.9, 1), (1, 0)); p = idle(t)
    p.update({"kalca.p": (0, .02 * v, -.05 * d + .07 * v), "gogus": (.25 * d - .3 * v, 0, 0), "gogus.s": (1 + .13 * v + .015 * q, 1 + .2 * v + .02 * q, 1 + .05 * v), "boyun": (.5 * d - .3 * v + .2 * shy, 0, 0), "boyun.p": (0, 0, .07 * v), "kafa": (.4 * d - .55 * v + .3 * shy, 0, .02 * q), "cene": (.75 * v + .05 * q, 0, 0), "kanat_sol": (.3 * v, -1.0 * v - .06 * q, 0), "el_sol": (0, -.4 * v, 0), "kanat_sag": (.1 * v, .55 * v, 0), "asa": (0, -.45 * v, 0),
        "ibik.s": (1 + .4 * v, 1 + .4 * v, 1 + 1.3 * v + .15 * q), "kuyruk": (-.55 * v, 0, .04 * q), "kuyruk.s": 1 + .3 * v, "etek_on": (-.15 * v, 0, 0), "etek_ark": (.2 * v, 0, 0), "atki_a": (-.6 * v, 0, .1 * q), "atki_a2": (-.5 * v, 0, .2 * q), "fener": (-.4 * v + .05 * q, 0, 0)})
    return p
def channel(t):
    """Huzme: asa ileri tutulur, gövde geri yaslanır, her şey titrer."""
    q, a = wave(t, 5), wave(t, 1); p = soft_parts(t, 2, .08, .16, .1, -.35)
    p.update({"kalca": (-.10, 0, .12), "kalca.p": (0, .03, -.05 + .005 * q), "gogus": (.05, 0, .18), "boyun": (.12, 0, -.12), "kafa": (-.1 + .02 * q, 0, -.12), "cene": (.18, 0, 0), "kanat_sag": (-1.05 + .02 * q, .15, 0), "dirsek_sag": (-.35, 0, 0), "asa": (1.35 + .02 * q, 0, .1), "asa.p": (0, 0, .12), "kanat_sol": (-.95 + .02 * q, -.25, .2), "dirsek_sol": (-.4, 0, .3), "el_sol": (-.3, .02 * q, 0), "bacak_sol": (-.35, 0, 0), "diz_sol": (.3, 0, 0), "bacak_sag": (.35, 0, 0), "diz_sag": (.1, 0, 0),
        "ibik.s": (1.2, 1.2, 1.55 + .2 * q), "kuyruk": (.25 + .05 * a, 0, 0), "kuyruk.s": 1.12, "etek_on": (-.3, 0, 0)})
    return p
def rest(t):
    """Yirmi saniye beklerse: tek ayak üstünde, başı kanadının altında uyur; ibiği kısılır."""
    v = key(t, (0, 0), (.14, 1), (.86, 1), (1, 0)); s = wave(t, 4); p = idle(0); p = soft_parts(t, 2, .02, .03, .03)
    p.update({"kalca.p": (-.03 * v, 0, -.03 * v + .008 * s * v), "kalca": (0, -.05 * v, 0), "gogus.s": (1 + .05 * v + .02 * s * v, 1 + .06 * v + .02 * s * v, 1), "bacak_sol": (-.7 * v, 0, 0), "diz_sol": (1.5 * v, 0, 0), "boyun": (.35 * v, .25 * v, 1.0 * v), "boyun.p": (.03 * v, 0, -.05 * v), "kafa": (.55 * v, .3 * v, 1.0 * v), "kanat_sol": (-.15 * v, -.4 * v, 0), "kanat_sag": (0, .05 * v, 0), "ibik.s": (1 - .3 * v, 1 - .3 * v, 1 - .5 * v + .06 * s), "kuyruk": (.12 * v, 0, 0)})
    return p
def scratch(t):
    """Durunca toprağı iki kez eşeler; sonra sağına soluna bakar, utanıp cübbesini düzeltir."""
    k = key(t, (0, 0), (.1, 1), (.44, 1), (.54, 0)); r_ = key(t, (.1, 0), (.18, 1), (.26, 0), (.34, 1), (.42, 0)); look = key(t, (.5, 0), (.58, 1), (.68, 1), (.74, -1), (.84, -1), (.92, 0)); tidy = key(t, (.62, 0), (.72, 1), (.88, 1), (1, 0)); p = idle(0); p.update(soft_parts(t, 2, .03, .05, .05))
    p.update({"kalca": (.10 * k, 0, 0), "kalca.p": (0, 0, -.03 * k), "bacak_sag": (-.7 * k + 1.25 * r_, 0, 0), "diz_sag": (.9 * k - .75 * r_, 0, 0), "boyun": (.45 * k, 0, .1 * look), "kafa": (.5 * k - .1 * tidy, 0, .55 * look), "kuyruk": (-.35 * k, 0, .3 * r_), "kanat_sol": (-.45 * tidy, .1 * tidy, 0), "dirsek_sol": (-.9 * tidy, 0, .5 * tidy), "gogus": (0, 0, .05 * look), "etek_on": (-.2 * r_, 0, 0), "ibik.s": (1, 1, 1 - .3 * tidy)})
    return p
for n, sec, f in (("idle", 3.0, idle), ("run", .56, run), ("attack", .4, attack), ("run_attack", .56, run_attack), ("cast", .5, cast), ("hit", .3, hit), ("die", 1.3, die), ("glide", .5, glide), ("call", 1.3, call), ("channel", .8, channel), ("rest", 6.0, rest), ("scratch", 2.2, scratch)): clip(arm_, n, sec, f)
export_rig(arm_, body, "assets/models/MDL_110.glb", 6000)
