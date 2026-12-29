#!/usr/bin/env python3
"""Son ekranının boyanmış sayfaları: python3 tools/arayuz/son_resim.py [ad ...]  ->  assets/arayuz/son_*.webp (1024x576)
Oyunun kendi modelleriyle küçük sahneler kurulur (bpy), ışığı elle verilir, sonra resim fırçayla yeniden boyanır: renk öbekleri, fırça izi, koyu kontur,
kâğıt damarı, yanık kenar. Alt dörtte bir koyudur: yazı orada durur. Yazılı hiçbir şey yoktur; kâğıttaki ve kapıdaki yazıyı oyun iki dilde basar
(ui/ending_screen.gd PRINTS). Kahraman hiçbir sayfada görünmez: beş kahramanın da kendi hikâyesidir; koli ve ışık onun yerine durur."""
import math, pathlib, random, sys
import bpy
import numpy as np
from mathutils import Euler, Matrix, Vector
from PIL import Image
K = pathlib.Path(__file__).resolve().parents[2]; sys.path.insert(0, str(K / "tools/arayuz"))
from boya import blur, noise, step
W, H = 1024, 576
KIT = {"saat": ("MDL_091", "pirinc"), "sehir": ("MDL_090", "sehir"), "koy": ("MDL_031", "kasaba"), "kisi": ("MDL_103", "yol_kisi"), "mudur": ("MDL_102", "mudur"), "konak": ("MDL_104", "konak")}
V = Vector; R = random.Random(7)
_mat = {}


def temiz():
    bpy.ops.wm.read_factory_settings(use_empty=True); _mat.clear(); R.seed(7)
    sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = int(__import__("os").environ.get("ORNEK", 28)); sc.cycles.use_denoising = True; sc.render.resolution_x, sc.render.resolution_y = W, H
    sc.view_settings.view_transform = "Standard"; sc.cycles.max_bounces = 4; sc.cycles.sample_clamp_indirect = 3


def boya(ad, isi=.10):
    """Takımın boyalı malzemesi: kendi dokusu, çok az kendi ışığı."""
    if ad not in _mat:
        m = _mat[ad] = bpy.data.materials.new("t_" + ad); m.use_nodes = True; n = m.node_tree; b = n.nodes["Principled BSDF"]
        t = n.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(str(K / f"assets/textures/{ad}_renk.jpg"), check_existing=True)
        n.links.new(t.outputs[0], b.inputs["Base Color"]); n.links.new(t.outputs[0], b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = isi; b.inputs["Roughness"].default_value = .75
    return _mat[ad]


def renk(h, parla=0.0, puru=.8, alfa=1.0):
    k = (h, parla, puru, alfa)
    if k not in _mat:
        c = [(int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)] + [1]
        m = _mat[k] = bpy.data.materials.new("r_" + h); m.use_nodes = True; n = m.node_tree; b = n.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = puru; b.inputs["Alpha"].default_value = alfa
        if parla: b.inputs["Emission Color"].default_value = c; b.inputs["Emission Strength"].default_value = parla
        q = n.nodes.new("ShaderNodeTexNoise"); q.inputs["Scale"].default_value = 6; q.inputs["Detail"].default_value = 6; r = n.nodes.new("ShaderNodeMixRGB"); r.blend_type = "MULTIPLY"; r.inputs[0].default_value = .75; r.inputs[1].default_value = c
        g = n.nodes.new("ShaderNodeValToRGB"); g.color_ramp.elements[0].position = .3; g.color_ramp.elements[0].color = (.35, .3, .4, 1); g.color_ramp.elements[1].position = .7; n.links.new(q.outputs[0], g.inputs[0]); n.links.new(g.outputs[0], r.inputs[2]); n.links.new(r.outputs[0], b.inputs["Base Color"])
    return _mat[k]


_kit = {}
def ac(kit):
    glb, doku = KIT[kit]; once = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=str(K / f"assets/models/{glb}.glb")); out = {}
    for o in [o for o in bpy.data.objects if o not in once]:
        if o.name.startswith("Icosphere"): bpy.data.objects.remove(o); continue
        out[o.name.split(".")[0]] = o; o.hide_render = True
        if o.type == "MESH":
            for s in o.material_slots:
                if s.material and s.material.name.startswith("boya"): s.material = boya(doku)
    return out


def koy(kit, parca, yer, don=0, boy=1.0, egim=(0, 0)):
    if kit not in _kit: _kit[kit] = ac(kit)
    o = _kit[kit][parca].copy(); bpy.context.scene.collection.objects.link(o); o.hide_render = False; o.parent = None
    o.matrix_world = Matrix.Translation(V(yer)) @ Euler((egim[0], egim[1], math.radians(don))).to_matrix().to_4x4() @ Matrix.Scale(boy, 4); return o


def kisi(kit, parca, klip, an, yer, don=0, boy=1.0):
    """İskeletli kişi: klibin `an` payındaki duruşu."""
    g = ac(kit); arm = g["iskelet"]; o = g[parca]; o.hide_render = False
    for t in list(arm.animation_data.nla_tracks): t.mute = True
    act = next((x for x in bpy.data.actions if x.name.split("_isk")[0].split(".")[0] == klip), bpy.data.actions[0]); arm.animation_data.action = act; arm.animation_data.action_slot = act.slots[0]
    a, b = act.frame_range; bpy.context.scene.frame_set(round(a + (b - a) * an)); arm.location = V(yer); arm.rotation_mode = "XYZ"; arm.rotation_euler = (0, 0, math.radians(don)); arm.scale = (boy,) * 3; return arm


def kutu(yer, boyut, mat, don=(0, 0, 0), pah=.02):
    bpy.ops.mesh.primitive_cube_add(size=1, location=yer, rotation=don); o = bpy.context.object; o.scale = boyut; bpy.ops.object.transform_apply(location=False, rotation=False)
    m = o.modifiers.new("p", "BEVEL"); m.width = pah; m.segments = 2; o.data.materials.append(mat); return o


def isik(yer, h, guc, r=.15):
    l = bpy.data.lights.new("l", "POINT"); l.energy = guc; l.color = [(int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)]; l.shadow_soft_size = r; o = bpy.data.objects.new("l", l); o.location = yer; bpy.context.scene.collection.objects.link(o)


def gunes(aci, h, guc, r=.03):
    l = bpy.data.lights.new("s", "SUN"); l.energy = guc; l.angle = r; l.color = [(int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)]; o = bpy.data.objects.new("s", l); o.rotation_euler = [math.radians(x) for x in aci]; bpy.context.scene.collection.objects.link(o)


def gok(h, guc=1.0):
    w = bpy.data.worlds.new("w"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = [(int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)] + [1]; w.node_tree.nodes["Background"].inputs[1].default_value = guc; bpy.context.scene.world = w


def bak(goz, hedef, mm=35):
    c = bpy.data.cameras.new("c"); c.lens = mm; c.clip_end = 900; o = bpy.data.objects.new("c", c); o.location = goz; o.rotation_euler = (V(hedef) - V(goz)).to_track_quat("-Z", "Y").to_euler(); bpy.context.scene.collection.objects.link(o); bpy.context.scene.camera = o


def koli(yer, don=0, boy=1.0, sizar=0.0):
    """Koli: kahverengi kutu, çapraz ip, mum mühür; ipin arasından ışık sızar."""
    x, y, z = yer; s = boy; a = (0, 0, math.radians(don)); M = Matrix.Rotation(a[2], 3, "Z"); at = lambda p: V(yer) + M @ V(p) * s
    kutu(at((0, 0, .19)), (.62 * s, .46 * s, .36 * s), renk("b07c46"), a, .03 * s); kutu(at((0, 0, .335)), (.65 * s, .49 * s, .09 * s), renk("c08c54"), a, .02 * s)
    if sizar:
        kutu(at((0, 0, .283)), (.638 * s, .478 * s, .012 * s), renk("ffc860", 9 * sizar), a, .001); isik(at((0, -.45, .35)), "ffb850", 9 * sizar * s * s, .2)
    for b in ((.045, .50, .40), (.66, .045, .40)): kutu(at((0, 0, .195)), (b[0] * s, b[1] * s, b[2] * s), renk("e0c48c"), a, .01)
    for q in (-1, 1): kutu(at((q * .09, 0, .40)), (.16 * s, .035 * s, .05 * s), renk("e0c48c"), (0, q * .5, a[2] + q * .5), .01)
    kutu(at((.17, -.12, .384)), (.09 * s, .09 * s, .02 * s), renk("8a2018"), (0, 0, .7), .01)


def zarf(yer, don=0, boy=1.0):
    a = (0, 0, math.radians(don)); kutu(yer, (.50 * boy, .34 * boy, .02), renk("0a080c"), a, .004); kutu(V(yer) + V((0, 0, .012)), (.43 * boy, .27 * boy, .012), renk("f0e8d4"), a, .003)


def fener(yer, boy=1.0, guc=40):
    x, y, z = yer; b = renk("b8862e", 0, .4); t = renk("3a2810")
    for k in (0, .34): kutu((x, y, z + k * boy + .02), (.20 * boy, .20 * boy, .035 * boy), b, (0, 0, 0), .01)
    kutu((x, y, z + .42 * boy), (.12 * boy, .12 * boy, .10 * boy), b, (0, 0, .785), .03)
    for p in (-1, 1):
        for q in (-1, 1): kutu((x + p * .085 * boy, y + q * .085 * boy, z + .19 * boy), (.016 * boy, .016 * boy, .34 * boy), t)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.055 * boy, location=(x, y, z + .17 * boy)); o = bpy.context.object; o.scale = (.8, .8, 1.0); o.data.materials.append(renk("ffb040", 2.6))
    for v in o.data.vertices: # Alev: altı yuvarlak, ucu ince.
        if v.co.z > 0: k = v.co.z / (.055 * boy); v.co.x *= 1 - .75 * k; v.co.y *= 1 - .75 * k; v.co.z *= 2.4
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.024 * boy, location=(x, y - .035 * boy, z + .16 * boy)); o = bpy.context.object; o.scale.z = 1.8; o.data.materials.append(renk("fff0b0", 5))
    bpy.ops.mesh.primitive_torus_add(major_radius=.09 * boy, minor_radius=.012 * boy, location=(x, y, z + .55 * boy), rotation=(1.57, 0, 0)); bpy.context.object.data.materials.append(b)
    isik((x, y - .22 * boy, z + .22 * boy), "ffb040", guc, .08)


def masa(yer, don=0):
    x, y, z = yer; o = renk("6a3a20"); k = renk("4a2616"); p = renk("c08a34", 0, .4)
    kutu((x, y, z + .90), (2.0, 1.0, .10), o); kutu((x, y - .505, z + .90), (2.02, .03, .06), p); kutu((x, y, z + .956), (1.6, .66, .012), renk("26324a"))
    for q in (-1, 1):
        kutu((x + q * .72, y, z + .43), (.44, .85, .86), k)
        for r in (.2, .45, .7): kutu((x + q * .72, y - .44, z + r), (.37, .04, .20), o); kutu((x + q * .72, y - .47, z + r), (.10, .03, .04), p)


def kapi(yer, aralik=0.0, kagit=None):
    """Kemerin gözündeki çift kanat. aralik: derece."""
    koy("saat", "kemer", yer)
    x, y, z = yer; o = [renk("6e3c22"), renk("562c1a")]; p = renk("b8842e", 0, .4)
    for q in (-1, 1):
        M = Matrix.Translation((x + q * 1.45, y, z)) @ Matrix.Rotation(math.radians(q * aralik), 4, "Z"); w = 1.43
        def ek(c, b, m, e=0): kutu(M @ V((-q * c[0], c[1], c[2])), b, m, (0, e, math.radians(q * aralik)), .012)
        for n in range(4): ek((w * (n + .5) / 4, 0, 1.45), (w / 4 - .015, .10, 2.88), o[n % 2])
        for h in (.45, 2.4): ek((w / 2, -.06, h), (w, .04, .13), p)
        if q > 0: ek((w - .16, -.10, 1.32), (.22, .05, .05), p); ek((w - .16, -.07, 1.28), (.10, .03, .30), p)


def zemin(kit, x0, x1, y0, y1, z=0.0, eksik=0.0, ad="zemin"):
    for x in range(x0, x1):
        for y in range(y0, y1):
            if R.random() >= eksik: koy(kit, f"{ad}_{(y % 4) * 4 + x % 4}", (x * 2, y * 2, z))


# ================= Sayfalar
def oda(acik=0, dis="ffb860"):
    """Müdür'ün odası: kapı, masa, çan, kendi saati; kadranın üstünde."""
    zemin("saat", -4, 5, -3, 3, ad="zemin"); kapi((0, 3.2, 0), acik); koy("saat", "regulator", (3.3, 2.6, 0), -14); koy("saat", "can_buyuk", (-3.9, 2.4, 0), 14, .95)
    koy("saat", "kule_0", (-24, 34, -9), 10); koy("saat", "kule_1", (4, 44, -10)); koy("saat", "kule_2", (26, 36, -9), -8)
    if acik: isik((0, 5.0, 1.8), dis, 700, .8); kutu((0, 6.2, 1.8), (6, .1, 6), renk(dis, .95))


def son_teklif():
    gok("2a2850", .55); oda(); kisi("mudur", "canavar", "wait", .5, (0.35, .2, 0), 8); koli((-1.05, -1.75, .0), 22, 1.25, .8)
    m = renk("5a6480", 0, .3); kutu((1.75, -1.0, .06), (2.6, .13, .05), m, (0, 0, .55)); kutu((2.75, -.38, .06), (.50, .36, .05), m, (0, 0, .55 + .785)); kutu((.75, -1.62, .08), (.34, .34, .06), renk("b8842e", 0, .4), (0, 0, .55))
    gunes((50, 0, -30), "8aa0e0", 1.3); isik((-1.4, -2.6, 1.3), "ffb050", 95, .2); isik((2.6, 1.6, 2.4), "ffb050", 60, .2); bak((-.55, -5.6, 1.75), (.12, .3, .82), 40)

def son_kagit():
    gok("2a2850", .5); oda(); kutu((0, 3.05, 1.62), (1.0, .02, .62), renk("f0e4c4", .04), (0, -.05, 0), .004)
    for q in (-1, 1): kutu((q * .42, 3.02, 1.86 - q * .02), (.035, .05, .035), renk("a8a8b0", 0, .3))
    fener((-1.05, 2.2, .98), 1.0, 60); kutu((-1.05, 2.3, .48), (.5, .5, .95), renk("5a3420")); gunes((40, 0, 20), "8aa0e0", .9); isik((.6, 1.0, 2.6), "ffc070", 36, .3); bak((0, -.15, 1.55), (0, 3.2, 1.38), 33)

def yol(dogu=False):
    """Kopuk adalardan geçen yol, uçta köyün ışıkları, arkada saat kulesi."""
    for n in range(9):
        x = -1.2 + 2.6 * math.sin(n * .75); koy("koy", f"zemin_{(n * 5) % 16}", (x, n * 2.25, -.12 * n % .3), R.randint(-14, 14)); koy("koy", f"zemin_{(n * 7 + 3) % 16}", (x + 2.1, n * 2.25 + .3, -.2), R.randint(-14, 14))
        if n in (2, 5): koy("koy", "fener", (x - .9, n * 2.25, .1), 20); isik((x - .7, n * 2.25 - .4, 2.6), "ffb050", 60)
    for i, (x, y, z, e, d) in enumerate(((-7, 25, -1, "ev_0", 20), (.5, 27, -.5, "ev_1", -6), (7.5, 24.5, -1.2, "ev_2", -24))):
        for a in range(-1, 2):
            for b in range(-1, 2): koy("koy", f"zemin_{(a * 3 + b + i * 5) % 16}", (x + a * 2, y + b * 2, z), 0)
        koy("koy", e, (x, y + .4, z), d); isik((x - .4, y - 3.0, z + 2.6), "ffb050", 220)
    koy("koy", "agac", (-4.6, 7.5, -.4), 30, 1.1); koy("koy", "cit", (3.6, 4.4, 0), 70)

def son_yol():
    gok("20264c", .7); yol(); koli((1.25, 1.2, .12), 24, 1.6, .9); koy("koy", "zemin_3", (-1.6, -2.2, .30)); koy("koy", "zemin_6", (.6, -2.3, -.05))
    for k, x in enumerate((-34, -14, 13, 36)): koy("koy", f"kule_{k % 3}", (x, 70 + k * 5, -16), 0, 1.6)
    gunes((58, 0, 25), "9ab0f0", 1.5); isik((-2.6, -3.6, 1.6), "ffb050", 55, .2); bak((-.9, -7.6, 2.5), (-.1, 6, 2.05), 32)

def son_imza():
    gok("2c2a52", .55); oda(62, "b88a68"); kisi("mudur", "canavar", "receive", .32, (.05, .0, 0), 0); fener((-1.5, -.6, 0), 1.25, 60); gunes((50, 0, -30), "8aa0e0", 1.0); isik((.1, -1.5, 1.35), "ffc060", 34, .2); isik((1.8, -2.0, 2.4), "ffc890", 40, .3); bak((-.9, -4.0, 1.7), (.05, .2, 1.02), 42)

def son_geri():
    gok("2c2a52", .5); oda(75, "b89a80"); kisi("mudur", "canavar", "idle", .3, (.95, 1.0, 0), 174); masa((-.55, -1.7, 0)); koli((-1.0, -1.75, .96), 14, .95, .9); zarf((-.05, -1.7, .98), -16, 1.0)
    gunes((50, 0, -25), "8aa0e0", 1.1); isik((-1.9, -3.0, 2.2), "ffb860", 60, .2); isik((1.6, -.9, 2.6), "b0c0ff", 40, .3); bak((-.55, -5.2, 2.15), (.15, .4, 1.38), 37)

def sehir(z=0.0):
    for i, x in enumerate((-9.5, -5.2, 5.2, 9.5)): koy("sehir", f"ev_cephe_{i % 2}", (x, 9 + (abs(x) < 6) * 4, z), (-14 if x > 0 else 14), 1.3)
    zemin("sehir", -3, 4, 0, 8, z - .02, .04)

def son_dogu():
    gok("3a3a66", .8); zemin("saat", -3, 3, -1, 2, ad="zemin", eksik=.1); koli((-1.2, -.6, .05), 20, 1.0, .8); koy("saat", "fener", (-2.7, 1.1, 0), 20); isik((-2.4, .5, 2.5), "ffb050", 60)
    for k, (x, y, s) in enumerate(((-30, 60, 1.3), (-12, 74, 1.5), (9, 62, 1.1), (30, 80, 1.4), (52, 70, 1.2))): koy("sehir", f"kule_{k % 3}", (x, y, -20), 0, s)
    for k in range(9): koy("koy", f"zemin_{k}", (R.uniform(-16, 18), R.uniform(9, 40), R.uniform(-5, -1.5)), R.randint(0, 90), R.uniform(1, 2.4))
    gunes((72, 0, 112), "ffc8a0", 1.6); isik((-1.9, -2.4, 1.6), "ffb860", 30, .2); bak((-.6, -5.4, 2.1), (1.6, 8, 1.75), 30)

def son_secim():
    gok("241f40", .45); oda(); masa((0, -.2, 0)); koli((0, -.25, .965), 0, 1.25, 1.5); zarf((-.62, -.42, .98), 14, .9); fener((.72, -.05, .965), .8, 22)
    kisi("kisi", "elif", "idle", .3, (1.72, .95, 0), -30, 1.0); isik((1.5, -.4, 1.6), "ffd890", 16, .2); kutu((-1.75, 1.35, .5), (.62, .56, .08), renk("5a3420")); kutu((-1.75, 1.62, 1.1), (.62, .07, 1.15), renk("4a2616"))
    gunes((50, 0, -30), "8aa0e0", .8); isik((0, -1.6, 2.1), "ffc868", 30, .3); bak((0, -3.9, 1.85), (0, .3, 1.13), 38)

def son_fener():
    gok("2a2040", .45); oda(); kisi("mudur", "canavar", "stay", .5, (0, .3, 0), 0); isik((.0, -.75, 1.15), "ffb848", 60, .1); isik((-.6, -1.6, .9), "ffc060", 26, .3); gunes((50, 0, -30), "8aa0e0", .7)
    koli((-1.15, -.35, 0), 30, 1.1); kutu((.95, -.75, .03), (.44, .30, .012), renk("f4ead0", .05), (0, 0, -.3)); bak((-.12, -3.75, 1.72), (.02, .2, 1.20), 38)

def son_safak():
    gok("e8a878", .75); sehir()
    for k, (x, y, s) in enumerate(((-34, 62, 1.2), (34, 66, 1.3), (-13, 82, 1.5), (52, 80, 1.3))): koy("sehir", f"kule_{k % 3}", (x, y, -13), 0, s)
    for k in range(7): koy("sehir", f"dalga_duvari_{k % 2}", (-15 + k * 4.0, 19 + abs(k - 3) * 1.1, -1.5 - .3 * (k % 2)), 0, 1.35)
    kutu((0, 220, 10), (500, 1, 120), renk("f8b880", .9))
    koy("sehir", "heykel_ulak", (-2.5, 6.4, 0), 24, .95); koy("sehir", "fener", (3.7, 4.6, 0), 0); koy("sehir", "birikinti", (.8, 2.8, .03)); koy("sehir", "balik", (1.3, 2.6, .10), 40, 1, (1.4, 0))
    gunes((66, 0, 168), "ffd8a0", 3.4, .06); gunes((40, 0, -20), "a0a8e0", .8); bak((-.4, -3.6, 2.3), (.9, 12, 3.1), 27)

def son_pul():
    gok("c8a890", .55)
    for k in range(4): kutu((0, k * .72, k * .26), (7, .74, .27), renk("cfc8c4", 0, .6), (0, 0, 0), .03)
    kutu((.10, .60, .402), (.42, .50, .008), renk("f6ecd4", .08), (0, 0, .22), .002); kutu((.10, .60, .409), (.33, .40, .006), renk("b8543c"), (0, 0, .22), .002); kutu((.10, .62, .414), (.17, .20, .005), renk("f0c890", .1), (0, 0, .22 + .785), .05)
    for a in range(18): kutu((.10 + .23 * math.cos(a * .349 + .22), .60 + .27 * math.sin(a * .349 + .22), .400), (.035, .035, .006), renk("f6ecd4", .08))
    bpy.ops.mesh.primitive_cylinder_add(radius=.52, depth=.008, location=(.24, .60, .3965), vertices=40); o = bpy.context.object; o.scale = (1.25, .62, 1); o.data.materials.append(renk("5a7890", 0, .05))
    for x, y in ((-.95, -.05), (-.55, .10), (-1.05, .72), (-.68, .86)):  # Islak küçük ayak izleri: buraya kadar.
        bpy.ops.mesh.primitive_cylinder_add(radius=.075, depth=.006, location=(x, y, .139 + (.26 if y > .4 else 0)), vertices=20); o = bpy.context.object; o.scale = (.8, 1.6, 1); o.data.materials.append(renk("4a6478", 0, .06))
    kutu((-2.6, 2.4, 1.2), (.5, .5, 3), renk("b8b0b0")); gunes((62, 0, 62), "ffd09a", 4.0, .02); bak((-.1, -2.2, 1.75), (0, .85, .34), 40)

def son_kiz():
    gok("262446", .5); zemin("saat", -3, 4, -2, 3, ad="zemin")
    for k in range(7): kutu((.5, .6 + k * .62, .14 + k * .27), (3.6, .66, .28), renk("6a6478"), (0, 0, 0), .03)
    for q in (-1.5, 2.5): koy("saat", "sutun", (q * 1.35, 2.6, 0), 0, 1.15)
    koy("saat", "kadran_cam", (.5, 6.4, 2.3), 0, 1.5); a = kisi("kisi", "elif", "idle", .35, (.35, .85, .28), 0, 1.0); fener((1.02, .42, .28), .85, 34); koli((-.62, -.55, 0), 24, .95, .5)
    gunes((52, 0, -35), "8aa0e0", 1.2); isik((-.3, -1.5, 1.5), "ffc868", 26, .2); bak((-.35, -3.9, 1.35), (.32, .8, 1.12), 40)

def son_ev():
    gok("2a3460", .75)
    for n in range(10): x = 1.5 * math.sin(n * .5); koy("koy", f"zemin_{(n * 5 + 2) % 16}", (x, n * 2.1, 0), R.randint(-9, 9)); koy("koy", f"zemin_{(n * 3) % 16}", (x - 2.1, n * 2.1 + .4, -.08), R.randint(-9, 9))
    kisi("kisi", "elif", "idle", .6, (.15, 2.4, .08), 176, 1.0); fener((.72, 2.35, .42), .75, 40); koy("koy", "ev_1", (2.0, 21, 0), -12); isik((1.6, 16.6, 2.2), "ffc060", 420, .4); isik((1.6, 17.2, 1.1), "ffd080", 260, .3)
    koy("koy", "agac", (-6, 12, -.2), 60, 1.2); koy("koy", "posta_direk", (2.7, 7.4, 0), -20); koy("koy", "fener", (-2.3, 9.0, 0), 10); isik((-2.0, 8.6, 2.6), "ffb050", 60)
    for k, x in enumerate((-36, -12, 24)): koy("koy", f"kule_{k}", (x, 76, -14), 0, 1.6)
    gunes((60, 0, 30), "9ab0f0", 1.6); bak((-.9, -3.9, 1.75), (.55, 6, 1.55), 34)

def son_kapi():
    gok("2c2a52", .5); oda(); kutu((0, 3.05, 1.56), (1.12, .035, .50), renk("2a1c14"), (0, 0, 0), .02); p = renk("c8923c", 0, .35)
    for z in (1.31, 1.81): kutu((0, 3.03, z), (1.18, .05, .035), p)
    for x in (-.58, .58): kutu((x, 3.03, 1.56), (.035, .05, .53), p)
    fener((-1.0, 2.35, 1.0), .9, 55); kutu((-1.0, 2.4, .5), (.5, .5, .95), renk("5a3420")); masa((1.75, 1.7, 0)); kutu((1.15, 2.3, .5), (.55, .5, .07), renk("6a3a20")); kutu((1.45, 1.6, 1.02), (.6, .4, .12), renk("e8dcc0"), (0, 0, .2)); gunes((40, 0, 20), "8aa0e0", 1.0); isik((.7, .9, 2.7), "ffc070", 42, .3); bak((0, -.35, 1.55), (0, 3.2, 1.36), 33)


# ================= Fırça
def kuwahara(a, r):
    """Kenarı koruyan boya öbeği: dört çeyrekten en düz olanın ortası."""
    h, w, _ = a.shape; p = np.pad(a, ((r + 1, r), (r + 1, r), (0, 0)), "edge"); I = p.cumsum(0).cumsum(1); J = (p ** 2).cumsum(0).cumsum(1); n = (r + 1) ** 2; best = None
    def top(S, y, x): y0, x0 = np.arange(h) + y, np.arange(w) + x; y1, x1 = y0 + r + 1, x0 + r + 1; return S[y1][:, x1] - S[y0][:, x1] - S[y1][:, x0] + S[y0][:, x0]
    for y in (0, r):
        for x in (0, r):
            m = top(I, y, x) / n; v = (top(J, y, x) / n - m ** 2).sum(-1)
            if best is None: best, var = m, v
            else: k = v < var; best = np.where(k[..., None], m, best); var = np.where(k, v, var)
    return best


def ufuk(ad):
    """Yalnız göğe boyanan ışık: doğu sayfasında ufkun bir ton açılışı, şafakta yarısı çatıların ardında kalan mahcup güneş."""
    y, x = np.mgrid[0:H, 0:W].astype(np.float64)
    if ad == "son_dogu":
        k = np.exp(-((y - 300) / 74) ** 2) * np.exp(-((x - 800) / 360) ** 2); return k[..., None] * np.array([.56, .34, .12])
    if ad == "son_safak":
        r = np.hypot(x - 600, y - 238); return (step(66, 58, r) * .75 + np.exp(-r / 130) * .42)[..., None] * np.array([1.0, .80, .46])
    return np.zeros((1, 1, 3))


def firca(img, sis, ad, seed):
    a = img.astype(np.float64); d = sis[..., None]
    ton = {"son_safak": (1.0, .78, .52), "son_dogu": (.62, .52, .70), "son_pul": (.95, .82, .68)}.get(ad, (.24, .21, .40))
    bulut = noise(W, H, 260, seed + 5, 5, (1.7, .5))[..., None]; a = a * (1 - d * .72) + np.array(ton) * (.55 + .75 * bulut) * d * .72
    a = a + ufuk(ad) * np.clip((d - .80) / .18, 0, 1)
    a = kuwahara(a, 4) * .55 + kuwahara(a, 2) * .45
    g = a.mean(-1); gx, gy = np.gradient(blur(g, 2)); iz = noise(W, H, 9, seed, 2, (.25, 3.2)) - .5; iz2 = noise(W, H, 9, seed + 1, 2, (3.2, .25)) - .5
    a = a * (1 + (np.where(np.abs(gx) > np.abs(gy), iz, iz2) * .34)[..., None]) # Fırça izi biçimin yönüne uyar.
    kenar = np.clip(np.hypot(*np.gradient(blur(g, .8))) * 9, 0, 1)[..., None]; a = a * (1 - kenar * .42)
    a = a + blur(np.clip(a - .62, 0, 1), 14) * 1.1 # Işık taşar.
    a = np.clip(a, 0, 1.4); a = a / (1 + np.maximum(a - .8, 0) * .6); l = a.mean(-1, keepdims=True); a = l + (a - l) * 1.18
    a = a * (.93 + .14 * noise(W, H, 5, seed + 2, 3)[..., None])
    y, x = np.mgrid[0:H, 0:W]; kx, ky = np.minimum(x, W - 1 - x) / 70, np.minimum(y, H - 1 - y) / 56; yan = np.minimum(kx, ky) + (noise(W, H, 46, seed + 3, 5) - .5) * 1.1
    m = step(.05, .75, yan)[..., None]; a = a * m + np.array([7, 6, 12]) / 255 * (1 - m); alt = step(.98, .66, y / H)[..., None]; a = a * (.10 + .90 * alt)
    return (np.clip(a, 0, 1) * 255).astype(np.uint8)

def ciz(ad):
    if "YALNIZ_BOYA" in __import__("os").environ: # Çizim /tmp'de duruyor: yalnız fırça yeniden geçer.
        img = np.asarray(Image.open(f"/tmp/{ad}_r.png").convert("RGB")) / 255.0; z = blur(np.asarray(Image.open(f"/tmp/{ad}_z.png").convert("L")) / 255.0, 1.5)
        Image.fromarray(firca(img, z, ad, sum(map(ord, ad)))).save(K / f"assets/arayuz/{ad}.webp", quality=84, method=6); return
    temiz(); _kit.clear(); globals()[ad](); sc = bpy.context.scene; sc.view_layers[0].use_pass_mist = True; sc.world.mist_settings.start = 14 if ad != "son_yol" else 20; sc.world.mist_settings.depth = 90
    # Sis geçişi: ikinci hızlı resimde derinlik okunur.
    p = f"/tmp/{ad}_{'r'}.png"; sc.render.filepath = p; bpy.ops.render.render(write_still=True); img = np.asarray(Image.open(p).convert("RGB")) / 255.0
    m = bpy.data.materials.new("z"); m.use_nodes = True; n = m.node_tree; n.nodes.clear(); c = n.nodes.new("ShaderNodeCameraData"); r = n.nodes.new("ShaderNodeMapRange"); r.inputs[1].default_value = 12; r.inputs[2].default_value = 90; e = n.nodes.new("ShaderNodeEmission"); o = n.nodes.new("ShaderNodeOutputMaterial")
    n.links.new(c.outputs["View Distance"], r.inputs[0]); n.links.new(r.outputs[0], e.inputs[0]); n.links.new(e.outputs[0], o.inputs[0]); sc.view_layers[0].material_override = m; sc.cycles.samples = 4; sc.world.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1); sc.world.node_tree.nodes["Background"].inputs[1].default_value = 1; sc.view_settings.view_transform = "Raw"
    sc.render.filepath = f"/tmp/{ad}_z.png"; bpy.ops.render.render(write_still=True); z = blur(np.asarray(Image.open(sc.render.filepath).convert("L")) / 255.0, 1.5)
    out = firca(img, z, ad, sum(map(ord, ad))); Image.fromarray(out).save(K / f"assets/arayuz/{ad}.webp", quality=84, method=6)


SAYFA = ["son_teklif", "son_kagit", "son_yol", "son_imza", "son_geri", "son_dogu", "son_secim", "son_fener", "son_safak", "son_pul", "son_kiz", "son_ev", "son_kapi"]
if __name__ == "__main__":
    for ad in sys.argv[1:] or SAYFA: ciz(ad); print("RESIM", ad, (K / f"assets/arayuz/{ad}.webp").stat().st_size // 1024, "KB", flush=True)
