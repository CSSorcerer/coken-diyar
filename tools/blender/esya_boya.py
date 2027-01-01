"""Eşya atlasından (assets/textures/esya_renk.jpg, MDL_035) boyanan küçük parçalar: yeni doku indirilmez.
Her parçanın yüzleri baskın eksenine göre açılır ve atlastaki bir boya lekesinin içine sığdırılır."""
from sanat import *

# Atlastaki düz lekeler: (sol, üst, sağ, alt) piksel, 1024'lük resimde.
LEKE = {"deri": (638, 874, 674, 910), "deri_koyu": (10, 400, 50, 436), "tahta": (340, 692, 405, 742), "kagit": (150, 960, 212, 1008), "sari_kagit": (56, 720, 92, 795),
    "keten": (448, 940, 490, 985), "muhur": (829, 624, 847, 642), "ip": (330, 342, 375, 382), "mavi": (698, 370, 722, 392), "pirinc": (358, 255, 384, 276), "kara": (270, 640, 318, 698), "koyu": (698, 684, 714, 700), "cam": (148, 350, 182, 374)}
_boya = []

def boya():
    if not _boya: _boya.append(bpy.data.materials.new("boya"))
    return _boya[0]

def renk(o, ad):
    """Nesneyi atlastaki `ad` lekesiyle boyar."""
    me = o.data; uv = me.uv_layers.active or me.uv_layers.new(name="UVMap")
    l, u, r, d = LEKE[ad]; c = [v.co for v in me.vertices]
    low = [min(p[k] for p in c) for k in range(3)]; size = max(max(p[k] for p in c) - low[k] for k in range(3)) or 1
    for f in me.polygons:
        n = [abs(x) for x in f.normal]; k = n.index(max(n)); a, b = [(1, 2), (0, 2), (0, 1)][k]
        for i in f.loop_indices:
            p = me.vertices[me.loops[i].vertex_index].co
            uv.data[i].uv = ((l + (r - l) * (p[a] - low[a]) / size) / 1024, 1 - (d - (d - u) * (p[b] - low[b]) / size) / 1024)
    return o
