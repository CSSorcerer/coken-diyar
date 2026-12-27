"""Küçük ayrıntı parçaları: levha, şerit, leke, halka, kumaş, iplikli etiket. sanat.py üstüne kurulur."""
from sanat import *

R = random.uniform
V = lambda *a: Vector(a)

def plate(outline, high, mat, bevel=0.0, rough=0.0, freq=4.0, sharp=35, under=False):
    """Yatık çokgen levha: z=0 taban, z=high üst. under: altı da görünecekse."""
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new((x, y, 0)) for x, y in outline])
    g = bmesh.ops.extrude_face_region(bm, geom=[f])
    for v in g["geom"]:
        if isinstance(v, bmesh.types.BMVert): v.co.z += high
    if bevel: # Yalnız üst kenar pahlanır: alt görünmez.
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        edges = [e for e in bm.edges if min(v.co.z for v in e.verts) > high * .5]
        bmesh.ops.bevel(bm, geom=edges, offset=bevel, segments=1, affect='EDGES', clamp_overlap=True)
    if not under:
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if all(abs(v.co.z) < 1e-6 for v in f.verts)], context='FACES_ONLY')
    return make(bm, mat, rough, freq, sharp=sharp)

def strip(points, width, mat, close=False):
    """Yere ya da yüzeye yatan ince şerit; yukarı bakar. width sayı ya da nokta başına liste."""
    bm = bmesh.new(); pts = [Vector(p) for p in points]; n = len(pts); pair = []
    for k, p in enumerate(pts):
        a, b = (pts[k - 1], pts[(k + 1) % n]) if close else (pts[max(k - 1, 0)], pts[min(k + 1, n - 1)])
        d = (b - a); side = V(-d.y, d.x, 0).normalized() * (width[k] if hasattr(width, "__len__") else width) / 2
        pair.append((bm.verts.new(p + side), bm.verts.new(p - side)))
    for k in range(n if close else n - 1):
        (a, b), (c, d) = pair[k], pair[(k + 1) % n]
        bm.faces.new((a, b, d, c))
    o = make(bm, mat)
    if sum(f.normal.z for f in o.data.polygons) < 0: o.data.flip_normals()
    return o

def blob(radius, mat, n=9, wild=.35, high=.006, stretch=1.0):
    """Düzensiz leke: kan, is, erimiş mum."""
    return plate([(math.cos(a) * r * stretch, math.sin(a) * r) for a, r in [(math.tau * k / n, radius * R(1 - wild, 1 + wild)) for k in range(n)]], high, mat, high * .6, sharp=80)

def ring(radius, thick, mat, seg=8, sides=4, scale=(1, 1, 1)):
    bm = bmesh.new(); rows = []
    for k in range(seg):
        a = math.tau * k / seg; c = V(math.cos(a), math.sin(a), 0)
        rows.append([bm.verts.new((c * (radius + math.cos(t) * thick) + V(0, 0, math.sin(t) * thick)) * Vector(scale)) for t in [math.tau * (s + .5) / sides for s in range(sides)]])
    for k in range(seg):
        a, b = rows[k], rows[(k + 1) % seg]
        for s in range(sides): bm.faces.new((a[s], b[s], b[(s + 1) % sides], a[(s + 1) % sides]))
    return make(bm, mat, sharp=70)

def cloth(prof, folds, deep, mat, sides=20, squash=1.0, rough=.01, twist=.3):
    """Kıvrımlı kumaş: prof [(yarıçap, z)], aşağıdan yukarı."""
    bm = bmesh.new(); rows = []
    for n, (r, z) in enumerate(prof):
        rows.append([bm.verts.new((math.cos(a) * r * w, math.sin(a) * r * w * squash, z)) for a, w in [(a, 1 + deep * n / len(prof) * math.sin(a * folds + n * twist) + deep * .4 * math.sin(a * 3 + n)) for a in [math.tau * k / sides for k in range(sides)]]])
    for a, b in zip(rows, rows[1:]):
        for k in range(sides): bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    bm.faces.new(rows[-1]); bm.faces.new(list(reversed(rows[0])))
    return make(bm, mat, rough, 4, sharp=75)

def solid(size, mat, rough=.006, bevel=.0):
    """Az üçgenli kutu (12, pahlı 44)."""
    return block(size, mat, rough, 0, bevel)

def stand(size, mat, rough=.006, bevel=.02):
    """Yere ya da başka taşa oturan taş: altı yok, alt kenarı pahsız (30 üçgen)."""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    low = -size[2] * .49
    bmesh.ops.bevel(bm, geom=[e for e in bm.edges if max(v.co.z for v in e.verts) > low], offset=bevel, segments=1, affect='EDGES', clamp_overlap=True)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if all(v.co.z < low for v in f.verts)], context='FACES_ONLY')
    return make(bm, mat, rough, 2.5)

def turn(objs, pos=(0, 0, 0), rot=(0, 0, 0), scale=1):
    for o in objs: put(o, pos, rot, scale)
    return objs

def tag(w, h, paper, ink, string):
    """Koli etiketi: delikli uç, adres çizgileri. Yatık, ucu +Y."""
    o = [plate([(-w / 2, 0), (w / 2, 0), (w / 2, h * .78), (w * .2, h), (-w * .2, h), (-w / 2, h * .78)], w * .06, paper)]
    for k, l in ((.2, .3), (.38, .36), (.56, .22)): o.append(put(solid((w * l * 2, h * .05, .004), ink, 0), (-w * (.4 - l), h * k, w * .062)))
    return o

def shrink(o, k):
    """Küçük eşya büyük kurulur, büyük doku payı alır, sonra gerçek boyuna iner."""
    o.data.transform(Matrix.Scale(k, 4)); return o

def tonal(o, colors, sun=(-.45, -.6, .75), low=-.35, high=.95, rise=0.0):
    """Parlayan sıvıya boyanmış hacim: her yüz ışığa dönüklüğüne göre koyudan açığa bir renk alır."""
    me = o.data; me.materials.clear(); s = Vector(sun).normalized()
    for c in colors: me.materials.append(light("ton" + c, c))
    zs = [v.co.z for v in me.vertices]; mid, half = (max(zs) + min(zs)) / 2, (max(zs) - min(zs)) / 2
    for f in me.polygons:
        t = (f.normal.dot(s) - low) / (high - low) + rise * (f.center.z - mid) / half; f.material_index = min(len(colors) - 1, max(0, int(t * len(colors))))
    return o
