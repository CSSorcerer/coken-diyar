"""Dördüncü perdenin ortak boyaları ve biçimleri: pirinç, is, tuğla, kül, yanık kâğıt (MDL_091 takım, MDL_092 kırıklar, MDL_093 tuzaklar).
Hikâye: Posta Müdürü adresi okunmayan mektupları yaktırdı; ısıları saati geri tutan makineyi döndürür. Ocak ve kule aynı makinenin iki katıdır.
Kural: turuncu parlayan her şey yanan bir mektuptur; her saat on ikiye bir dakika kalayı gösterir; kül her yere iner, pirinç silindiği yerde parlar (biri hâlâ bakıyor).
Biçim yardımcıları MDL_030 ve MDL_080'in baş bölümlerindendir (tek kaynak orada). Ateş ayrı yüzey değildir: doygun boya oyunda `nur` ile ışır, ek çizim istemez."""
import sys, pathlib, tempfile
HERE = pathlib.Path(__file__).parent
sys.path.insert(0, str(HERE))
_k30 = (HERE / "MDL_030.py").read_text()
exec(compile(_k30.split("# ================= Zemin:")[0], "MDL_030.py", "exec"), globals())
from PIL import Image, ImageDraw, ImageFilter
random.seed(91); noise.seed_set(91); sanat._mats.clear()

# ================= Oyma: kadran, İADE damgası, sıra numarası, zarf, körük ağzı
KADRAN, IADE, NUMARA, ZARF, OLCEK = 11, 12, 13, 14, 15
ROMA = ["XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
HARF = {"I": [((.5, 0), (.5, 1))], "V": [((0, 1), (.5, 0)), ((.5, 0), (1, 1))], "X": [((0, 0), (1, 1)), ((0, 1), (1, 0))], "R": [((0, 0), (0, 1), (.8, 1), (1, .8), (.8, .52), (0, .5)), ((.45, .5), (1, 0))], "E": [((1, 1), (0, 1), (0, 0), (1, 0)), ((0, .5), (.7, .5))],
    "T": [((0, 1), (1, 1)), ((.5, 1), (.5, 0))], "U": [((0, 1), (0, .2), (.25, 0), (.75, 0), (1, .2), (1, 1))], "N": [((0, 0), (0, 1), (1, 0), (1, 1))], "D": [((0, 0), (0, 1), (.6, 1), (1, .7), (1, .3), (.6, 0), (0, 0))]}
RAKAM = {"0": [((0, 0), (0, 1), (1, 1), (1, 0), (0, 0))], "2": [((0, 1), (1, 1), (1, .5), (0, .5), (0, 0), (1, 0))], "4": [((0, 1), (0, .45), (1, .45)), ((.8, 1), (.8, 0))]}
def _oyma_ekle(img):
    sheet = Image.open(bpy.path.abspath(img.filepath)).convert("L"); c = sheet.width // 4; big = c * 2; rnd = random.Random(91)
    def cell(n, f, blur=.8):
        im = Image.new("L", (big, big), 0); d = ImageDraw.Draw(im); S = lambda p: (p[0] * big, (1 - p[1]) * big)
        f(lambda *p, w=.02, v=255: d.line([S(q) for q in p], fill=v, width=int(w * big), joint="curve"), d, S)
        sheet.paste(im.resize((c, c), Image.LANCZOS).filter(ImageFilter.GaussianBlur(blur)), ((n % 4) * c, (3 - n // 4) * c))
    def yaz(l, s, x, y, w, h, tw, T=lambda p: p, bank=HARF):
        for k, ch in enumerate(s):
            for st in bank[ch]: l(*[T((x + (k + .14 + a * .66) * w / len(s), y + b * h)) for a, b in st], w=tw)
    def kadran(l, d, S): # On ikiye bir var
        for r, w in ((.47, .022), (.33, .01)): d.ellipse([*S((.5 - r, .5 + r)), *S((.5 + r, .5 - r))], outline=255, width=int(w * big))
        for k in range(60): a = math.tau * k / 60; r = .43 if k % 5 else .415; l((.5 + math.sin(a) * r, .5 + math.cos(a) * r), (.5 + math.sin(a) * .46, .5 + math.cos(a) * .46), w=.006 if k % 5 else .016)
        for k, s in enumerate(ROMA):
            a = math.tau * k / 12; wide = .03 * len(s) + .012; ca, sa = math.cos(a), math.sin(a)
            yaz(l, s, -wide / 2, -.03, wide, .062, .011, lambda p: (.5 + sa * .373 + p[0] * ca + p[1] * sa, .5 + ca * .373 - p[0] * sa + p[1] * ca))
        for a, r, w in ((math.tau * 59 / 60, .4, .026), (math.tau * 719 / 720, .25, .042)): l((.5 - math.sin(a) * .07, .5 - math.cos(a) * .07), (.5 + math.sin(a) * r, .5 + math.cos(a) * r), w=w)
        d.ellipse([*S((.455, .545)), *S((.545, .455))], fill=255)
    def iade(l, d, S):
        for m, w in ((.03, .03), (.09, .012)): l((m, .3 + m), (1 - m, .3 + m), (1 - m, .7 - m), (m, .7 - m), (m, .3 + m), (1 - m, .3 + m), w=w)
        yaz(l, "RETURNED", .12, .42, .77, .16, .026)
        for k in range(3): l((.12, .82 + k * .05), (.12 + .76 * rnd.uniform(.5, 1), .82 + k * .05), w=.014, v=170)
        l((.3, .06), (.5, .2), (.7, .06), w=.03); l((.5, .2), (.5, .04), w=.03)
    def numara(l, d, S):
        l((.04, .22), (.96, .22), (.96, .78), (.04, .78), (.04, .22), (.96, .22), w=.03); yaz(l, "0024", .1, .34, .82, .34, .05, bank=RAKAM)
    def zarf(l, d, S):
        l((.03, .95), (.5, .48), (.97, .95), w=.024, v=210); l((.03, .05), (.4, .56), w=.014, v=120); l((.97, .05), (.6, .56), w=.014, v=120)
        for k in range(3): l((.12, .3 - k * .09), (.12 + rnd.uniform(.2, .4), .3 - k * .09), w=.02, v=200)
        d.ellipse([*S((.42, .58)), *S((.58, .42))], fill=235)
    def olcek(l, d, S): # Basınç göstergesi: ibre kırmızı çizginin ötesinde
        d.ellipse([*S((.05, .95)), *S((.95, .05))], outline=255, width=int(.03 * big))
        for k in range(13): a = -2.2 + 4.4 * k / 12; l((.5 + math.sin(a) * .33, .5 + math.cos(a) * .33), (.5 + math.sin(a) * .4, .5 + math.cos(a) * .4), w=.03 if k > 9 else .014)
        l((.5 - math.sin(2.0) * .1, .5 - math.cos(2.0) * .1), (.5 + math.sin(2.0) * .32, .5 + math.cos(2.0) * .32), w=.035); d.ellipse([*S((.44, .56)), *S((.56, .44))], fill=255)
    for n, f in ((KADRAN, kadran), (IADE, iade), (NUMARA, numara), (ZARF, zarf), (OLCEK, olcek)): cell(n, f)
    p = pathlib.Path(tempfile.mkdtemp()) / "oyma.png"; sheet.save(p); img.filepath = str(p); img.reload()
_oyma_ekle(OYMA)

# ================= Boya: kül üste iner, is köşede birikir, kor çatlaktan bakar, yakındaki ateş boyaya işlenir
def ek(m, kul=0.0, is_=0.0, kor=0.0, tugla=0.0, yanik=0.0, ates=0.0, silik=0.0):
    nt = m.node_tree; L = nt.links.new
    def N(kind, op=None, **ins):
        n = nt.nodes.new(kind)
        if op: n.operation = op
        for k, v in ins.items():
            s = n.inputs[int(k[1:])]
            if isinstance(v, bpy.types.NodeSocket): L(v, s)
            else: s.default_value = v
        return n
    M = lambda op, a, b=0.0: N("ShaderNodeMath", op, i0=a, i1=b).outputs[0]
    def S(x, a, b, lo=0.0, hi=1.0): n = N("ShaderNodeMapRange", i0=x, i1=a, i2=b, i3=lo, i4=hi); n.interpolation_type = 'SMOOTHSTEP'; return n.outputs[0]
    def X(f, a, b, blend="MIX"):
        n = nt.nodes.new("ShaderNodeMix"); n.data_type = "RGBA"; n.blend_type = blend; n.clamp_factor = True
        for s, v in ((n.inputs[0], f), (n.inputs[6], a), (n.inputs[7], b)):
            if isinstance(v, bpy.types.NodeSocket): L(v, s)
            else: s.default_value = v
        return n.outputs[2]
    def at(name): n = nt.nodes.new("ShaderNodeAttribute"); n.attribute_name = name; return n.outputs["Vector"]
    emit = nt.nodes[m["renk"]]; bump = nt.nodes[m["kabartma"]].inputs["Normal"].links[0].from_node
    color, height = emit.inputs["Color"].links[0].from_socket, bump.inputs["Height"].links[0].from_socket
    geo = nt.nodes.new("ShaderNodeNewGeometry"); P, Nor = geo.outputs["Position"], geo.outputs["Normal"]; ns = N("ShaderNodeSeparateXYZ", i0=Nor); up = ns.outputs[2]
    pos = N("ShaderNodeVectorMath", "ADD", i0=P, i1=at("kayma")).outputs[0]; ao = next(n for n in nt.nodes if n.type == 'AMBIENT_OCCLUSION').outputs[1]
    noi = lambda s, st=(1, 1, 1), d=3.0: N("ShaderNodeTexNoise", i0=N("ShaderNodeVectorMath", "MULTIPLY", i0=pos, i1=V(st)).outputs[0], i2=s, i3=d).outputs[0]
    def edge_(s, warp=.3):
        n = nt.nodes.new("ShaderNodeTexVoronoi"); n.feature = "DISTANCE_TO_EDGE"; n.inputs["Scale"].default_value = s
        L(N("ShaderNodeVectorMath", "ADD", i0=pos, i1=N("ShaderNodeVectorMath", "MULTIPLY", i0=N("ShaderNodeTexNoise", i0=pos, i2=2.4).outputs[1], i1=V((warp,) * 3)).outputs[0]).outputs[0], n.inputs["Vector"]); return n.outputs[0]
    if tugla: # Tuğla sırası boyaya ve kabartmaya: u duvar boyunca, v yukarı
        p = N("ShaderNodeSeparateXYZ", i0=P); ax, ay = S(M("ABSOLUTE", ns.outputs[0]), .55, .75), S(M("ABSOLUTE", up), .6, .8)
        u = M("ADD", M("MULTIPLY", p.outputs[0], M("SUBTRACT", 1.0, ax)), M("MULTIPLY", p.outputs[1], ax)); v = M("ADD", M("MULTIPLY", p.outputs[2], M("SUBTRACT", 1.0, ay)), M("MULTIPLY", p.outputs[1], ay))
        wob = M("MULTIPLY", M("SUBTRACT", noi(2.2), .5), .05)
        b = N("ShaderNodeTexBrick", i0=N("ShaderNodeCombineXYZ", i0=M("ADD", u, wob), i1=M("ADD", v, wob)).outputs[0], i1=(.55, .55, .6, 1), i2=(1.25, 1.1, 1.0, 1), i3=(0, 0, 0, 1), i4=1.0, i5=.013, i6=.35, i8=.33, i9=.128)
        color = X(1.0, color, b.outputs[0], "MULTIPLY"); joint = b.outputs[1]; color = X(M("MULTIPLY", joint, .9), color, (.012, .010, .014, 1)); height = M("SUBTRACT", height, M("MULTIPLY", joint, 1.2 * tugla))
    if silik: # Elin değdiği pirinç parlar, değmediği yeşerir
        color = X(M("MULTIPLY", S(noi(1.6, d=5.0), .5, .64), .75 * silik), color, (.030, .085, .078, 1)); color = X(M("MULTIPLY", S(noi(7.0, (1, 1, .12)), .60, .72), .4 * silik), color, (.05, .15, .13, 1))
    if yanik: # Kâğıdın kenarı kara, dilinde kor
        n = noi(3.6, d=5.0); color = X(S(n, .50, .60), color, (.010, .007, .006, 1)); color = X(M("MULTIPLY", S(n, .475, .497), S(n, .53, .508)), color, (1.0, .26, .012, 1) if yanik > .7 else (.14, .055, .02, 1))
    if is_:
        soot = M("MULTIPLY", S(M("ADD", noi(1.7, (1, 1, .35), 5.0), M("MULTIPLY", S(ao, .95, .25), .35)), .5, .8), is_); color = X(soot, color, (.007, .006, .009, 1))
    if kor:
        e = edge_(4.2); line = M("MULTIPLY", S(e, .045 * (1 + kor), .004), S(noi(1.8), .44, .56)); deep = S(ao, 1.0, .6, .4, 1.0); line = M("MULTIPLY", line, deep)
        color = X(M("MULTIPLY", S(e, .16, .02), M("MULTIPLY", S(noi(1.8), .42, .6), .6 * min(kor, 1))), color, (.22, .03, .006, 1)); color = X(line, color, (1.0, .30, .018, 1)); height = M("SUBTRACT", height, line)
    if kul:
        lim = .76 - .5 * kul; n = M("ADD", noi(1.4, d=6.0), M("MULTIPLY", S(ao, .95, .3), .22))
        area = M("MULTIPLY", S(n, lim, lim + .14), S(M("ADD", up, M("MULTIPLY", M("SUBTRACT", noi(9.0), .5), .5)), .45, .8))
        ash = X(S(noi(4.2, d=6.0), .36, .64), (.048, .044, .052, 1), (.155, .140, .140, 1)); ash = X(M("MULTIPLY", S(noi(34.0, d=2.0), .60, .68), .7), ash, (.36, .33, .32, 1)); ash = X(M("MULTIPLY", S(noi(29.0, d=2.0), .36, .30), .6), ash, (.012, .010, .012, 1))
        ash = X(S(N("ShaderNodeSeparateXYZ", i0=at("kul_kenar")).outputs[0], .2, 1.0), ash, (.030, .027, .034, 1)); ash = X(1.0, ash, X(S(ao, .2, .95), (.25, .23, .32, 1), (1, 1, 1, 1)), "MULTIPLY"); color = X(M("MULTIPLY", area, .94), color, ash); height = M("ADD", height, M("MULTIPLY", area, .6))
    to = N("ShaderNodeVectorMath", "SUBTRACT", i0=at("nur_sicak"), i1=P).outputs[0]; dist = N("ShaderNodeVectorMath", "LENGTH", i0=to).outputs["Value"]
    lam = N("ShaderNodeVectorMath", "DOT_PRODUCT", i0=N("ShaderNodeVectorMath", "NORMALIZE", i0=to).outputs[0], i1=Nor).outputs["Value"]
    g = M("MULTIPLY", M("DIVIDE", M("ADD", M("MULTIPLY", M("MAXIMUM", lam, 0.0), .75), .25), M("ADD", .2, M("MULTIPLY", M("MULTIPLY", dist, dist), 3.2))), N("ShaderNodeSeparateXYZ", i0=at("nur_guc")).outputs[1])
    gain = N("ShaderNodeVectorMath", "SCALE", i0=V((1.0, .36, .07))); L(g, gain.inputs[3]); lit = X(1.0, X(.12, color, (.5, .5, .5, 1)), gain.outputs[0], "MULTIPLY")
    color = N("ShaderNodeVectorMath", "ADD", i0=color, i1=lit).outputs[0]
    if ates: # Alevin kendisi: göbeği sarı, ucu kızıl; oyunda `nur` ışıtır
        color = X(1.0, X(S(noi(5.0, (1, 1, .5)), .36, .62), (1.0, .22, .010, 1), (1.0, .58, .07, 1)), (1.0, 1.0, 1.0, 1), "MULTIPLY")
    L(color, emit.inputs["Color"]); L(height, bump.inputs["Height"]); return m

ROCK = STONE = ek(crypt("tas", "100d14", "3d3742", "8a7f88", crack=.7, stain="4a2c22", edge=.7, bump=.6, vary=.26, engrave=True), kul=.22, is_=.55)
FLOOR = ek(crypt("zemin", "14111a", "443d4a", "94888e", crack=.85, stain="50301f", edge=.55, bump=.55, vary=.26, engrave=True), kul=.30, is_=.35)
BRICK = ek(crypt("tugla", "1a0d0c", "54302a", "94604c", edge=.5, bump=.5, vary=.15), tugla=1.0, kul=.2, is_=.7)
HOT = ek(crypt("tugla_kor", "1a0d0c", "58291e", "9a5236", crack=.3, edge=.5, bump=.5), tugla=1.0, is_=.5, kor=.6)
DIP = ek(crypt("dip", "050407", "120f16", "2a2430", scale=1.4, bump=.7, edge=.3), is_=.3)
VOID = crypt("karanlik", "020203", "07060a", "120f16", edge=.1, bump=.1)
BRASS = ek(crypt("pirinc", "2c1807", "94601f", "e8b860", scale=1.8, bump=.28, edge=1.0, engrave=True, vary=.12), silik=.55, is_=.4, kul=.10)
GOLD = ek(crypt("pirinc_parlak", "4a2a0c", "b57e30", "ffdc8c", scale=2.2, bump=.2, edge=1.0, engrave=True), is_=.22) # Elin değdiği, silinen yer
COPPER = ek(crypt("bakir", "210c08", "7c3a22", "d88a58", scale=2.0, bump=.25, edge=.95), silik=.8, is_=.45, kul=.1)
IRON = ek(crypt("demir", "08080b", "25242b", "6c6870", scale=2.0, stain="8a4524", edge=.95, engrave=True), kul=.14, is_=.3)
RUST = ek(crypt("pas", "180b08", "4e291c", "94583a", scale=2.4, bump=.6, edge=.7, engrave=True), kul=.12, is_=.4)
TX, TY, TZ = [ek(crypt("ahsap" + n, "120806", "3e1e14", "80482c", scale=1.6, bump=.6, edge=.6, stroke=s, engrave=True), kul=.12, is_=.5) for n, s in (("x", (.25, 1.7, 1.7)), ("y", (1.7, .25, 1.7)), ("z", (1.7, 1.7, .25)))]
PX, PY, PZ = TX, TY, TZ
PAPER = ek(crypt("kagit", "6c604a", "bcae8c", "ece0be", scale=2.0, edge=.35, bump=.15, engrave=True, vary=.2), is_=.25)
HEART_ = ek(crypt("kagit_oz", "2a2218", "6e6048", "a8987a", scale=2.6, stroke=(.5, .5, 5), edge=.3, bump=.7, vary=.3), is_=.5) # Yığının içi: sıkışmış kâğıt kenarları, gölgede
BURN = ek(crypt("kagit_yanik", "4a3a26", "927a54", "c8b488", scale=2.2, edge=.3, bump=.3, engrave=True, vary=.2), yanik=1.0)
CHAR = ek(crypt("komurlesmis", "060507", "1a171c", "4c464c", scale=2.4, edge=.6, bump=.6, engrave=True), kor=.5, kul=.3)
COAL = ek(crypt("komur", "060507", "17141a", "4a434a", scale=2.2, edge=.7, bump=.6), kor=.35, kul=.1)
EMBER = ek(crypt("kor", "120504", "3a0e06", "7a2408", scale=2.0, edge=.2, bump=.7), kor=2.6)
FLAME = ek(paint("alev_boya", "ff7a10", "ffa020", "ffd050"), ates=1.0)
SNOW = ASH = ek(crypt("kul", "2a272e", "55505a", "8c8688", scale=1.0, edge=.2, bump=.4), kul=1.1)
ENAMEL = ek(crypt("mine", "6e6656", "c6bda4", "f4ecd6", scale=1.2, crack=.35, edge=.5, bump=.12, engrave=True), is_=.4)
GLASS = ek(crypt("cam", "141f2c", "3f5e70", "c2d8d4", scale=1.1, crack=.5, edge=1.0, bump=.12, engrave=True), kul=.08)
CLOTH = COAT = ek(crypt("bez", "15161f", "343a50", "6c7890", scale=1.8, bump=.6, edge=.5), kul=.18, is_=.3)
RED = ek(crypt("bez_kizil", "2a0a0c", "6a1f20", "a84a3e", scale=1.8, bump=.6, edge=.5), kul=.12, is_=.3)
HIDE = ek(crypt("deri", "160d09", "4c2c1a", "966038", scale=2.0, edge=.7, engrave=True), kul=.12, is_=.3)
SKIN, FROZE, ICE, SHOW = PAPER, GLASS, GLASS, GLASS
CARD = ek(crypt("koli", "38261a", "866038", "bc9058", scale=1.8, edge=.6, engrave=True), is_=.4, kul=.1)
CORD = ek(crypt("ip", "2e2618", "7a6844", "b8a478", scale=4.0, edge=.3), is_=.3)
WAX = ek(crypt("mum", "6a5434", "b89c6c", "ecd8a8", scale=2.0, edge=.3))
MARBLE = ek(crypt("mermer", "2a3238", "7c8c90", "d0dcd4", crack=.45, edge=.75, stroke=(1, 1, .45), low=.2, drip=.5, engrave=True), is_=.2)
FINE.clear(); FINE.update({WAX.name: 1.3, PAPER.name: 1.5, BURN.name: 1.5, CARD.name: 1.4, ENAMEL.name: 1.5, GOLD.name: 1.35, BRASS.name: 1.05, HIDE.name: 1.2, CORD.name: .8, IRON.name: .85, DIP.name: .4, VOID.name: .3, EMBER.name: .8, FLAME.name: .7, BRICK.name: .85, ASH.name: .7, GLASS.name: 1.0, COAL.name: .8})

# ================= Biçim yardımcıları: MDL_080'inkiler (kül orada kar, taş orada kaya adını taşır)
_k80 = (HERE / "MDL_080.py").read_text()
exec(compile("# =" + _k80.split("# ================= Biçim yardımcıları")[1].split("# ================= RESİM")[0], "MDL_080.py", "exec"), globals())
exec(compile("# =" + _k80.split("# ================= Zemin: köşeler")[1].split("F = \"kaya\"")[0], "MDL_080.py", "exec"), globals())
exec(compile("def patch" + _k80.split("\ndef patch")[1].split("\ndef floor_tile")[0], "MDL_080.py", "exec"), globals())
def flame(p, s=1.0): return put(lathe([(.012, -.1), (.07, -.045), (.078, .0), (.045, .08), (.006, .2)], FLAME, 6, 0), p, (0, R(-.08, .08), R(0, 6)), s)
def letter(p, rot=(0, 0, 0), s=1.0, mat=None, cell=ZARF): return move([carve(put(block((.24, .16, .008), mat or PAPER, .004, 0, 0), (0, 0, 0)), cell, (0, 0, 0), (.24, 0, 0), (0, .16, 0), (0, 0, 1))], p, rot, s)
def sheet_(p, rot=(0, 0, 0), s=1.0, mat=None):
    """Tek yaprak: dört üçgen, köşesi kıvrık; içinde yarım kalmış satırlar."""
    bm = bmesh.new(); vs = [bm.verts.new(q) for q in ((-.12, -.09, .0), (.12, -.09, .012), (.12, .09, .0), (-.12, .09, .03), (0, 0, .006))]
    for k in range(4): bm.faces.new((vs[k], vs[(k + 1) % 4], vs[4]))
    return move([carve(shell(bm, mat or PAPER, 80), TABLET if R(0, 1) < .5 else ZARF, (0, 0, 0), (.24, 0, 0), (0, .18, 0), (0, 0, 1))], p, rot, s)
def heap(x, y, rx, ry, h, n, mat=PAPER, burn=.3, z=0.0, core=None, s=1.0):
    """Mektup yığını: altta sıkışmış öz, üstünde kayan zarflar. burn: yanık payı."""
    o = [put(orb(1, core or (HEART_ if mat is PAPER else mat), 2, .16, 4, (rx * .92, ry * .92, h * .9)), (x, y, z - h * .05))]
    for k in range(n):
        a, d = k * 2.4 + R(-.3, .3), math.sqrt((k + .4) / n); q = V((x + math.cos(a) * d * rx, y + math.sin(a) * d * ry, z + h * max(.02, 1 - d * d) * .9 + .02))
        o += (letter if R(0, 1) < .55 else sheet_)(q, (math.sin(a) * -d * .8 + R(-.25, .25), math.cos(a) * d * .8 + R(-.25, .25), R(0, 6)), s * R(.85, 1.15), BURN if R(0, 1) < burn else PAPER)
    return o
def gear(r, teeth, th, mat, rim=.72, spokes=5, hub=.2, tooth=.13, p=(0, 0, 0), rot=(0, 0, 0), arka=False, seal=None):
    """Dişli, yatık, altı z=0. rim: kasnağın iç yarıçapı (oran); spokes=0 dolu göbek."""
    bm = bmesh.new(); out = []; N_ = teeth * 4; r0 = r * (1 - tooth)
    for k in range(teeth):
        a = math.tau * k / teeth; w = math.tau / teeth
        for f, q in ((0, r0), (.18, r), (.46, r), (.64, r0)): out.append((a + f * w, q))
    ring = lambda f, z: [bm.verts.new((math.cos(a) * f(q), math.sin(a) * f(q), z)) for a, q in out]
    e = min(.02, th * .3); A = ring(lambda q: q, 0); lay = [A] + ([ring(lambda q: q, th - e), ring(lambda q: q - e, th)] if r > 1.2 else [ring(lambda q: q, th)]) + [ring(lambda q: r * rim, th)]
    if spokes: lay.append(ring(lambda q: r * rim, th * .15))
    else: lay.append(ring(lambda q: r * (rim - .06), th * .55))
    for a, b in zip(lay, lay[1:]):
        for k in range(N_): bm.faces.new((a[k], a[(k + 1) % N_], b[(k + 1) % N_], b[k]))
    if not spokes: bm.faces.new(lay[-1])
    if arka: bm.faces.new(list(reversed(A)))
    o = [shell(bm, mat, 32)]
    if spokes:
        for k in range(spokes): a = math.tau * k / spokes + .2; l = r * (rim + .04 - hub * .5); o.append(put(block((l, r * .13, th * .7), mat, 0, 0, .012 if r > 1.2 else 0), (math.cos(a) * (r * hub * .5 + l / 2), math.sin(a) * (r * hub * .5 + l / 2), th * .45), (0, 0, a)))
    o.append(lathe([(r * hub, 0), (r * hub, th * 1.15), (r * hub * .72, th * 1.35), (r * hub * .3, th * 1.35)], GOLD if mat is BRASS else mat, 10, 0))
    if seal is not None: carve(o[-1], seal, (0, 0, th * 1.35), (r * hub * 1.5, 0, 0), (0, r * hub * 1.5, 0), (0, 0, 1))
    return move(o, p, rot)
def pipe(pts, r=.07, mat=None, flans=(), sides=7):
    """Boru; flans: yol oranları (0-1) yerine nokta sıraları."""
    pts = [V(p) for p in pts]; mat = mat or COPPER; o = [tube([(p, r) for p in pts], mat, sides)]
    for i in flans:
        a, b = pts[max(i - 1, 0)], pts[min(i + 1, len(pts) - 1)]; o.append(put(lathe([(r * 1.5, -.025), (r * 1.55, 0), (r * 1.5, .025)], BRASS, sides, 0), pts[i], (b - a).to_track_quat('Z', 'Y').to_euler()))
    return o
def bend(a, corner_, b, r=.16, n=3):
    """Dirsek: a -> köşe -> b yolunun yuvarlatılmış noktaları."""
    a, c, b = V(a), V(corner_), V(b); u, w = (a - c).normalized(), (b - c).normalized(); p0, p1 = c + u * r, c + w * r
    return [a] + [((1 - t) ** 2) * p0 + 2 * t * (1 - t) * c + t * t * p1 for t in [k / n for k in range(n + 1)]] + [b]
def wheel(p, r, rot=(1.57, 0, 0), mat=None): # Vana çarkı
    o = [link((0, 0, 0), (1, 0, 0), (0, 1, 0), r * 2, r * 2, r * .13, mat or RED, 9)] + [put(block((r * 1.9, r * .16, r * .12), mat or RED, 0, 0, 0), (0, 0, 0), (0, 0, a)) for a in (.3, .3 + 2.094, .3 + 4.188)] + [orb(r * .2, GOLD, 1, 0)]
    return move(o, p, rot)
def clock(p, r, rot=(1.57, 0, 0), mat=None, cell=KADRAN, sides=13): # Yüzü yerel +Z; dik duvar için rot 1.57
    o = [lathe([(r * 1.12, -.05), (r * 1.18, 0), (r * 1.14, .05), (r * 1.0, .055), (r * .97, .025), (r * .3, .025)], mat or BRASS, sides, 0), put(lathe([(r * .98, 0), (r * .98, .03), (r * .5, .034)], ENAMEL, sides, 0), (0, 0, 0))]
    carve(o[1], cell, (0, 0, .03), (r * 1.96, 0, 0), (0, r * 1.96, 0), (0, 0, 1)); return move(o, p, rot)
def brickbox(x, y, z0, z1, w, d, mat=None, taper=0.0, cuts=1): return put(block((w, d, z1 - z0), mat or BRICK, .012, cuts, .025, 3.0, taper), (x, y, (z0 + z1) / 2))
def coals(n, x, y, z, w, d=None, r=(.04, .09), mat=None): return [pebble((x + R(-w, w), y + R(-(d or w), d or w), z), R(*r), mat or COAL) for _ in range(n)]
def ashfall(x, y, rx, ry, h=.05, z=0.0):
    """Kül: rüzgârın bıraktığı üç dilli yığın; kenarı tırtıklı ve isli (yere karışsın), sırtı açık."""
    k = R(0, 90); n = 16; bm = bmesh.new(); top = bm.verts.new((R(-.1, .1), R(-.1, .1), 1)); rs = []
    for f, hz in ((.42, .78), (.8, .3), (1.0, 0)):
        rs.append([])
        for j in range(n): a = math.tau * j / n; u = V((math.cos(a), math.sin(a), k)); w = 1 + .42 * noise.noise(u * 1.5) + (.2 * noise.noise(u * 5) if f > .5 else 0) + (.10 * (-1) ** j * R(.2, 1) if f == 1 else 0); rs[-1].append(bm.verts.new((u.x * f * w, u.y * f * w, hz)))
    for j in range(n): bm.faces.new((top, rs[0][j], rs[0][(j + 1) % n])); [bm.faces.new((a[j], b[j], b[(j + 1) % n], a[(j + 1) % n])) for a, b in zip(rs, rs[1:])]
    o = shell(bm, ASH, 80); o.data.attributes.new("kul_kenar", 'FLOAT', 'POINT').data.foreach_set("value", [1 - v.co.z for v in o.data.vertices])
    for v in o.data.vertices: v.co.x *= rx; v.co.y *= ry; v.co.z *= h
    return put(o, (x, y, z), (0, 0, R(-.4, .4)))
def vent(x, y, z, w, h, n=4): # Ateşin göründüğü ızgaralı ağız; yüzü -Y
    o = [quad((x - w / 2, y + .05, z), (x + w / 2, y + .05, z), (x + w / 2, y + .05, z + h), (x - w / 2, y + .05, z + h), EMBER, (0, -1, 0))]
    o += [put(block((w + .14, .1, .07), IRON, 0, 0, .012), (x, y, zz)) for zz in (z - .02, z + h + .02)] + [put(block((.07, .1, h), IRON, 0, 0, .012), (x + s * (w / 2 + .03), y, z + h / 2)) for s in (-1, 1)]
    return o + [put(block((.028, .05, h), IRON, 0, 0, 0), (x - w / 2 + w * (k + .5) / n, y, z + h / 2)) for k in range(n)]

# ================= Pişirme: MDL_030'un tartılı pişiricisi; ışığın ve desenin yeri dizilişle bozulmaz
_p30 = _k30.split("# ================= Hiç görünmeyen yüzler")[1].split("bake_weighted(list(parts")[0].replace('if kind == "renk" else 4', 'if kind == "renk" else 2').replace("t.data.transform(Matrix.Translation((n % 7 * 14, n // 7 * 14, 0)))", "kay(t, V((n % 7 * 14, n // 7 * 14, 0)))")
def kay(t, d):
    t.data.transform(Matrix.Translation(d))
    for name, s in (("kayma", -1), ("nur_soguk", 1), ("nur_sicak", 1)):
        for e in t.data.attributes[name].data: e.vector = V(e.vector) + d * s
def pisir(name, size, samples):
    """parts sözlüğünü tek atlasa pişirir; kabartma yarı boyda saklanır."""
    exec(compile("#" + _p30, "MDL_030.py", "exec"), globals()); bake_weighted(list(parts.values()), name, size, samples)
    p = ROOT / f"assets/textures/{name}_kabartma.png"
    if size > 1024: Image.open(p).convert("RGB").resize((size // 2, size // 2), Image.BOX).save(p, optimize=True)
def tri(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)
