"""Batık şehrin boyası (MDL_090, MDL_093): gelgit izi, tuz, kiremit, mozaik, havada duran su. MDL_030 ve MDL_080'in baş bölümü üstüne kurulur.
Işıyan su: doygun camgöbeği yerler oyunda kendiliğinden parlar (boya.gdshaderinc `nur`), ayrı çizim istemez.
Kullanan betik `exec(baslik(...))` çağırır; buradaki her şey onun ad alanında çalışır."""
import pathlib
HERE = pathlib.Path(__file__).parent

def baslik():
    """Sırayla çalıştırılacak metinler: MDL_080'in ilk yarısı (buzsuz), şehrin boyası, ortak biçimler (donmuş resimler olmadan), denizin biçimleri."""
    s = (HERE / "MDL_080.py").read_text(encoding="utf-8"); on, kalan = s.split("def _buz(ad):")
    return on, BOYA, kalan.split("# ================= Biçim yardımcıları")[1].split("IS_ISCI, IS_KAZMA")[0], SEKIL

BOYA = r'''
def sehir(m, gel=0.0, tuz=0.0, kiremit=0.0, su=0.0, resim=False, h=.62):
    """gel: deniz izi; h boyunun altı ıslak ve yosunlu, izin kendisi midye beyazı. tuz: kuruyan suyun aktığı beyaz izler. kiremit: balık pulu dizisi. su: ışık ağı."""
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
    ns = node("ShaderNodeSeparateXYZ", i0=Nor); up = ns.outputs[2]; ps = node("ShaderNodeSeparateXYZ", i0=P); z = ps.outputs[2]
    at_ = lambda stretch: node("ShaderNodeVectorMath", "MULTIPLY", i0=pos, i1=V(stretch)).outputs[0]
    noi = lambda s, stretch=(1, 1, 1), detail=3.0: node("ShaderNodeTexNoise", i0=at_(stretch), i2=s, i3=detail).outputs[0]
    ao = next(n for n in nt.nodes if n.type == 'AMBIENT_OCCLUSION').outputs[1]
    def vor(s, feature, stretch=(1, 1, 1), warp=0.0):
        p = at_(stretch)
        if warp: p = node("ShaderNodeVectorMath", "ADD", i0=p, i1=node("ShaderNodeVectorMath", "MULTIPLY", i0=node("ShaderNodeTexNoise", i0=pos, i2=2.0).outputs[1], i1=V((warp,) * 3)).outputs[0]).outputs[0]
        n = N("ShaderNodeTexVoronoi"); n.feature = feature; L(p, n.inputs["Vector"]); n.inputs["Scale"].default_value = s; return n
    if kiremit: # Balık pulu: her sıra yarım pul kayar; pulun altı gölgeli, tonu ayrı.
        q = node("ShaderNodeSeparateXYZ", i0=pos); lie = M("GREATER_THAN", M("ABSOLUTE", ns.outputs[0]), M("ABSOLUTE", ns.outputs[1]))
        along = M("MULTIPLY", M("ADD", M("MULTIPLY", q.outputs[1], lie), M("MULTIPLY", q.outputs[0], M("SUBTRACT", 1.0, lie))), kiremit); t = M("MULTIPLY", q.outputs[2], kiremit * 1.75)
        row = M("FLOOR", t); s_ = M("ADD", along, M("MULTIPLY", M("FLOORED_MODULO", row, 2.0), .5)); u = M("SUBTRACT", M("FRACT", s_), .5); v = M("FRACT", t)
        d = M("SQRT", M("ADD", M("MULTIPLY", M("MULTIPLY", u, u), 3.4), M("MULTIPLY", M("SUBTRACT", 1.0, v), M("SUBTRACT", 1.0, v)))) # Pulun ucu aşağıda yuvarlanır
        rim = smooth(d, .80, .98); w = N("ShaderNodeTexWhiteNoise"); L(node("ShaderNodeCombineXYZ", i0=M("FLOOR", s_), i1=row).outputs[0], w.inputs["Vector"])
        color = mix(1.0, color, mix(w.outputs[0], (.50, .56, .66, 1), (1.42, 1.36, 1.22, 1)), "MULTIPLY"); color = mix(M("MULTIPLY", rim, .86), color, (.004, .010, .016, 1))
        color = mix(M("MULTIPLY", smooth(d, .55, .80), M("MULTIPLY", M("SUBTRACT", 1.0, rim), .34)), color, (.42, .58, .56, 1)); height = M("SUBTRACT", height, M("MULTIPLY", rim, 1.0))
    if tuz:
        side = M("SUBTRACT", 1.0, smooth(M("ABSOLUTE", up), .3, .85)); f = M("MULTIPLY", smooth(noi(8.0, (1, 1, .08)), .56, .68), side)
        color = mix(M("MULTIPLY", f, tuz), color, (.62, .72, .68, 1))
        color = mix(M("MULTIPLY", M("MULTIPLY", smooth(noi(3.1, detail=6.0), .56, .72), smooth(ao, .95, .4)), tuz * .8), color, (.66, .76, .72, 1)) # Köşelerde tuz çiçeği
    if gel:
        line = M("ADD", h - .16, M("MULTIPLY", noi(1.7, (1, 1, .2), 4.0), .32)); below = smooth(M("SUBTRACT", line, z), -.015, .05)
        wet = mix(noi(6.0, detail=5.0), (.05, .16, .17, 1), (.22, .42, .36, 1)); color = mix(M("MULTIPLY", below, gel * .82), color, mix(1.0, color, wet, "MULTIPLY"))
        weed = M("MULTIPLY", M("MULTIPLY", smooth(noi(5.0, (1, 1, .28), 5.0), .50, .62), below), smooth(z, h * .95, .0, .35, 1.0)); color = mix(M("MULTIPLY", weed, gel * .85), color, mix(noi(24.0), (.004, .030, .028, 1), (.045, .16, .105, 1)))
        band = M("MULTIPLY", smooth(M("SUBTRACT", line, z), -.05, .0), smooth(M("SUBTRACT", line, z), .16, .03)); c_ = vor(27.0, "F1"); shell_ = M("MULTIPLY", smooth(c_.outputs[0], .42, .30), smooth(noi(4.0), .40, .52))
        color = mix(M("MULTIPLY", M("MULTIPLY", band, shell_), gel), color, mix(smooth(c_.outputs[0], .05, .16), (.05, .07, .08, 1), (.70, .74, .66, 1))); height = M("ADD", height, M("MULTIPLY", M("MULTIPLY", band, shell_), 1.4))
    if su: # Işık ağı iki boyda; akış çizgisi yukarı uzar; derin yerler koyu kalır.
        deep = noi(.62, detail=2.0); color = mix(M("MULTIPLY", smooth(deep, .47, .64), .86), color, (.0045, .055, .085, 1))
        flow = smooth(noi(5.0, (1, 1, .16), 4.0), .52, .70); color = mix(M("MULTIPLY", flow, .5), color, (.10, .62, .60, 1))
        for s, w, g in ((1.5, .085, .8), (3.3, .06, .45)):
            e = vor(s, "DISTANCE_TO_EDGE", (1, 1, .62), .55).outputs[0]; net = M("MULTIPLY", smooth(e, w, .0), smooth(noi(s * .7, detail=2.0), .40, .60)); color = mix(M("MULTIPLY", net, g * su), color, (.42, 1.0, .88, 1)); height = M("ADD", height, M("MULTIPLY", net, .5))
        b = vor(17.0, "F1"); pick = node("ShaderNodeSeparateColor", i0=b.outputs[1]).outputs[0]; r = M("MULTIPLY", smooth(pick, .72, 1.0), .30); d = b.outputs[0]
        color = mix(M("MULTIPLY", M("MULTIPLY", M("LESS_THAN", d, r), smooth(M("DIVIDE", d, M("ADD", r, .001)), .3, .95, .2, 1.0)), .75), color, (.72, 1.0, .94, 1)) # Asılı kalmış kabarcık
        foam = node("ShaderNodeSeparateXYZ", i0=attr("kopuk")).outputs[0]; lace = smooth(M("ADD", M("MULTIPLY", foam, 1.05), M("SUBTRACT", noi(6.5, detail=6.0), .5)), .52, .66)
        color = mix(lace, color, mix(smooth(noi(9.0, (1, .4, .4), detail=5.0), .40, .66), (.10, .44, .50, 1), (.86, .98, .95, 1))); height = M("ADD", height, lace)
    if resim:
        s = node("ShaderNodeSeparateXYZ", i0=attr("resim")); cell = M("FLOOR", M("ADD", s.outputs[2], .5))
        on = M("MULTIPLY", M("GREATER_THAN", s.outputs[2], -.5), smooth(node("ShaderNodeVectorMath", "DOT_PRODUCT", i0=Nor, i1=attr("resim_yon")).outputs["Value"], .1, .4))
        on = M("MULTIPLY", on, M("MULTIPLY", M("LESS_THAN", M("ABSOLUTE", M("SUBTRACT", s.outputs[0], .5)), .496), M("LESS_THAN", M("ABSOLUTE", M("SUBTRACT", s.outputs[1], .5)), .496)))
        u = M("MULTIPLY", M("ADD", s.outputs[0], M("FLOORED_MODULO", cell, 4.0)), .25); v = M("MULTIPLY", M("ADD", s.outputs[1], M("FLOOR", M("DIVIDE", cell, 4.0))), .25)
        t = N("ShaderNodeTexImage"); t.image = PICS; L(node("ShaderNodeCombineXYZ", i0=u, i1=v).outputs[0], t.inputs[0]); a = M("MULTIPLY", t.outputs[1], on)
        if not su: a = M("MULTIPLY", a, smooth(noi(3.4, detail=5.0), .66, .54, .25, 1.0)) # Ayaklar mozaiği yer yer sökmüş
        color = mix(a, color, mix(1.0, t.outputs[0], mix(smooth(ao, .2, .95), (.45, .5, .6, 1), (1, 1, 1, 1)), "MULTIPLY"))
    for at, k, tint in (("nur_soguk", 0, (.10, .86, .84, 1)), ("nur_sicak", 1, (1.0, .50, .14, 1))):
        to = node("ShaderNodeVectorMath", "SUBTRACT", i0=attr(at), i1=P).outputs[0]; dist = node("ShaderNodeVectorMath", "LENGTH", i0=to).outputs["Value"]
        lam = node("ShaderNodeVectorMath", "DOT_PRODUCT", i0=node("ShaderNodeVectorMath", "NORMALIZE", i0=to).outputs[0], i1=Nor).outputs["Value"]
        g = M("MULTIPLY", M("DIVIDE", M("ADD", M("MULTIPLY", lam, .7, True), .3), M("ADD", .22, M("MULTIPLY", M("MULTIPLY", dist, dist), 3.0))), node("ShaderNodeSeparateXYZ", i0=attr("nur_guc")).outputs[k])
        gain = node("ShaderNodeVectorMath", "SCALE", i0=V(tint[:3])); L(g, gain.inputs[3]); lit = mix(1.0, mix(.12, color, (.5, .5, .5, 1)), gain.outputs[0], "MULTIPLY"); color = node("ShaderNodeVectorMath", "ADD", i0=color, i1=lit).outputs[0]
    L(color, emit.inputs["Color"]); L(height, bump.inputs["Height"]); return m
_z = (1, 1, .4)
PAVE = sehir(crypt("doseme", "1d2e36", "50686c", "9cb0a8", crack=.7, stain="2f5a5c", edge=.7, bump=.5, vary=.2, engrave=True), tuz=.35, resim=True) # Cadde taşı: soluk mermer
STONE = sehir(crypt("mermer", "35494f", "8a9c98", "e2e6d8", crack=.45, stroke=_z, edge=.75, bump=.45, vary=.12, engrave=True), gel=1.0, tuz=.7)
WALL = sehir(crypt("siva", "6a4c1c", "bc9040", "ecc87c", crack=.55, stain="7a6a50", edge=.6, bump=.4, vary=.1), gel=1.0, tuz=.9) # Posta sarısı
PALE = sehir(crypt("siva_soluk", "5a666a", "b4bab0", "ecead8", crack=.55, stain="8a9a90", edge=.6, bump=.4, vary=.1), gel=1.0, tuz=.9)
ROOF = sehir(crypt("kiremit", "162c40", "2f5670", "76a4b0", edge=.6, bump=.7, vary=.1), kiremit=4.2, tuz=.4) # Arduvaz mavisi pul çatı
COPPER = sehir(crypt("bakir", "17423e", "3f8a7c", "a4d8c0", scale=1.6, stain="5a3820", stroke=_z, edge=.95, bump=.3, engrave=True), tuz=.3)
BRONZE = sehir(crypt("tunc", "0e2a2c", "2c5c58", "84b8a4", scale=1.8, stain="8a5a28", edge=1.0, bump=.35, engrave=True), gel=.6, tuz=.4)
DIP = crypt("dip", "0a181c", "20383a", "486866", scale=1.4, bump=.7, edge=.35)
SAND = sehir(crypt("kum", "302c24", "66593f", "a5946c", scale=.9, stroke=(.5, 2.4, 1), edge=.25, bump=.5), tuz=.2)
WATER = sehir(crypt("su", "0a5464", "1ba0a4", "6fe4d8", scale=.7, edge=.7, bump=.25), su=1.0, resim=True)
POOL = sehir(crypt("ayna", "06303c", "0e5a66", "3aa8ac", scale=.6, edge=.2, bump=.1), su=.7) # Yerde kalan su: ayna gibi
_wood = dict(scale=1.6, bump=.7, edge=.65)
TX, TY, TZ = [sehir(crypt("direk" + n, "141413", "4a4236", "9a8c74", stroke=s, stain="2c4a4a", **_wood), gel=.7, tuz=.5) for n, s in (("x", (.25, 1.7, 1.7)), ("y", (1.7, .25, 1.7)), ("z", (1.7, 1.7, .25)))]
PX, PY, PZ = [sehir(crypt("tahta" + n, "10203a", "2b4c74", "7c9cb4", stroke=s, engrave=True, vary=.25, **_wood), tuz=.8) for n, s in (("x", (.25, 1.7, 1.7)), ("y", (1.7, .25, 1.7)), ("z", (1.7, 1.7, .25)))] # Lonca mavisi boyalı tahta
IRON = sehir(crypt("demir", "0c1214", "28363a", "6c8080", scale=2.0, stain="8a4a26", edge=.95), gel=.6, tuz=.5)
RUST = sehir(crypt("pas", "1c1410", "5a4030", "a07c5c", scale=2.4, bump=.6, edge=.7, engrave=True), tuz=.4)
BRASS = sehir(crypt("pirinc", "3a2a10", "a87c2c", "f0d078", scale=2.0, edge=.9, stain="2c6a60", engrave=True), tuz=.2)
PAPER = crypt("kagit", "8a8570", "cfc7a8", "f6f0d8", scale=2.0, edge=.3, bump=.15, engrave=True)
CARD = crypt("koli", "4a3520", "9a7344", "c9a268", scale=1.8, edge=.6, engrave=True)
CLOTH = crypt("bez", "7a5c1c", "c49a3c", "f0d484", scale=1.8, edge=.4, bump=.5) # Sarı çizgi
LINEN = crypt("keten", "6c8088", "b8c4c0", "f2f0e2", scale=1.8, edge=.4, bump=.5)
SAIL = crypt("yelken", "50605c", "98a494", "dcdcc4", scale=1.2, edge=.4, bump=.6, stain="4a7a74")
CORD = crypt("ip", "3c3322", "8c7a55", "d0c298", scale=4.0, edge=.3)
WAX = crypt("mum", "7d6a48", "c3b186", "ece0bd", scale=2.0, edge=.3)
SHELL = crypt("midye", "12182a", "34466a", "9ab0c4", scale=3.0, edge=1.0, bump=.5)
PEARL = crypt("sedef", "8a7c84", "c8b8b8", "f8ece4", scale=2.6, edge=.5, bump=.3)
FISH = crypt("balik", "1e4c60", "78aab0", "f0fbf4", scale=3.0, stroke=(3, .8, 1), edge=.8, bump=.3)
FUR = crypt("tuy", "14161c", "34383e", "7a7c7c", scale=4.0, stroke=(1, 1, .4), edge=.4)
KELP = crypt("yosun", "0a1e1a", "1c4438", "4c8266", scale=2.4, stroke=_z, edge=.6, bump=.5)
GLASS = sehir(crypt("pencere_su", "0c5c68", "1fa0a2", "7ce8da", scale=1.4, edge=.3, bump=.1), su=.8, resim=True) # Evlerin içi hâlâ su dolu
VOID = crypt("karanlik", "040c10", "0a1a20", "1c3a40", edge=.1, bump=.15)
FROZE = ROCK = FLOOR = SNOW = SHOW = ICE = STONE; SKIN = HIDE = COAT = COAL = BRONZE # Ortak yardımcıların beklediği adlar
FIRE = light("alev", "ffbe5e")
FINE.clear(); FINE.update({WAX.name: 1.4, PAPER.name: 1.7, CARD.name: 1.4, RUST.name: 1.0, IRON.name: .9, CORD.name: .8, BRASS.name: 1.3, DIP.name: .4, VOID.name: .3, FISH.name: 1.6, PEARL.name: 1.3, SHELL.name: 1.0, FUR.name: 1.4, WATER.name: 1.0, GLASS.name: 1.5, CLOTH.name: 1.0, LINEN.name: 1.0, SAIL.name: .7, KELP.name: .8, BRONZE.name: 1.2, ROOF.name: 1.0, SAND.name: .8})
'''

SEKIL = r'''
def foam(o, f): # f(köşe) -> köpük payı 0..1
    a = o.data.attributes.new("kopuk", 'FLOAT_VECTOR', 'POINT')
    for v, d in zip(o.data.vertices, a.data): d.vector = (max(0, min(1, f(v.co))), 0, 0)
    return o
def cek(cell, objs, c, way, up, size, tone=(1, 22, 34), k=.80, blur=1.0, alpha=.94, lit=None):
    """Suyun içindeki karaltı: gerçek model çizilir, suyun rengine çekilir."""
    sc = bpy.context.scene; cam = bpy.data.cameras.new("c"); cam.type = 'ORTHO'; cam.ortho_scale = size; eye = bpy.data.objects.new("c", cam); sc.collection.objects.link(eye); sc.camera = eye
    w, u = V(way).normalized(), V(up).normalized(); x = u.cross(w).normalized(); eye.matrix_world = Matrix((x, w.cross(x), w)).transposed().to_4x4(); eye.location = V(c) + w * 6
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 6; sc.cycles.use_denoising = False; sc.render.film_transparent = True; sc.render.resolution_x = sc.render.resolution_y = RES; sc.view_settings.view_transform = 'Standard'
    p = str(pathlib.Path(tempfile.mkdtemp()) / "r.png"); sc.render.filepath = p; sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGBA'; bpy.ops.render.render(write_still=True)
    for o in objs: bpy.data.objects.remove(o)
    bpy.data.objects.remove(eye); im = Image.open(p).convert("RGBA").filter(ImageFilter.GaussianBlur(blur)); r, g, b, a = im.split()
    ink = Image.merge("RGB", [ch.point(lambda v, t=t: int(min(255, v * 1.5 * (1 - k) + t * k))) for ch, t in zip((r, g, b), tone)])
    out = Image.merge("RGBA", (*ink.split(), a.point(lambda v: int(v * alpha)))); edge = Image.new("L", im.size, 0); ImageDraw.Draw(edge).rectangle([16, 16, RES - 16, RES - 16], fill=255)
    if lit: # Suyun içinde hâlâ yanan lamba
        g_ = Image.new("L", im.size, 0); ImageDraw.Draw(g_).ellipse([lit[0] - lit[2], lit[1] - lit[2] * 1.25, lit[0] + lit[2], lit[1] + lit[2] * 1.25], fill=255)
        for rgb, bl, q in (((150, 210, 120), 1.5, .75), ((255, 214, 110), .3, 1.0)): m_ = g_.filter(ImageFilter.GaussianBlur(lit[2] * bl)); out = Image.alpha_composite(out, Image.merge("RGBA", (*Image.new("RGB", im.size, rgb).split(), m_.point(lambda v, q=q: int(v * q)))))
    out.putalpha(ImageChops.multiply(out.getchannel("A"), edge.filter(ImageFilter.GaussianBlur(7)))); pics.paste(out, ((cell % 4) * RES, (3 - cell // 4) * RES))
def fish(p, l=.3, yaw=0.0, mat=None, roll=0.0, fat=1.0):
    """Başı +X'e bakan balık."""
    mat = mat or FISH; o = tube([(V((l * .5, 0, 0)), l * .03), (V((l * .4, 0, .0)), l * .12), (V((l * .1, 0, .01 * l)), l * .19), (V((-l * .25, 0, 0)), l * .10), (V((-l * .42, 0, 0)), l * .035)], mat, 5)
    for v in o.data.vertices: v.co.y *= .52 * fat; v.co.z *= 1.15
    fin = lambda pts: (lambda bm: shell((bm.faces.new([bm.verts.new(q) for q in pts]), bm.faces.new([bm.verts.new((q[0], q[1] + .004, q[2])) for q in reversed(pts)]), bm)[2], mat))(bmesh.new())
    return move([o, fin([(-l * .38, 0, 0), (-l * .66, 0, l * .2), (-l * .56, 0, 0), (-l * .66, 0, -l * .17)]), fin([(l * .15, 0, l * .2), (-l * .05, 0, l * .34), (-l * .2, 0, l * .12)])], p, (roll, 0, yaw))
def cat(p, turn, s=1.0):
    """Oturan kedi, -Y'ye bakar; başı yukarıda."""
    o = [put(lathe([(.10, 0), (.13, .05), (.12, .14), (.08, .25), (.05, .31)], FUR, 9, .006), (0, .03, 0), (.12, 0, 0)), put(orb(.075, FUR, 1, .002, scale=(1, 1.02, .92)), (0, -.045, .35))]
    o += [put(sanat.lathe([(.026, 0), (.002, .055)], FUR, 4, 0), (x, -.02, .40), (.15, x * 3, 0)) for x in (-.042, .042)] + [put(orb(.03, FUR, 1, 0), (0, -.115, .345)), put(orb(.008, PEARL, 1, 0), (0, -.143, .352))]
    o += [tube([(V((s_ * .045, -.045, .2)), .026), (V((s_ * .04, -.085, .02)), .024)], FUR, 5) for s_ in (-1, 1)] + [tube([(V((.05, .12, .03)), .028), (V((.17, .1, .025)), .026), (V((.2, -.02, .025)), .022), (V((.13, -.1, .03)), .01)], FUR, 5)]
    return move(o, p, (0, 0, turn), s)
def mussel(p, r, way=None): # İki kabuk, ağzı aralık
    a = shared("midye", 4, lambda: [put(lathe([(.02, 0), (.05, .06), (.04, .12), (.004, .17)], SHELL, 4, .004), scale=(1, .48, 1))])[0]; w = V(way or (R(-.6, .6), R(-.6, .6), 1)); return put(a, p, (w.to_track_quat('Z', 'Y') @ Matrix.Rotation(R(0, 6), 3, 'Z').to_quaternion()).to_euler(), r * 10)
def barn(p, r, way=(0, 0, 1)): return put(shared("kaya_midyesi", 3, lambda: [lathe([(.06, 0), (.035, .05), (.02, .045), (.015, .02)], PEARL, 6, .004)])[0], p, V(way).to_track_quat('Z', 'Y').to_euler(), r * 16)
def crust(n, x, y, z, w, d=None): return [(mussel if k % 3 else barn)((x + R(-w, w), y + R(-(d or w), d or w), z), R(.06, .12)) for k in range(n)]
def starfish(p, r, turn=0.0):
    bm = bmesh.new(); c = bm.verts.new((0, 0, r * .28)); ring_ = [bm.verts.new((math.cos(a) * r * (1 if k % 2 == 0 else .36), math.sin(a) * r * (1 if k % 2 == 0 else .36), .0 if k % 2 else .012)) for k, a in enumerate([math.tau * k / 10 for k in range(10)])]
    for k in range(10): bm.faces.new((c, ring_[k], ring_[(k + 1) % 10]))
    return put(make(bm, PEARL, 0, sharp=25), p, (0, 0, turn))
def kelp(p, l, n=4, lean=None): # Suyun içindeymiş gibi yukarı süzülen yosun: deniz gitti, o bilmiyor
    a = R(0, 6) if lean is None else lean; q = V(p); d = V((math.cos(a), math.sin(a), 0)); s = V((-d.y, d.x, 0)); bm = bmesh.new(); g = []
    for k in range(n + 1): t = k / n; c = q + V((0, 0, l * t)) + d * (.10 * math.sin(t * 5 + a) + .12 * t) * l; w = l * .085 * (1 - t * .85) * (1 + .3 * math.sin(k * 2.4)); tw = s.lerp(d, .5 + .5 * math.sin(t * 4 + a)).normalized(); g.append((bm.verts.new(c - tw * w), bm.verts.new(c + tw * w)))
    for a_, b_ in zip(g, g[1:]): bm.faces.new((a_[0], a_[1], b_[1], b_[0])); bm.faces.new([bm.verts.new(v.co + V((.004, .004, 0))) for v in (b_[0], b_[1], a_[1], a_[0])])
    return shell(bm, KELP)
def drop(p, r, long=1.35): return foam(put(sanat.lathe([(.05, -1.0), (.95, -.15), (.62, .75), (.02, 1.25 * long)], WATER, 5, 0), p, (0, 0, R(0, 6)), r), lambda c: .3)
def dune(x, y, rx, ry, h, turn=0.0, z=0.0): return mound(x, y, rx, ry, h, SAND, 13, turn, z)
def rope(a, b, sag=.0, r=.014, n=4, mat=None): a, b = V(a), V(b); return tube([(a.lerp(b, k / n) + V((0, 0, -sag * 4 * (k / n) * (1 - k / n))), r) for k in range(n + 1)], mat or CORD, 4)
def paper(p, rot, s=1.0): return letter(p, rot, s)
def window(c, w, h, way, blue=True, pic=None, sill=True):
    """Duvarın yüzünde pencere: içi su dolu. c: alt orta; way: dışarı yön (eksenlerden biri)."""
    n = V(way); s = V((-n.y, n.x, 0)); c = V(c); q = lambda u, z, o: c + s * u + V((0, 0, z)) + n * o; bx = lambda u, z, o, sw, sh, sd, m: put(block((sw, sd, sh), m, 0, 0, 0), q(u, z, o), (0, 0, math.atan2(s.y, s.x)))
    pane = quad(q(-w / 2, 0, .006), q(w / 2, 0, .006), q(w / 2, h, .006), q(-w / 2, h, .006), GLASS, n)
    if pic is not None: picture(pane, pic, q(0, h / 2, 0), s * w * 1.0, V((0, 0, max(h, w))), n)
    o = [pane, bx(0, h + .025, .025, w + .14, .06, .07, STONE), bx(0, h / 2, .014, .026, h, .02, PZ), bx(0, h * .6, .014, w, .024, .02, PX)] + [bx(k * (w / 2 + .02), h / 2, .015, .045, h, .05, STONE) for k in (-1, 1)]
    if sill: o.append(bx(0, -.03, .045, w + .16, .05, .11, STONE))
    if blue: # Kanatlar açık; biri menteşesinden sarkık
        for k in (-1, 1): p = put(block((w * .46, .022, h * .98), PZ, .002, 0, 0), (0, 0, 0), (0, R(-.03, .03) if k < 0 else R(-.12, .12), 0)); o.append(put(p, q(k * (w * .74 + .02), h / 2, .035), (0, 0, math.atan2(s.y, s.x) + k * -.12)))
    return o
def slope(poly, mat, way=(0, 0, 1)): # Çatı yüzü
    bm = bmesh.new(); f = bm.faces.new([bm.verts.new(p) for p in poly]); f.normal_update()
    if f.normal.dot(V(way)) < 0: f.normal_flip()
    return shell(bm, mat)
def hip(w, d, z, h, ridge=.45, mat=None, over=.07, x=0.0, y=0.0):
    """Kırma çatı; mahya x boyunca."""
    a, b = w / 2 + over, d / 2 + over; r = max(0, w / 2 - ridge); mat = mat or ROOF; P = lambda u, v, t: (x + u, y + v, z + t); A, B, C, D, E_, F_ = P(-a, -b, 0), P(a, -b, 0), P(a, b, 0), P(-a, b, 0), P(-r, 0, h), P(r, 0, h)
    o = [slope([A, B, F_, E_], mat), slope([B, C, F_], mat), slope([C, D, E_, F_], mat), slope([D, A, E_], mat)]
    cap = [(A, E_), (B, F_), (C, F_), (D, E_), (E_, F_)]; o += [tube([(V(p), .035), (V(q), .035)], COPPER, 4) for p, q in cap] + [put(block((w + over * 2, .05, .05), STONE, 0, 0, 0), P(0, s * b, -.02)) for s in (-1, 1)] + [put(block((.05, d + over * 2, .05), STONE, 0, 0, 0), P(s * a, 0, -.02)) for s in (-1, 1)]
    return o
def chimney(x, y, z, h=.34): return [put(block((.2, .2, h), WALL, .006, 0, .012), (x, y, z + h / 2)), put(block((.27, .27, .05), STONE, .004, 0, .01), (x, y, z + h)), put(lathe([(.055, 0), (.065, .02), (.05, .13)], RUST, 6, .002), (x, y, z + h + .02))]
def wave(W, H, D, picture_=None, mat=None, n=13, seed=0.0, curl=1.0):
    """Asılı dalga: kesiti x boyunca süpürülür; tepesi öne (-Y) devrilirken durmuş. Köpük tepede ve dipte."""
    prof = [(.95, 0), (.93, .28), (.84, .52), (.66, .74), (.36, .92), (.0, 1.0), (-.36, .985), (-.66, .90), (-.86, .77), (-.90, .69), (-.74, .765), (-.46, .80), (-.14, .72), (.10, .54), (.18, .36), (.10, .18), (-.14, .06), (-.46, .0)]
    fr = [0, 0, 0, .0, .08, .16, .30, .46, .78, 1.0, .5, .1, .0, 0, 0, 0, .2, .8]; bm = bmesh.new(); lay = bm.verts.layers.float.new("kf"); rs = []
    for i in range(n):
        x = (i / (n - 1) - .5) * W; e = abs(i / (n - 1) - .5) * 2; row = []; hi = 1 - .16 * e ** 3 + .10 * noise.noise(V((x * .9, seed, 0)))
        for (y, z), f in zip(prof, fr):
            wob = noise.noise(V((x * 1.6, y * 2 + seed, z * 3))); yy = y * D * (1 if y > 0 else curl * (1 + .18 * noise.noise(V((x * 1.3, seed, 7)))))
            v = bm.verts.new((x + .05 * noise.noise(V((x * 3, z * 4, seed))) * (0 < i < n - 1), yy + .07 * wob, z * H * hi + (.05 * wob if z > .05 else 0) + (R(-.09, .06) if f == 1.0 else 0))); v[lay] = f; row.append(v)
        rs.append(row)
    for a, b in zip(rs, rs[1:]):
        for k in range(len(prof) - 1): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    for r in (rs[0], rs[-1]): # Yan kesit: suyun içi
        m = len(prof)
        for k in range(m // 2 - 1): bm.faces.new((r[k], r[k + 1], r[m - 2 - k], r[m - 1 - k]))
    ks = [v[lay] for v in bm.verts]; o = make(bm, mat or WATER, 0, sharp=70); a = o.data.attributes.new("kopuk", 'FLOAT_VECTOR', 'POINT')
    for d, k in zip(a.data, ks): d.vector = (k, 0, 0)
    if "kf" in o.data.attributes: o.data.attributes.remove(o.data.attributes["kf"])
    if picture_: picture(o, *picture_)
    return [o]
def fingers(W, H, D, n, curl=1.0): # Tepeden kopan köpük parmakları ve havada duran damlalar
    o = []
    for k in range(n):
        x = (k + .5 + R(-.3, .3)) / n * W * .92 - W * .46; y, z = -.88 * D * curl, .72 * H; l = R(.14, .34); o.append(foam(tube([(V((x, y + .06, z + .04)), R(.05, .08)), (V((x + R(-.05, .05), y - l * .4, z - l * .35)), .035), (V((x + R(-.05, .05), y - l * .5, z - l)), .008)], WATER, 5), lambda c: 1.0))
        o.append(drop((x + R(-.1, .1), y - l * .5 + R(-.12, .05), z - l - R(.1, .3)), R(.022, .045)))
    return o
'''
