#!/usr/bin/env python3
"""MDL_161 3. perdenin dokunulan küçük hikâyeleri (GDD 16: 24, 26, 27, 28, 30, 31). python3 tools/blender/MDL_161.py
Yeni doku yoktur: parçalar MDL_080'in atlasını (maden) kullanır. Kimi parça MDL_080'den kesilir (lamba, kütle, kar), kimi burada kurulup atlasın bir yamasına giydirilir. Ön yüz -Y.
Oyunda: map/mechanics/tales_mine.gd, tales_vein.gd."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *
from mathutils import Matrix, Euler
reset(161)
V = lambda *a: Vector(a)
R = random.uniform
bpy.ops.import_scene.gltf(filepath=str(ROOT / "assets/models/MDL_080.glb"))
KIT = {o.name: o for o in bpy.data.objects if o.type == 'MESH'}
BOYA = KIT["moloz_0"].data.materials[0]
# Atlas yamaları (1024 üstünden, y yukarıdan): x0, y0, x1, y1
BUZ, KAR, KOYU, TAHTA, PAS, DERI, BEZ = (534, 790, 600, 848), (533, 704, 601, 756), (676, 897, 716, 930), (412, 848, 470, 926), (613, 513, 662, 528), (727, 306, 772, 356), (222, 578, 292, 658)
TAS = (532, 634, 600, 692)
GUNES, SAFAK, YAPRAK, TAC = light("gunes", "ffd27a"), light("safak", "ff8a32"), light("yaprak", "3f6a38"), light("tac", "ffb45a")

def bagli(o):
    """Ağın kopuk parçaları (çokgen listeleri), MDL_080.py'deki ekleniş sırasıyla."""
    key, up = {}, []
    idx = [key.setdefault(tuple(round(c, 4) for c in v.co), len(key)) for v in o.data.vertices]
    up = list(range(len(key)))
    def f(a):
        while up[a] != a: up[a] = up[up[a]]; a = up[a]
        return a
    for q in o.data.polygons:
        a = f(idx[q.vertices[0]])
        for v in q.vertices[1:]: up[f(idx[v])] = a
    out = {}
    for q in o.data.polygons: out.setdefault(f(idx[q.vertices[0]]), []).append(q)
    return list(out.values())

def kes(ad, no):
    """MDL_080 parçasının seçilen kopuk parçaları; dokusu ve pürüzü aynen gelir."""
    o = KIT[ad].copy(); o.data = KIT[ad].data.copy(); bpy.context.scene.collection.objects.link(o)
    tut = {q.index for k, c in enumerate(bagli(o)) if k in no for q in c}
    bm = bmesh.new(); bm.from_mesh(o.data); bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.index not in tut], context='FACES'); bm.to_mesh(o.data); bm.free()
    return o

def giy(bm, yama, keskin=40):
    """Yeni biçim: her yüz baktığı yönden atlasın yamasına yansır."""
    if yama and not isinstance(yama, tuple): mat = yama
    else: mat = BOYA
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    lo = [min(v.co[i] for v in bm.verts) for i in range(3)]; hi = [max(v.co[i] for v in bm.verts) for i in range(3)]
    uv = bm.loops.layers.uv.new("UVMap")
    if mat is BOYA:
        x0, y0, x1, y1 = [c / 1024 for c in yama]
        for f in bm.faces:
            a = max(range(3), key=lambda i: abs(f.normal[i])); u, w = [(1, 2), (0, 2), (0, 1)][a]
            for l in f.loops:
                s = (l.vert.co[u] - lo[u]) / max(hi[u] - lo[u], 1e-4); t = (l.vert.co[w] - lo[w]) / max(hi[w] - lo[w], 1e-4)
                l[uv].uv = (x0 + (x1 - x0) * s, 1 - (y1 + (y0 - y1) * t))
    me = bpy.data.meshes.new("p"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("p", me); bpy.context.scene.collection.objects.link(o); me.materials.append(mat)
    me.shade_smooth(); me.set_sharp_from_angle(angle=math.radians(keskin))
    return o

def yer(o, pos=(0, 0, 0), rot=(0, 0, 0), s=(1, 1, 1)):
    s = s if hasattr(s, "__len__") else (s,) * 3
    o.data.transform(Matrix.Translation(pos) @ Euler(rot).to_matrix().to_4x4() @ Matrix.Diagonal((*s, 1))); return o
def kutu(size, yama, pos=(0, 0, 0), rot=(0, 0, 0)):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); bmesh.ops.scale(bm, vec=size, verts=bm.verts); return yer(giy(bm, yama), pos, rot)
def top(r, yama, pos=(0, 0, 0), s=(1, 1, 1), n=2, puruz=.0):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=n, radius=r)
    for v in bm.verts: v.co *= 1 + puruz * noise.noise(v.co * 7 / max(r, .05) * .3 + V(*pos))
    return yer(giy(bm, yama, 70), pos, (0, 0, 0), s)
def boru(pts, yama, sides=6):
    """pts: [(nokta, yarıçap)]."""
    bm = bmesh.new(); rows = []
    for k, (p, r) in enumerate(pts):
        d = (V(*pts[min(k + 1, len(pts) - 1)][0]) - V(*pts[max(k - 1, 0)][0])).normalized()
        a = d.cross(V(0, 0, 1) if abs(d.z) < .9 else V(1, 0, 0)).normalized(); b = d.cross(a)
        rows.append([bm.verts.new(V(*p) + (a * math.cos(t) + b * math.sin(t)) * r) for t in [math.tau * i / sides for i in range(sides)]])
    for a, b in zip(rows, rows[1:]):
        for i in range(sides): bm.faces.new((a[i], a[(i + 1) % sides], b[(i + 1) % sides], b[i]))
    bm.faces.new(rows[0]); bm.faces.new(rows[-1]); return giy(bm, yama, 60)
def halka(r, ince, yama, pos=(0, 0, 0), rot=(0, 0, 0), seg=12): return yer(boru([((math.cos(a) * r, math.sin(a) * r, 0), ince) for a in [math.tau * k / seg for k in range(seg + 1)]], yama, 4), pos, rot)
def don(prof, yama, sides=12, puruz=0.0, pos=(0, 0, 0)):
    """prof: [(yarıçap, z)] dönel biçim; ucu açık kalır."""
    bm = bmesh.new(); rows = [[bm.verts.new((math.cos(t) * r * w, math.sin(t) * r * w, z * w)) for t, w in [(math.tau * i / sides, 1 + puruz * noise.noise(V(i * 1.7, r * 5, z * 5))) for i in range(sides)]] for r, z in prof]
    for a, b in zip(rows, rows[1:]):
        for i in range(sides): bm.faces.new((a[i], a[(i + 1) % sides], b[(i + 1) % sides], b[i]))
    return yer(giy(bm, yama, 60), pos)
def birles(ad, l):
    o = join([x for y in l for x in (y if isinstance(y, list) else [y])], ad)
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.triangulate(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free()
    bpy.ops.object.material_slot_remove_unused(); parca.append(o); return o
def yigin(pos, s=1.0, tur=0): return yer(kes("moloz_0", [7]) if tur == 0 else kes("sarkac_lamba", [28]), pos, (0, 0, R(0, 6)), s)
parca = []

# 26: savrulurken donmuş lamba ikiye ayrılır. Sallanan yarı askı noktasından döner; duruşu MDL_080'deki eğik hâlidir.
birles("lamba_direk", [kes("sarkac_lamba", [0, 1, 2, 3, 4, *range(23, 31)])])
s = kes("sarkac_lamba", [*range(5, 18), 31]); yer(s, (-.92, 0, -2.5)); birles("lamba_sarkac", [s])

# 24: havada durmuş kartopu; ardında elden kopan kar da durmuş. Yanında çocukların siperi: sıradaki toplar hazır, atan yok.
birles("kartopu", [top(.2, KAR, puruz=.25)] + [top(r, KAR, p, n=1) for p, r in (((-.3, .03, -.03), .05), ((-.42, -.05, -.08), .035), ((-.55, .05, -.14), .04), ((-.7, 0, -.2), .025), ((-.36, .1, .05), .025), ((-.85, .04, -.29), .02))])
o = []
for k in range(7): # Yay biçimi duvar: kalıptan çıkmış kar tuğlaları, üst sıra eksik.
    a = -1.05 + k * .35; o.append(yer(kutu((.4, .26, .3), KAR), (math.sin(a) * 1.1, .35 - math.cos(a) * .75, .13), (R(-.05, .05), R(-.05, .05), a * .8)))
    if k not in (0, 4, 6): o.append(yer(kutu((.36, .24, .26), KAR), (math.sin(a + .15) * 1.08, .36 - math.cos(a + .15) * .74, .4), (R(-.08, .08), R(-.08, .08), a * .8)))
o += [top(.13, KAR, (x, .3 + y, .1), puruz=.2) for x, y in ((-.35, 0), (-.08, .06), (.2, 0))] + [top(.13, KAR, (-.2, .33, .29), puruz=.2)] + [yigin((.7, .2, 0), .9), yigin((-.75, .3, 0), .8, 1)]
o += [boru([((-.62, -.3, .55), .075), ((-.6, -.28, .66), .08), ((-.58, -.26, .74), .05)], BEZ, 7), boru([((-.56, -.3, .62), .035), ((-.5, -.32, .68), .02)], BEZ, 5)] # Siperin üstünde unutulmuş tek eldiven
birles("kar_siper", o)
birles("kar_cukur", [don([(.62, .0), (.5, .1), (.36, .13), (.24, .05)], KAR, 14, .3), don([(.27, .055), (.12, .02), (.01, .015)], BEZ, 14, .1)] + [top(R(.04, .08), KAR, (math.cos(a) * R(.6, .85), math.sin(a) * R(.6, .85), .03), n=1) for a in (.3, 1.4, 2.2, 3.3, 4.6, 5.5)])

# 27: kapısı açık kanarya kafesi. Tüneğinde kuş değil, kuş kadar bir buz. Halkasından asılır.
H = -1.0; o = [halka(.05, .014, PAS, (0, 0, -.03), (math.pi / 2, 0, 0), 8)]
for k in range(12):
    a = math.tau * k / 12
    if k in (8, 9, 10): continue # Kapının yeri: önü (-Y)
    c, d = math.cos(a), math.sin(a); o.append(boru([((c * .3, d * .3, H), .013), ((c * .3, d * .3, -.42), .013), ((c * .23, d * .23, -.22), .013), ((c * .05, d * .05, -.08), .013)], PAS, 4))
for k in (8, 9, 10): a = math.tau * k / 12; c, d = math.cos(a), math.sin(a); o.append(boru([((c * .3, d * .3, -.42), .013), ((c * .23, d * .23, -.22), .013), ((c * .05, d * .05, -.08), .013)], PAS, 4))
o += [halka(.3, .018, PAS, (0, 0, z)) for z in (H, -.7, -.42)] + [don([(.33, H - .06), (.34, H), (.01, H + .01)], TAHTA, 12)]
kapi = [boru([((x, 0, 0), .012), ((x, 0, .55), .012)], PAS, 4) for x in (.02, .14, .26)] + [boru([((.0, 0, z), .014), ((.28, 0, z), .014)], PAS, 4) for z in (.0, .28, .55)]
for q in kapi: yer(q, (.15, -.26, H + .02), (0, 0, -1.9))
o += kapi + [boru([((-.29, 0, -.72), .016), ((.29, 0, -.72), .016)], TAHTA, 5), top(.1, BUZ, (0, 0, -.6), (1.15, .85, .95), 1, .2), top(.06, BUZ, (.1, -.02, -.5), n=1, puruz=.2), boru([((-.08, 0, -.62), .045), ((-.24, 0, -.68), .008)], BUZ, 4)]
o += [boru([((c * .32, d * .32, H - .02), .03), ((c * .32, d * .32, H - R(.15, .3)), .004)], BUZ, 4) for c, d in [(math.cos(a), math.sin(a)) for a in (.4, 1.5, 2.9, 4.0, 4.7, 5.6)]]
birles("kafes", o)
birles("kafes_aski", [boru([((0, 0, -.05), .09), ((.02, 0, 1.2), .075), ((0, 0, 2.3), .07)], TAHTA, 7), boru([((0, 0, 2.15), .055), ((.6, 0, 2.2), .045)], TAHTA, 5), boru([((0, 0, 1.75), .035), ((.38, 0, 2.17), .035)], TAHTA, 5), boru([((.55, 0, 2.18), .014), ((.55, 0, 2.08), .014)], PAS, 4), yigin((.05, 0, 0), .9, 1), yigin((-.1, .25, 0), .7)])

# 28: iki işçi. Kar altından açılmış buz penceresi; içindeki iki kol ayrı parçadır, buz çatlayınca birbirine kayar.
o = [kutu((2.7, 1.5, .06), KOYU, (0, 0, .02))]
for k in range(16):
    a = math.tau * k / 16; w = R(.9, 1.15); o.append(top(R(.2, .3), KAR if k % 3 else BUZ, (math.cos(a) * 1.42 * w, math.sin(a) * .84 * w, .04), (1.25, 1, .7), 1, .3))
birles("buz_cukur", o)
o = [boru([((0, -.95, 0), .15), ((.02, -.55, .02), .13), ((0, -.3, .02), .1)], BEZ, 8), boru([((0, -.34, .02), .115), ((0, -.26, .02), .115)], DERI, 8), yer(kutu((.2, .24, .1), DERI), (0, -.14, .02))]
for k in range(4): x = -.075 + k * .05; o.append(boru([((x, -.04, .02), .032), ((x * 1.4, .1, .04), .03), ((x * 1.6, .22 - abs(k - 1.4) * .035, .02), .02)], DERI, 5))
o.append(boru([((.09, -.18, .02), .035), ((.18, -.08, .03), .03), ((.2, .02, .02), .02)], DERI, 5)); birles("el", o)

# 30: içinde şafak kalmış blok. Ön yüzünde yarım güneş; dibi erimiş, ıslak taşta üç çiçek.
o = [yer(kes("kutsal_buz", [0]), (0, .15, -.3), (0, 0, 0), (1.05, 1, .95)), don([(1.5, .02), (1.2, .06), (1.12, .015)], KAR, 16, .16), don([(1.13, .02), (.5, .03), (.01, .03)], KOYU, 16, .05), yigin((-1.15, .5, 0), .8), yigin((1.2, .35, 0), .7, 1)]
bm = bmesh.new(); m_ = bm.verts.new((0, -.462, .42)); kenar = [bm.verts.new((math.cos(a) * .27, -.462, .42 + math.sin(a) * .27)) for a in [math.pi * k / 10 for k in range(11)]]
for a, b in zip(kenar, kenar[1:]): bm.faces.new((m_, a, b))
g = giy(bm, GUNES); [q.flip() for q in g.data.polygons if q.normal.y > 0]; o.append(g)
for k in range(7): a = math.pi * (k + .5) / 7; o.append(yer(kutu((.13 if k % 2 else .2, .02, .035), SAFAK), (math.cos(a) * .43, -.462, .42 + math.sin(a) * .43), (0, -a, 0)))
o.append(kutu((.95, .02, .03), SAFAK, (0, -.462, .4)))
for x, y, h in ((-.62, -.55, .34), (-.42, -.72, .24), (.66, -.6, .3)):
    o.append(boru([((x, y, .0), .016), ((x + .03, y, h * .6), .014), ((x, y - .02, h), .012)], YAPRAK, 4)); o.append(yer(kutu((.14, .05, .012), YAPRAK), (x + .07, y, h * .35), (0, -.5, .3)))
    o += [yer(top(.06, TAC, n=1), (x + math.cos(a) * .075, y - .04 + math.sin(a) * .06, h + .02), (.5, 0, a), (1.1, .65, .35)) for a in [math.tau * k / 5 for k in range(5)]] + [top(.035, GUNES, (x, y - .05, h + .045), n=1)]
birles("safak_buzu", o)

# 31: buharın tavanda açtığı buz çiçeği; tepesinden asılı, yaprakları aşağı açılır.
o = [top(.12, BUZ, (0, 0, -.1), n=1, puruz=.2)]
for halkasi, n, uzun, egim in ((0, 7, .75, .22), (1, 6, .48, .7)):
    for k in range(n):
        a = math.tau * (k + halkasi * .5) / n; bm = bmesh.new(); c, d = math.cos(a), math.sin(a)
        p = [bm.verts.new((c * r - d * w, d * r + c * w, -.1 - r * egim - z)) for r, w, z in ((.06, 0, 0), (uzun * .55, .13, .02), (uzun, 0, .1), (uzun * .55, -.13, .02), (uzun * .5, 0, -.07), (uzun * .5, 0, .06))]
        for a_, b_ in ((0, 1), (1, 2), (2, 3), (3, 0)): bm.faces.new((p[a_], p[b_], p[4])); bm.faces.new((p[b_], p[a_], p[5]))
        o.append(giy(bm, KAR if halkasi else BUZ, 10))
o += [boru([((0, 0, -.15), .05), ((0, 0, -.62), .004)], BUZ, 5)]
birles("buz_cicegi", o)
for q in list(KIT.values()): bpy.data.objects.remove(q)
for q in parca: print(q.name, sum(len(p.vertices) - 2 for p in q.data.polygons), [m.name for m in q.data.materials])
export(parca, "assets/models/MDL_161.glb", 9000)
