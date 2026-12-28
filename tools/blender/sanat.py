"""Boyanmış görünümlü modeller (GDD 08): ayrıntı yüzeye pişirilir, oyunda hesaplanmaz.
Her takım tek atlas kullanır: renk (boya + köşe gölgesi + kenar ışığı) ve kabartma haritası."""
import math, pathlib, random, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import bpy, bmesh
from mathutils import Vector, Matrix, noise
from common import ROOT, linear, join, pivot

_mats, _lights = {}, {}

def reset(seed=7):
    random.seed(seed)
    noise.seed_set(seed)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _mats.clear(); _lights.clear()

# ---------- Boya malzemesi
def paint(name, dark, mid, light, scale=1.0, moss=0.0, moss_color="3f7a5c", crack=0.0, bump=0.35, stroke=(1, 1, 1), edge=0.55, stain=None):
    """Elle boyanmış his: üç tonlu leke, yönlü fırça izi, çatlak, yosun, açık kenar, koyu köşe."""
    if name in _mats:
        return _mats[name]
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    N, L = nt.nodes.new, nt.links.new
    def node(kind, **inputs):
        n = N(kind)
        for k, v in inputs.items():
            sock = n.inputs[int(k[1:])] if k[0] == "i" and k[1:].isdigit() else n.inputs[k.replace("_", " ")]
            if isinstance(v, bpy.types.NodeSocket): L(v, sock)
            else: sock.default_value = v
        return n
    def math_(op, a, b=0.0, clamp=False):
        n = node("ShaderNodeMath", i0=a, i1=b); n.operation = op; n.use_clamp = clamp
        return n.outputs[0]
    def ramp(fac, stops):
        n = node("ShaderNodeValToRGB", i0=fac); r = n.color_ramp
        while len(r.elements) < len(stops): r.elements.new(0.5)
        for e, (p, c) in zip(r.elements, stops): e.position = p; e.color = c if len(c) == 4 else (*c, 1)
        return n.outputs[0]
    def mix(fac, a, b, blend="MIX"):
        n = N("ShaderNodeMix"); n.data_type = "RGBA"; n.blend_type = blend; n.clamp_factor = True
        for sock, v in ((n.inputs[0], fac), (n.inputs[6], a), (n.inputs[7], b)):
            if isinstance(v, bpy.types.NodeSocket): L(v, sock)
            else: sock.default_value = v
        return n.outputs[2]
    def grey(a, b): return [(a, (0, 0, 0)), (b, (1, 1, 1))]
    geo = N("ShaderNodeNewGeometry")
    # Her nesnenin lekesi farklı olsun: köşe niteliğinde kayma saklanır.
    shift = N("ShaderNodeAttribute"); shift.attribute_name = "kayma"
    pos = node("ShaderNodeVectorMath", i0=geo.outputs["Position"], i1=shift.outputs["Vector"]).outputs[0]
    brush = node("ShaderNodeMapping", Vector=pos, Scale=Vector(stroke)).outputs[0]
    def noi(vec, s, detail=4.0, rough=0.6, dist=0.0):
        return node("ShaderNodeTexNoise", Vector=vec, Scale=s * scale, Detail=detail, Roughness=rough, Distortion=dist).outputs[0]
    big, mids, fine = noi(pos, 1.3, 3), noi(brush, 4.5, 5, 0.65, 0.7), noi(brush, 17.0, 4, 0.7, 0.4)
    blend = math_("ADD", math_("MULTIPLY", big, 0.45), math_("ADD", math_("MULTIPLY", mids, 0.4), math_("MULTIPLY", fine, 0.15)))
    c = lambda h: linear(h)
    color = ramp(blend, [(0.36, c(dark)), (0.47, c(mid)), (0.56, c(mid)), (0.66, c(light))])
    if stain:
        color = mix(ramp(noi(pos, 0.9, 2), grey(0.52, 0.68)), color, (*c(stain), 1), "SOFT_LIGHT")
    height = math_("ADD", math_("MULTIPLY", mids, 0.6), math_("MULTIPLY", fine, 0.4))
    if crack:
        warped = node("ShaderNodeVectorMath", i0=pos, i1=node("ShaderNodeTexNoise", Vector=pos, Scale=3.0 * scale).outputs[1]).outputs[0]
        vor = node("ShaderNodeTexVoronoi", Vector=warped, Scale=1.35 * scale); vor.feature = "DISTANCE_TO_EDGE"
        line = ramp(vor.outputs[0], grey(0.0, 0.035))
        mask = ramp(noi(pos, 1.1, 2), grey(0.45, 0.6))
        dent = math_("MULTIPLY", math_("SUBTRACT", 1.0, line), math_("MULTIPLY", mask, crack), True)
        color = mix(dent, color, (*[x * 0.18 for x in c(dark)], 1))
        height = math_("SUBTRACT", height, math_("MULTIPLY", dent, 1.2))
    # Boyanmış ışık: üste bakan yüz açık, alta bakan koyu ve soğuk.
    up = node("ShaderNodeSeparateXYZ", i0=geo.outputs["Normal"]).outputs[2]
    shade = ramp(math_("ADD", math_("MULTIPLY", up, 0.5), 0.5), [(0.0, (0.2, 0.2, 0.32)), (0.5, (0.62, 0.62, 0.74)), (1.0, (1.05, 1.03, 1.0))])
    color = mix(1.0, color, shade, "MULTIPLY")
    if moss:
        area = math_("MULTIPLY", ramp(noi(pos, 1.7, 5, 0.7), grey(0.62 - moss * 0.25, 0.7 - moss * 0.2)), ramp(up, grey(0.05, 0.75)))
        green = ramp(fine, [(0.35, [x * 0.35 for x in c(moss_color)]), (0.65, c(moss_color))])
        color = mix(area, color, green)
        height = math_("ADD", height, math_("MULTIPLY", area, 0.5))
    # Kenar: yuvarlatılmış yön ile gerçek yön farkı. Fırça gibi kırık dursun.
    bev = node("ShaderNodeBevel", Radius=0.035); bev.samples = 4
    dot = node("ShaderNodeVectorMath", i0=bev.outputs[0], i1=geo.outputs["Normal"]); dot.operation = "DOT_PRODUCT"
    rim = math_("MULTIPLY", ramp(dot.outputs["Value"], [(0.80, (1, 1, 1)), (0.985, (0, 0, 0))]), ramp(mids, grey(0.36, 0.55)))
    color = mix(math_("MULTIPLY", rim, edge), color, [min(1, x * 1.9 + 0.05) for x in c(light)] + [1])
    ao = node("ShaderNodeAmbientOcclusion", Distance=0.45); ao.samples = 5; ao.only_local = True
    color = mix(1.0, color, ramp(ao.outputs[1], [(0.0, (0.10, 0.09, 0.2)), (0.55, (0.55, 0.52, 0.66)), (0.95, (1, 1, 1))]), "MULTIPLY")
    emit = node("ShaderNodeEmission", Color=color)
    b = node("ShaderNodeBump", Strength=bump, Distance=0.06, Height=height)
    bsdf = node("ShaderNodeBsdfDiffuse", Normal=b.outputs[0])
    out = N("ShaderNodeOutputMaterial"); L(emit.outputs[0], out.inputs[0])
    m["renk"], m["kabartma"], m["cikis"] = emit.name, bsdf.name, out.name
    _mats[name] = m
    return m

def light(name, hex_color):
    """Parlayan yüzey: oyunda ayrı, ışıksız malzeme olur."""
    if name not in _lights:
        m = bpy.data.materials.new("isik_" + hex_color); m.use_nodes = True
        b = m.node_tree.nodes["Principled BSDF"]
        b.inputs["Base Color"].default_value = (*linear(hex_color), 1)
        b.inputs["Emission Color"].default_value = (*linear(hex_color), 1)
        b.inputs["Emission Strength"].default_value = 1.0
        _lights[name] = m
    return _lights[name]

# ---------- Biçim
def make(bm, mat, rough=0.0, freq=3.0, sharp=38, bevel=0.0):
    """rough: yüzeyi oynatır (m). sharp: bundan dik kenar keskin kalır."""
    if bevel:
        edges = [e for e in bm.edges if e.is_manifold and e.calc_face_angle(0) > 0.6]
        bmesh.ops.bevel(bm, geom=edges, offset=bevel, segments=1, affect='EDGES', clamp_overlap=True)
    if rough:
        off = Vector([random.uniform(-50, 50) for _ in range(3)])
        for v in bm.verts:
            v.co += noise.noise_vector(v.co * freq + off) * rough
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces: f.smooth = True
    for e in bm.edges: e.smooth = not (e.is_manifold and e.calc_face_angle(0) > math.radians(sharp))
    me = bpy.data.meshes.new("m"); bm.to_mesh(me); bm.free()
    a = me.attributes.new("kayma", 'FLOAT_VECTOR', 'POINT')
    s = [random.uniform(-40, 40) for _ in range(3)]
    a.data.foreach_set("vector", s * len(me.vertices))
    me.materials.append(mat)
    o = bpy.data.objects.new("p", me); bpy.context.scene.collection.objects.link(o)
    return o

def put(o, pos=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
    """Dönüşümü köşelere işler: boya lekesi dünya konumuna göre düşer."""
    if not hasattr(scale, "__len__"): scale = (scale,) * 3
    from mathutils import Euler
    o.data.transform(Matrix.LocRotScale(Vector(pos), Euler(rot), Vector(scale)))
    return o

def block(size, mat, rough=0.03, cuts=2, bevel=0.03, freq=2.5, taper=0.0):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    if taper:
        for v in bm.verts:
            if v.co.z > 0: v.co.x *= 1 - taper; v.co.y *= 1 - taper
    if bevel: bmesh.ops.bevel(bm, geom=bm.edges, offset=bevel, segments=1, affect='EDGES')
    if cuts: bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if e.calc_length() > 0.35], cuts=cuts, use_grid_fill=True)
    return make(bm, mat, rough, freq)

def lathe(profile, mat, sides=12, rough=0.02, freq=2.5, jag=None):
    """profile: [(yarıçap, z)]. jag: en üst halkayı kırık yapar (m)."""
    bm = bmesh.new(); rings = []
    for r, z in profile:
        rings.append([bm.verts.new((math.cos(a) * r, math.sin(a) * r, z)) for a in [math.tau * k / sides for k in range(sides)]])
    for a, b in zip(rings, rings[1:]):
        for k in range(sides): bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    if jag:
        for v in rings[-1]: v.co.z += random.uniform(-jag, jag * 0.4)
    bm.faces.new(rings[-1]); bm.faces.new(list(reversed(rings[0])))
    return make(bm, mat, rough, freq)

def orb(radius, mat, detail=3, rough=0.05, freq=2.5, scale=(1, 1, 1)):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=detail, radius=radius)
    bmesh.ops.scale(bm, vec=scale, verts=bm.verts)
    return make(bm, mat, rough, freq, sharp=60)

def tube(points, mat, sides=6, rough=0.0):
    """points: [(Vector, yarıçap)]; dal, kök, diken, ip."""
    bm = bmesh.new(); rings = []
    for n, (p, r) in enumerate(points):
        a = Vector(points[max(n - 1, 0)][0]); b = Vector(points[min(n + 1, len(points) - 1)][0])
        q = (b - a).to_track_quat('Z', 'Y')
        rings.append([bm.verts.new(Vector(p) + q @ Vector((math.cos(t) * r, math.sin(t) * r, 0))) for t in [math.tau * k / sides for k in range(sides)]])
    for a, b in zip(rings, rings[1:]):
        for k in range(sides): bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    bm.faces.new(rings[-1]); bm.faces.new(list(reversed(rings[0])))
    return make(bm, mat, rough, 4.0, sharp=70)

def branch(start, way, length, radius, mat, steps=6, bend=0.35, droop=0.0):
    p, d, pts = Vector(start), Vector(way).normalized(), []
    for n in range(steps + 1):
        pts.append((p.copy(), max(radius * (1 - n / steps) ** 0.8, 0.008)))
        d = (d + Vector([random.uniform(-bend, bend) for _ in range(3)]) + Vector((0, 0, -droop))).normalized()
        p += d * length / steps
    return tube(pts, mat, sides=6 if radius > 0.05 else 4), pts

def slab(corners, thick, mat, inset=0.035, sink=0.25):
    """Düzensiz kırık taş: üst yüz, pahlı kenar, içe kaçan kaba yan yüz. Altı yok."""
    bm = bmesh.new(); c = sum((Vector((x, y, 0)) for x, y in corners), Vector()) / len(corners)
    edge = []
    for n, a in enumerate(corners): # Kenarları böl ve oynat.
        b = corners[(n + 1) % len(corners)]
        k = max(1, round(math.dist(a, b) / 0.45))
        for i in range(k):
            t = i / k; p = Vector((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, 0))
            if i: p += Vector((random.uniform(-0.035, 0.035), random.uniform(-0.035, 0.035), 0))
            edge.append(p)
    def ring(pull, z, wob=0.0):
        return [bm.verts.new((p.x + (c.x - p.x) * pull / max((p - c).length, 0.1) + random.uniform(-wob, wob), p.y + (c.y - p.y) * pull / max((p - c).length, 0.1) + random.uniform(-wob, wob), z + random.uniform(-wob, wob))) for p in edge]
    rings = [ring(inset * 2.6, 0.0), ring(inset, -0.05, 0.008), ring(inset * 0.8, -thick * 0.45, 0.05), ring(sink, -thick, 0.1)]
    top = bm.verts.new((c.x, c.y, random.uniform(-0.01, 0.025)))
    n = len(edge)
    for k in range(n): bm.faces.new((top, rings[0][k], rings[0][(k + 1) % n]))
    for a, b in zip(rings, rings[1:]):
        for k in range(n): bm.faces.new((a[k], b[k], b[(k + 1) % n], a[(k + 1) % n]))
    return make(bm, mat, 0.0, sharp=30)

# ---------- Pişirme ve dışa aktarma
def bake(objects, name, size=2048, samples=24, yogun=None):
    """Bütün nesneleri tek atlasa açar; assets/textures/<name>_renk.jpg ve _kabartma.png yazar. yogun: {malzeme adı: kat}; yazılı küçük yüzeye atlasta daha çok yer verir."""
    scene = bpy.context.scene
    for o in scene.objects: o.select_set(o in objects)
    bpy.context.view_layer.objects.active = objects[0]
    for o in objects:
        if not o.data.uv_layers: o.data.uv_layers.new(name="UVMap")
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=0.0)
    bpy.ops.uv.select_all(action='SELECT')
    bpy.ops.uv.average_islands_scale()
    if yogun:
        bpy.ops.object.mode_set(mode='OBJECT')
        for o in objects:
            uv = o.data.uv_layers.active.data
            for f in o.data.polygons:
                k = yogun.get(o.data.materials[f.material_index].name)
                if k:
                    for i in f.loop_indices: uv[i].uv = uv[i].uv * k
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT')
    bpy.ops.uv.pack_islands(margin=3.0 / size, rotate=True)
    bpy.ops.object.mode_set(mode='OBJECT')
    scene.render.engine = 'CYCLES'; scene.cycles.samples = samples; scene.cycles.use_denoising = False
    scene.render.bake.margin = 6
    out = {}
    for kind, bake_type in (("renk", 'EMIT'), ("kabartma", 'NORMAL')):
        img = bpy.data.images.new(f"{name}_{kind}", size, size, alpha=False)
        if kind == "kabartma": img.colorspace_settings.name = 'Non-Color'
        for m in _mats.values():
            nt = m.node_tree
            t = nt.nodes.get("hedef") or nt.nodes.new("ShaderNodeTexImage"); t.name = "hedef"; t.image = img; nt.nodes.active = t
            nt.links.new(nt.nodes[m[kind]].outputs[0], nt.nodes[m["cikis"]].inputs[0])
        scene.cycles.samples = samples if kind == "renk" else 4
        bpy.ops.object.bake(type=bake_type)
        img.filepath_raw = str(ROOT / f"assets/textures/{name}_{kind}.{'jpg' if kind == 'renk' else 'png'}")
        img.file_format = 'JPEG' if kind == "renk" else 'PNG'
        scene.render.image_settings.quality = 92
        img.save(); out[kind] = img
    # Dışa aktarılan malzeme: yalnız ad taşır, dokuyu oyun bağlar.
    plain = bpy.data.materials.new("boya")
    for o in objects:
        o.data.materials.clear(); o.data.materials.append(plain)
    return out

def export(objects, path, budget):
    for o in bpy.context.scene.objects: o.select_set(o in objects)
    dg = bpy.context.evaluated_depsgraph_get()
    tris = sum(len(p.vertices) - 2 for o in objects for p in o.data.polygons)
    assert tris <= budget, f"{path}: {tris} üçgen > {budget}"
    bpy.ops.export_scene.gltf(filepath=str(ROOT / path), export_format='GLB', export_yup=True, use_selection=True,
                              export_animations=False, export_tangents=True, export_vertex_color='NONE', export_attributes=False)
    print(f"{path}: {len(objects)} parça, {tris} üçgen")
