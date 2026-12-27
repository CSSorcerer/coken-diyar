"""Yıkım parçalarının ortak kesme tezgâhı (GDD 15 "Tavan ve yapı yıkımı"). MDL_037 ve MDL_038 kullanır.
- al(): kırılacak şeyi takımın kendi GLB'sinden alır; dış yüzü o takımın dokusundan yeniden pişer. Kırık parça, kırılan şeyin aynısıdır.
- kes(): düzlemle böler, ağzı taze ve soluk taşla kapatır. Aynı düzlem iki yarıda aynı kırığı verir.
Lonca yazısı, zincir, kafatası, koli gibi yardımcılar MDL_030'un baş bölümünden okunur (tek kaynak orada)."""
import sys, re, pathlib
HERE = pathlib.Path(__file__).parent
sys.path.insert(0, str(HERE))
from sanat import *
import sanat
from mathutils.bvhtree import BVHTree
from bpy_extras.mesh_utils import mesh_linked_uv_islands

_ns = {"__file__": str(HERE / "MDL_030.py"), "__name__": "zindan_bas"}
exec(compile((HERE / "MDL_030.py").read_text().split("# ================= Zemin:")[0], "MDL_030.py", "exec"), _ns)
ZINDAN = {k: _ns[k] for k in "FLOOR SLAB BED STONE MARBLE WOOD IRON RUST WAX BONE CLAY CARD CORD WEB SOIL VOID".split()}
CELLS = {k: _ns[k] for k in "FACE EFFIGY PARCEL TABLET SEAL BAND TALLY ROUTES KEY LABEL ASLEEP".split()}
FACE, EFFIGY, PARCEL, TABLET, SEAL, BAND, TALLY, ROUTES, KEY, LABEL, ASLEEP = CELLS.values()
crypt, tube, branch, lathe, put, move, carve, link, chain, skull_parts, V, R, FAST = (_ns[k] for k in "crypt tube branch lathe put move carve link chain skull_parts V R FAST".split())

_put = put
def put(o, *a, **k):
    """Tek nesne ya da liste."""
    return [_put(x, *a, **k) for x in o] if isinstance(o, list) else _put(o, *a, **k)

def mezarlik_boya():
    """MDL_024'ün boyaları, oyma eklenmiş hâliyle."""
    out = {}
    for line in (HERE / "MDL_024.py").read_text().splitlines():
        if re.match(r'[A-Z]+ = paint\("', line): exec(line.replace('paint("', 'crypt("m_').rstrip()[:-1] + ", engrave=True)", {"crypt": crypt}, out)
    return out

# ================= Boya ekleri
UP = [(0.0, (0.2, 0.2, 0.32)), (0.5, (0.62, 0.62, 0.74)), (1.0, (1.05, 1.03, 1.0))] # sanat.paint'in boyanmış ışığı
SOFT = [(0.0, (0.56, 0.56, 0.66)), (0.5, (0.8, 0.8, 0.86)), (1.0, (1.02, 1.0, 0.98))] # Havada dönen parça: her yanı okunur
def _ramp(nt, fac, stops):
    n = nt.nodes.new("ShaderNodeValToRGB"); nt.links.new(fac, n.inputs[0])
    while len(n.color_ramp.elements) < len(stops): n.color_ramp.elements.new(.5)
    for e, (p, c) in zip(n.color_ramp.elements, stops): e.position = p; e.color = (*c, 1)
    return n.outputs[0]
def _math(nt, op, a, b=0.0):
    n = nt.nodes.new("ShaderNodeMath"); n.operation = op
    for s, v in zip(n.inputs, (a, b)):
        if isinstance(v, bpy.types.NodeSocket): nt.links.new(v, s)
        else: s.default_value = v
    return n.outputs[0]
def _mix(nt, fac, a, b, blend="MIX"):
    n = nt.nodes.new("ShaderNodeMix"); n.data_type = "RGBA"; n.blend_type = blend; n.clamp_factor = True
    for s, v in ((n.inputs[0], fac), (n.inputs[6], a), (n.inputs[7], b)):
        if isinstance(v, bpy.types.NodeSocket): nt.links.new(v, s)
        else: s.default_value = v
    return n.outputs[2]
def leke(m, dark, pale, wet):
    """Köşe niteliği 'leke': x karartır (yarığın içi), y soldurur (taş unu), z sızan şeyin rengi."""
    nt = m.node_tree; emit = nt.nodes[m["renk"]]; c = emit.inputs["Color"].links[0].from_socket
    at = nt.nodes.new("ShaderNodeAttribute"); at.attribute_name = "leke"; s = nt.nodes.new("ShaderNodeSeparateXYZ"); nt.links.new(at.outputs["Vector"], s.inputs[0])
    for k, h in ((2, wet), (1, pale), (0, dark)): c = _mix(nt, s.outputs[k], c, (*linear(h), 1))
    nt.links.new(c, emit.inputs["Color"]); return m
_soft = {}
def ucan(m):
    """Boyanın yumuşak ışıklı eşi: dönerek düşen parçalar için."""
    if m.name.endswith("_ucan"): return m
    if m.name not in _soft:
        n = m.copy(); n.name = m.name + "_ucan"; one = n.node_tree.nodes.get("yeni_isik")
        for r in [one] if one else n.node_tree.nodes:
            if r.type == 'VALTORGB' and len(r.color_ramp.elements) == 3 and abs(r.color_ramp.elements[0].color[2] - .32) < .004 and abs(r.color_ramp.elements[0].color[0] - .2) < .004:
                for e, (p, c) in zip(r.color_ramp.elements, SOFT): e.color = (*c, 1)
        sanat._mats[n.name] = _soft[m.name] = n
    return _soft[m.name]

class Takim:
    """Kırılacak şeylerin durduğu GLB ve dokusu."""
    def __init__(self, glb, atlas):
        old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=str(ROOT / glb))
        self.src = {o.name: o for o in set(bpy.data.objects) - old if o.type == 'MESH'}
        for o in set(bpy.data.objects) - old: bpy.context.scene.collection.objects.unlink(o)
        self.isl = {}
        img = [bpy.data.images.load(str(ROOT / f"assets/textures/{atlas}_{k}")) for k in ("renk.jpg", "kabartma.png")]; img[1].colorspace_settings.name = 'Non-Color'
        def ham(name, *_, **__): # Eski doku + yeni yöne göre ışık + yeni köşe gölgesi. Düğüm adları sanat.paint ile aynı düzende.
            m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); N, L = nt.nodes.new, nt.links.new
            uv = N("ShaderNodeUVMap"); uv.uv_map = "eski"; t = [N("ShaderNodeTexImage") for _ in img]
            for a, b in zip(t, img): a.image = b; L(uv.outputs[0], a.inputs[0])
            geo = N("ShaderNodeNewGeometry"); was = N("ShaderNodeAttribute"); was.attribute_name = "eski_yon"; f = []
            for v in (geo.outputs["Normal"], was.outputs["Vector"]):
                s = N("ShaderNodeSeparateXYZ"); L(v, s.inputs[0]); f.append(_ramp(nt, _math(nt, "ADD", _math(nt, "MULTIPLY", s.outputs[2], .5), .5), UP))
            f[0].node.name = "yeni_isik"
            d = N("ShaderNodeVectorMath"); d.operation = "DIVIDE"; L(f[0], d.inputs[0]); L(f[1], d.inputs[1])
            k = N("ShaderNodeVectorMath"); k.operation = "MINIMUM"; L(d.outputs[0], k.inputs[0]); k.inputs[1].default_value = (2.3,) * 3
            c = N("ShaderNodeVectorMath"); c.operation = "MULTIPLY"; L(t[0].outputs[0], c.inputs[0]); L(k.outputs[0], c.inputs[1])
            ao = N("ShaderNodeAmbientOcclusion"); ao.inputs["Distance"].default_value = .3; ao.samples = 5; ao.only_local = True
            col = _mix(nt, 1.0, c.outputs[0], _ramp(nt, ao.outputs[1], [(0.0, (.2, .18, .3)), (.5, (.7, .68, .78)), (.85, (1, 1, 1))]), "MULTIPLY")
            e = N("ShaderNodeEmission"); L(col, e.inputs[0]); nm = N("ShaderNodeNormalMap"); nm.uv_map = "eski"; L(t[1].outputs[0], nm.inputs["Color"])
            z = N("ShaderNodeMath"); z.inputs[0].default_value = z.inputs[1].default_value = 0; b = N("ShaderNodeBump"); b.inputs["Strength"].default_value = .4; b.inputs["Distance"].default_value = .06
            L(z.outputs[0], b.inputs["Height"]); L(nm.outputs[0], b.inputs["Normal"]); bs = N("ShaderNodeBsdfDiffuse"); L(b.outputs[0], bs.inputs["Normal"])
            o = N("ShaderNodeOutputMaterial"); L(e.outputs[0], o.inputs[0]); m["renk"], m["kabartma"], m["cikis"] = e.name, bs.name, o.name
            sanat._mats[name] = m; return m
        keep, _ns["paint"] = _ns["paint"], ham
        self.mat = crypt("takim", engrave=True); _ns["paint"] = keep
    def al(self, name, test=None, oran=1.0):
        """Adacıkları seç: test(alt köşe, üst köşe). Işıklı (alev) yüzler gelmez. oran: üçgen azaltma."""
        if name not in self.isl:
            me = self.src[name].data.copy(); bm = bmesh.new(); bm.from_mesh(me)
            bmesh.ops.delete(bm, geom=[f for f in bm.faces if me.materials[f.material_index].name.startswith("isik")], context='FACES')
            bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bm.normal_update()
            for f in bm.faces: f.smooth = True
            for e in bm.edges: e.smooth = not (e.is_manifold and e.calc_face_angle(0) > math.radians(38))
            bm.to_mesh(me); bm.free(); me.uv_layers[0].name = "UVMap"; me.uv_layers.new(name="eski")
            if "custom_normal" in me.attributes: me.attributes.remove(me.attributes["custom_normal"])
            a = me.attributes.new("eski_yon", 'FLOAT_VECTOR', 'CORNER'); a.data.foreach_set("vector", [x for c in me.corner_normals for x in c.vector])
            me.attributes.new("acik", 'BOOLEAN', 'FACE').data.foreach_set("value", [True] * len(me.polygons))
            me.attributes.new("kayma", 'FLOAT_VECTOR', 'POINT'); me.materials.clear(); me.materials.append(self.mat); self.isl[name] = me
        me = self.isl[name].copy(); bm = bmesh.new(); bm.from_mesh(me); seen = set(); dead = []
        for v in bm.verts:
            if v in seen: continue
            st, isl = [v], []; seen.add(v)
            while st:
                a = st.pop(); isl.append(a)
                for e in a.link_edges:
                    b = e.other_vert(a)
                    if b not in seen: seen.add(b); st.append(b)
            lo = V([min(q.co[i] for q in isl) for i in range(3)]); hi = V([max(q.co[i] for q in isl) for i in range(3)])
            if test and not test(lo, hi): dead += isl
        bmesh.ops.delete(bm, geom=dead, context='VERTS'); assert bm.faces, name
        for f in bm.faces: f.material_index = 0
        bm.to_mesh(me); bm.free(); o = bpy.data.objects.new("p", me); bpy.context.scene.collection.objects.link(o)
        if oran < 1:
            m = o.modifiers.new("d", 'DECIMATE'); m.ratio = oran; me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); o.modifiers.clear(); o.data = me
        return o

# ================= Kesme
def tek(*objs):
    """Listeyi tek nesne yapar; iç içe liste olur."""
    def ac(x): return [z for y in x for z in ac(y)] if isinstance(x, (list, tuple)) else [x]
    out = ac(objs); return join(out, "p") if len(out) > 1 else out[0]
def kopya(o):
    c = o.copy(); c.data = o.data.copy(); bpy.context.scene.collection.objects.link(c); return c
def sil(*objs):
    for o in objs: bpy.data.objects.remove(o)
def slot(o, mat):
    for n, m in enumerate(o.data.materials):
        if m == mat: return n
    o.data.materials.append(mat); return len(o.data.materials) - 1
def kes(o, p, n, taze, jag=.03, freq=5.0, derin=1.0, sade=False, bos=False):
    """bos: içi boş kap, ağız kapanmaz. n yönündeki yanı atar, ağzı kırık taşla kapatır. Pürüz yere bağlıdır: iki yarı birbirine oturur."""
    p, n = V(p), V(n).normalized(); k = slot(o, taze); bm = bmesh.new(); bm.from_mesh(o.data)
    r = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], dist=1e-5, plane_co=p, plane_no=n, clear_outer=True)
    cut = {e for e in r["geom_cut"] if isinstance(e, bmesh.types.BMEdge)}; loops = []
    while cut: # Kesik kenarları halka halka topla.
        e = cut.pop(); a, b = e.verts; ring = [a, b]
        while ring[-1] != a:
            nxt = next((x for x in ring[-1].link_edges if x in cut), None)
            if not nxt: break
            cut.discard(nxt); ring.append(nxt.other_vert(ring[-1]))
        if ring[-1] == a: ring.pop()
        if len(ring) > 2: loops.append(ring)
    kay = bm.verts.layers.float_vector.get("kayma"); wob = lambda q: noise.noise(q * freq + V((9.1, 3.7, 5.3))) + .5 * noise.noise(q * freq * 2.7)
    for ring in loops:
        c = sum((v.co for v in ring), V()) / len(ring); size = max((v.co - c).length for v in ring)
        base = [v.co.copy() for v in ring]; j = min(jag, size * .35)
        def new(q, d):
            v = bm.verts.new(q + n * wob(q) * j * d * derin)
            if kay: v[kay] = ring[0][kay]
            return v
        adim = 2 if len(ring) >= 10 else 1; ic = list(range(0, len(ring), adim))
        mid = new(c, 2.2); inner = None if sade else [new(base[i].lerp(c, .42 + .16 * noise.noise(base[i] * 7)), 1.9) for i in ic]
        for v, q in zip(ring, base): v.co = q + n * wob(q) * j
        m = len(ring); fs = []
        if bos: bm.verts.remove(mid); [bm.verts.remove(v) for v in inner or []]; continue
        for i in range(m):
            a, b = i, (i + 1) % m
            if sade: fs.append(bm.faces.new((ring[a], ring[b], mid)))
            else:
                p_, q_ = inner[a // adim], inner[(b // adim if b % adim == 0 else a // adim) % len(inner)]
                fs.append(bm.faces.new((ring[a], ring[b], q_)))
                if p_ != q_: fs += [bm.faces.new((ring[a], q_, p_)), bm.faces.new((p_, q_, mid))]
        bm.normal_update()
        if sum((f.normal * f.calc_area() for f in fs), V()).dot(n) < 0: bmesh.ops.reverse_faces(bm, faces=fs)
        for f in fs: f.material_index = k; f.smooth = False
    ac = bm.faces.layers.bool.get("acik")
    if ac:
        for f in bm.faces:
            if f.material_index == k: f[ac] = False
    bm.to_mesh(o.data); bm.free(); return o
def bol(o, p, n, taze, jag=.03, **kw):
    """İkiye böl: (n'nin gerisi, n'nin ilerisi)."""
    b = kopya(o); return kes(o, p, n, taze, jag, **kw), kes(b, p, -V(n), taze, jag, **kw)
def bas(o, q=(0, 0, 0)):
    """Orta noktasını q'ya getir."""
    cs = [v.co for v in o.data.vertices]; c = V([(min(v[i] for v in cs) + max(v[i] for v in cs)) / 2 for i in range(3)]); return put(o, V(q) - c)
def yat(o, x, y, rot=(0, 0, 0), sink=.02, tavan=None, taze=None, egim=(0, 0, 1)):
    """Parçayı çevir, yere otur; tavan verilirse üstü taze yüzle kopmuş olur."""
    bas(o); put(o, rot=rot); put(o, (0, 0, -min(v.co.z for v in o.data.vertices) - sink))
    if tavan: kes(o, (0, 0, tavan), egim, taze, .035)
    return put(o, (x, y, 0))
def boya_ver(o, **by): # Köşe lekesi: by = fonksiyon(köşe) -> (koyu, soluk, sızan)
    a = o.data.attributes.new("leke", 'FLOAT_VECTOR', 'POINT')
    for v, d in zip(o.data.vertices, a.data): d.vector = by["f"](v.co)
    return o

# ================= Moloz, toz, çatlak
def moloz(n, x, y, r, yay, mat, taze, z=0.0):
    """Ufak kırıklar: birkaç yüzü eski, birkaçı taze."""
    out = []
    for _ in range(n):
        a, d, s = R(0, math.tau), yay * math.sqrt(R(.05, 1)), r * R(.55, 1.35); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
        for v in bm.verts: v.co = V((v.co.x * s * R(1.2, 2.2), v.co.y * s * R(1.1, 1.9), v.co.z * s * R(.8, 1.5)))
        o = make(bm, mat, s * .35, 9, sharp=25); k = slot(o, taze)
        for q in range(0, 12, 2):
            if R(0, 1) < .42: o.data.polygons[q].material_index = o.data.polygons[q + 1].material_index = k
        out.append(put(o, (x + math.cos(a) * d, y + math.sin(a) * d, z + s * .35), (R(-.5, .5), R(-.5, .5), R(0, 6))))
    return out
def toz(x, y, rx, ry, h, mat, yan=15, halka=(1.0, .68), leke_=None):
    """Alçak yığın: kenarı sıfıra iner ve zemin rengine karışır, dilleri düzensiz."""
    bm = bmesh.new(); s = R(0, 90); rings = []; tone = []
    for i, t in enumerate(halka):
        ring = []
        for k in range(yan):
            a = math.tau * (k + .5 * (i % 2)) / yan; w = 1 + .5 * noise.noise(V((math.cos(a) * 1.7, math.sin(a) * 1.7, s))) + (R(-.2, .12) if i == 0 else R(-.08, .08))
            q = V((math.cos(a) * rx * t * w, math.sin(a) * ry * t * w, 0)); q.z = h * (1 - t) * 1.25 * (1 + .8 * noise.noise(q * 5 + V((s, 0, 0)))) + .002; ring.append(bm.verts.new(q)); tone.append((.72, 0, 0) if i == 0 else (.12, R(0, .3), 0))
        rings.append(ring)
    top = bm.verts.new((R(-.1, .1) * rx, R(-.1, .1) * ry, h)); tone.append((0, .35, 0))
    for a, b in zip(rings, rings[1:]):
        for k in range(yan):
            k2 = (k + 1) % yan; bm.faces.new((a[k], a[k2], b[k])); bm.faces.new((a[k2], b[k2], b[k]))
    for k in range(yan): bm.faces.new((rings[-1][k], rings[-1][(k + 1) % yan], top))
    o = make(bm, mat, 0, sharp=70)
    if sum(p.normal.z for p in o.data.polygons) < 0: o.data.flip_normals()
    at = o.data.attributes.new("leke", 'FLOAT_VECTOR', 'POINT')
    for v, d, q in zip(o.data.vertices, at.data, tone): d.vector = leke_(v.co) if leke_ else q
    return put(o, (x, y, 0))
def yarik(pts, w, mat, uc=.12, kalk=1.0, sizan=0.0): # w: uzaktan da okunsun diye 1.5 katı çizilir
    """Çatlak şeridi: kabarmış soluk dudak, siyah öz. En çok 2 cm yüksek."""
    w *= 1.5; bm = bmesh.new(); lay = []; rows = []; pts = [V((*p, 0)) for p in pts]; m = len(pts) - 1
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, m)] - pts[max(i - 1, 0)]).normalized(); q = V((-d.y, d.x, 0)); t = 1 - (1 - uc) * i / m; k = w * t * R(.7, 1.3)
        zl, zr = R(.007, .018) * kalk * (.4 + .6 * t), R(.004, .012) * kalk * (.4 + .6 * t)
        rows.append([bm.verts.new(p + q * a + V((0, 0, z))) for a, z in ((-k * 1.35 - .014, .0008), (-k, zl), (-k * .72, .004), (k * .72, .004), (k, zr), (k * 1.35 + .014, .0008))]); lay.append(t)
    for a, b in zip(rows, rows[1:]):
        for k in range(5): bm.faces.new((a[k], b[k], b[k + 1], a[k + 1]))
    bm.verts.index_update(); role = {}
    for r, t in zip(rows, lay):
        for k, v in enumerate(r): role[v.index] = [(.3, 0, 0), (0, .42, 0), (1, 0, 0), (1, 0, 0), (0, .25, 0), (.3, 0, 0)][k] if t > uc + .01 else (.6, 0, 0)
        if sizan: role[r[0].index] = role[r[5].index] = (.1, 0, sizan)
    o = make(bm, mat, 0, sharp=80)
    if sum(p.normal.z for p in o.data.polygons) < 0: o.data.flip_normals()
    a = o.data.attributes.new("leke", 'FLOAT_VECTOR', 'POINT')
    for n, d in enumerate(a.data): d.vector = role[n]
    return o
def yol(x, y, a, boy, adim=5, sap=.35):
    out = [(x, y)]
    for _ in range(adim): a += R(-sap, sap); x += math.cos(a) * boy / adim; y += math.sin(a) * boy / adim; out.append((x, y))
    return out
def levha(poly, mat, taze, kalkik, z=.018):
    """Yerinden oynamış ince taş: 'kalkik' köşesi yukarıda, ötekiler yerde."""
    bm = bmesh.new(); m = len(poly); top = []
    for i, (x, y) in enumerate(poly): top.append(bm.verts.new((x, y, z if i == kalkik else (.009 if (i - kalkik) % m in (1, m - 1) else .003))))
    low = [bm.verts.new((v.co.x, v.co.y, 0)) for v in top]; bm.faces.new(top)
    for i in range(m): bm.faces.new((top[i], low[i], low[(i + 1) % m], top[(i + 1) % m]))
    o = make(bm, mat, 0, sharp=12); k = slot(o, taze)
    for p in o.data.polygons:
        if abs(p.normal.z) < .5: p.material_index = k
        elif p.normal.z < 0: p.flip()
    return o
def ince_moloz(n, x, y, yay, mat):
    """Çatlağın kustuğu kum: 2 cm'yi geçmez."""
    out = []
    for _ in range(n):
        a, d, s = R(0, 6.28), yay * R(.1, 1), R(.012, .03); bm = bmesh.new(); vs = [bm.verts.new((math.cos(t) * s * R(.7, 1.3), math.sin(t) * s, 0)) for t in (0, 1.6, 3.1, 4.7)]; c = bm.verts.new((0, 0, R(.009, .018)))
        for i in range(4): bm.faces.new((vs[i], vs[(i + 1) % 4], c))
        o = make(bm, mat, 0, sharp=20)
        if sum(p.normal.z for p in o.data.polygons) < 0: o.data.flip_normals()
        out.append(put(o, (x + math.cos(a) * d, y + math.sin(a) * d, 0), (0, 0, R(0, 6))))
    return out

# ================= İki takımın ortak parçaları (BOY: takımın verdiği boyalar)
BOY = {}
def kesek(): return [put(orb(.09, BOY["SOIL"], 1, .03, 9, (1.1, .9, .6))), put(orb(.085, BOY["MOSS"], 1, .028, 11, (1.15, .95, .45)), (0, 0, .035))] + [tube([(V((x, y, -.03)), .008), (V((x * 1.5, y * 1.6, -.09)), .006), (V((x * 1.4 + .02, y * 2.0, -.15)), .002)], BOY["CORD"], 3) for x, y in ((.04, .02), (-.03, .03), (0, -.04))]
def ot(p, n=5, s=1.0): return [put(tube([(V((x * .3, y * .3, 0)), .008), (V((x, y, h)), .002)], BOY["MOSS"], 3), p, (0, 0, 0), s) for x, y, h in ((R(-.07, .07), R(-.07, .07), R(.05, .11)) for _ in range(n))]
def kesek_at(p, s=1.0, turn=0.0): return move(kesek()[:2], p, (0, 0, turn), (s, s, s * .7)) + ot((p[0], p[1], p[2] + .05 * s), 4, s)
def etiket(p, turn, tilt=0.0):
    c = carve(put(block((.2, .012, .13), BOY["CARD"], .004, 0, 0), (0, 0, -.16)), LABEL, (0, -.006, -.16), (.17, 0, 0), (0, 0, .1), (0, -1, 0))
    return move([c, tube([(V((0, 0, .02)), .007), (V((.01, 0, -.05)), .006), (V((0, 0, -.1)), .006)], BOY["CORD"], 3)], p, (tilt, 0, turn))
def kiymik(p, d, r, n=7): # Lif lif açılmış uç
    d = V(d).normalized(); q = d.to_track_quat('Z', 'Y'); p = V(p); out = []
    for k in range(n):
        a = math.tau * k / n + R(-.2, .2); s = r * (.75 if k % 2 else .45); e = p + q @ V((math.cos(a) * s, math.sin(a) * s, 0)); out.append(tube([(e - d * .05, r * .3), (e + d * R(.03, .07), r * .22), (e + d * R(.12, .24) + q @ V((math.cos(a) * r * .25, math.sin(a) * r * .25, 0)), .003)], BOY["HEART"], 3))
    return out
def tambur(src, z0, z1): # Yalnız ortası z0-z1 arasında kalan adacıklar
    o = kopya(src); bm = bmesh.new(); bm.from_mesh(o.data); bm.normal_update(); seen = set(); dead = []
    for v in bm.verts:
        if v in seen: continue
        st, isl = [v], []; seen.add(v)
        while st:
            q = st.pop(); isl.append(q)
            for e in q.link_edges:
                w = e.other_vert(q)
                if w not in seen: seen.add(w); st.append(w)
        mid = (min(q.co.z for q in isl) + max(q.co.z for q in isl)) / 2
        if not z0 < mid < z1: dead += isl
    bmesh.ops.delete(bm, geom=dead, context='VERTS'); bm.to_mesh(o.data); bm.free(); return o
def yatir(o, x, y, roll, yaw, sink, dip=0.0): # Ekseni +X'e yatar, kendi çevresinde yuvarlanmış
    bas(o); put(o, rot=(0, 0, roll)); put(o, rot=(0, math.pi / 2 + dip, 0)); put(o, rot=(0, 0, yaw)); return put(o, (x, y, -min(v.co.z for v in o.data.vertices) - sink))
def yuzu_yukari(o, x, y, yaw, sink, tilt=0.0): bas(o); put(o, rot=(-math.pi / 2 + tilt, 0, 0)); put(o, rot=(0, 0, yaw)); return put(o, (x, y, -min(v.co.z for v in o.data.vertices) - sink))
def egri_direk(o, z0, z1, ang, yone): # Direği yone (z çevresi açı) doğrultusunda büker
    bm = bmesh.new(); bm.from_mesh(o.data)
    for k in range(1, 5): bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], dist=1e-5, plane_co=(0, 0, z0 + (z1 - z0) * k / 5), plane_no=(0, 0, 1))
    d, s = V((math.cos(yone), math.sin(yone), 0)), V((-math.sin(yone), math.cos(yone), 0)); L_ = z1 - z0
    for v in bm.verts:
        z = v.co.z
        if z <= z0: continue
        u = v.co.dot(d); w = v.co.dot(s); t = min(1, (z - z0) / L_); th = ang * t; r = L_ / ang; c = V((0, 0, z0)) + d * r * (1 - math.cos(th)) + V((0, 0, r * math.sin(th)))
        c += (d * math.sin(ang) + V((0, 0, math.cos(ang)))) * max(0, z - z1); v.co = c + s * w + (d * math.cos(th) - V((0, 0, math.sin(th)))) * u
    bm.to_mesh(o.data); bm.free(); return o
def yatak(o, mat, eksen=0, sinir=.8, yon=0):
    """Taşın harca oturan yüzü: takımda hiç görünmezdi, dokusu karanlıktır; harç kalıntısıyla boyanır."""
    k = slot(o, mat); ac = o.data.attributes["acik"].data
    for p in o.data.polygons:
        n = p.normal[eksen]
        if (n * yon if yon else abs(n)) > sinir: p.material_index = k; ac[p.index].value = False
    return o

def catlaklar(add, CR, FLOOR, FRESH, DUST, sizan):
    """Dört iz. 0: derzi izleyen uzun yarık. 1: küçük taşın yıldızı. 2: iri taşın ezdiği yer. 3: ağır vuruşun çukuru."""
    a = yol(-.12, .03, .25, .95, 7, .32); b = yol(-.12, .03, 3.5, .6, 5, .3)
    o = [yarik(a, .026, CR), yarik(b, .024, CR), yarik(yol(*a[3], 1.2, .3, 3), .013, CR), yarik(yol(*a[5], -.9, .22, 3), .011, CR), yarik(yol(*b[2], 2.1, .26, 3), .012, CR)]
    o += [levha([(-.2, .06), (-.04, .07), (-.0, .2), (-.17, .22)], FLOOR, FRESH, 0), levha([(-.18, -.03), (-.03, -.02), (.05, -.12), (-.12, -.19)], FLOOR, FRESH, 1), levha([(.28, .1), (.42, .16), (.36, .27)], FLOOR, FRESH, 1, .013)]
    add("catlak_0", *o, *ince_moloz(12, 0, 0, .5, FRESH))
    def yildiz(n, boy, w, faz, ic, plaka, kum, siz=0.0, yay_=()):
        o = []; angs = [faz + math.tau * k / n + R(-.22, .22) for k in range(n)]; rays = []
        for k, t in enumerate(angs):
            l = boy * (R(.8, 1.0) if k % 2 == 0 else R(.5, .72)); p = yol(math.cos(t) * ic * .4, math.sin(t) * ic * .4, t, l, 4, .3); rays.append(p); o.append(yarik(p, w * R(.8, 1.15), CR, sizan=siz if k in (0, 2, 5) else 0))
            if k % 2 == 0: o.append(yarik(yol(*p[2], t + R(.5, .9) * (1 if k % 4 else -1), l * .5, 2), w * .5, CR))
        for r_, k0, k1 in yay_: # Halka çatlak: ezilen yerin sınırı.
            o.append(yarik([(math.cos(t) * r_ * R(.93, 1.07), math.sin(t) * r_ * R(.93, 1.07)) for t in [angs[k0] + (angs[k1] - angs[k0]) * i / 3 for i in range(4)]], w * .55, CR, .4))
        for k in plaka: # Işınların arasında yerinden oynayan levhalar
            t0, t1 = angs[k], angs[(k + 1) % n] + (math.tau if k == n - 1 else 0); g = .16; P = lambda t, r_: (math.cos(t) * r_, math.sin(t) * r_); f = R(.34, .5) * boy
            o.append(levha([P(t0 + g, ic * 1.5), P(t1 - g, ic * 1.4), P(t1 - g, f * R(.8, 1)), P((t0 + t1) / 2, f * 1.12), P(t0 + g, f * R(.75, 1))], FLOOR, FRESH, R(0, 1) < .5 and 0 or 1))
        return o + ince_moloz(kum, 0, 0, boy * .7, FRESH)
    dent = lambda r, mat=DUST: boya_ver(toz(0, 0, r, r, .012, mat, 9, (1.0, .5)), f=lambda c: (.85, 0, 0) if c.length < r * .3 else (.45, 0, 0) if c.length < r * .75 else (.1, .25, 0))
    add("catlak_1", *yildiz(5, .56, .02, .4, .09, (0, 1, 3), 9), dent(.1))
    add("catlak_2", *yildiz(7, .86, .026, .1, .15, (0, 1, 2, 4, 5), 16, sizan, ((.42, 1, 2), (.5, 4, 5))), dent(.17))
    # Çukur: gerçekte dümdüz; derinliği boya verir. Işık +Y'den: yakın duvar koyu, karşı duvar açık.
    bm = bmesh.new(); n = 17; rings = []; prof = [(.71, .001, "dis"), (.61, .019, "dudak"), (.55, .015, "duvar"), (.36, .008, "dip"), (.16, .004, "oz")]; info = {}
    for r_, z, kind in prof:
        ring = []
        for k in range(n):
            t = math.tau * k / n; w = 1 + .16 * noise.noise(V((math.cos(t) * 1.6, math.sin(t) * 1.6, 3))) + (R(-.1, .22) if kind == "dis" else 0) + (R(-.09, .1) if kind == "dudak" else 0)
            v = bm.verts.new((math.cos(t) * r_ * w, math.sin(t) * r_ * w, z * (1 if kind != "dudak" else R(.75, 1)))); ring.append(v); near = .5 + .5 * math.sin(t)
            info[v] = {"dis": (R(.5, .75), 0, 0), "dudak": (0, R(0, .6), 0), "duvar": (.45 + .5 * near, .1, 0), "dip": (.25 + .6 * near, .15 * (1 - near), 0), "oz": (.5, .25, sizan)}[kind]
        rings.append(ring)
    mid = bm.verts.new((0, 0, .004)); info[mid] = (.2, .75, 0)
    for a, b in zip(rings, rings[1:]):
        for k in range(n): bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    for k in range(n): bm.faces.new((rings[-1][k], rings[-1][(k + 1) % n], mid))
    bm.verts.index_update(); vals = {v.index: q for v, q in info.items()}; c = make(bm, CR, 0, sharp=80)
    if sum(p.normal.z for p in c.data.polygons) < 0: c.data.flip_normals()
    at = c.data.attributes.new("leke", 'FLOAT_VECTOR', 'POINT')
    for i, d in enumerate(at.data): d.vector = vals[i]
    o = [c]
    for k in range(7): # Dipten dudağı aşıp zemine giden yarıklar
        t = k * math.tau / 7 + R(-.2, .2); o.append(put(yarik(yol(math.cos(t) * .2, math.sin(t) * .2, t, R(.42, .66), 4, .22), .017, CR, .1, .25), (0, 0, .0)))
        for v in o[-1].data.vertices:
            d = math.hypot(v.co.x, v.co.y); v.co.z = min(.02, v.co.z + (.004 + .013 * min(1, max(0, (d - .2) / .38)) if d < .62 else .017 * max(0, 1 - (d - .62) / .15)))
    add("catlak_3", *o, *ince_moloz(14, 0, 0, .72, FRESH))

# ================= Son işlem ve pişirme
YON = [V((math.cos(k * 2.4) * math.sqrt(1 - h * h), math.sin(k * 2.4) * math.sqrt(1 - h * h), h)) for k, h in enumerate([-.98 + 1.96 * (k + .5) / 46 for k in range(46)])]
def bitir(o, yerde):
    """Üçgenle, keskin kenarları işaretle, görünmeyen yüzleri at. yerde: altı zemine değer."""
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges); bmesh.ops.triangulate(bm, faces=bm.faces); bm.normal_update()
    tree = BVHTree.FromBMesh(bm); ways = [w for w in YON if w.z > -.12] if yerde else YON; dead = []
    if not o.name.startswith("catlak"):
        for f in bm.faces:
            c = f.calc_center_median()
            if all(tree.ray_cast(c.lerp(q.co, t) + f.normal * .002, f.normal, .035)[0] is not None for q in f.verts for t in (0, .8)): dead.append(f); continue
            see = [w for w in ways if w.dot(f.normal) > .03]
            if yerde and f.normal.z < -.6 and max(v.co.z for v in f.verts) < .05: dead.append(f); continue
            if not any(tree.ray_cast(c.lerp(q.co, t) + f.normal * .003, w, 9)[0] is None for q in f.verts for t in (.02, .5, .9) for w in see): dead.append(f)
    bmesh.ops.delete(bm, geom=dead, context='FACES'); fresh = {n for n, m in enumerate(o.data.materials) if m.name.startswith("taze")}
    for f in bm.faces: f.smooth = True
    for e in bm.edges:
        lim = 16 if any(f.material_index in fresh for f in e.link_faces) else 38
        e.smooth = not (len({f.material_index for f in e.link_faces}) > 1 or e.is_manifold and e.calc_face_angle(0) > math.radians(lim))
    bm.to_mesh(o.data); bm.free(); return len(dead)

def pisir(parts, ucanlar, name, size, samples, ince={}):
    """parts: ad -> nesne. Köşeleri tek atlasa açar, tek nesnede pişirir, malzemeyi 'boya' yapar."""
    scene = bpy.context.scene; objs = list(parts.values())
    for n, o in parts.items(): o.name = o.data.name = n
    print("atılan yüz:", sum(bitir(o, n not in ucanlar) for n, o in parts.items()))
    for n, o in parts.items():
        t = len(o.data.polygons); lo, hi = [[f(v.co[i] for v in o.data.vertices) for i in range(3)] for f in (min, max)]; print(f"  {n:15s} {t:4d} üçgen  x {lo[0]:+.2f}..{hi[0]:+.2f}  y {lo[1]:+.2f}..{hi[1]:+.2f}  z {lo[2]:+.3f}..{hi[2]:+.3f}")
    print("  toplam", sum(len(o.data.polygons) for o in objs))
    if "--olc" in sys.argv: sys.exit()
    for o in scene.objects: o.select_set(o in objs)
    bpy.context.view_layer.objects.active = objs[0]
    for o in objs:
        me = o.data
        if "UVMap" not in me.uv_layers: me.uv_layers.new(name="UVMap")
        if "eski" not in me.uv_layers: me.uv_layers.new(name="eski")
        me.uv_layers["UVMap"].active = True; me.uv_layers["UVMap"].active_render = True
        if "acik" not in me.attributes: me.attributes.new("acik", 'BOOLEAN', 'FACE')
        for i, m in enumerate(me.materials):
            if o.name in ucanlar: me.materials[i] = ucan(m)
    def pick(test):
        for o in objs:
            done = o.data.attributes["acik"].data; o.data.polygons.foreach_set("select", [test(done[p.index].value) for p in o.data.polygons]); o.data.edges.foreach_set("select", [False] * len(o.data.edges)); o.data.vertices.foreach_set("select", [False] * len(o.data.vertices)); o.data.update()
        bpy.context.tool_settings.mesh_select_mode = (False, False, True); bpy.ops.object.mode_set(mode='EDIT')
    pick(lambda d: not d); bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.0); bpy.ops.object.mode_set(mode='OBJECT')
    pick(lambda d: True); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
    for o in objs:
        me = o.data; uv = me.uv_layers["UVMap"].data; far = 1.5 if o.name.startswith("parca") else 1.0
        for isle in mesh_linked_uv_islands(me):
            area = sum(me.polygons[i].area for i in isle) or 1; nz = sum(me.polygons[i].normal.z * me.polygons[i].area for i in isle) / area
            w = far * ince.get(me.materials[me.polygons[isle[0]].material_index].name.replace("_ucan", "").replace("m_", ""), 1.0) * (.45 if nz < -.5 and o.name not in ucanlar else 1)
            ls = [l for i in isle for l in me.polygons[i].loop_indices]; c = sum((uv[l].uv for l in ls), V((0, 0))) / len(ls)
            for l in ls: uv[l].uv = c + (uv[l].uv - c) * w
    pick(lambda d: True); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(margin=2.5 / size, margin_method='FRACTION', rotate=True); bpy.ops.object.mode_set(mode='OBJECT')
    twins = []
    for n, o in enumerate(objs): t = kopya(o); t.data.transform(Matrix.Translation((n % 7 * 9, n // 7 * 9, 0))); twins.append(t)
    big = join(twins, "hepsi"); big.data.uv_layers["UVMap"].active = True; big.data.uv_layers["UVMap"].active_render = True
    for o in scene.objects: o.select_set(o == big)
    bpy.context.view_layer.objects.active = big
    scene.render.engine = 'CYCLES'; scene.cycles.use_denoising = False; scene.render.bake.margin = 4
    for kind, bt in (("renk", 'EMIT'), ("kabartma", 'NORMAL')):
        img = bpy.data.images.new(f"{name}_{kind}", size, size, alpha=False)
        if kind == "kabartma": img.colorspace_settings.name = 'Non-Color'
        for m in [m for m in big.data.materials if m]:
            nt = m.node_tree; t = nt.nodes.get("hedef") or nt.nodes.new("ShaderNodeTexImage"); t.name = "hedef"; t.image = img; nt.nodes.active = t
            nt.links.new(nt.nodes[m[kind]].outputs[0], nt.nodes[m["cikis"]].inputs[0])
        scene.cycles.samples = samples if kind == "renk" else 4
        bpy.ops.object.bake(type=bt)
        img.filepath_raw = str(ROOT / f"assets/textures/{name}_{kind}.{'jpg' if kind == 'renk' else 'png'}"); img.file_format = 'JPEG' if kind == "renk" else 'PNG'
        scene.render.image_settings.quality = 92; img.save()
    sil(big)
    if "boya" in bpy.data.materials: bpy.data.materials["boya"].name = "eski_boya" # Takımın GLB'siyle gelen ad; oyun yalnız "boya"yı tanır
    plain = bpy.data.materials.new("boya"); assert plain.name == "boya"
    for o in objs:
        o.data.materials.clear(); o.data.materials.append(plain); o.data.uv_layers.remove(o.data.uv_layers["eski"])
        for p in o.data.polygons: p.material_index = 0
