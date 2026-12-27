"""Simge atölyesi: parça ve malzeme kitaplığı + tek kare çekim (Blender). Malzemeler dünya modelleriyle aynı boyadan (tools/blender/sanat.py).
Ölçü: 1 birim = 1 çanta hücresi. X sağ, Z yukarı, ön yüz -Y. Tarifler simgeler.py'de."""
import math, pathlib, random, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "blender"))
import bpy, bmesh
from mathutils import Vector, Matrix
from sanat import reset as _reset, paint, put, block, lathe, orb, tube, make, light, linear

TONES = { # ad: (koyu, orta, açık, ek ayar)
    "deri": ("24140f", "6a4128", "b57c50", dict(scale=1.7, stroke=(1.4, 1.4, .7), edge=.7, bump=.5)), "deri_koyu": ("0e0b10", "2c2226", "5e4c48", dict(scale=1.8, edge=.8, bump=.5)),
    "agac": ("20130f", "5b3a24", "a87446", dict(scale=1.7, stroke=(2, 2, .35), bump=.7, edge=.75)), "demir": ("12141c", "3a3f4e", "9498a6", dict(scale=2.4, stain="8a4a28", edge=1.0, bump=.5)),
    "celik": ("2a2e3a", "7d8794", "eef4f6", dict(scale=2, edge=1.0, bump=.3)), "pirinc": ("4a2a0a", "b07a2a", "ffe08a", dict(scale=2.2, edge=1.0, bump=.3)),
    "altin": ("8a4c0a", "f0b030", "fff0a0", dict(scale=2.2, edge=1.0, bump=.25)), "bez": ("5a4430", "a98a62", "e6cfa2", dict(scale=1.8, stroke=(2.4, 2.4, .5), edge=.6, bump=.5)),
    "kizil": ("3a070c", "a01c1e", "e8563c", dict(scale=1.5, stroke=(2.2, 2.2, .45), edge=.7, bump=.55)), "mum": ("56090f", "a81c22", "f2705c", dict(scale=2.2, edge=.8)),
    "hardal": ("5a3a0c", "b8892a", "f2cf6a", dict(scale=1.5, stroke=(2, 2, .5), edge=.7)), "gece": ("0b0c22", "2a2f5e", "7280c0", dict(scale=1.6, stroke=(2, 2, .5), edge=.8, bump=.5)),
    "gri": ("23232e", "5a5a68", "a4a2a8", dict(scale=1.6, stroke=(2, 2, .5), edge=.7)), "yesil": ("0f241c", "2f6b52", "84c29a", dict(scale=1.6, edge=.7)), "mavi": ("0c2454", "2560b0", "86c4f4", dict(scale=2, edge=.9)),
    "mor": ("1c0f30", "55307e", "b48ae0", dict(scale=1.8, edge=.9)), "kagit": ("8a6638", "d9b878", "fff0c4", dict(scale=1.5, stroke=(2, 2, .6), stain="8a4a20", edge=.7)), "ip": ("3d2e20", "97794e", "e2c896", dict(scale=5, edge=.6, bump=.6)),
    "kemik": ("5a5040", "b8a98a", "f4ead0", dict(scale=2, edge=.8)), "tas": ("1e2430", "505a68", "a6aeb4", dict(scale=1.6, crack=.7, edge=.8, moss=.25)), "murekkep": ("08070c", "181420", "3a3440", dict(edge=.2)),
    "cam_k": ("2a060c", "9c1c22", "ff9a80", dict(scale=1.4, edge=1.0, bump=.1)), "cam_m": ("060c2a", "1f46a6", "a8d8ff", dict(scale=1.4, edge=1.0, bump=.1)), "cam_y": ("06241a", "1f8a5a", "a8ffd0", dict(scale=1.4, edge=1.0, bump=.1)),
    "cam_s": ("4a2a06", "c88a20", "ffec9a", dict(scale=1.4, edge=1.0, bump=.1)), "beyaz": ("8a8a92", "d8d8d6", "ffffff", dict(scale=1.6, edge=.5)), "ekmek": ("5a2c0c", "b8702a", "f0c070", dict(scale=2.4, edge=.8, bump=.5))}
_metal = {"demir", "celik", "pirinc", "altin"}

def M(name):
    """Malzeme: boyanmış renk + gerçek ışık. Metal ve cam parlar."""
    d, m, l, more = TONES[name]; mat = paint(name, d, m, l, **more)
    nt = mat.node_tree
    if not mat.get("simge"):
        mat["simge"] = 1; col = nt.nodes[mat["renk"]].inputs[0].links[0].from_socket
        b = nt.nodes.new("ShaderNodeBsdfPrincipled"); nt.links.new(col, b.inputs["Base Color"]); nt.links.new(col, b.inputs["Emission Color"])
        nt.links.new(nt.nodes[mat["kabartma"]].inputs["Normal"].links[0].from_socket, b.inputs["Normal"])
        glass = name.startswith("cam"); b.inputs["Roughness"].default_value = .12 if glass else (.32 if name in _metal else .8)
        b.inputs["Emission Strength"].default_value = .5 if glass else .28; b.inputs["Specular IOR Level"].default_value = .9 if glass or name in _metal else .25
        nt.links.new(b.outputs[0], nt.nodes[mat["cikis"]].inputs[0])
    return mat

def glow(hex_color, power=2.2):
    m = light("s" + hex_color, hex_color); m.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = power
    return m

# ---------- Parçalar
def shape(pts, mat, thick=.25, bevel=.09, smooth=True, pos=(0, 0, 0), rot=(0, 0, 0), wrinkle=.0, scale=1.0, res=6):
    """Kenar çizgisinden şişkin parça (bot, eldiven, yelek, yama...). pts: [(x, z)]."""
    cu = bpy.data.curves.new("c", 'CURVE'); cu.dimensions = '2D'; cu.fill_mode = 'BOTH'
    sp = cu.splines.new('BEZIER' if smooth else 'POLY'); target = sp.bezier_points if smooth else sp.points
    target.add(len(pts) - 1)
    for p, (x, z) in zip(target, pts):
        p.co = (x, z, 0) if smooth else (x, z, 0, 1)
        if smooth: p.handle_left_type = p.handle_right_type = 'AUTO'
    sp.use_cyclic_u = True; sp.resolution_u = res; cu.extrude = max(thick / 2 - bevel, .001); cu.bevel_depth = bevel; cu.bevel_resolution = 4; cu.offset = -bevel
    o = bpy.data.objects.new("c", cu); bpy.context.scene.collection.objects.link(o)
    me = bpy.data.meshes.new_from_object(o); bpy.data.objects.remove(o)
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    if wrinkle: bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if e.calc_length() > .14], cuts=2, use_grid_fill=True)
    out = make(bm, mat, wrinkle, 5.0, sharp=50)
    out.data.transform(Matrix.Rotation(math.pi / 2, 4, 'X'))
    return put(out, pos, rot, scale)

def ring(R, r, mat, pos=(0, 0, 0), rot=(math.pi / 2, 0, 0), arc=1.0, squash=1.0, sides=8, n=36, start=0.0):
    k = round(n * arc); pts = [(Vector((math.cos(start + a) * R, math.sin(start + a) * R * squash, 0)), r) for a in [math.tau * arc * i / k for i in range(k + 1)]]
    return put(tube(pts, mat, sides), pos, rot)

def cord(pts, mat, r=.035, sides=6):
    """Noktalardan geçen yumuşak ip."""
    P = [Vector(p) for p in pts]; out = []
    for i in range(len(P) - 1):
        a, b, c, d = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        for k in range(6):
            t = k / 6; out.append((.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3), r))
    return tube(out + [(P[-1], r)], mat, sides)

def stitches(a, b, n, mat="ip", y=-.2, r=.014):
    a, b = Vector((a[0], y, a[1])), Vector((b[0], y, b[1])); d = (b - a) / n
    return [tube([(a + d * (k + .2), r), (a + d * (k + .8), r)], M(mat), 5) for k in range(n)]

def rivets(pts, mat="pirinc", r=.04, y=-.2):
    return [put(orb(r, M(mat), 2, 0), (x, y, z), scale=(1, .6, 1)) for x, z in pts]

def lantern(pos=(0, 0, 0), s=1.0, color="ffc04a", metal="demir"):
    """Kuryenin feneri: kubbe, dört tel, yanan cam."""
    x, y, z = pos; o = [put(lathe([(.02, .62), (.05, .55), (.24, .42), (.27, .36), (.22, .35)][::-1], M(metal), 8, 0), pos, scale=s), put(lathe([(.25, -.02), (.25, .04), (.18, .07)], M(metal), 8, 0), pos, scale=s),
        put(orb(.155, glow(color, 3.2), 3, 0), (x, y, z + .2 * s), scale=(s, s, s * 1.15)), put(ring(.08, .02, M(metal)), (x, y, z + .68 * s), scale=s)]
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2; o.append(put(tube([(Vector((math.cos(a) * .21, math.sin(a) * .21, .03)), .018), (Vector((math.cos(a) * .21, math.sin(a) * .21, .37)), .018)], M(metal), 5), pos, scale=s))
    return o

def parcel(pos=(0, 0, 0), size=(.8, .6, .6), rot=(0, 0, 0), wrap="kagit", band="ip", mark=True):
    """Koli: kâğıt sargı, haç bağlanmış ip, düğüm, mum mühür."""
    sx, sy, sz = size; o = [block(size, M(wrap), .012, 3, .03)]
    for w, off in ((sx, 0), ): o += [put(ring(.5, .028, M(band), rot=(0, 0, 0), n=4, start=math.pi / 4, sides=6), scale=(1.43 * sx, 1.43 * sy, 1), rot=(0, 0, 0))]
    o += [put(ring(.5, .028, M(band), n=4, start=math.pi / 4), scale=(1.43 * sx, 1, 1.43 * sz)), put(ring(.5, .028, M(band), rot=(math.pi / 2, 0, math.pi / 2), n=4, start=math.pi / 4), scale=(1, 1.43 * sy, 1.43 * sz))]
    o += [put(orb(.05, M(band), 2, .01), (0, 0, sz / 2 + .02)), cord([(0, 0, sz / 2 + .02), (.12, -.02, sz / 2 + .1), (.2, 0, sz / 2 + .03), (0, 0, sz / 2 + .02), (-.12, 0, sz / 2 + .11), (-.2, .02, sz / 2 + .02), (0, 0, sz / 2 + .02)], M(band), .02)]
    if mark: o.append(put(lathe([(.13, 0), (.15, .03), (.12, .05), (.09, .035), (.02, .035)], M("mum"), 14, .008), (sx * .22, -sy / 2, -sz * .18), (math.pi / 2, 0, 0)))
    from mathutils import Euler
    for p in o: p.data.transform(Matrix.LocRotScale(Vector(pos), Euler(rot), Vector((1, 1, 1))))
    return o

def wing(pos, s=1.0, mat="beyaz", flip=1, tilt=0.0):
    out = []
    for k in range(5):
        a = math.radians(18 + k * 17) + tilt; L = (.62 - k * .07) * s
        out.append(shape([(0, -.05 * s), (L * .5, -.09 * s), (L, 0), (L * .5, .06 * s), (0, .05 * s)], M(mat), .05, .02, pos=(pos[0], pos[1] + k * .015, pos[2]), rot=(0, -a if flip > 0 else a + math.pi, 0)))
    return out

# ---------- Çekim
def shoot(objs, path, w, h, ss=2, yaw=-14, pitch=16, pad=.06, samples=40, fill=None, frame=None, backdrop=None, hold=()):
    """Parçaları kareye sığdırıp saydam zeminde çeker. hold: önünü kestiği yeri saydam bırakan nesneler. backdrop: (iç, dış) renk = yetenek simgesi arkası. frame: sabit (genişlik, merkez x, merkez z)."""
    sc = bpy.context.scene; r = sc.render
    for o in hold: o.is_holdout = True
    d = Vector((math.sin(math.radians(yaw)) * math.cos(math.radians(pitch)), -math.cos(math.radians(yaw)) * math.cos(math.radians(pitch)), math.sin(math.radians(pitch))))
    q = d.to_track_quat('Z', 'Y'); inv = q.inverted()
    P = [inv @ (o.matrix_world @ v.co) for o in objs for v in o.data.vertices]
    x0, x1, y0, y1 = min(p.x for p in P), max(p.x for p in P), min(p.y for p in P), max(p.y for p in P)
    span = max((x1 - x0), (y1 - y0) * w / h) * (1 + 2 * pad); cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    if frame: span, cx, cy = frame
    cam = bpy.data.cameras.new("k"); cam.type = 'ORTHO'; cam.ortho_scale = span if w >= h else span * h / w
    eye = bpy.data.objects.new("k", cam); sc.collection.objects.link(eye); sc.camera = eye
    eye.location = q @ Vector((cx, cy, 30)); eye.rotation_euler = q.to_euler()
    for name, e, rot, col, soft in (("ana", 4.2, (.75, -.55, 0), (1, .84, .62), .25), ("ay", 2.6, (1.9, .75, 0), (.5, .62, 1), .4), ("dolgu", .8, (1.3, 0, 0), (.7, .65, 1), 1)):
        s = bpy.data.lights.new(name, 'SUN'); s.energy = e; s.color = col; s.angle = soft; l = bpy.data.objects.new(name, s); l.rotation_euler = rot; sc.collection.objects.link(l)
    wd = bpy.data.worlds.new("w"); wd.use_nodes = True; wd.node_tree.nodes["Background"].inputs[0].default_value = (.16, .15, .26, 1); sc.world = wd
    if backdrop:
        n = bpy.data.materials.new("arka"); n.use_nodes = True; nt = n.node_tree; nt.nodes.clear()
        co, gr, rp, em, ou = [nt.nodes.new(k) for k in ("ShaderNodeTexCoord", "ShaderNodeTexGradient", "ShaderNodeValToRGB", "ShaderNodeEmission", "ShaderNodeOutputMaterial")]; gr.gradient_type = 'SPHERICAL'
        rp.color_ramp.elements[0].color = (*linear(backdrop[1]), 1); rp.color_ramp.elements[1].color = (*linear(backdrop[0]), 1)
        nz = nt.nodes.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 3; mx = nt.nodes.new("ShaderNodeMath"); mx.operation = 'MULTIPLY_ADD'; mx.inputs[1].default_value = .5
        nt.links.new(co.outputs["Object"], gr.inputs[0]); nt.links.new(co.outputs["Object"], nz.inputs[0]); nt.links.new(gr.outputs[1], mx.inputs[2]); nt.links.new(nz.outputs[0], mx.inputs[0])
        sb = nt.nodes.new("ShaderNodeMath"); sb.operation = 'SUBTRACT'; sb.inputs[1].default_value = .25; nt.links.new(mx.outputs[0], sb.inputs[0]); nt.links.new(sb.outputs[0], rp.inputs[0]); nt.links.new(rp.outputs[0], em.inputs[0]); nt.links.new(em.outputs[0], ou.inputs[0])
        me = bpy.data.meshes.new("a"); me.from_pydata([(-1.6, -1.6, 0), (1.6, -1.6, 0), (1.6, 1.6, 0), (-1.6, 1.6, 0)], [], [(0, 1, 2, 3)]); me.materials.append(n)
        b = bpy.data.objects.new("a", me); sc.collection.objects.link(b); b.location = q @ Vector((cx, cy, -8)); b.rotation_euler = q.to_euler(); b.scale = (span * .62,) * 3
    r.engine = 'CYCLES'; sc.cycles.samples = samples; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 3; r.film_transparent = True
    r.resolution_x, r.resolution_y = w * ss, h * ss; sc.view_settings.view_transform = 'Standard'; r.image_settings.file_format = 'PNG'; r.image_settings.color_mode = 'RGBA'; r.filepath = str(path)
    bpy.ops.render.render(write_still=True)

def reset(seed=7):
    _reset(seed); random.seed(seed)
