"""MDL_103 Yol kişileri: konakların sekiz sakini tek iskelet, tek 1024 atlas. Her biri ayrı gövde (parça adı), kendi klipleri: <ad>_idle, <ad>_talk, <ad>_work.
Eklem yerleri ortaktır; siluet kıyafetten, eşyadan ve duruştan gelir. Ön yüz -Y, sağ el -X. Oyunda yalnız konağın kişileri çizilir (town/villager.gd).
Neden böyleler: docs/gdd/16_hikaye.md "Kasabanın ve konakların sesleri"."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from koylu import *
from parca import ring, plate
from sanat import _mats
iskelet.FPS = 15 # Sekiz kişinin 24 klibi: ağır hareketlere yeter, dosya yarıya iner.

reset(103)
HL, HR = (.36, -.42, .78), (-.36, -.42, .78)
arm = rig({
    "kok": (None, (0, 0, 0)), "kalca": ("kok", (0, 0, .45)), "gogus": ("kalca", (0, .02, .82)), "kafa": ("gogus", (0, 0, 1.13)), "kapak": ("kafa", (0, -.2, 1.38)), "sapka": ("kafa", (0, -.02, 1.52)), "sac": ("kafa", (0, .16, 1.3)),
    "kol_sol": ("gogus", (.3, .02, 1.02)), "dirsek_sol": ("kol_sol", (.49, -.05, .82)), "el_sol": ("dirsek_sol", HL), "tutsol": ("el_sol", (.36, -.46, .78)),
    "kol_sag": ("gogus", (-.3, .02, 1.02)), "dirsek_sag": ("kol_sag", (-.49, -.05, .82)), "el_sag": ("dirsek_sag", HR), "tutsag": ("el_sag", (-.36, -.46, .78)),
    "etek_on": ("kalca", (0, -.3, .62)), "etek_ark": ("kalca", (0, .3, .62)), "sallan": ("kalca", (.3, -.28, .6)),
})
KISI, YUZ, ISIK, KAPAK = {}, {}, {}, {}
P = []; AD = ""
def b(o, how, ring=0): P.append(bind(o, how, ring)); return o
def boya(ad, *renk, **k): return paint(f"{AD}_{ad}", *renk, **k)
_kumas = kumas
def kumas(*a, **k): o = _kumas(*a, **k); o["silindir"] = 1; return o
def ac(o):
    """Parça başına az ada: giysi silindir açılır, küçük eşya önlü arkalı tek yüze düşer (ön ve arka birer ada), kalanı kendiliğinden."""
    me = o.data; uv = me.uv_layers.new(name="UVMap").data; vs = me.vertices; lo = [min(v.co[k] for v in vs) for k in range(3)]; d = [max(v.co[k] for v in vs) - lo[k] for k in range(3)]; q = sorted(range(3), key=lambda k: d[k])
    if o.get("silindir"):
        r = (d[0] + d[1]) / 4
        for f in me.polygons:
            a = [math.atan2(vs[me.loops[l].vertex_index].co.x, -vs[me.loops[l].vertex_index].co.y) for l in f.loop_indices]
            if max(a) - min(a) > math.pi: a = [x + math.tau if x < 0 else x for x in a]
            for l, x in zip(f.loop_indices, a): uv[l].uv = (x * r, vs[me.loops[l].vertex_index].co.z)
    elif d[q[2]] < .24 or d[q[1]] < .1:
        for f in me.polygons: # Arka yüz ayrı ada: altın koyusu üste bulaşmaz.
            arka = f.normal[q[0]] < -.01 if q[0] != 1 else f.normal[1] > .01
            for l in f.loop_indices: c = vs[me.loops[l].vertex_index].co; uv[l].uv = ((c[q[2]] - lo[q[2]]) + (d[q[2]] + .02 if arka else 0), c[q[1]] - lo[q[1]] + (c[q[0]] - lo[q[0]]) * .15)
    else:
        for x in bpy.context.scene.objects: x.select_set(x == o)
        bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(78), island_margin=0.0); bpy.ops.object.mode_set(mode='OBJECT'); me = o.data; vs = me.vertices; uv = me.uv_layers.active.data
    # Ada ölçeği gerçek boyla aynı kalsın.
    ua = va = 0.0
    for f in me.polygons: a, b_, c = (uv[l].uv for l in f.loop_indices); ua += abs((b_ - a).cross(c - a)) / 2; va += f.area
    k = math.sqrt(va / max(ua, 1e-9)) * (.8 if d[q[2]] < .12 else 1)
    if not o.get("silindir") and not (d[q[2]] < .24 or d[q[1]] < .1):
        for l in uv: l.uv = l.uv * k
def pisir8(objects, name, yuzler, boost):
    size = 512 if FAST else 1024; scene = bpy.context.scene
    for o in yuzler:
        me = o.data
        for f in me.polygons:
            front = f.normal.y < -.2
            for l in f.loop_indices: co = me.vertices[me.loops[l].vertex_index].co; me.uv_layers.active.data[l].uv = (co.x * boost, co.z * boost) if front else (co.y * .8 + 9, co.z * .8)
    for o in scene.objects: o.select_set(o in objects)
    bpy.context.view_layer.objects.active = objects[0]; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT')
    bpy.ops.uv.pack_islands(margin_method='FRACTION', margin=1.5 / size, rotate=True, shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT')
    scene.render.engine = 'CYCLES'; scene.cycles.use_denoising = False; scene.render.bake.margin = 3
    for kind, bake_type in (("renk", 'EMIT'), ("kabartma", 'NORMAL')):
        img = bpy.data.images.new(f"{name}_{kind}", size, size, alpha=False)
        if kind == "kabartma": img.colorspace_settings.name = 'Non-Color'
        for m in _mats.values():
            nt = m.node_tree; t = nt.nodes.get("hedef") or nt.nodes.new("ShaderNodeTexImage"); t.name = "hedef"; t.image = img; nt.nodes.active = t; nt.links.new(nt.nodes[m[kind]].outputs[0], nt.nodes[m["cikis"]].inputs[0])
        scene.cycles.samples = (8 if FAST else 20) if kind == "renk" else 4; bpy.ops.object.bake(type=bake_type)
        img.filepath_raw = str(ROOT / f"assets/textures/{name}_{kind}.{'jpg' if kind == 'renk' else 'png'}"); img.file_format = 'JPEG' if kind == "renk" else 'PNG'; scene.render.image_settings.quality = 92; img.save()
    plain = bpy.data.materials.new("boya")
    for o in objects: o.data.materials.clear(); o.data.materials.append(plain)

def basla(ad):
    global AD, P
    AD, P = ad, []
def bitir(yuz=None, kapak=None, isik=()):
    """Kol ve taşınanlar ayrı pişer: altlarına kara gölge düşmesin."""
    for o in P: ac(o)
    if kapak: ac(kapak)
    AYRI = ("kol_", "dirsek_", "el_", "tut")
    kollar = [o for o in P if any(g.name.startswith(AYRI) for g in o.vertex_groups)]; govde = [o for o in P if o not in kollar]
    KISI[AD] = [join(govde, AD + "_govde"), join(kollar, AD + "_kol")] + ([kapak] if kapak else []); YUZ[AD] = yuz; ISIK[AD] = list(isik)

def kollar(mat, el_mat, kalin=1.0, manset=None, elsol=True, elsag=True, yen=.3, kavra=(True, True)):
    for s, n in ((1, "sol"), (-1, "sag")):
        E, H = iskelet._heads["dirsek_" + n], iskelet._heads["el_" + n]; w = (H - E).normalized(); k = kalin
        b(boru([(V(s * .19, .02, 1.06), .095 * k), (V(s * .33, .01, .99), .108 * k), (V(s * .43, -.01, .9), .1 * k), (E + V(0, -.02, -.01), .1 * k), (E + w * min(.16, yen * .6), .092 * k), (E + w * yen, .098 * k)], mat, 8, rough=.005), chain(["gogus", "kol_" + n, "dirsek_" + n], .08), 8)
        if yen < .25: b(boru([(E + w * (yen - .04), .06), (E + w * .3, .052), (E + w * .38, .05)], el_mat, 6), "dirsek_" + n)
        if manset: b(boru([(E + w * (yen - .035), .112 * k), (E + w * (yen + .02), .108 * k)], manset, 8), "dirsek_" + n)
        if (elsol if s > 0 else elsag):
            for q in el(H, el_mat, s, (0, -1, 0), kavra=kavra[0 if s > 0 else 1], buyuk=1.15): b(q, "el_" + n)
def bacak(pant, cizme, ac=.15, boy=.2):
    for s in (1, -1):
        b(boru([(V(s * ac, 0, .5), .13), (V(s * (ac + .01), -.01, .32), .125), (V(s * ac, -.01, boy - .02), .1)], pant, 7), "kok")
        b(put(lathe([(.088, 0), (.095, boy * .5), (.112, boy)], cizme, 7, .004), (s * ac, 0, .06)), "kok"); b(put(block((.17, .3, .11), cizme, .006, 0, .04), (s * (ac + .01), -.07, .062), (0, 0, s * .16)), "kok")
def kafa(ten, goz=.088, yas=.5, iris="4a2a16", burun=.05, kulak=True, r=.24, dar=.96, **k):
    soft_, sharp_ = Resim("on", (-.27, .27), (1.1, 1.64), ppm=1300), Resim("on", (-.27, .27), (1.1, 1.64), ppm=1300)
    yuz_ciz((soft_, sharp_), 1.375, goz=goz, yas=yas, iris=iris, **k)
    soft_.oval(0, 1.34, .04, .03, "d8604a", .4, .012); isle(ten, soft_, yon=(0, -1, 0)); isle(ten, sharp_, late=True, yon=(0, -1, 0))
    p = [bind(put(orb(r, ten, 3 if burun < 0 else 2, 0, scale=(1, dar, 1.06)), (0, -.01, 1.37)), "kafa"), bind(put(orb(abs(burun), ten, 1, 0, scale=(.95, 1, .95)), (0, -r * 1.05, 1.342)), "kafa"), bind(boru([(V(0, .02, 1.02), .09), (V(0, 0, 1.18), .095)], ten, 7), "kafa")]
    if kulak: p += [bind(put(orb(.05, ten, 1, 0, scale=(.5, .8, 1.15)), (s * r, .0, 1.36)), "kafa") for s in (-1, 1)]
    for o in p: ac(o)
    return join(p, AD + "_yuz")
def kas(mat, goz=.088, z=1.485, k=.016, egim=0.0):
    for s in (-1, 1): b(boru([(V(s * (goz - .05), -.238, z - egim), k * .8), (V(s * goz, -.232, z + .006), k * 1.15), (V(s * (goz + .055), -.195, z - .03 + egim), k * .45)], mat, 4), "kafa")
def dugme(x, y, z, mat, r=.018): b(put(lathe([(r, 0), (r * .7, .01)], mat, 6, 0), (x, y, z), (math.pi / 2, 0, 0)), "gogus")
TEN = ("e09068", "fab488", "ffd4ac"); TEN2 = ("b8704c", "dc9a70", "f6c49a")

# =================================================== 1. İdris, konakçı: on üç kişilik sofra kurar. Kepçe sağda, on üçüncü tas solda; hep doludur.
basla("idris")
YELEK, GOMLEK = boya("yelek", "3a2012", "8a4e22", "c8863c", scale=1.6, stroke=(2.2, 2.2, .4), edge=.6), boya("gomlek", "8a7c60", "dccfae", "fff4d8", scale=2, stroke=(2, 2, .5), edge=.4)
ONLUK = boya("onluk", "8e7a5a", "e2d0a4", "fff2cc", scale=1.8, stroke=(2, 2, .4), edge=.5, stain="a86a3a"); PANT = boya("pant", "221a1c", "4c3c3c", "786460", scale=2, edge=.4)
DERI, SKIN, HAND = boya("deri", "24140e", "5c3a26", "96694a", scale=3, edge=.7), boya("ten", *TEN, scale=1.6, bump=.08, edge=.12), boya("el", "9a4e36", "e2946a", "ffc096", scale=2.4, bump=.12, edge=.3)
KIL, BAKIR = boya("kil", "6e6258", "c2b4a2", "f4ead8", scale=5, stroke=(1, 1, 3), bump=.6, edge=.6), boya("bakir", "4a1f10", "b8683a", "f2b27a", scale=3, edge=1.0, stain="2f6b52")
CORBA, HAVLU = boya("corba", "8a4a10", "d88a2c", "ffd070", scale=5, edge=.2), boya("havlu", "7c3024", "b8543c", "eea07a", scale=2.4, edge=.4)
c = Resim("silindir", (-.8, .8), (.2, 1.1), r=.43)
for k in range(13): # On üç küçük tabak: önlüğün eteğinde işleme, biri kırmızı iplikle.
    u = -.39 + k * .065; c.oval(u, .36, .026, .026, "9a3a2a" if k == 9 else "3f5a78", .95); c.oval(u, .36, .016, .016, "f2e4be")
c.line([(-.6, .31), (.6, .31)], .01, "3f5a78", .9); c.dash([(-.6, .41), (.6, .41)], .008, "9a3a2a", .03); c.blot(.12, .62, .035, "b86a24", .5, 2); c.blot(-.2, .5, .022, "8a3a20", .5, 1); c.patch(.24, .5, .11, .1, .15, "c89a5c", "7a3a24")
isle(ONLUK, c, .3)
c = Resim("silindir", (-1.3, 1.3), (.5, 1.15), r=.42)
for s in (-1, 1): c.dash([(s * .2, 1.1), (s * .27, .55)], .008, "f0c878", .03); c.star(s * .42, .84, .05, "f0c878", 6, .5); c.oval(s * .42, .84, .014, .014, "8a2f1c")
isle(YELEK, c, .3)
bacak(PANT, DERI, .16)
b(kumas([(.43, .3), (.44, .42), (.445, .56), (.43, .72), (.38, .9), (.29, 1.03), (.15, 1.12)], GOMLEK, 16, 5, .03, .02, .95), etek(.6, .3))
P.append(yumusat(bind(kumas([(.45, .46), (.458, .6), (.445, .76), (.39, .92), (.31, 1.04), (.18, 1.12)], YELEK, 18, 5, .03, .02, .95, gap=lambda t: .62 - .3 * t), etek(.6, .3))))
P.append(yumusat(bind(kumas([(.47, .24), (.475, .4), (.47, .56), (.462, .66), (.44, .74)], ONLUK, 18, 6, .05, .03, .97, gap=lambda t: 0.0001), etek(.62, .28))))
b(put(ring(.447, .02, ONLUK, 14, 4, (1, .96, 1)), (0, 0, .7)), "kalca"); b(boru([(V(-.05, .44, .7), .03), (V(-.16, .5, .66), .03), (V(-.2, .48, .52), .035)], ONLUK, 4, .4), "etek_ark")
b(put(orb(.13, HAVLU, 1, .01, scale=(1.05, 1.5, .34)), (.22, 0, 1.12), (0, .45, 0)), "gogus"); b(boru([(V(.26, -.16, 1.07), .075), (V(.27, -.26, .95), .08), (V(.27, -.31, .8), .085)], HAVLU, 6, .32), "gogus") # omuz havlusu
kollar(GOMLEK, HAND, 1.08, GOMLEK, yen=.16)
face = kafa(SKIN, goz=.088, yas=.8, iris="5a3a1c", burun=.056, agiz=False, buyuk=1.02)
kapak = kapaklar(1.375, .088, TEN, 1.0, -.18); kas(KIL, z=1.5, k=.022)
for s in (-1, 1):
    b(boru([(V(0, -.262, 1.29), .03), (V(s * .06, -.272, 1.277), .044), (V(s * .12, -.248, 1.23), .038), (V(s * .155, -.215, 1.18), .012)], KIL, 6), "kafa") # sofra babası bıyığı
    b(put(orb(.085, KIL, 1, .012, scale=(.55, 1.25, 1.05)), (s * .215, .07, 1.37)), "kafa")
b(put(orb(.2, KIL, 1, .012, scale=(1.05, .5, .55)), (0, .16, 1.32)), "kafa"); b(put(orb(.15, KIL, 1, .01, scale=(1.05, .55, .5)), (0, -.17, 1.17)), "kafa") # kısa sakal
b(boru([(V(-.36, -.46, .74), .016), (V(-.36, -.47, .92), .014), (V(-.36, -.5, 1.02), .013), (V(-.36, -.56, 1.03), .012)], BAKIR, 5), "tutsag"); b(put(lathe([(.03, -.03), (.07, -.012), (.078, .025), (.068, .025), (.03, -.008)], BAKIR, 8, 0), (-.36, -.61, 1.02), (.25, 0, 0)), "tutsag") # kepçe
b(put(lathe([(.05, -.05), (.1, -.02), (.125, .035), (.112, .035), (.02, .012)], BAKIR, 10, 0), (.33, -.53, .81)), "tutsol"); b(put(lathe([(.108, 0), (.06, .012)], CORBA, 9, 0), (.33, -.53, .825)), "tutsol")
for x, y in ((.3, -.55), (.36, -.5), (.35, -.57)): b(put(orb(.02, HAVLU if x < .32 else KIL, 1, 0, scale=(1, 1, .5)), (x, y, .84)), "tutsol") # çorbada havuç, fasulye
b(put(ring(.05, .008, BAKIR, 7, 3), (.3, -.38, .56), (1.4, 0, .5)), "sallan"); [b(boru([(V(.3 + d, -.39, .52), .009), (V(.3 + d * 2.2, -.4, .42 - abs(d)), .008)], BAKIR, 4), "sallan") for d in (-.02, .012, .03)]
bitir(face, kapak)

# =================================================== 2. Sabiha, otacı: mantarlarla konuşur, kulağında yün. Sepetinde bir tek mavi mantar yanar.
basla("sabiha")
ENTARI, ONLUK = boya("entari", "142a22", "2f6650", "6aa884", scale=1.8, stroke=(2.2, 2.2, .4), edge=.5), boya("onluk", "3a1c30", "7c3a58", "c07a90", scale=2.2, stroke=(2, 2, .5), edge=.5)
YAZMA, SKIN, HAND = boya("yazma", "7a5a24", "dcae4c", "fff0a8", scale=2.2, edge=.5), boya("ten", *TEN2, scale=1.6, bump=.08, edge=.12), boya("el", "7c4630", "c88258", "eeb488", scale=2.4, bump=.12, edge=.3)
SEPET, YUN, DEMIR = boya("sepet", "3a2412", "8e6230", "d4a860", scale=4, stroke=(.5, .5, 5), bump=.7, edge=.8), boya("yun", "9a9084", "e8e0d0", "ffffff", scale=5, bump=.7, edge=.2), boya("demir", "1c2028", "5c6470", "b8c0c4", scale=3, edge=1)
MANTAR, SAP, DERI, SAC = boya("mantar", "5a1c14", "b8482c", "f09a5c", scale=3, edge=.6), boya("sap", "8a7c60", "e0d4b0", "fffae0", scale=3, edge=.4), boya("deri", "24180e", "5c4426", "967a4a", scale=3, edge=.7), boya("sac", "2a1a14", "5e4234", "a48468", scale=5, stroke=(1, 1, 3), bump=.6)
c = Resim("silindir", (-1.35, 1.35), (.1, 1.1), r=.4)
for k in range(-20, 21): # Etekte eğrelti ve mantar nakışı; ucu ıslak yosun
    u = k * .066; c.line([(u, .2), (u + .012, .3)], .009, "a8d088", .9)
    for q in range(3): c.line([(u + .003 * q, .22 + q * .025), (u + .028, .235 + q * .025)], .006, "a8d088", .8); c.line([(u + .003 * q, .22 + q * .025), (u - .024, .235 + q * .025)], .006, "a8d088", .8)
c.line([(-1.35, .345), (1.35, .345)], .012, "e8c060", .8); c.dash([(-1.35, .17), (1.35, .17)], .009, "e8c060", .03)
for k in range(40): c.oval(R(-1.3, 1.3), R(.1, .17), R(.02, .05), R(.01, .03), "0c1c14", .5, .004)
isle(ENTARI, c, .3)
c = Resim("silindir", (-.6, .6), (.3, 1.05), r=.41)
for k, (u, z, r) in enumerate(((-.12, .5, .04), (.03, .56, .05), (.14, .46, .035))): c.oval(u, z, r, r * .7, "f0c4a0"); c.oval(u, z + .004, r * .8, r * .5, "d8543c"); c.line([(u, z - r * .5), (u, z - r * 1.7)], r * .34, "f0e4c0"); [c.oval(u + d, z + .008, .005, .005, "fff0d0") for d in (-.014, .012)]
c.line([(-.6, .72), (.6, .72)], .02, "e8c060", .8); c.dash([(-.23, .36), (.23, .36)], .008, "f0d8a8", .028); c.patch(-.16, .66, .1, .09, .2, "4f7a5c", "f0d8a8"); c.blot(.12, .62, .02, "3a5a2c", .6, 1)
isle(ONLUK, c, .3)
c = Resim("silindir", (-.9, .9), (1.2, 1.75), r=.26)
for k in range(-12, 13): c.star(k * .07, 1.53 + .05 * math.sin(k), .02, "b83a2c", 5, .5); c.oval(k * .07, 1.53 + .05 * math.sin(k), .006, .006, "fff0a8"); c.star(k * .07 + .03, 1.62, .013, "2f6650", 5, .5)
isle(YAZMA, c)
bacak(ONLUK, DERI, .12, .16)
P.append(yumusat(bind(kumas([(.47, .1), (.44, .22), (.4, .38), (.36, .54), (.32, .68), (.3, .8), (.28, .94), (.24, 1.04), (.13, 1.12)], ENTARI, 22, 8, .1, .03, .93), etek(.66, .2, bel=.14))))
P.append(yumusat(bind(kumas([(.45, .28), (.42, .42), (.385, .56), (.35, .68), (.325, .76)], ONLUK, 18, 6, .07, .03, .95, gap=lambda t: .001), etek(.66, .26))))
b(put(ring(.33, .035, YAZMA, 14, 4, (1, .94, .9)), (0, 0, .74)), "kalca"); b(boru([(V(.1, -.32, .74), .035), (V(.14, -.36, .62), .04), (V(.13, -.38, .48), .05)], YAZMA, 5, .4), "etek_on")
b(put(orb(.29, ONLUK, 2, .012, scale=(1.08, .9, .5)), (0, .03, .99)), "gogus"); b(boru([(V(.0, -.26, 1.0), .07), (V(.03, -.3, .86), .06), (V(.03, -.3, .74), .02)], ONLUK, 5, .4), "gogus") # şal
kollar(ENTARI, HAND, .88, YAZMA)
face = kafa(SKIN, goz=.085, yas=.7, iris="3a5a2c", burun=.042, kulak=False, r=.225, kirpik=True, gulus=1.2, buyuk=.98)
kapak = kapaklar(1.375, .085, TEN2, .96, -.17); kas(SAC, .085, 1.475, .012)
b(put(orb(.262, YAZMA, 2, .006, scale=(1.02, 1.02, 1.1)), (0, .045, 1.4)), "kafa"); b(boru([(V(-.215, -.08, 1.32), .034), (V(-.15, -.15, 1.2), .038), (V(-.07, -.175, 1.145), .038), (V(.07, -.175, 1.145), .038), (V(.15, -.15, 1.2), .038), (V(.215, -.08, 1.32), .034)], YAZMA, 6), "kafa") # çene bağı
b(boru([(V(-.2, -.13, 1.47), .028), (V(-.11, -.2, 1.57), .03), (V(0, -.222, 1.6), .03), (V(.11, -.2, 1.57), .03), (V(.2, -.13, 1.47), .028)], YAZMA, 5), "kafa"); b(boru([(V(0, .28, 1.32), .07), (V(.02, .33, 1.18), .09), (V(0, .31, 1.02), .03)], YAZMA, 6, .5), "sac")
for s in (-1, 1): b(put(orb(.05, YUN, 1, .012, 6), (s * .235, -.07, 1.37)), "kafa"); b(boru([(V(s * .15, -.17, 1.5), .02), (V(s * .2, -.14, 1.42), .016), (V(s * .195, -.13, 1.36), .008)], SAC, 4), "kafa") # kulağındaki yün
[b(put(orb(.02, MANTAR if k % 2 else YUN, 1, 0), (-.19 + k * .063, -.21 + abs(k - 3) ** 2 * .009, 1.545 + .045 * (1 - abs(k - 3) / 3))), "kafa") for k in range(7)] # oya
b(put(lathe([(.1, -.15), (.15, -.11), (.165, 0), (.172, .035), (.15, .035), (.13, -.02)], SEPET, 11, .004), (.36, -.5, .66)), "tutsol"); b(boru([(V(.21, -.5, .69), .013), (V(.24, -.49, .79), .015), (V(.36, -.47, .84), .016), (V(.48, -.49, .79), .015), (V(.51, -.5, .69), .013)], SEPET, 4), "tutsol")
for x, y, r, z in ((.29, -.54, .055, .73), (.42, -.45, .05, .73), (.33, -.42, .042, .735), (.38, -.57, .04, .725)): b(put(lathe([(r, 0), (r * .85, r * .45), (r * .4, r * .75), (.004, r * .82)], MANTAR, 8, .002), (x, y, z), (R(-.3, .3), R(-.3, .3), 0)), "tutsol"); b(boru([(V(x, y, z - .05), r * .3), (V(x, y, z + .005), r * .34)], SAP, 5), "tutsol")
NUR = light("mavi", "5fd4ff"); nur = [bind(put(lathe([(.046, 0), (.04, .02), (.018, .036), (.003, .04)], NUR, 8, 0), (.44, -.55, .745), (.2, .2, 0)), "tutsol")]
b(boru([(V(-.36, -.46, .7), .018), (V(-.36, -.46, .86), .016)], SEPET, 5), "tutsag"); b(boru([(V(-.36, -.46, .86), .014), (V(-.4, -.47, .95), .02), (V(-.36, -.5, 1.03), .018), (V(-.27, -.52, 1.04), .012), (V(-.21, -.53, 1.0), .003)], DEMIR, 4, .3), "tutsag") # orak
b(put(orb(.06, DERI, 1, .006, scale=(1, .7, 1)), (.3, -.3, .52)), "sallan"); b(boru([(V(.3, -.3, .56), .035), (V(.3, -.3, .6), .02), (V(.3, -.31, .63), .038)], DERI, 6), "sallan")
bitir(face, kapak, nur)

# =================================================== 3. Zehra, lambacı hemşire: yirmi üç lambayı sayar. Boynunda yirmi üç boncuk.
basla("zehra")
ENTARI, ONLUK, ATKI = boya("entari", "1c2a40", "3c5a80", "86a8c8", scale=1.8, stroke=(2.2, 2.2, .4), edge=.5), boya("onluk", "7c8490", "d8dcdc", "ffffff", scale=1.8, stroke=(2, 2, .4), edge=.4, stain="7a6a58"), boya("atki", "3a1820", "8a3440", "d07870", scale=2.4, stroke=(.5, .5, 4), edge=.5)
SKIN, HAND, SAC = boya("ten", "d88c70", "f4b494", "ffdcc0", scale=1.6, bump=.08, edge=.12), boya("el", "94503e", "d88e70", "ffc4a4", scale=2.4, bump=.12, edge=.3), boya("sac", "2a2a30", "6e6c74", "c4c0c0", scale=5, stroke=(1, 1, 3), bump=.6)
DEMIR, PIRINC, DERI = boya("demir", "14161c", "40444e", "9a9aa0", scale=3, edge=1), boya("pirinc", "5e3f10", "c89632", "ffe08a", scale=4, edge=1), boya("deri", "1c1614", "4a3a34", "806a5c", scale=3, edge=.7)
c = Resim("silindir", (-.6, .6), (.15, 1.05), r=.4); c.line([(-.6, .3), (.6, .3)], .014, "3c5a80", .8); c.line([(-.6, .27), (.6, .27)], .006, "3c5a80", .8)
for k in range(5): # Beşer beşer çentik: yirmi üç
    for q in range(4 if k < 4 else 3): c.line([(-.2 + k * .09 + q * .013, .44), (-.2 + k * .09 + q * .013, .5)], .006, "8a3440", .9)
    if k < 4: c.line([(-.21 + k * .09, .45), (-.15 + k * .09, .5)], .006, "8a3440", .9)
c.blot(.1, .62, .025, "3a3430", .5); c.blot(-.12, .56, .02, "4a4038", .4); c.patch(.13, .84, .1, .1, 0, "d8dcdc", "3c5a80"); c.star(.13, .84, .03, "8a3440", 4, .4); isle(ONLUK, c, .3)
bacak(ENTARI, DERI, .12, .16)
P.append(yumusat(bind(kumas([(.42, .08), (.4, .22), (.37, .4), (.33, .56), (.3, .7), (.29, .82), (.27, .95), (.22, 1.05), (.12, 1.13)], ENTARI, 20, 8, .07, .02, .93), etek(.66, .2, bel=.14))))
P.append(yumusat(bind(kumas([(.415, .2), (.39, .38), (.352, .56), (.322, .7), (.31, .84), (.29, .95)], ONLUK, 18, 6, .04, .02, .95, gap=lambda t: .001), etek(.66, .24))))
b(put(ring(.312, .022, ONLUK, 12, 4, (1, .95, 1)), (0, 0, .73)), "kalca"); b(put(lathe([(.2, 0), (.27, .03), (.24, .1), (.14, .15)], ATKI, 10, .015, 6), (0, 0, 1.0)), "gogus"); b(boru([(V(-.1, -.22, 1.05), .05), (V(-.12, -.31, .92), .055), (V(-.11, -.33, .76), .06)], ATKI, 5, .35), "gogus")
kollar(ENTARI, HAND, .86, ONLUK)
face = kafa(SKIN, goz=.085, yas=.6, iris="3c5a80", burun=.04, kulak=False, r=.222, kirpik=True, gulus=.5, buyuk=1.0, yanak="d87060")
kapak = kapaklar(1.375, .085, ("d88c70", "f4b494", "ffdcc0"), .98, -.168); kas(SAC, .085, 1.478, .011)
b(put(orb(.25, SAC, 2, .008, scale=(1.02, .9, 1.02)), (0, .06, 1.4)), "kafa"); b(put(orb(.09, SAC, 1, .01), (0, .3, 1.34)), "sac") # topuz
b(boru([(V(-.21, -.09, 1.46), .03), (V(-.1, -.19, 1.55), .035), (V(.03, -.2, 1.57), .032), (V(.2, -.1, 1.47), .028)], SAC, 5), "kafa")
b(put(lathe([(.2, 0), (.215, .06), (.19, .12), (.05, .15)], ONLUK, 10, .006), (0, .03, 1.565), (.14, 0, 0)), "sapka"); b(put(block((.05, .01, .05), ATKI, 0, 0, 0), (0, -.175, 1.63), (.1, 0, 0)), "sapka"); b(boru([(V(-.14, .2, 1.6), .06), (V(-.16, .28, 1.4), .06), (V(-.15, .28, 1.2), .05)], ONLUK, 5, .3), "sac")
for k in range(23): a = math.pi * (k / 22) + math.pi; b(put(orb(.012, PIRINC if k else ATKI, 1, 0), (math.cos(a) * .17, -.24 + .03 * math.cos(a) ** 2, .98 + math.sin(a) * .13)), "gogus") # boncuk = lamba
def lamba(P0, bone, k=1.0, mat=PIRINC):
    for o in [put(lathe([(.06, 0), (.075, .015), (.07, .05), (.03, .07)], mat, 8, 0), P0), put(lathe([(.05, 0), (.04, .035), (.012, .05)], mat, 8, 0), P0 + V(0, 0, .19)), boru([(P0 + V(-.045, 0, .2), .006), (P0 + V(-.04, 0, .29), .007), (P0 + V(.04, 0, .29), .007), (P0 + V(.045, 0, .2), .006)], mat, 3)] + [boru([(P0 + V(math.cos(a) * .05, math.sin(a) * .05, .06), .005), (P0 + V(math.cos(a) * .046, math.sin(a) * .046, .2), .005)], mat, 3, cap=False) for a in (.5, 2.1, 3.7, 5.2)]: b(o, bone)
    return bind(put(orb(.032, light("alev", "ffc861"), 1, 0, scale=(1, 1, 1.6)), P0 + V(0, 0, .13)), bone)
alev = lamba(V(.36, -.47, .47), "tutsol")
b(put(orb(.07, ATKI, 1, .012, scale=(1.1, .8, .5)), (-.36, -.49, .76)), "tutsag"); b(boru([(V(-.36, -.5, .75), .05), (V(-.37, -.51, .66), .055), (V(-.36, -.5, .6), .03)], ATKI, 5, .4), "tutsag") # parlatma bezi
b(put(block((.12, .05, .15), DERI, .003, 0, 0), (.27, -.3, .54), (0, 0, .4)), "sallan"); b(put(block((.11, .055, .135), ONLUK, 0, 0, 0), (.273, -.303, .54), (0, 0, .4)), "sallan") # isim defteri
bitir(face, kapak, [alev])

# =================================================== 4. Cemal, dokuzparmak: makası çeviren oydu. Eldiveninin bir parmağı boş sallanır.
basla("cemal")
CEKET, KAZAK, PANT = boya("ceket", "2c1c18", "6a3e2c", "b0744c", scale=1.7, stroke=(2.2, 2.2, .4), edge=.6), boya("kazak", "4a3a1c", "b08a34", "eccc74", scale=3.4, stroke=(.6, .6, 4), bump=.7, edge=.4), boya("pant", "1a1e28", "3a4454", "68788a", scale=2, edge=.5)
SKIN, ELD, DERI = boya("ten", *TEN2, scale=1.6, bump=.08, edge=.14), boya("eldiven", "3a2210", "8c5a28", "c89854", scale=2.6, edge=.7), boya("deri", "1c1210", "4c342a", "86644c", scale=3, edge=.7)
DEMIR, SAC, CAM = boya("demir", "1c1f28", "565c68", "b4b8bc", scale=3, edge=1, stain="8a4a24"), boya("sac", "1a1210", "3e2c26", "7a5c4a", scale=5, stroke=(1, 1, 3), bump=.6), boya("cam", "0c2028", "2c6070", "a0dce0", scale=2, edge=1)
c = Resim("silindir", (-1.35, 1.35), (.3, 1.12), r=.42)
for s in (-1, 1): c.dash([(s * .15, 1.08), (s * .22, .38)], .009, "f0c890", .03); c.patch(s * .4, .56, .15, .13, s * .05, "8a5a3c", "f0c890"); c.line([(s * .4 - .075, .6), (s * .4 + .075, .6)], .012, "3a2218")
for u, z, w, col in ((-.95, .8, .2, "3a4454"), (.9, .6, .17, "7a6a3a")): c.patch(u, z, w, w * .9, R(-.3, .3), col)
c.line([(-1.35, .84), (1.35, .84)], .028, "e8b83c", .75); c.dash([(-1.35, .84), (1.35, .84)], .012, "fff0b0", .05); isle(CEKET, c, .4) # makasçının sarı şeridi
bacak(PANT, DERI, .16, .24)
b(kumas([(.35, .5), (.37, .64), (.36, .8), (.32, .95), (.24, 1.05), (.14, 1.13)], KAZAK, 14, 4, .02, .0, .94), etek(.6, .3))
P.append(yumusat(bind(kumas([(.42, .36), (.41, .5), (.4, .64), (.395, .78), (.37, .92), (.3, 1.04), (.17, 1.12)], CEKET, 20, 6, .05, .03, .94, gap=lambda t: .5 - .1 * t), etek(.62, .36))))
b(put(ring(.385, .024, DERI, 14, 4, (1, .94, 1.3)), (0, 0, .58)), "kalca"); b(put(block((.09, .03, .07), DEMIR, .002, 0, .012), (0, -.375, .58)), "kalca"); b(put(lathe([(.15, 0), (.2, .03), (.19, .09), (.13, .13)], KAZAK, 10, .012, 7), (0, 0, 1.03)), "gogus")
kollar(CEKET, ELD, 1.0, DERI)
b(boru([(V(.375, -.45, .84), .017), (V(.37, -.5, .86), .013), (V(.35, -.53, .81), .008), (V(.352, -.535, .77), .004)], ELD, 4), "el_sol") # boş parmak, ucu düğümlü
face = kafa(SKIN, goz=.09, yas=.5, iris="4a3418", burun=.052, gulus=2.2, buyuk=1.0); kapak = kapaklar(1.375, .09, TEN2, 1.0, -.18); kas(SAC, .09, 1.49, .018, .012)
b(put(orb(.235, SAC, 1, .015, scale=(1.05, .85, .9)), (0, .07, 1.38)), "kafa"); [b(put(orb(.03, SAC, 1, .008, scale=(1.2, .5, 1.6)), (s * .19, -.13, 1.27)), "kafa") for s in (-1, 1)]; b(put(orb(.07, SAC, 1, .008, scale=(1.1, .5, .6)), (0, -.215, 1.155)), "kafa")
b(put(lathe([(.25, 0), (.262, .03), (.25, .09), (.2, .15), (.05, .18)], DERI, 11, .006), (0, .02, 1.5), (.08, 0, 0)), "sapka"); b(put(block((.3, .14, .02), DERI, .003, 0, .008), (0, -.26, 1.505), (.28, 0, 0)), "sapka")
for s in (-1, 1): b(put(lathe([(.058, 0), (.062, .03), (.045, .034)], DEMIR, 8, 0), (s * .072, -.225, 1.6), (math.pi / 2 - .15, 0, 0)), "sapka"); b(put(lathe([(.046, 0), (.03, .008)], CAM, 8, 0), (s * .072, -.258, 1.605), (math.pi / 2 - .15, 0, 0)), "sapka")
b(put(ring(.253, .014, DERI, 12, 4, (1, 1, 1.4)), (0, .02, 1.58), (.08, 0, 0)), "sapka")
b(boru([(V(-.36, -.46, .52), .02), (V(-.36, -.46, 1.08), .018)], DEMIR, 6), "tutsag"); b(put(lathe([(.03, 0), (.036, .03), (.02, .05)], ELD, 6, 0), (-.36, -.46, .49)), "tutsag") # makas kolu anahtarı
for s in (-1, 1): b(boru([(V(-.36, -.46, 1.06), .022), (V(-.36 + s * .06, -.46, 1.12), .026), (V(-.36 + s * .055, -.46, 1.2), .016)], DEMIR, 5), "tutsag")
b(put(block((.02, .1, .13), DEMIR, 0, 0, 0), (.32, -.27, .5), (0, 0, .3)), "sallan"); b(boru([(V(.32, -.27, .6), .008), (V(.32, -.27, .56), .008)], DERI, 3), "sallan") # yirmi dördüncü plaka: kendisininki
bitir(face, kapak)

# =================================================== 5. Nazlı, kayıkçı: kuru yerde bile muşamba giyer, yukarı bakmaz. Küreği bastonu olmuş.
basla("nazli")
MUSAMBA, KAZAK = boya("musamba", "4a3a0c", "b08a1e", "f4d868", scale=1.4, bump=.12, stroke=(2.4, 2.4, .5), edge=.9, stain="2a4a4c"), boya("kazak", "102c34", "24606c", "6cb0b4", scale=3.4, stroke=(.6, .6, 4), bump=.7, edge=.4)
SKIN, HAND, SAC = boya("ten", "a86044", "cc8862", "f0b890", scale=1.6, bump=.08, edge=.14), boya("el", "7a402c", "bc7452", "e8a880", scale=2.4, bump=.12, edge=.3), boya("sac", "3a1408", "9c4a20", "e89850", scale=5, stroke=(1, 1, 3), bump=.6)
TAHTA, IP, LASTIK = boya("tahta", "2a2420", "7a6a54", "c4b494", scale=2, stroke=(3, 3, .4), edge=.8, stain="2a5a5c"), boya("ip", "4b3a26", "a88e60", "e4d0a0", scale=6, edge=.6, bump=.6), boya("lastik", "0c1c20", "1e4048", "4c8088", scale=2, bump=.1, edge=.8)
c = Resim("silindir", (-1.35, 1.35), (.15, 1.1), r=.45)
for k in range(70): c.oval(R(-1.3, 1.3), R(.16, .5) , .006, R(.008, .03), "d8f0e8", .5) # tuz ve damla
c.line([(-1.35, .42), (1.35, .42)], .012, "e8f0e0", .5); c.line([(0, .15), (0, 1.1)], .014, "5a460e", .8); [c.oval(.045, z, .016, .016, "20484c") for z in (.98, .82, .66, .5)]; c.patch(.45, .7, .16, .14, .2, "24606c", "f4e8b0"); isle(MUSAMBA, c, .3)
bacak(LASTIK, LASTIK, .15, .3)
b(put(lathe([(.17, 0), (.2, .03), (.18, .12), (.13, .15)], KAZAK, 10, .012, 7), (0, 0, 1.02)), "gogus")
P.append(yumusat(bind(kumas([(.47, .22), (.45, .36), (.42, .52), (.39, .68), (.37, .82), (.34, .95), (.26, 1.05), (.15, 1.12)], MUSAMBA, 20, 5, .05, .02, .93), etek(.64, .28))))
kollar(MUSAMBA, HAND, 1.02, KAZAK)
face = kafa(SKIN, goz=.086, yas=.65, iris="24606c", burun=.045, kulak=False, r=.228, gulus=1.2, kirpik=True, buyuk=.97, kapak=.35); kas(SAC, .086, 1.475, .014)
b(put(orb(.245, SAC, 2, .012, scale=(1.05, .88, 1.0)), (0, .06, 1.38)), "kafa")
b(boru([(V(.17, .1, 1.28), .06), (V(.25, 0, 1.12), .062), (V(.25, -.18, .98), .055), (V(.23, -.27, .84), .045), (V(.23, -.29, .76), .02)], SAC, 6, rough=.008), chain(["kafa", "gogus"], .1)); b(put(ring(.045, .014, KAZAK, 6, 4), (.23, -.28, .82), (.2, 0, 0)), "gogus") # örgü
b(put(lathe([(.4, -.05), (.3, .0), (.25, .03), (.235, .12), (.16, .2), (.03, .22)], MUSAMBA, 12, .008), (0, .05, 1.5), (-.1, 0, 0), (1, 1.12, 1)), "sapka"); b(put(ring(.245, .014, LASTIK, 12, 4), (0, .045, 1.55), (-.1, 0, 0)), "sapka"); b(boru([(V(.19, -.13, 1.55), .006), (V(.24, -.13, 1.68), .024), (V(.27, -.08, 1.8), .003)], TAHTA, 4, .3), "sapka") # martı tüyü
b(boru([(V(-.37, -.46, .04), .022), (V(-.36, -.46, 1.35), .02)], TAHTA, 6, rough=.003), "tutsag"); b(put(plate([(-.03, 0), (.03, 0), (.085, .16), (.08, .42), (.03, .48), (-.03, .48), (-.08, .42), (-.085, .16)], .03, TAHTA, 0, .004, under=True), (-.36, -.445, 1.3), (math.pi / 2, 0, 0)), "tutsag"); b(put(ring(.03, .012, IP, 6, 4), (-.36, -.46, 1.02)), "tutsag") # kürek
for k in range(3): b(put(ring(.17 - k * .012, .02, IP, 12, 4, (1, .72, 1)), (.02 + k * .008, -.0 + k * .01, 1.0 + k * .035), (.28, .5, 0)), "gogus") # halat
b(put(lathe([(.035, 0), (.05, .03), (.045, .1), (.02, .13)], LASTIK, 7, 0), (.3, -.32, .45)), "sallan"); b(boru([(V(.3, -.32, .57), .01), (V(.3, -.3, .62), .01)], IP, 3), "sallan") # su kabağı
bitir(face)

# =================================================== 6. Yusuf, ateşçi: mektupları o yaktı, sayar. Yakamadığı çocuk resmini göğsüne iğnelemiş.
basla("yusuf")
GOMLEK, ONLUK, PANT = boya("gomlek", "3a1410", "7c2c20", "bc6444", scale=2, stroke=(2, 2, .5), edge=.4), boya("onluk", "140e0c", "3c2a22", "74543e", scale=1.8, edge=.8, stain="6a2a10", crack=.4), boya("pant", "141418", "302e36", "5a5660", scale=2, edge=.4)
SKIN, HAND, KIL = boya("ten", "a05a40", "c88460", "eeb48c", scale=1.6, bump=.08, edge=.12), boya("el", "2a1c1a", "6e4634", "b87c5c", scale=2.4, bump=.14, edge=.4), boya("kil", "14100f", "3a302e", "766864", scale=5, stroke=(1, 1, 3), bump=.6)
DEMIR, TAHTA, KAGIT = boya("demir", "16161c", "44464e", "9c9a9c", scale=3, edge=1, stain="7a3a1c"), boya("tahta", "2a1a10", "6e4a2c", "b08454", scale=2.4, stroke=(3, 3, .5), edge=.8), boya("kagit", "8a7a58", "e4d8b0", "fff8dc", scale=3, edge=.5)
c = Resim("silindir", (-.8, .8), (.25, 1.1), r=.45)
for k in range(24): c.blot(R(-.4, .4), R(.35, .9), R(.008, .022), "0a0606", .7)
for k in range(9): u, z = R(-.35, .35), R(.3, .6); c.oval(u, z, .012, .012, "e8742c", .9, .003); c.oval(u, z, .005, .005, "ffd888")
c.dash([(-.4, .33), (.4, .33)], .01, "a8805a", .035); [c.line([(-.25 + k * .026, .5), (-.248 + k * .026, .56)], .006, "c8a880", .8) for k in range(18)]; isle(ONLUK, c, .3) # saydığı mektuplar
c = Resim("on", (-.15, .15), (.78, 1.0), ppm=1400); c.poly([(-.05, .84), (.05, .84), (.05, .9), (0, .95), (-.05, .9)], "d85a3c"); c.poly([(-.02, .84), (.0, .84), (.0, .875), (-.02, .875)], "3c5a80"); c.oval(.07, .95, .018, .018, "f0b83c"); c.line([(-.08, .835), (.09, .835)], .008, "4f8a4c"); isle(KAGIT, c)
bacak(PANT, HAND, .18, .22)
b(kumas([(.44, .42), (.45, .58), (.45, .74), (.43, .88), (.36, 1.02), (.19, 1.12)], GOMLEK, 16, 5, .03, .02, .93), etek(.6, .34))
P.append(yumusat(bind(kumas([(.46, .22), (.47, .4), (.468, .58), (.466, .74), (.445, .88), (.4, .98)], ONLUK, 18, 5, .035, .03, .96, gap=lambda t: .001), etek(.62, .28))))
for s in (-1, 1): b(boru([(V(s * .2, -.38, .96), .03), (V(s * .23, -.2, 1.1), .03), (V(s * .2, .1, 1.12), .03), (V(s * .1, .36, .9), .03)], ONLUK, 4, .5), "gogus")
b(put(plate([(-.09, -.09), (.09, -.09), (.095, .08), (-.085, .09)], .012, KAGIT, 0, .003), (.0, -.435, .895), (math.pi / 2 - .12, 0, .05)), "gogus")
kollar(GOMLEK, HAND, 1.2, None, yen=.17)
face = kafa(SKIN, goz=.086, yas=.9, iris="3a2418", burun=.055, agiz=False, buyuk=.95, kapak=.5, yanak="a84a38"); kas(KIL, .086, 1.468, .024, -.014)
b(put(orb(.21, KIL, 2, .02, 5, scale=(1.0, .62, .95)), (0, -.14, 1.165)), "kafa"); b(put(orb(.245, KIL, 1, .015, scale=(1.05, .8, .95)), (0, .08, 1.4)), "kafa"); [b(boru([(V(0, -.262, 1.288), .024), (V(s * .07, -.262, 1.27), .032), (V(s * .13, -.22, 1.22), .012)], KIL, 5), "kafa") for s in (-1, 1)]
b(put(lathe([(.245, 0), (.25, .05), (.2, .12), (.05, .15)], ONLUK, 10, .008), (0, .02, 1.52), (.12, 0, 0)), "sapka")
for s in (-1, 1): b(put(lathe([(.055, 0), (.06, .03), (.04, .036)], DEMIR, 8, 0), (s * .07, -.21, 1.6), (math.pi / 2 - .25, 0, 0)), "sapka")
b(boru([(V(-.36, -.46, .3), .024), (V(-.36, -.46, 1.22), .022)], TAHTA, 6, rough=.003), "tutsag"); b(put(plate([(-.1, 0), (.1, 0), (.125, .1), (.12, .26), (0, .33), (-.12, .26), (-.125, .1)], .02, DEMIR, 0, .004, under=True), (-.36, -.47, .3), (-math.pi / 2, 0, 0)), "tutsag"); b(boru([(V(-.41, -.46, 1.22), .018), (V(-.31, -.46, 1.22), .018)], TAHTA, 5), "tutsag") # kürek
bitir(face)

# =================================================== 7. Elif: çırak ulak. Kepi yamuk, ceketi büyük, eteği hep ıslak, gözleri altın. Oyunda 0,68 boyunda durur; başı bu yüzden iri.
basla("elif")
CEKET, ETEK, ATKI = boya("ceket", "1a2440", "3a5288", "86a4d4", scale=1.8, stroke=(2.2, 2.2, .4), edge=.55), boya("etek", "141c30", "4a4670", "8c86b4", scale=2, stroke=(2, 2, .4), edge=.45), boya("atki", "6a1810", "c83c28", "ff9468", scale=3, stroke=(.5, .5, 4), bump=.6, edge=.5)
SKIN, HAND, SAC = boya("ten", "eaa07c", "ffc8a0", "ffe4c8", scale=1.6, bump=.05, edge=.1), boya("el", "b8705a", "f2ac88", "ffd4b4", scale=2.4, bump=.1, edge=.3), boya("sac", "2a140c", "6a3a20", "b87a48", scale=5, stroke=(1, 1, 3), bump=.6)
KEP, DERI, PIRINC, KAGIT = boya("kep", "141c34", "2c3e6c", "6480b4", scale=2.4, edge=.6), boya("deri", "3a2010", "8a5428", "c88c4c", scale=2.4, edge=.7), boya("pirinc", "5e3f10", "c89632", "ffe08a", scale=4, edge=1), boya("kagit", "8a7a58", "ecdcb0", "fffae0", scale=3, edge=.4)
c = Resim("silindir", (-1.35, 1.35), (.1, 1.1), r=.4) # ıslak etek: koyu, düzensiz bir su çizgisi; hiç kurumaz
for k in range(60): u = -1.35 + k * .046; c.oval(u, .17, .05, .1 + .05 * math.sin(k * 1.7) + R(0, .03), "060a16", .62, .006)
for k in range(26): c.oval(R(-1.3, 1.3), R(.2, .36), .007, R(.01, .025), "a8c8e8", .7)
isle(ETEK, c, late=False)
c = Resim("silindir", (-1.35, 1.35), (.35, 1.1), r=.4)
for s in (-1, 1): c.dash([(s * .05, 1.05), (s * .06, .42)], .009, "ffe0a0", .03); c.patch(s * .38, .56, .13, .11, 0, "4a66a0", "ffe0a0")
[c.oval(.09, z, .019, .019, "e8b84c") for z in (.96, .82, .68, .54)]; c.patch(-.75, .72, .17, .15, .2, "7a4a6a", "ffe0a0", "d0a0c0"); c.star(-.16, .88, .045, "e8b84c", 5, .45); isle(CEKET, c, .3)
bacak(SKIN, DERI, .12, .2)
P.append(yumusat(bind(kumas([(.42, .2), (.4, .32), (.36, .46), (.32, .6), (.3, .68)], ETEK, 20, 8, .12, .03, .95), etek(.64, .24))))
P.append(yumusat(bind(kumas([(.4, .38), (.385, .5), (.36, .64), (.34, .78), (.32, .92), (.25, 1.04), (.14, 1.12)], CEKET, 18, 5, .05, .02, .95), etek(.64, .36))))
b(put(lathe([(.17, -.02), (.235, .02), (.22, .1), (.15, .14)], ATKI, 10, .014, 6), (0, -.01, 1.02)), "gogus"); b(boru([(V(.13, .2, 1.08), .055), (V(.2, .33, .95), .06), (V(.22, .4, .74), .065), (V(.24, .42, .6), .05)], ATKI, 5, .4), "sac")
kollar(CEKET, HAND, .96, KEP, yen=.33)
face = kafa(SKIN, goz=.1, yas=0.0, iris="ffb21e", burun=.032, r=.285, dar=.95, kulak=False, kirpik=True, gulus=2.0, buyuk=1.3, yanak="f0705c")
for s in (-1, 1): b(boru([(V(s * .055, -.268, 1.52), .009), (V(s * .11, -.262, 1.535), .013), (V(s * .165, -.225, 1.515), .005)], SAC, 4), "kafa")
kapak = kapaklar(1.375, .1, ("eaa07c", "ffc8a0", "ffe4c8"), 1.25, -.21)
b(put(orb(.3, SAC, 2, .01, scale=(1.03, .9, 1.0)), (0, .07, 1.42)), "kafa"); b(boru([(V(-.26, -.1, 1.5), .04), (V(-.13, -.23, 1.6), .05), (V(.05, -.245, 1.62), .045), (V(.25, -.12, 1.52), .035)], SAC, 5), "kafa")
for s in (-1, 1): b(boru([(V(s * .27, .02, 1.36), .055), (V(s * .32, -.03, 1.24), .058), (V(s * .31, -.1, 1.1), .05), (V(s * .3, -.15, 1.0), .04), (V(s * .3, -.17, .93), .012)], SAC, 6, rough=.008), "kafa"); b(put(orb(.04, ATKI, 1, .004, scale=(1.5, .7, .8)), (s * .3, -.17, 1.01)), "kafa") # iki örgü
for o in (put(lathe([(.29, 0), (.31, .04), (.33, .12), (.26, .2), (.05, .22)], KEP, 12, .008), (0, 0, 0)), put(block((.32, .17, .025), DERI, .003, 0, .01), (0, -.33, .015), (.22, 0, 0)), put(lathe([(.05, 0), (.045, .02), (.02, .026)], PIRINC, 8, 0), (0, -.318, .09), (math.pi / 2 - .1, 0, 0)), put(ring(.302, .012, DERI, 12, 4), (0, 0, .025))): b(put(o, (.035, .03, 1.57), (.04, .19, 0)), "sapka") # yamuk kep
b(put(block((.3, .13, .24), DERI, .006, 0, .025), (.31, .06, .52), (0, 0, 1.2)), "kalca"); b(put(block((.31, .14, .1), DERI, .004, 0, .02), (.318, .055, .62), (0, 0, 1.2)), "kalca"); b(put(block((.02, .05, .05), PIRINC, 0, 0, 0), (.392, .03, .575), (0, 0, -.37)), "kalca"); b(boru([(V(.3, -.02, .64), .02), (V(.2, -.26, .85), .02), (V(-.05, -.29, 1.0), .02), (V(-.22, -.05, 1.09), .022), (V(-.1, .24, 1.0), .02), (V(.25, .22, .68), .02)], DERI, 4, .4), "gogus") # boyundan büyük çanta
b(put(block((.11, .012, .085), KAGIT, 0, 0, 0), (.33, .1, .69), (.3, .2, 1.1)), "kalca")
b(put(plate([(-.05, -.06), (.05, -.06), (.05, .06), (-.05, .06)], .008, KAGIT, under=True), (-.35, -.52, .83), (math.pi / 2, 0, 0)), "tutsag"); b(put(block((.055, .006, .06), ATKI, 0, 0, 0), (-.35, -.532, .83)), "tutsag") # yalanacak pul
bitir(face, kapak)

# =================================================== 8. Gece memuru: askıda duran lonca üniforması. İçi boştur; kabul etmez.
basla("memur")
SETRE, YAKA, IC = boya("setre", "0c1424", "1e3050", "4c688c", scale=1.6, stroke=(2.4, 2.4, .4), bump=.2, edge=.7), boya("yaka", "8a8474", "e0dac4", "ffffff", scale=2, edge=.6), boya("ic", "040408", "0a0a12", "14141e", edge=.05)
PIRINC, TAHTA, ELD = boya("pirinc", "5e3f10", "c89632", "ffe08a", scale=4, edge=1), boya("tahta", "2a1a10", "6e4a2c", "b08454", scale=2.4, stroke=(3, 3, .5), edge=.8), boya("eldiven", "7a766c", "d4d0c4", "fffff4", scale=2.4, bump=.1, edge=.6)
KAGIT, MUHUR = boya("kagit", "8a7a58", "e4d8b0", "fff8dc", scale=2.4, stroke=(.5, 3, 3), edge=.6), boya("muhur", "56090f", "a81c22", "f2705c", scale=2.4, edge=.8)
c = Resim("silindir", (-1.35, 1.35), (.3, 1.12), r=.4)
for s in (-1, 1): [c.oval(s * .085, z, .02, .02, "f0c050") for z in (1.0, .9, .8, .7, .6)]; [c.oval(s * .085 - .005, z + .005, .008, .008, "fff0b0") for z in (1.0, .9, .8, .7, .6)]; c.line([(s * .15, 1.1), (s * .16, .3)], .012, "c89632", .9); c.star(s * .3, .92, .04, "c89632", 4, .4)
c.line([(-1.35, .38), (1.35, .38)], .016, "c89632", .8); c.line([(-1.35, .35), (1.35, .35)], .007, "c89632", .8); isle(SETRE, c, .3)
P.append(yumusat(bind(kumas([(.36, .3), (.35, .44), (.33, .58), (.32, .72), (.34, .88), (.31, 1.0), (.2, 1.1)], SETRE, 18, 6, .06, .01, .82), etek(.62, .3))))
b(put(lathe([(.33, 0), (.3, .02)], IC, 12, 0), (0, 0, .33), (0, 0, 0), (1, .82, 1)), "kalca"); b(put(lathe([(.15, 0), (.145, .1), (.125, .1), (.11, .02), (.01, .02)], YAKA, 10, 0), (0, 0, 1.08)), "gogus"); b(put(lathe([(.11, 0), (.01, .012)], IC, 9, 0), (0, 0, 1.11)), "gogus")
b(put(block((.09, .03, .06), MUHUR, .002, 0, .012), (0, -.15, 1.13)), "gogus"); b(boru([(V(0, -.16, 1.11), .03), (V(.01, -.28, .98), .04), (V(0, -.3, .86), .006)], MUHUR, 4, .4), "gogus")
b(boru([(V(-.3, .02, 1.05), .02), (V(-.14, .02, 1.14), .022), (V(0, .02, 1.17), .024), (V(.14, .02, 1.14), .022), (V(.3, .02, 1.05), .02)], TAHTA, 5), "gogus"); b(boru([(V(0, .02, 1.17), .011), (V(0, .02, 1.36), .011), (V(.04, .02, 1.42), .011), (V(.08, .02, 1.38), .011), (V(.07, .02, 1.33), .011)], PIRINC, 5), "gogus") # askı: başın yerinde çengel
kollar(SETRE, ELD, .84, YAKA)
for o in (put(lathe([(.2, 0), (.215, .03), (.25, .13), (.2, .17), (.04, .18)], SETRE, 12, .004), (0, 0, 0)), put(block((.27, .14, .02), IC, .002, 0, .008), (0, -.235, .0), (.25, 0, 0)), put(lathe([(.045, 0), (.04, .02), (.015, .025)], PIRINC, 8, 0), (0, -.215, .075), (math.pi / 2 - .2, 0, 0)), put(ring(.211, .012, PIRINC, 12, 4), (0, 0, .025))): b(put(o, (0, 0, 1.5), (.06, 0, 0)), "sapka") # havada duran kep
b(put(lathe([(.045, 0), (.05, .02), (.02, .04), (.018, .1), (.035, .13), (.02, .155)], TAHTA, 8, 0), (-.36, -.47, .7)), "tutsag"); b(put(lathe([(.047, 0), (.047, .015)], MUHUR, 8, 0), (-.36, -.47, .69)), "tutsag")
b(put(block((.26, .2, .03), SETRE, .002, 0, 0), (.34, -.54, .79), (.25, 0, 0)), "tutsol"); b(put(block((.23, .18, .025), KAGIT, .001, 0, 0), (.34, -.543, .81), (.25, 0, 0)), "tutsol"); [b(put(block((.15 - k * .03, .008, .004), IC, 0, 0, 0), (.33 - k * .012, -.6 + k * .035, .81 + k * .009), (.25, 0, 0)), "tutsol") for k in range(4)]
bitir()

# ---------- Pişir: kapaklar ve gövdeler tek atlasta, yüz iki kat yer alır
tum = [o for v in KISI.values() for o in v]; yuzler = [f for f in YUZ.values() if f]
pisir8(tum + yuzler, "yol_kisi", yuzler, 2.1)
govdeler = {}
for ad, v in KISI.items(): govdeler[ad] = join([*v, *([YUZ[ad]] if YUZ[ad] else []), *ISIK[ad]], ad); govdeler[ad].name = govdeler[ad].data.name = ad
print("üçgen:", {a: sum(len(p.vertices) - 2 for p in o.data.polygons) for a, o in govdeler.items()})

# ================= Klipler
def dur(t, sol=HL, sag=HR, bak=.3, egil=0.0, k=1.0, turn=1):
    """Ortak duruş: nefes, ağırlık değiştirme, çevreye bakış, göz kırpma."""
    s = wave(t); look = key(t, (0, 0), (.12, bak), (.36, bak), (.5, -bak), (.78, -bak), (.95, 0))
    p = {"kalca.p": (.016 * k * wave(t, 1, .1), 0, -.006 + .006 * wave(t, 2)), "kalca": (0, .018 * k * s, 0), "gogus": (egil + .02 * wave(t, 2, -.05), -.014 * k * s, .05 * look), "kafa": (-egil * .5 + .02 * wave(t, 2), .05 * look, look), "kapak.p": kirp(t, .1, .47, .52, .86, sure=.03),
        "etek_on": (.025 * wave(t), 0, 0), "etek_ark": (.03 * wave(t, 1, -.1), 0, 0), "sallan": (.08 * wave(t, 2, .2), .06 * wave(t, 1, .1), 0), "sac": (.04 * wave(t, 1, -.2), .05 * wave(t, 1, .1), 0), "sapka": (.01 * wave(t, 2, .1), 0, 0)}
    uzan(p, "sol", arti(sol, (0, 0, .01 * wave(t, 2, -.1)))); uzan(p, "sag", arti(sag, (0, 0, .01 * wave(t, 2, -.1)))); return p
def konus(sol, sag, el="sag", ac=(-.12, -.06, .2), egil=0.0, bas_=.12, **kw):
    """Söz söylerken: serbest eliyle anlatır, başıyla onaylar."""
    def f(t):
        v = key(t, (0, 0), (.16, 1), (.8, 1), (1, 0)); p = dur(0, sol, sag, 0, egil); p["kapak.p"] = kirp(t, .22, .6, sure=.05)
        p["gogus"] = (egil + .06 * v + .03 * wave(t, 2) * v, 0, .08 * v * wave(t, 1)); p["kafa"] = (-egil * .5 + bas_ * (darbe(t, .18, .32) + .7 * darbe(t, .46, .6) + .5 * darbe(t, .66, .78)), .06 * v * wave(t, 1, .1), .1 * v * wave(t, 1)); p["kalca"] = (.03 * v, 0, 0)
        ev = {"sol": sol, "sag": sag}; h = arti(ev[el], arti((0, 0, 0), ac, v)); h = arti(h, (.05 * wave(t, 2.0), -.03 * abs(wave(t, 2.0)), .045 * wave(t, 3.0)), v)
        uzan(p, el, h, (-.25 * v, 0, .2 * v * wave(t, 2)), kutup=((-.7 if el == "sag" else .7), .2, -.4)); p["sallan"] = (.2 * wave(t, 2) * v, 0, 0); p["sac"] = (.1 * wave(t, 2) * v, 0, 0); return p
    return f
def is_idris(t):
    """Kepçeyi tasa daldırır, tadar, biraz düşünür, onaylar; tası göğsüne çeker (soğumasın)."""
    tas = arti((.3, -.46, .82), (-.06, 0, .02), key(t, (0, 0), (.1, 1), (.9, 1), (1, 0))); dal = (.02, -.4, .74); agiz = (-.12, -.36, .92)
    p = dur(t, tas, HR, .05); h = yol(t, (0, HR), (.1, (-.05, -.42, .95)), (.17, dal), (.24, arti(dal, (.05, -.03, 0))), (.31, arti(dal, (-.03, .02, .01))), (.42, agiz), (.56, agiz), (.68, arti(HR, (.08, 0, .1))), (.8, HR), (1, HR))
    egik = key(t, (.05, 0), (.15, 1.25), (.33, 1.25), (.42, .35), (.56, .35), (.68, 0)); uzan(p, "sag", h, (egik * .5, .3 * egik, .5 * egik)); tat = darbe(t, .4, .58)
    p["kafa"] = (.22 * darbe(t, .08, .36) + .1 * tat + .12 * (darbe(t, .64, .72) + darbe(t, .73, .8)), 0, .2 * key(t, (.1, 0), (.2, 1), (.34, 1), (.42, 0))); p["kapak.p"] = (0, -.05 * key(t, (.42, 0), (.46, 1), (.6, 1), (.64, 0)), 0); p["gogus"] = (.08 * darbe(t, .08, .38), 0, .12 * key(t, (.08, 0), (.2, 1), (.34, 1), (.45, 0))); return p
def is_sabiha(t):
    """Sepetten bir mantar seçer, yünü aralayıp kulağına tutar, dinler, güler, geri koyar."""
    kulak = (-.3, -.12, 1.36); sepet = (.24, -.46, .84); v = key(t, (.2, 0), (.36, 1), (.7, 1), (.86, 0)); p = dur(t, arti(HL, (-.06, 0, .06)), HR, .06)
    uzan(p, "sag", yol(t, (0, HR), (.12, sepet), (.2, sepet), (.38, kulak), (.7, kulak), (.86, sepet), (.92, sepet), (1, HR)), (0, 0, .4 * v), kutup=(-.8, .1, -.2)); p["tutsag.s"] = 1.0
    p["kafa"] = (.16 * (1 - v) * key(t, (0, 0), (.1, 1), (.9, 1), (1, 0)), -.26 * v, -.12 * v + .22 * key(t, (0, 0), (.1, 1), (.2, 1), (.32, 0))); p["kapak.p"] = (0, -.05 * key(t, (.42, 0), (.46, 1), (.62, 1), (.66, 0)), 0); p["gogus"] = (.05, -.05 * v, .04 * wave(t, 3) * darbe(t, .6, .74)); return p
def is_zehra(t):
    """Lambayı kaldırır, camını dört kez siler, ışığa bakar, dudağıyla sayar."""
    e = key(t, (0, 0), (.12, 1), (.86, 1), (1, 0)); L_ = arti(HL, (-.2, -.02, .34), e); p = dur(t, L_, HR, .05); w = key(t, (.12, 0), (.18, 1), (.58, 1), (.64, 0))
    c_ = V(*L_) + V(-.06, -.04, -.16); uzan(p, "sol", L_); uzan(p, "sag", yol(t, (0, HR), (.16, tuple(c_)), (.58, tuple(c_)), (.7, HR), (1, HR)) if w == 0 else tuple(c_ + V(-.03 + .03 * wave(t, 9), -.03, .05 * wave(t, 6))) if w >= 1 else arti(HR, tuple(c_ - V(*HR)), w), (0, 0, .4 * w))
    p["kafa"] = (.05 * e + .05 * darbe(t, .66, .71) + .05 * darbe(t, .72, .77) + .05 * darbe(t, .78, .83), .05 * e, .22 * e); p["tutsol"] = (.1 * wave(t, 4) * e, 0, 0); return p
def is_cemal(t):
    """Anahtarı avucuna üç kez vurur, omzuna atar, gülerek bakınır."""
    e = key(t, (0, 0), (.1, 1), (.88, 1), (1, 0)); avuc = (.06, -.44, .84); p = dur(t, arti(HL, (-.2, -.03, .04), e), HR, .12); d = sum(darbe(t, a, a + .14) for a in (.12, .27, .42)); o = key(t, (.56, 0), (.68, 1), (.84, 1), (.95, 0))
    uzan(p, "sag", arti(arti(HR, (.1, 0, .05), e * (1 - o)), (.1, .22, .34), o), (-.5 * o - .2 * d, .75 * e * (1 - o) + .5 * d, 0), kutup=(-.8, .1, -.4)); p["kafa"] = (.1 * (1 - o) * e - .06 * o, .08 * o * wave(t, 4), -.15 * (1 - o) * e + .3 * o * wave(t, 1, .2)); p["gogus"] = (.04 * d, 0, .05 * d); p["tutsol"] = (0, 0, 0); return p
def is_nazli(t):
    """Küreğe yaslanır, dalga varmış gibi salınır; bir ara şapkasının suyunu silkeler."""
    p = dur(t, HL, HR, .12); r = .05 * wave(t, 2); p["kok"] = (0, 0, 0); p["kalca"] = (0, r, 0); p["gogus"] = (.05, -r * 1.3, 0); v = key(t, (.42, 0), (.54, 1), (.72, 1), (.84, 0))
    uzan(p, "sag", arti(HR, (0, 0, .1)), (0, -r * .5, 0)); uzan(p, "sol", yol(t, (0, HL), (.42, HL), (.54, (.33, -.16, 1.56)), (.72, (.33, -.16, 1.56)), (.84, HL), (1, HL)), kutup=(.8, .1, -.2)); p["sapka"] = (0, .12 * v * wave(t, 9), 0); p["kafa"] = (.1 * v + .04, -r, .2 * wave(t, 1) * (1 - v)); return p
def is_yusuf(t):
    """Kürek savurur gibi yapar, yarıda durur, elini göğsündeki resme koyar."""
    a = key(t, (0, 0), (.14, 1), (.28, .2), (.4, 0)); v = key(t, (.46, 0), (.6, 1), (.84, 1), (.96, 0)); p = dur(t, HL, HR, .04, .12); uzan(p, "sag", arti(HR, (.12, -.12, -.16), a), (.5 * a, 0, .3 * a)); uzan(p, "sol", arti(arti(HL, (-.3, -.08, -.2), a), (-.3, -.06, .14), v), kutup=(.8, .1, -.4))
    p["gogus"] = (.12 + .22 * a + .04 * v, 0, .12 * a); p["kafa"] = (.0 + .1 * a + .22 * v, 0, .05 * v); p["kapak.p"] = (0, 0, 0); return p
def is_elif(t):
    """Pulu yalar, yüzünü buruşturur, topuklarında yükselir; iki kere sek sek zıplar."""
    dil = (-.09, -.36, 1.2); v = key(t, (.06, 0), (.16, 1), (.3, 1), (.4, 0)); p = dur(t, arti(HL, (.06, .06, -.06)), HR, .15); z = max(0, wave(t, 4, -.25)) if .5 < t < 1.0 else 0; z = abs(math.sin((t - .5) * math.tau * 2)) if .5 < t < 1 else 0
    uzan(p, "sag", yol(t, (0, HR), (.16, dil), (.3, dil), (.42, HR), (1, HR)), (-.3 * v, 0, 0), kutup=(-.8, .1, -.2)); p["kok.p"] = (0, 0, .13 * z); p["kafa"] = (-.12 * v + .1 * darbe(t, .3, .42) - .05 * z, .14 * wave(t, 6) * darbe(t, .3, .42) + .08 * wave(t, 2), 0); p["kapak.p"] = (0, -.05 * key(t, (.29, 0), (.32, 1), (.38, 1), (.41, 0)), 0)
    p["sapka"] = (.1 * z, .05 * wave(t, 4), 0); p["etek_on"] = (-.25 * z, 0, 0); p["etek_ark"] = (.25 * z, 0, 0); p["sac"] = (.4 * z, 0, 0); return p
def is_memur(t):
    """Damgalar: üç kez, kusursuz aralıkla. Kep bir an geç kalır."""
    d = [darbe(t, a, a + .16) for a in (.1, .3, .5)]; k = sum(d); defter = (.17, -.5, .92); p = dur(t, arti(HL, (-.14, 0, .04)), HR, 0); e = key(t, (0, 0), (.1, 1), (.68, 1), (.8, 0)); uzan(p, "sag", arti(HR, tuple(V(*defter) + V(0, 0, .1) - V(*HR)), e) if k < .5 else arti(defter, (0, 0, .1 * (1 - k) * 2)), kutup=(-.8, .1, -.3))
    p["kafa"] = (.12 * e, 0, .1 * e); p["sapka.p"] = (0, 0, .02 * wave(t, 2) + .02 * k); p["tutsol"] = (.05 * k, 0, 0); return p
def bos_kafa(f): # memurun başı yoktur; kep havada ağır ağır iner çıkar
    def g(t): p = f(t); p["sapka.p"] = arti(p.get("sapka.p", (0, 0, 0)), (0, 0, .015 * wave(t, 1))); return p
    return g
D = {"idris": (dict(sol=(.3, -.46, .82), bak=.28), dict(sol=(.3, -.46, .82), sag=HR, ac=(-.1, -.1, .22)), is_idris, 5.0), "sabiha": (dict(bak=.24, k=1.2), dict(sol=HL, sag=HR, ac=(.05, -.1, .24), bas_=.1), is_sabiha, 5.4), "zehra": (dict(bak=.2, k=.7), dict(sol=HL, sag=HR, ac=(.02, -.06, .26)), is_zehra, 5.0),
    "cemal": (dict(bak=.35, k=1.3), dict(sol=HL, sag=HR, el="sol", ac=(.1, -.08, .28), bas_=.16), is_cemal, 4.6), "nazli": (dict(sag=arti(HR, (0, 0, .1)), bak=.3, k=1.8), dict(sol=HL, sag=arti(HR, (0, 0, .1)), el="sol", ac=(.1, -.06, .24)), is_nazli, 5.4), "yusuf": (dict(bak=.12, egil=.12, k=.7), dict(sol=HL, sag=HR, el="sol", ac=(.02, -.06, .1), egil=.12, bas_=.08), is_yusuf, 5.6),
    "elif": (dict(bak=.4, k=2.0), dict(sol=HL, sag=HR, el="sol", ac=(.12, .02, .34), bas_=.18), is_elif, 4.4), "memur": (dict(bak=.0, k=.2), dict(sol=HL, sag=HR, ac=(.0, -.05, .16), bas_=.0), is_memur, 4.0)}
for ad, (i, s, w, sure) in D.items():
    y = bos_kafa if ad == "memur" else (lambda f: bas(f, -.08))
    clip(arm, ad + "_idle", 3.6, y(lambda t, i=i: dur(t, **i))); clip(arm, ad + "_talk", 1.7, y(konus(**s))); clip(arm, ad + "_work", sure, y(w))

# ---------- Dışa aktar: iskelet + sekiz gövde
for o in govdeler.values():
    o.parent = arm; m = o.modifiers.new("iskelet", 'ARMATURE'); m.object = arm; assert all(v.groups for v in o.data.vertices), o.name
top = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in govdeler.values()); assert top <= 26000, top
for o in bpy.context.scene.objects: o.select_set(o == arm or o in govdeler.values())
bpy.context.scene.render.fps = iskelet.FPS
bpy.ops.export_scene.gltf(filepath=str(ROOT / "assets/models/MDL_103.glb"), export_format='GLB', export_yup=True, use_selection=True, export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_optimize_animation_size=True, export_skins=True, export_influence_nb=4, export_tangents=True, export_vertex_color='NONE', export_attributes=False)
print(f"MDL_103: {len(arm.pose.bones)} kemik, {top} üçgen, {len(arm.animation_data.nla_tracks)} klip")
