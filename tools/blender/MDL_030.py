"""MDL_030 Zindan takımı: posta kuryelerinin gömülü mezar mahzeni. Tek atlas (zindan_renk, zindan_kabartma).
Kim yaptı: loncanın eski taşçıları. Kim bozdu: su, kökler, çökme ve mezar soyguncuları (bkz. GDD 15).
Oymalar gerçek üçgen değil: 'oyma' resminden boyaya ve kabartmaya işlenir."""
import sys, pathlib, tempfile
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *
import sanat
from bpy_extras.mesh_utils import mesh_linked_uv_islands
from mathutils import Euler
from PIL import Image, ImageDraw, ImageFilter

FAST = "--hizli" in sys.argv
reset(30)
R = random.uniform
V = Vector

# ================= Oyma resmi: 4x4 göz. Lonca yazısı 14 uydurma harftir; dile bağlı değil.
CELL = 512
def carvings():
    rnd = random.Random(30)
    big = CELL * 2
    sheet = Image.new("L", (CELL * 4, CELL * 4), 0)
    pts = [(x / 2, y / 3) for x in range(3) for y in range(4)]
    letters = []
    for _ in range(14):
        stem = rnd.choice([0, 0.5, 1]); g = [((stem, 0), (stem, 1))]
        for _ in range(rnd.randint(1, 3)):
            a = rnd.choice([p for p in pts if p[0] == stem]); b = rnd.choice([p for p in pts if p[0] != stem]); g.append((a, b))
        letters.append(g)
    def cell(n, draw, blur=2.0, wear=0.0):
        im = Image.new("L", (big, big), 0); d = ImageDraw.Draw(im)
        S = lambda p: (p[0] * big, (1 - p[1]) * big)
        def line(*p, w=0.02, v=255): d.line([S(q) for q in p], fill=v, width=max(1, int(w * big)), joint="curve")
        def ring(c, r, w=0.02, ry=None, v=255):
            ry = ry or r; x, y = S(c); d.ellipse([x - r * big, y - ry * big, x + r * big, y + ry * big], outline=v, width=int(w * big))
        def dot(c, r, ry=None, v=255):
            ry = ry or r; x, y = S(c); d.ellipse([x - r * big, y - ry * big, x + r * big, y + ry * big], fill=v)
        def text(x, y, w, h, count, tw=0.016):
            step = w / count
            for k in range(count):
                if rnd.random() < 0.1: continue
                for a, b in letters[rnd.randrange(14)]:
                    line((x + (k + 0.15 + a[0] * 0.6) * step, y + a[1] * h), (x + (k + 0.15 + b[0] * 0.6) * step, y + b[1] * h), w=tw)
        draw(line, ring, dot, text, d, S)
        im = im.resize((CELL, CELL), Image.LANCZOS)
        if wear: # Ayaklar ve su yazıyı aşındırmış: yer yer silinir.
            small = Image.new("L", (9, 9)); small.putdata([int(255 * max(0, min(1, 1.25 - wear * rnd.random() * 2))) for _ in range(81)])
            from PIL import ImageChops
            im = ImageChops.multiply(im, small.resize((CELL, CELL), Image.BICUBIC))
        im = im.filter(ImageFilter.GaussianBlur(blur * 0.6))
        sheet.paste(im, ((n % 4) * CELL, (3 - n // 4) * CELL))
    def face(line, ring, dot, text, d, S): # Kafatası yüzü.
        for s in (-1, 1): dot((.5 + s * .19, .55), .135, .125); line((.5 + s * .31, .44), (.5 + s * .4, .5), w=.035, v=130)
        d.polygon([S(p) for p in ((.5, .47), (.42, .32), (.5, .345), (.58, .32))], fill=255)
        line((.24, .19), (.76, .19), w=.03)
        for k in range(8): line((.27 + k * .066, .1), (.27 + k * .066, .27), w=.018)
        line((.62, .97), (.66, .86), (.6, .8), (.67, .72), w=.012, v=200)
    def box(line, cx, cy, w, h, lw=.03): # Bağlanmış koli: loncanın arması.
        line((cx - w, cy - h), (cx + w, cy - h), (cx + w, cy + h), (cx - w, cy + h), (cx - w, cy - h), (cx + w, cy - h), w=lw)
        line((cx, cy - h), (cx, cy + h), w=lw * .8); line((cx - w, cy), (cx + w, cy), w=lw * .8)
        for s in (-1, 1): line((cx, cy + h), (cx + s * w * .6, cy + h * 1.55), (cx + s * w * .75, cy + h * 1.1), (cx, cy + h), w=lw * .8)
    def frame(line, m=.05, w=.016):
        line((m, m), (1 - m, m), (1 - m, 1 - m), (m, 1 - m), (m, m), (1 - m, m), w=w)
    def effigy(line, ring, dot, text, d, S): # Mezar kapağı: başlıklı kurye, koli göğsünde.
        frame(line); frame(line, .1, .01)
        line((.5, .9), (.38, .83), (.36, .74), (.27, .66), (.25, .34), (.33, .2), (.67, .2), (.75, .34), (.73, .66), (.64, .74), (.62, .83), (.5, .9), w=.028)
        dot((.5, .79), .085, .05); box(line, .5, .5, .13, .07, .024)
        line((.29, .6), (.38, .47), w=.024); line((.71, .6), (.62, .47), w=.024)
        for k in range(4): line((.38 + k * .08, .39), (.36 + k * .095, .22), w=.014)
        text(.15, .125, .7, .05, 8, .012)
    def parcel(line, ring, dot, text, d, S):
        frame(line); box(line, .5, .58, .2, .14, .03); text(.14, .28, .72, .07, 8, .015); text(.22, .16, .56, .07, 6, .015)
        for s in (-1, 1):
            for k in range(3): line((.5 + s * .24, .52 + k * .06), (.5 + s * (.4 - k * .03), .62 + k * .07), w=.02)
    def tablet(line, ring, dot, text, d, S):
        box(line, .5, .8, .11, .075, .024); line((.08, .66), (.92, .66), w=.014)
        for k in range(4): text(.09, .5 - k * .145, .84 if k < 3 else .4, .095, 6 if k < 3 else 3, .019)
    def seal(line, ring, dot, text, d, S): # Teslim mührü.
        ring((.5, .5), .45, .025); ring((.5, .5), .32, .018); box(line, .5, .47, .14, .1, .028)
        for k in range(16):
            a = math.tau * k / 16; c = (.5 + math.cos(a) * .385, .5 + math.sin(a) * .385)
            for p, q in letters[rnd.randrange(14)]:
                f = lambda t: (c[0] + (t[0] - .5) * .055 * -math.sin(a) + (t[1] - .5) * .07 * math.cos(a), c[1] + (t[0] - .5) * .055 * math.cos(a) + (t[1] - .5) * .07 * math.sin(a))
                line(f(p), f(q), w=.013)
    def band(line, ring, dot, text, d, S): # Uzun kuşak yazısı: göz enine gerilir.
        line((.01, .9), (.99, .9), w=.05); line((.01, .1), (.99, .1), w=.05); text(.02, .25, .96, .5, 14, .012)
    def tally(line, ring, dot, text, d, S): # Zincirdeki kişinin saydığı günler.
        for r in range(3):
            for g in range(4 if r < 2 else 2):
                x, y = .08 + g * .23, .68 - r * .29
                for k in range(4 if (r, g) != (2, 1) else 2): line((x + k * .042 + rnd.uniform(-.01, .01), y), (x + k * .042 + rnd.uniform(-.01, .01), y + .2), w=.016)
                if (r, g) != (2, 1): line((x - .03, y + .04), (x + .16, y + .17), w=.016)
    def routes(line, ring, dot, text, d, S): # Teslimat yolları haritası.
        p = [(.15, .2), (.3, .42), (.22, .75), (.52, .6), (.5, .28), (.78, .45), (.83, .8), (.74, .15)]
        for a, b in ((0, 1), (1, 2), (1, 3), (3, 4), (3, 5), (5, 6), (4, 7)): line(p[a], ((p[a][0] + p[b][0]) / 2 + .03, (p[a][1] + p[b][1]) / 2 - .02), p[b], w=.02)
        for q in p: dot(q, .038)
        ring(p[6], .08, .018); line((.9, .06), (.98, .14), w=.02); line((.9, .14), (.98, .06), w=.02); frame(line, .03, .012)
    def key(line, ring, dot, text, d, S): # Vazo kuşağı.
        line((0, .92), (1, .92), w=.05); line((0, .08), (1, .08), w=.05)
        for k in range(8): x = k / 8; line((x, .25), (x + .09, .25), (x + .09, .75), (x + .03, .75), (x + .03, .5), (x + .06, .5), w=.014)
    def label(line, ring, dot, text, d, S): # Yarım kalmış adres yazısı.
        text(.1, .62, .8, .2, 5, .035); text(.1, .3, .4, .2, 2, .035)
    def asleep(line, ring, dot, text, d, S): # Yatan ustanın kapalı gözlü yüzü.
        for s in (-1, 1): line((.5 + s * .34, .6), (.5 + s * .22, .54), (.5 + s * .1, .59), w=.045); line((.5 + s * .36, .72), (.5 + s * .2, .76), (.5 + s * .08, .7), w=.03, v=170)
        line((.56, .62), (.58, .42), (.46, .41), w=.035, v=200); line((.36, .27), (.5, .29), (.64, .27), w=.04); line((.42, .18), (.58, .18), w=.03, v=140)
    for n, (f, wear) in enumerate(((face, 0), (effigy, .55), (parcel, .5), (tablet, .45), (seal, .45), (band, .3), (tally, 0), (routes, .5), (key, .3), (label, 0), (asleep, 0))):
        cell(n, f, 1.0 if n in (5, 8, 9) else 2.0, wear)
    path = pathlib.Path(tempfile.mkdtemp()) / "oyma.png"; sheet.save(path)
    img = bpy.data.images.load(str(path)); img.colorspace_settings.name = 'Non-Color'
    return img
OYMA = carvings()
FACE, EFFIGY, PARCEL, TABLET, SEAL, BAND, TALLY, ROUTES, KEY, LABEL, ASLEEP = range(11)

# ================= Boya: sanat.paint üstüne su izi, kireç, dip yosunu ve oyma.
def crypt(name, *tones, wet=0.0, drip=0.0, low=0.0, engrave=False, vary=.0, **kw):
    m = paint(name, *tones, **kw); nt = m.node_tree; N, L = nt.nodes.new, nt.links.new
    def node(kind, op=None, **ins):
        n = N(kind)
        if op: n.operation = op
        for k, v in ins.items():
            s = n.inputs[int(k[1:])]
            if isinstance(v, bpy.types.NodeSocket): L(v, s)
            else: s.default_value = v
        return n
    M = lambda op, a, b=0.0, clamp=False: (lambda n: (setattr(n, "use_clamp", clamp), n.outputs[0])[1])(node("ShaderNodeMath", op, i0=a, i1=b))
    def smooth(x, a, b):
        n = node("ShaderNodeMapRange", i0=x, i1=a, i2=b, i3=0.0, i4=1.0); n.interpolation_type = 'SMOOTHSTEP'; return n.outputs[0]
    def mix(fac, a, b, blend="MIX"):
        n = N("ShaderNodeMix"); n.data_type = "RGBA"; n.blend_type = blend; n.clamp_factor = True
        for s, v in ((n.inputs[0], fac), (n.inputs[6], a), (n.inputs[7], b)):
            if isinstance(v, bpy.types.NodeSocket): L(v, s)
            else: s.default_value = v
        return n.outputs[2]
    emit = nt.nodes[m["renk"]]; bsdf = nt.nodes[m["kabartma"]]; bump = bsdf.inputs["Normal"].links[0].from_node
    color, height = emit.inputs["Color"].links[0].from_socket, bump.inputs["Height"].links[0].from_socket
    geo = N("ShaderNodeNewGeometry"); at = N("ShaderNodeAttribute"); at.attribute_name = "kayma"
    pos = node("ShaderNodeVectorMath", "ADD", i0=geo.outputs["Position"], i1=at.outputs["Vector"]).outputs[0]
    up = node("ShaderNodeSeparateXYZ", i0=geo.outputs["Normal"]).outputs[2]
    noi = lambda s, stretch=(1, 1, 1), detail=3.0: node("ShaderNodeTexNoise", i0=node("ShaderNodeVectorMath", "MULTIPLY", i0=pos, i1=V(stretch)).outputs[0], i2=s, i3=detail).outputs[0]
    # Her taş ayrı ocaktan: tonu ötekinden az farklı.
    tone = node("ShaderNodeMapRange", i0=M("FRACT", M("MULTIPLY", node("ShaderNodeSeparateXYZ", i0=at.outputs["Vector"]).outputs[0], 7.31)), i1=0.0, i2=1.0, i3=1 - vary * .6, i4=1 + vary * 1.35).outputs[0]
    color = mix(1.0, color, node("ShaderNodeCombineXYZ", i0=tone, i1=tone, i2=node("ShaderNodeMath", "MULTIPLY", i0=tone, i1=1.02).outputs[0]).outputs[0], "MULTIPLY")
    if wet: # Islak leke: koyu göbek, çevresinde kurumuş kireç halkası.
        n = noi(1.1, detail=4.0); inside = smooth(n, .52, .60)
        halo = M("MULTIPLY", smooth(n, .505, .52), M("SUBTRACT", 1.0, inside))
        color = mix(M("MULTIPLY", inside, wet), color, (.42, .62, .66, 1), "MULTIPLY")
        color = mix(M("MULTIPLY", halo, wet * .22), color, (.30, .38, .36, 1))
        height = M("SUBTRACT", height, M("MULTIPLY", inside, .15))
    if drip: # Duvardan süzülen su: koyu ve kireçli dikey izler.
        side = M("SUBTRACT", 1.0, smooth(M("ABSOLUTE", up), .3, .8))
        a = smooth(noi(7.0, (1, 1, .09)), .54, .64); b = smooth(noi(9.0, (1, 1, .07)), .60, .68)
        color = mix(M("MULTIPLY", M("MULTIPLY", a, side), drip), color, (.32, .5, .52, 1), "MULTIPLY")
        color = mix(M("MULTIPLY", M("MULTIPLY", b, side), drip * .5), color, (.40, .52, .44, 1))
    if low: # Nem yerden yükselir: dipte yosun.
        z = node("ShaderNodeSeparateXYZ", i0=geo.outputs["Position"]).outputs[2]
        lim = M("ADD", M("MULTIPLY", noi(3.2, detail=5.0), 1.5 * low), -.55 * low)
        area = M("MULTIPLY", smooth(M("SUBTRACT", lim, z), -.05, .12), smooth(noi(9.0), .42, .56))
        color = mix(M("MULTIPLY", area, .85), color, mix(noi(26.0), (.008, .022, .012, 1), (.10, .17, .045, 1)))
        height = M("ADD", height, M("MULTIPLY", area, .5))
    if engrave:
        uv = N("ShaderNodeAttribute"); uv.attribute_name = "oyma"; way = N("ShaderNodeAttribute"); way.attribute_name = "yon"
        s = node("ShaderNodeSeparateXYZ", i0=uv.outputs["Vector"])
        cell = M("FLOOR", M("ADD", s.outputs[2], .5)); cx = M("FLOORED_MODULO", cell, 4.0); cy = M("FLOOR", M("DIVIDE", cell, 4.0))
        facing = smooth(node("ShaderNodeVectorMath", "DOT_PRODUCT", i0=geo.outputs["Normal"], i1=way.outputs["Vector"]).outputs["Value"], .25, .45)
        def sample(du, dv):
            u = M("ADD", M("MULTIPLY", M("ADD", M("MINIMUM", M("MAXIMUM", M("ADD", s.outputs[0], du), .004), .996), cx), .25), 0.0)
            v = M("MULTIPLY", M("ADD", M("MINIMUM", M("MAXIMUM", M("ADD", s.outputs[1], dv), .004), .996), cy), .25)
            t = N("ShaderNodeTexImage"); t.image = OYMA; t.name = "oyma"; L(node("ShaderNodeCombineXYZ", i0=u, i1=v).outputs[0], t.inputs[0])
            return M("MULTIPLY", t.outputs[0], facing)
        deep = sample(0, 0); lip = M("SUBTRACT", sample(-.012, .014), deep, True)
        color = mix(M("MULTIPLY", deep, .88), color, (.006, .010, .013, 1))
        color = mix(M("MULTIPLY", lip, .5), color, (.42, .5, .42, 1))
        height = M("SUBTRACT", height, M("MULTIPLY", deep, 1.3))
    L(color, emit.inputs["Color"]); L(height, bump.inputs["Height"])
    return m

FLOOR = crypt("zemin", "131d1f", "44585a", "92a29b", moss=0.06, moss_color="4c6436", crack=0.9, stain="3a565c", edge=0.6, bump=0.5, wet=0.6, engrave=True, vary=.24)
SLAB = crypt("kapak", "263034", "6a7a7a", "b2bdb2", moss=0.06, moss_color="4c6436", crack=0.55, stain="3c6a62", edge=0.7, bump=0.4, wet=0.5, engrave=True)
BED = crypt("harc", "0a1011", "1b2727", "3a4844", scale=1.6, moss=0.25, moss_color="3f5a26", bump=0.7, edge=0.3, drip=0.5)
STONE = crypt("tas", "141f21", "485e60", "96a9a1", moss=0.2, moss_color="4c6436", crack=0.6, stain="3a565e", edge=0.7, drip=0.85, low=0.5, engrave=True, vary=.24)
MARBLE = crypt("mermer", "303f3a", "7f9488", "ccd5bf", moss=0.12, moss_color="52693c", crack=0.4, edge=0.75, stroke=(1, 1, 0.45), drip=0.6, low=0.25, engrave=True)
WOOD = crypt("tahta", "16110e", "43342a", "7d6650", scale=1.7, stroke=(.3, 1.6, 1.6), bump=0.6, edge=0.6)
IRON = crypt("demir", "0c0e12", "272a2e", "646460", scale=2.0, stain="a0522a", edge=0.9)
RUST = crypt("pas", "1a0f0b", "50301f", "8a6a50", scale=2.4, bump=0.6, edge=0.6, engrave=True)
WAX = crypt("mum", "7d6a48", "c3b186", "ece0bd", scale=2.0, edge=0.3)
BONE = crypt("kemik", "4f4c3a", "a39c7e", "dbd5b6", scale=3.0, edge=0.45, engrave=True, moss=0.05, moss_color="4c6436")
CLAY = crypt("comlek", "221c1a", "6a5344", "a88b70", scale=1.8, edge=0.6, stain="4a4438", crack=0.3, engrave=True, low=0.12)
CARD = crypt("koli", "4a3520", "9a7344", "c9a268", scale=1.8, edge=0.6, engrave=True)
CORD = crypt("ip", "3c3322", "8c7a55", "c9ba8d", scale=4.0, edge=0.3)
WEB = crypt("ag", "6d7f80", "a9b8b4", "dfe8e0", scale=3.0, edge=0.2)
SOIL = crypt("toprak", "0f0e0c", "2b2620", "50483a", scale=2.4, bump=0.8, edge=0.2, moss=0.15, moss_color="3f5a26")
VOID = crypt("karanlik", "061012", "0e2326", "2f5452", edge=0.1, bump=0.15)
FIRE = light("alev", "ffc46a")
FINE = {WAX.name: 1.5, IRON.name: 1.0, RUST.name: 1.0, BONE.name: 1.7, CLAY.name: 1.35, CARD.name: 1.7, CORD.name: 1.0, WEB.name: .6, WOOD.name: 1.2, MARBLE.name: 1.15, BED.name: .45, VOID.name: .4}

parts, lights = {}, {}
def add(name, *objs):
    o = parts[name] = join([x for x in objs], name)
    if not name.startswith("zemin"): # Yere yapışan alt yüzler görünmez: atılır.
        bm = bmesh.new(); bm.from_mesh(o.data); pay = bm.faces.layers.int.get("pay")
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if not (pay and f[pay]) and f.normal.z < -.7 and max(v.co.z for v in f.verts) < .05], context='FACES')
        bm.to_mesh(o.data); bm.free()
def glow(name, *objs): lights[name] = join(list(objs), name + "_isik")

# ================= Doku açılımı: boru, torna ve düz taş tek parça açılır; ufak parçalar bir kez pişer, eşleri paylaşır.
def unfold(o, spot):
    """spot(yüz köşeleri) -> köşe başına uv listesi, ya da None (kendiliğinden açılsın)."""
    me = o.data; uv = me.uv_layers.new(name="UVMap").data; done = me.attributes.new("acik", 'BOOLEAN', 'FACE').data
    for p in me.polygons:
        got = spot(list(p.vertices))
        if got:
            done[p.index].value = True
            for l, w in zip(p.loop_indices, got): uv[l].uv = w
    return o
def grid(o, sides, wide, along, caps, closed=False):
    """Halka halka örülmüş yüzey: k köşe sırası, n halka sırası."""
    rings = len(along) - (1 if closed else 0)
    def spot(vs):
        nk = [divmod(v, sides) for v in vs]; ns, ks = [n for n, _ in nk], [k for _, k in nk]
        if len(set(ns)) == 1 and not caps: return None
        if max(ks) - min(ks) > sides / 2 or (sides == 3 and {0, 2} <= set(ks) and 1 not in ks): ks = [k + sides if k == 0 else k for k in ks]
        if closed and max(ns) - min(ns) > rings / 2: ns = [n + rings if n == 0 else n for n in ns]
        return [(k * wide / sides, along[n]) for n, k in zip(ns, ks)]
    return unfold(o, spot)
def lengths(pts):
    out = [0.0]
    for a, b in zip(pts, pts[1:]): out.append(out[-1] + (V(b) - V(a)).length)
    return out
def tube(points, mat, sides=6, rough=0.0):
    return grid(sanat.tube(points, mat, sides, rough), sides, math.tau * max(r for _, r in points), lengths([p for p, _ in points]), True)
sanat_branch = sanat.branch
def branch(*a, **k):
    old, sanat.tube = sanat.tube, None
    def inner(points, mat, sides=6, rough=0.0):
        sanat.tube = old; o = tube(points, mat, sides, rough); sanat.tube = inner; return o
    sanat.tube = inner
    try: return sanat_branch(*a, **k)
    finally: sanat.tube = old
def lathe(profile, mat, sides=12, rough=0.02, freq=2.5, jag=None):
    return grid(sanat.lathe(profile, mat, sides, rough, freq, jag), sides, math.tau * sum(r for r, _ in profile) / len(profile), lengths([(r, 0, z) for r, z in profile]), False)
def apron(o, c, frame=None):
    """Düz taş: üst yüz olduğu gibi, yanlar dışa açılmış."""
    vs = o.data.vertices; c = V(c)
    def spot(ids):
        out = []
        for i in ids: p = vs[i].co; d = V((p.x - c.x, p.y - c.y)); out.append(V((p.x, p.y)) + (d.normalized() * max(0, -p.z) if d.length > .01 else d * 0))
        return out
    return unfold(o, spot)
_pool, COUNT = {}, {}
def shared(key, count, build):
    """Aynı parçanın 'count' çeşidi dokuyu paylaşır; biçim rastgeleliği çeşit başına sabittir."""
    n = random.randrange(count); state = random.getstate(); random.seed(f"{key}{n}"); objs = build(); random.setstate(state)
    for j, o in enumerate(objs):
        code = _pool.setdefault((key, n, j), len(_pool) + 1); o.data.attributes.new("pay", 'INT', 'FACE').data.foreach_set("value", [code] * len(o.data.polygons)); COUNT[code] = len(o.data.polygons)
    return objs

# ================= Biçim yardımcıları
def put(o, pos=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
    sanat.put(o, pos, rot, scale)
    a = o.data.attributes.get("yon")
    if a:
        q = Euler(rot).to_matrix()
        for d in a.data: d.vector = q @ d.vector
    return o
def move(objs, pos=(0, 0, 0), rot=(0, 0, 0), s=1.0): return [put(o, pos, rot, s) for o in objs]
def carve(o, cell, c, ex, ey, way):
    """Oymayı düzlemden yansıt: c orta, ex/ey gözün tam eni ve boyu (vektör)."""
    c, ex, ey = V(c), V(ex), V(ey)
    a = o.data.attributes.get("oyma") or o.data.attributes.new("oyma", 'FLOAT_VECTOR', 'POINT')
    w = o.data.attributes.get("yon") or o.data.attributes.new("yon", 'FLOAT_VECTOR', 'POINT')
    for n, v in enumerate(o.data.vertices):
        p = v.co - c; a.data[n].vector = (.5 + p.dot(ex) / ex.length_squared, .5 + p.dot(ey) / ey.length_squared, cell); w.data[n].vector = V(way)
    return o
def shell(bm, mat, sharp=34):
    """make() gibi, ama yüz yönlerine dokunmaz (açık kabuklar için)."""
    bmesh.ops.triangulate(bm, faces=bm.faces); bm.normal_update()
    for f in bm.faces: f.smooth = True
    for e in bm.edges: e.smooth = not (e.is_manifold and e.calc_face_angle(0) > math.radians(sharp))
    me = bpy.data.meshes.new("m"); bm.to_mesh(me); bm.free()
    me.attributes.new("kayma", 'FLOAT_VECTOR', 'POINT').data.foreach_set("vector", [R(-40, 40) for _ in range(3)] * len(me.vertices))
    me.materials.append(mat); o = bpy.data.objects.new("p", me); bpy.context.scene.collection.objects.link(o); return o
def quad(a, b, c, d, mat, way):
    bm = bmesh.new(); f = bm.faces.new([bm.verts.new(p) for p in (a, b, c, d)]); f.normal_update()
    if f.normal.dot(V(way)) < 0: f.normal_flip()
    return shell(bm, mat)
def flag(poly, mat, thick=.2, gap=.018, step=.5, chip=.3, round_=.035):
    """İnce döşeme taşı: kırık köşe, pahlı kenar, orta çukur (ayak aşındırmış)."""
    pts = [V((x, y, 0)) for x, y in poly]; c = sum(pts, V()) / len(pts); edge = []
    for n, a in enumerate(pts):
        b, z = pts[(n + 1) % len(pts)], pts[n - 1]
        if R(0, 1) < chip:
            k = R(.06, .16); edge += [a + (z - a).normalized() * k * R(.6, 1.2), a + (b - a).normalized() * k]
        else: edge.append(a)
        k = max(1, round((b - a).length / step))
        for i in range(1, k): edge.append(a.lerp(b, i / k + R(-.06, .06)) + V((R(-.018, .018), R(-.018, .018), 0)))
    def ring(bm, pull, z, wob=0.0): return [bm.verts.new(p + (c - p).normalized() * pull * 1.25 + V((R(-wob, wob), R(-wob, wob), z))) for p in edge]
    bm = bmesh.new(); rings = [ring(bm, gap + round_, 0, .006), ring(bm, gap, -.04, .004), ring(bm, gap + .03, -thick)]
    top = bm.verts.new(c + V((0, 0, R(-.018, .004)))); n = len(edge)
    for k in range(n): bm.faces.new((top, rings[0][k], rings[0][(k + 1) % n]))
    for a, b in zip(rings, rings[1:]):
        for k in range(n): bm.faces.new((a[k], b[k], b[(k + 1) % n], a[(k + 1) % n]))
    bm.normal_update(); bm.faces.ensure_lookup_table()
    if bm.faces[0].normal.z < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    return apron(shell(bm, mat, 30), c)
def pebble(p, r, mat, s=(1, 1, .7)): return put(shared("cakil" + mat.name, 7, lambda: [orb(.1, mat, 1, .035, 9)])[0], p, (0, 0, R(0, 6)), (r * 10 * s[0], r * 10 * s[1], r * 10 * s[2]))
def skull(p, turn, s=1.0, nod=0.0, jaw=True):
    """Yüzü -Y'ye bakar; nod başı geriye yatırır ki kameradan yüzü görünsün."""
    return move(move(shared("kafa", 6, lambda: skull_parts()), (0, 0, 0), (-nod, 0, 0)), p, (0, 0, turn), s) if jaw else move(move(shared("kafa", 6, skull_parts)[:1], (0, 0, -.07), (-nod, 0, 0)), p, (0, 0, turn), s)
def skull_parts():
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=.15)
    for v in bm.verts:
        v.co.x *= .86; v.co.y *= 1.12
        if v.co.z < -.03 and v.co.y < .02: v.co.x *= .74; v.co.z *= 1.15; v.co.y -= .012
        elif v.co.z < -.05: v.co.z = -.05 + (v.co.z + .05) * .4
    o = [make(bm, BONE, .004, 6, sharp=80)]
    o.append(put(block((.15, .11, .07), BONE, .004, 0, .022), (0, -.085, -.165)))
    for x in o: carve(x, FACE, (0, 0, -.045), (.29, 0, 0), (0, 0, .33), (0, -1, 0))
    return move(o, (0, 0, .2))
def bone(p, a, length=.44, r=.024, lift=0.0, mat=None):
    d = V((math.cos(a), math.sin(a), lift)).normalized() * length / 2; p = V(p); q = d.cross(V((0, 0, 1))).normalized() * r * .9
    o = [tube([(p - d, r * 1.1), (p - d * .82, r), (p, r * .82), (p + d * .82, r), (p + d, r * 1.1)], mat or BONE, 5)]
    for s in (-1, 1):
        for t in (-1, 1): o.append(put(shared("eklem", 2, lambda: [orb(.03, BONE, 1, .002)])[0], p + d * s + q * t, (0, 0, 0), r * 45))
    return o
def ribs(p, turn, count=5, s=1.0):
    o = [tube([(V((0, -.02 + k * .1, .03)), .022) for k in range(6)], BONE, 4)]
    for k in range(count):
        for side in (-1, 1):
            if (k, side) == (1, 1): continue
            w = .2 - abs(k - 1.5) * .025
            o.append(tube([(V((side * w * math.sin(t), .04 + k * .09 + t * .02, .03 + w * .85 * (1 - math.cos(t)))), .012) for t in (.1, .8, 1.5, 2.2)], BONE, 4))
    return move(o, p, (0, 0, turn), s)
def link(c, along, side, length, width, r, mat, seg=8):
    along, side = V(along).normalized(), V(side); side = (side - along * side.dot(along)).normalized(); q = Matrix((along, side, along.cross(side))).transposed().to_euler()
    return put(shared(f"halka{length:.2f}{width:.2f}{seg}" + mat.name, 3, lambda: [link_raw(V(), V((1, 0, 0)), V((0, 1, 0)), length, width, r, mat, seg)])[0], c, q)
def link_raw(c, along, side, length, width, r, mat, seg):
    up = along.cross(side); bm = bmesh.new(); rings = []
    for k in range(seg):
        a = math.tau * (k + .5) / seg; out = along * math.cos(a) * length / 2 + side * math.sin(a) * width / 2
        rings.append([bm.verts.new(c + out + out.normalized() * math.cos(t) * r + up * math.sin(t) * r) for t in (0, 2.1, 4.2)])
    for k in range(seg):
        a, b = rings[k], rings[(k + 1) % seg]
        for i in range(3): bm.faces.new((a[i], a[(i + 1) % 3], b[(i + 1) % 3], b[i]))
    return grid(make(bm, mat, 0, sharp=80), 3, math.tau * r, [k * (length + width) * 1.5 / seg for k in range(seg + 1)], True, True)
def chain(path, mat=RUST, size=.13, r=.016):
    """path boyunca halkalar; her halka öncekine dik."""
    path = [V(p) for p in path]; o, n = [], 0
    for a, b in zip(path, path[1:]):
        d = b - a; k = max(1, round(d.length / (size * .74))); q = d.to_track_quat('Z', 'Y')
        for i in range(k):
            o.append(link(a + d * (i + .5) / k, d, q @ (V((1, 0, 0)) if n % 2 else V((0, 1, 0))), size, size * .62, r, mat, 6)); n += 1
    return o
def shackle(p, turn, tilt=0.0): return move([link((0, 0, 0), (1, 0, 0), (0, 1, 0), .2, .2, .026, RUST, 9), put(block((.07, .06, .07), RUST, 0, 0, .01), (.11, 0, 0))], p, (tilt, 0, turn))
def flame(p, s=1.0): return put(lathe([(.012, -.1), (.07, -.045), (.075, .0), (.045, .08), (.008, .2)], FIRE, 6, 0), p, (0, R(-.08, .08), R(0, 6)), s)
def candle(x, y, h, r=.05, z=0.0, lit=True):
    """Dipte birikmiş, yanından akmış mum."""
    o = [put(lathe([(r * R(1.7, 2.3), 0), (r * 1.25, .025), (r, .06), (r * .96, h - .02), (r * 1.06, h), (r * .55, h - .018)], WAX, 7, .008, 8), (x, y, z), (0, 0, R(0, 6)))]
    a = R(0, 6); q = V((math.cos(a), math.sin(a), 0)) * r
    o.append(tube([(V((x, y, z + h)) + q * .9, .012), (V((x, y, z + h * .6)) + q * 1.05, .016), (V((x, y, z + h * .35)) + q * 1.1, .02)], WAX, 4))
    if not lit: o.append(tube([(V((x, y, z + h - .02)), .006), (V((x + .01, y, z + h + .035)), .005)], IRON, 3))
    return o
def spill(p, r): return put(orb(r, WAX, 1, r * .25, 7, (1, 1, .14)), p, (0, 0, R(0, 6)))
def parcel_box(p, turn, size=(.36, .26, .2), carve_=None, rot=0.0, cord=True):
    x, y, z = size; b = put(block(size, CARD, .008, 0, .014), (0, 0, z / 2))
    if carve_ is not None: carve(b, carve_, (0, 0, z), (x * .8, 0, 0), (0, y * .7, 0), (0, 0, 1))
    o = [b]
    if cord:
        e = .012
        o += [tube([(V((0, -y / 2 - e, 0)), e), (V((0, -y / 2 - e, z + e)), e), (V((0, y / 2 + e, z + e)), e), (V((0, y / 2 + e, 0)), e)], CORD, 4), tube([(V((-x / 2 - e, 0, 0)), e), (V((-x / 2 - e, 0, z + e)), e), (V((x / 2 + e, 0, z + e)), e), (V((x / 2 + e, 0, 0)), e)], CORD, 4)]
        for s in (-1, 1): o.append(tube([(V((0, 0, z + .015)), .011), (V((s * .07, .03, z + .05)), .011), (V((s * .08, -.03, z + .02)), .011), (V((0, 0, z + .015)), .011)], CORD, 4))
    return move(o, p, (rot, 0, turn))

# ================= Zemin: köşeler ortak 4x4 desende oynar (MDL_024 ile aynı yöntem); altta harç yatağı.
jit = {(x, y): (R(-.26, .26), R(-.26, .26)) for x in range(4) for y in range(4)}
def corner(cx, cz, vx, vz):
    jx, jz = jit[((vx + cx) % 4, (vz + cz) % 4)]
    return V((-1 + 2 * cx + jx, 1 - 2 * cz - jz))
rows = lambda *cuts: [(a, j / len(cuts), b, (j + 1) / len(cuts)) for j, c in enumerate(cuts) for a, b in zip((0, *c), (*c, 1))]
LAY = [ # (u0, v0, u1, v1, tür, çöküntü)
    rows((.55,), (.3,), (.64,)),
    [(.2, .03, .8, .97, "kurye"), (0, 0, .2, .45), (0, .45, .2, 1), (.8, 0, 1, .62), (.8, .62, 1, 1)],
    [(0, 0, .6, .6), (.6, 0, 1, .28), (.6, .28, 1, .6, "", .07), (0, .6, .36, 1), (.36, .6, 1, 1)],
    "yarik",
    [(0, 0, .3, .5), (0, .5, .3, 1), (.3, 0, 1, .3), (.3, .7, .72, 1), (.72, .7, 1, 1), (.72, .3, 1, .7), (.3, .3, .72, .7, "izgara")],
    [(.14, .14, .86, .86, "muhur"), (0, 0, .5, .14), (.5, 0, 1, .14), (0, .14, .14, .86), (.86, .14, 1, .5), (.86, .5, 1, 1), (0, .86, .86, 1)],
    [(0, 0, .5, .45), (.5, 0, 1, .52, "", .1), (0, .45, .5, 1), (.5, .52, 1, 1)],
    [(.02, .2, .98, .8, "koli"), (0, 0, .4, .2), (.4, 0, 1, .2), (0, .8, .66, 1), (.66, .8, 1, 1)],
    rows((.35, .7), (.5,), (.25, .75)),
    [(0, 0, 1, .36), (.0, .36, .7, 1, "yazi"), (.7, .36, 1, .7), (.7, .7, 1, 1)],
    [(0, 0, .45, .5), (.45, 0, 1, .4), (0, .5, .45, 1), (.45, .4, .78, .78, "bos"), (.78, .4, 1, .78), (.45, .78, 1, 1)],
    [(.06, .06, .94, .7, "yol"), (0, .7, .34, 1), (.34, .7, 1, 1)],
    [(0, 0, .42, .66), (0, .66, .42, 1), (.42, 0, 1, .3), (.42, .3, 1, 1, "", .05)],
    rows((.3, .62), (.42, .74), (.28, .66)),
    "cokuk_mezar",
    [(0, 0, .44, .5), (0, .5, .44, 1), (.56, 0, 1, .38), (.56, .38, 1, 1), (.44, 0, .56, 1, "oluk")],
]
def floor_tile(n, vx, vz):
    q = [corner(0, 1, vx, vz), corner(1, 1, vx, vz), corner(1, 0, vx, vz), corner(0, 0, vx, vz)]
    at = lambda u, v: (q[0].lerp(q[1], u)).lerp(q[3].lerp(q[2], u), v)
    P = lambda *uv: [tuple(at(*p)) for p in uv]
    objs = [put(apron(slab([tuple(p) for p in q], R(.48, .76), BED, .004, .22), (*q[0].lerp(q[2], .5), 0)), (0, 0, -.17), (0, 0, 0), (1.05, 1.05, 1))]
    def lay(o, sink=0.0, tilt=.018):
        t = (R(-tilt, tilt), R(-tilt, tilt)); z = R(-.03, .012) - sink
        for v in o.data.vertices: v.co.z += z + v.co.x * t[0] + v.co.y * t[1]
        objs.append(o); return z
    def engraved(o, cell, r, turn=False, pad=.0):
        u0, v0, u1, v1 = r; c = at((u0 + u1) / 2, (v0 + v1) / 2)
        ex = (at(u1, (v0 + v1) / 2) - at(u0, (v0 + v1) / 2)) * (1 - pad); ey = (at((u0 + u1) / 2, v1) - at((u0 + u1) / 2, v0)) * (1 - pad)
        if turn: ex, ey = ey, -ex
        return carve(o, cell, (*c, 0), (*ex, 0), (*ey, 0), (0, 0, 1))
    def rings(*uv, z=0.0): # Kapağı kaldırmak için paslı halkalar.
        for p in uv:
            c = at(*p); objs.append(link((c.x, c.y, z + .015), (1, 0, 0), (0, 1, 0), .15, .13, .016, RUST, 7)); objs.append(put(block((.06, .05, .03), RUST, 0, 0, 0), (c.x + .07, c.y, z + .01)))
    lay_ = LAY[n]
    if lay_ == "yarik": # Tek büyük taş, üstüne düşen kemer taşıyla ortadan yarılmış.
        m, a, b, c, d = (.46, .52), (.3, 0), (1, .38), (.66, 1), (0, .62)
        for p, s in (((( 0, 0), a, m, d), 0), ((a, (1, 0), b, m), .05), ((m, b, (1, 1), c), .02), ((d, m, c, (0, 1)), .09)): lay(flag(P(*p), FLOOR, chip=.15), s, .03)
        for k in range(5): objs.append(pebble((*at(.46 + R(-.09, .09), .52 + R(-.09, .09)), -.05), R(.03, .07), FLOOR))
    elif lay_ == "cokuk_mezar": # Soyguncular kapağı kırmış, alt yarısı çökmüş; içeride kemik görünür.
        r = (.2, .03, .8, .97)
        lay(engraved(flag(P((.2, .5), (.52, .58), (.8, .46), (.8, .97), (.2, .97)), SLAB), EFFIGY, r), 0)
        lay(engraved(flag(P((.2, .03), (.8, .03), (.8, .38), (.5, .47), (.2, .4)), SLAB), EFFIGY, r), .10, .06)
        for r in ((0, 0, .2, .55), (0, .55, .2, 1), (.8, 0, 1, .45), (.8, .45, 1, 1)): lay(flag(P((r[0], r[1]), (r[2], r[1]), (r[2], r[3]), (r[0], r[3])), FLOOR))
        c = at(.42, .47); objs.extend(bone((c.x, c.y, -.07), .5, .34, .018)); c = at(.66, .43); objs.extend(bone((c.x, c.y, -.06), 2.2, .26, .016))
    else:
        for e in lay_:
            r, kind, sink = e[:4], e[4] if len(e) > 4 else "", e[5] if len(e) > 5 else 0
            u0, v0, u1, v1 = r; poly = P((u0, v0), (u1, v0), (u1, v1), (u0, v1)); c = at((u0 + u1) / 2, (v0 + v1) / 2)
            if kind == "kurye": z = lay(engraved(flag(poly, SLAB, chip=.1, round_=.045), EFFIGY, r), -.02, .004); rings((.5, .985 - .06), (.5, .07), z=z + .02)
            elif kind == "koli": z = lay(engraved(flag(poly, SLAB, chip=.1, round_=.045), PARCEL, r, True), -.02, .004); rings((.09, .5), (.92, .5), z=z + .02)
            elif kind == "muhur": lay(engraved(flag(poly, SLAB, chip=.0, step=.35), SEAL, r, pad=.12), -.008, .004)
            elif kind == "yazi": lay(engraved(flag(poly, FLOOR), TABLET, r, pad=.12), 0, .008)
            elif kind == "yol": lay(engraved(flag(poly, FLOOR), ROUTES, r, pad=.1), 0, .008)
            elif kind == "izgara": # Su gideri: altında kara su, üstünde paslı demir; bir çubuk eksik.
                objs.append(quad(*[(x, y, -.12) for x, y in poly], VOID, (0, 0, 1)))
                a, b, d, f = at(u0, v0), at(u1, v0), at(u1, v1), at(u0, v1)
                for p, s in ((a, b), (b, d), (d, f), (f, a)):
                    p, s = p.lerp(c, .1), s.lerp(c, .1); objs.append(tube([(V((*p, -.015)), .034), (V((*s, -.015)), .034)], RUST, 4))
                for k in range(1, 6):
                    if k == 4: continue
                    p, s = a.lerp(b, k / 6).lerp(c, .1), f.lerp(d, k / 6).lerp(c, .1); objs.append(tube([(V((*p, -.012)), .022), (V((*p.lerp(s, .5), R(-.03, -.01))), .022), (V((*s, -.012)), .022)], RUST, 4))
                p, s = a.lerp(f, .5).lerp(c, .1), b.lerp(d, .5).lerp(c, .1); objs.append(tube([(V((*p, -.03)), .024), (V((*s, -.03)), .024)], RUST, 4))
            elif kind == "oluk": # Gidere akan oluk: iki dar kenar, ortada ıslak yatak.
                objs.append(quad(*[(x, y, -.1) for x, y in poly], VOID, (0, 0, 1)))
                for k in range(4): p = at(R(u0 + .03, u1 - .03), R(.1, .9)); objs.append(pebble((*p, -.09), R(.025, .045), FLOOR))
            elif kind == "bos": # Taşı biri söküp götürmüş (kitabeyi dayamak için); yerinde çakıl.
                for k in range(8): p = at(R(u0 + .05, u1 - .05), R(v0 + .05, v1 - .05)); objs.append(pebble((*p, -.13), R(.035, .085), R(0, 1) < .7 and FLOOR or BED))
            else: lay(flag(poly, FLOOR), sink)
    if n in (0, 9): # Dua edenlerin damlattığı eski mum.
        for k in range(3): p = at(.62 + R(-.1, .1), .2 + R(-.08, .08)); objs.append(spill((*p, .0), R(.04, .09)))
    add(f"zemin_{n}", *objs)
for vz in range(4):
    for vx in range(4): floor_tile(vz * 4 + vx, vx, vz)

# ================= Duvar: 2x2 karoyu tam doldurur. Yastık taşlar + harç gövde + kırık üst.
SIDES = [((0, -1), (1, 0)), ((1, 0), (0, 1)), ((0, 1), (-1, 0)), ((-1, 0), (0, -1))]
def pillow(bm, frame, x0, x1, z0, z1, out):
    n, t = frame; g = .012; b = min(.04, (x1 - x0) * .2)
    P = lambda x, z, d: V((n[0] * d + t[0] * x, n[1] * d + t[1] * x, z))
    J = lambda: R(-.012, .012)
    back = [bm.verts.new(P(x, z, .93)) for x, z in ((x0 + g, z0 + g), (x1 - g, z0 + g), (x1 - g, z1 - g), (x0 + g, z1 - g))]
    front = [bm.verts.new(P(x + J(), z + J(), out + R(-.02, 0))) for x, z in ((x0 + g + b, z0 + g + b), (x1 - g - b, z0 + g + b), (x1 - g - b, z1 - g - b), (x0 + g + b, z1 - g - b))]
    mid = bm.verts.new(P((x0 + x1) / 2 + R(-.05, .05), (z0 + z1) / 2, out))
    for k in range(4):
        bm.faces.new((back[k], back[(k + 1) % 4], front[(k + 1) % 4], front[k])); bm.faces.new((front[k], front[(k + 1) % 4], mid))
def wall(name, courses, top, low=None, hole=None, marks=None, extra=(), lintel=None):
    """low: (köşe x yönü, y yönü, yükseklik) çökük çeyrek. hole: (x0, x1, z0, z1) ön yüzde oyuk."""
    o = []; H = courses[-1]
    for si, (n, t) in enumerate(SIDES):
        P = lambda x, z, d: V((n[0] * d + t[0] * x, n[1] * d + t[1] * x, z))
        def high(x): p = P(x, 0, .5); return low[2] if low and p.x * low[0] > 0 and p.y * low[1] > 0 else H
        way = (*n, 0)
        for a, b in ((-1, 0), (0, 1)):
            z = high((a + b) / 2)
            if hole and si == 0:
                a2, b2 = max(a, hole[0]), min(b, hole[1])
                o.append(quad(P(a, courses[0], .95), P(b, courses[0], .95), P(b, hole[2], .95), P(a, hole[2], .95), BED, way))
                o.append(quad(P(a, hole[3], .95), P(b, hole[3], .95), P(b, H, .95), P(a, H, .95), BED, way))
                s, e = (a, hole[0]) if a < 0 else (hole[1], b); o.append(quad(P(s, hole[2], .95), P(e, hole[2], .95), P(e, hole[3], .95), P(s, hole[3], .95), BED, way))
            else: o.append(quad(P(a, courses[0], .95), P(b, courses[0], .95), P(b, z, .95), P(a, z, .95), BED, way))
        bm = bmesh.new()
        for r, (z0, z1) in enumerate(zip(courses, courses[1:])):
            cuts = [-1.0] + ([-.32 + R(-.12, .12), .36 + R(-.12, .12)] if (r + si) % 2 else [-.55 + R(-.1, .1), R(-.02, .1), .6 + R(-.1, .1)]) + [1.0]
            for a, b in zip(cuts, cuts[1:]):
                spans = [(a, b)]
                if hole and si == 0 and z0 < hole[3] - .02 and z1 > hole[2] + .02: spans = [(a, min(b, hole[0]))] * (a < hole[0] - .08) + [(max(a, hole[1]), b)] * (b > hole[1] + .08)
                for x0, x1 in spans:
                    if marks and si == 0 and marks[0] == r and x0 < marks[1] < x1: marks = (*marks[:2], x0, x1, z0, z1); continue
                    if lintel is not None and si == 0 and lintel == r: continue
                    if high((x0 + x1) / 2) < z1 - .01: # Çöken çeyrekte taş yok.
                        if high(x0 + .05) > z1 - .01 and -x0 > .12: x1 = 0
                        elif high(x1 - .05) > z1 - .01 and x1 > .12: x0 = 0
                        else: continue
                    pillow(bm, (n, t), x0, x1, z0, z1, R(.972, .998))
        o.append(pillows(bm))
        if si == 0:
            for spec in ([marks] if marks else []):
                b2 = bmesh.new(); pillow(b2, (n, t), *spec[2:], .995); s = pillows(b2); x0, x1, z0, z1 = spec[2:]
                o.append(carve(s, TALLY, ((x0 + x1) / 2, -1, (z0 + z1) / 2), (x1 - x0 - .08, 0, 0), (0, 0, z1 - z0 - .06), (0, -1, 0)))
            if lintel is not None:
                z0, z1 = courses[lintel], courses[lintel + 1]; b2 = bmesh.new(); pillow(b2, (n, t), -.98, .98, z0, z1, .995); s = pillows(b2); s.data.materials[0] = MARBLE
                o.append(carve(s, BAND, (0, -1, (z0 + z1) / 2), (1.8, 0, 0), (0, 0, z1 - z0 - .06), (0, -1, 0)))
    # Gövdenin üstü: harç ve moloz dolgu.
    for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        z = low[2] if low and (sx, sy) == tuple(low[:2]) else H
        o.append(quad((0, 0, z), (sx * .95, 0, z), (sx * .95, sy * .95, z), (0, sy * .95, z), BED, (0, 0, 1)))
    if low:
        sx, sy, z = low
        for (a, b), way in ((((0, 0), (0, sy * .95)), (sx, 0, 0)), (((0, 0), (sx * .95, 0)), (0, sy, 0))):
            o.append(quad((*a, z), (*b, z), (*b, H), (*a, H), BED, way)); k = len([c for c in courses if c >= z - .01]) - 1
            for i, (z0, z1) in enumerate([(c, d) for c, d in zip(courses, courses[1:]) if c >= z - .02]): # Kırık kesit: iç dolgu taşları.
                for j in range(2): u = (.25 + j * .45 + (i % 2) * .12); o.append(put(block((R(.3, .42), R(.3, .42), (z1 - z0) * .92), STONE, .03, 0, .03), (a[0] + (b[0] - a[0]) * u - way[0] * .06, a[1] + (b[1] - a[1]) * u - way[1] * .06, (z0 + z1) / 2), (0, 0, R(-.2, .2))))
    for r in top: # Üst taşlar: (x0, y0, x1, y1, yükseklik)
        x0, y0, x1, y1, z = r; f = flag([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], STONE, z + .05, .006, .55, .35, .045); t = (R(-.05, .05), R(-.05, .05))
        for v in f.data.vertices:
            v.co.z += H + z + (v.co.x - (x0 + x1) / 2) * t[0] + (v.co.y - (y0 + y1) / 2) * t[1]
            v.co.x, v.co.y = max(-1, min(1, v.co.x)), max(-1, min(1, v.co.y))
        o.append(f)
    add(name, *o, *extra)
def pillows(bm):
    o = shell(bm_ready(bm), STONE); vs = o.data.vertices
    def spot(ids):
        c = sum((vs[i].co for i in ids), V()) / 3; q = [vs[i].co for i in ids]; side = abs(c.x) > abs(c.y); far = abs(c.x) + abs(c.y) # Her taş kendi başına ada; komşusuna değmez.
        return [((p.y if side else p.x), p.z) for p in q]
    return unfold(o, spot)
def bm_ready(bm):
    """Yastıkların yüzü dışa baksın: duvarın ortasından uzağa."""
    bm.normal_update()
    for f in bm.faces:
        c = f.calc_center_median(); m = V((c.x, c.y, 0)); out = V((m.x, 0, 0)) if abs(m.x) > abs(m.y) else V((0, m.y, 0))
        if f.normal.dot(out) < 0: f.normal_flip()
    return bm
rubble = lambda count, x, y, z, w: [pebble((x + R(-w, w), y + R(-w, w), z), R(.05, .11), STONE) for _ in range(count)]
wall("duvar_0", [-.12, .3, .68, 1.02, 1.3], [(-1, -1, -.1, -.3, .2), (-.1, -1, 1, -.42, .13), (-1, -.3, -.35, .4, .3), (-1, .4, .1, 1, .17), (.1, .38, 1, 1, .27), (.42, -.42, 1, .38, .08)], extra=rubble(9, .02, .02, 1.33, .28))
def niche():
    x0, x1, z0, z1, d = -.44, .44, .32, .94, -.42; y = -.95
    o = [quad((x0, y, z0), (x1, y, z0), (x1, d, z0), (x0, d, z0), STONE, (0, 0, 1)), quad((x0, d, z0), (x1, d, z0), (x1, d, z1), (x0, d, z1), VOID, (0, -1, 0)), quad((x0, y, z0), (x0, d, z0), (x0, d, z1), (x0, y, z1), BED, (1, 0, 0)), quad((x1, y, z0), (x1, d, z0), (x1, d, z1), (x1, y, z1), BED, (-1, 0, 0))]
    return o + skull((.03, -.76, z0), .12, 1.15, .25) + candle(-.29, -.82, .13, .045, z0, False) + candle(.3, -.84, .07, .05, z0, False) + [spill((-.2, -.86, z0), .07)] + bone((.0, -.88, z0 + .03), .1, .3, .017)
wall("duvar_1", [-.12, .32, .64, .94, 1.24], [(-1, -1, .1, -.45, .14), (.1, -1, 1, -.38, .2), (-1, -.45, -.3, .3, .26), (.35, -.38, 1, .25, .33), (-1, .3, -.2, 1, .1), (-.2, .35, 1, 1, .22)], hole=(-.44, .44, .32, .94), lintel=3, extra=niche() + rubble(8, .02, -.05, 1.27, .28))
fall = [put(block((R(.28, .45), R(.25, .4), R(.2, .28)), STONE, .04, 0, .035), (x, y, z), (R(-.4, .4), R(-.4, .4), R(0, 3))) for x, y, z in ((.62, -.62, .42), (.3, -.7, .4), (.74, -.28, .43), (.5, -.4, .6))]
wall("duvar_2", [-.12, .29, .66, 1.0, 1.3], [(-1, -1, -.42, -.2, .1), (-1, -.2, -.4, .45, .27), (-1, .45, -.1, 1, .36), (-.1, .5, .62, 1, .16), (-.4, 0, .1, .5, .1)], low=(1, -1, .29), extra=fall + rubble(10, .5, -.5, .33, .4) + rubble(5, .62, .3, 1.32, .25)
     + [branch((-.02, -.2, 1.3), (1, -.5, -1.2), .9, .035, WOOD, 6, .35, .1)[0], branch((.05, -.05, 1.2), (.6, -1, -1.4), .8, .028, WOOD, 6, .4, .1)[0], branch((.3, .02, 1.25), (.5, -.8, -1), .6, .022, WOOD, 5, .4, .1)[0]])
def prison():
    o = [put(lathe([(.075, 0), (.06, .04)], RUST, 7, 0), (-.2, -.98, 1.12), (math.pi / 2, 0, 0)), link((-.2, -1.03, 1.06), (0, 0, 1), (1, 0, 0), .16, .15, .018, RUST, 7)]
    o += chain([(-.2, -1.04, 1.0), (-.18, -1.04, .5), (-.12, -1.05, .32)]); return o + shackle((-.1, -1.06, .2), 1.4, 1.3)
wall("duvar_3", [-.12, .33, .7, 1.05, 1.32], [(-1, -1, -.25, -.1, .24), (-.25, -1, .45, -.4, .12), (.45, -1, 1, -.15, .3), (-1, -.1, -.3, 1, .15), (.3, -.15, 1, .4, .2), (-.3, .4, 1, 1, .32)], marks=(2, .45), extra=prison() + rubble(7, 0, .02, 1.35, .24))

# ================= Bodur sütun: tonozu taşırdı. Demir çember çatlağı tutsun diye sonradan takılmış.
def pillar(high, broken):
    o = [put(block((1.3, 1.3, .22), STONE, .02, 0), (0, 0, .1)), put(block((1.12, 1.12, .2), STONE, .02, 0), (.01, 0, .3), (0, 0, .04)), lathe([(.56, .38), (.6, .45), (.56, .54), (.46, .58), (.45, .64)], MARBLE, 12, .008)]
    z = .62; k = 0
    while z < high - .01:
        t = min(z + R(.42, .52), high); last = t >= high
        o.append(put(lathe([(.42, z), (.445, z + .035), (.44, t - .04), (.415, t)], MARBLE, 12, .014, jag=.34 if last and broken else None), (R(-.02, .02), R(-.02, .02), 0), (0, 0, R(0, 3)))); z = t; k += 1
    o += [lathe([(.462, .98), (.475, 1.0), (.475, 1.08), (.462, 1.1)], RUST, 12, .003), put(block((.09, .05, .14), RUST, 0, 0, .012), (.12, -.47, 1.04))]
    return o
top = [lathe([(.43, 2.22), (.5, 2.3), (.62, 2.5), (.63, 2.56)], MARBLE, 12, .01), put(block((1.32, 1.32, .2), STONE, .02, 1), (0, 0, 2.65), (.015, .01, .05)), put(block((.95, .8, .22), STONE, .05, 1), (.05, .1, 2.84), (.03, -.04, .3))]
for s in range(4): # Başlığın dört yüzünde lonca arması.
    b = carve(put(block((.5, .07, .3), MARBLE, .006, 0, .02), (0, -.56, 2.4), (-.35, 0, 0)), PARCEL, (0, -.56, 2.4), (.42, 0, 0), (0, 0, .34), (0, -1, 0)); top.append(put(b, (0, 0, 0), (0, 0, s * math.pi / 2)))
add("sutun", *pillar(2.25, False), *top, *candle(.52, -.5, .1, .04, .4, False), spill((.45, -.55, .4), .07))
add("sutun_kirik", *pillar(1.5, True), put(lathe([(.4, 0), (.44, .04), (.43, .4), (.4, .44)], MARBLE, 12, .02, jag=.12), (.62, -.62, .4), (1.45, .2, .75)), *rubble(6, .5, -.45, .05, .45), pebble((-.05, .05, 1.42), .13, MARBLE), pebble((.12, -.1, 1.4), .09, MARBLE))

# ================= Mangal: loncanın "sönmez" ışığı. Alev merkezi (0.62, 0, 2.14).
def brazier():
    o = [put(block((.62, .62, .16), STONE, .015, 0), (0, 0, .07)), put(lathe([(.2, 0), (.17, .05), (.09, .14), (.07, .3)], IRON, 8, 0), (0, 0, .14))]
    for k in range(3): a = k * 2.094 + .5; c, s = math.cos(a), math.sin(a); o.append(tube([(V((c * .05, s * .05, .55)), .025), (V((c * .2, s * .2, .4)), .025), (V((c * .27, s * .27, .17)), .03), (V((c * .34, s * .34, .2)), .012)], IRON, 5))
    o += [tube([(V((0, 0, .3)), .055), (V((.005, 0, 1.4)), .045), (V((0, 0, 2.5)), .04)], IRON, 7), put(orb(.075, IRON, 1, 0), (0, 0, 1.25)), put(orb(.065, IRON, 1, 0), (0, 0, 2.52))]
    o += [tube([(V((0, 0, 2.42)), .035), (V((.18, 0, 2.72)), .032), (V((.45, 0, 2.82)), .028), (V((.64, 0, 2.74)), .024), (V((.62, 0, 2.62)), .018)], IRON, 5), tube([(V((0, 0, 1.95)), .024), (V((.2, 0, 2.1)), .02), (V((.24, 0, 2.35)), .02), (V((.12, 0, 2.45)), .02), (V((.1, 0, 2.32)), .014)], IRON, 4)]
    x = .62; o += [put(lathe([(.03, 0), (.13, .03), (.2, .1), (.225, .2), (.24, .21), (.2, .17), (.1, .13)], IRON, 9, 0), (x, 0, 1.82)), put(orb(.035, IRON, 1, 0), (x, 0, 1.81)), put(lathe([(.045, 0), (.1, -.05), (.03, -.1)], IRON, 7, 0), (x, 0, 2.62))]
    for k in range(3): # Üç zincir, tası taşır.
        a = k * 2.094 + 1.05; c, s = math.cos(a), math.sin(a); o += chain([(x + c * .225, s * .225, 2.03), (x + c * .06, s * .06, 2.56)], IRON, .105, .011)
    for k in range(6): a = k * 1.05; o.append(put(block((.09, .05, .05), VOID, .01, 0, 0), (x + math.cos(a) * .1, math.sin(a) * .1, 2.0), (R(-.4, .4), R(-.4, .4), a)))
    o += parcel_box((-.03, -.02, 1.52), 0, (.03, .02, .02), cord=False)
    # Direğe asılı paslı levha: lonca arması. Dipte sönmüş adak mumları ve yağ testisi.
    plate = carve(put(block((.3, .03, .34), RUST, .004, 0, .008), (0, -.075, 1.62)), PARCEL, (0, -.08, 1.62), (.3, 0, 0), (0, 0, .34), (0, -1, 0)); o.append(plate)
    o += candle(-.2, -.22, .12, .04, .15, False) + candle(-.1, -.26, .07, .035, .15, False) + [put(lathe([(.05, 0), (.085, .06), (.08, .13), (.035, .19), (.05, .23)], CLAY, 8, .003), (.2, -.2, .15))]
    return o
add("fener", *brazier())
glow("fener", flame((.62, 0, 2.14), 1.35), flame((.70, .05, 2.09), .85), flame((.55, .03, 2.08), .8), flame((.63, -.08, 2.08), .7))

# ================= Küçük süsler
CAND = [(0, .04, .36, .06), (.17, .1, .22, .055), (-.15, .12, .27, .05), (.05, -.14, .13, .06), (-.19, -.08, .17, .045), (.22, -.09, .08, .055), (-.05, .24, .18, .045)]
c, f = [put(lathe([(.34, 0), (.36, .03), (.3, .05)], FLOOR, 9, .02), (0, .03, 0))], []
for n, (x, y, h, r) in enumerate(CAND):
    c += candle(x, y, h, r, .04, n not in (5, 6))
    if n not in (5, 6): f.append(flame((x, y, h + .11), .42))
c += [put(lathe([(.045, 0), (.045, .2), (.03, .2)], WAX, 7, .005), (.3, -.24, .045), (1.57, 0, .9)), spill((.02, -.28, .03), .1), spill((-.27, -.2, .02), .07)]
add("mumlar", *c); glow("mumlar", *f)

bones = skull((.38, -.2, .02), .5, 1.0, .5) + ribs((-.12, -.12, .02), .5, 5, 1.15) + bone((-.42, .12, .03), 1.2, .46) + bone((-.52, -.12, .03), 1.0, .42) + bone((.25, .25, .03), .2, .4) + bone((.18, .32, .07), -.6, .38, .02) + bone((-.15, -.38, .025), .1, .32, .018)
bones += [put(lathe([(.05, 0), (.12, .05), (.15, .12)], BONE, 7, .02, 8), (-.33, .28, .02), (.5, .3, 0))] + [pebble((R(-.1, .55), R(-.45, -.25), .02), .022, BONE) for _ in range(6)] # Parmak kemikleri
bones += parcel_box((.02, .42, 0), .3, (.24, .18, .1), LABEL) # Son teslimatı: hiç açılmadı.
add("kemikler", *bones)

def chunk(x, y, z, s, mat=STONE, rot=None): return put(block(s, mat, .045, 1, .035), (x, y, z), rot or (R(-.35, .35), R(-.35, .35), R(0, 3)))
add("moloz_0", chunk(0, 0, .16, (.55, .42, .34)), chunk(.38, -.12, .1, (.3, .26, .22)), *rubble(5, .1, -.2, .03, .4))
add("moloz_1", carve(put(block((.7, .5, .2), SLAB, .03, 0, .03), (0, 0, .2), (.35, .1, .3)), TABLET, (0, 0, .3), (.75, .2, 0), (-.2, .75, 0), (0, -.3, .95)), chunk(-.1, .22, .1, (.4, .3, .22)), chunk(.42, .1, .08, (.25, .2, .17)), *rubble(4, -.2, -.3, .03, .25)) # Kırık yazıt parçası
rib = lambda: [put(block((.42, .5, .3), STONE, .03, 1, .04), (0, 0, .15)), put(lathe([(.1, -.25), (.12, 0), (.1, .25)], MARBLE, 7, .01), (0, 0, .33), (1.57, 0, 0))]
add("moloz_2", *move(rib(), (0, 0, .03), (.15, .2, .4)), *move(rib(), (.52, -.2, .1), (-.2, .9, 1.4)), chunk(-.35, -.22, .09, (.26, .3, .2)), *rubble(5, .1, .3, .03, .35)) # Kemerden düşen kaburga taşları
add("moloz_3", *rubble(11, 0, 0, .05, .38), chunk(.05, .05, .12, (.36, .3, .26)), put(orb(.42, SOIL, 2, .06, 4, (1, .85, .2)), (0, 0, 0))) # Tavandan sızan toprak
add("moloz_4", chunk(-.1, .05, .17, (.5, .4, .32)), chunk(.26, .2, .1, (.3, .32, .2)), chunk(.05, -.05, .42, (.3, .26, .2)), *bone((.12, -.32, .03), .4, .4), *rubble(5, 0, -.25, .03, .4)) # Altında birinin kolu

# ================= Lahit: loncanın ilk ustası; koli göğsünde yatar.
def chest(open_=False):
    o = [put(block((2.05, 1.0, .14), STONE, .015, 1, .03), (0, 0, .07)), put(block((1.94, .9, .1), MARBLE, .008, 0, .03), (0, 0, .18))]
    w, d, z0, z1 = 1.8, .76, .22, .66; t = .11
    if open_:
        for y in (-1, 1): o.append(put(block((w, t, z1 - z0), MARBLE, .008, 0, .015), (0, y * (d - t) / 2, (z0 + z1) / 2)))
        for x in (-1, 1): o.append(put(block((t, d - t * 1.9, z1 - z0), MARBLE, .008, 0, .015), (x * (w - t) / 2, 0, (z0 + z1) / 2)))
        o.append(quad((-w / 2, -d / 2, .3), (w / 2, -d / 2, .3), (w / 2, d / 2, .3), (-w / 2, d / 2, .3), SOIL, (0, 0, 1)))
    else: o.append(put(block((w, d, z1 - z0), MARBLE, .008, 0, .015), (0, 0, (z0 + z1) / 2)))
    for x in (-1, 1):
        for y in (-1, 1): o.append(put(lathe([(.09, .22), (.065, .28), (.06, .58), (.09, .66)], MARBLE, 7, .004), (x * .87, y * .38, 0)))
    for y in (-1, 1): # Yan yüzler: iki pano, ortada mühür.
        for x, cell, wide in ((-.5, BAND, .52), (0, SEAL, .36), (.5, BAND, .52)):
            p = carve(put(block((wide, .05, .32), SLAB, .004, 0, .014), (x, y * (d / 2 + .01), .44)), cell, (x, 0, .44), (y * -(wide - .04), 0, 0), (0, 0, .3), (0, y, 0)); o.append(p)
    return o
def effigy():
    o = []; sec = [(-.62, .1, .1), (-.5, .27, .17), (-.25, .27, .19), (.05, .24, .16), (.35, .21, .14), (.62, .2, .15), (.7, .17, .2), (.76, .12, .14)]; bm = bmesh.new(); rings = []; n = 13
    for k, (x, w, h) in enumerate(sec):
        fold = .018 if 2 < k < 6 else 0
        rings.append([bm.verts.new((x, math.cos(a) * w, math.sin(a) * h + fold * math.sin(a) * (1 if i % 2 else -1))) for i, a in enumerate([math.pi * j / (n - 1) for j in range(n)])])
    for a, b in zip(rings, rings[1:]):
        for i in range(n - 1): bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    bm.faces.new(rings[0]); bm.faces.new(rings[-1]); bm.normal_update()
    for f in bm.faces:
        c = f.calc_center_median(); out = V((0, c.y, c.z)) if len(f.verts) == 4 else V((c.x, 0, 0))
        if f.normal.dot(out) < 0: f.normal_flip()
    o.append(shell(bm, MARBLE, 60)); o.append(put(block((.34, .46, .1), MARBLE, .015, 0, .035), (-.74, 0, .05)))
    head = put(orb(.1, MARBLE, 3, 0, scale=(1.2, .88, .85)), (-.68, 0, .2)); carve(head, ASLEEP, (-.68, 0, .2), (0, .17, 0), (-.23, 0, 0), (0, 0, 1)); o.append(head)
    hood = orb(.165, MARBLE, 2, .004, scale=(1.15, 1, .8)) # Başlık: tepesi sivri, yüzü açıkta bırakır.
    for v in hood.data.vertices:
        if v.co.x < -.08: v.co.x -= (-.08 - v.co.x) * .9; v.co.y *= .75
        if v.co.z > .02 and v.co.x > -.1: v.co.z = .02 + (v.co.z - .02) * .35
    o += [put(hood, (-.72, 0, .13)), tube([(V((-.5, -.13, .15)), .03), (V((-.62, -.125, .21)), .034), (V((-.76, -.09, .25)), .036), (V((-.83, 0, .25)), .036), (V((-.76, .09, .25)), .036), (V((-.62, .125, .21)), .034), (V((-.5, .13, .15)), .03)], MARBLE, 5)]
    b = parcel_box((-.18, 0, .175), 1.57, (.26, .2, .12), None)
    for p in b: p.data.materials[0] = MARBLE
    o += b
    for s in (-1, 1): o.append(put(orb(.075, MARBLE, 2, .003), (-.46, s * .23, .1))); o.append(tube([(V((-.47, s * .24, .1)), .06), (V((-.25, s * .27, .13)), .055), (V((-.13, s * .15, .25)), .045), (V((-.17, s * .06, .3)), .04)], MARBLE, 6))
    return o
lid = lambda: put(block((2.0, .95, .13), SLAB, .008, 1, .03), (0, 0, 0))
add("lahit", *chest(), carve(put(lid(), (0, 0, .725)), BAND, (0, -.47, .725), (1.9, 0, 0), (0, 0, .13), (0, -1, 0)), *move(effigy(), (.03, 0, .785)), *candle(.88, -.36, .09, .035, .79, False), spill((.8, -.4, .79), .06))
def half(a, b, turn): # Kırılan kapağın yarısı; kurye kabartması ikiye bölünmüş.
    pts = [(a, -.46), (b, -.46), (b + .06, .02), (b - .05, .46), (a, .46)] if turn else [(a, -.46), (b, -.46), (b, .46), (a - .03, .46), (a + .02, .05)]
    f = flag(pts, SLAB, .13, 0, .5, .1); return carve(f, EFFIGY, (0, 0, 0), (0, -.9, 0), (1.95, 0, 0), (0, 0, 1))
inside = skull((-.55, .02, .31), 1.5, 1.0, .9) + ribs((-.38, .0, .31), -1.57, 5, 1.0) + bone((.28, .1, .34), .05, .42) + bone((.3, -.1, .34), -.08, .42) + bone((-.05, .2, .34), .3, .3, .018)
inside += parcel_box((.02, -.02, .33), .25, (.32, .24, .17), LABEL)
add("lahit_kirik", *chest(True), *inside, put(half(-.98, .12, True), (-.18, -.62, .5), (1.02, .0, .06)), put(half(.12, .98, False), (.35, -1.05, .14), (.08, -.06, -.35)), *rubble(7, .1, -.75, .04, .35), put(orb(.2, WEB, 1, .03, 5, (1.2, .8, .05)), (.72, .22, .6), (.2, .5, 0)))

# ================= Vazolar: içinde teslim edilememiş mektupların külü.
def amphora(open_=False):
    pr = [(.13, 0), (.15, .03), (.12, .07), (.21, .2), (.27, .38), (.27, .5), (.2, .64), (.11, .72), (.1, .8), (.15, .85), (.15, .88)]
    b = lathe(pr if not open_ else pr, CLAY, 12, .006); carve(b, KEY, (0, 0, .44), (.62, 0, 0), (0, 0, .17), (0, -1, 0)); o = [b]
    for s in (-1, 1): o.append(tube([(V((s * .1, 0, .79)), .022), (V((s * .24, 0, .8)), .022), (V((s * .29, 0, .68)), .022), (V((s * .24, 0, .56)), .024)], CLAY, 5))
    return o
add("vazo_0", *amphora(), put(lathe([(.17, .87), (.16, .92), (.07, .96), (.03, .98), (.05, 1.02), (.01, 1.05)], CLAY, 10, .003)), lathe([(.112, .74), (.122, .755), (.112, .77)], CORD, 9, .002), put(block((.12, .012, .17), CARD, .004, 0, 0), (.04, -.22, .62), (-.45, .15, 0)), tube([(V((.02, -.115, .75)), .008), (V((.03, -.2, .7)), .008)], CORD, 3))
squat = lathe([(.18, 0), (.2, .03), (.33, .16), (.36, .28), (.3, .4), (.19, .46), (.18, .5), (.23, .54), (.22, .56)], CLAY, 12, .008)
carve(squat, SEAL, (0, -.3, .27), (.3, 0, 0), (0, 0, .3), (0, -1, 0))
add("vazo_1", squat, put(lathe([(.21, .555), (.2, .6), (.05, .63), (.045, .67), (.0, .68)], WAX, 9, .012, 7)), *[tube([(V((s * .3, 0, .36)), .024), (V((s * .42, 0, .34)), .024), (V((s * .41, 0, .24)), .024), (V((s * .34, 0, .2)), .024)], CLAY, 5) for s in (-1, 1)], *[put(orb(.03, WAX, 1, .005, scale=(.7, .5, 1.8)), (math.cos(a) * .21, math.sin(a) * .21, .53)) for a in (4.2, 5.1, 1.2)])
def shard(x, y, r, z=.02): return put(flag([(-r, -r * .6), (r * .8, -r), (r, r * .5), (-r * .3, r)], CLAY, .03, 0, 1, 0, .008), (x, y, z + .02), (R(-.3, .3), R(-.3, .3), R(0, 6)))
half_pot = lathe([(.13, 0), (.15, .03), (.12, .07), (.21, .2), (.27, .38), (.26, .46), (.22, .4), (.14, .24)], CLAY, 12, .008, jag=.05)
for v in half_pot.data.vertices:
    if v.co.z > .36: v.co.z += .1 * math.sin(math.atan2(v.co.y, v.co.x) * 3)
add("vazo_kirik", carve(half_pot, KEY, (0, 0, .36), (.6, 0, 0), (0, 0, .15), (0, -1, 0)), put(orb(.3, SOIL, 2, .04, 5, (1.2, .8, .22)), (.22, -.24, 0)), shard(.4, -.32, .12, .05), shard(.12, -.45, .1), shard(-.3, -.22, .09), shard(.45, .05, .11), shard(-.2, .3, .08), put(lathe([(.1, 0), (.15, .05), (.15, .08)], CLAY, 9, .004), (.52, -.12, .1), (1.3, .3, .4)), *[put(block((.15, .1, .008), CARD, .006, 0, 0), (x, y, .085), (R(-.3, .3), R(-.3, .3), R(0, 3))) for x, y in ((.2, -.2), (.33, -.14))])

# ================= Kafatası rafı: yerleri kalmayan kuryeler. Ortadaki boş yer, sıradakini bekler.
shelf = [put(block((1.5, .62, .16), STONE, .02, 0), (0, 0, .07)), put(block((1.42, .2, .85), STONE, .025, 1), (0, .22, .5)), put(block((1.5, .3, .13), MARBLE, .015, 0), (.0, .17, .98), (0, .02, 0)), put(block((1.36, .4, .1), MARBLE, .01, 0), (0, .02, .52))]
for x in (-.68, .68): shelf.append(put(block((.16, .5, .42), STONE, .02, 0), (x, .0, .32)))
carve(shelf[3], BAND, (0, -.18, .52), (1.3, 0, 0), (0, 0, .09), (0, -1, 0))
for x, t in ((-.45, .2), (-.14, -.15), (.17, .1), (.47, -.3)): shelf += skull((x, -.08, .15), t, .95, .15)
for x, t in ((-.5, -.2), (-.2, .15), (.42, .25)): shelf += skull((x, -.02, .57), t, 1.0, .25)
shelf += skull((-.3, .16, 1.045), .3, .95, .3, False) + skull((.36, .17, 1.045), -.4, .9, .3) + candle(.12, -.05, .12, .045, .57, False) + candle(.02, .16, .09, .05, 1.045, False) + [spill((.1, .1, 1.04), .1), tube([(V((.14, -.15, .57)), .02), (V((.14, -.2, .5)), .022), (V((.13, -.195, .38)), .016)], WAX, 4)]
shelf += skull((.62, -.42, 0), -.9, .95, .6) + bone((-.1, -.42, .03), .15, .42) + bone((-.35, -.38, .03), -.5, .36, .02)
add("kafatasi_yigini", *shelf)

# ================= Kitabe: teslim edilemeyenlerin listesi. Son satır boş.
bm = bmesh.new(); outline = [(-.42, 0), (.42, 0), (.42, 1.02), (.3, 1.2), (.05, 1.27), (-.08, 1.14), (-.2, 1.24), (-.42, 1.05)]
fc = bm.faces.new([bm.verts.new((x, -.08, z)) for x, z in outline]); g = bmesh.ops.extrude_face_region(bm, geom=[fc])
for v in [e for e in g["geom"] if isinstance(e, bmesh.types.BMVert)]: v.co.y += .16
tab = carve(make(bm, SLAB, .012, 3, sharp=35, bevel=.03), TABLET, (0, 0, .56), (.76, 0, 0), (0, 0, 1.05), (0, -1, 0))
add("kitabe", put(tab, (0, -.1, .12), (-.34, .05, .06)), chunk(-.12, .38, .3, (.62, .4, .6), STONE, (.05, .1, .2)), chunk(.3, .36, .16, (.4, .36, .34)), put(block((1.05, .42, .16), STONE, .02, 0), (0, -.12, .06), (0, 0, .05)), *candle(-.42, -.26, .15, .045, .13, False), *candle(-.31, -.3, .08, .04, .13, False), spill((-.36, -.36, .03), .1), *parcel_box((.4, -.42, 0), -.4, (.26, .2, .1), LABEL), *rubble(4, .1, -.45, .02, .3))

# ================= Zincir: kapı direğinden kalan; ucu koparılmış, kişi kaçmış.
add("zincir", put(block((.6, .6, .2), STONE, .025, 0), (0, 0, .08)), put(block((.34, .34, 1.1), STONE, .02, 2, .04, taper=.1), (0, 0, .7), (.02, -.04, .1)), put(block((.3, .28, .25), STONE, .06, 1, .03), (-.02, .02, 1.28), (.2, .25, .3)), put(block((.4, .4, .07), RUST, .004, 0, .01), (0, 0, 1.0), (.02, -.04, .1)),
    tube([(V((.15, 0, 1.0)), .035), (V((.42, -.02, 1.05)), .03), (V((.56, -.02, 1.02)), .028), (V((.58, -.02, .93)), .02)], RUST, 5), *chain([(.58, -.02, .92), (.58, -.03, .2), (.5, -.2, .04), (.2, -.42, .03), (-.12, -.46, .03)], RUST, .15, .019), *shackle((-.26, -.45, .035), .4, .1), link((-.46, -.32, .03), (1, .4, 0), (-.4, 1, 0), .15, .09, .019, RUST, 6), *rubble(4, -.3, .2, .03, .25))

# ================= Örümcek ağı: iki kırık taş arasında; sarılmış bir mektup asılı.
def web():
    o = [put(block((.42, .5, 1.3), STONE, .04, 2, .04, taper=.25), (-.82, 0, .62), (.05, .08, .2)), put(block((.45, .45, .95), STONE, .05, 2, .04, taper=.2), (.85, .02, .45), (-.06, -.1, .5)), chunk(.62, -.3, .1, (.3, .26, .22)), *rubble(5, -.6, -.35, .03, .25)]
    c = V((.0, -.03, .66)); ends = [(-.68, 1.18), (-.68, .8), (-.66, .4), (-.55, .1), (0, .03), (.55, .12), (.68, .45), (.72, .86), (.25, 1.02), (-.25, 1.12)]
    spokes = [V((x, -.03 - .05 * (z < .2), z)) for x, z in ends]; 
    def thread(pts, r=.009):
        t = tube([(p, r) for p in pts], WEB, 3); code = _pool.setdefault(("ip", len(pts), 0), len(_pool) + 1); t.data.attributes.new("pay", 'INT', 'FACE').data.foreach_set("value", [code] * len(t.data.polygons)); COUNT[code] = len(t.data.polygons); return t
    o += [thread([c, s]) for s in spokes] + [thread([spokes[0], V((-.25, -.03, 1.1)), V((.25, -.03, 1.0)), spokes[7]], .012)]
    for k, t in enumerate((.2, .36, .53, .7, .86)):
        for a, b in zip(spokes, spokes[1:] + spokes[:1]):
            if (k, a) in ((4, spokes[4]), (3, spokes[5]), (4, spokes[5]), (4, spokes[8])): continue # Yırtık
            p, q = c.lerp(a, t), c.lerp(b, t); o.append(thread([p, (p + q) / 2 + (c - (p + q) / 2) * .13, q], .007))
    o += [put(orb(.085, WEB, 2, .012, 9, (.8, .7, 1.5)), (.27, -.05, .52), (0, .25, 0)), put(block((.17, .012, .12), CARD, .003, 0, 0), (-.27, -.045, .8), (0, .35, 0)), put(orb(.035, IRON, 1, 0, scale=(1, .7, 1.2)), (.05, -.07, .9))]
    for s in (-1, 1):
        for k in range(4): a = .5 + k * .55; q = V((.05, -.07, .9)); o.append(tube([(q, .008), (q + V((s * math.sin(a) * .07, -.03, math.cos(a) * .07 + .02)), .008), (q + V((s * math.sin(a) * .12, .01, math.cos(a) * .12)), .005)], IRON, 3))
    return o
add("orumcek", *web())

# ================= Kaburga kemeri: tonozdan kalan yuvarlak kemer, kilit taşı düşmüş.
def arch():
    o = []
    for s in (-1, 1):
        o += [put(block((1.25, 1.2, .3), STONE, .02, 0), (s * 2.4, 0, .14)), put(block((1.05, 1.0, .2), MARBLE, .015, 0), (s * 2.4, 0, .38))]
        z = .46
        while z < 2.1: h = R(.38, .5); o.append(put(block((R(.76, .86), R(.72, .82), h * .97), STONE, .025, 1, .04), (s * 2.4 + R(-.03, .03), R(-.03, .03), z + h / 2), (0, 0, R(-.06, .06)))); z += h
        o.append(put(lathe([(.13, .5), (.12, .6), (.12, z - .1), (.16, z)], MARBLE, 7, .01), (s * 1.95, 0, 0)))
        top = put(block((1.05, 1.0, .2), MARBLE, .015, 0), (s * 2.4, 0, z + .08)); o.append(carve(top, BAND, (s * 2.4, 0, z + .08), (1.0, 0, 0), (0, 0, .18), (0, -1, 0)))
        n = 11
        for k in range(8 if s < 0 else 4):
            a = (k + .5) / n * math.pi / 2 * 1.02; r = 2.38; x, zz = s * r * math.cos(a), z + .2 + r * math.sin(a)
            o.append(put(block((.62 + (.1 if k % 2 else 0), .66, r * math.pi / 2 / n * .98), STONE, .03, 0, .04), (x, R(-.03, .03), zz), (0, -s * a + R(-.03, .03), 0)))
            o.append(put(lathe([(.11, -.17), (.125, 0), (.11, .17)], MARBLE, 6, .008), (x * .86, 0, z + .2 + (zz - z - .2) * .86), (0, -s * a, 0)))
        for k in range(3): o.append(put(block((R(.45, .6), .5, R(.3, .4)), STONE, .04, 0, .04), (s * (2.75 + k * .02), 0, z + .35 + k * .33), (0, R(-.1, .1), R(-.2, .2)))) # Yıkılan tonozun omuzu
    for x, y, l, w in ((-1.5, .1, 1.1, .03), (-1.15, -.12, .75, .022), (-.75, .05, 1.0, .026)): o.append(branch((x, y, 4.0 + (x + 1.5) * .35), (R(-.1, .1), R(-.1, .1), -1), l, w, WOOD, 6, .22, .15)[0]) # Mezarlıktan inen kökler
    o += chain([(-1.9, -.2, 3.6), (-1.9, -.22, 2.75)], RUST, .16, .02) + [link((-1.9, -.22, 2.62), (0, 0, 1), (1, 0, 0), .24, .24, .024, RUST, 9)]
    return o
add("kemer", *arch())

# ================= Aletler: mezarcı kürek işini, paketçi kolisini yarım bırakıp kaçmış.
def tools():
    o = [put(orb(.42, SOIL, 2, .06, 4, (1, .8, .42)), (-.4, .1, 0)), *rubble(4, -.3, -.2, .04, .3)]
    shovel = [tube([(V((0, 0, .32)), .024), (V((.01, 0, .8)), .022), (V((0, 0, 1.25)), .024)], WOOD, 6), put(block((.2, .04, .045), WOOD, .003, 0, .008), (0, 0, 1.27))]
    bl = lathe([(.02, 0), (.09, .1), (.115, .28), (.09, .36), (.03, .38)], RUST, 8, .004)
    for v in bl.data.vertices: v.co.y *= .22; v.co.y += v.co.x ** 2 * 2
    o += move(shovel + [bl], (-.42, .06, .12), (.28, .2, .5))
    o += [tube([(V((-.35, -.52, .035)), .025), (V((.1, -.46, .035)), .023), (V((.52, -.4, .05)), .027)], WOOD, 6), tube([(V((.4, -.72, .02)), .008), (V((.47, -.58, .055)), .03), (V((.53, -.4, .07)), .042), (V((.55, -.22, .055)), .03), (V((.52, -.08, .02)), .012)], RUST, 5)]
    x, y, z = .4, .32, .26 # Açık koli: kapakları kalkık, içinde saman ve mektup.
    box = [put(block((x, .015, z), CARD, .003, 0, 0), (0, s * y / 2, z / 2)) for s in (-1, 1)] + [put(block((.015, y, z), CARD, .003, 0, 0), (s * x / 2, 0, z / 2)) for s in (-1, 1)] + [quad((-x / 2, -y / 2, .17), (x / 2, -y / 2, .17), (x / 2, y / 2, .17), (-x / 2, y / 2, .17), CORD, (0, 0, 1))]
    box += [put(block((x, .17, .014), CARD, .003, 0, 0), (0, s * (y / 2 + .07), z + .035), (s * .45, 0, 0)) for s in (-1, 1)] + [put(block((.16, y, .014), CARD, .003, 0, 0), (s * (x / 2 + .06), 0, z + .04), (0, s * -.6, 0)) for s in (-1, 1)]
    box += [put(lathe([(.03, 0), (.06, .05), (.055, .1), (.025, .14), (.035, .17)], CLAY, 8, .002), (.05, .02, .16), (.25, .2, 0)), put(block((.13, .09, .012), CARD, .003, 0, 0), (-.1, -.05, .185), (.2, .1, .5))]; o += move(box, (.45, .22, 0), (0, 0, -.35))
    o.append(carve(put(block((.2, .14, .008), CARD, .003, 0, 0), (.1, -.12, .02), (0, 0, .4)), LABEL, (.1, -.12, .02), (.18, .08, 0), (-.05, .12, 0), (0, 0, 1)))
    o += [put(lathe([(.07, 0), (.07, .015), (.045, .02), (.05, .06), (.045, .1), (.07, .105), (.07, .12)], CORD, 8, 0), (.02, .42, 0)), tube([(V((.07, .4, .06)), .009), (V((.14, .3, .012)), .009), (V((.2, .4, .012)), .009), (V((.27, .3, .012)), .009), (V((.3, .1, .012)), .009)], CORD, 4)]
    lamp = [lathe([(.09, 0), (.09, .03), (.06, .05)], RUST, 7, 0), put(lathe([(.09, 0), (.05, .06), (.015, .09)], RUST, 7, 0), (0, 0, .22))] + [tube([(V((math.cos(a) * .07, math.sin(a) * .07, .03)), .009), (V((math.cos(a) * .07, math.sin(a) * .07, .23)), .009)], RUST, 3) for a in (0, 1.57, 3.14, 4.71)] + [link((0, 0, .34), (0, 0, 1), (1, 0, 0), .1, .1, .008, RUST, 7)]
    return o + move(lamp, (-.02, -.72, .09), (1.5, 0, .7)) # Devrilmiş fener: yağı bitmiş
add("aletler", *tools())

# ================= Hiç görünmeyen yüzler (taşın taşa bakan yanı) atılır: üçgen de doku da boşa gitmez.
from mathutils.bvhtree import BVHTree
WAYS = [V((math.cos(k * 2.4) * math.sqrt(1 - h * h), math.sin(k * 2.4) * math.sqrt(1 - h * h), h)) for k, h in enumerate([-.15 + 1.13 * (k + .5) / 40 for k in range(40)])]
def openness(tree, p, n):
    seen = [w for w in WAYS if w.dot(n) > .02]
    return sum(tree.ray_cast(p + n * .004, w, 9)[0] is None for w in seen) / 40 if seen else 0
SKY = {}
def cull(o):
    bm = bmesh.new(); bm.from_mesh(o.data); tree = BVHTree.FromBMesh(bm); pay = bm.faces.layers.int.get("pay"); dead = []; sky = []
    for f in bm.faces:
        c = f.calc_center_median(); v = [openness(tree, c.lerp(q.co, t), f.normal) for q, t in [(f.verts[0], 0)] + [(q, t) for q in f.verts for t in (.45, .9)]]
        if max(v) == 0 and not (pay and f[pay]) and not (o.name.startswith("zemin") and f.normal.z > .9): dead.append(f)
        else: sky.append(sum(v) / len(v))
    n = len(dead); bmesh.ops.delete(bm, geom=dead, context='FACES'); bm.to_mesh(o.data); bm.free(); SKY[o] = sky; return n
print("atılan yüz:", sum(cull(o) for o in parts.values()))

# ================= Pişirme: görünmeyen yüzlere az, küçük süslere çok doku düşer.
def bake_weighted(objects, name, size, samples):
    scene = bpy.context.scene
    for o in scene.objects: o.select_set(o in objects)
    bpy.context.view_layer.objects.active = objects[0]
    first, copies, runs = {}, [], {} # Paylaşılan parçalar: ilk örnek pişer, ötekiler onun dokusunu alır.
    for o in objects:
        me = o.data
        if not me.uv_layers: me.uv_layers.new(name="UVMap")
        for a, k in (("acik", 'BOOLEAN'), ("pay", 'INT')):
            if a not in me.attributes: me.attributes.new(a, k, 'FACE')
        pay, i, P = me.attributes["pay"].data, 0, me.polygons
        while i < len(P):
            code = pay[i].value
            if not code: i += 1; continue
            n = COUNT[code]; runs.setdefault(code, []).append((sum(SKY[o][i:i + n]), len(runs), o, i, n)); i += n
    for code, r in runs.items(): # En açıkta duran örnek pişer.
        best = max(r, key=lambda e: e[0]); first[code] = best[2:]; copies += [(e[2], e[3], code) for e in r if e is not best]
    dup = {o: set() for o in objects}
    for o, i, code in copies: dup[o].update(range(i, i + first[code][2]))
    def pick(test):
        for o in objects:
            done = o.data.attributes["acik"].data; o.data.polygons.foreach_set("select", [test(o, p.index, done[p.index].value) for p in o.data.polygons]); o.data.edges.foreach_set("select", [False] * len(o.data.edges)); o.data.vertices.foreach_set("select", [False] * len(o.data.vertices)); o.data.update()
        bpy.context.tool_settings.mesh_select_mode = (False, False, True); bpy.ops.object.mode_set(mode='EDIT')
    pick(lambda o, i, done: not done)
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.0); bpy.ops.object.mode_set(mode='OBJECT')
    pick(lambda o, i, done: i not in dup[o])
    bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
    islands = 0
    for o in objects:
        me = o.data; uv = me.uv_layers[0].data; tile = o.name.startswith("zemin"); far = .75 if o.name == "kemer" else 1.0
        for isle in mesh_linked_uv_islands(me):
            if isle[0] in dup[o]: continue
            islands += 1
            area = sum(me.polygons[i].area for i in isle) or 1; nz = sum(me.polygons[i].normal.z * me.polygons[i].area for i in isle) / area
            mat = me.materials[me.polygons[isle[0]].material_index].name; w = FINE.get(mat, 1.0) * far
            if tile: w *= 1.0 if nz > .3 or mat != "harc" else .7
            elif nz < -.5: w *= .4
            loops = [l for i in isle for l in me.polygons[i].loop_indices]; c = sum((uv[l].uv for l in loops), V((0, 0))) / len(loops)
            for l in loops: uv[l].uv = c + (uv[l].uv - c) * w
    pick(lambda o, i, done: i not in dup[o])
    bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(margin=3.0 / size, margin_method='FRACTION', rotate=True); bpy.ops.object.mode_set(mode='OBJECT')
    print("ada:", islands, "paylaşan:", len(copies))
    for o in objects:
        uv = o.data.uv_layers[0].data
        for i in dup[o]:
            for l in o.data.polygons[i].loop_indices: uv[l].uv = (-3, -3)
    scene.render.engine = 'CYCLES'; scene.cycles.use_denoising = False; scene.render.bake.margin = 4
    twins = [] # Hepsi tek nesnede pişer (hızlı); gölgeleri karışmasın diye aralıklı dizilir.
    for n, o in enumerate(objects):
        t = o.copy(); t.data = o.data.copy(); scene.collection.objects.link(t); t.data.transform(Matrix.Translation((n % 7 * 14, n // 7 * 14, 0))); twins.append(t)
    big = join(twins, "hepsi")
    for o in scene.objects: o.select_set(o == big)
    bpy.context.view_layer.objects.active = big
    for kind, bake_type in (("renk", 'EMIT'), ("kabartma", 'NORMAL')):
        img = bpy.data.images.new(f"{name}_{kind}", size, size, alpha=False)
        if kind == "kabartma": img.colorspace_settings.name = 'Non-Color'
        for m in sanat._mats.values():
            nt = m.node_tree; t = nt.nodes.get("hedef") or nt.nodes.new("ShaderNodeTexImage"); t.name = "hedef"; t.image = img; nt.nodes.active = t
            nt.links.new(nt.nodes[m[kind]].outputs[0], nt.nodes[m["cikis"]].inputs[0])
        scene.cycles.samples = samples if kind == "renk" else 4
        bpy.ops.object.bake(type=bake_type)
        img.filepath_raw = str(ROOT / f"assets/textures/{name}_{kind}.{'jpg' if kind == 'renk' else 'png'}"); img.file_format = 'JPEG' if kind == "renk" else 'PNG'
        scene.render.image_settings.quality = 92; img.save()
    bpy.data.objects.remove(big)
    for o, i, code in copies:
        src, j, n = first[code]; a, b = o.data, src.data
        for k in range(n):
            for l, m in zip(a.polygons[i + k].loop_indices, b.polygons[j + k].loop_indices): a.uv_layers[0].data[l].uv = b.uv_layers[0].data[m].uv
    plain = bpy.data.materials.new("boya")
    for o in objects: o.data.materials.clear(); o.data.materials.append(plain)
bake_weighted(list(parts.values()), "zindan", 2048, 3 if FAST else 8)
for name, l in lights.items(): parts[name] = join([parts[name], l], name)

# ================= Uzak silüetler: çökmüş dev tonozun kaburgaları. Dokuda yer tutmaz, bir taşın içini paylaşır.
ref = max((p for p in parts["zemin_3"].data.polygons if p.normal.z > .9 and p.center.z > -.1), key=lambda p: p.area)
uvs = [parts["zemin_3"].data.uv_layers[0].data[l].uv.copy() for l in ref.loop_indices]; spot = sum(uvs, V((0, 0))) / 3
def far(name, o):
    t = join(o, name); t.data.materials.clear(); t.data.materials.append(bpy.data.materials["boya"])
    while t.data.uv_layers: t.data.uv_layers.remove(t.data.uv_layers[0])
    uv = t.data.uv_layers.new(name="UVMap")
    for d, l in zip(uv.data, t.data.loops): p = t.data.vertices[l.vertex_index].co; setattr(d, "uv", spot + V((math.sin(p.x * .7 + p.y), math.sin(p.z * .55 + p.y))) * .006)
    parts[name] = t
def great_rib(x, y, z, r, a0, a1, n, w, turn, side=1): # Dev kaburga: iri taşlardan yay.
    o = []
    for k in range(n):
        a = a0 + (a1 - a0) * (k + .5) / n; s = 1 - .35 * k / n
        o.append(put(block((w * s * (1.15 if k % 3 == 0 else 1), w * .9 * s, r * abs(a1 - a0) / n * 1.02), STONE, .12, 0, .1), (side * (r - r * math.cos(a)), 0, r * math.sin(a)), (0, side * a, R(-.05, .05))))
    return move(o, (x, y, z), (0, 0, turn))
def pier(w, h, steps): return [put(block((w * (1 - k * .16), w * (1 - k * .16), h / steps * 1.02), STONE, .14, 1, .12, .8), (R(-.1, .1), 0, h * (k + .5) / steps), (0, 0, R(-.05, .05))) for k in range(steps)]
far("kule_0", pier(3.0, 9.5, 3) + great_rib(0, 0, 9, 10, 0, 1.25, 8, 1.7, 0) + great_rib(0, 0, 9, 8, 0, .8, 5, 1.4, 2.3) + great_rib(0, 0, 9, 7, 0, .5, 3, 1.4, 4.2)) # Yarım tonoz
far("kule_1", pier(2.3, 20, 5) + [put(lathe([(1.0, 0), (.7, 1.5), (.1, 4.5)], STONE, 5, .15, jag=.5), (0, 0, 19.6))] + great_rib(-6.5, 0, 6, 9, 0, .95, 7, 1.1, 0) + [put(block((1.5, 1.4, 7), STONE, .12, 1, .1, taper=.1), (-6.4, 0, 3))]) # Payanda
far("kule_2", [x for k, h in enumerate((.95, 1.2, .55, .8, .35)) for x in great_rib(math.cos(k * 1.257) * 5.4, math.sin(k * 1.257) * 5.4, 0, 8.5, 0, h, 6, 1.5, k * 1.257 + math.pi)] + [put(lathe([(6.0, 0), (5.9, 1.2), (5.5, 1.4)], STONE, 10, .3, jag=.7), (0, 0, 0))]) # Kubbe iskeleti
for o in parts.values():
    for a in ("oyma", "yon", "kayma", "acik", "pay"):
        if a in o.data.attributes: o.data.attributes.remove(o.data.attributes[a])
export(list(parts.values()), "assets/models/MDL_030.glb", 45000)
