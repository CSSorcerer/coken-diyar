"""MDL_031 Fenerli Köy takımı: son kurye karakolu. Sıcak taş, çarpık evler, fenerler. Tek atlas.
Her parçanın bir öyküsü var; öykü, parçayı kuran işlevin başında yazar."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *
import sanat
from mathutils import Euler, Quaternion
from mathutils.bvhtree import BVHTree
from bpy_extras.mesh_utils import mesh_linked_uv_islands

FAST = "--hizli" in sys.argv
reset(31)
R = random.uniform
V = lambda *a: Vector(a)

# ---------- Boyalar. zengin(): damar parçanın boyunca akar, pişmiş fener ışığı ve desen eklenir.
def zengin(m, desen=None, joint=(0.05, 0.04, 0.035), size=(2.6, 2.6, 0.7), gap=0.05, depth=0.8):
    nt = m.node_tree; N, L = nt.nodes.new, nt.links.new
    emit, bsdf = nt.nodes[m["renk"]], nt.nodes[m["kabartma"]]
    def vm(op, a, b=None):
        n = N("ShaderNodeVectorMath"); n.operation = op
        for k, v in enumerate((a, b)):
            if v is None: continue
            if isinstance(v, bpy.types.NodeSocket): L(v, n.inputs[k])
            elif op == "SCALE" and k == 1: n.inputs[3].default_value = v
            else: n.inputs[k].default_value = v
        return n
    def mt(op, a, b=0.0, clamp=False):
        n = N("ShaderNodeMath"); n.operation = op; n.use_clamp = clamp
        for k, v in enumerate((a, b)):
            if isinstance(v, bpy.types.NodeSocket): L(v, n.inputs[k])
            else: n.inputs[k].default_value = v
        return n.outputs[0]
    def mix(fac, a, b, blend="MIX"):
        n = N("ShaderNodeMix"); n.data_type = "RGBA"; n.blend_type = blend; n.clamp_factor = True
        for s, v in ((n.inputs[0], fac), (n.inputs[6], a), (n.inputs[7], b)):
            if isinstance(v, bpy.types.NodeSocket): L(v, s)
            else: s.default_value = v if not hasattr(v, "__len__") or len(v) == 4 else (*v, 1)
        return n.outputs[2]
    def ramp(f, stops):
        n = N("ShaderNodeValToRGB"); L(f, n.inputs[0]); r = n.color_ramp
        while len(r.elements) < len(stops): r.elements.new(0.5)
        for e, (p, c) in zip(r.elements, stops): e.position = p; e.color = (*c, 1) if hasattr(c, "__len__") else (c, c, c, 1)
        return n.outputs[0]
    def attr(name):
        n = N("ShaderNodeAttribute"); n.attribute_name = name; return n
    geo = N("ShaderNodeNewGeometry"); P = geo.outputs["Position"]
    mapping = next(n for n in nt.nodes if n.type == "MAPPING")
    pos = mapping.inputs[0].links[0].from_socket
    axis = attr("yon").outputs["Vector"] # Ahşap damarı: "yon" boyunca lekeyi uzat.
    along = vm("DOT_PRODUCT", pos, axis).outputs["Value"]
    pull = N("ShaderNodeVectorMath"); pull.operation = "SCALE"; L(axis, pull.inputs[0]); L(mt("MULTIPLY", along, 0.86), pull.inputs[3])
    L(vm("SUBTRACT", pos, pull.outputs[0]).outputs[0], mapping.inputs[0])
    color = emit.inputs[0].links[0].from_socket
    height = None
    up = N("ShaderNodeSeparateXYZ"); L(geo.outputs["Normal"], up.inputs[0])
    if desen == "orgu": # Moloz taş örgü ya da arnavut kaldırımı.
        wob = N("ShaderNodeTexNoise"); wob.inputs["Scale"].default_value = 3.0; L(pos, wob.inputs[0])
        p = vm("MULTIPLY", vm("ADD", pos, vm("SCALE", wob.outputs[1], 0.09).outputs[0]).outputs[0], size).outputs[0]
        ed = N("ShaderNodeTexVoronoi"); ed.feature = "DISTANCE_TO_EDGE"; ed.inputs["Scale"].default_value = 1.0; L(p, ed.inputs["Vector"])
        cell = N("ShaderNodeTexVoronoi"); cell.inputs["Scale"].default_value = 1.0; L(p, cell.inputs["Vector"])
        tone = N("ShaderNodeSeparateColor"); L(cell.outputs[1], tone.inputs[0])
        color = mix(1.0, color, ramp(tone.outputs[0], [(0.0, (0.62, 0.6, 0.66)), (0.45, (1.0, 0.97, 0.92)), (0.75, (1.2, 1.08, 0.9)), (1.0, (1.5, 1.42, 1.3))]), "MULTIPLY")
        seam = ramp(ed.outputs[0], [(gap * 0.35, 1.0), (gap * 1.7, 0.0)])
        color = mix(mt("MULTIPLY", seam, 0.92), color, joint)
        lip = mt("MULTIPLY", ramp(ed.outputs[0], [(gap * 1.6, 0.0), (gap * 2.3, 1.0), (gap * 3.6, 0.0)]), 0.17)
        color = mix(lip, color, (0.75, 0.66, 0.5))
        height = ramp(ed.outputs[0], [(0.0, 0.0), (gap * 3.2, 1.0)])
    if desen == "tekerlek" or m.get("iz"): # Araba izi: dünya y ekseninde iki oluk, x boyunca kesintisiz.
        sep = N("ShaderNodeSeparateXYZ"); L(P, sep.inputs[0])
        wn = N("ShaderNodeTexNoise"); wn.inputs["Scale"].default_value = 2.2; L(P, wn.inputs[0])
        y = mt("ADD", mt("ABSOLUTE", sep.outputs[1]), mt("MULTIPLY", mt("SUBTRACT", wn.outputs[0], 0.5), 0.10))
        rut = mt("MULTIPLY", ramp(mt("ABSOLUTE", mt("SUBTRACT", y, 0.52)), [(0.07, 1.0), (0.17, 0.0)]), ramp(up.outputs[2], [(0.6, 0.0), (0.9, 1.0)]))
        color = mix(mt("MULTIPLY", rut, 0.9), color, (0.055, 0.034, 0.021))
        height = mt("SUBTRACT", height, rut) if height else mt("SUBTRACT", 1.0, rut)
    if desen == "yazi": # Kâğıtta satır satır mürekkep; sözcük okunmaz.
        s = N("ShaderNodeSeparateXYZ"); L(vm("SUBTRACT", P, attr("yazi").outputs["Vector"]).outputs[0], s.inputs[0])
        row = mt("ADD", mt("MULTIPLY", s.outputs[2], 18.0), mt("MULTIPLY", s.outputs[1], 18.0))
        comb = N("ShaderNodeCombineXYZ"); L(mt("MULTIPLY", s.outputs[0], 17.0), comb.inputs[0]); L(mt("MULTIPLY", mt("FLOOR", row), 7.3), comb.inputs[1])
        wn = N("ShaderNodeTexNoise"); wn.inputs["Scale"].default_value = 1.0; L(comb.outputs[0], wn.inputs[0])
        ink = mt("MULTIPLY", ramp(mt("FRACT", row), [(0.3, 1.0), (0.48, 0.0)]), ramp(wn.outputs[0], [(0.44, 0.0), (0.52, 1.0)]))
        color = mix(mt("MULTIPLY", ink, 0.66), color, (0.06, 0.04, 0.05))
    if desen == "yildiz": # Yıldız haritası: soluk çizgiler ve altın yıldızlar.
        st = N("ShaderNodeTexVoronoi"); st.inputs["Scale"].default_value = 11.0; L(pos, st.inputs["Vector"])
        sc = N("ShaderNodeSeparateColor"); L(st.outputs[1], sc.inputs[0]) # Her yıldızın boyu başka; çoğu hiç görünmez.
        color = mix(mt("MULTIPLY", mt("LESS_THAN", st.outputs[0], mt("MULTIPLY", mt("SUBTRACT", sc.outputs[0], 0.45), 0.42)), 0.95), color, (1.0, 0.85, 0.5))
        far_ = vm("LENGTH", vm("SUBTRACT", P, attr("yazi").outputs["Vector"]).outputs[0]).outputs["Value"]
        ring = ramp(mt("ABSOLUTE", mt("SUBTRACT", mt("FRACT", mt("MULTIPLY", far_, 7.0)), 0.5)), [(0.03, 0.55), (0.09, 0.0)]) # Adaların yörüngeleri
        color = mix(ring, color, (0.4, 0.55, 0.8))
    # Pişmiş sıcak ışık: her parçanın kendi fenerleri çevresini boyar (en çok üç).
    power = N("ShaderNodeSeparateXYZ"); L(attr("guc").outputs["Vector"], power.inputs[0])
    total = None
    for k in range(3):
        to = vm("SUBTRACT", attr(f"fener{k}").outputs["Vector"], P).outputs[0]
        d = vm("LENGTH", to).outputs["Value"]; n = vm("NORMALIZE", to).outputs[0]
        lam = mt("ADD", mt("MULTIPLY", vm("DOT_PRODUCT", n, geo.outputs["Normal"]).outputs["Value"], 0.75, True), 0.25)
        fall = mt("DIVIDE", 1.0, mt("ADD", 0.35, mt("MULTIPLY", mt("MULTIPLY", d, d), 2.4)))
        one = mt("MULTIPLY", mt("MULTIPLY", lam, fall), power.outputs[k])
        total = mt("ADD", total, one) if total else one
    warm = N("ShaderNodeCombineColor")
    for k, w in enumerate((1.0, 0.62, 0.26)): L(mt("MULTIPLY", total, w), warm.inputs[k])
    color = mix(1.0, color, mix(1.0, color, warm.outputs[0], "MULTIPLY"), "ADD")
    L(color, emit.inputs[0])
    if height:
        b = N("ShaderNodeBump"); b.inputs["Strength"].default_value = depth; b.inputs["Distance"].default_value = 0.05
        L(height, b.inputs["Height"]); L(bsdf.inputs["Normal"].links[0].from_socket, b.inputs["Normal"]); L(b.outputs[0], bsdf.inputs["Normal"])
    return m

JOINT = (0.030, 0.026, 0.022)
COBBLE = zengin(paint("kaldirim", "352d26", "776852", "b5a17e", moss=0.12, moss_color="4a6a42", stain="7a5230", edge=0.5, bump=0.4), "orgu", JOINT, (2.7, 2.7, 1.1), 0.055)
RUT = paint("kaldirim_iz", "352d26", "776852", "b5a17e", moss=0.1, moss_color="4a6a42", stain="7a5230", edge=0.5, bump=0.4); RUT["iz"] = 1
zengin(RUT, "orgu", JOINT, (2.7, 2.7, 1.1), 0.055)
FLAG = zengin(paint("doseme", "37302a", "776a57", "b8a88c", moss=0.1, moss_color="4a6a42", crack=1.0, stain="6a5040", edge=0.75, bump=0.6, scale=1.25))
WALL = zengin(paint("duvar", "35302c", "72695b", "ab9f88", moss=0.22, moss_color="4c6a48", stain="7a5a3c", edge=0.6, bump=0.4), "orgu", (0.045, 0.036, 0.03), (2.3, 2.3, 4.2), 0.055)
STONE = zengin(paint("tas", "332f2d", "746b5e", "b5a88f", moss=0.25, moss_color="4c6a48", crack=0.5, stain="7a5a3c", edge=0.7))
PLASTER = zengin(paint("siva", "5a4632", "a08660", "d0b688", stain="6a4528", crack=0.6, edge=0.35, bump=0.45))
WOOD = zengin(paint("ahsap", "241812", "5a4030", "94704e", scale=1.5, bump=0.6, edge=0.6, stain="6a3f22"))
PALE = zengin(paint("tahta", "49331f", "8c6a44", "c49c68", scale=1.5, bump=0.55, edge=0.6, stain="6a3f22"))
SLATE = zengin(paint("kayrak", "20232f", "4c5564", "8d98a0", moss=0.26, moss_color="4f7050", edge=0.75, bump=0.4, scale=1.4))
IRON = zengin(paint("demir", "14141a", "33333d", "6e6a72", scale=2.0, stain="9a5a30", edge=0.9))
COPPER = zengin(paint("bakir", "4a2414", "a05c30", "dc9a5c", scale=1.8, stain="3a8070", edge=0.9))
PARCEL = zengin(paint("koli", "6a4824", "b08048", "d8ac70", scale=1.6, stain="7a4a24", edge=0.6, bump=0.3))
TWINE = zengin(paint("sicim", "5a4a34", "a8906a", "d8c49a", scale=3.0, edge=0.3))
PAPER = zengin(paint("kagit", "a08a60", "d8c598", "f2e6c2", scale=2.0, stain="8a6a3a", edge=0.3, bump=0.15), "yazi")
MUSTARD = zengin(paint("bez_hardal", "553a1c", "a27c3c", "d0ad68", scale=1.3, stain="7a5020", edge=0.4, bump=0.5))
NAVY = zengin(paint("bez_mavi", "1d2636", "3f5063", "7a90a0", scale=1.3, edge=0.4, bump=0.5))
SACK = zengin(paint("cuval", "4a3a26", "92794f", "c4a878", scale=2.2, edge=0.4, bump=0.7))
STRAW = zengin(paint("saman", "7a5a24", "c49a48", "ecce80", scale=2.5, edge=0.2))
WAX = zengin(paint("mum", "a08658", "dcc596", "f6eac8", scale=2.0, edge=0.3))
HERB = zengin(paint("ot", "22381e", "4f7034", "8fa858", scale=2.5, edge=0.4))
BLOOM = zengin(paint("lavanta", "3a2c5a", "7a62a0", "b8a0d0", scale=3.0, edge=0.4))
LEAF = zengin(paint("yaprak", "4a3a18", "9a7a30", "d0ac50", scale=3.0, edge=0.3))
GLASS = zengin(paint("sise", "143c3c", "2f7a78", "8ad0c4", scale=3.0, edge=0.9))
STAR = zengin(paint("harita", "0f1834", "1e2c56", "34487c", scale=1.5, edge=0.5), "yildiz")
ROCK = zengin(paint("kaya", "2a2523", "61564b", "a08e76", moss=0.1, moss_color="4c6a48", crack=1.0, stain="6a4a34", edge=0.9, bump=0.7, scale=.8, stroke=(1, 1, 2.2)))
DARK = zengin(paint("karanlik", "050508", "0a0a10", "14131c", edge=0.0))
BARK = zengin(paint("kabuk", "241a16", "56443a", "8e7660", scale=1.6, bump=0.8, edge=0.55, moss=0.25, moss_color="55703c"))
FIRE = light("alev", "ffc46a")

# ---------- Biçim yardımcıları (az üçgen; keskin kenarı boya yuvarlatır)
def nit(o, name, value): # Nesne boyunca sabit vektör niteliği.
    a = o.data.attributes.get(name) or o.data.attributes.new(name, 'FLOAT_VECTOR', 'POINT')
    a.data.foreach_set("vector", list(value) * len(o.data.vertices)); return o
def ham(verts, faces, mat, islands=None, sharp=30):
    """Yönü elle verilmiş yüzey; islands: köşe -> parça sırası (her parçanın boyası ayrı)."""
    me = bpy.data.meshes.new("h"); me.from_pydata([tuple(v) for v in verts], [], faces)
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces)
    for f in bm.faces: f.smooth = True
    for e in bm.edges: e.smooth = not (e.is_manifold and e.calc_face_angle(0) > math.radians(sharp))
    bm.to_mesh(me); bm.free()
    kinds = {}
    a = me.attributes.new("kayma", 'FLOAT_VECTOR', 'POINT')
    for i in range(len(verts)):
        k = islands[i] if islands else 0
        if k not in kinds: kinds[k] = (R(-40, 40), R(-40, 40), R(-40, 40))
        a.data[i].vector = kinds[k]
    me.materials.append(mat)
    o = bpy.data.objects.new("h", me); bpy.context.scene.collection.objects.link(o); return o
def unwrap(o, f): # f(köşe sıraları) -> uv ya da None. Tek parça açılım: az ada, sık doku.
    me = o.data; uv = me.uv_layers.new(name="UVMap").data; done = me.attributes.new("acik", 'BOOLEAN', 'FACE').data
    for p in me.polygons:
        q = f(list(p.vertices))
        if q:
            done[p.index].value = True
            for l, w in zip(p.loop_indices, q): uv[l].uv = w
    return o
def strip(o, n, wide, along): # n köşeli halkalar: boru, torna, kiriş. wide(halka, k), along[halka].
    def f(ids):
        a = [divmod(i, n) for i in ids]
        if len({x for x, _ in a}) == 1: return None
        ks = [k for _, k in a]; ks = [n if k == 0 and max(ks) - min(ks) > 1 else k for k in ks]
        return [(wide(x, k), along[x]) for (x, _), k in zip(a, ks)]
    return unwrap(o, f)
def runs(pts):
    out = [0.0]
    for a, b in zip(pts, pts[1:]): out.append(out[-1] + max((Vector(b) - Vector(a)).length, .002))
    return out
def tube(points, mat, sides=6, rough=0.0):
    r_ = sum(x for _, x in points) / len(points); return strip(sanat.tube(points, mat, sides, rough), sides, lambda x, k: k * math.tau * r_ / sides, runs([q for q, _ in points]))
def branch(*a, **k):
    old, sanat.tube = sanat.tube, None; src = old
    def inner(points, mat, sides=6, rough=0.0):
        sanat.tube = src
        try: return tube(points, mat, sides, rough)
        finally: sanat.tube = inner
    sanat.tube = inner
    try: return sanat.branch(*a, **k)
    finally: sanat.tube = old
def lathe(profile, mat, sides=12, rough=0.02, freq=2.5, jag=None):
    return strip(sanat.lathe(profile, mat, sides, rough, freq, jag), sides, lambda x, k: (k - sides / 2) * math.tau * profile[x][0] / sides, runs([(a, 0, b) for a, b in profile]))
def quad4(o, w, t, along): # Dört yüzlü kiriş açılımı.
    e = (0, w, w + t, 2 * w + t, 2 * w + 2 * t); return strip(o, 4, lambda x, k: e[k], along)
def box(size, mat, pos=(0, 0, 0), rot=(0, 0, 0), rough=0.012, bevel=0.0, taper=0.0, cuts=0):
    if bevel or cuts: o = block(size, mat, rough * 1.8, cuts, bevel, taper=taper)
    else:
        z = max(range(3), key=lambda i: size[i]); i, j = (z + 1) % 3, (z + 2) % 3; vs = []
        for h in (-.5, .5):
            for a, b in ((-.5, -.5), (.5, -.5), (.5, .5), (-.5, .5)): v = [0, 0, 0]; v[z], v[i], v[j] = h * size[z], a * size[i], b * size[j]; vs.append(V(*[c * (1 - taper) if v[2] > 0 and n < 2 else c for n, c in enumerate(v)]))
        o = quad4(ham(vs, [(3, 2, 1, 0), (4, 5, 6, 7)] + [(k, (k + 1) % 4, 4 + (k + 1) % 4, 4 + k) for k in range(4)], mat), size[i], size[j], [0, size[z]])
    if rough and not cuts and not bevel:
        for v in o.data.vertices: v.co += V(R(-1, 1), R(-1, 1), R(-1, 1)) * rough
    k = max(range(3), key=lambda i: size[i]); ax = V(*[float(i == k) for i in range(3)]) # Damar uzun kenar boyunca.
    put(o, pos, rot); return nit(o, "yon", Euler(rot).to_matrix() @ ax)
def beam(a, b, w, t, mat=None, rough=0.012, roll=0.0, bend=0.0):
    """a'dan b'ye kiriş; bend: ortası bu kadar çöker."""
    a, b = Vector(a), Vector(b); d = b - a; q = d.to_track_quat('Z', 'Y') @ Quaternion((0, 0, 1), roll)
    rows = [0, .5, 1] if bend else [0, 1]
    vs = [a + d * k + V(0, 0, -bend) * (k == .5) + q @ V(x * w / 2 + R(-1, 1) * rough, y * t / 2 + R(-1, 1) * rough, 0) for k in rows for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    n = len(rows); fs = [(3, 2, 1, 0), tuple(4 * (n - 1) + k for k in range(4))]
    for r in range(n - 1): fs += [(4 * r + k, 4 * r + (k + 1) % 4, 4 * r + 4 + (k + 1) % 4, 4 * r + 4 + k) for k in range(4)]
    return nit(quad4(ham(vs, fs, mat or WOOD), w, t, [d.length * k for k in rows]), "yon", d.normalized())
def rope(points, r=0.012, mat=None, sides=3): return tube([(Vector(p), r) for p in points], mat or TWINE, sides)
def sag(a, b, drop, n=4): # Sarkan ip noktaları.
    a, b = Vector(a), Vector(b); return [a.lerp(b, k / n) - V(0, 0, drop * 4 * (k / n) * (1 - k / n)) for k in range(n + 1)]
def paper(w, h, pos, rot=(0, 0, 0), curl=0.02, mat=None, flat=False):
    """Kâğıt: -Y'ye bakar (flat: yukarı). Köşesi kalkık."""
    vs, fs = [], []
    for j in range(3):
        for i in range(3):
            x, y = (i / 2 - .5) * w, (j / 2 - .5) * h; c = curl * ((i - 1) ** 2 * (2 - j) / 2) + R(0, .004)
            vs.append(V(x, y, c) if flat else V(x, -c, y))
    for j in range(2):
        for i in range(2): a = j * 3 + i; fs.append((a, a + 1, a + 4, a + 3))
    o = put(ham(vs, fs, mat or PAPER, sharp=80), pos, rot)
    return nit(o, "yazi", pos)
def parcel(size, pos, turn=0.0, tilt=(0, 0), seal=True):
    """Koli: karton, çapraz sicim, etiket ve lacivert mühür. pos: taban ortası."""
    x, y, z = size; rot = (tilt[0], tilt[1], turn); m = Euler(rot).to_matrix(); c = Vector(pos) + V(0, 0, z / 2)
    at = lambda *p: tuple(c + m @ V(*p))
    o = [box(size, PARCEL, c, rot, .008), box((.028, y + .02, z + .02), TWINE, at(x * .08, 0, 0), rot, 0), box((x + .02, .028, z + .02), TWINE, at(0, -y * .1, 0), rot, 0)]
    if seal: o += [paper(x * .36, y * .34, at(-x * .24, -y * .28, z / 2 + .012), rot, .006, flat=True), put(lathe([(.04, 0), (.03, .02)], NAVY, 5, .003), at(x * .08, -y * .1, z / 2 + .008), rot)]
    return o
def lantern(x, y, z, s=1.0, sides=6, rich=True): # Alev merkezi z + .19 s
    o = [put(lathe([(.17 * s, 0), (.17 * s, .04 * s)], IRON, sides, 0), (x, y, z)), put(lathe([(.21 * s, 0), (.15 * s, .1 * s), (.05 * s, .22 * s), (.02 * s, .3 * s)], IRON, sides, 0), (x, y, z + .36 * s))]
    for k in range(sides):
        a = math.tau * k / sides; o.append(tube([(V(x + math.cos(a) * .15 * s, y + math.sin(a) * .15 * s, z), .014 * s), (V(x + math.cos(a) * .15 * s, y + math.sin(a) * .15 * s, z + .38 * s), .014 * s)], IRON, 3))
    return o, put(orb(.1 * s, FIRE, 2 if rich else 1, 0, scale=(1, 1, 1.35)), (x, y, z + .19 * s))
def candle(x, y, z, h, r=.05):
    return [put(lathe([(r * 1.6, 0), (r * 1.05, .025), (r, h), (r * .55, h - .012)], WAX, 7, .005), (x, y, z))], put(orb(.028, FIRE, 1, 0, scale=(.8, .8, 2)), (x, y, z + h + .055))
def straw(n, x0, x1, y0, y1, z=0.015, long=.22):
    vs, fs, isl = [], [], []
    for k in range(n):
        a = R(0, 6.28); d = V(math.cos(a), math.sin(a), 0) * R(.5, 1) * long / 2; s = V(-d.y, d.x, 0).normalized() * .011; c = V(R(x0, x1), R(y0, y1), z + R(0, .02)); e = V(0, 0, R(-.008, .03))
        i = len(vs); vs += [c - d - s, c + d - s + e, c + d + s + e, c - d + s]; fs.append((i, i + 1, i + 2, i + 3)); isl += [k % 5] * 4
    return ham(vs, fs, STRAW, isl)
def leaves(points, n, mat, size=.13, spread=.3):
    vs, fs, isl = [], [], []
    for k in range(n):
        c = Vector(random.choice(points)) + V(R(-1, 1), R(-1, 1), R(-.6, .8)) * spread; a = R(0, 6.28); t = R(-.5, .5)
        u = V(math.cos(a), math.sin(a), t) * size * R(.7, 1.2); w = V(-math.sin(a), math.cos(a), R(-.4, .4)) * size * .45
        i = len(vs); vs += [c - u, c - w - u * .1, c + u, c + w - u * .1]; isl += [k % 9] * 4
        fs.append((i, i + 1, i + 2, i + 3) if u.cross(w).z > 0 else (i + 3, i + 2, i + 1, i))
    return ham(vs, fs, mat, isl)
def tuft(points, n=5, h=.16, mat=None, spread=.05): # Ot öbeği: dik, eğik bıçaklar.
    vs, fs, isl = [], [], []
    for j, p in enumerate(points):
        for k in range(n):
            a = R(0, 6.28); c = Vector(p) + V(math.cos(a), math.sin(a), 0) * R(0, spread); hh = h * R(.6, 1.2); w = V(1, R(-.4, .4), 0) * h * .11
            i = len(vs); vs += [c - w, c + w, c + V(math.cos(a) * hh * .5, math.sin(a) * hh * .5 - .02, hh)]; fs += [(i, i + 1, i + 2)]; isl += [(j * n + k) % 7] * 3
    return ham(vs, fs, mat or HERB, isl)
def bundle(p, s=1.0, mat=None): # Ters asılı ot demeti.
    x, y, z = p; o = [put(lathe([(.02 * s, 0), (.035 * s, -.08 * s), (.03 * s, -.12 * s), (.11 * s, -.34 * s), (.05 * s, -.44 * s)][::-1], mat or HERB, 6, .018 * s, 9), (x, y, z), (R(-.1, .1), R(-.1, .1), R(0, 3))), put(lathe([(.042 * s, -.125 * s), (.045 * s, -.09 * s)], TWINE, 5, 0), (x, y, z))]
    return o
def bottle(x, y, z, s=1.0, mat=None):
    return put(lathe([(.05 * s, 0), (.058 * s, .1 * s), (.02 * s, .15 * s), (.022 * s, .2 * s)], mat or GLASS, 6, 0), (x, y, z))
def slates(top, along, down, holes=(), step=(.36, .33), lift=.045, sink=None, chance=.03, mat=None, soft=0.0):
    """Kayrak örtü. top: mahya başı, along: mahya boyu, down: saçağa inen kenar. holes: (u0,u1,v0,v1) eksik yerler."""
    top, along, down = map(Vector, (top, along, down)); n = along.cross(down).normalized(); n = n if n.z > 0 else -n; flip = along.cross(down).dot(n) < 0
    cols, rows = max(1, round(along.length / step[0])), max(1, round(down.length / step[1])); vs, fs, isl = [], [], []; k = 0
    bow = lambda u, v: n * (-soft * math.sin(math.pi * min(max(u, 0), 1)) * math.sin(math.pi * min(max(v, .15), 1) * .8))
    for r in range(rows):
        off = .5 * (r % 2)
        for c in range(-(r % 2), cols):
            u0, u1 = max((c + off) / cols, 0), min((c + 1 + off) / cols, 1); v0, v1 = r / rows - .35 / rows, (r + 1) / rows + R(-.05, .13) / rows
            um, vm_ = (u0 + u1) / 2, (r + .5) / rows
            if u1 - u0 < .2 / cols or any(a < um < b and c0 < vm_ < d for a, b, c0, d in holes) or R(0, 1) < chance: continue
            g = .012 / along.length; tw = R(-.02, .02) if R(0, 1) < .8 else R(-.07, .07)
            A, B = top + along * (u0 + g) + down * max(v0, 0) + bow(um, v0), top + along * (u1 - g) + down * max(v0, 0) + bow(um, v0)
            C, D = top + along * (u1 - g) + down * (v1 + tw) + n * lift * R(.8, 1.5) + bow(um, v1), top + along * (u0 + g) + down * (v1 - tw) + n * lift * R(.8, 1.5) + bow(um, v1)
            i = len(vs); th = -n * lift * .95; vs += [A, B, C, D, C + th, D + th]
            q = [(i + 3, i + 2, i + 1, i), (i + 5, i + 4, i + 2, i + 3), (i, i + 5, i + 3), (i + 1, i + 2, i + 4)]
            fs += q if flip else [tuple(reversed(f)) for f in q]; isl += [k] * 6; k += 1
    def f(ids): # Taşın yüzü, alnı ve yanakları tek ada.
        i = min(ids) // 6 * 6; q = [x - i for x in ids]; w = (vs[i + 1] - vs[i]).length; h = (vs[i + 3] - vs[i]).length; t = lift
        at = {0: (0, h), 1: (w, h), 2: (w, 0), 3: (0, 0), 4: (w, -t), 5: (0, -t)}
        if set(q) == {0, 5, 3}: at[5] = (-t, 0)
        if set(q) == {1, 2, 4}: at[4] = (w + t, 0)
        return [at[x] for x in q]
    return unwrap(ham(vs, fs, mat or SLATE, isl, 20), f)
def sheet(a, b, c, d, mat, nu=4, nv=3, drop=0.0, thick=0.0, wave=0.0):
    """Dört köşeli bez/tahta yüzey (a,b üst; d,c alt; dıştan bakınca a sol üst). Üst yüzü yukarı/öne bakar."""
    a, b, c, d = map(Vector, (a, b, c, d)); vs, fs = [], []
    for j in range(nv + 1):
        for i in range(nu + 1):
            u, v = i / nu, j / nv; p = a.lerp(b, u).lerp(d.lerp(c, u), v); p.z -= drop * math.sin(math.pi * u) * math.sin(math.pi * v) + (wave * math.sin(u * 9) * v); vs.append(p)
    w = nu + 1
    for j in range(nv):
        for i in range(nu): k = j * w + i; fs.append((k, k + w, k + w + 1, k + 1))
    return ham(vs, fs, mat, sharp=60)
def prism(poly, z0, z1, mat):
    n = len(poly); vs = [V(x, y, z1 + R(-.006, .006)) for x, y in poly] + [V(x, y, z0) for x, y in poly]
    fs = [tuple(range(n))] + [(k, n + k, n + (k + 1) % n, (k + 1) % n) for k in range(n)]
    return ham(vs, fs, mat)
def clip(poly, axis, lo, hi): # Dışbükey çokgeni şeride kes.
    for sign, lim in ((1, lo), (-1, -hi)):
        out = []
        for k, p in enumerate(poly):
            q = poly[(k + 1) % len(poly)]; a, b = sign * p[axis] - lim, sign * q[axis] - lim
            if a >= 0: out.append(p)
            if a * b < 0: t = a / (a - b); out.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
        poly = out
        if len(poly) < 3: return []
    return poly
def warp(objs, f):
    for o in objs:
        for v in o.data.vertices: v.co = f(v.co.copy())
    return objs

# ---------- Kayıt
parts, lights, lamps, weight = {}, {}, {}, {}
def add(name, objs, w=1.0, lit=()):
    parts[name] = join([o for o in objs if o], name); lamps[name] = lit; weight[name] = w
def glow(name, *objs): lights[name] = join(list(objs), name + "_isik")

# ===== ZEMİN: köşeler 4x4 desende ortak; komşular oturur. Köyün tek yolu: araba izi satır 1'den geçer.
jit = {(x, y): (R(-0.36, 0.36), R(-0.36, 0.36)) for x in range(4) for y in range(4)}
def corner(cx, cz, vx, vz):
    jx, jz = jit[((vx + cx) % 4, (vz + cz) % 4)]
    return (-1 + 2 * cx + jx, 1 - 2 * cz - jz)
def tiltz(o, dz, t):
    for v in o.data.vertices: v.co.z += dz + v.co.x * t[0] + v.co.y * t[1]
    return o
def lerp(a, b, t): return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
def shrink(p, d=.03):
    c = (sum(x for x, _ in p) / len(p), sum(y for _, y in p) / len(p)); return [lerp(q, c, d / max(math.dist(q, c), .1)) for q in p]
def inside(poly, x, y):
    return all((b[0] - a[0]) * (y - a[1]) - (b[1] - a[1]) * (x - a[0]) > 0 for a, b in zip(poly, poly[1:] + poly[:1]))
PLANKED, LID, STRAWED, DRAIN = {2: 0, 13: 1}, {15: (-.2, .15, -.3)}, {0: 26, 6: 14, 9: 20, 11: 30, 5: 12}, 10
for vz in range(4):
    for vx in range(4):
        i = vz * 4 + vx; q = [corner(0, 1, vx, vz), corner(1, 1, vx, vz), corner(1, 0, vx, vz), corner(0, 0, vx, vz)]
        mode, o = (vx * 7 + vz * 5 + 1) % 4, []
        if mode == 0: pieces = [q]
        elif mode == 1:
            a, b = lerp(q[0], q[1], R(0.35, 0.65)), lerp(q[3], q[2], R(0.35, 0.65)); pieces = [[q[0], a, b, q[3]], [a, q[1], q[2], b]]
        elif mode == 2:
            a, b = lerp(q[1], q[2], R(0.35, 0.6)), lerp(q[0], q[3], R(0.4, 0.65)); pieces = [[q[0], q[1], a, b], [b, a, q[2], q[3]]]
        else:
            m = (R(-0.2, 0.2), R(-0.2, 0.2)); a, b, d = lerp(q[0], q[1], R(.4, .6)), lerp(q[1], q[2], R(.4, .6)), lerp(q[3], q[0], R(.4, .6))
            pieces = [[q[0], a, m, d], [a, q[1], b, m], [d, m, b, q[2], q[3]]]
        for k, p in enumerate(pieces):
            mat = RUT if vz == 1 else (FLAG if (i + k) % 3 == 0 else COBBLE)
            if i in PLANKED and k == PLANKED[i] % len(pieces): # Çöken yer tahtayla kapatılmış; altında karanlık.
                o.append(tiltz(slab(p, R(.55, .7), FLAG), -.14, (0, 0)))
                ax = i % 2; lo, hi = min(c[ax] for c in p), max(c[ax] for c in p); n = max(3, round((hi - lo) / .27)); w = (hi - lo) / n
                for j in range(n):
                    s = clip(shrink(p), ax, lo + j * w + .012, lo + (j + 1) * w - .012)
                    if len(s) > 2: o.append(nit(tiltz(prism(s, -.10, -.012, PALE if j % 3 else WOOD), R(-.012, .012), (R(-.008, .008),) * 2), "yon", (1 - (ax == 0), 1 - (ax == 1), 0)))
            else: o.append(tiltz(slab(p, R(0.6, 0.95), mat), R(-0.06, 0.02) if vz != 1 else R(-.02, .01), (R(-0.022, 0.022), R(-0.022, 0.022))))
        if i in LID: # Koli kapağı yama: köyde taş yok, kapak çok.
            x, y, a = LID[i]; m = Euler((0, 0, a)).to_matrix()
            for j in range(4): o.append(box((.25, 1.05, .045), PALE, V(x, y, .035) + m @ V(-.39 + j * .26, 0, R(-.005, .008)), (0, 0, a + R(-.02, .02)), .006))
            for s in (-1, 1): o.append(box((1.06, .11, .035), WOOD, V(x, y, .072) + m @ V(0, s * .38, 0), (0, 0, a), .005))
            o.append(paper(.3, .22, V(x, y, .066) + m @ V(.1, .02, 0), (0, 0, a + .2), .003, flat=True))
        if i == DRAIN: # Yağmur ızgarası: su boşluğa akar.
            o.append(box((.62, .46, .03), DARK, (.1, .1, .012), (0, 0, .15), 0))
            o += [box((.66, .06, .05), IRON, (.1 - s * .035, .1 + s * .22, .02), (0, 0, .15), .003) for s in (-1, 1)] + [box((.045, .46, .045), IRON, (.1 + j * .115, .1 + j * .017, .022), (0, 0, .15), .003) for j in range(-2, 3)]
        if i in STRAWED:
            bx = R(-.5, .3), R(-.5, .3); o.append(straw(STRAWED[i], bx[0] - .35, bx[0] + .6, bx[1] - .35, bx[1] + .5, .012))
        if i in (3, 7, 12, 14): # Derz otu.
            c = lerp(q[0], q[1], R(.2, .8)); o.append(tuft([V(c[0] + R(-.2, .2), c[1] + R(.06, .14), -.03) for _ in range(4)], 5, .11))
        add(f"zemin_{i}", o, 1.0)

# ===== EVLER. Altlarında kendi kaya parçaları: köyün kıyısı böyle havada durur.
def rock(w, d, deep, n=13, roots=True):
    """Koparken ezilmiş kaya: kat kat, altı sivri; kökler boşluğa sarkar."""
    e = lambda a: max(abs(math.cos(a)), abs(math.sin(a))) ** .55
    ring_ = [(math.cos(a) * w / 2 * R(.98, 1.12) / e(a), math.sin(a) * d / 2 * R(.98, 1.12) / e(a)) for a in [math.tau * (k + R(.35, .65)) / n for k in range(n)]]
    bm = bmesh.new(); rs = []
    for pull, z in ((1, -.03), (1.04, -.12), (.99, -.34), (1.0, -deep * .32), (.74, -deep * .5), (.66, -deep * .68), (.2, -deep)):
        q = (pull < 1) * .13; rs.append([bm.verts.new((x * pull + R(-q, q), y * pull + R(-q, q), z + R(-q, q) - (.35 * R(0, 1) * deep * .3 if pull < .8 else 0))) for x, y in ring_])
    for a, b in zip(rs, rs[1:]):
        for k in range(n): bm.faces.new((a[k], b[k], b[(k + 1) % n], a[(k + 1) % n]))
    bm.faces.new(rs[0]); bm.faces.new(list(reversed(rs[-1])))
    return make(bm, ROCK, .04, 1.5, sharp=28)
def roots(w, d, deep):
    o = [tuft([V(math.cos(a) * w * .5 + R(-.1, .1), math.sin(a) * d * .5, -.04) for a in [R(3.3, 6.1) for _ in range(12)]], 4, .16)]
    for k in range(7):
        a = 3.3 + k * .42; p = V(math.cos(a) * w * .5, math.sin(a) * d * .52 - .02, -.15); b, _ = branch(p, (math.cos(a) * .35, math.sin(a) * .35, -1), R(.5, .95), .045, BARK, 3, .4, .1); o.append(b)
    return o
def walls(w, d, z0, z1, mat, y=0.0): return box((w, d, z1 - z0), mat, (0, y, (z0 + z1) / 2), rough=.03, cuts=0)
def quoins(x, y, z0, z1, s=1):
    o, z, k = [], z0, 0
    while z < z1 - .1:
        h = R(.26, .38); o.append(box((.42 if k % 2 else .28, .28 if k % 2 else .4, h * .95), STONE, (x - s * (.05 if k % 2 else 0), y, z + h / 2), (0, 0, R(-.05, .05)), .018)); z += h; k += 1
    return o
def window(x, y, z, w, h, sill=True, shut=0, rot=0.0):
    """Işıklı pencere (-Y'ye bakar). Döner: tahtalar, ışık."""
    o = [beam((x - w / 2 - .09, y - .05, z - h / 2 - .02), (x + w / 2 + .09, y - .05, z - h / 2 - .02), .1, .14), beam((x - w / 2 - .11, y - .05, z + h / 2 + .03), (x + w / 2 + .11, y - .05, z + h / 2 + .03), .11, .15)]
    o += [beam((x + s * (w / 2 + .03), y - .045, z - h / 2), (x + s * (w / 2 + .03), y - .045, z + h / 2), .09, .12) for s in (-1, 1)]
    o += [beam((x, y - .07, z - h / 2), (x, y - .07, z + h / 2), .035, .04, rough=.003), beam((x - w / 2, y - .07, z + h * .08), (x + w / 2, y - .07, z + h * .08), .035, .04, rough=.003)]
    if sill: o.append(beam((x - w / 2 - .16, y - .12, z - h / 2 - .09), (x + w / 2 + .16, y - .12, z - h / 2 - .09), .2, .05, PALE))
    for s in (-1, 1):
        if shut and (shut == 2 or s == 1): o += [box((w * .24, .035, h * R(.98, 1.04)), PALE, (x + s * (w * .5 + .1 + w * (.13 + .25 * k)), y - .06 - .02 * k, z), (0, R(-.02, .02), s * -.12), .006) for k in range(2)] + [box((w * .5, .03, .06), WOOD, (x + s * (w * .5 + .1 + w * .25), y - .1, z + t * h * .3), (0, 0, s * -.12), .003) for t in (-1, 1)]
    return o, box((w, .02, h), FIRE, (x, y - .045, z), rough=0)
def chimney(x, y, z0, z1, w=.55):
    o = [box((w, w, z1 - z0), WALL, (x, y, (z0 + z1) / 2), (0, 0, .04), .02, taper=.1), box((w * 1.12, w * 1.12, .14), STONE, (x, y, z1), (0, 0, .1), .02), box((w * .5, w * .5, .05), DARK, (x, y, z1 + .075), rough=0)]
    return o + [put(lathe([(.11, 0), (.09, .26)], COPPER, 7, .01), (x, y, z1 + .06), (.04, .06, 0))]
def deck(top, along, down): # Kayrağın altı: kara tahta ve çıtalar; taş düşen yerde görünür.
    a, b, d = map(Vector, (top, along, down)); n = b.cross(d).normalized(); n = n if n.z > 0 else -n; f = (0, 1, 2, 3) if b.cross(d).z > 0 else (3, 2, 1, 0)
    return [nit(ham([a, a + b, a + b + d, a + d], [f], WOOD), "yon", d.normalized())] + [beam(a + d * k + n * .02, a + b + d * k + n * .02, .05, .04, PALE) for k in (.18, .36, .54, .72, .9)]
def studs(x0, x1, y, z0, z1, n, holes=()): # Duvardan taşan iri taşlar.
    o = []
    while len(o) < n:
        x, z = R(x0, x1), R(z0, z1)
        if not any(a < x < b and c < z < d for a, b, c, d in holes): o.append(box((R(.22, .4), .12, R(.14, .22)), STONE, (x, y, z), (0, R(-.08, .08), 0), .015, .02))
    return o
def crook(lean, sway=.05, twist=0.0):
    def f(p):
        if p.z <= 0: return p
        t = p.z; a = twist * t; x, y = p.x * math.cos(a) - p.y * math.sin(a), p.x * math.sin(a) + p.y * math.cos(a)
        return V(x + lean * t + sway * math.sin(t * 1.25), y + .02 * math.sin(t * 1.7), p.z + .035 * math.sin(p.x * 1.3 + 1) * min(t, 1))
    return f

def ev_0():
    """Koli deposu: son kurye karakolu. Kimse gelip almadığı için koliler dışarı taşmış; makara hâlâ yük çekiyor."""
    o, l = [rock(4.3, 3.5, 2.0), *roots(4.3, 3.5, 2)], []
    o += [walls(3.3, 2.5, 0, 2.15, WALL, .1), *quoins(-1.65, -1.12, 0, 2.1, -1), *quoins(1.65, -1.12, 0, 2.1, 1), *studs(.45, 1.5, -1.14, .2, 2.0, 5, [(.6, 1.45, -1, 1.75)]), tuft([V(R(-1.9, -1.2), R(-1.7, -1.3), -.02) for _ in range(9)], 5, .2)]
    # Ardına kadar açık ambar ağzı: kapak yukarı dayalı, içeride sıcak ışık ve raflar.
    l.append(box((1.5, .02, 1.42), FIRE, (-.55, -1.2, 1.12), rough=0))
    o += [beam((-1.4, -1.2, .2), (-1.4, -1.2, 1.95), .16, .18), beam((.3, -1.2, .2), (.3, -1.2, 1.95), .16, .18), beam((-1.6, -1.22, 1.95), (.5, -1.22, 1.95), .2, .2), box((1.95, .5, .1), PALE, (-.55, -1.38, .5), rough=.012), beam((-1.3, -1.45, 0), (-1.3, -1.45, .48), .1, .1), beam((.2, -1.45, 0), (.2, -1.45, .48), .1, .1)]
    o += parcel((.5, .3, .4), (-1.05, -1.36, .55), .1) + parcel((.36, .28, .28), (-.55, -1.36, .55), -.15) + parcel((.34, .26, .5), (.02, -1.34, .55), .05) + parcel((.3, .24, .22), (-1.02, -1.34, .95), .3)
    o += [box((.04, .3, 1.35), WOOD, (-.32, -1.22, 1.2), rough=.004), box((1.4, .14, .04), WOOD, (-.55, -1.2, 1.42), rough=.004)] + parcel((.3, .12, .22), (-.95, -1.22, 1.44), 0, seal=False) + parcel((.22, .12, .3), (.0, -1.22, 1.44), 0, seal=False)
    for k in range(5): o.append(box((.33, .04, .72), PALE if k % 2 else WOOD, (-1.22 + k * .335, -1.52, 2.05), (-1.12, 0, 0), .008))
    o += [beam((-1.3, -1.25, 1.25), (-1.3, -1.8, 1.9), .05, .05), beam((.2, -1.25, 1.25), (.2, -1.8, 1.9), .05, .05)]
    # Küçük kapı + kurye borusu tabelası.
    o += [box((.72, .08, 1.5), WOOD, (1.02, -1.19, .82), rough=.01), box((.9, .16, .14), STONE, (1.02, -1.2, .05), rough=.015), beam((.62, -1.22, 1.62), (1.42, -1.22, 1.62), .14, .14)] + [box((.7, .03, .07), IRON, (1.02, -1.24, z), rough=.004) for z in (.45, 1.25)]
    # Üst kat: öne taşan ahşap iskelet ve sıva.
    zt = 3.65; o += [walls(3.5, 2.8, 2.25, zt, PLASTER, -.02), beam((-1.85, -1.42, 2.22), (1.85, -1.42, 2.22), .24, .24, bend=.05), beam((-1.85, -1.42, zt), (1.85, -1.42, zt), .2, .2)]
    o += [beam((x, -1.44, 2.3), (x + R(-.05, .05), -1.44, zt - .05), .16, .13) for x in (-1.72, -.62, .62, 1.72)] + [beam((-1.66, -1.43, 2.35), (-.7, -1.43, zt - .1), .12, .1), beam((1.66, -1.43, 2.35), (.7, -1.43, zt - .1), .12, .1)]
    for s in (-1, 1): o += [beam((s * 1.76, -1.4, 2.22), (s * 1.76, 1.3, 2.22), .18, .2), beam((s * 1.76, -.1, 2.3), (s * 1.76, -.1, zt), .13, .13), beam((s * 1.2, -1.15, 1.75), (s * 1.2, -1.42, 2.15), .13, .13)]
    w, g = window(0, -1.44, 2.98, .82, .82, shut=2); o += w; l.append(g)
    # Alınlık + çatı (mahya y ekseninde).
    zr = 5.25; o.append(ham([V(-1.8, -1.42, zt), V(1.8, -1.42, zt), V(0, -1.42, zr), V(-1.8, 1.4, zt), V(1.8, 1.4, zt), V(0, 1.4, zr)], [(0, 1, 2), (4, 3, 5)], PLASTER)); o += deck((0, -1.4, zr - .1), (0, 2.8, 0), (1.8, 0, -1.6)) + deck((0, -1.4, zr - .1), (0, 2.8, 0), (-1.8, 0, -1.6))
    o += [beam((-.95, -1.45, zt + .05), (-.95, -1.45, 4.4), .12, .1), beam((.95, -1.45, zt + .05), (.95, -1.45, 4.4), .12, .1), beam((-1.0, -1.45, 4.35), (1.0, -1.45, 4.35), .13, .11)]
    w, g = window(0, -1.44, 3.98, .5, .44, sill=False); o += w; l.append(g)
    for s in (-1, 1):
        o.append(slates((0, -1.85, zr + .12), (0, 3.4, 0), (s * 2.15, 0, -1.95), holes=[(.55, .72, .3, .55)] if s > 0 else [(0, .12, .7, .9), (.7, .85, .1, .3)], soft=.12))
        o.append(beam((0, -1.82, zr + .06), (s * 2.12, -1.82, zr - 1.85), .16, .1, PALE)) # Saçak tahtası.
    o += [box((.22, 3.42, .12), SLATE, (0, -.15, zr + .17), rough=.02, cuts=2)] + chimney(1.0, .7, 3.9, 5.6)
    # Makara: yük ağda asılı.
    o += [beam((0, -1.3, 4.72), (0, -2.35, 4.78), .15, .17), beam((0, -1.45, 4.3), (0, -2.0, 4.7), .09, .09), put(lathe([(.17, -.03), (.13, -.02), (.13, .02), (.17, .03)], IRON, 9, 0), (0, -2.2, 4.5), (0, math.pi / 2, 0)), rope([(0, -2.2, 4.72), (0, -2.2, 4.6)], .02, IRON), rope([(0, -2.37, 4.5), (.02, -2.38, 3.6), (0, -2.36, 2.75)], .016), rope([(0, -2.03, 4.5), (.3, -1.7, 3.0), (.52, -1.3, 1.5)], .014)]
    o += parcel((.5, .42, .38), (0, -2.36, 2.18), .5) + [rope([(sx * .24, -2.36 + sy * .2, 2.55), (0, -2.36, 2.78)], .011) for sx in (-1, 1) for sy in (-1, 1)]
    # Kapı önü yığını.
    o += parcel((.62, .5, .42), (1.62, -1.62, 0), .2) + parcel((.44, .4, .32), (1.66, -1.6, .42), -.25) + parcel((.36, .3, .24), (1.15, -1.75, 0), .5) + [straw(14, .7, 1.9, -1.95, -1.4, .0)]
    q, f = lantern(1.52, -1.42, 1.72, .62, 5, False); o += q + [rope([(1.52, -1.42, 2.2), (1.52, -1.42, 2.13)], .012, IRON)]; l.append(f)
    c = crook(.035, .05); warp(o, c); warp(l, c)
    add("ev_0", o, .8, [(-.5, -1.75, 1.1, 1.5), (0.05, -1.9, 3.1, .8), (1.6, -1.6, 1.8, .7)]); glow("ev_0", *l)
ev_0()

def ev_1():
    """Şifacının evi: köyün tek ocağı hiç sönmez. İmbik borusu bacadan fıçıya damlar; otlar saçakta kurur."""
    o, l = [rock(4.7, 3.5, 1.8), *roots(4.7, 3.5, 2)], []
    o += [walls(3.9, 2.4, 0, 2.3, WALL, .15), *quoins(-1.95, -1.02, 0, 1.95, -1), *quoins(1.95, -1.02, 0, 1.95, 1), beam((-2.05, -1.08, 2.28), (2.05, -1.08, 2.28), .2, .2, bend=.05)] + studs(-1.8, 1.8, -1.05, .2, 2.05, 13, [(-1.0, .3, -1, 2.1), (.3, 1.6, .5, 1.75), (-1.85, -1.0, .5, 1.75)]) + [tuft([V(R(-2.1, 2.1), R(-1.6, -1.25), -.02) for _ in range(16)], 5, .2)]
    # Kapı: yuvarlak başlı, yarısı camlı.
    o += [box((.8, .1, 1.35), PALE, (-.35, -1.07, .72), rough=.01), put(lathe([(.4, -.05), (.4, .05)], PALE, 12, .004), (-.35, -1.07, 1.38), (math.pi / 2, 0, 0)), box((1.0, .34, .13), STONE, (-.35, -1.22, .05), rough=.02)] + [box((.76, .03, .06), IRON, (-.35, -1.13, z), rough=.004) for z in (.4, 1.15)]
    for k in range(7):
        a = math.pi * k / 6; o.append(box((.2, .2, .22), STONE, (-.35 + math.cos(a) * .52, -1.08, 1.4 + math.sin(a) * .5), (0, math.pi / 2 - a, 0), .015))
    o += [box((.18, .2, .3), STONE, (-.35 + s * .52, -1.08, .22 + k * .33), rough=.015) for s in (-1, 1) for k in range(4)]
    l.append(put(lathe([(.17, -.02), (.17, .02)], FIRE, 8, 0), (-.35, -1.12, 1.42), (math.pi / 2, 0, 0))); o += [beam((-.52, -1.15, 1.42), (-.18, -1.15, 1.42), .03, .02, rough=0), beam((-.35, -1.15, 1.25), (-.35, -1.15, 1.59), .03, .02, rough=0)]
    for x, w in ((.95, 1.05), (-1.4, .62)):
        q, g = window(x, -1.06, 1.22, w, .72, shut=1 if x < 0 else 0); o += q; l.append(g)
        o.append(box((w + .3, .26, .2), WOOD, (x, -1.25, .66), rough=.01)); o.append(leaves([V(x + t * w * .5, -1.27, .82) for t in (-1, -.5, 0, .5, 1)], 26, HERB, .11, .13)); o.append(leaves([V(x + t * w * .45, -1.3, .9) for t in (-.9, 0, .6)], 9, BLOOM, .07, .14))
    o += [bottle(.62 + k * .2, -1.2, .79, .9 + .2 * (k % 2), [GLASS, COPPER, GLASS][k % 3]) for k in range(4)]
    # Saçak ipinde ot demetleri.
    o.append(rope(sag((-1.95, -1.42, 2.22), (1.95, -1.42, 2.22), .08, 6), .014))
    for k, x in enumerate((-1.7, -1.3, -.95, .15, .55, .95, 1.35, 1.72)): o += bundle((x, -1.42, 2.17 - .03 * (k % 2)), R(.85, 1.1), [HERB, BLOOM, HERB, LEAF][k % 4])
    # Çatı: mahya x boyunca, ortası çökük, yosunlu. Çatı penceresi.
    zr, ze = 4.65, 2.42
    o += [ham([V(-1.95, -1.05, 2.3), V(-1.95, 1.35, 2.3), V(-1.95, .15, zr - .1), V(1.95, -1.05, 2.3), V(1.95, 1.35, 2.3), V(1.95, .15, zr - .1)], [(1, 0, 2), (3, 4, 5)], PLASTER)] + deck((-2.1, .0, zr - .3), (4.2, 0, 0), (0, -1.35, (ze - zr) * .8))
    o += [slates((-2.3, .15, zr), (4.6, 0, 0), (0, -1.68, ze - zr), holes=[(.37, .58, .3, .64), (.78, .88, .55, .7)], soft=.2, step=(.37, .34)), slates((2.3, .15, zr), (-4.6, 0, 0), (0, 1.8, ze - zr), step=(.75, .7), chance=0), box((4.66, .26, .13), SLATE, (0, .15, zr + .04), rough=.03, cuts=3)]
    for s in (-1, 1): o += [beam((s * 2.27, .15, zr - .05), (s * 2.27, -1.53, ze - .05), .1, .17, PALE), beam((s * 1.97, -1.06, 2.4), (s * 1.97, .1, zr - .3), .12, .13)]
    dx, dy, dz = -.12, -.95, 3.35 # Çatı penceresi
    o += [box((1.05, 1.3, 1.0), PLASTER, (dx, dy + .62, dz), rough=.015), ham([V(dx - .52, dy - .03, dz + .5), V(dx + .52, dy - .03, dz + .5), V(dx, dy - .03, dz + .98)], [(0, 1, 2)], PLASTER)] + [beam((dx + s * .5, dy - .05, dz - .5), (dx + s * .5, dy - .05, dz + .5), .11, .1) for s in (-1, 1)] + [beam((dx - .56, dy - .05, dz + .5), (dx + .56, dy - .05, dz + .5), .11, .1)]
    for s in (-1, 1): o += [slates((dx, dy - .25, dz + 1.05), (0, 1.55, 0), (s * .78, 0, -.68), step=(.34, .3), chance=0), beam((dx, dy - .24, dz + 1.02), (dx + s * .76, dy - .24, dz + .36), .1, .07, PALE)]
    q, g = window(dx, dy - .04, dz - .02, .58, .62, sill=True); o += q; l.append(g)
    # Eğri baca + bakır imbik + fıçı.
    o += chimney(1.35, .55, 2.9, 5.3, .62)
    o += [tube([(V(1.1, .25, 4.75), .06), (V(1.75, -.4, 4.62), .06), (V(2.45, -.75, 3.9), .055), (V(2.5, -.9, 3.0), .05), (V(2.42, -1.05, 1.75), .05), (V(2.42, -1.2, 1.32), .045)], COPPER, 6), put(lathe([(.16, 1.0), (.27, 1.1), (.28, 1.3), (.14, 1.5), (.06, 1.62)], COPPER, 9, .006), (2.42, -1.2, .02)), put(lathe([(.24, 0), (.3, .25), (.29, .62), (.23, .82)], WOOD, 9, .01), (2.42, -1.2, .02))] + [put(lathe([(.31, z), (.31, z + .06)], IRON, 9, 0), (2.42, -1.2, .02)) for z in (.18, .6)]
    o += [tube([(V(2.42, -1.44, .95), .02), (V(2.42, -1.62, .9), .02), (V(2.42, -1.66, .6), .018)], COPPER, 4), put(lathe([(.1, 0), (.12, .2)], GLASS, 7, .004), (2.42, -1.68, .02))]
    q, f = lantern(-.98, -1.38, 1.5, .6, 5, False); o += q + [beam((-.98, -1.05, 1.98), (-.98, -1.45, 1.98), .05, .05, IRON, 0)]; l.append(f)
    c = crook(-.03, .05); warp(o, c); warp(l, c)
    add("ev_1", o, .8, [(.95, -1.6, 1.2, 1.2), (-1.05, -1.6, 1.55, 1.2), (dx, -1.4, 3.4, .7)]); glow("ev_1", *l)
ev_1()

def ev_2():
    """Yarısı boşluğa giden ev: komşular kirişle payandaladı, deliğe branda gerdi. Pencerede ışık var; sahibi gitmedi."""
    o, l = [rock(4.2, 3.4, 1.7), *roots(4.2, 3.4, 2)], []
    # Sol yarı ayakta; sağ yarının duvarı basamak basamak yıkık.
    o += [box((2.1, 2.4, 2.3), WALL, (-.8, .1, 1.15), rough=.03), *quoins(-1.85, -1.08, 0, 2.25, -1), *studs(-1.75, .15, -1.08, .15, 2.1, 9, [(-.85, .3, -1, 1.7), (-1.7, -.8, .75, 1.75)]), tuft([V(R(-1.9, 1.6), R(-1.65, -1.3), -.02) for _ in range(14)], 5, .22)]
    for k, h in enumerate((1.75, 1.3, .75, .35)): o.append(box((.42, 2.3 - .15 * k, h), WALL, (.42 + k * .4, .12, h / 2), (0, R(-.03, .03), R(-.03, .03)), .05))
    o += [box((R(.3, .5), .35, R(.2, .3)), STONE, (.35 + k * .42, R(-1.0, -.8), [1.85, 1.4, .85, .45][k]), (R(-.2, .2), R(-.2, .2), R(-.4, .4)), .03) for k in range(4)]
    zt = 3.6; o += [box((2.2, 2.6, zt - 2.35), PLASTER, (-.85, 0, (2.35 + zt) / 2), rough=.02), beam((-1.98, -1.33, 2.32), (.95, -1.33, 2.22), .22, .22, bend=.06), beam((-1.98, -1.33, zt), (.35, -1.33, zt - .04), .18, .18)]
    o += [beam((x, -1.34, 2.38), (x + .04, -1.34, zt - .04), .15, .12) for x in (-1.88, -1.05, .2)] + [beam((-1.82, -1.33, 2.42), (-1.15, -1.33, zt - .1), .11, .1)]
    q, g = window(-.42, -1.34, 2.98, .66, .72, shut=1); o += q; l.append(g)
    q, g = window(-1.25, -1.1, 1.25, .6, .62); o += q; l.append(g)
    o += [box((.7, .08, 1.45), WOOD, (-.32, -1.1, .74), rough=.01), beam((-.75, -1.13, 1.52), (.12, -1.13, 1.52), .13, .13), box((.6, .03, .13), PALE, (-.32, -1.17, .95), (0, .5, 0), .005), box((.6, .03, .13), PALE, (-.3, -1.18, .6), (0, -.4, 0), .005)]
    # Çatı: sol yüzde kayrak, sağda çıplak mertek ve branda.
    zr = 5.0; rx = -.3
    o += [ham([V(-1.95, -1.32, zt), V(.25, -1.32, zt), V(rx, -1.32, zr), V(-1.95, 1.3, zt), V(.25, 1.3, zt), V(rx, 1.3, zr)], [(0, 1, 2), (4, 3, 5)], PLASTER), *deck((rx, -1.4, zr - .15), (0, 2.8, 0), (-1.8, 0, -1.52)), slates((rx, -1.7, zr + .1), (0, 3.2, 0), (-2.05, 0, -1.72), holes=[(.05, .2, .4, .6), (.5, .7, .6, .8)], chance=.06, soft=.1)]
    o += [beam((rx, -1.68, zr + .03), (-2.32, -1.68, zr - 1.66), .16, .1, PALE), beam((rx, -1.75, zr), (rx, 1.45, zr + .02), .17, .17, bend=.07)]
    for k, (y, r) in enumerate(((-1.6, 1.0), (-1.0, .62), (-.4, .95), (.2, .5), (.8, .8), (1.35, .4))): o.append(beam((rx, y, zr), (rx + 1.9 * r, y + R(-.05, .05), zr - 1.62 * r), .12, .11))
    o += [slates((rx + .1, -.95, zr + .02), (0, 1.5, 0), (.75, 0, -.64), chance=.25), sheet((rx + .3, .1, zr - .02), (rx + .3, 1.5, zr - .02), (1.6, 1.45, 3.62), (1.65, -.15, 3.55), MUSTARD, 4, 4, .06, wave=.05)]
    if (o[-1].data.polygons[0].normal.z) < 0: o[-1].data.flip_normals()
    o += [rope([(1.65, -.15, 3.55), (1.95, -.6, 1.2), (2.0, -.7, .1)], .014), rope([(1.6, 1.45, 3.62), (2.05, 1.3, .3)], .014)] + chimney(-1.25, .75, 3.9, 5.35, .5)
    # Payandalar: kalın kirişler, takozlar, demir kuşak.
    for x0, y0, x1, z1 in ((1.75, -1.75, .3, 3.45), (.85, -1.95, .1, 2.35)):
        o += [beam((x0, y0, .05), (x1, -1.42, z1), .2, .2, PALE), box((.45, .4, .14), WOOD, (x0 + .05, y0, .06), (0, 0, .2), .02)]
    o += [beam((2.1, .3, .05), (.55, .3, 3.3), .2, .2, PALE), box((.42, .42, .14), WOOD, (2.12, .3, .06), rough=.02), beam((.55, -1.5, 1.72), (1.38, -1.72, 1.12), .1, .1, PALE), put(lathe([(.17, -.05), (.17, .05)], IRON, 6, 0), (.32, -1.44, 3.36), (.1, .65, 0))]
    # Yıkıntı: kiriş, kayrak ve yarım kalan bir sandalye.
    o += [box((R(.25, .5), R(.25, .45), R(.18, .32)), STONE, (R(.55, 1.9), R(-1.4, -.95), .1), (R(-.4, .4), R(-.4, .4), R(0, 3)), .04) for _ in range(6)] + [beam((.7, -1.25, .3), (1.95, -1.1, .12), .14, .14)] + [box((.34, .3, .03), SLATE, (R(.6, 1.9), R(-1.65, -1.2), R(.03, .2)), (R(-.3, .3), R(-.3, .3), R(0, 3)), .01) for _ in range(6)]
    q, f = lantern(.0, -1.62, 1.72, .6, 5, False); o += q + [beam((0, -1.2, 2.2), (0, -1.68, 2.2), .05, .05, IRON, 0)]; l.append(f)
    c = crook(-.045, .07); warp(o, c); warp(l, c)
    add("ev_2", o, .8, [(-1.2, -1.5, 1.2, .9), (-.4, -1.8, 3.0, .9), (-.1, -1.9, 1.8, 1.1)]); glow("ev_2", *l)
ev_2()

# ===== KİŞİLERİN YERLERİ
def tezgah():
    """Satıcı Hüsnü: sahibi çıkmayan kolileri açıp satar. Terazinin bir kefesinde taş var; hile herkesçe bilinir."""
    o = [box((.42, 1.0, .06), PALE if k % 2 else WOOD, (-1.05 + k * .42, -.32, .9), (0, 0, R(-.01, .01)), .008) for k in range(6)]
    o += [beam((x, y, 0), (x, y, .88), .1, .1) for x in (-1.15, 1.15) for y in (-.72, .1)] + [box((2.5, .05, .22), WOOD, (0, -.78, .74), rough=.01)]
    for k in range(5): o.append(sheet((-1.22 + k * .49, -.835, .9), (-.73 + k * .49, -.835, .9), (-.73 + k * .49, -.87, .3 + R(-.06, .06)), (-1.22 + k * .49, -.87, .3 + R(-.06, .06)), NAVY if k % 2 else MUSTARD, 2, 2))
    # Direkler ve çizgili tente: geriye çekik, mallar yukarıdan görünür.
    o += [beam((s * 1.25, .72, 0), (s * 1.27, .74, 2.62), .11, .11) for s in (-1, 1)] + [beam((s * 1.25, -.28, 0), (s * 1.24, -.3, 2.2), .1, .1) for s in (-1, 1)] + [beam((-1.38, .74, 2.6), (1.38, .74, 2.6), .1, .1, bend=.03), beam((-1.38, -.3, 2.2), (1.38, -.3, 2.2), .1, .1, bend=.03)]
    for k in range(6):
        x = -1.4 + k * .467; m = NAVY if k % 2 else MUSTARD
        o += [sheet((x, .8, 2.7), (x + .467, .8, 2.7), (x + .467, -.42, 2.28), (x, -.42, 2.28), m, 2, 3, .07), sheet((x, -.42, 2.28), (x + .467, -.42, 2.28), (x + .43, -.46, 2.02 + R(-.03, .03)), (x + .04, -.46, 2.02 + R(-.03, .03)), m, 2, 1)]
    o.append(sheet((.42, .3, 2.505), (.78, .3, 2.505), (.75, -.02, 2.4), (.4, -.02, 2.4), SACK, 1, 1)) # Yama
    # Terazi: sol kefe ağır.
    o += [put(lathe([(.14, 0), (.12, .03), (.025, .06), (.02, .5), (.035, .53)], COPPER, 7, 0), (.1, -.42, .93)), beam((-.2, -.42, 1.36), (.4, -.42, 1.47), .03, .025, COPPER, 0)]
    for x, z in ((-.2, 1.36), (.4, 1.47)): o += [rope([(x, -.42, z), (x + s * .1, -.42, z - .24)], .006, IRON) for s in (-1, 1)] + [put(lathe([(.05, 0), (.13, .035)], COPPER, 8, 0), (x, -.42, z - .26))]
    o += [put(orb(.07, STONE, 1, .01), (-.2, -.42, 1.17)), put(lathe([(.03, 0), (.03, .05)], IRON, 6, 0), (.4, -.42, 1.25))]
    # Mallar
    o += [bottle(-1.05 + k * .13, -.6 + .1 * (k % 2), .93, 1.2 + .3 * (k % 2), [GLASS, COPPER, BLOOM][k % 3]) for k in range(4)]
    o += [box((.36, .3, .07), [MUSTARD, NAVY, SACK][k], (-.75, -.22, .97 + k * .075), (0, 0, R(-.12, .12)), .012) for k in range(3)]
    o += parcel((.34, .28, .2), (.82, -.2, .93), .3) + [box((.3, .24, .07), NAVY, (.78, -.6, .97), (0, 0, -.25), .005), paper(.26, .2, (.78, -.6, 1.012), (0, 0, -.25), .004, flat=True)]
    o += [put(lathe([(.17, 0), (.18, .05), (.14, .15), (.05, .21), (.02, .23)], IRON, 9, .004), (.35, -.12, .93)), put(lathe([(.19, 0), (.19, .03)], COPPER, 9, 0), (.35, -.12, .95))] # Sahibi dönmeyen kuryenin miğferi.
    o += [put(lathe([(.028, 0), (.028, .012 * (2 + k % 3))], COPPER, 6, 0), (.52 + .06 * k, -.72 + .05 * (k % 2), .93)) for k in range(4)]
    # Tente kirişinde sallananlar.
    for x, m in ((-.95, COPPER), (-.62, IRON)): o += [rope([(x, -.3, 2.15), (x, -.3, 1.95)], .008), put(lathe([(.13, 0), (.15, .03), (.15, .05)], m, 8, 0), (x, -.32, 1.8), (math.pi / 2 - .15, 0, 0))]
    o += bundle((-.3, -.3, 2.14), .8) + [rope([(.75, -.3, 2.15), (.75, -.3, 1.95)], .008), put(lathe([(.03, .2), (.1, .1), (.09, .02), (.03, 0)][::-1], SACK, 7, .01), (.75, -.3, 1.76))]
    q, f = lantern(1.12, -.42, 1.62, .7, 6); o += q + [rope([(1.12, -.42, 2.2), (1.12, -.42, 2.07)], .01, IRON)]
    o += [box((.55, .45, .4), PALE, (-.55, .3, .2), (0, 0, .2), .01)] + parcel((.4, .34, .28), (.5, .35, 0), -.3) + [straw(12, -1.2, 1.2, -1.05, -.8, 0)]
    add("tezgah", o, 1.25, [(1.0, -.55, 1.7, 1.3), (-.2, -.9, 1.9, .5), (0, 0, 0, 0)]); glow("tezgah", f)
tezgah()

def kazan():
    """Şifacı Nermin: ateş gün batınca yakılır, gece boyu herkese bir kepçe düşer. Rafta eksik şişe: son kurye götürdü."""
    o, f = [], []
    apex = V(0, .05, 2.0)
    for k in range(3):
        a = -math.pi / 2 + .5 + k * math.tau / 3; foot = V(math.cos(a) * .78, math.sin(a) * .7, 0); o.append(tube([(foot, .045), (apex + (apex - foot) * .1, .035)], WOOD, 5)); nit(o[-1], "yon", (apex - foot).normalized())
    o += [put(lathe([(.07, -.07), (.075, .07)], TWINE, 6, .01), apex), tube([(apex, .018), (V(0, .03, 1.45), .018)], IRON, 4)]
    o.append(put(lathe([(.16, 0), (.36, .09), (.46, .28), (.43, .5), (.36, .6), (.42, .66), (.35, .66), (.32, .56)], IRON, 14, .006), (0, 0, .42)))
    o.append(put(lathe([(.345, 0), (.345, .01)], GLASS, 12, 0), (0, 0, 1.0))) # Şurup
    o += [put(orb(.035, BLOOM if k % 2 else HERB, 1, .004), (R(-.2, .2), R(-.2, .2), 1.02)) for k in range(5)]
    o += [tube([(V(s * .43, 0, 1.0), .016), (V(s * .32, .01, 1.32), .016), (V(0, .03, 1.47), .016)], IRON, 4) for s in (-1, 1)] + [tube([(V(.1, -.1, .98), .018), (V(.42, -.38, 1.5), .016)], PALE, 4)]
    for k in range(9):
        a = math.tau * k / 9 + .2; o.append(box((R(.2, .28), R(.17, .22), R(.14, .22)), STONE, (math.cos(a) * .56, math.sin(a) * .54, .08), (R(-.1, .1), R(-.1, .1), a), .02))
    for k in range(5):
        a = math.tau * k / 5 + .5; o.append(beam((math.cos(a) * .5, math.sin(a) * .5, .12), (math.cos(a) * .05, math.sin(a) * .05, .2), .1, .1, WOOD)); 
    f += [put(orb(R(.05, .09), FIRE, 1, .01, scale=(1, 1, .6)), (R(-.27, .27), R(-.27, .27), .12)) for _ in range(9)] + [put(orb(.09, FIRE, 1, .015, scale=(.7, .7, 2.0)), (x, y, .3)) for x, y in ((-.12, -.15), (.14, -.05), (0, .15))]
    # Şişe rafı
    x0 = 1.12
    o += [beam((x0 + s * .38, .22, 0), (x0 + s * .38, .22, 1.35), .07, .09) for s in (-1, 1)] + [box((.82, .3, .04), PALE, (x0, .16, z), rough=.006) for z in (.3, .72, 1.14)] + [beam((x0 - .42, .3, .5), (x0 + .42, .3, 1.0), .05, .03)]
    for r, z in enumerate((.32, .74, 1.16)):
        for k in range(5):
            if (r, k) == (2, 2): continue # Eksik şişe
            o.append(bottle(x0 - .3 + k * .15, .1 + R(-.02, .03), z, R(1.0, 1.5) if r < 2 else 1.3, [GLASS, BLOOM, COPPER, HERB, GLASS][(k + r) % 5]))
    o += bundle((x0 + .46, .16, 1.2), .8, BLOOM) + bundle((.36, .12, 1.55), .7) + [put(lathe([(.09, 0), (.13, .08), (.12, .1)], STONE, 8, .004), (.74, -.48, 0)), tube([(V(.72, -.46, .06), .025), (V(.86, -.5, .26), .018)], PALE, 5)]
    o += [put(lathe([(.2, 0), (.22, .24), (.2, .26)], WOOD, 8, .006), (-.95, -.2, 0)), put(lathe([(.225, .14), (.228, .18)], IRON, 8, 0), (-.95, -.2, 0)), put(lathe([(.18, 0), (.18, .01)], GLASS, 8, 0), (-.95, -.2, .24))]
    add("kazan", o, 1.35, [(0, 0, .28, 1.4), (.35, -.45, .3, .4), (-.35, -.45, .3, .4)]); glow("kazan", *f)
kazan()

def kursu():
    """Bilge Rıfat: her gece adaların kaymasını ölçer, kitaba yazar. Mum dibi kalmış; hesap bitmiyor."""
    o, f = [], []
    o += [box((.95, .8, .14), STONE, (0, 0, .07), (0, 0, .05), .015, .02), box((.7, .56, .1), WOOD, (0, .02, .19), rough=.01), box((.34, .3, .85), WOOD, (0, .06, .62), rough=.012, taper=-.15)] + [beam((s * .3, .02, .24), (s * .12, .06, .85), .07, .09, PALE) for s in (-1, 1)]
    m = Euler((.42, 0, 0)); M = m.to_matrix(); at = lambda x, y, z: V(0, 0, 1.12) + M @ V(x, y, z)
    o += [box((.98, .66, .06), PALE, at(0, 0, 0), m, .008), box((1.0, .05, .08), WOOD, at(0, -.32, .05), m, .006), box((.74, .5, .035), NAVY, at(0, .0, .045), m, .004)]
    for s in (-1, 1): # Açık kitap: iki kabarık sayfa bloğu.
        vs, fs = [], []
        for j in range(2):
            for i in range(5): x = i / 4; vs.append(at(s * x * .34, (-.21, .21)[j], .07 + .07 * math.sin(math.pi * min(x * 1.25 + .1, 1)) * (1 - x * .4)))
        for i in range(4): fs.append((i, i + 1, i + 6, i + 5) if s > 0 else (i + 1, i, i + 5, i + 6))
        n = len(vs); vs += [at(s * .34, -.21, .06), at(s * .34, .21, .06), at(0, -.21, .06)]
        fs += [(4, n, n + 1, 9) if s > 0 else (n, 4, 9, n + 1), tuple([n + 2, n] + list(range(4, -1, -1))) if s > 0 else tuple(list(range(5)) + [n, n + 2])]
        o.append(nit(ham(vs, fs, PAPER, sharp=50), "yazi", (s * .1, 0, 0)))
    o.append(sheet(at(.03, .2, .15), at(.07, .2, .15), at(.08, -.36, .1), at(.04, -.36, .1), MUSTARD, 1, 4)) # Ayraç
    # Yıldız haritası: arkada askıda.
    o += [beam((-.72, .55, 0), (-.7, .52, 2.35), .08, .08), beam((.72, .55, 0), (.7, .52, 2.3), .08, .08), beam((-.85, .5, 2.28), (.85, .5, 2.22), .08, .08), sheet((-.62, .45, 2.24), (.62, .45, 2.2), (.6, .42, 1.12), (-.61, .4, 1.08), STAR, 5, 4, wave=.015)]
    nit(o[-1], "yazi", (.12, .43, 1.6)); pts = [(-.4, .425, 1.35), (-.22, .43, 1.72), (.12, .425, 1.6), (.36, .435, 1.95), (.45, .42, 1.42)]
    o += [rope(pts, .007, PAPER)] + [put(orb(.022, COPPER, 1, 0), p) for p in pts] + [paper(.14, .1, (-.36, .41, 1.98), (0, .1, 0), .01), beam((-.7, .4, 1.09), (.7, .42, 1.11), .05, .05, PALE)] + [rope([(s * .5, .5, 2.25), (s * .5, .44, 2.2)], .01) for s in (-1, 1)]
    # Pirinç gök küresi (sağda) ve dürbün.
    cx, cy = .78, -.1; o += [box((.42, .4, .5), WOOD, (cx, cy, .25), (0, 0, .2), .012), put(lathe([(.1, 0), (.03, .05), (.025, .16)], COPPER, 7, 0), (cx, cy, .5))]
    for t in ((0, 0, 0), (1.2, 0, .4), (.5, 1.2, 0)):
        o.append(put(tube([(V(math.cos(a) * .19, math.sin(a) * .19, 0), .011) for a in [math.tau * k / 12 for k in range(13)]], COPPER, 3), (cx, cy, .82), t))
    o.append(put(orb(.07, NAVY, 1, 0), (cx, cy, .82)))
    c, g = candle(.36, .14, 1.27, .1, .045); o += c + [put(lathe([(.08, 0), (.09, .015)], COPPER, 7, 0), (.36, .14, 1.255))]; f.append(g)
    c, g = candle(-.62, -.2, .47, .2, .05); o += c; f.append(g); c, g = candle(-.5, -.28, .47, .1, .045); o += c; f.append(g)
    for k in range(5): o.append(box((R(.32, .42), R(.26, .32), .09), [NAVY, MUSTARD, WOOD, SACK, NAVY][k], (-.6 + R(-.02, .02), -.2, .05 + k * .092), (0, 0, R(-.4, .4)), .006))
    o += [put(lathe([(.05, 0), (.04, .5)], PAPER, 6, .003), (-.35 + k * .1, -.42, .05 + .03 * k), (math.pi / 2, 0, 1.2 + k * .3)) for k in range(2)]
    add("kursu", o, 1.45, [(.36, .05, 1.5, .9), (-.58, -.24, .75, .8), (0, 0, 0, 0)]); glow("kursu", *f)
kursu()

def ring(n, r, z, size, mat=None, rough=.018):
    return [box((size[0] * R(.88, 1.0), size[1], size[2] * R(.92, 1)), mat or STONE, (math.cos(a) * r, math.sin(a) * r, z), (0, 0, a + math.pi / 2 + R(-.04, .04)), rough) for a in [math.tau * (k + .5 * (round(z * 10) % 2)) / n for k in range(n)]]
def kuyu():
    """Dipsiz kuyu: ada altından delindi, su tükendi. Kova hâlâ iniyor; ip kaç kat eklendi belli."""
    o = [put(lathe([(.84, 0), (.8, .74)], WALL, 14, .015), (0, 0, 0)), put(lathe([(.56, .745), (.56, .76)], DARK, 12, 0), (0, 0, 0))]
    o += ring(11, .72, .82, (.42, .34, .16)) + [box((.34, .26, .5), STONE, (s * .92, 0, .25), rough=.02) for s in (-1, 1)]
    o += [beam((s * .84, 0, 0), (s * .82, 0, 2.15), .14, .14) for s in (-1, 1)] + [beam((-1.0, 0, 2.1), (1.0, 0, 2.1), .12, .12), beam((-.8, 0, 2.05), (-.35, 0, 2.05), .1, .1)] + [beam((s * .82, 0, 1.6), (s * .5, 0, 2.05), .08, .08) for s in (-1, 1)]
    for s in (-1, 1): o.append(slates((-1.15, 0, 2.62), (2.3, 0, 0), (0, s * .78, -.62), step=(.3, .28), holes=[(.65, .8, .4, .8)] if s < 0 else [], soft=.05))
    o += [box((2.34, .14, .09), SLATE, (0, 0, 2.63), rough=.015, cuts=1), ham([V(-.95, -.6, 2.12), V(-.95, .6, 2.12), V(-.95, 0, 2.58), V(.95, -.6, 2.12), V(.95, .6, 2.12), V(.95, 0, 2.58)], [(1, 0, 2), (3, 4, 5)], WOOD)]
    # Çıkrık, ekli ip, kova.
    o += [put(lathe([(.09, -.6), (.09, .6)], PALE, 8, .006), (0, 0, 1.45), (0, math.pi / 2, 0)), put(lathe([(.125, -.22), (.13, .24)], TWINE, 8, .012, 9), (0, 0, 1.45), (0, math.pi / 2, 0)), tube([(V(.8, 0, 1.45), .025), (V(1.08, 0, 1.45), .025), (V(1.1, -.2, 1.3), .025), (V(1.3, -.2, 1.3), .03)], IRON, 5), rope([(.05, -.12, 1.45), (.05, -.14, .75)], .02, None, 4), put(orb(.04, TWINE, 1, .008), (.05, -.14, 1.1))]
    o += [put(lathe([(.13, 0), (.17, .26), (.15, .26), (.14, .22)], WOOD, 9, .004), (-.4, -.62, .9), (0, 0, 0)), put(lathe([(.165, .17), (.168, .21)], IRON, 9, 0), (-.4, -.62, .9)), tube([(V(-.55, -.62, 1.14), .009), (V(-.4, -.66, 1.34), .009), (V(-.25, -.62, 1.14), .009)], IRON, 3)]
    o += [box((.24, 1.05, .05), PALE, (.2 + k * .25, .05, .93), (0, 0, R(-.05, .05)), .01) for k in range(2)] # Çocuklar düşmesin diye yarım kapak.
    q, f = lantern(.52, -.3, 1.52, .55, 5, False); o += q + [rope([(.52, -.3, 1.88), (.52, -.05, 2.05)], .009, IRON)]
    o += [tuft([V(math.cos(a) * .95, math.sin(a) * .95, 0) for a in (3.4, 3.7, 4.0, 4.5, 5.2, 5.4, 5.9)], 6, .2)]
    add("kuyu", o, 1.2, [(.5, -.5, 1.55, 1.3), (0, 0, 0, 0), (0, 0, 0, 0)]); glow("kuyu", f)
kuyu()

def ilan():
    """İlan tahtası: teslim edilmemiş koliler ve dönmeyen kuryeler. Yırtık köşeler, alınan görevlerin izi."""
    o = [beam((s * .95, 0, 0), (s * .93, 0, 2.05), .13, .13) for s in (-1, 1)] + [box((1.8 if k % 2 else 1.92, .06, .23), PALE if k % 2 else WOOD, (R(-.02, .02), -.02, .78 + k * .235), (0, R(-.012, .012), 0), .008) for k in range(5)]
    o += [box((2.05, .1, .08), WOOD, (0, -.03, z), rough=.006) for z in (.63, 1.88)] + [beam((s * .95, 0, 1.6), (s * .95, -.34, 2.05), .07, .07) for s in (-1, 1)]
    o += [slates((-1.2, .12, 2.32), (2.4, 0, 0), (0, -.55, -.24), step=(.3, .28), soft=.03), slates((1.2, .12, 2.32), (-2.4, 0, 0), (0, .3, -.2), step=(.4, .3)), box((2.42, .1, .07), SLATE, (0, .12, 2.33), rough=.012, cuts=1)]
    for x, z, w, h, a in ((-.66, 1.42, .34, .46, .05), (-.24, 1.5, .3, .36, -.08), (.2, 1.4, .4, .52, .03), (.66, 1.5, .3, .38, .1), (-.55, .94, .38, .3, -.06), (-.08, .97, .28, .34, .12), (.34, .93, .26, .26, -.15), (.7, .98, .28, .4, .04)):
        o += [paper(w, h, (x, -.075 - R(0, .012), z), (0, a, 0), .035), put(orb(.017, IRON, 1, 0), (x, -.1, z + h * .42))]
    o += [paper(.17, .15, (.2, -.1, 1.48), (0, .03, 0), .004, STAR), paper(.12, .1, (-.3, -.07, 1.17), (0, .5, 0), .02)] # Mühür resmi, yırtık parça
    o += [put(tube([(V(math.cos(a) * .1, 0, math.sin(a) * .1), .016 + .022 * k / 9) for k, a in [(k, math.tau * k / 8) for k in range(10)]], COPPER, 5), (-.95, -.16, 1.62))] # Kurye borusu
    q, f = lantern(.95, -.3, 1.45, .55, 5, False); o += q + [rope([(.95, -.3, 2.0), (.95, -.3, 1.8)], .009, IRON)]
    o += [box((.3, .26, .2), STONE, (s * .95, -.02, .08), (0, 0, R(-.3, .3)), .025) for s in (-1, 1)] + [paper(.24, .2, (.3, -.35, .012), (0, 0, .7), .03, flat=True)]
    add("ilan", o, 1.5, [(.85, -.5, 1.5, 1.5), (0, 0, 0, 0), (0, 0, 0, 0)]); glow("ilan", f)
ilan()

def wheel(r=.45, spokes=8, missing=(), w=.09):
    n = 12; vs, fs = [], []
    for k in range(n):
        a = math.tau * k / n
        for rr, y in ((r, -w / 2), (r, w / 2), (r * .84, w / 2), (r * .84, -w / 2)): vs.append(V(math.cos(a) * rr, y, math.sin(a) * rr))
    for k in range(n):
        a, b = k * 4, (k + 1) % n * 4; fs += [(a + j, b + j, b + (j + 1) % 4, a + (j + 1) % 4) for j in range(4)]
    o = ham(vs, [tuple(reversed(f)) for f in fs], WOOD, sharp=40); out = [o]
    for k in range(spokes):
        if k in missing: continue
        a = math.tau * k / spokes; out.append(beam((0, 0, 0), (math.cos(a) * r * .87, 0, math.sin(a) * r * .87), .05, .045, PALE, .004))
    return out + [put(lathe([(.085, -.09), (.085, .09)], IRON, 8, 0), (0, 0, 0), (math.pi / 2, 0, 0))]
def araba():
    """Son teslimat arabası: dingil köy kapısında kırıldı. Koliler hâlâ üstünde; kimse adresi bulamadı."""
    o = []
    for k in range(5): o.append(box((1.95, .235, .05), PALE if k % 2 else WOOD, (0, -.48 + k * .24, .62), rough=.01))
    o += [beam((-.98, s * .56, .55), (.98, s * .56, .55), .1, .1) for s in (-1, 1)] + [beam((s * .8, -.7, .48), (s * .8, .7, .48), .09, .09) for s in (-1,)]
    for s in (-1, 1): o += [beam((x, s * .6, .6), (x, s * .64, 1.05), .06, .06) for x in (-.9, 0, .9)] + [box((1.95, .035, .15), PALE, (0, s * .66, z), rough=.01) for z in (.78, .97)]
    o += [box((.035, 1.2, .15), WOOD, (-.98, 0, z), rough=.01) for z in (.78, .97)] + [beam((.9, s * .4, .55), (2.0, s * .3, .34), .07, .07) for s in (-1, 1)] + [beam((1.85, -.42, .37), (1.85, .42, .37), .06, .06, PALE)]
    load = parcel((.6, .5, .42), (-.55, .15, .65), .1) + parcel((.45, .42, .5), (.1, .2, .65), -.15) + parcel((.4, .34, .3), (-.5, .1, 1.07), .4) + parcel((.42, .36, .28), (-.25, -.32, .65), .2) + parcel((.34, .3, .22), (.62, -.2, .65), -.4)
    o += load + [sheet((.35, .62, 1.0), (.95, .62, .98), (.95, -.1, .72), (.45, -.05, .95), SACK, 3, 3, .05), rope(sag((-.95, -.68, 1.05), (-.1, .66, 1.05), -.32, 5), .016)]
    c = Matrix.Rotation(.24, 4, 'Y') @ Matrix.Rotation(-.12, 4, 'X')
    for x in o: x.data.transform(c)
    lo = min(v.co.z for x in o for v in x.data.vertices); [x.data.transform(Matrix.Translation((0, 0, -lo + .0))) for x in o]
    w1 = wheel(.48, 8, (3,)); [put(x, (-.75, .8, .47), (.05, .5, .06)) for x in w1]
    w2 = wheel(.48, 8, (1, 2)); [put(x, (.35, -1.0, .1), (math.pi / 2 - .1, 0, .4)) for x in w2]
    o += w1 + w2 + parcel((.36, .32, .26), (1.05, -.95, 0), .6) + parcel((.28, .24, .2), (-.45, -1.02, 0), -.3) + [box((.3, .28, .3), STONE, (-.7, -.55, .14), (0, 0, .3), .03), beam((-1.05, -.75, .05), (-.55, -.8, .1), .08, .07), straw(16, -.6, 1.3, -1.25, -.7, 0), paper(.2, .16, (.72, -1.2, .012), (0, 0, .5), .03, flat=True)]
    add("araba", o, 1.2)
araba()

def fici():
    """Yağmur fıçısı: kuyudan su çıkmayınca köy çatıdan su topluyor. Üstünde ortak maşrapa."""
    prof = [(.3, 0), (.37, .22), (.4, .46), (.37, .7), (.31, .92)]; n = 12; vs, fs, isl = [], [], []
    for k in range(n): # Tahta tahta: her çıtanın boyası ayrı.
        a0, a1 = math.tau * k / n, math.tau * (k + 1) / n; i = len(vs); top = R(-.015, .02)
        for r, z in prof: vs += [V(math.cos(a0) * r, math.sin(a0) * r, z + top * (z > .8)), V(math.cos(a1) * r, math.sin(a1) * r, z + top * (z > .8))]
        fs += [(i + 2 * j, i + 2 * j + 1, i + 2 * j + 3, i + 2 * j + 2) for j in range(4)]; isl += [k] * 10
    o = [nit(ham(vs, fs, PALE, isl, 60), "yon", (0, 0, 1))] + [put(lathe([(r, z), (r * 1.005, z + .06)], IRON, 12, 0), (0, 0, 0)) for r, z in ((.352, .1), (.41, .42), (.362, .74))]
    o += [put(lathe([(.3, 0), (.3, .01)], GLASS, 12, 0), (0, 0, .84)), box((.3, .6, .035), WOOD, (-.17, 0, .93), (0, 0, .1), .008), put(lathe([(.055, 0), (.065, .11), (.05, .11)], COPPER, 7, 0), (-.18, -.12, .95)), tube([(V(-.12, -.14, 1.03), .009), (V(-.07, -.15, 1.0), .009), (V(-.12, -.14, .97), .009)], COPPER, 3)]
    o += [put(lathe([(.03, 0), (.03, .1)], PALE, 6, 0), (.03, -.4, .24), (math.pi / 2, 0, 0)), tuft([V(.2, -.4, 0), V(-.25, -.36, 0), V(-.36, -.2, 0)], 6, .16)]
    add("fici", o, 1.5)
fici()

def crate(w, d, h, pos, turn, lid=True):
    o = [box((w, d, h * .96), DARK if not lid else WOOD, (0, 0, h / 2), rough=0)] if lid else []
    for s in (-1, 1):
        for k in range(3): o += [box((w, .035, h / 3 - .015), PALE, (0, s * d / 2, h * (k + .5) / 3), rough=.006), box((.035, d, h / 3 - .015), PALE, (s * w / 2, 0, h * (k + .5) / 3), rough=.006)]
        for t in (-1, 1): o.append(box((.075, .075, h + .02), WOOD, (s * w / 2, t * d / 2, h / 2), rough=.004))
    if lid: o += [box((w / 3 - .012, d + .04, .035), PALE, (-w / 3 + k * w / 3, 0, h + .01), rough=.006) for k in range(3)] + [box((w + .04, .08, .03), WOOD, (0, s * d * .3, h + .04), rough=.004) for s in (-1, 1)]
    for x in o: # Damar yönü de döner.
        y = x.data.attributes["yon"].data[0].vector.copy(); y.rotate(Euler((0, 0, turn))); nit(put(x, pos, (0, 0, turn)), "yon", y)
    return o
def kasalar():
    """Koli sandıkları: Sandık'ın çevresi. Açık olanda samana sarılı bir fener; adresi silinmiş."""
    o = crate(.85, .7, .62, (-.36, .1, 0), .06) + crate(.62, .55, .5, (-.3, .12, .68), -.22) + crate(.66, .6, .46, (.5, -.05, 0), .3, False)
    o += [paper(.26, .2, (-.5, -.275, .34), (0, .05, .06), .01), paper(.2, .16, (-.36, -.19, .95), (0, -.06, -.22), .008), put(orb(.3, STRAW, 2, .05, 6, (1, .9, .45)), (.5, -.05, .34)), straw(46, .2, .8, -.35, .25, .42, .3)]
    q, f = lantern(.5, -.08, .47, .6, 5, False); o += [put(x, (0, 0, 0)) for x in q] + parcel((.3, .26, .2), (.02, -.55, 0), .4) + [box((.08, .5, .03), IRON, (.95, -.45, .02), (0, 0, .5), .004), straw(14, -.2, 1.0, -.75, -.3, 0)]
    add("kasalar", o, 1.4, [(.5, -.15, .62, .8), (0, 0, 0, 0), (0, 0, 0, 0)]); glow("kasalar", f)
kasalar()

def cuval():
    """Un çuvalları: biri fare deliğinden sızıyor; köyün son unu."""
    o = []
    for x, y, h, r, t in ((-.24, .05, .72, .27, .06), (.24, .1, .6, .25, -.1)):
        o.append(put(lathe([(r * .85, 0), (r * 1.08, .1), (r * 1.05, h * .5), (r * .8, h * .78), (.07, h * .9), (.06, h * .94), (.13, h * 1.06), (.1, h * 1.08)], SACK, 16, .045, 5), (x, y, 0), (0, t, 0))); o.append(put(lathe([(.085, h * .885), (.085, h * .945)], TWINE, 7, 0), (x, y, 0), (0, t, 0)))
    o += [put(orb(.27, SACK, 2, .04, 3, (1.35, .85, .62)), (.02, -.36, .15), (0, 0, .25)), put(lathe([(.17, 0), (.1, .04), (.01, .07)], WAX, 8, .012), (.42, -.42, 0)), box((.15, .13, .012), MUSTARD, (-.22, -.232, .42), (-.05, 0, .1), .004), put(lathe([(.03, 0), (.045, .05)], COPPER, 6, 0), (.44, -.42, .05), (.9, 0, .4))]
    add("cuval", o, 1.4)
cuval()

def bank():
    """Bekleyen bankı: eski bir kapıdan yapılmış. Battaniye ve soğumuş bardak, gece boyu bekleyen birinin."""
    o = [box((1.66, .19, .07), PALE if k != 1 else WOOD, (0, -.2 + k * .2, .5), rough=.008) for k in range(3)]
    o += [box((.12, .5, .045), WOOD, (x, 0, .555), rough=.004) for x in (-.02, .56)] + [box((.34, .4, .24), STONE, (-.58, 0, .12), (0, 0, .1), .03), box((.3, .38, .22), STONE, (-.57, .01, .35), (0, 0, -.1), .03), box((.24, .42, .46), WALL, (.58, 0, .23), (0, 0, .06), .025)]
    o += [beam((s * .7, .28, .3), (s * .72, .36, 1.05), .08, .07) for s in (-1, 1)] + [box((1.62, .05, .17), PALE, (0, .37, .94), (-.1, 0, 0), .01), box((1.6, .05, .13), WOOD, (0, .35, .72), (-.1, .012, 0), .01), put(lathe([(.05, 0), (.05, .03)], IRON, 7, 0), (.35, -.02, .535))]
    o += [sheet((-.72, .3, 1.06), (-.22, .32, 1.06), (-.2, .28, .6), (-.7, .26, .6), NAVY, 3, 2), sheet((-.7, .26, .6), (-.2, .28, .6), (-.17, -.31, .56), (-.72, -.32, .56), NAVY, 3, 2, -.03), sheet((-.72, -.32, .56), (-.17, -.31, .56), (-.2, -.34, .2), (-.69, -.33, .25), NAVY, 3, 1), box((.55, .035, .02), MUSTARD, (-.44, -.335, .3), rough=.004)]
    o += [put(lathe([(.045, 0), (.05, .1), (.038, .1)], COPPER, 7, 0), (.18, -.1, .535))]
    add("bank", o, 1.4)
bank()

def cit():
    """Çit: boşluğa düşmesinler diye. Her tahtası başka yerden; biri kürek, biri koli kapağı, üstünde kuruyan eldiven."""
    o = [beam((-1.0, .03, z), (1.0, .03, z + R(-.04, .04)), .07, .1, bend=.02) for z in (.35, .8)] + [beam((s * .93, .09, 0), (s * .93 + R(-.03, .03), .09, 1.12), .11, .11) for s in (-1, 1)]
    for k in range(8):
        x = -.8 + k * .228; h = R(.92, 1.15); a = R(-.06, .06)
        if k == 5: # Kürek
            o += [tube([(V(x, -.06, 0), .025), (V(x + .06, -.06, 1.0), .022)], PALE, 5), box((.17, .035, .42), PALE, (x + .075, -.06, 1.18), (0, .06, 0), .006, taper=.25)]; continue
        if k == 2: h = .62
        w = R(.14, .19); vs = [V(-w / 2, 0, 0), V(w / 2, 0, 0), V(w / 2, 0, h - .1), V(R(-.03, .03), 0, h), V(-w / 2, 0, h - .1 + R(-.04, .04))]
        vs += [p + V(0, .04, 0) for p in vs]; o.append(nit(put(ham(vs, [(0, 1, 2, 3, 4), (9, 8, 7, 6, 5)] + [(j, 5 + j, 5 + (j + 1) % 5, (j + 1) % 5) for j in range(5)], [PALE, WOOD, PALE][k % 3]), (x, -.06, R(-.02, .03)), (0, a, 0)), "yon", (0, 0, 1)))
    o += [put(lathe([(.07, -.05), (.075, .05)], TWINE, 6, .01), (.35, 0, .8), (0, math.pi / 2, 0)), box((.12, .05, .2), MUSTARD, (-.8, -.1, .95), (0, .1, 0), .012), tuft([V(x, R(-.14, .1), 0) for x in (-.85, -.6, -.5, -.1, .2, .5, .8)], 6, .2)]
    add("cit", o, 1.3)
cit()

def odun():
    """Odunluk: ağaç kalmadı; yakılan şey yıkılan evlerin kirişi. Balta kütükte, iş yarım."""
    o = []
    def log(p, turn, r=.09, n=7, L=.55, half=False):
        a = put(lathe([(r, -L / 2), (r * R(.9, 1.05), L / 2)], BARK, n, .006), (0, 0, 0), (0, math.pi / 2, 0)); c = [put(lathe([(r * .86, s * (L / 2 + .004) - .003), (r * .86, s * (L / 2 + .004) + .003)], PALE, n, 0), (0, 0, 0), (0, math.pi / 2, 0)) for s in (-1, 1)]
        return [put(x, p, (0, 0, turn)) for x in [a, *c]]
    for r, n in enumerate((5, 4, 3)):
        for k in range(n): o += log((.3 + R(-.03, .03) , -.02 + (k - (n - 1) / 2) * .2 + .2, .1 + r * .17), math.pi * 0 + R(-.05, .05), R(.085, .105))
    o += [beam((s * .24 + .3, .78, 0), (s * .24 + .3, .72, .72), .06, .06) for s in (-1, 1)] + [beam((s * .24 + .3, -.36, 0), (s * .24 + .3, -.3, .3), .06, .06) for s in (-1, 1)]
    o += [put(lathe([(.27, 0), (.23, .1), (.22, .4)], BARK, 10, .015), (-.5, -.25, 0)), put(lathe([(.205, 0), (.205, .008)], PALE, 10, 0), (-.5, -.25, .4))]
    ax = [tube([(V(0, 0, 0), .02), (V(-.3, 0, .33), .018), (V(-.56, 0, .5), .024)], PALE, 5), box((.2, .035, .13), IRON, (.03, 0, -.02), (0, .75, 0), .003), box((.05, .05, .1), IRON, (-.02, 0, .03), (0, .75, 0), 0)]
    o += [put(x, (-.48, -.25, .47), (0, 0, .5)) for x in ax]
    o += [beam((-.15, -.62, .05), (.2, -.5, .05), .1, .08, PALE), beam((-.9, -.6, .04), (-.62, -.72, .06), .09, .07, PALE), beam((-.1, -.35, .04), (.05, -.2, .12), .08, .07, PALE)] + [box((.07, .04, .015), PALE, (R(-.95, -.05), R(-.75, .1), .012), (0, 0, R(0, 3)), .004) for _ in range(9)]
    add("odun", o, 1.3)
odun()

def posta_direk():
    """Yol direği: dört köyü gösterirdi; üçünün tahtası sökülmüş ya da aşağı dönmüş, çünkü yerinde yok. Altında kurye kutusu."""
    o = [beam((0, 0, 0), (.06, 0, 2.75), .16, .16), box((.5, .46, .26), STONE, (0, .02, .1), (0, 0, .3), .03), box((.36, .34, .2), STONE, (.14, -.22, .06), (0, 0, .8), .03)]
    def arrow(z, turn, L, tilt, mat, broken=False):
        h = .13; pts = [(-.18, -h), (L - .16, -h), (L, 0), (L - .16, h), (-.18, h)] if not broken else [(-.14, -h), (L * .5, -h), (L * .42, -.02), (L * .56, .04), (L * .46, h), (-.14, h)]
        n = len(pts); vs = [V(x, -.12, y) for x, y in pts] + [V(x, -.07, y) for x, y in pts]; b = ham(vs, [tuple(range(n)), tuple(reversed(range(n, 2 * n)))] + [(j, n + j, n + (j + 1) % n, (j + 1) % n) for j in range(n)], mat)
        nit(b, "yon", (1, 0, 0)); s = [box((L * .55 * (.5 if broken else 1), .012, .018), DARK, (L * (.3 if not broken else .1), -.124, dz), rough=.002) for dz in (-.035, .035)] + [put(orb(.02, IRON, 1, 0), (-.04, -.125, 0))]
        return [put(x, (.05, 0, z), (0, tilt, turn)) for x in [b, *s]]
    o += arrow(2.4, .15, .95, -.03, PALE) + arrow(2.1, math.pi - .35, .85, .04, WOOD) + arrow(1.82, -.5, .8, 0, PALE, True) + arrow(1.5, .2, .8, 1.15, WOOD)
    # Kurye kutusu + boru + küçük fener
    o += [box((.4, .3, .34), NAVY, (.02, -.24, .92), rough=.006), box((.46, .36, .05), WOOD, (.02, -.25, 1.11), (.12, 0, 0), .006), box((.24, .02, .03), DARK, (.02, -.395, 1.0), rough=0), paper(.16, .2, (.05, -.41, .98), (.15, .1, 0), .02), put(tube([(V(math.cos(a) * .07, 0, math.sin(a) * .07), .012 + .016 * k / 9) for k, a in [(k, math.tau * k / 8) for k in range(10)]], COPPER, 4), (.02, -.4, .87))]
    q, f = lantern(-.3, -.1, 2.42, .5, 5, False); o += q + [beam((.05, 0, 2.72), (-.36, -.12, 2.78), .04, .04, IRON, 0)] + [box((.3, .3, .06), SLATE, (.06, 0, 2.76), rough=.01)]
    o += [tuft([V(-.28, -.2, 0), V(-.3, 0, 0), V(.35, -.1, 0), V(.05, -.42, 0)], 6, .18)]
    add("posta_direk", o, 1.4, [(-.3, -.3, 2.45, 1.0), (0, 0, 0, 0), (0, 0, 0, 0)]); glow("posta_direk", f)
posta_direk()

def agac():
    """Fener ağacı: yola çıkan her kurye için bir fener asılır, dönünce indirilir. İnmeyenler hâlâ yanıyor."""
    o, f, tips = [], [], []; main, pts = branch((0, 0, -.1), (.1, .05, 1), 2.7, .4, BARK, 6, .18); o.append(main)
    for k in range(6):
        a = k * 1.05 + R(-.2, .2); b, _ = branch((math.cos(a) * .2, math.sin(a) * .2, .24), (math.cos(a), math.sin(a), -.12), R(.8, 1.25), .16, BARK, 4, .25, .1); o.append(b)
    def grow(p, d, length, r, deep):
        b, q = branch(p, d, length, r, BARK, 4, .3, -.03); o.append(b); tips.extend([x for x, _ in q[2:]])
        if deep:
            for i in (2, 3, 4):
                if R(0, 1) < .75: grow(q[i][0], (d + V(R(-1, 1), R(-1, 1), R(-.1, .6))).normalized(), length * R(.45, .65), max(q[i][1] * .75, .02), deep - 1)
        return q
    ends = []
    for n, a in ((3, 3.6), (4, .2), (4, 2.6), (5, 4.6), (5, 1.3), (6, 5.6)): ends.append(grow(pts[n][0], V(math.cos(a), math.sin(a), R(.3, .7)).normalized(), R(1.4, 1.9), .16, 1 if n < 6 else 2))
    lit = []
    for k, (q, i, drop) in enumerate(((ends[0], 3, .55), (ends[0], 4, .9), (ends[1], 3, .6), (ends[1], 4, .95), (ends[2], 4, .6), (ends[3], 3, .75), (ends[3], 4, .45), (ends[5], 3, .7))):
        p = q[i][0]; s = (.5, .42, .55, .46, .5, .55, .4, .48)[k]; z = p.z - drop; a, g = lantern(p.x, p.y, z - .66 * s, s, 4, False); o += a + [rope([p, (p.x, p.y, z)], .009)]; f.append(g); lit.append((p.x, p.y, z - .4 * s))
    o += [leaves(tips, 400, LEAF, .105, .24), leaves([V(math.cos(a) * 1.0, math.sin(a) * .9, .02) for a in (0, 1, 2, 3, 4, 5)], 22, LEAF, .1, .25)]
    o[-1].data.transform(Matrix.Diagonal((1, 1, .25, 1)))
    for v in o[-1].data.vertices: v.co.z = max(v.co.z, .01)
    o += [put(lathe([(.32 - .02 * k, 1.05 + .045 * k), (.335 - .02 * k, 1.09 + .045 * k)], TWINE, 9, .01), (.05, .02, 0)) for k in range(3)] + [paper(.13, .24, (.1, -.37, .98), (0, .1, 0), .02), paper(.12, .2, (-.12, -.36, 1.0), (0, -.15, 0), .02)]
    lit = sorted(lit, key=lambda x: -x[2]); add("agac", o, .95, [(*lit[k], .9) for k in (0, 3, 6)]); glow("agac", *f)
agac()

# ===== IŞIKLAR
def fener():
    """Sokak feneri: direğine her bekçi bir çentik atar. Dibinde yağ tenekesi; gece yarısı doldurulur."""
    q, f = lantern(.62, 0, 1.95)
    o = [box((.6, .56, .24), STONE, (0, 0, .1), (0, 0, .08), .02, .025), box((.44, .42, .14), STONE, (0, 0, .28), (0, 0, -.1), .015), beam((0, 0, .3), (0, 0, 2.55), .13, .13), put(lathe([(.1, 0), (.1, .06)], IRON, 6, 0), (0, 0, .42)), put(lathe([(.1, 0), (.1, .06)], IRON, 6, 0), (0, 0, 2.3))]
    o += [beam((-.18, 0, 2.6), (.78, 0, 2.72), .1, .1), beam((.03, 0, 2.05), (.45, 0, 2.6), .07, .07), tube([(V(.62, 0, 2.7), .013), (V(.62, 0, 2.58), .013)], IRON, 4), put(lathe([(.03, 0), (.045, .03), (.03, .06)], IRON, 5, 0), (.62, 0, 2.56))]
    o += [box((.1, .015, .02), DARK, (0, -.066, .85 + k * .06), (0, R(-.1, .1), 0), .002) for k in range(7)] + [rope([(-.05, -.08, 2.35), (-.08, -.09, 1.7), (-.02, -.08, 1.55)], .01), put(lathe([(.08, -.03), (.08, .03)], TWINE, 6, .01), (0, 0, 1.62))]
    o += [put(lathe([(.09, 0), (.09, .15), (.02, .2), (.02, .25)], COPPER, 7, 0), (-.2, -.36, 0)), tube([(V(-.13, -.38, .12), .012), (V(.0, -.42, .24), .008)], COPPER, 4)]
    add("fener", o + q, 1.4, [(.55, -.02, 2.1, 1.0), (0, 0, 0, 0), (0, 0, 0, 0)]); glow("fener", f)
fener()

def sutun():
    """Bağ taşı: köyü yerinde tutan mühür. Feneri zincir ve iple bağlı; sönerse taş da gider. Muskalar her mevsim tazelenir."""
    o, f = [box((1.2, 1.2, .24), STONE, (0, 0, .12), (0, 0, .04), .02, .03), box((.95, .95, .2), STONE, (.01, 0, .34), (0, 0, -.06), .02, .03)], []
    z = .44
    for k, h in enumerate((.62, .5, .56)):
        w = .66 - k * .05; o.append(box((w, w, h * .98), STONE, (R(-.025, .025), R(-.025, .025), z + h / 2), (0, 0, R(-.07, .07)), .015, .03)); z += h
    o += [box((.8, .8, .14), STONE, (0, 0, z + .07), (0, 0, .05), .015, .03)]; z += .14
    # Oyulmuş ışıyan mühür: dört yüzde halka + çizgi.
    for a in range(4):
        rot = Euler((0, 0, a * math.pi / 2)); m = rot.to_matrix(); y = -.36
        for s in (((-.1, 1.0), (0, 1.22)), ((0, 1.22), (.1, 1.0)), ((.1, 1.0), (0, .78)), ((0, .78), (-.1, 1.0)), ((0, .62), (0, 1.36))):
            f.append(beam(m @ V(s[0][0], y + .02 * (s[0][1] > 1.06), s[0][1]), m @ V(s[1][0], y + .02 * (s[1][1] > 1.06), s[1][1]), .022, .022, FIRE, 0, roll=a * 0))
    q, g = lantern(0, 0, z + .02, 1.35, 6); o += q; f.append(g)
    for a in range(4): # Bağ ipleri feneri taşa çeker.
        t = a * math.pi / 2 + math.pi / 4; c, s = math.cos(t), math.sin(t); o.append(tube([(V(c * .08, s * .08, z + .78), .014), (V(c * .5, s * .5, z - .02), .014), (V(c * .5, s * .5, .95), .014), (V(c * .62, s * .62, .42), .014)], IRON if a % 2 else TWINE, 4))
    o += [put(lathe([(.41, 0), (.42, .07)], TWINE, 8, .012), (0, 0, 1.72 + k * .08), (0, .03 * k, math.pi / 8)) for k in range(2)]
    for a, x, h in ((0, -.2, .34), (0, .22, .28), (1, .1, .32), (3, -.05, .3)):
        rot = Euler((0, 0, a * math.pi / 2)); p = rot.to_matrix() @ V(x, -.385, 1.58); o.append(paper(.12, h, p, (0, R(-.1, .1), a * math.pi / 2), .025))
    c, g = candle(-.42, -.44, .44, .12, .04); o += c; f.append(g); c, g = candle(-.3, -.5, .24, .16, .045); o += c; f.append(g)
    add("sutun", o, 1.1, [(0, -.35, z + .1, 1.0), (.35, 0, z + .1, .5), (-.4, -.55, .6, .5)]); glow("sutun", *f)
sutun()

def mumlar():
    """Anma köşesi: dönmeyen kuryenin çantası, çevresinde mumlar. Her gece bir mum daha."""
    o, f = [], []
    for x, y, h, r in ((-.3, .1, .3, .06), (-.16, -.16, .16, .055), (.3, .12, .24, .06), (.2, -.2, .1, .06), (-.38, -.08, .12, .05), (.42, -.06, .15, .045)):
        c, g = candle(x, y, 0, h, r); o += c; f.append(g)
    o += [put(block((.36, .17, .28), SACK, .02, 1, .04), (0, .08, .15), (-.15, 0, .1)), box((.38, .06, .17), PARCEL, (0, -.02, .22), (-.2, 0, .1), .012), put(lathe([(.025, 0), (.02, .02)], COPPER, 6, 0), (0, -.06, .19), (1.4, 0, 0)), tube([(V(-.17, .1, .28), .014), (V(-.1, .18, .46), .014), (V(.1, .2, .47), .014), (V(.18, .1, .28), .014)], PARCEL, 4), paper(.18, .14, (.03, -.3, .012), (0, 0, .3), .02, flat=True), box((.75, .5, .035), PALE, (0, .02, .008), (0, 0, .05), .008), leaves([V(.02, -.18, .05)], 8, BLOOM, .07, .09)]
    add("mumlar", o, 1.7, [(-.25, -.12, .4, .5), (.27, -.12, .35, .5), (0, 0, 0, 0)]); glow("mumlar", *f)
mumlar()

# ===== MOLOZ: beş ayrı yıkım
add("moloz_0", [box((R(.28, .5), R(.25, .42), R(.2, .34)), WALL if k == 1 else STONE, (R(-.35, .35) * (k > 0), R(-.3, .3) * (k > 0), .1 + .2 * (k == 0)), (R(-.3, .3), R(-.3, .3), R(0, 3)), .03, .035) for k in range(5)]) # Duvar
add("moloz_1", [box((.36, .3, .03), SLATE, (R(-.35, .35), R(-.3, .3), .03 + k * .028), (R(-.25, .25), R(-.25, .25), R(0, 3)), .012) for k in range(10)] + [beam((-.55, .1, .05), (.5, -.15, .2), .1, .1)]) # Çatı
add("moloz_2", [beam((-.65, -.1, .06), (.6, .15, .28), .15, .15), beam((-.3, .4, .06), (.35, -.45, .12), .12, .12), box((.4, .3, .1), PLASTER, (.15, .25, .06), (.1, .1, .6), .03), box((.3, .28, .1), PLASTER, (-.3, -.25, .06), (0, .2, 1.4), .03), box((.3, .26, .2), STONE, (.4, -.2, .08), (.2, 0, .5), .03)]) # Ev içi
add("moloz_3", [box((.8, .15, .035), PALE, (R(-.15, .15), R(-.25, .25), .03 + k * .03), (R(-.12, .12), R(-.12, .12), R(-.9, .9)), .01) for k in range(5)] + parcel((.34, .28, .2), (.12, .1, .12), .8, (.35, .2)) + [straw(26, -.5, .5, -.45, .45, .01), paper(.2, .15, (-.32, -.32, .02), (0, 0, .4), .03, flat=True)]) # Kırık koli
add("moloz_4", [box((R(.2, .28), R(.18, .25), R(.15, .2)), FLAG, (math.cos(k * 1.3) * R(.1, .42), math.sin(k * 1.3) * R(.1, .38), .07 + .15 * (k > 6)), (R(-.3, .3), R(-.3, .3), R(0, 3)), .02, .02) for k in range(9)] + [tuft([V(0, -.1, .1), V(.25, .1, .04), V(-.3, -.2, 0)], 6, .2)]) # Sökülen kaldırım

def kopru():
    """Kopan köprü: karşı köye giden tek yol. Son geçen, fenerini direğe bırakmış. Ada ucu -Y, kopuk uç +Y."""
    o = []
    z = lambda y: -.05 - max(0, (y + .4) * .16) ** 1.35 - max(0, y - .6) * .16
    y, k = -1.45, 0
    while y < 1.5:
        if k not in (6, 9): L = R(1.65, 1.9) if y < .6 else R(.8, 1.5); o.append(box((L, .2, .055), PALE if k % 3 else WOOD, (R(-.05, .05) - (1.8 - L) * .4 * (y > .6), y, z(y)), (-.1 * (y > 0) + R(-.03, .03), R(-.03, .03) + (.06 if y > .8 else 0), R(-.05, .05) * (1 + 2 * (y > .5))), .01))
        y += .232; k += 1
    for s in (-1, 1): o += [beam((s * .68, -1.5, -.14), (s * .68, .1, -.18), .12, .14), beam((s * .68, .1, -.18), (s * .68, 1.35 - .35 * (s > 0), z(1.3) - .12), .12, .14)] + [beam((s * .95, -1.35, -.4), (s * .97, -1.37, 1.15), .15, .15), beam((s * .92, .15, -.3), (s * (.95 + .04 * s), .12, .85), .11, .11), put(lathe([(.1, 0), (.1, .06)], IRON, 6, 0), (s * .97, -1.37, 1.0))]
    o += [rope(sag((s * .97, -1.37, 1.05), (s * .95, .12, .78), .16, 5), .022, None, 4) for s in (-1, 1)] + [rope(sag((s * .96, -1.37, .6), (s * .94, .12, .42), .12, 4), .018, None, 4) for s in (-1, 1)] + [tube([(V(-.95, .12, .78), .022), (V(-.9, .7, .1), .02), (V(-.82, .95, -.7), .018), (V(-.84, 1.0, -1.2), .012)], TWINE, 4), tube([(V(.98, .12, .78), .022), (V(1.02, .5, .2), .02), (V(1.0, .6, -.5), .012)], TWINE, 4)]
    o += [box((.7, .19, .05), PALE, (-.62, 1.12, -.95), (1.2, .5, .3), .01), box((.85, .05, .16), MUSTARD, (0, -1.3, .62), (0, .06, 0), .01), rope([(-.95, -1.33, .72), (-.4, -1.32, .66)], .012), rope([(.95, -1.33, .7), (.4, -1.32, .62)], .012)] # Geçme uyarısı
    q, f = lantern(-1.12, -1.48, .82, .6, 5, False); o += q + [beam((-.97, -1.37, 1.28), (-1.16, -1.5, 1.28), .04, .04, IRON, 0)]
    add("kopru", o, 1.0, [(-1.0, -1.65, .9, 1.1), (0, 0, 0, 0), (0, 0, 0, 0)]); glow("kopru", f)
kopru()

# ---------- Gizli yüzleri at, kalanların görünürlüğünü ölç (atlas yeri ona göre dağıtılır).
DIRS = [V(math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e)) for e, n in ((-.35, 6), (.1, 8), (.5, 8), (.95, 6), (1.5, 1)) for a in [math.tau * (k + e) / n for k in range(n)]]
def sieve(o, front):
    me = o.data; bm = bmesh.new(); bm.from_mesh(me); lay = bm.faces.layers.float.new("gorunur"); bm.faces.ensure_lookup_table(); tree = BVHTree.FromBMesh(bm); seen, dead = {}, []
    prop = not o.name.startswith("zemin")
    for f in bm.faces:
        c = f.calc_center_median(); n = f.normal
        if n.length < .5 or f.calc_area() < 1e-7: dead.append(f); continue
        if prop and n.z < -.9 and max(v.co.z for v in f.verts) < .03: dead.append(f); continue
        hit = free = 0
        m = min(7, 2 + int(math.sqrt(f.calc_area()) / .16)); q = [v.co.lerp(c, .06) for v in f.verts]
        for p in [q[0] + (q[1] - q[0]) * (i / m) + (q[2] - q[0]) * (j / m) for i in range(m + 1) for j in range(m + 1 - i)]:
            for d in DIRS:
                if d.dot(n) < .08: continue
                w = 1.0 if not front else (1.0 if d.y < .2 else .12); hit += w
                if tree.ray_cast(p + n * .004, d, 14)[0] is None: free += w
        if free == 0 and (prop or n.z > -.2): dead.append(f); continue
        seen[f] = min(1, free / max(hit, .01) * 1.6) * (1 if n.z > -.3 else .45) * (.3 if front and n.y > .35 else 1)
    for f, v in seen.items(): f[lay] = v
    n0 = len(bm.faces); bmesh.ops.delete(bm, geom=dead, context='FACES'); bm.to_mesh(me); n1 = len(bm.faces); bm.free(); return n0 - n1
gone = 0
for name, o in parts.items():
    lit = list(lamps[name]) + [(0, 0, 0, 0)] * 3
    for k in range(3): nit(o, f"fener{k}", lit[k][:3])
    nit(o, "guc", [x[3] for x in lit[:3]]); gone += sieve(o, name.startswith("ev_"))
sizes = {n: len(o.data.polygons) + (len(lights[n].data.polygons) if n in lights else 0) for n, o in parts.items()}
print("gizli atılan:", gone, "kalan:", sum(sizes.values()), " ".join(f"{k}={v}" for k, v in sizes.items()))
if "--say" in sys.argv: sys.exit()

# Kuleler için renk örnekleri: her boyanın en büyük aydınlık yüzü.
probe = {}
for n, o in parts.items():
    for p in o.data.polygons:
        m = o.data.materials[p.material_index].name; s = p.area * (1 if p.normal.z > -.2 else .1) * o.data.attributes["gorunur"].data[p.index].value
        if s > probe.get(m, (0,))[0]: probe[m] = (s, n, p.index)

def pack(objects, size): # sanat.bake'in açılımı + görünürlük ve önem ağırlığı.
    ua = lambda p, u: abs(sum(u[a].uv.x * u[b].uv.y - u[b].uv.x * u[a].uv.y for a, b in zip(p.loop_indices, list(p.loop_indices)[1:] + [p.loop_start]))) / 2
    for o in bpy.context.scene.objects: o.select_set(o in objects)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.context.tool_settings.mesh_select_mode = (False, False, True)
    for o in objects:
        me = o.data
        if not me.uv_layers: me.uv_layers.new(name="UVMap")
        if "acik" not in me.attributes: me.attributes.new("acik", 'BOOLEAN', 'FACE')
        for p, d in zip(me.polygons, me.attributes["acik"].data): p.select = not d.value
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=0.0); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale()
    bpy.ops.object.mode_set(mode='OBJECT'); total = 0
    dens = math.sqrt(sum(ua(p, o.data.uv_layers.active.data) for o in objects for p in o.data.polygons) / sum(p.area for o in objects for p in o.data.polygons))
    for o in objects:
        me = o.data; uv = me.uv_layers.active.data; vis = me.attributes["gorunur"].data
        for island in mesh_linked_uv_islands(me):
            polys = [me.polygons[i] for i in island]; area = sum(p.area for p in polys) or 1e-6; v = sum(vis[p.index].value * p.area for p in polys) / area
            k = weight[o.name] * (.3 + .7 * min(1, v * 1.3)); loops = [l for p in polys for l in p.loop_indices]; total += 1
            c = sum((uv[l].uv for l in loops), Vector((0, 0))) / len(loops)
            thin = [max(k, .055 * dens / max(max(uv[l].uv[a] for l in loops) - min(uv[l].uv[a] for l in loops), 1e-5)) for a in (0, 1)] # Saman, ip: en az birkaç piksel.
            for l in loops: d = uv[l].uv - c; uv[l].uv = c + Vector((d.x * min(thin[0], k * 9), d.y * min(thin[1], k * 9)))
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(margin=(1.5 if FAST else 2.0) / size, margin_method='FRACTION', rotate=True); bpy.ops.object.mode_set(mode='OBJECT')
    used = sum(ua(p, o.data.uv_layers.active.data) for o in objects for p in o.data.polygons)
    for n in ("zemin_0", "ev_0", "tezgah", "fener"):
        o = parts[n]; print(n, "px/m:", round(size * math.sqrt(sum(ua(p, o.data.uv_layers.active.data) for p in o.data.polygons) / sum(p.area for p in o.data.polygons))), end="; ")
    print("ada:", total, "doluluk: %.2f" % used)

objs = list(parts.values()); SIZE = 1024 if FAST else 2048
import time; t0 = time.time(); pack(objs, SIZE); print("paket sn", round(time.time() - t0))

def dilate(img, mask, n=8): # Boş pikselleri komşusuyla doldur; sonra pişen nesne öncekinin kenarını ezmez.
    import numpy as np
    w = img.size[0]; a = np.empty(w * w * 4, np.float32); img.pixels.foreach_get(a); a = a.reshape(w, w, 4); full = mask(a) if callable(mask) else mask.copy(); first = full.copy()
    for _ in range(n):
        total, count = np.zeros((w, w, 3), np.float32), np.zeros((w, w, 1), np.float32)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (-1, -1), (1, -1), (-1, 1)):
            f = np.roll(full, (dy, dx), (0, 1))[..., None]; total += np.roll(a[..., :3], (dy, dx), (0, 1)) * f; count += f
        new = ~full & (count[..., 0] > 0); a[new, :3] = (total / np.maximum(count, 1))[new]; full |= new
    a[~full, :3] = a[first, :3].mean(0); a[..., 3] = 1; img.pixels.foreach_set(a.ravel()); return first
def pisir(name, size, samples): # sanat.bake'in pişirme yarısı.
    scene = bpy.context.scene; scene.render.engine = 'CYCLES'; scene.cycles.use_denoising = False; scene.render.bake.margin = 0
    for kind, bake_type in (("renk", 'EMIT'), ("kabartma", 'NORMAL')):
        img = bpy.data.images.new(f"{name}_{kind}", size, size, alpha=False)
        if kind == "kabartma": img.colorspace_settings.name = 'Non-Color'
        for m in sanat._mats.values():
            nt = m.node_tree; t = nt.nodes.get("hedef") or nt.nodes.new("ShaderNodeTexImage"); t.name = "hedef"; t.image = img; nt.nodes.active = t
            nt.links.new(nt.nodes[m[kind]].outputs[0], nt.nodes[m["cikis"]].inputs[0])
        scene.cycles.samples = samples if kind == "renk" else 4
        bpy.ops.object.bake(type=bake_type)
        full = dilate(img, (lambda a: a[..., :3].max(2) > 0) if kind == "renk" else full)
        img.filepath_raw = str(ROOT / f"assets/textures/{name}_{kind}.{'jpg' if kind == 'renk' else 'png'}"); img.file_format = 'JPEG' if kind == "renk" else 'PNG'
        scene.render.image_settings.quality = 92; img.save(); print(kind, "sn", round(time.time() - t0))
for o in bpy.context.scene.objects: o.select_set(o in objs)
pisir("kasaba", SIZE, 5 if FAST else 8)
plain = bpy.data.materials.new("boya")
for o in objs: o.data.materials.clear(); o.data.materials.append(plain)
probe = {m: [tuple(parts[n].data.uv_layers.active.data[l].uv) for l in parts[n].data.polygons[i].loop_indices] for m, (_, n, i) in probe.items()}
for name, l in lights.items(): parts[name] = join([parts[name], l], name)

# ===== UZAK ADACIKLAR: kopup giden mahalleler; pencerelerinde hâlâ ışık var. Atlasta yer tutmaz, var olan boyadan örnek alır.
def far(name, objs, lit):
    t = join(objs, name); me = t.data; uv = (me.uv_layers[0] if me.uv_layers else me.uv_layers.new(name="UVMap")).data; back = probe["kaya"]
    for p in me.polygons:
        q = probe.get(me.materials[p.material_index].name, back)
        for k, l in enumerate(p.loop_indices): uv[l].uv = q[k % 3]
    me.materials.clear(); me.materials.append(plain)
    for p in me.polygons: p.material_index = 0
    parts[name] = join([t, *lit], name)
def crag(x, y, top, w, deep, n=8):
    o = put(rock(w, w * .8, deep, n), (x, y, top)); return o
def hut(x, y, z, w, h, lean, turn=0.0):
    o = [box((w, w * .8, h), PLASTER, (0, 0, h / 2), rough=.05), box((w * 1.04, w * .84, h * .35), WALL, (0, 0, h * .17), rough=.05)]
    zr = h + w * .75; o.append(ham([V(-w * .5, -w * .4, h), V(w * .5, -w * .4, h), V(0, -w * .4, zr - .1), V(-w * .5, w * .4, h), V(w * .5, w * .4, h), V(0, w * .4, zr - .1)], [(0, 1, 2), (4, 3, 5)], PLASTER))
    o += [slates((0, -w * .52, zr), (0, w * 1.04, 0), (s * w * .66, 0, -w * .95), step=(w * .26, w * .3), chance=.08, lift=.09) for s in (-1, 1)] + [box((w * .18, w * .18, w * .6), STONE, (w * .25, w * .1, zr - .05), rough=.04)]
    l = [box((w * .22, .04, h * .24), FIRE, (w * dx, -w * .4 - .03, h * dz), rough=0) for dx, dz in ((-.2, .62), (.2, .66))] + [box((w * .16, .04, w * .16), FIRE, (0, -w * .4 - .03, h + w * .22), rough=0)]
    for q in o + l: q.data.transform(Matrix.LocRotScale(V(x, y, z), Euler((0, lean, turn)), None))
    return o, l
def cluster(name, rocks, huts, extra=(), more=()):
    o, l = [crag(*r) for r in rocks] + list(extra), list(more)
    for h in huts: a, b = hut(*h); o += a; l += b
    far(name, o, l)
cluster("kule_0", [(0, 0, 6.5, 8.5, 6.3), (3.9, .8, 5.2, 3.2, 3.6), (-4.6, -.5, 4.4, 1.6, 1.8, 6)], [(-2.0, 0, 6.4, 2.6, 2.7, .05, .2), (.8, 1.0, 6.4, 2.2, 4.3, -.04, -.15), (2.2, -1.2, 6.4, 1.7, 1.7, .08, .4), (4.1, .7, 5.1, 1.5, 1.6, -.12, -.3)], [beam((2.6, .2, 6.35), (4.0, .6, 5.3), .5, .08, PALE)])
def watch(): # Gözcü kulesi: tepesindeki ateş, yolunu yitiren kuryelere işaret.
    b = 7.0; o = [put(lathe([(1.5, 0), (1.25, 1.2), (1.05, 4.5), (1.15, 5.0), (1.5, 5.4), (1.5, 5.9)], WALL, 9, .08), (0, 0, b))] + [box((.45, .35, .5), STONE, (math.cos(a) * 1.35, math.sin(a) * 1.35, b + 6.1), (0, 0, a), .04) for a in [math.tau * k / 7 for k in range(7) if k != 4]]
    o += [beam((math.cos(a) * 1.0, math.sin(a) * 1.0, b + 5.8), (math.cos(a) * .95, math.sin(a) * .95, b + 7.5), .16, .16) for a in (.8, 2.4, 3.9, 5.5)] + [put(lathe([(1.6, 0), (.75, 1.1), (.05, 2.5)], SLATE, 8, .07), (0, 0, b + 7.4)), beam((.2, -1.2, b + 2.6), (2.2, -1.5, b + .1), .14, .14, PALE)]
    l = [put(orb(.42, FIRE, 1, .05, scale=(1, 1, 1.3)), (0, 0, b + 6.4)), box((.3, .05, .6), FIRE, (.1, -1.17, b + 2.6), rough=0), box((.26, .05, .5), FIRE, (-.3, -1.1, b + 4.1), rough=0)]
    c = Matrix.Rotation(.05, 4, 'Y')
    for q in o + l: q.data.transform(c)
    return o, l
a, b = watch(); cluster("kule_1", [(.3, 0, 7.1, 4.8, 7.0), (-2.9, .4, 5.0, 1.4, 1.6, 6)], [(1.75, .7, 7.0, 1.3, 1.3, .1, -.3)], a, b)
def mill(): # Yel değirmeni: iki kanadı kopuk; rüzgâr adayı usulca döndürüyor.
    b = 4.6; o = [put(lathe([(1.55, 0), (1.3, 1.6), (1.0, 4.0)], PLASTER, 9, .07), (0, 0, b)), put(lathe([(1.6, 0), (1.5, 1.2)], WALL, 9, .07), (0, 0, b)), put(lathe([(1.2, 0), (.8, .8), (.05, 1.7)], SLATE, 8, .06), (0, 0, b + 3.95)), beam((0, -.6, b + 4.2), (0, -1.7, b + 4.3), .25, .25)]
    for k, L in enumerate((3.0, 1.3, 2.9, 2.2)):
        t = k * math.pi / 2 + .5; d, c = V(math.cos(t), 0, math.sin(t)), V(0, -1.6, b + 4.3); e = V(-d.z, 0, d.x); o.append(beam(c, c + d * L, .14, .14, PALE))
        if L > 2: o.append(sheet(c + d * .6 + e * .08, c + d * L * .95 + e * .08, c + d * L * .93 + e * .7, c + d * .7 + e * .65, SACK, 2, 1)); o[-1].data.flip_normals() if o[-1].data.polygons[0].normal.y > 0 else None
    return o, [box((.32, .05, .5), FIRE, (.1, -1.35, b + 2.2), rough=0), box((.45, .05, .8), FIRE, (-.4, -1.55, b + .7), rough=0)]
a, b = mill(); cluster("kule_2", [(0, 0, 4.7, 7.6, 4.6), (4.6, .3, 3.6, 2.2, 2.4, 7), (-4.4, 1.0, 5.4, 1.5, 1.6, 6)], [(-2.3, .3, 4.6, 1.7, 1.5, -.07, .25), (2.2, .6, 4.6, 1.9, 1.7, .06, -.25)], a, b)

for o in parts.values(): # Oyun yardımcı nitelikleri taşımasın.
    for n in ("yon", "guc", "yazi", "gorunur", "acik", "kayma", "fener0", "fener1", "fener2"):
        if n in o.data.attributes: o.data.attributes.remove(o.data.attributes[n])
    c = [v.co for v in o.data.vertices]; print("%s %.1fx%.1f h%.2f..%.2f" % (o.name, max(v.x for v in c) - min(v.x for v in c), max(v.y for v in c) - min(v.y for v in c), min(v.z for v in c), max(v.z for v in c)), sum(len(p.vertices) - 2 for p in o.data.polygons), end="; ")
print()
export(list(parts.values()), "assets/models/MDL_031.glb", 45000)
