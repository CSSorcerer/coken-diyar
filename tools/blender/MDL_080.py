"""MDL_080 Buz Madeni takımı: loncanın gök buzunu çıkardığı ocak. Tek atlas (maden_renk, maden_kabartma).
Hikâye: gök buzu adaları havada tutar. Lonca en büyük bloğu yerinden sökünce ocak TEK BİR ANDA dondu: kazma havada,
çay bardakta, sallanan lamba yarı yolda kaldı. Fenerlerin yağı donmaz; o günden beri kimsenin söndürmediği ışıklar yanar.
Buz saydam değildir: içindekiler (işçi, kazma, kuş, mektup) gerçek modelden çizilip boyaya işlenir (bkz. RESİM).
Yardımcı biçimler ve oyma harfler MDL_030'un baş bölümündendir (tek kaynak orada)."""
import sys, pathlib, tempfile
HERE = pathlib.Path(__file__).parent
sys.path.insert(0, str(HERE))
_k30 = (HERE / "MDL_030.py").read_text()
exec(compile(_k30.split("# ================= Zemin:")[0], "MDL_030.py", "exec"), globals())
from PIL import Image, ImageDraw, ImageFilter, ImageChops
random.seed(80); noise.seed_set(80)
sanat._mats.clear() # Zindan boyaları bu takımda yok.

# ================= Boya: buz, kar, kırağı, donmuş resim, lamba ışığı
RES = 512
pics = Image.new("RGBA", (RES * 4, RES * 4), (0, 0, 0, 0))
PICS = bpy.data.images.new("resim", RES * 4, RES * 4, alpha=True)
def ek(m, buz=0.0, kar=0.0, kirag=0.0, resim=False):
    """buz: derinlik, iç çatlak, kabarcık. kar: üste bakan yüzde birikir. kirag: kenarda ve yanda beyaz toz."""
    nt = m.node_tree; N, L = nt.nodes.new, nt.links.new
    def node(kind, op=None, **ins):
        n = N(kind)
        if op: n.operation = op
        for k, v in ins.items():
            s = n.inputs[int(k[1:])]
            if isinstance(v, bpy.types.NodeSocket): L(v, s)
            else: s.default_value = v
        return n
    M = lambda op, a, b=0.0, clamp=False: (lambda n: (setattr(n, "use_clamp", clamp), n.outputs[0])[1])(node("ShaderNodeMath", op, i0=a, i1=b))
    def smooth(x, a, b, lo=0.0, hi=1.0):
        n = node("ShaderNodeMapRange", i0=x, i1=a, i2=b, i3=lo, i4=hi); n.interpolation_type = 'SMOOTHSTEP'; return n.outputs[0]
    def mix(fac, a, b, blend="MIX"):
        n = N("ShaderNodeMix"); n.data_type = "RGBA"; n.blend_type = blend; n.clamp_factor = True
        for s, v in ((n.inputs[0], fac), (n.inputs[6], a), (n.inputs[7], b)):
            if isinstance(v, bpy.types.NodeSocket): L(v, s)
            else: s.default_value = v
        return n.outputs[2]
    def attr(name): n = N("ShaderNodeAttribute"); n.attribute_name = name; return n.outputs["Vector"]
    emit = nt.nodes[m["renk"]]; bsdf = nt.nodes[m["kabartma"]]; bump = bsdf.inputs["Normal"].links[0].from_node
    color, height = emit.inputs["Color"].links[0].from_socket, bump.inputs["Height"].links[0].from_socket
    geo = N("ShaderNodeNewGeometry"); P, Nor = geo.outputs["Position"], geo.outputs["Normal"]
    pos = node("ShaderNodeVectorMath", "ADD", i0=P, i1=attr("kayma")).outputs[0]
    ns = node("ShaderNodeSeparateXYZ", i0=Nor); up = ns.outputs[2]
    noi = lambda s, stretch=(1, 1, 1), detail=3.0: node("ShaderNodeTexNoise", i0=node("ShaderNodeVectorMath", "MULTIPLY", i0=pos, i1=V(stretch)).outputs[0], i2=s, i3=detail).outputs[0]
    ao = next(n for n in nt.nodes if n.type == 'AMBIENT_OCCLUSION').outputs[1]
    def vor(s, feature, stretch=(1, 1, 1), warp=0.0):
        p = node("ShaderNodeVectorMath", "MULTIPLY", i0=pos, i1=V(stretch)).outputs[0]
        if warp: p = node("ShaderNodeVectorMath", "ADD", i0=p, i1=node("ShaderNodeVectorMath", "MULTIPLY", i0=node("ShaderNodeTexNoise", i0=pos, i2=2.2).outputs[1], i1=V((warp,) * 3)).outputs[0]).outputs[0]
        n = N("ShaderNodeTexVoronoi"); n.feature = feature; L(p, n.inputs["Vector"]); n.inputs["Scale"].default_value = s; return n
    calm = 1.0
    if resim:
        s = node("ShaderNodeSeparateXYZ", i0=attr("resim")); cell = M("FLOOR", M("ADD", s.outputs[2], .5))
        on = M("MULTIPLY", M("GREATER_THAN", s.outputs[2], -.5), smooth(node("ShaderNodeVectorMath", "DOT_PRODUCT", i0=Nor, i1=attr("resim_yon")).outputs["Value"], .3, .6))
        inside = M("MULTIPLY", M("LESS_THAN", M("ABSOLUTE", M("SUBTRACT", s.outputs[0], .5)), .496), M("LESS_THAN", M("ABSOLUTE", M("SUBTRACT", s.outputs[1], .5)), .496)); on = M("MULTIPLY", on, inside)
        u = M("MULTIPLY", M("ADD", s.outputs[0], M("FLOORED_MODULO", cell, 4.0)), .25); v = M("MULTIPLY", M("ADD", s.outputs[1], M("FLOOR", M("DIVIDE", cell, 4.0))), .25)
        t = N("ShaderNodeTexImage"); t.image = PICS; L(node("ShaderNodeCombineXYZ", i0=u, i1=v).outputs[0], t.inputs[0]); pic_a = M("MULTIPLY", t.outputs[1], on)
        calm = M("SUBTRACT", 1.0, M("MULTIPLY", pic_a, .85)) # Resmin önü berrak kalır
    if buz:
        deep = noi(.75, detail=2.0) # Derinlik: yer yer dipsiz lacivert
        color = mix(M("MULTIPLY", smooth(deep, .46, .62), .82 * buz), color, (.003, .016, .062, 1))
        color = mix(M("MULTIPLY", smooth(deep, .47, .33), .5 * buz), color, (.025, .13, .22, 1))
        veil = vor(.8, "DISTANCE_TO_EDGE", warp=.8).outputs[0] # Derindeki yumuşak kırık perdeleri
        color = mix(M("MULTIPLY", M("MULTIPLY", smooth(veil, .16, .0), smooth(noi(1.4), .42, .6)), .5 * buz), color, (.05, .20, .30, 1))
        for s, w, g in ((1.7, .013, .62), (3.9, .016, .22)): # Yüzeye yakın ince beyaz çatlak
            e = vor(s, "DISTANCE_TO_EDGE", warp=.35).outputs[0]; line = M("MULTIPLY", smooth(e, w, .002), smooth(noi(s * .8, detail=2.0), .47, .58))
            color = mix(M("MULTIPLY", M("MULTIPLY", line, calm), g * buz), color, (.30, .56, .68, 1)); height = M("SUBTRACT", height, M("MULTIPLY", line, .5))
        b = vor(15.0, "F1", (1, 1, .55)); pick = node("ShaderNodeSeparateColor", i0=b.outputs[1]).outputs[0] # Donmuş hava kabarcıkları
        r = M("MULTIPLY", smooth(pick, .55, 1.0), M("MULTIPLY", smooth(noi(1.1, detail=2.0), .5, .62), .34)); d = b.outputs[0]
        ring = M("MULTIPLY", M("LESS_THAN", d, r), smooth(M("DIVIDE", d, M("ADD", r, .001)), .2, .95, .3, 1.0)); color = mix(M("MULTIPLY", M("MULTIPLY", ring, calm), .6 * buz), color, (.22, .44, .56, 1))
        side = smooth(ns.outputs[0], -.9, .9) # Yontulmuş yüzler farklı ton
        color = mix(M("MULTIPLY", side, .3 * buz), color, (.75, 1.35, 1.6, 1), "MULTIPLY")
    if resim:
        color = mix(pic_a, color, t.outputs[0])
        color = mix(M("MULTIPLY", smooth(vor(1.7, "DISTANCE_TO_EDGE", warp=.35).outputs[0], .010, .001), .22 * buz), color, (.4, .7, .85, 1)) # Çatlak resmin önünden geçer
    if kirag:
        f = M("MULTIPLY", smooth(noi(2.4, detail=5.0), .47, .66), smooth(noi(30.0, detail=2.0), .36, .62)); f = M("MULTIPLY", f, smooth(up, -.7, .5, .35, 1.0))
        color = mix(M("MULTIPLY", f, kirag), color, (.40, .56, .70, 1))
    if kar:
        lim = .74 - .56 * kar; n = M("ADD", noi(1.25, detail=6.0), M("MULTIPLY", smooth(ao, .95, .3), .2)) # Rüzgâr karı oyuklara süpürür
        area = M("MULTIPLY", smooth(M("ADD", n, M("MULTIPLY", up, .05)), lim, lim + .13), smooth(M("ADD", up, M("MULTIPLY", M("SUBTRACT", noi(9.0), .5), .5)), .42, .74)); area = M("MULTIPLY", area, calm)
        snow = mix(smooth(noi(3.4, detail=6.0), .36, .62), (.055, .095, .18, 1), (.17, .245, .345, 1)); snow = mix(M("MULTIPLY", smooth(vor(26.0, "F1").outputs[0], .13, .05), .35), snow, (.34, .45, .56, 1))
        snow = mix(1.0, snow, mix(smooth(ao, .25, .95), (.22, .28, .48, 1), (1, 1, 1, 1)), "MULTIPLY")
        lip = M("MULTIPLY", smooth(area, .0, .3), smooth(area, .75, .4)); color = mix(M("MULTIPLY", lip, .5), color, (.03, .07, .16, 1))
        color = mix(area, color, snow); height = M("ADD", height, M("MULTIPLY", area, .8))
    # Lambanın ve gök buzunun ışığı boyaya işlenir: nur_yer = ışığın yeri, nur_guc = (soğuk, sıcak)
    for at, k, tint in (("nur_soguk", 0, (.10, .62, 1.0, 1)), ("nur_sicak", 1, (1.0, .43, .10, 1))):
        to = node("ShaderNodeVectorMath", "SUBTRACT", i0=attr(at), i1=P).outputs[0]; dist = node("ShaderNodeVectorMath", "LENGTH", i0=to).outputs["Value"]
        lam = node("ShaderNodeVectorMath", "DOT_PRODUCT", i0=node("ShaderNodeVectorMath", "NORMALIZE", i0=to).outputs[0], i1=Nor).outputs["Value"]
        g = M("MULTIPLY", M("DIVIDE", M("ADD", M("MULTIPLY", lam, .7, True), .3), M("ADD", .22, M("MULTIPLY", M("MULTIPLY", dist, dist), 3.0))), node("ShaderNodeSeparateXYZ", i0=attr("nur_guc")).outputs[k])
        gain = node("ShaderNodeVectorMath", "SCALE", i0=V(tint[:3])); L(g, gain.inputs[3])
        lit = mix(1.0, mix(.12, color, (.5, .5, .5, 1)), gain.outputs[0], "MULTIPLY"); color = node("ShaderNodeVectorMath", "ADD", i0=color, i1=lit).outputs[0]
    L(color, emit.inputs["Color"]); L(height, bump.inputs["Height"]); return m

def _buz(ad): return ek(crypt(ad, "04122a", "0c3258", "3c7ca0", edge=.9, bump=.3, scale=.7), buz=1.0, kar=.08, resim=True)
ICE, SHOW = _buz("buz"), _buz("buz_resim") # SHOW: içinde bir şey görünen buz; dokusu daha ince
FROZE = ek(crypt("buz_acik", "1c527e", "4a96ba", "9cd2e4", edge=.95, bump=.3, scale=1.2), buz=.45, kar=.2)
ROCK = ek(crypt("kaya", "10141f", "363f54", "7e8ca2", crack=.8, stain="26405c", edge=.65, bump=.6, vary=.22, engrave=True), kar=.27, kirag=.25)
FLOOR = ek(crypt("zemin", "121724", "3a4458", "8592a8", crack=.9, stain="26405c", edge=.55, bump=.55, vary=.22), kar=.27, kirag=.22)
SNOW = ek(crypt("kar", "2a3f60", "566f90", "8298ae", edge=.3, bump=.35, scale=.8), kar=.62, resim=True)
DIP = ek(crypt("dip", "060a14", "141d30", "33486a", scale=1.4, bump=.7, edge=.35), kirag=.3)
_wood = dict(scale=1.6, bump=.7, edge=.65)
TX, TY, TZ = [ek(crypt("direk" + n, "0d0a0c", "2f2624", "6e5c50", stroke=s, stain="1c2434", **_wood), kar=.2, kirag=.22) for n, s in (("x", (.25, 1.7, 1.7)), ("y", (1.7, .25, 1.7)), ("z", (1.7, 1.7, .25)))]
PX, PY, PZ = [ek(crypt("tahta" + n, "1c1514", "52433a", "927c68", stroke=s, engrave=True, vary=.25, **_wood), kar=.16, kirag=.24) for n, s in (("x", (.25, 1.7, 1.7)), ("y", (1.7, .25, 1.7)), ("z", (1.7, 1.7, .25)))]
IRON = ek(crypt("demir", "0b0d13", "272c36", "6c7480", scale=2.0, stain="a0522a", edge=.95), kar=.2, kirag=.3)
RUST = ek(crypt("pas", "1c0f0a", "5c3420", "a06a44", scale=2.4, bump=.6, edge=.7, engrave=True), kar=.16, kirag=.28)
RAIL = ek(crypt("ray", "2a1a14", "6e4a34", "b0a49a", scale=2.4, edge=1.0, stroke=(.3, 1.6, 1.6)), kirag=.35)
COAT = ek(crypt("bez", "1c2a3e", "44607a", "88a6b6", scale=1.6, bump=.6, edge=.5), kar=.25, kirag=.3)
HIDE = ek(crypt("deri", "1a120e", "4a3526", "8e6e50", scale=2.0, edge=.6), kar=.15, kirag=.35)
SKIN = ek(crypt("ten", "4c6c86", "86a8ba", "c4dce4", scale=2.4, edge=.4, engrave=True), kirag=.4)
CLOTH = ek(crypt("atki", "5a3c14", "a47830", "d8b060", scale=2.4, edge=.4, bump=.6), kirag=.4)
PAPER = ek(crypt("kagit", "8a8570", "cfc7a8", "f2ecd2", scale=2.0, edge=.3, bump=.15, engrave=True), kirag=.1)
CARD = ek(crypt("koli", "4a3520", "9a7344", "c9a268", scale=1.8, edge=.6, engrave=True), kar=.2, kirag=.35)
CORD = ek(crypt("ip", "3c3322", "8c7a55", "c9ba8d", scale=4.0, edge=.3), kirag=.3)
WAX = ek(crypt("mum", "7d6a48", "c3b186", "ece0bd", scale=2.0, edge=.3))
COAL = ek(crypt("komur", "08090d", "1e222b", "566070", scale=2.2, edge=.8), kar=.12)
BRASS = ek(crypt("pirinc", "3a2410", "94682e", "dcb468", scale=2.0, edge=.9, stain="2c5a60"), kirag=.2)
GLOW = light("gok_buzu", "48b8ec")
FINE.clear(); FINE.update({WAX.name: 1.4, PAPER.name: 1.7, SKIN.name: 1.7, CLOTH.name: 1.3, COAT.name: 1.2, CARD.name: 1.5, RUST.name: 1.0, IRON.name: 1.0, CORD.name: .9, BRASS.name: 1.3, HIDE.name: 1.2, DIP.name: .45, FROZE.name: .8, ICE.name: 1.0, SHOW.name: 1.9, SNOW.name: .8, RAIL.name: .9})

# ================= Biçim yardımcıları
add30 = add
def add(name, *objs, soguk=None, sicak=None):
    """soguk / sicak: (yer, güç) boyaya işlenen ışık."""
    flat = []
    def ac(x):
        for y in x: ac(y) if isinstance(y, (list, tuple)) else flat.append(y)
    ac(objs)
    for o in flat:
        n = len(o.data.vertices)
        for key, l in (("nur_soguk", soguk), ("nur_sicak", sicak)): o.data.attributes.new(key, 'FLOAT_VECTOR', 'POINT').data.foreach_set("vector", list(l[0] if l else (0, 0, 0)) * n)
        o.data.attributes.new("nur_guc", 'FLOAT_VECTOR', 'POINT').data.foreach_set("vector", [soguk[1] if soguk else 0, sicak[1] if sicak else 0, 0] * n)
        if "resim" not in o.data.attributes: o.data.attributes.new("resim", 'FLOAT_VECTOR', 'POINT').data.foreach_set("vector", [0, 0, -1] * n)
    add30(name, *flat)
def glow(name, *objs):
    flat = []
    def ac(x):
        for y in x: ac(y) if isinstance(y, (list, tuple)) else flat.append(y)
    ac(objs); lights[name] = join(flat, name + "_isik")
def picture(o, cell, c, ex, ey, way):
    """Buzun içindeki resim: c orta, ex/ey resmin tam eni ve boyu."""
    c, ex, ey = V(c), V(ex), V(ey); a = o.data.attributes.new("resim", 'FLOAT_VECTOR', 'POINT'); w = o.data.attributes.new("resim_yon", 'FLOAT_VECTOR', 'POINT')
    for v, d, e in zip(o.data.vertices, a.data, w.data): p = v.co - c; d.vector = (.5 + p.dot(ex) / ex.length_squared, .5 + p.dot(ey) / ey.length_squared, cell); e.vector = V(way)
    return o
def drift_at(o, off): # Komşu karolarda kar ve buz deseni kesilmesin
    for d in o.data.attributes["kayma"].data: d.vector = off
    return o
def beam(a, b, w=.18, h=None, kind="T", rough=.012, cuts=1, bevel=.02, roll=0.0):
    a, b = V(a), V(b); d = b - a; k = max(range(3), key=lambda i: abs(d[i])); mat = globals()[kind + "XYZ"[k]] if len(kind) == 1 else globals()[kind]
    o = block((w, h or w, d.length), mat, rough, cuts, bevel, 3.0); q = d.to_track_quat('Z', 'Y') @ Matrix.Rotation(roll, 3, 'Z').to_quaternion(); return put(o, (a + b) / 2, q.to_euler())
def icicle(p, l, r, mat=None): return put(sanat.lathe([(r, .03), (r * .66, -l * .4), (.004, -l)], mat or FROZE, 5 if r > .07 else 4, .004, 6), p, (R(-.05, .05), R(-.05, .05), R(0, 6)))
def icicles(a, b, n, l, r=.03, mat=None): a, b = V(a), V(b); return [icicle(a.lerp(b, (k + R(.1, .9)) / n), l * R(.35, 1.0), r * R(.6, 1.1), mat) for k in range(n)]
def crystal(p, way, l, r, mat, sides=6):
    """Altıgen buz kristali: ucu yana kaçık, eli yontulmuş gibi."""
    o = sanat.lathe([(r * .72, 0), (r, l * .3), (r * .86, l * .72), (r * .3, l * .93), (.004, l)], mat, sides, .0); s = (R(-.25, .25), R(-.25, .25))
    for v in o.data.vertices: t = max(0, v.co.z / l - .7); v.co.x += s[0] * r * t * 2.5; v.co.y += s[1] * r * t * 2.5
    return put(o, p, (V(way).to_track_quat('Z', 'Y') @ Matrix.Rotation(R(0, 6), 3, 'Z').to_quaternion()).to_euler())
def cluster(p, n, l, r, spread, mat, lean=.7, sides=6):
    o = [];
    for k in range(n): a = math.tau * k / n + R(-.3, .3); s = 0 if k == 0 else spread * R(.5, 1); t = 0 if k == 0 else lean * R(.5, 1); o.append(crystal((p[0] + math.cos(a) * s, p[1] + math.sin(a) * s, p[2] - .04), (math.cos(a) * t, math.sin(a) * t, 1), l * (1 if k == 0 else R(.4, .75)), r * (1 if k == 0 else R(.5, .85)), mat, sides))
    return o
def mound(x, y, rx, ry, h, mat=None, sides=11, turn=0.0, z=0.0):
    """Kar birikintisi: kenarı yere iner."""
    o = sanat.lathe([(1, 0), (.72, .6), (.26, 1)], mat or SNOW, sides, 0); s = R(0, 90)
    for v in o.data.vertices: w = 1 + .28 * noise.noise(V((v.co.x * 1.3, v.co.y * 1.3, s))) + .22 * noise.noise(V((v.co.x * 3.7, v.co.y * 3.7, s))); v.co.x *= w * rx; v.co.y *= w * ry; v.co.z *= h * w
    return put(o, (x, y, z), (0, 0, turn))
def chunk(x, y, z, s, mat=None, rot=None):
    """Yarılmış kaya: rastgele noktaların kabuğu; yüzleri düz, kenarı keskin."""
    bm = bmesh.new()
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                for _ in range(2): bm.verts.new((sx * s[0] * R(.2, .56), sy * s[1] * R(.2, .56), sz * s[2] * R(.25, .56)))
    q = bmesh.ops.convex_hull(bm, input=bm.verts); bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    return put(make(bm, mat or ROCK, 0, sharp=18, bevel=0), (x, y, z), rot or (R(-.35, .35), R(-.35, .35), R(0, 3)))
def stones(n, x, y, z, w, mat=None, r=(.04, .1)): return [pebble((x + R(-w, w), y + R(-w, w), z), R(*r), mat or ROCK) for _ in range(n)]
def rivet(p, r=.018): return put(shared("percin", 2, lambda: [orb(.02, IRON, 1, 0)])[0], p, (0, 0, 0), r * 50)
def strap(z, r, sides=8, h=.09, mat=None): return lathe([(r, z), (r + .012, z + .012), (r + .012, z + h), (r, z + h + .01)], mat or RUST, sides, .003)
def lamp(p, s=1.0, tilt=(0, 0, 0)):
    """Madenci lambası: pirinç taban, demir kafes; alevi 'p' noktasında."""
    o = [lathe([(.10, -.17), (.115, -.15), (.115, -.10), (.085, -.075)], BRASS, 8, 0), lathe([(.10, .13), (.115, .145), (.07, .2), (.05, .25), (.062, .27), (.02, .3)], IRON, 8, 0), link((0, 0, .35), (0, 0, 1), (1, 0, 0), .11, .1, .009, RUST, 7)]
    for k in range(4): a = math.tau * k / 4 + .4; o.append(tube([(V((math.cos(a) * .088, math.sin(a) * .088, -.09)), .008), (V((math.cos(a) * .096, math.sin(a) * .096, .03)), .008), (V((math.cos(a) * .088, math.sin(a) * .088, .15)), .008)], IRON, 3))
    return move(o, p, tilt, s), flame(p, .62 * s)
def pickaxe(p, rot, s=1.0): return move([tube([(V((0, 0, 0)), .02), (V((.005, 0, .4)), .017), (V((0, 0, .82)), .022)], PZ, 6), tube([(V((-.34, 0, .68)), .006), (V((-.2, 0, .77)), .022), (V((0, 0, .81)), .034), (V((.2, 0, .77)), .024), (V((.33, 0, .67)), .012)], RUST, 5)], p, rot, s)
def shovel(p, rot, s=1.0):
    bl = lathe([(.02, 0), (.10, .08), (.12, .27), (.09, .35), (.03, .37)], IRON, 8, .003)
    for v in bl.data.vertices: v.co.y *= .2; v.co.y += v.co.x ** 2 * 2
    return move([bl, tube([(V((0, 0, .32)), .02), (V((0, 0, 1.1)), .019)], PZ, 6), put(block((.2, .035, .04), PX, .002, 0, .008), (0, 0, 1.12))], p, rot, s)
def helmet(p, rot=(0, 0, 0), s=1.0, wick=True):
    o = [put(lathe([(.205, 0), (.2, .012), (.15, .025), (.14, .08), (.1, .135), (.03, .155)], BRASS, 10, .002), (0, 0, 0), (0, 0, 0), (1, 1.12, 1)), put(block((.03, .27, .02), BRASS, .001, 0, .004), (0, 0, .145), (0, 0, 0))]
    if wick: o += [put(lathe([(.035, 0), (.04, .02), (.028, .07)], IRON, 6, 0), (0, -.17, .045))]
    return move(o, p, rot, s)
def miner(right, left, look=0.0, nod=.05):
    """Donmuş işçi; el yerleri verilir. Ön yüz -Y."""
    o = []
    for s in (-1, 1):
        o += [tube([(V((s * .10, 0, .72)), .10), (V((s * .125, -.02 * s, .42)), .082), (V((s * .13, .03 * s, .14)), .066)], COAT, 7), put(block((.13, .29, .11), HIDE, .004, 1, .03), (s * .13, .03 * s - .05, .055)), put(lathe([(.082, .1), (.088, .24), (.08, .26)], HIDE, 7, .002), (s * .13, .03 * s, 0))]
        h = V(right if s > 0 else left); sh = V((s * .235, 0, 1.34)); e = (sh + h) / 2 + V((s * .1, .04, -.09))
        o += [tube([(sh, .082), (sh.lerp(e, .6), .07), (e, .064), (e.lerp(h, .8), .054)], COAT, 7), put(orb(.062, HIDE, 1, .002, scale=(1, .8, 1.1)), h)]
    coat = lathe([(.27, .58), (.25, .72), (.2, .98), (.235, 1.2), (.245, 1.34), (.17, 1.43), (.08, 1.48)], COAT, 11, .012); put(coat, scale=(1, .74, 1)); o.append(coat)
    o += [put(lathe([(.208, .96), (.218, .975), (.218, 1.025), (.205, 1.04)], HIDE, 11, 0), scale=(1, .77, 1)), put(block((.07, .02, .06), BRASS, 0, 0, .006), (0, -.168, 1.0))]
    hd = [carve(orb(.115, SKIN, 2, 0, scale=(.92, 1.0, 1.15)), ASLEEP, (0, 0, .0), (.22, 0, 0), (0, 0, .25), (0, -1, 0)), put(orb(.032, SKIN, 1, 0), (0, -.115, -.015)), put(orb(.1, FROZE, 1, .012, 8, (.95, .75, .8)), (0, -.055, -.1))]
    hd += helmet((0, .005, .065), (-.12, 0, 0), .84); o += move(hd, (0, -.02, 1.6), (nod, 0, look))
    o += [put(lathe([(.12, 1.40), (.145, 1.44), (.13, 1.51), (.09, 1.53)], CLOTH, 9, .008, 6), scale=(1, .85, 1)), put(block((.09, .03, .3), CLOTH, .006, 1, .01), (.1, -.19, 1.27), (.08, .12, .1))]
    return o

# ================= RESİM: buzun içindekiler. Gerçek modelin kendisi çizilir, sonra bulanır ve maviye çekilir.
def shoot(cell, objs, c, way, up, size, tint=.55, blur=1.6, alpha=.92, glow_=None):
    sc = bpy.context.scene; cam = bpy.data.cameras.new("c"); cam.type = 'ORTHO'; cam.ortho_scale = size; eye = bpy.data.objects.new("c", cam); sc.collection.objects.link(eye); sc.camera = eye
    w, u = V(way).normalized(), V(up).normalized(); x = u.cross(w).normalized(); eye.matrix_world = Matrix((x, w.cross(x), w)).transposed().to_4x4(); eye.location = V(c) + w * 6
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 6; sc.cycles.use_denoising = False; sc.render.film_transparent = True; sc.render.resolution_x = sc.render.resolution_y = RES; sc.view_settings.view_transform = 'Standard'
    p = str(pathlib.Path(tempfile.mkdtemp()) / "r.png"); sc.render.filepath = p; sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGBA'; bpy.ops.render.render(write_still=True)
    for o in objs: bpy.data.objects.remove(o)
    bpy.data.objects.remove(eye); im = Image.open(p).convert("RGBA").filter(ImageFilter.GaussianBlur(blur)); r, g, b, a = im.split()
    ink = Image.merge("RGB", (r.point(lambda v: int(min(255, v * 1.4 * (1 - tint) + 10 * tint))), g.point(lambda v: int(min(255, v * 1.4 * (1 - tint * .6) + 40 * tint * .6))), b.point(lambda v: int(min(255, v * 1.4 * (1 - tint * .4) + 95 * tint * .5)))))
    halo = a.filter(ImageFilter.GaussianBlur(26)).point(lambda v: int(min(255, v * 1.6) * .9)) # Çevresi koyu: derinde duruyor
    out = Image.merge("RGBA", (*Image.new("RGB", im.size, (3, 16, 40)).split(), halo)); top = Image.merge("RGBA", (*ink.split(), a.point(lambda v: int(v * alpha)))); out = Image.alpha_composite(out, top)
    if glow_: # Buzun içinde hâlâ yanan lamba
        gx, gy, gr = glow_; yy = Image.new("L", im.size, 0); d = ImageDraw.Draw(yy); d.ellipse([gx - gr, gy - gr, gx + gr, gy + gr], fill=255)
        for k, q in ((1.0, .8), (.35, 1.0)): out = Image.alpha_composite(out, Image.merge("RGBA", (*Image.new("RGB", im.size, (255, 150, 52) if k == 1.0 else (255, 226, 150)).split(), yy.resize(im.size).filter(ImageFilter.GaussianBlur(gr * k)).point(lambda v: int(v * q)) if k == 1.0 else ImageChops.multiply(yy.filter(ImageFilter.GaussianBlur(gr * .35)), Image.new("L", im.size, 200)))))
    edge = Image.new("L", im.size, 0); ImageDraw.Draw(edge).rectangle([22, 22, RES - 22, RES - 22], fill=255); edge = edge.filter(ImageFilter.GaussianBlur(10)); out.putalpha(ImageChops.multiply(out.getchannel("A"), edge))
    pics.paste(out, ((cell % 4) * RES, (3 - cell // 4) * RES))
def letter(p, rot, s=1.0): return move([carve(put(block((.2, .14, .008), PAPER, .003, 0, 0), (0, 0, 0)), LABEL, (0, 0, 0), (.18, 0, 0), (0, .12, 0), (0, 0, 1))], p, rot, s)
IS_ISCI, IS_KAZMA, IS_LAMBA, IS_KUS, IS_EL, IS_IZ, IS_MEKTUP = range(7)
shoot(IS_ISCI, miner((.42, -.12, 1.72), (-.05, -.24, 1.5), .2) + pickaxe((-.14, -.24, 1.46), (0, 1.13, .2), .95), (.12, 0, 1.02), (0, -1, 0), (0, 0, 1), 2.1, .15, .9) # Kazmasını kaldırdığı anda dondu
shoot(IS_KAZMA, pickaxe((-.35, -.25, 0), (-1.57, 0, -.9), 1.0) + [put(orb(.07, HIDE, 1, .004, scale=(1, 1.4, .7)), (-.25, -.42, 0)), put(orb(.03, HIDE, 1, 0, scale=(1, 1.8, 1)), (-.17, -.39, 0))] + helmet((-.3, .32, 0), (.3, .4, 1)), (0, 0, 0), (0, 0, 1), (0, 1, 0), 1.35, .2, 1.2)
l_, f_ = lamp((0, 0, 0), 1.5, (1.4, .0, .7)); shoot(IS_LAMBA, l_ + [f_] + letter((.42, .3, 0), (.2, .1, .5)) + letter((-.42, -.32, 0), (.1, .4, -.7)), (0, 0, 0), (0, 0, 1), (0, 1, 0), 1.35, .2, 1.2, glow_=(256, 256, 44))
def bird(): # Ocağın kanaryası: kafesinin kapısı açılmış, üç kanat çırpışı kadar uçabilmiş
    b = [put(orb(.1, CLOTH, 2, .003, scale=(.85, 1.25, .9)), (0, 0, 0)), put(orb(.072, CLOTH, 2, 0), (.03, .13, .02)), put(lathe([(.018, 0), (.002, .045)], HIDE, 5, 0), (.05, .195, .02), (-1.57, 0, -.3)), put(orb(.012, COAL, 1, 0), (.075, .155, .065)), tube([(V((0, -.09, 0)), .035), (V((-.03, -.22, 0)), .03), (V((-.05, -.27, 0)), .012)], COAT, 5)]
    for s, sp in ((-1, 1.0), (1, .62)):
        for k in range(5): a = .35 - k * .33; l = (.24 - k * .022) * (sp if s > 0 else 1); b.append(tube([(V((s * .05, .04 - k * .02, .03)), .025), (V((s * (.05 + l * .55 * math.cos(a)), .04 + l * .55 * math.sin(a), .03)), .034), (V((s * (.05 + l * math.cos(a)), .04 + l * math.sin(a) - .02, .03)), .018)], CLOTH if k < 2 else COAT, 5))
    c = [link((0, 0, z), (1, 0, 0), (0, 1, 0), .34, .34, .008, BRASS, 12) for z in (0, .3)] + [tube([(V((math.cos(t) * .17, math.sin(t) * .17, 0)), .006), (V((math.cos(t) * .17, math.sin(t) * .17, .3)), .006), (V((math.cos(t) * .06, math.sin(t) * .06, .42)), .006)], BRASS, 3) for t in [k * .628 for k in range(10)]]
    return move(b, (-.18, .16, 0), (0, 0, .5)) + move(c, (.3, -.32, -.1), (1.2, .3, .4))
shoot(IS_KUS, bird(), (0, 0, 0), (0, 0, 1), (0, 1, 0), 1.35, .3, 1.1)
def hand(): # Yüzeye uzanan eldiven
    o = [tube([(V((-.1, -.6, -.25)), .11), (V((-.03, -.25, -.1)), .085), (V((0, -.02, 0)), .07)], COAT, 8), put(block((.17, .18, .07), HIDE, .01, 1, .03), (0, .06, 0))]
    for k in range(4): x = -.065 + k * .043; o.append(tube([(V((x, .12, 0)), .024), (V((x * 1.5, .22, .02)), .023), (V((x * 1.9, .3 - abs(k - 1.4) * .03, .03)), .016)], HIDE, 5))
    return o + [tube([(V((.07, .02, 0)), .028), (V((.15, .09, .02)), .024), (V((.18, .16, .03)), .016)], HIDE, 5)]
shoot(IS_EL, hand() + letter((.33, .28, -.02), (.1, .1, .6), 1.1), (0, -.08, 0), (0, 0, 1), (0, 1, 0), 1.0, .2, 1.4)
im = Image.new("RGBA", (RES, RES), (0, 0, 0, 0)); d_ = ImageDraw.Draw(im) # Kardaki ayak izleri: iki adım derin, üçüncüsü yarım; iz orada biter
for x, y, a in ((190, 455, 255), (300, 330, 255), (196, 205, 235), (300, 92, 120)):
    d_.ellipse([x - 25, y - 50, x + 25, y + 14], fill=(16, 32, 64, a)); d_.ellipse([x - 20, y + 16, x + 20, y + 52], fill=(16, 32, 64, a))
    for k in range(3): d_.line([x - 18, y - 32 + k * 16, x + 18, y - 32 + k * 16], fill=(74, 104, 148, a), width=5)
pics.paste(im.filter(ImageFilter.GaussianBlur(2.4)), ((IS_IZ % 4) * RES, (3 - IS_IZ // 4) * RES))
shoot(IS_MEKTUP, [q for k in range(9) for q in letter((math.cos(k * 2.4) * .16 * k ** .5 * 1.1, math.sin(k * 2.4) * .16 * k ** .5 * 1.1, -.03 * k), (R(-.7, .7), R(-.7, .7), R(0, 6)), .95)], (0, 0, 0), (0, 0, 1), (0, 1, 0), 1.35, .3, 1.2) # Düşen postanın havada kalışı
_p = pathlib.Path(tempfile.mkdtemp()) / "resim.png"; pics.save(_p)
PICS.source = 'FILE'; PICS.filepath = str(_p); PICS.reload(); PICS.alpha_mode = 'STRAIGHT'
if "--resim" in sys.argv: pics.save("/tmp/maden/resim.png"); sys.exit()
random.seed(801)

# ================= Zemin: köşeler ortak 4x4 desende oynar (MDL_024 ile aynı yöntem). Kar ve buz komşusuna kesintisiz akar.
jit = {(x, y): (R(-.26, .26), R(-.26, .26)) for x in range(4) for y in range(4)}
def corner(cx, cz, vx, vz):
    jx, jz = jit[((vx + cx) % 4, (vz + cz) % 4)]; return V((-1 + 2 * cx + jx, 1 - 2 * cz - jz))
F = "kaya"; rows = lambda *cuts: [(a, j / len(cuts), b, (j + 1) / len(cuts)) for j, c in enumerate(cuts) for a, b in zip((0, *c), (*c, 1))]
LAY = [
    ("kaya", [(0, 0, .55, .42), (.55, 0, 1, .55), (0, .42, .38, 1), (.38, .42, .55, 1), (.55, .55, 1, 1)]), ("kaya", rows((.4,), (.62,))), ("tahta", 5, None), ("tahta", 5, 3),
    ("kar", IS_IZ), ("buz", IS_KAZMA), ("buz", None), ("kaya", [(0, 0, .3, .5), (0, .5, .3, 1), (.3, 0, 1, .34), (.3, .34, .7, 1), (.7, .34, 1, 1)]),
    ("kaya", rows((.3, .68), (.5,), (.36, .7))), ("buz", IS_LAMBA), ("kaya", [(0, 0, .62, .6), (.62, 0, 1, .36), (.62, .36, 1, 1), (0, .6, .62, 1)]), ("damar", None),
    ("kaya", [(0, 0, .46, .5), (.46, 0, 1, .32), (0, .5, .46, 1), (.46, .32, 1, 1)]), ("kar", None), ("kaya", rows((.5,), (.34, .72), (.6,))), ("buz", IS_KUS)]
def patch(q, mat, amp, n=5, off=(0, 0, 0), dent=None):
    """Tek parça kar ya da buz: kenarı düz ve z=0, içi dalgalı."""
    at = lambda u, v: (q[0].lerp(q[1], u)).lerp(q[3].lerp(q[2], u), v); bm = bmesh.new(); g = []
    for j in range(n + 1):
        for i in range(n + 1):
            u, v = i / n, j / n
            if 0 < i < n: u += R(-.05, .05) * (0 < j < n)
            p = at(u, v); w = min(1, 4 * min(u, 1 - u, v, 1 - v)); g.append(bm.verts.new((p.x, p.y, amp * w * noise.noise(V((p.x + off[0], p.y + off[1], 1)) * 1.6))))
    for j in range(n):
        for i in range(n): a = j * (n + 1) + i; bm.faces.new((g[a], g[a + 1], g[a + n + 2], g[a + n + 1]))
    ring = [g[i] for i in range(n + 1)] + [g[j * (n + 1) + n] for j in range(1, n + 1)] + [g[n * (n + 1) + i] for i in range(n - 1, -1, -1)] + [g[j * (n + 1)] for j in range(n - 1, 0, -1)]
    low = [bm.verts.new(v.co + V((0, 0, -.2))) for v in ring]
    for k in range(len(ring)): k2 = (k + 1) % len(ring); bm.faces.new((ring[k], low[k], low[k2], ring[k2]))
    bm.normal_update(); bm.faces.ensure_lookup_table()
    if bm.faces[0].normal.z < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    return drift_at(apron(shell(bm, mat, 34), (*at(.5, .5), 0)), off)
def floor_tile(n, vx, vz):
    q = [corner(0, 1, vx, vz), corner(1, 1, vx, vz), corner(1, 0, vx, vz), corner(0, 0, vx, vz)]; off = (vx * 2, -vz * 2, 0)
    at = lambda u, v: (q[0].lerp(q[1], u)).lerp(q[3].lerp(q[2], u), v); P = lambda *uv: [tuple(at(*p)) for p in uv]; kind, a = LAY[n][:2]
    objs = [put(apron(slab([tuple(p) for p in q], R(.5, .8), DIP, .004, .22), (*q[0].lerp(q[2], .5), 0)), (0, 0, -.17), (0, 0, 0), (1.05, 1.05, 1))]
    def lay(o, sink=0.0, tilt=.016):
        t = (R(-tilt, tilt), R(-tilt, tilt)); z = R(-.028, .008) - sink
        for v in o.data.vertices: v.co.z += z + v.co.x * t[0] + v.co.y * t[1]
        objs.append(o)
    if kind == "kaya":
        for r in a: lay(flag(P((r[0], r[1]), (r[2], r[1]), (r[2], r[3]), (r[0], r[3])), FLOOR, chip=.45, gap=.012))
    elif kind in ("kar", "buz"):
        c = at(.5, .5); os_ = [patch(q, FLOOR if kind == "kar" else (ICE if a is None else SHOW), .05 if kind == "kar" else .014, 5, off)]
        if kind == "kar": os_.append(drift_at(mound(c.x, c.y, 1.12, 1.0, .045, SNOW, 21, R(0, 3), -.004), off)) # Kar komşu karoya taşar
        for o in os_:
            if a is not None and o.data.materials[0] != FLOOR: picture(o, a, (*c, 0), (1.5, 0, 0), (0, 1.5, 0), (0, 0, 1))
        objs.extend(os_)
    elif kind == "damar": # Kayanın içinden geçen buz damarı: ocağın izlediği yol
        for r in ([(0, 0), (.42, 0), (.3, .45), (.52, 1), (0, 1)], [(.62, 0), (1, 0), (1, .55), (.55, .5)], [(.55, .5), (1, .55), (1, 1), (.74, 1)]): lay(flag(P(*r), FLOOR, gap=.01))
        objs.append(drift_at(patch([at(.3, 1), at(.8, 1), at(.7, 0), at(.25, 0)][::-1], ICE, 0, 2, off), off)); 
        for v in objs[-1].data.vertices: v.co.z -= .035
    elif kind == "tahta": # Yürüme yolu: donan çamur üstüne atılmış kalaslar. Eksik kalas ateşe gitti.
        miss = LAY[n][2]; objs.append(patch([V((p.x, p.y)) for p in q], ICE, 0, 2, off))
        for v in objs[-1].data.vertices: v.co.z -= .075
        cuts = [0] + [(k + R(-.12, .12)) / a for k in range(1, a)] + [1]
        for k in range(a):
            if k == miss: continue
            v0, v1 = cuts[k], cuts[k + 1]; e = .0 if k % 2 else 0; o = flag(P((0, v0), (1, v0), (1, v1), (0, v1)), PX, .07, .010, .7, .25, .012); lay(o, .0, .008)
            for u in (.09, .91): p = at(u, (v0 + v1) / 2); objs.append(rivet((p.x, p.y, max(v.co.z for v in o.data.vertices) - .012), .016))
        if miss is not None: p = at(.4, (cuts[miss] + cuts[miss + 1]) / 2); objs.extend(stones(3, p.x, p.y, -.06, .12, DIP, (.03, .05)))
    if n in (0, 7, 12): c = at(R(.25, .75), R(.25, .75)); objs.append(mound(c.x, c.y, .42, .3, .035, turn=R(0, 3), z=-.012))
    if n == 14: c = at(.5, .5); objs.extend([pebble((c.x + R(-.5, .5), c.y + R(-.4, .4), .01), R(.03, .07), COAL) for _ in range(7)]) # Taşınırken dökülen cevher
    if n == 8: c = at(.5, .3); objs.append(carve(put(block((.4, .3, .02), PX, .004, 1, .004), (c.x, c.y, .0), (.03, .02, .5)), LABEL, (c.x, c.y, .01), (.3, .16, 0), (-.1, .2, 0), (0, 0, 1))) # Düşmüş yol tabelası
    add(f"zemin_{n}", *objs, sicak=((*at(.5, .5), .15), .10) if a == IS_LAMBA and kind == "buz" else None)
for vz in range(4):
    for vx in range(4): floor_tile(vz * 4 + vx, vx, vz)

# ================= Ray: X boyunca (açıklık 0.7 m). Viraj batı kenarından güneye (-Y) döner. Vagonla aynı eksen.
def sleeper(x, y, a): return beam((x - math.sin(a) * -.55, y - math.cos(a) * .55, .015), (x + math.sin(a) * -.55, y + math.cos(a) * .55, .015), .17, .07, rough=.012, cuts=0, roll=math.pi / 2 * 0)
def rail(pts):
    """Kesit: geniş taban, parlak baş."""
    sec = [(-.045, .045), (-.018, .06), (-.03, .105), (.03, .105), (.018, .06), (.045, .045)]; bm = bmesh.new(); rs = []; pts = [V(p) for p in pts]
    for i, p in enumerate(pts): d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); s = V((-d.y, d.x, 0)); rs.append([bm.verts.new(p + s * a + V((0, 0, z))) for a, z in sec])
    for a, b in zip(rs, rs[1:]):
        for k in range(5): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    bm.faces.new(rs[0]); bm.faces.new(rs[-1]); return make(bm, RAIL, 0, sharp=30)
def spikes(x, y, a): return [put(block((.05, .04, .03), RUST, 0, 0, 0), (x + n[0], y + n[1], .062), (0, 0, a)) for n in [(-math.sin(a) * s, math.cos(a) * s) for s in (.35 - .06, -.35 + .06)]]
add("ray_duz", [rail([(-1, s * .35, 0), (-.3, s * .35 + R(-.008, .008), 0), (.4, s * .35 + R(-.008, .008), 0), (1, s * .35, 0)]) for s in (-1, 1)], [[sleeper(x, R(-.03, .03), R(-.06, .06)), spikes(x, 0, 0)] for x in (-.76, -.26, .26, .75)], mound(.05, .1, .34, .2, .05), stones(3, .5, -.1, .02, .2, None, (.03, .05)))
arc = lambda r, n=7: [(-1 + r * math.sin(t), -1 + r * math.cos(t), 0) for t in [math.pi / 2 * k / n for k in range(n + 1)]]
add("ray_viraj", rail(arc(.65)), rail(arc(1.35, 8)), [[sleeper(-1 + math.sin(t), -1 + math.cos(t), t * -1), spikes(-1 + math.sin(t), -1 + math.cos(t), -t)] for t in (.17, .6, 1.02, 1.42)], mound(-.55, -.55, .24, .3, .05))
add("ray_bitis", [rail([(-1, s * .35, 0), (-.2, s * .35, 0), (.42, s * .35, 0)]) for s in (-1, 1)], [[sleeper(x, 0, R(-.05, .05)), spikes(x, 0, 0)] for x in (-.76, -.26, .24)], # Hattın sonu: tampon direği; kazı burada durdu, ray ilerisi için yığılmış
    [beam((.55, s * .42, -.05), (.5, s * .42, .72), .17) for s in (-1, 1)], beam((.42, -.62, .5), (.42, .62, .52), .2, .2), beam((.9, -.42, .0), (.56, -.42, .5), .12), beam((.9, .42, .0), (.56, .42, .5), .12), [put(lathe([(.075, 0), (.09, .02), (.05, .05)], RUST, 8, 0), (.32, s * .35, .5), (0, -1.57, 0)) for s in (-1, 1)], icicles((.36, -.55, .42), (.36, .55, .42), 5, .2, .022), mound(.62, 0, .42, .55, .16))

# ================= Duvar: 2x2 karoyu dört yandan doldurur; kazmayla yontulmuş kaya, arasında gök buzu.
def hewn(H, ice=.0, hole=None, cuts=5, deep=.2, seed=0, tops=.16):
    """hole: ön yüzde (x0, x1, z0, z1) oyuk. ice: buz yüzlerin payı."""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); bmesh.ops.scale(bm, vec=(2, 2, H + .12), verts=bm.verts); bmesh.ops.translate(bm, vec=(0, 0, (H - .12) / 2), verts=bm.verts)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges, cuts=cuts, use_grid_fill=True); s = V((seed * 7.3, seed * 3.1, 0))
    for v in bm.verts:
        p = v.co.copy(); side = max(abs(p.x), abs(p.y)) > .999; top = p.z > H - .001; corner_ = abs(p.x) > .999 and abs(p.y) > .999
        j = noise.noise_vector(p * 2.1 + s) * .11; c = .5 + .5 * noise.cell(p * 2.3 + s); d = .012 + deep * (.35 * c + .65 * abs(noise.noise(p * 1.9 + s)))
        if side:
            if abs(p.x) > .999: v.co.x = math.copysign(1 - d - .04 * corner_, p.x)
            else: v.co.x += j.x
            if abs(p.y) > .999: v.co.y = math.copysign(1 - d - .04 * corner_, p.y)
            else: v.co.y += j.y
            if not top and p.z > 0: v.co.z += j.z
        if top: v.co.z = H + (0 if side else 1) * tops * (noise.noise(p * 1.4 + s) * 1.3 + .35) + (.05 * noise.noise(p * 3 + s)); v.co.x += j.x * (not side); v.co.y += j.y * (not side)
        if hole and p.y < -.999 and hole[0] - .12 < p.x < hole[1] + .12 and hole[2] - .12 < p.z < hole[3] + .12: v.co.y = -.82
        v.co.x = max(-1, min(1, v.co.x)); v.co.y = max(-1, min(1, v.co.y))
    bm.normal_update()
    for f in bm.faces:
        c = f.calc_center_median(); f.material_index = 1 if ice and noise.noise(c * 1.15 + s * 1.7) > .55 - ice else 0
    bmesh.ops.triangulate(bm, faces=bm.faces); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.normal_update()
    for f in bm.faces: f.smooth = True
    for e in bm.edges: e.smooth = not (e.is_manifold and e.calc_face_angle(0) > math.radians(20))
    me = bpy.data.meshes.new("m"); bm.to_mesh(me); bm.free(); me.attributes.new("kayma", 'FLOAT_VECTOR', 'POINT').data.foreach_set("vector", [R(-40, 40) for _ in range(3)] * len(me.vertices))
    me.materials.append(ROCK); me.materials.append(ICE); o = bpy.data.objects.new("p", me); bpy.context.scene.collection.objects.link(o); return o
def fit(o): # Karo sınırını aşmasın
    for v in o.data.vertices: v.co.x = max(-1, min(1, v.co.x)); v.co.y = max(-1, min(1, v.co.y))
    return o
def boulders(H, spots, mat=None): return [fit(chunk(x, y, H + .06, s, mat)) for x, y, s in spots]
# 0: ham kaya; buz damarı içinden geçer. Üstünde kar, kenarında sarkıt.
add("duvar_0", hewn(1.32, .42, seed=1), boulders(1.32, [(-.55, .4, (.6, .5, .4)), (.5, -.35, (.5, .6, .34)), (.15, .6, (.4, .4, .3))]), icicles((-.7, -.93, 1.24), (.5, -.93, 1.24), 5, .42, .04), icicles((.93, -.6, 1.24), (.93, .5, 1.24), 3, .34, .035), stones(4, -.1, -.1, 1.42, .4))
# 1: duvarın içinde kazmasını kaldırmış bir işçi. Yüzeyde, dışarıdan kazmaya çalışanların bıraktığı çizikler ve bir mum.
pane = put(block((1.5, .2, 1.46), SHOW, .012, 3, .05), (0, -.87, .74)); fit(pane); picture(pane, IS_ISCI, (.0, -.97, .78), (1.62, 0, 0), (0, 0, 1.62), (0, -1, 0))
add("duvar_1", hewn(1.36, .2, (-.72, .72, 0, 1.42), seed=2), pane, boulders(1.36, [(-.6, .35, (.55, .6, .42)), (.55, .3, (.6, .5, .36)), (0, -.5, (.7, .36, .24))]), icicles((-.72, -.95, 1.46), (.72, -.95, 1.46), 7, .3, .03), [fit(beam((s * .84, -.9, -.05), (s * .82, -.9, 1.5), .16)) for s in (-1, 1)], fit(beam((-.98, -.9, 1.5), (.98, -.9, 1.52), .17, .15)), stones(3, .3, .2, 1.45, .3))
# 2: canlı damar. Işık içeriden gelir; damarın üstünden geçtiği yerde kar tutmaz.
def vein(pts, w): # Kırık çizgi boyunca dizilmiş parlak kristal dilimleri
    o = []
    for a, b in zip(pts, pts[1:]):
        a, b = V(a), V(b); d = b - a; o.append(put(sanat.lathe([(w * .35, -d.length * .08), (w, d.length * .35), (w * .8, d.length * .7), (w * .3, d.length * 1.08)], GLOW, 4, 0), a, (d.to_track_quat('Z', 'Y') @ Matrix.Rotation(R(0, 6), 3, 'Z').to_quaternion()).to_euler()))
    return o
path = [(-.62, -.93, .1), (-.4, -.95, .42), (-.52, -.93, .72), (-.22, -.95, .98), (-.1, -.86, 1.3), (.06, -.5, 1.4), (-.08, -.12, 1.45), (.2, .25, 1.44), (.16, .6, 1.4), (.4, .88, 1.28), (.36, .95, .8), (.5, .94, .4)]
rim2 = [fit(crystal((x, y, z), w, l, r, FROZE, 5)) for x, y, z, w, l, r in ((-.5, -.8, 1.24, (-.3, -.1, 1), .4, .1), (.28, -.6, 1.28, (.5, -.3, 1), .36, .09), (-.3, .1, 1.3, (-.6, 0, 1), .38, .1), (.44, .1, 1.3, (.5, .2, 1), .42, .11), (-.1, .7, 1.26, (-.4, .4, 1), .34, .09), (-.14, -.9, .5, (.4, -.12, .5), .32, .08), (-.72, -.9, .5, (-.3, -.1, .6), .26, .07))]
add("duvar_2", hewn(1.3, .5, seed=3), rim2, boulders(1.3, [(.62, -.5, (.5, .5, .34)), (-.66, .5, (.5, .5, .36))]), stones(4, .4, -.3, 1.42, .3), soguk=((-.05, -.55, 1.15), 1.0)); glow("duvar_2", vein(path, .05))
# 3: tahtayla kapatılmış galeri ağzı. Tahtada gün çizikleri; dışarıda bekleyenler saymış. Alt tahta içeriden kırılmış.
dark = quad((-.66, -.84, 0), (.66, -.84, 0), (.66, -.84, 1.2), (-.66, -.84, 1.2), DIP, (0, -1, 0))
boards = [put(block((1.5 + R(-.1, .1), .05, .2), PX, .006, 1, .012), (R(-.03, .03), -.93, z), (0, t, 0)) for z, t in ((.52, .03), (.76, -.05), (1.0, .02))] + [put(block((.62, .05, .2), PX, .006, 1, .012), (-.46, -.93, .27), (0, -.12, 0)), put(block((.3, .05, .18), PX, .006, 1, .012), (.6, -.93, .25), (0, .2, 0))]
carve(boards[1], TALLY, (0, -.96, .76), (1.0, 0, -.05), (.01, 0, .24), (0, -1, 0))
add("duvar_3", hewn(1.36, .16, (-.6, .6, 0, 1.14), seed=5), dark, [fit(x) for x in boards], [fit(beam((s * .76, -.88, -.05), (s * .72, -.88, 1.24), .2)) for s in (-1, 1)], fit(beam((-.96, -.87, 1.3), (.96, -.87, 1.27), .22)), [rivet((x, -.965, z)) for z in (.52, .76, 1.0) for x in (-.68, .66)], boulders(1.36, [(-.3, .35, (.7, .6, .36)), (.6, .1, (.5, .6, .4))]), icicles((-.9, -.96, 1.2), (.9, -.96, 1.2), 7, .3, .03), fit(mound(.05, -.86, .4, .13, .16)))

# ================= Direkler
def props(high, cut=False): # Dört kalın direk, demir çemberle bağlı: tavanı bir gün daha tutsun diye sıkıldı
    o = [put(block((1.25, 1.2, .16), ROCK, .03, 1, .03), (0, 0, .06)), beam((-.6, 0, .19), (.6, 0, .19), .5, .12)]
    for x, y, r, dz in ((-.2, -.17, .17, 0), (.19, -.2, .185, -.28), (.21, .18, .17, .1), (-.18, .2, .18, -.12)):
        h = high + (dz if not cut else dz * 2.2); o.append(put(sanat.lathe([(r * 1.08, .2), (r, .5), (r * .96, h * .55), (r * .94, h)], TZ, 8, .018, 2.0, jag=.3 if cut else None), (x, y, 0), (R(-.03, .03), R(-.03, .03), R(0, 3))))
    return o + [strap(z, .43, 10) for z in ((.62, 1.02) if cut else (.62, 1.95))]
crust = lambda z: [icicle((math.cos(a) * .44, math.sin(a) * .44, z), R(.18, .4), R(.03, .05)) for a in [k * .9 + R(-.2, .2) for k in range(7)]] # Çemberden sarkan buz
tag = lambda x, y, z: [carve(put(block((.3, .03, .2), PX, .002, 0, .006), (x, y, z), (0, .08, 0)), PARCEL, (x, y, z), (.26, 0, 0), (0, 0, .26), (0, -1, 0)), rivet((x, y - .02, z + .06))]
add("sutun", props(2.62), crust(1.98), crust(.66)[:4], tag(0, -.45, 1.45), beam((-.68, .02, 2.72), (.68, .0, 2.74), .5, .2), beam((.02, -.66, 2.92), (-.02, .66, 2.9), .42, .18), [beam((s * .3, 0, 2.05), (s * .62, 0, 2.62), .12) for s in (-1, 1)], mound(.38, -.42, .42, .28, .14, z=.05), icicles((-.6, -.26, 2.64), (.6, -.26, 2.64), 5, .3, .03))
add("sutun_kirik", props(1.25, True), crust(1.04), put(sanat.lathe([(.17, 0), (.165, .5), (.16, .95)], TZ, 8, .015, 2, jag=.2), (.42, -.7, .2), (1.5, .1, .9)), mound(-.4, -.45, .46, .3, .18, z=.03), stones(5, .4, .5, .08, .25), [put(tube([(V((0, 0, 0)), .02), (V((.02, 0, R(.12, .25))), .004)], TZ, 3), (R(-.25, .25), R(-.25, .25), R(1.2, 1.4))) for _ in range(5)])
# Buz sütunu: tavandan sızan suyun tek anda donmuş hâli; içinde düşen posta
def frozen_fall(h, w):
    bm = bmesh.new(); n = 15; rs = []
    for r, z in ((1.25, 0), (1.0, .16), (.74, .5), (.6, .95), (.56, 1.4), (.62, 1.85), (.78, 2.25), (.98, 2.55), (1.05, h)):
        rs.append([bm.verts.new((math.cos(t) * r * w * (1 + .11 * math.sin(t * 5 + z) + .06 * math.sin(t * 9 - z * 2)), math.sin(t) * r * w * (1 + .11 * math.sin(t * 5 + z) + .06 * math.sin(t * 9 - z * 2)), z)) for t in [math.tau * k / n for k in range(n)]])
    for a, b in zip(rs, rs[1:]):
        for k in range(n): bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    bm.faces.new(rs[-1]); bm.faces.new(rs[0]); return make(bm, SHOW, .015, 3, sharp=24)
ff = picture(frozen_fall(2.85, .54), IS_MEKTUP, (0, -.4, 1.15), (1.25, 0, 0), (0, 0, 1.25), (0, -1, 0))
add("buz_sutun", ff, [icicle((math.cos(a) * .5, math.sin(a) * .5, 2.6), R(.35, .9), .06) for a in [k * .8 for k in range(8)]], cluster((.5, -.42, 0), 3, .55, .12, .16, FROZE), mound(-.45, -.42, .4, .26, .12), chunk(.1, .05, 2.92, (.95, .8, .26)), soguk=((0, -.7, .6), .35))

# ================= Parlayan kristaller: gök buzunun kökü. Işık yalnız içteki özden gelir.
CR_ = [((0, 0, 0), 6, .95, .17, .26, .7), ((0, 0, 0), 4, 1.35, .2, .2, .35), ((0, 0, 0), 8, .6, .13, .34, 1.1), ((0, 0, 0), 5, .8, .15, .3, .9)]
for n, (p, c, l, r, s, lean) in enumerate(CR_):
    add(f"kristal_{n}", cluster(p, c, l, r, s, FROZE, lean), cluster(p, 5, l * .45, r * .7, s * 1.3, ICE, lean * 1.5, 5), chunk(-.1, .08, .02, (.7, .6, .2)), stones(3, .1, -.2, .03, .4), mound(-.2, -.2, .36, .22, .05) if n % 2 else stones(2, -.2, .2, .03, .3, FROZE), soguk=((0, -.1, l * .35), 1.1))
    glow(f"kristal_{n}", cluster((.05, -.14, .02), 5, l * .5, r * .3, s * .95, GLOW, lean * 1.2, 5))
# Tavandan düşen sarkıt kümesi: kopan kaya tabanı üstte, uçlar yere saplı
def spikes_down(z): return [icicle((x, y, z), l, r, ICE if k % 2 else FROZE) for k, (x, y, l, r) in enumerate(((0, 0, 1.25, .2), (.3, .1, .9, .14), (-.28, .12, 1.0, .15), (.1, -.27, .8, .13), (-.15, -.24, .6, .1), (.34, -.18, .5, .09), (-.36, -.12, .42, .08)))]
add("sarkit", move([chunk(0, 0, 1.24, (.95, .8, .3), None, (.05, .04, .2)), *spikes_down(1.16)], (0, 0, -.12), (.1, -.13, 0)), stones(6, 0, 0, .03, .5, FROZE, (.04, .09)), mound(.1, .05, .46, .4, .06), soguk=((0, 0, .5), .25))

# ================= Vagon: son yük. Üstünde lonca mührü; içinde cevher ve mühürlenmemiş gök buzu.
def wheel(x, y): return [put(lathe([(.17, -.03), (.15, .0), (.15, .035), (.05, .045)], IRON, 10, 0), (x, y, .27), (1.57 if y < 0 else -1.57, 0, 0)), put(orb(.045, RUST, 1, 0), (x, y * 1.12, .27))]
def cart(load=True):
    o = []; z0, z1 = .42, 1.02; bm = bmesh.new() # Yanları yukarı açılan tekne; içi görünür
    ring = lambda x, y, z: [bm.verts.new(p) for p in ((-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z))]
    rs = [ring(.46, .27, z0), ring(.66, .43, z1), ring(.62, .39, z1), ring(.44, .25, z0 + .1)]
    for a, b in zip(rs, rs[1:]):
        for k in range(4): bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
    bm.faces.new(rs[0]); bm.faces.new(rs[-1]); tub = make(bm, RUST, 0, sharp=30); carve(tub, SEAL, (0, -.36, .72), (.42, 0, 0), (0, .07, .40), (0, -1, 0)); o.append(tub)
    for s in (-1, 1): o += [beam((-.72, s * .3, .37), (.72, s * .3, .37), .1, .1), tube([(V((-.68, s * .45, 1.02)), .026), (V((.68, s * .45, 1.02)), .026)], IRON, 5), tube([(V((s * .68, -.45, 1.02)), .026), (V((s * .68, .45, 1.02)), .026)], IRON, 5)]
    for x in (-.4, .4):
        for y in (-.35, .35): o += wheel(x, y)
        o.append(put(tube([(V((0, -.36, 0)), .03), (V((0, .36, 0)), .03)], IRON, 5), (x, 0, .27)))
        for s in (-1, 1): o.append(put(block((.06, .035, .66), IRON, 0, 0, .006), (x, s * .36, .73), (s * -.26, 0, 0)))
    for x in (-.6, -.2, .2, .6): o += [rivet((x * .98, -.445, .97)), rivet((x * .82, -.31, .48))]
    o.append(link((.78, 0, .38), (1, 0, 0), (0, 1, 0), .2, .14, .02, IRON, 7))
    if load: o += [put(orb(.5, COAL, 2, .08, 4, (1.12, .68, .36)), (0, 0, .96))] + [pebble((R(-.4, .4), R(-.24, .24), 1.12), R(.05, .1), COAL) for _ in range(7)] + cluster((.12, -.08, 1.02), 4, .42, .1, .13, FROZE, .8) + letter((-.3, -.18, 1.16), (.3, .2, .5))
    return o
add("vagon", cart(), icicles((-.62, -.46, .98), (.62, -.46, .98), 6, .24, .025), icicles((-.7, -.3, .33), (.7, -.3, .33), 4, .18, .02), mound(-.3, .12, .3, .2, .1, z=1.08), soguk=((.14, -.1, 1.25), .5))
glow("vagon", crystal((.2, -.14, 1.04), (.3, -.4, 1), .36, .06, GLOW, 5), crystal((.02, -.02, 1.06), (-.3, .1, 1), .3, .05, GLOW, 5))
lo = move(cart(False), (0, 0, 0), (0, 0, 0)); lo = move(lo, (0, 0, -.42)); lo = move(lo, (0, .12, .47), (1.32, 0, .12)) # Raydan çıkmış: yükü önüne saçılmış
add("vagon_devrik", lo, put(orb(.42, COAL, 1, .07, 4, (1.3, .8, .32)), (.05, -.62, .02)), [pebble((R(-.65, .7), R(-1.05, -.45), .06), R(.05, .12), COAL) for _ in range(10)], cluster((.35, -.85, .02), 3, .34, .09, .12, FROZE, 1.1), helmet((-.6, -.92, .03), (.4, .5, 1)), mound(-.2, .42, .6, .24, .14), soguk=((.35, -.9, .3), .4))
glow("vagon_devrik", crystal((.32, -.92, .02), (.2, -.5, .8), .3, .06, GLOW, 5))

# ================= Makara: kova yarı yolda dondu, zinciri artık sarmaz.
bucket = lambda: [lathe([(.17, 0), (.2, .02), (.25, .34), (.235, .345), (.19, .08)], PZ, 11, .003), strap(.05, .2, 11, .05, IRON), strap(.26, .238, 11, .05, IRON), tube([(V((-.24, 0, .33)), .014), (V((-.17, 0, .56)), .014), (V((0, 0, .64)), .016), (V((.17, 0, .56)), .014), (V((.24, 0, .33)), .014)], IRON, 4)]
o = [beam((s * .85, y * .62, -.03), (s * .16, 0, 2.55), .15) for s in (-1, 1) for y in (-1, 1)] + [beam((-.32, 0, 2.5), (.32, 0, 2.5), .16, .2)] + [beam((s * .8, -.6, .22), (s * .8, .6, .22), .12) for s in (-1, 1)]
drum = [put(lathe([(.25, -.36), (.25, -.31), (.14, -.3), (.14, .3), (.25, .31), (.25, .36)], TX, 10, .004), (0, 0, 0), (0, 1.57, 0))] + [put(lathe([(.155, -.02), (.17, 0), (.155, .02)], RUST, 9, 0), (x, 0, 0), (0, 1.57, 0)) for x in (-.2, -.12, -.04, .04, .12)]
drum += [tube([(V((-.7, 0, 0)), .03), (V((.72, 0, 0)), .03)], IRON, 6), tube([(V((.7, 0, 0)), .024), (V((.72, .0, .3)), .024), (V((.92, 0, .32)), .026)], IRON, 5)]
o += move(drum, (0, .05, 1.12)) + chain([(.12, -.11, 1.14), (.02, -.02, 2.3)], RUST, .21, .02) + [put(lathe([(.13, -.05), (.10, -.02), (.10, .02), (.13, .05)], IRON, 10, 0), (0, -.06, 2.33), (0, 1.57, 0))] + chain([(0, -.17, 2.3), (0, -.24, 1.42)], RUST, .21, .02)
o += move(bucket(), (0, -.25, .76), (.1, .06, .3)) + [put(orb(.2, ICE, 1, .02, 5, (1, 1, .5)), (0, -.25, 1.08))] + [icicle((x, -.25 + y, .78), l, .05, ICE) for x, y, l in ((0, 0, .62), (.1, .06, .4), (-.11, .04, .45), (.02, -.12, .5))]
add("makara", o, crystal((0, -.25, -.03), (0, 0, 1), .22, .16, ICE), mound(.5, .35, .42, .3, .12), mound(-.72, -.45, .3, .25, .1), icicles((-.3, -.05, 2.42), (.3, -.05, 2.42), 4, .25, .025), tag(.0, -.13, 2.56)[:1], stones(4, 0, .3, .03, .5))

# ================= Asansör: kapısı aralık. İçinde bir çift çizme ve yanan bir lamba; sahibi son çıkan değil, hiç çıkmayan.
W = .78; o = [put(block((1.7, 1.6, .1), IRON, .004, 0, .015), (0, 0, .08))] + [put(block((.36, 1.5, .05), PY, .006, 1, .01), (-.57 + k * .38, 0, .15)) for k in range(4)]
for x in (-W, W):
    for y in (-W + .05, W - .05): o.append(put(block((.1, .1, 2.35), IRON, .002, 0, .012), (x, y, 1.27)))
for z in (.3, 1.25, 2.4): o += [put(block((1.66, .06, .09), RUST, .002, 0, .01), (0, W - .05, z)), *[put(block((.06, 1.5, .09), RUST, .002, 0, .01), (s * W, 0, z)) for s in (-1, 1)]]
for s in (-1, 1): o += [put(block((.035, 1.62, .06), IRON, 0, 0, 0), (s * W, 0, .78), (t, 0, 0)) for t in (.55, -.55)] + [put(block((.03, .03, 2.05), IRON, 0, 0, 0), (s * W, y, 1.3)) for y in (-.35, .35)]
o += [put(block((.03, .03, 2.05), IRON, 0, 0, 0), (x, W - .05, 1.3)) for x in (-.5, -.17, .17, .5)] + [put(block((1.8, 1.7, .08), RUST, .006, 1, .012), (0, 0, 2.5), (.02, .015, 0)), beam((-.8, 0, 2.6), (.8, 0, 2.6), .14, .14)]
o += chain([(0, 0, 2.62), (.05, 0, 2.95), (.35, -.12, 2.72), (.7, -.3, 2.6)], RUST, .18, .022) # Kopmuş zincir tavanda yatar
gate = [put(block((.05, .04, 1.75), RUST, 0, 0, .006), (x, 0, 1.02)) for x in (0, .22, .44, .66)] + [put(block((.76, .035, .06), RUST, 0, 0, .006), (.34, .0, z)) for z in (.25, 1.05, 1.82)]
o += move(gate, (-W + .06, -W + .04, .06), (0, 0, -.95))
for s in (0, 1): o += [put(block((.12, .28, .1), HIDE, .003, 0, .025), (.28 + s * .2, .1 + s * .06, .23), (0, 0, .1 - s * .3)), put(lathe([(.07, .22), (.075, .4), (.085, .44), (.07, .43)], HIDE, 7, .004), (.28 + s * .2, .18 + s * .06, 0))]
ll, fl = lamp((-.25, .25, .37), 1.05); add("asansor", o, ll, icicles((-.8, -.8, 2.44), (.8, -.8, 2.44), 7, .42, .035), icicles((.84, -.7, 2.44), (.84, .7, 2.44), 4, .35, .03), mound(.3, .1, .6, .5, .1, z=2.53), mound(.75, -.7, .35, .3, .14), sicak=((-.25, .1, .5), .5)); glow("asansor", fl)

# ================= Bir anda bırakılan aletler: çay devrilirken donmuş
mug = [lathe([(.05, 0), (.055, .1), (.045, .1), (.04, .02)], BRASS, 8, 0), tube([(V((.05, 0, .08)), .008), (V((.095, 0, .06)), .008), (V((.05, 0, .025)), .008)], BRASS, 4)]
tin = [put(block((.3, .2, .1), IRON, .002, 0, .012), (0, 0, .05)), put(block((.3, .2, .02), IRON, .002, 0, .006), (0, .16, .12), (1.2, 0, 0)), put(orb(.07, CLOTH, 1, .008, scale=(1.3, .9, .5)), (-.05, 0, .1)), put(block((.08, .07, .05), WAX, .004, 0, .01), (.08, 0, .11))]
add("kazma_yigini", put(block((.55, .42, .32), PX, .01, 1, .015), (.0, .28, .17), (0, 0, .15)), strap(.0, .01, 4, .01), pickaxe((-.42, -.25, .02), (.42, .12, .4)), pickaxe((.15, -.55, .045), (1.5, .06, -1.1)), shovel((.62, .1, .0), (-.28, -.2, .4)), helmet((-.12, .26, .33), (0, 0, .5)), move(mug, (.2, .22, .4), (0, 1.1, .3)), tube([(V((.28, .2, .39)), .03), (V((.36, .17, .3)), .022), (V((.38, .16, .12)), .016), (V((.385, .16, .0)), .03)], CLOTH, 5), move(tin, (-.55, .35, 0), (0, 0, .4)), put(orb(.07, HIDE, 1, .004, scale=(1, 1.5, .6)), (.28, -.2, .04)), mound(-.1, -.12, .5, .3, .06), stones(3, .3, -.5, .03, .3))

# ================= Donmuş işçi: mektubunu okurken dondu. Yüzü sakin; mektup eve yazılmış, hiç postalanmamış.
lt = carve(put(block((.24, .012, .3), PAPER, .003, 0, 0), (0, 0, 0)), TABLET, (0, -.006, 0), (.21, 0, 0), (0, 0, .27), (0, -1, 0))
body = miner((.13, -.36, 1.12), (-.13, -.36, 1.12), 0, -.3) + move([lt], (0, -.41, 1.16), (-.75, 0, 0))
sheath = [crystal((x, y, -.04), (x * 1.0, y * 1.0, 1), l, r, ICE if k % 2 else FROZE, 5) for k, (x, y, l, r) in enumerate(((-.3, -.16, .62, .15), (.3, -.1, .8, .16), (.2, .24, 1.05, .2), (-.24, .22, .9, .19), (.02, -.3, .42, .13), (-.44, .06, .45, .12), (.45, .16, .5, .12)))]
add("donmus_isci", body, sheath, icicles((-.32, -.2, 1.16), (-.18, -.34, 1.08), 4, .22, .022), icicles((.32, -.2, 1.16), (.18, -.34, 1.08), 4, .22, .022), icicles((-.1, -.14, 1.5), (.1, -.14, 1.5), 3, .16, .018), mound(0, 0, .62, .5, .09), put(orb(.1, SNOW, 1, .01, scale=(1.3, 1, .5)), (-.22, .02, 1.42)), put(orb(.1, SNOW, 1, .01, scale=(1.3, 1, .5)), (.22, .02, 1.42)), soguk=((0, -.5, .3), .3))

# ================= Ateş varili: vardiyanın ısındığı yer. Buz ona kadar gelmiş, halka olup durmuş.
o = [lathe([(.30, .06), (.31, .1), (.325, .45), (.31, .82), (.30, .86), (.27, .84), (.27, .7)], RUST, 12, .008), strap(.28, .318, 12, .05, IRON), strap(.6, .32, 12, .05, IRON)]
for k in range(8): a = k * .785 + .2; o.append(put(block((.09, .03, .05), VOID, 0, 0, 0), (math.cos(a) * .315, math.sin(a) * .315, .2 + (k % 2) * .24), (0, 0, a + 1.57)))
o += [put(orb(.26, COAL, 1, .05, 7, (1, 1, .4)), (0, 0, .76)), beam((-.2, .1, .72), (.22, -.12, 1.0), .07), beam((.12, .2, .7), (-.1, -.22, .98), .06)] + [put(block((.13, .13, .1), ROCK, .01, 0, .01), (math.cos(a) * .24, math.sin(a) * .24, .03)) for a in (.5, 2.6, 4.7)]
o += [put(orb(.06, HIDE, 1, .004, scale=(1, .5, 1.5)), (.2, -.3, .78), (.2, 0, .3)), beam((-.75, .35, .05), (-.25, .62, .08), .1), beam((-.7, .52, .07), (-.32, .35, .16), .09)]
o += [crystal((math.cos(a) * .78, math.sin(a) * .78, -.05), (-math.cos(a) * .5, -math.sin(a) * .5, 1), R(.12, .26), .07, FROZE, 5) for a in [k * .62 + R(-.1, .1) for k in range(7)]]
add("ates_varili", o, sicak=((0, -.0, 1.12), 1.3)); glow("ates_varili", flame((.02, .04, .98), 1.15), flame((.15, -.08, .92), .8), flame((-.15, -.04, .92), .9), flame((-.02, -.17, .9), .6), [put(block((.06, .02, .03), FIRE, 0, 0, 0), (math.cos(k * .785 + .2) * .325, math.sin(k * .785 + .2) * .325, .2 + (k % 2) * .24), (0, 0, k * .785 + 1.77)) for k in range(8)])

# ================= Vardiya kulübesi (3 x 2.5): defterde son vardiyanın adları var, çıkış saati yok. Işığı hâlâ yanar.
def shack():
    w, d, h = 1.42, 1.12, 1.75; o = [put(block((3.0, 2.5, .16), ROCK, .03, 2, .03), (0, 0, .06))]
    for x in (-w, w):
        for y in (-d, d): o.append(beam((x, y, .1), (x, y, h + (.32 if y < 0 else 0)), .16))
    def plank_wall(a, b, z0, z1, n, out, skip=()): # Dikey tahtalar
        a, b = V((*a, 0)), V((*b, 0)); t = (b - a) / n; r = math.atan2(t.y, t.x); r_ = []
        for k in range(n):
            if k in skip: continue
            c = a + t * (k + .5); top = z1(c) + R(-.03, .02); r_.append(put(block((t.length * .97, .06, top - z0), PZ, .008, 0, .01), (c.x + out[0] * R(-.012, .012), c.y + out[1] * R(-.012, .012), (z0 + top) / 2), (0, 0, r)))
        return r_
    hz = lambda c: h + .16 - .16 * c.y / d
    o += plank_wall((-w, -d), (w, -d), .14, hz, 11, (0, -1), (2, 3, 4, 7, 8)) + plank_wall((w, -d), (w, d), .14, hz, 9, (1, 0), (3, 4)) + plank_wall((-w, -d), (-w, d), .14, hz, 7, (-1, 0)) + plank_wall((-w, d), (w, d), .14, hz, 4, (0, 1))
    s = 2 * w / 11; x0, x1 = -w + 2 * s, -w + 5 * s # Pencere: x0-x1; kapı: 7-8. tahtalar
    o += [put(block((x1 - x0, .06, .52), PX, .006, 1, .01), ((x0 + x1) / 2, -d, .4)), put(block((x1 - x0, .06, .42), PX, .006, 1, .01), ((x0 + x1) / 2, -d, 1.78))]
    o += [beam((x0 - .04, -d - .05, .7), (x1 + .04, -d - .05, .7), .12, .07, "P"), beam((x0 - .04, -d - .05, 1.55), (x1 + .04, -d - .05, 1.55), .09, .07, "P"), beam(((x0 + x1) / 2, -d - .04, .7), ((x0 + x1) / 2, -d - .04, 1.55), .05, .04, "P"), beam((x0, -d - .04, 1.13), (x1, -d - .04, 1.13), .05, .04, "P")]
    dx0 = -w + 7 * s; o += [quad((dx0, -d + .1, .14), (dx0 + 2 * s, -d + .1, .14), (dx0 + 2 * s, -d + .1, 1.7), (dx0, -d + .1, 1.7), DIP, (0, -1, 0)), beam((dx0 - .03, -d - .03, .1), (dx0 - .03, -d - .03, 1.72), .09), beam((dx0 + 2 * s + .03, -d - .03, .1), (dx0 + 2 * s + .03, -d - .03, 1.72), .09), beam((dx0 - .1, -d - .03, 1.74), (dx0 + 2 * s + .1, -d - .03, 1.74), .11)]
    door = [put(block((.17, .045, 1.5), PZ, .005, 0, .008), (.09 + k * .175, 0, .78)) for k in range(3)] + [put(block((.52, .03, .08), IRON, 0, 0, .006), (.26, -.035, z)) for z in (.4, 1.2)]; o += move(door, (dx0, -d - .04, .1), (0, 0, -.62)) # Aralık kapı
    y3, y5 = -d + 2 * d / 9 * 3, -d + 2 * d / 9 * 5; o += [put(block((.06, y5 - y3, .6), PY, .006, 1, .01), (w, (y3 + y5) / 2, .44)), put(block((.06, y5 - y3, .3), PY, .006, 1, .01), (w, (y3 + y5) / 2, 1.72)), beam((w + .05, y3 - .04, .76), (w + .05, y5 + .04, .76), .1, .07, "P"), beam((w + .05, y3 - .04, 1.55), (w + .05, y5 + .04, 1.55), .09, .07, "P")]
    # Çatı: tahta üstünde kalın kar; öne eğimli değil, arkaya akar
    for k in range(6): x = -1.36 + k * .545; o.append(put(block((.53, 2.75, .06), PY, .008, 1, .01), (x, 0, h + .24), (-.143, 0, R(-.01, .01))))
    roof = put(block((3.1, 2.55, .2), SNOW, .05, 3, .06, 1.6), (0, .04, h + .36), (-.143, 0, 0)); o.append(roof)
    o += [put(lathe([(.09, 0), (.09, .75)], IRON, 8, .003), (.95, .5, h + .15), (.05, .04, 0)), put(lathe([(.17, 0), (.03, .12)], RUST, 8, 0), (.98, .47, h + .95)), put(lathe([(.14, 0), (.12, .05)], RUST, 8, 0), (.95, .5, h + .42))]
    sign = [carve(put(block((1.05, .05, .3), PX, .006, 1, .012), (0, 0, 0)), BAND, (0, -.03, 0), (.95, 0, 0), (0, 0, .22), (0, -1, 0))]; o += move(sign, (-.52, -d - .13, 1.93), (.12, .05, 0)) # Tabela bir çivide sallanmış
    list_ = carve(put(block((.26, .02, .36), PAPER, .003, 0, 0), (0, 0, 0)), TABLET, (0, -.01, 0), (.23, 0, 0), (0, 0, .33), (0, -1, 0)); o += move([list_], (-1.2, -d - .05, 1.2), (0, .04, 0)) # Vardiya listesi
    o += [put(block((.5, .34, .1), ROCK, .02, 0, .02), (dx0 + s, -d - .3, .03)), put(orb(.42, SNOW, 2, .06, 3, (1.4, .8, .7)), (-1.3, -1.12, .0)), mound(1.25, .95, .5, .42, .4), mound(-1.3, .7, .45, .6, .35)]
    return o, (x0, x1, y3, y5, w, d)
o, (x0, x1, y3, y5, w, d) = shack()
add("kulube", o, icicles((-1.45, -1.33, 2.12), (1.45, -1.33, 2.12), 10, .42, .035), icicles((1.6, -1.1, 2.1), (1.6, 1.1, 1.85), 6, .35, .03), sicak=((-.6, -1.75, 1.0), .75))
glow("kulube", quad((x0, -d - .005, .72), (x1, -d - .005, .72), (x1, -d - .005, 1.55), (x0, -d - .005, 1.55), FIRE, (0, -1, 0)), quad((w + .01, y3, .78), (w + .01, y5, .78), (w + .01, y5, 1.55), (w + .01, y3, 1.55), FIRE, (1, 0, 0)))

# ================= Kapsül sandığı: hiç ateşlenmedi; kimse ikinci bir çöküşe cesaret edemedi
box = [put(block((.8, .05, .13), PX, .005, 0, .01), (0, s * .27, z)) for s in (-1, 1) for z in (.08, .23, .38)] + [put(block((.05, .52, .13), PY, .005, 0, .01), (s * .38, 0, z)) for s in (-1, 1) for z in (.08, .23, .38)] + [quad((-.38, -.26, .28), (.38, -.26, .28), (.38, .26, .28), (-.38, .26, .28), CORD, (0, 0, 1))]
box[2] = carve(box[2], BAND, (0, -.295, .38), (.7, 0, 0), (0, 0, .11), (0, -1, 0))
sticks = [tube([(V((-.3 + k * .085, -.17 + (k % 2) * .02, .34 + (k % 3) * .01)), .034), (V((-.3 + k * .085 + R(-.01, .01), .17, .345)), .034)], CLOTH, 6) for k in range(8)] + [tube([(V((-.22, .1, .42)), .034), (V((-.05, -.12, .42)), .034)], CLOTH, 6)]
fuse = [tube([(V((.3, -.1, .36)), .009), (V((.42, -.2, .5)), .009), (V((.5, -.36, .3)), .009), (V((.45, -.5, .02)), .009), (V((.2, -.55, .015)), .009), (V((.05, -.42, .015)), .009), (V((-.2, -.5, .015)), .009)], CORD, 4)]
add("dinamit", box, sticks, fuse, put(block((.84, .3, .04), PX, .006, 1, .01), (-.12, .42, .2), (1.15, 0, .1)), [put(orb(.12, FROZE, 1, .02, 6, (1.4, .8, .5)), (.24, .06, .4)), mound(-.3, .3, .32, .22, .1), mound(.32, -.3, .26, .18, .06)], [rivet((x, -.3, z)) for x in (-.36, .36) for z in (.08, .23, .38)])

# ================= Buz köprüsü (X boyunca 4 m, eni 1.7): çöken galerinin üstünde donmuş dalga. Halatı sonradan gelenler gerdi.
bm = bmesh.new(); NX, prof = 11, [(-.85, .0), (-.5, .02), (0, .03), (.5, .02), (.85, 0)]; tops_, lows = [], []
for i in range(NX):
    x = -2.05 + 4.1 * i / (NX - 1); t = abs(x) / 2.05; pinch = 1 - .16 * (1 - t) - .05 * noise.noise(V((x * 2, 3, 0))); th = .30 + .85 * t ** 2.2
    tops_.append([bm.verts.new((x, y * pinch * (1 + .04 * noise.noise(V((x * 3, y, 0)))), z + .02 * noise.noise(V((x * 2, y * 2, 5))) * (0 < i < NX - 1))) for y, z in prof]); lows.append([bm.verts.new((x, y * pinch * .72, -th * (1 + .3 * noise.noise(V((x * 2.5, y * 2.5, 9)))))) for y, _ in prof])
for i in range(NX - 1):
    for k in range(4): bm.faces.new((tops_[i][k], tops_[i + 1][k], tops_[i + 1][k + 1], tops_[i][k + 1])); bm.faces.new((lows[i][k], lows[i][k + 1], lows[i + 1][k + 1], lows[i + 1][k]))
    for k in (0, 4): bm.faces.new((tops_[i][k], lows[i][k], lows[i + 1][k], tops_[i + 1][k]))
for i in (0, NX - 1): bm.faces.new(tops_[i] + lows[i][::-1])
br = picture(make(bm, SHOW, 0, sharp=26), IS_EL, (.35, 0, .02), (0, -1.35, 0), (1.35, 0, 0), (0, 0, 1)) # Altta, yüzeye uzanan el
o = [br] + [icicle((x, s * .72, -.12), R(.35, .85), R(.05, .09), ICE if k % 2 else FROZE) for s in (-1, 1) for k, x in enumerate((-1.4, -.9, -.45, .05, .5, 1.0, 1.45))]
for s in (-1, 1):
    for x in (-1.8, 1.8): o.append(beam((x, s * .72, -.1), (x + R(-.05, .05), s * .76, .82), .11))
    o.append(tube([(V((-1.8, s * .76, .7)), .022), (V((-.9, s * .74, .5)), .022), (V((0, s * .73, .42)), .022), (V((.9, s * .74, .5)), .022), (V((1.8, s * .76, .7)), .022)], CORD, 5)); o += icicles((-1.0, s * .74, .5), (1.0, s * .74, .48), 5, .16, .015)
add("buz_koprusu", o, soguk=((0, 0, -.5), .5))

# ================= Sarkaç lamba: savrulurken dondu; zinciri hâlâ yana eğik durur. (Alev raporda.)
o = [put(block((.6, .6, .14), ROCK, .02, 1, .03), (0, 0, .05)), beam((0, 0, .0), (0, 0, 2.75), .19), beam((-.25, 0, 2.62), (1.12, 0, 2.66), .16, .16), beam((0, 0, 1.95), (.62, 0, 2.58), .12), put(lathe([(.03, -.09), (.03, .09)], RUST, 6, 0), (.92, 0, 2.52), (1.57, 0, 0))]
T0, tl = V((.92, 0, 2.5)), .72; sw = V((tl * .82, .0, -tl * .82)) ; LP = V((.92, 0, 2.5)) + V((.60, -.12, -.92)) # 33 derece
o += chain([T0, T0 + (LP - T0) * .68], RUST, .16, .016); ll, fl = lamp(LP, 1.15, (-.1, -.56, 0))
o += [icicle(tuple(T0 + (LP - T0) * t), .2, .022) for t in (.2, .4, .58)] + [put(orb(.1, FROZE, 1, .02, 6, (1, 1, .7)), T0)]
add("sarkac_lamba", o, ll, icicle((LP.x, LP.y, LP.z - .2), .3, .05), icicles((-.2, -.08, 2.54), (.8, -.08, 2.56), 5, .28, .028), mound(-.1, -.2, .42, .34, .16), tag(0, -.11, 1.3), sicak=(tuple(LP), .9)); glow("sarkac_lamba", fl)
print("sarkac alev (Blender):", [round(c, 2) for c in LP])

# ================= Fener: vardiya yolu direği. Alev merkezi (0.62, 0, 2.14). Yağı donmaz: loncanın sırrı.
ll, fl = lamp((.62, 0, 2.14), 1.25)
o = [put(block((.6, .6, .18), ROCK, .025, 1, .03), (0, 0, .06)), beam((0, 0, 0), (.01, 0, 2.72), .15, None, "T", .01, 2), beam((-.16, 0, 2.66), (.74, 0, 2.7), .1, .11), beam((0, 0, 2.18), (.4, 0, 2.64), .08), strap(.55, .115, 4, .07), strap(2.3, .115, 4, .07), link((.62, 0, 2.63), (0, 0, 1), (0, 1, 0), .13, .09, .011, RUST, 7)]
o += [carve(put(block((.34, .03, .22), PX, .003, 0, .006), (.02, -.1, 1.62), (0, -.06, 0)), LABEL, (.02, -.11, 1.62), (.3, 0, 0), (0, 0, .2), (0, -1, 0)), carve(put(block((.32, .03, .1), PX, .003, 0, .006), (.1, -.1, 1.42), (0, .1, 0)), BAND, (.1, -.11, 1.42), (.3, 0, 0), (0, 0, .08), (0, -1, 0))]
o += pickaxe((-.16, -.22, .1), (-.2, .1, .3), .95) + icicles((-.1, -.05, 2.62), (.5, -.05, 2.64), 4, .2, .022) + [mound(.1, -.2, .4, .3, .16), mound(-.15, .15, .3, .28, .12), put(block((.24, .16, .16), BRASS, .003, 0, .02), (.3, .16, .17), (0, 0, .4))]
add("fener", o, ll, sicak=((.62, 0, 2.14), .85)); glow("fener", fl)

# ================= Kayıplar köşesi: kask içinde mum. Her kask bir ad; birinin mumu yeni sönmüş.
o = [put(block((.8, .5, .14), ROCK, .025, 1, .03), (0, .05, .05))]; f = []
o += helmet((0, .02, .12), (0, 0, .2), 1.15, False) + candle(0, .02, .13, .045, .27) + helmet((-.33, -.1, .04), (.06, 0, -.5), .95, False) + candle(-.33, -.1, .08, .04, .15) + helmet((.36, .0, .06), (0, .1, .8), .95, False) + candle(.36, 0, .06, .04, .17, False)
f += [flame((0, .02, .47), .5), flame((-.33, -.1, .30), .42)]
o += candle(.12, -.24, .1, .035, .02) + candle(-.12, -.28, .06, .035, .02) + [spill((0, -.27, .03), .09)]; f += [flame((.12, -.24, .2), .36), flame((-.12, -.28, .16), .34)]
o += move([carve(put(block((.36, .03, .26), PX, .004, 0, .008), (0, 0, .13)), TABLET, (0, -.015, .13), (.32, 0, 0), (0, 0, .23), (0, -1, 0))], (.02, .3, .1), (-.18, 0, .05)) + letter((.3, -.3, .02), (0, 0, .4))
add("mumlar", o, mound(-.4, .22, .3, .2, .08), icicles((-.35, -.2, .1), (.35, -.2, .1), 4, .07, .015), sicak=((0, -.12, .5), .5)); glow("mumlar", f)

# ================= Moloz
add("moloz_0", chunk(0, 0, .16, (.55, .42, .34)), chunk(.38, -.12, .1, (.3, .26, .22), ICE), stones(5, .1, -.2, .03, .4), mound(-.2, .1, .4, .3, .1))
add("moloz_1", crystal((-.2, 0, .1), (1, .3, .28), .8, .17, ICE), crystal((.1, .25, .04), (-.6, .5, .3), .5, .11, FROZE), stones(6, .1, -.2, .03, .4, FROZE), chunk(-.32, -.15, .09, (.3, .3, .2)))
add("moloz_2", beam((-.62, -.12, .1), (.55, .2, .22), .19), beam((-.3, .35, .08), (.45, -.38, .1), .16), chunk(.05, .2, .1, (.35, .3, .22)), stones(4, .1, -.3, .03, .35), mound(-.2, .15, .42, .24, .14), helmet((.42, -.05, .24), (.3, .2, 0), .9)) # Çöken destek; altında sahibi yok
add("moloz_3", put(orb(.44, COAL, 2, .06, 4, (1.1, .85, .34)), (0, 0, 0)), [pebble((R(-.5, .5), R(-.45, .45), .05), R(.05, .11), COAL) for _ in range(9)], crystal((.1, -.1, .08), (.3, -.3, 1), .26, .07, FROZE, 5), mound(-.15, .2, .3, .2, .16)) # Ayıklanmayı bekleyen cevher
add("moloz_4", chunk(-.1, .05, .17, (.5, .4, .32), ICE), chunk(.26, .2, .1, (.32, .32, .2)), chunk(.05, -.05, .42, (.3, .26, .2)), stones(5, 0, -.25, .03, .4), icicle((.35, -.25, .05), .5, .07), letter((-.35, -.3, .02), (0, 0, .7)))

# ================= Kemer (~5 m): ocak ağzı. Kiriş ortadan çatlamış, kırığı buz tutuyor; üstünde lonca levhası.
o = []
for s in (-1, 1):
    o += [put(block((1.2, 1.15, .28), ROCK, .04, 1, .04), (s * 2.4, 0, .12)), beam((s * 2.55, -.28, .1), (s * 2.42, -.28, 3.7), .3, None, "T", .02, 3), beam((s * 2.5, .28, .1), (s * 2.4, .28, 3.7), .28, None, "T", .02, 3), beam((s * 2.28, 0, 2.4), (s * 1.45, 0, 3.62), .22, None, "T", .015, 2)]
    o += [put(block((.44, .92, .1), RUST, .004, 0, .012), (s * 2.47, 0, z)) for z in (.95, 3.1)] + [put(chunk(0, 0, 0, (.75, .85, .8)), (s * 2.95, .05, .42), (0, 0, R(0, 3))), put(chunk(0, 0, 0, (.5, .7, .6)), (s * 3.0, .1, 1.05)), put(chunk(0, 0, 0, (.42, .5, .5)), (s * 2.95, .05, 1.6), (0, .2, 0))]
    o += icicles((s * 1.0, -.2, 3.68), (s * 2.7, -.2, 3.72), 7, .8, .055) + [crystal((s * 2.05, -.35, .02), (-s * .3, -.3, 1), .8, .16, ICE), crystal((s * 2.25, -.5, .02), (-s * .5, -.4, 1), .5, .12, FROZE), mound(s * 2.6, -.5, .6, .36, .28)]
o += [beam((-2.95, 0, 3.86), (-.05, 0, 3.72), .36, .74, "T", .025, 3, .03, math.pi / 2), beam((.05, 0, 3.72), (2.95, 0, 3.88), .36, .74, "T", .025, 3, .03, math.pi / 2)]
o += [crystal((-.12, -.1, 3.9), (.1, -.1, -1), 1.15, .24, ICE), crystal((.16, .1, 3.9), (-.05, .1, -1), .8, .2, FROZE), put(orb(.42, ICE, 2, .06, 4, (1.15, 1.1, .6)), (0, 0, 3.86))] + [put(chunk(0, 0, 0, s_), p, (R(-.1, .1), R(-.1, .1), R(0, 3))) for p, s_ in (((-1.9, .05, 4.2), (1.0, .7, .45)), ((-.95, .0, 4.12), (.8, .7, .4)), ((1.2, .05, 4.18), (.95, .75, .45)), ((2.1, 0, 4.24), (.8, .7, .5)), ((-1.45, .05, 4.52), (.7, .6, .4)))]
lev = carve(put(block((1.15, .06, .5), RUST, .004, 1, .012), (0, 0, 0)), PARCEL, (0, -.03, 0), (.62, 0, 0), (0, 0, .62), (0, -1, 0)); o += move([lev], (-.95, -.44, 3.22), (.06, .16, 0)) + chain([(-1.4, -.4, 3.75), (-1.42, -.43, 3.42)], RUST, .16, .017) + chain([(-.5, -.4, 3.72), (-.48, -.43, 3.55)], RUST, .16, .017)
add("kemer", o, soguk=((0, -.3, 3.3), .7))

# ================= Kutsal gök buzu: sökülünce ocağı donduran blok. Hâlâ kızağında, zinciri gergin; yukarı çekiyor.
bk = put(block((1.15, 1.0, 1.2), ICE, .05, 3, .1, 1.7), (0, 0, .98), (.03, -.05, .12)); o = [bk, *[beam((s * .42, -.95, .1), (s * .42, .85, .1), .16, .16) for s in (-1, 1)], *[beam((-.62, y, .24), (.62, y, .24), .16, .12) for y in (-.45, .05, .5)], *[tube([(V((s * .42, -.92, .08)), .06), (V((s * .42, -1.08, .16)), .055), (V((s * .42, -1.12, .28)), .045)], TY, 6) for s in (-1, 1)]]
for x in (-.32, .34): o += chain([(x, -.6, .3), (x, -.58, 1.58), (x, .0, 1.66), (x, .5, 1.58)], RUST, .25, .024)
o += [carve(put(block((.34, .05, .34), BRASS, .003, 0, .02), (0, -.575, 1.0)), SEAL, (0, -.6, 1.0), (.33, 0, 0), (0, 0, .33), (0, -1, 0)), *[crystal((x, y, z), w_, l, .08, FROZE, 5) for x, y, z, w_, l in ((-.45, -.35, 1.45, (-.5, -.3, 1), .34), (.4, .25, 1.5, (.4, .2, 1), .36), (.5, -.4, .5, (1, -.6, .3), .3), (-.52, .1, .6, (-1, 0, .4), .3))], mound(-.62, -.6, .36, .26, .1), mound(.6, .5, .4, .3, .12)]
add("kutsal_buz", o, soguk=((0, -.35, 1.05), 2.3))
glow("kutsal_buz", vein([(-.18, -.555, .52), (-.32, -.57, .8), (-.22, -.56, 1.08), (-.36, -.55, 1.4), (-.3, -.3, 1.6), (-.08, -.1, 1.625), (.0, .2, 1.62), (.16, .4, 1.6)], .03), vein([(.24, -.55, .5), (.32, -.56, .74), (.24, -.56, 1.2), (.4, -.54, 1.46), (.44, -.2, 1.6)], .026), vein([(.6, -.3, .6), (.62, -.05, .9), (.6, .15, 1.2), (.56, .3, 1.5)], .026))

# ================= Pişirme ve uzak silüetler
_p30 = _k30.split("# ================= Hiç görünmeyen yüzler")[1].split("bake_weighted(list(parts")[0]
_a = "t.data.transform(Matrix.Translation((n % 7 * 14, n // 7 * 14, 0)))"; assert _a in _p30
_p30 = _p30.replace('if kind == "renk" else 4', 'if kind == "renk" else 2') # Kabartma az örnekle temiz çıkar
_p30 = _p30.replace(_a, "kay(t, V((n % 7 * 14, n // 7 * 14, 0)))")
def kay(t, d): # Pişirme dizilişi deseni ve ışığın yerini bozmasın
    t.data.transform(Matrix.Translation(d))
    for name, s in (("kayma", -1), ("nur_soguk", 1), ("nur_sicak", 1)):
        for e in t.data.attributes[name].data: e.vector = V(e.vector) + d * s
exec(compile("#" + _p30, "MDL_030.py", "exec"), globals())
def tri(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)
print("üçgen:", {n: tri(o) for n, o in parts.items()}, sum(map(tri, parts.values())))
if "--olc" in sys.argv: sys.exit()
bake_weighted(list(parts.values()), "maden", 1024 if FAST else 2048, 3 if FAST else 5)
for name, l in lights.items(): parts[name] = join([parts[name], l], name)
# Uzaktaki dev biçimler dokuda yer tutmaz: buz ve kaya karolarının birer noktasını paylaşır.
def tap(part, k=0): p = sorted((p for p in parts[part].data.polygons if p.normal.z > .9 and p.center.z > -.12), key=lambda p: -p.area)[k]; q = [parts[part].data.uv_layers[0].data[l].uv.copy() for l in p.loop_indices]; return sum(q, V((0, 0))) / 3
def side(part): p = max((p for p in parts[part].data.polygons if p.normal.z < .1 and p.center.z < -.3), key=lambda p: p.area); q = [parts[part].data.uv_layers[0].data[l].uv.copy() for l in p.loop_indices]; return sum(q, V((0, 0))) / 3
SPOT = {"kaya": side("zemin_0"), "buz": tap("zemin_6", 3), "buz_acik": tap("zemin_6"), "kar": tap("zemin_10")}
def far(name, *objs):
    flat = []
    def ac(x):
        for y in x: ac(y) if isinstance(y, (list, tuple)) else flat.append(y)
    ac(objs)
    for o in flat:
        while o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers[0])
        sp = SPOT.get(o.data.materials[0].name, SPOT["kaya"]); uv = o.data.uv_layers.new(name="UVMap")
        for d, l in zip(uv.data, o.data.loops): p = o.data.vertices[l.vertex_index].co; d.uv = sp + V((math.sin(p.x * .7 + p.y), math.sin(p.z * .55 + p.y))) * .005
        o.data.materials.clear(); o.data.materials.append(bpy.data.materials["boya"])
    parts[name] = join(flat, name)
def cliff(x, y, w, h, mat=ROCK): o = block((w, w * .8, h), mat, .35, 2, .2, .5, .25); return put(o, (x, y, h / 2), (0, 0, R(0, 1)))
big = lambda x, y, z, l, r, m: icicle((x, y, z), l, r, m)
hf = [beam((s * 2.6, y * 1.6, 5), (s * .7, y * .5, 17), .5, None, "T", 0, 0) for s in (-1, 1) for y in (-1, 1)] + [beam((-s * (2.3 - k * .55), -1.4 + k * .3, 6.5 + k * 3.2), (s * (1.8 - k * .5), -1.3 + k * .3, 9.4 + k * 3.0), .28, None, "T", 0, 0) for k in range(3) for s in (-1, 1)]
wh = [put(sanat.lathe([(1.7, -.12), (1.9, 0), (1.7, .12), (1.5, .1), (1.5, -.1)], IRON, 14, 0), (0, 0, 17.6), (1.57, 0, 0))] + [beam((0, 0, 17.6), (math.cos(a) * 1.6, 0, 17.6 + math.sin(a) * 1.6), .14, None, "T", 0, 0) for a in [k * 1.047 for k in range(6)]]
far("kule_0", cliff(0, 0, 7.0, 5.6), hf, wh, beam((1.5, 0, 17.0), (6.5, 0, 1.0), .16, None, "T", 0, 0), put(block((2.6, 2.2, 2.2), TX, .05, 0, .1), (3.0, 0, 6.6)), [big(x, -2.4, 5, l, .4, ICE) for x, l in ((-2, 3.4), (-.6, 2.2), (1.4, 3.0), (2.6, 1.8))]) # Baş kulesi: çarkı durmuş
far("kule_1", put(cliff(0, 0, 9, 7), (0, 0, 13)), [big(R(-3.6, 3.6), R(-2.5, 2.5), 13.6, R(5, 13), R(.6, 1.3), ICE if k % 2 else FROZE) for k in range(13)], [put(cliff(0, 0, 4, 4), (3.5, 0, 18))]) # Asılı buz yarları
def fall():
    bm = bmesh.new(); rs = []; n = 13
    for j, (z, y) in enumerate(((17, 0), (15.6, -.9), (12, -1.3), (8, -1.5), (4, -1.8), (.5, -2.6), (-1, -3.4))): rs.append([bm.verts.new(((k / (n - 1) - .5) * (5.4 + j * .35), y - .55 * abs(math.sin(k * 1.7 + j * .25)) + (abs(k - 6) / 6) ** 2 * 1.2, z + R(-.3, .3))) for k in range(n)])
    for a, b in zip(rs, rs[1:]):
        for k in range(n - 1): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    o = make(bm, ICE, 0, sharp=25)
    if sum((p.normal.y for p in o.data.polygons)) > 0: o.data.flip_normals()
    return o
far("kule_2", fall(), cliff(-4.4, .8, 4.6, 15), cliff(4.4, .8, 4.4, 18), put(cliff(0, 2.2, 7, 5), (0, 0, 12)), [big(R(-2.4, 2.4), -1.6, 15, R(2, 6), .4, FROZE) for _ in range(6)]) # Donmuş şelale
export(list(parts.values()), "assets/models/MDL_080.glb", 45000)
