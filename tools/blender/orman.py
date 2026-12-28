"""Mantar Ormanı'nın ortak boyaları ve biçimleri (MDL_070 takım, MDL_071 kırıklar).
Ormanın yasası: mantar okunmamış mektupla beslenir. Soğuk mavi ışık nerede güçlüyse orada gömülü mektup vardır;
kehribar ışık ise yaşayan birinin (toplayıcının, evdekinin) yaktığıdır. Parlayan boyayı oyunda boya.gdshaderinc `nur` ile ışıtır."""
import tempfile
from sanat import *
import sanat
from PIL import Image, ImageDraw, ImageFilter

MAVI, KEHRIBAR = "38c4ff", "ff9a18"
R = random.uniform
V = Vector
ZARF, KAPI_NO, YARIK, OK, KALP = 11, 12, 13, 14, 15 # Oyma resmine eklenen gözler

def oyma_ekle(img):
    """MDL_030'un oyma sayfasındaki boş gözlere ormanın resimleri: zarf, kapı levhası, kutu ağzı, yön oku, kazınmış iz."""
    sheet = Image.open(bpy.path.abspath(img.filepath)).convert("L"); c = sheet.width // 4; big = c * 2; rnd = random.Random(70)
    def cell(n, f):
        im = Image.new("L", (big, big), 0); d = ImageDraw.Draw(im); S = lambda p: (p[0] * big, (1 - p[1]) * big)
        f(lambda *p, w=.02, v=255: d.line([S(q) for q in p], fill=v, width=int(w * big), joint="curve"), d, S)
        sheet.paste(im.resize((c, c), Image.LANCZOS).filter(ImageFilter.GaussianBlur(.8)), ((n % 4) * c, (3 - n // 4) * c))
    def zarf(l, d, S): # Kapak kıvrımı, pul, silinmiş adres
        l((.04, .95), (.5, .5), (.96, .95), w=.022, v=170); l((.04, .05), (.42, .56), w=.014, v=110); l((.96, .05), (.58, .56), w=.014, v=110)
        d.ellipse([*S((.42, .58)), *S((.58, .42))], fill=235)
        for k in range(3): l((.12, .32 - k * .09), (.12 + rnd.uniform(.2, .34), .32 - k * .09), w=.018, v=190)
    def kapi(l, d, S): # Lonca rakamı: üç koli, iki çentik
        l((.06, .06), (.94, .06), (.94, .94), (.06, .94), (.06, .06), w=.04)
        for x, y in ((.3, .62), (.6, .62), (.45, .32)): l((x - .1, y - .1), (x + .1, y - .1), (x + .1, y + .1), (x - .1, y + .1), (x - .1, y - .1), (x + .1, y - .1), w=.04)
        l((.76, .25), (.76, .45), w=.05); l((.86, .25), (.86, .45), w=.05)
    def yarik_(l, d, S): # Mektup atılan ağız ve altında lonca arması
        d.rectangle([*S((.1, .86)), *S((.9, .7))], fill=255); l((.06, .92), (.94, .92), w=.02, v=150)
        l((.34, .2), (.66, .2), (.66, .46), (.34, .46), (.34, .2), (.66, .2), w=.035); l((.5, .2), (.5, .46), w=.03); l((.34, .33), (.66, .33), w=.03)
    def ok(l, d, S):
        l((.1, .5), (.86, .5), w=.07); l((.66, .74), (.9, .5), (.66, .26), w=.07)
        for k in range(4): l((.16 + k * .12, .74), (.2 + k * .12, .62), w=.022, v=180)
    def iz(l, d, S): # Biri tırnağıyla saymış, sonra bırakmış
        for k in range(7): x = .14 + k * .11; l((x, .25 + rnd.uniform(-.05, .05)), (x + rnd.uniform(-.02, .02), .8 - (k > 4) * .3), w=.026, v=230)
        l((.08, .35), (.62, .7), w=.026)
    for n, f in ((ZARF, zarf), (KAPI_NO, kapi), (YARIK, yarik_), (OK, ok), (KALP, iz)): cell(n, f)
    path = pathlib.Path(tempfile.mkdtemp()) / "oyma.png"; sheet.save(path); img.filepath = str(path); img.reload()

# ================= Düğüm kısaltmaları
class Dugum:
    def __init__(self, m): self.m, self.nt = m, m.node_tree
    def n(self, kind, op=None, **ins):
        x = self.nt.nodes.new(kind)
        if op: x.operation = op
        for k, v in ins.items():
            s = x.inputs[int(k[1:])]
            if isinstance(v, bpy.types.NodeSocket): self.nt.links.new(v, s)
            else: s.default_value = v
        return x
    def M(self, op, a, b=0.0): return self.n("ShaderNodeMath", op, i0=a, i1=b).outputs[0]
    def S(self, x, a, b):
        r = self.n("ShaderNodeMapRange", i0=x, i1=a, i2=b, i3=0.0, i4=1.0); r.interpolation_type = 'SMOOTHSTEP'; return r.outputs[0]
    def X(self, f, a, b, blend="MIX"):
        x = self.nt.nodes.new("ShaderNodeMix"); x.data_type = "RGBA"; x.blend_type = blend; x.clamp_factor = True
        for s, v in ((x.inputs[0], f), (x.inputs[6], a), (x.inputs[7], b)):
            if isinstance(v, bpy.types.NodeSocket): self.nt.links.new(v, s)
            else: s.default_value = (*v, 1) if hasattr(v, "__len__") and len(v) == 3 else v
        return x.outputs[2]
    def at(self, name): x = self.nt.nodes.new("ShaderNodeAttribute"); x.attribute_name = name; return x.outputs["Vector"]
    def sep(self, v): return self.n("ShaderNodeSeparateXYZ", i0=v).outputs
    def com(self, x, y, z=0.0): return self.n("ShaderNodeCombineXYZ", i0=x, i1=y, i2=z).outputs[0]
    def noi(self, v, s, d=3.0, r=.6): return self.n("ShaderNodeTexNoise", i0=v, i2=s, i3=d, i4=r).outputs[0]
    def vor(self, v, s, edge=False):
        x = self.n("ShaderNodeTexVoronoi", i0=v, i2=s)
        if edge: x.feature = "DISTANCE_TO_EDGE"
        return x
    def ramp(self, f, stops):
        x = self.nt.nodes.new("ShaderNodeValToRGB"); self.nt.links.new(f, x.inputs[0]); r = x.color_ramp
        while len(r.elements) < len(stops): r.elements.new(.5)
        for e, (p, c) in zip(r.elements, stops): e.position = p; e.color = (*c, 1)
        return x.outputs[0]
    def boya(self):
        e, b = self.nt.nodes[self.m["renk"]], self.nt.nodes[self.m["kabartma"]]; self.bump = b.inputs["Normal"].links[0].from_node; self.emit = e
        return e.inputs["Color"].links[0].from_socket, self.bump.inputs["Height"].links[0].from_socket
    def bitir(self, c, h): self.nt.links.new(c, self.emit.inputs["Color"]); self.nt.links.new(h, self.bump.inputs["Height"]); return self.m

def isikli(m):
    """Köşe niteliği 'nur': yakındaki parlak mantarın yüzeye düşen ışığı, dokuya pişer."""
    d = Dugum(m); c, h = d.boya(); n = d.at("nur")
    lit = d.n("ShaderNodeVectorMath", "MULTIPLY", i0=c, i1=n).outputs[0]
    lit = d.n("ShaderNodeVectorMath", "SCALE", i0=lit); lit.inputs[3].default_value = 2.2
    glow = d.n("ShaderNodeVectorMath", "SCALE", i0=n); glow.inputs[3].default_value = .03
    s = d.n("ShaderNodeVectorMath", "ADD", i0=lit.outputs[0], i1=glow.outputs[0]).outputs[0]
    return d.bitir(d.n("ShaderNodeVectorMath", "ADD", i0=c, i1=s).outputs[0], h)

def sapka(m, glow=MAVI, solungac=30, benek=0.0, benek_renk="d8cdb4", benek_nur=False, kenar=0.0, damar=0.0, ic="2a2036", ust_iz=.5):
    """Şapka: 'yer' niteliği (x, y: merkezden kenara 0-1; z: +1 üst, -1 solungaç)."""
    d = Dugum(m); c, h = d.boya(); p = d.at("yer"); x, y, z = d.sep(p); G = linear(glow)
    rad = d.M("SQRT", d.M("ADD", d.M("MULTIPLY", x, x), d.M("MULTIPLY", y, y))); ang = d.M("ARCTAN2", y, x); inv = d.M("DIVIDE", 1.0, d.M("ADD", rad, .001))
    shift = d.at("kayma")
    ring = d.n("ShaderNodeVectorMath", "ADD", i0=d.com(d.M("MULTIPLY", x, inv), d.M("MULTIPLY", y, inv), d.M("MULTIPLY", rad, .35)), i1=shift).outputs[0]
    flat = d.n("ShaderNodeVectorMath", "ADD", i0=d.com(x, y, 0.0), i1=shift).outputs[0]
    fib = d.noi(ring, 9.0, 4.0); under = d.S(z, .1, -.1); top = d.M("SUBTRACT", 1.0, under)
    # Üst: merkezden kenara inen lifler, kenara doğru koyulaşan boya
    c = d.X(d.M("MULTIPLY", d.M("MULTIPLY", d.S(fib, .5, .68), top), ust_iz), c, linear(ic))
    c = d.X(d.M("MULTIPLY", d.M("MULTIPLY", d.S(rad, .35, .95), top), .35), c, (.35, .3, .5), "MULTIPLY")
    h = d.M("SUBTRACT", h, d.M("MULTIPLY", d.M("MULTIPLY", d.S(fib, .5, .68), top), .5))
    if damar: # Işıklı damarlar: beslendiği yazının mürekkebi gibi yürür
        e = d.vor(d.n("ShaderNodeVectorMath", "ADD", i0=flat, i1=d.n("ShaderNodeVectorMath", "SCALE", i0=d.n("ShaderNodeTexNoise", i0=flat, i2=3.0).outputs[1], i3=.35).outputs[0]).outputs[0], 3.2, True).outputs[0]
        v = d.M("MULTIPLY", d.M("MULTIPLY", d.S(e, .07, .012), top), d.M("MULTIPLY", d.S(d.noi(flat, 2.2), .42, .6), damar)); c = d.X(v, c, G); h = d.M("SUBTRACT", h, v)
    if benek:
        w = d.vor(flat, 4.6 if benek < 1 else 6.5); spot = d.M("MULTIPLY", d.S(w.outputs[0], .30, .21), top); core = d.M("MULTIPLY", d.S(w.outputs[0], .20, .08), top)
        c = d.X(spot, c, [q * .35 for q in linear(benek_renk)]); c = d.X(core, c, G if benek_nur else linear(benek_renk)); h = d.M("ADD", h, spot)
    if kenar: # Kenar içten ışır
        k = d.M("MULTIPLY", d.M("MULTIPLY", d.S(rad, .74, .99), top), d.M("ADD", d.M("MULTIPLY", d.S(fib, .35, .6), .75), .25)); c = d.X(d.M("MULTIPLY", k, kenar), c, G)
    # Alt: solungaç yaprakları, aralarından sızan ışık
    gill = d.S(d.M("ABSOLUTE", d.M("SINE", d.M("ADD", d.M("MULTIPLY", ang, solungac / 2), d.M("MULTIPLY", fib, 1.6)))), .25, .8)
    deep = d.X(d.S(rad, .1, 1.0), [q * .30 for q in G], [min(1, q * .95 + .02) for q in G]); lam = d.X(gill, deep, [q * .16 + .012 for q in G])
    c = d.X(under, c, lam); h = d.M("ADD", h, d.M("MULTIPLY", d.M("MULTIPLY", gill, under), 1.4))
    return d.bitir(c, h)

def su_boya(m):
    """Su birikintisi: kıyısı çamur, içi gece göğü; üstünde uzayan soluk ışık çizgileri."""
    d = Dugum(m); c, h = d.boya(); x, y, _ = d.sep(d.at("yer")); rad = d.M("SQRT", d.M("ADD", d.M("MULTIPLY", x, x), d.M("MULTIPLY", y, y)))
    pos = d.n("ShaderNodeVectorMath", "ADD", i0=d.com(d.M("MULTIPLY", x, .5), d.M("MULTIPLY", y, 2.6)), i1=d.at("kayma")).outputs[0]
    n = d.noi(pos, 2.0, 2.0); r = d.M("ADD", rad, d.M("MULTIPLY", d.M("SUBTRACT", d.noi(pos, 3.0), .5), .22))
    sky = d.X(d.S(n, .5, .62), linear("070a18"), linear("1c2a58")); sky = d.X(d.S(n, .63, .68), sky, linear("6f8ed0")); sky = d.X(d.M("MULTIPLY", d.S(d.noi(pos, 4.3, 2.0), .63, .70), .85), sky, linear("2f86b4"))
    c = d.X(d.S(r, .84, .72), c, sky); c = d.X(d.M("MULTIPLY", d.S(r, .92, .84), d.S(r, .72, .80)), c, linear("1b1c28"))
    return d.bitir(c, d.M("MULTIPLY", h, d.S(r, .72, .84)))

def toprak_boya(name="orman_toprak", sar=8.0, ag=1.0):
    """Islak kara toprak, 8 m'de bir kendini sorunsuz yineler ('yer' = desendeki konum). Yosun, çürüyen yaprak ve ışıklı ağ iplikleri boyadır."""
    m = bpy.data.materials.new(name); m.use_nodes = True; m.node_tree.nodes.clear(); d = Dugum(m); L = linear; p = d.at("yer"); x, y, _ = d.sep(p); G = L(MAVI)
    def field(off):
        q = d.n("ShaderNodeVectorMath", "SUBTRACT", i0=p, i1=V((*off, 0))).outputs[0]
        w = d.n("ShaderNodeVectorMath", "ADD", i0=q, i1=d.n("ShaderNodeVectorMath", "SCALE", i0=d.n("ShaderNodeTexNoise", i0=q, i2=1.6, i3=3.0).outputs[1], i3=.55).outputs[0]).outputs[0]
        a, f = d.noi(q, 1.5, 5.0, .65), d.noi(q, 9.0, 4.0, .7)
        c = d.ramp(d.M("ADD", d.M("MULTIPLY", a, .55), d.M("MULTIPLY", f, .45)), [(.34, L("0a090e")), (.47, L("1d1921")), (.57, L("2f2830")), (.72, L("54474c"))]); h = d.M("ADD", d.M("MULTIPLY", a, .4), d.M("MULTIPLY", f, .7))
        wet = d.S(d.noi(q, .8, 3.0), .5, .62); c = d.X(d.M("MULTIPLY", wet, .8), c, (.42, .46, .78), "MULTIPLY") # Suya doymuş çukur
        lv = d.vor(w, 5.2); hue = d.sep(lv.outputs[1]); leaf = d.M("MULTIPLY", d.S(lv.outputs[0], .40, .30), d.S(d.M("ADD", d.M("MULTIPLY", hue[0], .55), d.M("MULTIPLY", d.noi(q, .9, 2.0), 1.0)), .90, .98))
        c = d.X(leaf, c, d.ramp(hue[1], [(0, L("20161a")), (.4, L("4a3022")), (.7, L("66502e")), (1, L("33282e"))])); h = d.M("ADD", h, d.M("MULTIPLY", leaf, .5)) # Çürüyen yaprak
        mz = d.noi(q, 1.15, 5.0, .7); moss = d.S(mz, .53, .62); c = d.X(moss, c, d.ramp(d.noi(q, 30.0, 2.0), [(.3, L("0b1b18")), (.52, L("1d3f36")), (.72, L("4a7256"))])); h = d.M("ADD", h, d.M("MULTIPLY", moss, d.M("ADD", .5, d.noi(q, 30.0, 2.0))))
        net = d.vor(w, .85, True).outputs[0]; net2 = d.vor(w, 2.3, True).outputs[0]; where = d.S(d.noi(q, .55, 2.0), .53, .66)
        v = d.M("MAXIMUM", d.M("MULTIPLY", d.S(net, .020, .003), where), d.M("MULTIPLY", d.S(net2, .022, .003), d.M("MULTIPLY", where, d.S(d.noi(q, 2.0, 2.0), .5, .62)))); v = d.M("MULTIPLY", v, d.S(f, .3, .55))
        halo = d.M("MULTIPLY", d.S(net, .13, .0), where); c = d.X(d.M("MULTIPLY", halo, .22 * ag), c, [g * .16 for g in G]); c = d.X(d.M("MULTIPLY", v, ag), c, [g * .5 for g in G])
        return c, d.M("ADD", h, d.M("MULTIPLY", v, .8))
    F = {(i, j): field((i * sar, j * sar)) for i in (0, 1) for j in (0, 1)}; wx, wy = d.S(x, sar - 2.6, sar - .5), d.S(y, sar - 2.6, sar - .5)
    def blend(k, op): return op(wy, op(wx, F[0, 0][k], F[1, 0][k]), op(wx, F[0, 1][k], F[1, 1][k]))
    lerp = lambda t, a, b: d.M("ADD", d.M("MULTIPLY", a, d.M("SUBTRACT", 1.0, t)), d.M("MULTIPLY", b, t))
    c, h = blend(0, d.X), blend(1, lerp)
    ao = d.n("ShaderNodeAmbientOcclusion"); ao.inputs["Distance"].default_value = .4; ao.samples = 5; ao.only_local = True
    c = d.X(1.0, c, d.ramp(ao.outputs[1], [(0, (.08, .08, .2)), (.55, (.5, .48, .66)), (.95, (1, 1, 1))]), "MULTIPLY")
    e = d.n("ShaderNodeEmission", i0=c); b = d.n("ShaderNodeBump"); b.inputs["Strength"].default_value = .75; b.inputs["Distance"].default_value = .06; m.node_tree.links.new(h, b.inputs["Height"])
    s = d.n("ShaderNodeBsdfDiffuse"); m.node_tree.links.new(b.outputs[0], s.inputs["Normal"]); o = d.n("ShaderNodeOutputMaterial", i0=e.outputs[0])
    m["renk"], m["kabartma"], m["cikis"] = e.name, s.name, o.name; sanat._mats[name] = m; return m

def boyalar(crypt):
    """Ormanın boyaları. crypt: MDL_030'un su izi ve oyma eklenen boyası."""
    P = lambda n, *t, **k: isikli(crypt("o_" + n, *t, **k)); moss = dict(moss_color="2f6b56")
    B = dict(
        KOK=P("kok", "120d14", "3a2c34", "75606a", scale=1.7, stroke=(1.4, 1.4, .5), bump=.8, edge=.55, moss=.24, wet=.4, **moss),
        KABUK=P("kabuk", "110d15", "352a34", "6c5a62", scale=1.9, stroke=(1.7, 1.7, .22), bump=.95, edge=.5, moss=.3, drip=.4, **moss),
        TOPRAK=P("topak", "09080f", "1d1826", "3c3344", scale=2.0, bump=.9, edge=.35, moss=.7, low=.3, drip=.4, **moss),
        TAS=P("tas", "161a26", "485062", "9aa2ae", moss=.42, crack=.8, stain="3a4a6a", edge=.7, engrave=True, vary=.3, wet=.5, low=.25, **moss),
        TAHTA=P("tahta", "15100f", "46342c", "8a6e58", scale=1.6, stroke=(.3, 1.6, 1.6), bump=.7, edge=.6, moss=.2, engrave=True, wet=.4, **moss),
        KIREMIT=P("kiremit", "15121c", "41384a", "80707c", scale=1.8, bump=.5, edge=.7, moss=.4, vary=.5, **moss),
        SIVA=P("siva", "34303a", "7c7274", "b8aa9a", scale=1.5, bump=.5, edge=.5, moss=.2, crack=.8, drip=1.0, engrave=True, low=.3, **moss),
        DEMIR=P("demir", "0b0d12", "25272e", "62626a", scale=2.0, stain="a0522a", edge=.9),
        PAS=P("pas", "1c0f0c", "5a3524", "94664a", scale=2.4, bump=.6, edge=.6, engrave=True, moss=.08, **moss),
        KEMIK=P("kemik", "4a4a48", "a19c88", "dcd8c0", scale=3.0, edge=.45, engrave=True, moss=.1, **moss),
        KAGIT=P("kagit", "4e4436", "8c7c60", "c4b490", scale=2.2, edge=.5, engrave=True, bump=.2, stain="6a5a78"),
        KOLI=P("koli", "4a3520", "8f6a40", "c39a62", scale=1.8, edge=.6, engrave=True, moss=.12, **moss),
        IP=P("ip", "3c3322", "85744f", "c0ae82", scale=4.0, edge=.3),
        BEZ=P("bez", "1a1c26", "464452", "7e7676", scale=2.0, stroke=(1.6, 1.6, .4), bump=.6, edge=.5, stain="5a4a3a", moss=.12, **moss),
        DERI=P("deri", "1a100c", "583a26", "9a7048", scale=2.0, edge=.7, engrave=True, moss=.08, **moss),
        OT=P("ot", "0b2220", "2c6350", "79ac78", scale=2.6, stroke=(1.6, 1.6, .5), edge=.7, bump=.3),
        SAP=P("sap", "4a4058", "9a8a9c", "ddcfc4", scale=2.0, stroke=(2.4, 2.4, .25), bump=.7, edge=.45, drip=.5, low=.3),
        SAP2=P("sap_koyu", "241a2e", "5e4a62", "a48c98", scale=2.0, stroke=(2.4, 2.4, .25), bump=.7, edge=.45, low=.3, moss=.1, **moss),
        ET=P("et", "7a6c70", "c8bba8", "f2e6cc", scale=2.4, bump=.6, edge=.4, stroke=(2, 2, .4)), # Kırılan mantarın içi
        KARA=P("kara", "030308", "0b0a14", "1c1a28", scale=2.0, edge=.2, bump=.2),
        SU=su_boya(P("su", "0d0b14", "221c2c", "3c3444", scale=2.0, bump=.4, edge=.1)),
        MOR=sapka(P("mor", "2a1434", "693a72", "b87a9e", scale=1.5, edge=.6, bump=.4), benek=.5, kenar=.55),
        MAVIS=sapka(P("mavi", "101c3c", "2a4a7c", "78a4c4", scale=1.5, edge=.6, bump=.4), kenar=.7, damar=.75),
        SOLUK=sapka(P("soluk", "4c4458", "a08e94", "dccbb8", scale=1.5, edge=.5, bump=.4), kenar=.35, damar=.5, ic="6a5468"),
        PASLI=sapka(P("pasli", "2c160e", "74452a", "bd8c5c", scale=1.5, edge=.6, bump=.5), glow=KEHRIBAR, kenar=.4, ic="3c1a10"),
        BENEKLI=sapka(P("benekli", "1c1030", "4a2c62", "8a5c94", scale=1.4, edge=.6, bump=.4), benek=1.0, benek_nur=True, kenar=.5))
    B["YER"] = toprak_boya()
    # Düz ışıyan boya: iplik, damla, gözenek.
    for n, c in (("NUR", MAVI), ("KOR", KEHRIBAR)): B[n] = paint("o_" + n.lower(), c, c, c, edge=0, bump=.05)
    return B
INCE = dict(o_topak=.7, o_kagit=1.5, o_kemik=1.4, o_mor=1.1, o_mavi=1.1, o_soluk=1.1, o_pasli=1.15, o_benekli=1.05, o_nur=.3, o_kor=.3, o_kara=.4, o_ip=.8, o_demir=1.1, o_pas=1.15, o_deri=1.4, o_tas=1.05, o_ot=.9, orman_toprak=1.0, o_su=.8, o_koli=1.35, o_et=1.1)

# ================= Biçimler
def yer_ver(o, vals): o.data.attributes.new("yer", 'FLOAT_VECTOR', 'POINT').data.foreach_set("vector", [x for v in vals for x in v]); return o
def nur(objs, c, r, hexc=MAVI, guc=1.0):
    """c noktasındaki ışığın yakın yüzeylere düşen payı."""
    g = V(linear(hexc)) * guc; c = V(c)
    for o in objs if isinstance(objs, (list, tuple)) else [objs]:
        a = o.data.attributes.get("nur") or o.data.attributes.new("nur", 'FLOAT_VECTOR', 'POINT')
        for v, d in zip(o.data.vertices, a.data):
            t = max(0, 1 - (v.co - c).length / r); d.vector = V(d.vector) + g * t * t
    return objs
def kap(r, h, mat, sides=12, dalga=.06, sark=0.0, cukur=0.0, isirik=None, halka=(.97, .8, .52, .24), ic=.16, derin=.35, alt=(.6,)):
    """Mantar şapkası, tepesi z=h, kenarı z=0. sark: kenarın aşağı sarkması; cukur: >0 ise huni; isirik: yenmiş dilimin açısı."""
    bm = bmesh.new(); vals = {}; off = R(0, 50); wob = lambda a: noise.noise(V((math.cos(a) * 1.4, math.sin(a) * 1.4, off)))
    prof = [(ic, h * derin, -1)] + [(t, h * derin * .75 - sark * .2, -1) for t in alt] + [ (.93, -sark * .9 - .02 * r, -1), (1.0, -sark, 1)] + [(t, h * ((1 - t ** 2.2) if not cukur else (t ** 1.4 - cukur * (1 - t))) - sark * max(0, (t - .6) / .4) ** 2, 1) for t in halka]
    rings = []
    for t, z, s in prof:
        ring = []
        for k in range(sides):
            a = math.tau * k / sides; w = 1 + dalga * 2 * wob(a) * t; q = t
            if isirik is not None and abs((a - isirik + math.pi) % math.tau - math.pi) < .5 and t > .55: q = .55 + (t - .55) * .25
            v = bm.verts.new((math.cos(a) * r * q * w, math.sin(a) * r * q * w, z + r * dalga * wob(a + 2) * t * t)); vals[v] = (math.cos(a) * q, math.sin(a) * q, s); ring.append(v)
        rings.append(ring)
    top = bm.verts.new((0, 0, h if not cukur else -h * cukur)); vals[top] = (0, 0, 1)
    for a, b in zip(rings, rings[1:]):
        for k in range(sides): bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    for k in range(sides): bm.faces.new((rings[-1][k], rings[-1][(k + 1) % sides], top))
    bm.verts.index_update(); out = [None] * len(vals)
    for v, q in vals.items(): out[v.index] = q
    bm.normal_update()
    if top.link_faces[0].normal.z < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.normal_update(); return yer_ver(kabuk(bm, mat, 62), out)
def kabuk(bm, mat, sharp=40):
    """Yüz yönüne dokunmadan nesne yapar."""
    bmesh.ops.triangulate(bm, faces=bm.faces); bm.normal_update()
    for f in bm.faces: f.smooth = True
    for e in bm.edges: e.smooth = not (e.is_manifold and e.calc_face_angle(0) > math.radians(sharp))
    me = bpy.data.meshes.new("m"); bm.to_mesh(me); bm.free(); me.attributes.new("kayma", 'FLOAT_VECTOR', 'POINT').data.foreach_set("vector", [R(-40, 40) for _ in range(3)] * len(me.vertices))
    me.materials.append(mat); o = bpy.data.objects.new("p", me); bpy.context.scene.collection.objects.link(o); return o
def raf(r, mat, sides=5, kalin=.16):
    """Raf mantarı: duvara yapışık yarım tabla. Sırtı y=0'da, -Y'ye uzanır."""
    bm = bmesh.new(); vals = []; rings = []; off = R(0, 50)
    for t, z, s in ((.2, -kalin * .9, -1), (.9, -kalin * .25, -1), (1.0, 0, 1), (.72, kalin * .3, 1), (.3, kalin * .75, 1)):
        ring = []
        for k in range(sides + 1):
            a = -math.pi * k / sides; w = 1 + .16 * noise.noise(V((math.cos(a) * 1.5, math.sin(a) * 1.5, off)))
            ring.append(bm.verts.new((math.cos(a) * r * t * w, math.sin(a) * r * t * w * .85 + .02 * r, z * r))); vals.append((math.cos(a) * t, math.sin(a) * t, s))
        rings.append(ring)
    c = bm.verts.new((0, .02 * r, kalin * r)); vals.append((0, 0, 1))
    for a, b in zip(rings, rings[1:]):
        for k in range(sides): bm.faces.new((a[k + 1], a[k], b[k], b[k + 1]))
    for k in range(sides): bm.faces.new((rings[-1][k + 1], rings[-1][k], c))
    bm.normal_update()
    if c.link_faces[0].normal.z < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    return yer_ver(kabuk(bm, mat, 62), vals)
def leke_(r, mat, sides=12, rx=1.0, ry=1.0, z=.006, dalga=.3):
    """Yere yatan düzensiz yüzey: su, ışıklı örtü."""
    bm = bmesh.new(); vals = [(0, 0, 1)]; off = R(0, 50); c = bm.verts.new((0, 0, z)); rings = []
    for t in (.6, 1.0):
        ring = []
        for k in range(sides):
            a = math.tau * k / sides; w = 1 + dalga * 2 * noise.noise(V((math.cos(a) * 1.3, math.sin(a) * 1.3, off))) * t; ring.append(bm.verts.new((math.cos(a) * r * rx * t * w, math.sin(a) * r * ry * t * w, z if t < 1 else .001))); vals.append((math.cos(a) * t, math.sin(a) * t, 1))
        rings.append(ring)
    for k in range(sides): n = (k + 1) % sides; bm.faces.new((c, rings[0][k], rings[0][n])); bm.faces.new((rings[0][k], rings[1][k], rings[1][n], rings[0][n]))
    return yer_ver(kabuk(bm, mat, 80), vals)
