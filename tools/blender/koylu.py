"""Köylüler (MDL_032..034) için ortak yardımcılar: yüzeye resim işleme, insan yüzü, önü açık kumaş, kol, el, hedefe uzanan kol."""
import sys, pathlib, tempfile
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from sanat import *
from sanat import _mats
import iskelet
from iskelet import *

FAST = "--hizli" in sys.argv
R = random.uniform
V = lambda *a: Vector(a)

# ---------- Yüzeye işlenen resim: nakış, yama, leke, göz. Ölçüler metre.
class Resim:
    """tur: 'on' (x,z) · 'yan' (y,z) · 'ust' (x,y) · 'silindir' (çevre, z; önü 0) · 'rulo' (x, çevre)."""
    def __init__(self, tur, u, v, merkez=(0, 0, 0), r=.3, ppm=700):
        self.tur, self.u, self.v, self.merkez, self.r, self.ppm = tur, u, v, merkez, r, ppm
        self.w, self.h = round((u[1] - u[0]) * ppm), round((v[1] - v[0]) * ppm)
        self.rgb = np.zeros((self.h, self.w, 3), np.float32); self.a = np.zeros((self.h, self.w, 1), np.float32)
    def p(self, u, v): return ((u - self.u[0]) * self.ppm, (self.v[1] - v) * self.ppm)
    def layer(self, draw, color, alpha=1.0, blur=0.0):
        m = Image.new("L", (self.w, self.h)); draw(ImageDraw.Draw(m))
        if blur: m = m.filter(ImageFilter.GaussianBlur(blur * self.ppm))
        k = np.asarray(m, np.float32)[..., None] / 255 * alpha
        c = np.array([int(color[i:i + 2], 16) / 255 for i in (0, 2, 4)], np.float32)
        self.rgb = self.rgb * (1 - k) + c * k; self.a = self.a * (1 - k) + k
    def poly(self, pts, color, alpha=1.0, blur=0.0): self.layer(lambda d: d.polygon([self.p(*q) for q in pts], fill=255), color, alpha, blur)
    def oval(self, u, v, ru, rv, color, alpha=1.0, blur=0.0, rot=0.0):
        self.poly([(u + math.cos(t) * ru * math.cos(rot) - math.sin(t) * rv * math.sin(rot), v + math.cos(t) * ru * math.sin(rot) + math.sin(t) * rv * math.cos(rot)) for t in [math.tau * k / 28 for k in range(28)]], color, alpha, blur)
    def line(self, pts, w, color, alpha=1.0, blur=0.0):
        px = max(1, round(w * self.ppm))
        def f(d):
            q = [self.p(*x) for x in pts]; d.line(q, fill=255, width=px, joint="curve")
            for x, y in (q[0], q[-1]): d.ellipse((x - px / 2, y - px / 2, x + px / 2, y + px / 2), fill=255)
        self.layer(f, color, alpha, blur)
    def dash(self, pts, w, color, step=.022, fill=.6, alpha=1.0):
        """Dikiş: kesik çizgi."""
        px = max(1, round(w * self.ppm)); segs = []
        for a, b in zip(pts, pts[1:]):
            n = max(1, round(math.dist(a, b) / step))
            for k in range(n): segs.append([tuple(a[i] + (b[i] - a[i]) * (k + e) / n for i in (0, 1)) for e in (.5 - fill / 2, .5 + fill / 2)])
        self.layer(lambda d: [d.line([self.p(*x) for x in s], fill=255, width=px) for s in segs], color, alpha)
    def star(self, u, v, r, color, n=5, inner=.42, rot=0.0, alpha=1.0):
        self.poly([(u + math.sin(math.pi * k / n + rot) * r * (inner if k % 2 else 1), v + math.cos(math.pi * k / n + rot) * r * (inner if k % 2 else 1)) for k in range(2 * n)], color, alpha)
    def patch(self, u, v, w, h, rot, color, thread="e8d8a8", check=None):
        """Yama: kumaş parçası, koyu kenar, elle atılmış dikiş, isteğe bağlı ekose."""
        def q(x, y): return (u + x * math.cos(rot) - y * math.sin(rot), v + x * math.sin(rot) + y * math.cos(rot))
        def box(s): return [q(-w / 2 * s - .004, -h / 2 * s), q(w / 2 * s, -h / 2 * s + .006), q(w / 2 * s + .004, h / 2 * s), q(-w / 2 * s, h / 2 * s - .004)]
        self.poly(box(1.1), "120a10", .55, .006); self.poly(box(1), color)
        if check:
            for k in (-.3, 0, .3): self.line([q(w * k, -h / 2), q(w * k, h / 2)], .007, check, .7); self.line([q(-w / 2, h * k), q(w / 2, h * k)], .007, check, .7)
        b = box(.86); self.dash(b + b[:1], .007, thread, .024, .55)
    def blot(self, u, v, r, color, alpha=.6, drip=0):
        """Leke: dişli kenarlı, içi açık, kenarı koyu; altına sızabilir."""
        rr = [r * R(.65, 1.2) for _ in range(12)]; pts = [(u + math.cos(math.tau * k / 12) * x, v + math.sin(math.tau * k / 12) * x) for k, x in enumerate(rr)]
        self.poly(pts, color, alpha, .003); self.line(pts + pts[:1], .004, color, alpha * .8)
        for k in range(drip): x = u + R(-r, r) * .5; self.line([(x, v), (x + R(-.005, .005), v - r * R(1.2, 2.6))], .009, color, alpha)
        for k in range(4): t = R(0, 6.28); self.oval(u + math.cos(t) * r * 1.5, v + math.sin(t) * r * 1.5, r * .14, r * .14, color, alpha)
    def images(self):
        im = np.where(self.a > 1e-3, self.rgb / np.maximum(self.a, 1e-3), 0); has = (self.a[..., 0] > 1e-3)
        full = Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)); mask = Image.fromarray((np.clip(self.a[..., 0], 0, 1) * 255).astype(np.uint8))
        # Boş yerler komşu renkle dolsun, kenarda koyu çizgi olmasın.
        soft_ = np.asarray(Image.fromarray((np.clip(self.rgb, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(4)), np.float32); sa = np.asarray(mask.filter(ImageFilter.GaussianBlur(4)), np.float32)[..., None] / 255
        fill = np.where(sa > .01, soft_ / np.maximum(sa, .01), 128); out = np.where(has[..., None], np.asarray(full, np.float32), np.clip(fill, 0, 255))
        return Image.fromarray(out.astype(np.uint8)), mask

_tmp = pathlib.Path(tempfile.mkdtemp(prefix="koylu_"))
def isle(m, r, raised=.0, late=False, yon=None, esik=.12):
    """Resmi malzemeye işler. late: ışık ve gölge boyasından sonra (göz, altın ip parlak kalsın). yon: yalnız bu yöne bakan yüzler, ör. (0,-1,0)."""
    nt = m.node_tree; N, L = nt.nodes.new, nt.links.new
    def math_(op, a, b=0.0, clamp=False):
        n = N("ShaderNodeMath"); n.operation = op; n.use_clamp = clamp
        for s, v in ((n.inputs[0], a), (n.inputs[1], b)):
            if isinstance(v, bpy.types.NodeSocket): L(v, s)
            else: s.default_value = v
        return n.outputs[0]
    geo = N("ShaderNodeNewGeometry"); s = N("ShaderNodeSeparateXYZ"); L(geo.outputs["Position"], s.inputs[0])
    x, y, z = (math_("SUBTRACT", s.outputs[k], r.merkez[k]) for k in range(3))
    if r.tur == "on": u, v = x, z
    elif r.tur == "yan": u, v = y, z
    elif r.tur == "ust": u, v = x, y
    elif r.tur == "silindir": u, v = math_("MULTIPLY", math_("ARCTAN2", x, math_("MULTIPLY", y, -1.0)), r.r), z
    else: u, v = x, math_("MULTIPLY", math_("ARCTAN2", z, y), r.r)
    c = N("ShaderNodeCombineXYZ")
    L(math_("DIVIDE", math_("SUBTRACT", u, r.u[0]), r.u[1] - r.u[0]), c.inputs[0]); L(math_("DIVIDE", math_("SUBTRACT", v, r.v[0]), r.v[1] - r.v[0]), c.inputs[1])
    tex = []
    for k, im in enumerate(r.images()):
        f = _tmp / f"{m.name}_{len(nt.nodes)}_{k}.png"; im.save(f)
        t = N("ShaderNodeTexImage"); t.image = bpy.data.images.load(str(f)); t.extension = 'CLIP'
        if k: t.image.colorspace_settings.name = 'Non-Color'
        L(c.outputs[0], t.inputs[0]); tex.append(t.outputs[0])
    fac = math_("MULTIPLY", tex[1], 1.0)
    if yon:
        d = N("ShaderNodeVectorMath"); d.operation = "DOT_PRODUCT"; L(geo.outputs["Normal"], d.inputs[0]); d.inputs[1].default_value = yon
        fac = math_("MULTIPLY", fac, math_("GREATER_THAN", d.outputs["Value"], esik))
    n = N("ShaderNodeMix"); n.data_type = "RGBA"; n.clamp_factor = True; L(fac, n.inputs[0]); L(tex[0], n.inputs[7])
    target = nt.nodes[m["renk"]].inputs[0] if late else next(q for q in nt.nodes if q.type == "MIX" and q.blend_type == "MULTIPLY").inputs[6]
    L(target.links[0].from_socket, n.inputs[6]); L(n.outputs[2], target)
    if raised:
        b = next(q for q in nt.nodes if q.type == "BUMP").inputs["Height"]; L(math_("ADD", b.links[0].from_socket, math_("MULTIPLY", fac, raised)), b)

# ---------- Biçim
def boru(points, mat, sides=6, squash=1.0, rough=0.0, cap=True):
    """Burulmayan boru. points: [(nokta, yarıçap)]."""
    bm = bmesh.new(); rings = []; pts = [Vector(p) for p, _ in points]; up = None
    for n, (p, r) in enumerate(points):
        d = (pts[min(n + 1, len(pts) - 1)] - pts[max(n - 1, 0)]).normalized()
        if up is None: up = d.orthogonal().normalized() if abs(d.x) > .9 else (V(1, 0, 0) - d * d.x).normalized()
        else: up = (up - d * up.dot(d)).normalized()
        side = d.cross(up)
        rings.append([bm.verts.new(pts[n] + (up * math.cos(t) + side * math.sin(t) * squash) * r) for t in [math.tau * (k + .5) / sides for k in range(sides)]])
    for a, b in zip(rings, rings[1:]):
        for k in range(sides): bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    if cap: bm.faces.new(rings[-1]); bm.faces.new(list(reversed(rings[0])))
    return make(bm, mat, rough, 4.0, sharp=70)

def kumas(prof, mat, sides=26, folds=7, deep=.08, hem=.05, squash=.92, gap=None, lean=None, rough=.005, wave_low=1.0):
    """Kıvrımlı giysi. gap(n) -> öndeki açıklığın yarım açısı (kapalıysa None); açıklık içe çöker, altındaki gömlek görünür. lean(z) -> gövde kayması."""
    bm = bmesh.new(); rings = []; N_ = len(prof); tear = [R(-hem, hem * .5) for _ in range(sides + 2)]
    for n, (r, z) in enumerate(prof):
        k_ = (1 - n / (N_ - 1)) ** wave_low; ring = []; g = gap(n / (N_ - 1)) if gap else None
        angs = [(math.tau * k / sides, 1) for k in range(sides)] if g is None else [(g + (math.tau - 2 * g) * k / (sides - 1), 1) for k in range(sides)] + [(math.tau - g * .96, .74), (g * .96, .74)]
        off = lean(z) if lean else (0, 0)
        for k, (a, m_) in enumerate(angs):
            w = (1 + deep * k_ * math.sin(a * folds + n * .35) + deep * .45 * k_ * math.sin(a * (folds * 2 + 1))) * m_
            ring.append(bm.verts.new((math.sin(a) * r * w + off[0], -math.cos(a) * r * w * squash + off[1], z + (tear[k] if n == 0 else 0))))
        rings.append(ring)
    c = len(rings[0])
    for a, b in zip(rings, rings[1:]):
        for k in range(c): bm.faces.new((a[k], a[(k + 1) % c], b[(k + 1) % c], b[k]))
    bm.faces.new(rings[-1]); bm.faces.new(list(reversed(rings[0])))
    return make(bm, mat, rough, sharp=62)

def el(pos, mat, s, yon=(0, -1, 0), kavra=True, buyuk=1.0, seg=1):
    """El: avuç, dört parmak, başparmak. kavra: bir şey tutuyor. s: +1 sol."""
    p, d = Vector(pos), Vector(yon).normalized(); side = V(1, 0, 0); down = d.cross(side).normalized() * -1
    if down.z > 0: down = -down
    k_ = buyuk; out = [put(orb(.066 * k_, mat, 1, 0, scale=(.85, 1, 1)), p)]
    for k in range(4):
        z = -down * (.034 - k * .024) * k_; b = p + z + d * .03 * k_ + side * s * .022 * k_
        if kavra: pts = [(b, .0175 * k_), (b + d * .042 * k_ - side * s * .012 * k_, .017 * k_), (b + d * .034 * k_ - side * s * .058 * k_, .013 * k_)]
        else: pts = [(b - d * .02, .0175 * k_), (b + d * .05 * k_ - side * s * .004, .0165 * k_), (b + d * .085 * k_ - side * s * .02 * k_, .011 * k_)]
        out.append(boru(pts, mat, 4))
    out.append(boru([(p - side * s * .03 * k_ - down * .01, .02 * k_), (p - side * s * .055 * k_ + d * .03 * k_ - down * .03 * k_, .018 * k_), (p - side * s * .05 * k_ + d * .06 * k_ - down * .035 * k_, .013 * k_)], mat, 4))
    return out

def yuz_ciz(r, z, goz=.088, gz=0.0, iris="4a2a16", buyuk=1.0, yas=0.5, agiz=True, kirpik=False, yanak="e0563c", gulus=1.0, kapak=0.0):
    """Sıcak, okunur yüz. z: göz hizası. yas: kırışık gücü. kapak: üst göz kapağının ne kadar indiği. Döner: (boya katı, parlak kat)."""
    soft_, sharp_ = r
    for s in (-1, 1):
        u = s * goz; b = buyuk
        soft_.oval(u, z, .06 * b, .062 * b, "6a2f22", .5, .012) # göz çukuru
        soft_.oval(s * (goz + .055), z - .085, .05, .038, yanak, .6, .014) # al yanak
        sharp_.oval(u, z, .036 * b, .043 * b, "2a1210", 1); sharp_.oval(u, z - .002, .031 * b, .038 * b, "f4ead6")
        sharp_.oval(u - s * .004, z - .001, .0225 * b, .03 * b, iris); sharp_.oval(u - s * .004, z - .001, .013 * b, .019 * b, "0e0706"); sharp_.oval(u - s * .004, z - .018 * b, .014 * b, .008 * b, "b0703a", .6, .002)
        sharp_.oval(u - .011 * b, z + .014 * b, .0085 * b, .0095 * b, "ffffff"); sharp_.oval(u + .008 * b, z - .013 * b, .004 * b, .004 * b, "ffffff", .8)
        if kapak:
            h = lambda q: z + (.046 - kapak * .05 - q * .010) * b # q: +1 dış köşe. İç köşe yüksek: yukarıdan bakınca yumuşak bakış
            sharp_.poly([(u - s * .043 * b, z + .062 * b), (u + s * .045 * b, z + .046 * b), (u + s * .044 * b, h(1.2)), (u, h(0)), (u - s * .042 * b, h(-.6))], "d08e6c")
            sharp_.line([(u - s * .04 * b, h(-.6)), (u, h(0)), (u + s * .044 * b, h(1.2))], .007, "38160f")
        else: sharp_.line([(u - s * .034 * b, z + .022 * b), (u - s * .012 * b, z + .043 * b), (u + s * .016 * b, z + .042 * b), (u + s * .042 * b, z + .018 * b)], .009, "2a1210")
        if kirpik:
            for k in range(3): q = u + s * (.026 + k * .008) * b; sharp_.line([(q, z + (.036 - k * .009) * b), (q + s * .018, z + (.05 - k * .008) * b)], .005, "2a1210")
        for k in range(3): # göz kenarı kırışıkları: çok gülmüş biri
            soft_.line([(s * (goz + .047), z + .004 - k * .01), (s * (goz + .083), z + .014 - k * .02)], .006, "7a3a28", .55 * yas, .001)
        soft_.line([(s * (goz - .03), z - .05 * b), (s * goz, z - .06 * b), (s * (goz + .034), z - .048 * b)], .008, "8a4430", .6 * yas, .002)
        soft_.line([(s * .045, z - .075), (s * .07, z - .105), (s * .082, z - .14)], .009, "8a4430", .3 + .5 * yas, .003)
    for k in range(3): soft_.line([(-.09 + k * .012, z + .115 + k * .026), (0, z + .124 + k * .026), (.09 - k * .012, z + .115 + k * .026)], .007, "8a4430", .6 * yas, .002)
    if agiz:
        m = z - .135; pts = [(-.052, m + .016 * gulus), (-.026, m - .004), (0, m - .009), (.026, m - .004), (.052, m + .016 * gulus)]
        soft_.oval(0, m - .012, .034, .013, "c0503c", .9, .004); sharp_.line(pts, .008, "551a16"); soft_.oval(0, m - .036, .03, .008, "8a4430", .5, .004)

def kapaklar(z, goz, renk, buyuk=1.0, y=-.2):
    """Göz kapağı: başın içinde saklı durur, göz kırparken 5 cm öne çıkar (kemik: kapak). Üstünde gülen göz çizgisi. renk: ten tonları."""
    mat = paint("goz_kapagi", *renk, scale=1.6, bump=.05, edge=.0); c = Resim("on", (-.2, .2), (z - .1, z + .1), ppm=1500)
    for s in (-1, 1):
        c.oval(s * goz, z + .022, .034, .016, "b06a50", .5, .006)
        c.line([(s * goz + math.cos(a) * .036 * buyuk, z - .016 + math.sin(a) * .026 * buyuk) for a in [math.pi * k / 8 for k in range(9)]], .009, "381812")
        for k in (0, 1): c.line([(s * (goz + .033 * buyuk), z - .012 + k * .01), (s * (goz + .052 * buyuk), z - .008 + k * .016)], .006, "381812")
    isle(mat, c, late=True); out = []
    for s in (-1, 1):
        o = put(orb(.05 * buyuk, mat, 2, 0, scale=(.95, .45, 1.05)), (s * goz, y, z), (0, 0, s * .3))
        bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.normal.y > .1], context='FACES'); bm.to_mesh(o.data); bm.free(); out.append(o)
    return bind(join(out, "kapaklar"), "kapak")

def yumusat(o, repeat=4):
    """Kumaşta ağırlık sınırları yumuşar; köşe başına en çok dört kemik."""
    bpy.context.view_layer.objects.active = o
    for x in bpy.context.scene.objects: x.select_set(x == o)
    bpy.ops.object.mode_set(mode='WEIGHT_PAINT')
    bpy.ops.object.vertex_group_smooth(group_select_mode='ALL', factor=.5, repeat=repeat, expand=0)
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    return o

def etek(top, bottom, on="etek_on", ark="etek_ark", ust="gogus", bel=.12):
    """Etek ağırlığı: üstü gövdeye, altı öne/arkaya."""
    def f(co):
        down = soft((top - co.z) / (top - bottom))
        if down <= 0: w = soft((co.z - top) / bel); return {"kalca": 1 - w, ust: w}
        k = soft(co.y / .5 + .5); d = {"kalca": 1 - down, on: down * (1 - k), ark: down * k}
        return dict(sorted(d.items(), key=lambda p: -p[1])[:2])
    return f

# ---------- Pişirme: yüz atlasta daha çok yer alır
def pisir(objects, name, onemli=(), boost=1.9):
    size = 512 if FAST else 1024; scene = bpy.context.scene
    for o in scene.objects: o.select_set(o in objects)
    bpy.context.view_layer.objects.active = objects[0]
    for o in objects:
        if not o.data.uv_layers: o.data.uv_layers.new(name="UVMap")
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=0.0)
    bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale()
    bpy.ops.object.mode_set(mode='OBJECT')
    for o in onemli:
        me = o.data; uv = me.uv_layers.active.data; ua = va = 0.0
        for f in me.polygons:
            a, b, c = (uv[l].uv for l in f.loop_indices); ua += abs((b - a).cross(c - a)) / 2; va += f.area
        s = math.sqrt(ua / va) * boost
        for f in me.polygons:
            front = f.normal.y < -.25
            for l in f.loop_indices:
                co = me.vertices[me.loops[l].vertex_index].co
                uv[l].uv = (co.x * s, co.z * s) if front else uv[l].uv * .8 + Vector((9, 9))
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT')
    bpy.ops.uv.pack_islands(margin=3.0 / size, rotate=True, shape_method='CONCAVE')
    bpy.ops.object.mode_set(mode='OBJECT')
    # Pişirmenin kalanı sanat.bake ile aynı; yalnız yerleşim farklı.
    scene.render.engine = 'CYCLES'; scene.cycles.use_denoising = False; scene.render.bake.margin = 6
    for kind, bake_type in (("renk", 'EMIT'), ("kabartma", 'NORMAL')):
        img = bpy.data.images.new(f"{name}_{kind}", size, size, alpha=False)
        if kind == "kabartma": img.colorspace_settings.name = 'Non-Color'
        for m in _mats.values():
            nt = m.node_tree; t = nt.nodes.get("hedef") or nt.nodes.new("ShaderNodeTexImage"); t.name = "hedef"; t.image = img; nt.nodes.active = t
            nt.links.new(nt.nodes[m[kind]].outputs[0], nt.nodes[m["cikis"]].inputs[0])
        scene.cycles.samples = (8 if FAST else 20) if kind == "renk" else 4
        bpy.ops.object.bake(type=bake_type)
        img.filepath_raw = str(ROOT / f"assets/textures/{name}_{kind}.{'jpg' if kind == 'renk' else 'png'}"); img.file_format = 'JPEG' if kind == "renk" else 'PNG'
        scene.render.image_settings.quality = 92; img.save()
    plain = bpy.data.materials.new("boya")
    for o in objects: o.data.materials.clear(); o.data.materials.append(plain)

# ---------- Klip yardımcıları
def uzan(p, n, hedef, bilek=(0, 0, 0), kutup=None):
    """n: 'sol'/'sag'. Eli hedefe götürür (duruş uzayında, metre); bilek: elin dünyadaki dönüşü. Tutulan eşya düz kalır."""
    S, E, H = (iskelet._heads[k + n] for k in ("kol_", "dirsek_", "el_"))
    T = Vector(hedef); a, b = (E - S).length, (H - E).length; d = T - S
    if d.length > (a + b) * .995: d = d.normalized() * (a + b) * .995; T = S + d
    u = d.normalized(); x = (a * a - b * b + d.length_squared) / (2 * d.length)
    pole = (E - S).normalized()
    if kutup: k = soft((T - H).length / .2); pole = pole * (1 - k) + Vector(kutup).normalized() * k # duruşa yakınken dirsek zıplamasın
    pole = (pole - u * pole.dot(u)).normalized()
    E2 = S + u * x + pole * math.sqrt(max(0, a * a - x * x))
    r1 = (E - S).rotation_difference(E2 - S); f = (r1 @ (H - E)).rotation_difference(T - E2); r2 = r1.inverted() @ f @ r1
    r3 = (r1 @ r2).inverted() @ Euler(bilek, 'XYZ').to_quaternion()
    p["kol_" + n], p["dirsek_" + n], p["el_" + n] = (tuple(q.to_euler('XYZ')) for q in (r1, r2, r3))
    return p
def yol(t, *pts):
    """Zamanlı nokta yolu: (zaman, (x, y, z))."""
    return tuple(key(t, *[(q[0], q[1][k]) for q in pts]) for k in range(3))
def arti(a, b, k=1.0): return tuple(x + y * k for x, y in zip(a, b))
def kirp(t, *anlar, sure=.05):
    """Göz kırpma: kapaklar öne çıkar."""
    v = max([max(0, 1 - abs(t - a) / sure) for a in anlar] + [0]); return (0, -.05 * min(1, v * 1.8), 0)
def darbe(t, a, b): return key(t, (a, 0), ((a + b) / 2, 1), (b, 0)) if a < t < b else 0.0
def bas(f, rx):
    """Kamera yukarıdan bakar: baş hep biraz kalkık dursun, yüz görünsün."""
    def g(t): p = f(t); p["kafa"] = arti(p.get("kafa", (0, 0, 0)), (rx, 0, 0)); return p
    return g
