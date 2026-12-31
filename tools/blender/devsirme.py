"""Devşirme: yeni küçük parça, var olan takımın pişmiş parçalarından ve atlasından kurulur; yeni doku inmez.
`takim` GLB'yi açar, `parcalar` bir süsü birbirine değen gövdelerine ayırır, `boya` yeni geometriyi atlasın düz bir köşesine oturtur."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *

def takim(kimlik):
    """Takımın parçaları: ad -> nesne (dikişler kaynatılmış, UV köşede kalır)."""
    once = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(ROOT / f"assets/models/{kimlik}.glb"))
    out = {}
    for o in set(bpy.data.objects) - once:
        if o.type != 'MESH': continue
        o.data.transform(o.matrix_world); o.matrix_world = Matrix(); o.parent = None
        bm = bmesh.new(); bm.from_mesh(o.data)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0004); bm.to_mesh(o.data); bm.free()
        out[o.name.split(".")[0]] = o
    return out

def parcalar(o):
    """Birbirine değen yüz kümeleri, büyükten küçüğe: [(yüz sırası listesi, alt köşe, üst köşe)]."""
    bm = bmesh.new(); bm.from_mesh(o.data); bm.faces.ensure_lookup_table(); gor = set(); out = []
    for f in bm.faces:
        if f.index in gor: continue
        yigin, kume = [f], []; gor.add(f.index)
        while yigin:
            g = yigin.pop(); kume.append(g)
            for v in g.verts:
                for h in v.link_faces:
                    if h.index not in gor: gor.add(h.index); yigin.append(h)
        p = [v.co for g in kume for v in g.verts]
        out.append(([g.index for g in kume], V(*(min(q[i] for q in p) for i in range(3))), V(*(max(q[i] for q in p) for i in range(3)))))
    bm.free(); return sorted(out, key=lambda k: -(k[2] - k[1]).length)

def al(o, sec):
    """Yüzleri `sec` (alt, üst) -> doğru olan gövdelerin kopyası."""
    kal = {i for yuz, a, b in parcalar(o) if sec(a, b) for i in yuz}
    return kes(o, kal)

def kes(o, kal):
    n = o.copy(); n.data = o.data.copy(); bpy.context.scene.collection.objects.link(n)
    bm = bmesh.new(); bm.from_mesh(n.data); bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.index not in kal], context='FACES'); bm.to_mesh(n.data); bm.free(); return n

def boya(o, yer, dondur=False, oran=1.0):
    """Yeni geometri atlasın `yer` = (u0, v0, u1, v1) (üstten, 0-1) köşesine: her yüz baktığı eksenden izdüşer, parça köşeye sığar."""
    me = o.data; uv = (me.uv_layers.active or me.uv_layers.new(name="UVMap")).data; u0, v0, u1, v1 = yer
    p = [v.co for v in me.vertices]; lo = [min(q[i] for q in p) for i in range(3)]; en = [max(max(q[i] for q in p) - lo[i], 1e-4) for i in range(3)]
    for f in me.polygons:
        n = [abs(c) for c in f.normal]; k = n.index(max(n)); a, b = [(1, 2), (0, 2), (0, 1)][k]
        if dondur: a, b = b, a
        for i in f.loop_indices:
            c = me.vertices[me.loops[i].vertex_index].co; s, t = (c[a] - lo[a]) / en[a] * oran, (c[b] - lo[b]) / en[b] * oran
            uv[i].uv = (u0 + (u1 - u0) * s, 1 - (v1 + (v0 - v1) * t))
    return o

def bitir(parca, yol, butce):
    """parca: ad -> nesne listesi; tek malzeme, yalnız UV."""
    duz = bpy.data.materials.get("boya") or bpy.data.materials.new("boya"); hepsi = []
    for ad, l in parca.items():
        for o in l:
            for u in list(o.data.uv_layers)[1:]: o.data.uv_layers.remove(u)
            o.data.uv_layers[0].name = "UVMap"
        o = join(l, ad); o.name = o.data.name = ad; o.data.materials.clear(); o.data.materials.append(duz)
        for f in o.data.polygons: f.material_index = 0
        hepsi.append(o); print(ad, sum(len(f.vertices) - 2 for f in o.data.polygons), "üçgen")
    export(hepsi, yol, butce)
