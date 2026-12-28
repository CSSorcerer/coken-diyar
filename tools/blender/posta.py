"""2. perde canavarlarının ortak işi (T-F12): mektup, pul, mühür, levha resimleri; ikili atlas; dışa aktarma.
Yasa ormanla aynıdır: soğuk mavi ışık = içinde okunmamış mektup, kehribar = yaşayan birinin yaktığı, yeşil = canavarın gözü."""
import os, tempfile
from sanat import *
import sanat
from iskelet import *
import iskelet
from orman import Dugum, sapka, kap, raf, yer_ver, kabuk, MAVI, KEHRIBAR
from PIL import Image, ImageDraw, ImageFilter, ImageFont

FAST = "--hizli" in sys.argv
R, V = random.uniform, Vector
PUL, MUHUR, LEVHA, EL_YAZISI, ZARF, COCUK, CAN_YAZI, IADE, NO13, KAPAK, LEVHA2, ARMA, SATIR, HALKA, ZARF_ARKA, CIZIK = range(16)
_sheet = [None]
FONT = ROOT / "assets/arayuz/GrenzeGotisch.ttf"
SANS = ROOT / "assets/arayuz/AlegreyaSans-Medium.ttf"

def resimler():
    """4x4 göz: her biri gövdeye izdüşürülen bir hikâye parçası. Saydam yer boyayı olduğu gibi bırakır."""
    if _sheet[0]: return _sheet[0]
    c = 384; sheet = Image.new("RGBA", (c * 4, c * 4), (0, 0, 0, 0)); rnd = random.Random(12)
    F = lambda s, f=FONT: ImageFont.truetype(str(f), s)
    def cell(n, f):
        im = Image.new("RGBA", (c, c), (0, 0, 0, 0)); f(ImageDraw.Draw(im), im); sheet.paste(im, ((n % 4) * c, (n // 4) * c))
    def yazi(d, box, n, ink, lw=5, gap=.3):
        """Okunmayan ama el yazısı gibi duran satırlar."""
        x0, y0, x1, y1 = box; step = (y1 - y0) / n
        for k in range(n):
            y, x, end = y0 + step * (k + .6), x0, x1 if k < n - 1 else x0 + (x1 - x0) * .55
            while x < end:
                w = rnd.uniform(.1, .22) * (x1 - x0); pts = [(x + w * t / 7, y + rnd.uniform(-1, .55) * step * .34) for t in range(8)]
                d.line([q for q in pts if q[0] < x1], fill=ink, width=lw, joint="curve"); x += w + step * gap
    INK, PAPER = (28, 24, 44, 255), (222, 206, 168, 255)
    def pul(d, im): # Tırtıllı pul: borulu mantar ve ucu yanmış damga
        for k in range(9):
            for a, b in ((30 + k * 40, 24), (30 + k * 40, 360), (24, 30 + k * 40), (360, 30 + k * 40)): d.ellipse([a - 17, b - 17, a + 17, b + 17], fill=(232, 222, 192, 255))
        d.rectangle([24, 24, 360, 360], fill=(232, 222, 192, 255)); d.rectangle([54, 54, 330, 330], fill=(62, 92, 122, 255))
        d.pieslice([92, 92, 292, 292], 180, 360, fill=(226, 204, 150, 255)); d.rectangle([168, 190, 216, 290], fill=(236, 226, 196, 255))
        for x, y in ((130, 160), (180, 128), (240, 158)): d.ellipse([x - 14, y - 12, x + 14, y + 12], fill=(62, 92, 122, 255))
        d.arc([150, 150, 460, 460], 170, 290, fill=(24, 20, 34, 235), width=13); d.arc([186, 186, 424, 424], 170, 290, fill=(24, 20, 34, 235), width=9)
    def muhur(d, im):
        pts = [(192 + math.cos(a) * r, 192 + math.sin(a) * r) for a, r in ((math.tau * k / 26, rnd.uniform(142, 178)) for k in range(26))]
        d.polygon(pts, fill=(134, 84, 34, 255)); d.ellipse([74, 74, 310, 310], fill=(98, 56, 22, 255), outline=(206, 150, 72, 255), width=12)
        d.rectangle([128, 140, 256, 250], outline=(224, 172, 92, 255), width=14); d.line([(128, 140), (192, 202), (256, 140)], fill=(224, 172, 92, 255), width=14)
    def levha(d, im): # "LAST POST": oyuk, sol harfi dökülmüş
        for k, (t, s) in enumerate((("LAST", 190), ("POST", 190))):
            d.text((198, -14 + k * 172), t, font=F(s, SANS), fill=(14, 10, 14, 255), anchor="ma", stroke_width=10, stroke_fill=(14, 10, 14, 255)); d.text((202, -10 + k * 172), t, font=F(s, SANS), fill=(226, 210, 170, 255), anchor="ma", stroke_width=6, stroke_fill=(226, 210, 170, 255))
        for _ in range(12): x, y = rnd.uniform(20, 360), rnd.uniform(20, 360); d.line([(x, y), (x + rnd.uniform(-60, 60), y + rnd.uniform(-12, 12))], fill=(0, 0, 0, 0), width=8)
    def levha2(d, im): # Kazınıp üstüne üç kez yeni ad yazılmış yön levhası
        d.text((192, 60), "HOME?", font=F(140), fill=(18, 13, 16, 255), anchor="ma", stroke_width=5); d.text((195, 63), "HOME?", font=F(140), fill=(214, 196, 156, 255), anchor="ma", stroke_width=2)
        for y in (120, 138, 156): d.line([(18, y), (366, y - 14)], fill=(20, 14, 18, 230), width=8)
        d.line([(40, 290), (330, 290)], fill=(214, 196, 156, 255), width=18); d.line([(270, 240), (336, 290), (270, 340)], fill=(214, 196, 156, 255), width=18)
    def zarf(d, im):
        d.rectangle([4, 60, 380, 324], fill=PAPER, outline=(120, 98, 66, 255), width=6); yazi(d, (40, 170, 240, 300), 3, INK, 8); d.rectangle([290, 84, 354, 160], fill=(62, 92, 122, 255), outline=(240, 230, 200, 255), width=6)
        for k in range(3): d.arc([210, 70 + k * 16, 330, 130 + k * 16], 200, 340, fill=(24, 20, 34, 230), width=6)
    def zarf_arka(d, im): d.line([(6, 6), (192, 190), (378, 6)], fill=(120, 98, 66, 255), width=12); d.ellipse([136, 136, 248, 248], fill=(134, 84, 34, 255), outline=(206, 150, 72, 255), width=9)
    def cocuk(d, im): # Çocuk mektubu: ev, güneş, el ele iki kişi
        d.line([(60, 250), (60, 150), (120, 90), (180, 150), (180, 250), (60, 250)], fill=(84, 74, 150, 255), width=13, joint="curve"); d.line([(60, 150), (180, 150)], fill=(84, 74, 150, 255), width=11); d.rectangle([104, 190, 138, 250], outline=(84, 74, 150, 255), width=9)
        d.ellipse([268, 50, 334, 116], fill=(224, 164, 60, 255))
        for k in range(8): a = math.tau * k / 8; d.line([(301 + math.cos(a) * 44, 83 + math.sin(a) * 44), (301 + math.cos(a) * 64, 83 + math.sin(a) * 64)], fill=(224, 164, 60, 255), width=9)
        for x, h in ((234, 150), (306, 190)): d.ellipse([x - 17, h - 17, x + 17, h + 17], outline=INK, width=9); d.line([(x, h + 17), (x, h + 58), (x - 18, 262)], fill=INK, width=9); d.line([(x, h + 58), (x + 18, 262)], fill=INK, width=9); d.line([(x - 34, 212), (x + 34, 212)], fill=INK, width=9)
        d.text((192, 276), "DEAR PAPA", font=F(74), fill=INK, anchor="ma", stroke_width=2)
    def can(d, im):
        d.text((192, 60), "RING ME FOR", font=F(74), fill=(210, 176, 104, 255), anchor="ma", stroke_width=2); d.text((192, 150), "THE LOST", font=F(100), fill=(210, 176, 104, 255), anchor="ma", stroke_width=3)
        for y in (44, 268): d.line([(0, y), (384, y)], fill=(200, 164, 96, 255), width=12)
    def iade(d, im):
        col = (40, 34, 66, 255); d.rectangle([12, 90, 372, 294], outline=col, width=15); d.text((192, 96), "RETURN", font=F(92), fill=col, anchor="ma", stroke_width=3); d.text((192, 186), "TO SENDER", font=F(72), fill=col, anchor="ma", stroke_width=3)
    def no13(d, im):
        d.ellipse([10, 10, 374, 374], fill=(40, 40, 52, 255), outline=(176, 164, 132, 255), width=20); d.text((192, 74), "13", font=F(230), fill=(222, 206, 160, 255), anchor="ma", stroke_width=5)
    def kapak(d, im): # Cildin üstünde ad yeri: "To Mother," ve boş kalan satırlar
        gold = (222, 178, 92, 255); d.rectangle([22, 22, 362, 362], outline=gold, width=12); d.rectangle([46, 46, 338, 338], outline=gold, width=5)
        d.text((192, 76), "To", font=F(76), fill=gold, anchor="ma", stroke_width=2); d.text((192, 138), "Mother,", font=F(92), fill=gold, anchor="ma", stroke_width=2)
        for y in (264, 304): d.line([(80, y), (304, y)], fill=gold, width=7)
    def arma(d, im): # Ulak loncası: iple bağlı koli ve boru
        g = (206, 190, 150, 255); d.ellipse([20, 20, 364, 364], outline=g, width=16); d.rectangle([110, 128, 274, 272], outline=g, width=18); d.line([(192, 128), (192, 272)], fill=g, width=14); d.line([(110, 196), (274, 196)], fill=g, width=14); d.line([(192, 128), (152, 84)], fill=g, width=14); d.line([(192, 128), (232, 84)], fill=g, width=14)
    def halka(d, im):
        for r, w in ((170, 14), (118, 9)): d.ellipse([192 - r, 192 - r, 192 + r, 192 + r], outline=INK, width=w)
        d.text((192, 126), "LOST", font=F(104), fill=INK, anchor="ma", stroke_width=3)
        for k in range(4): y = 60 + k * 86; d.line([(0, y + 14), (60, y - 10), (120, y + 14)], fill=(28, 24, 44, 170), width=8)
    def cizik(d, im):
        for k in range(26): x, y = rnd.uniform(0, 384), rnd.uniform(0, 384); a = rnd.uniform(-.3, .3); d.line([(x, y), (x + math.sin(a) * 90, y + 90)], fill=(8, 7, 12, 200), width=rnd.randint(4, 9))
    for n, f in ((PUL, pul), (MUHUR, muhur), (LEVHA, levha), (LEVHA2, levha2), (ZARF, zarf), (COCUK, cocuk), (CAN_YAZI, can), (IADE, iade), (NO13, no13), (KAPAK, kapak), (ARMA, arma), (HALKA, halka), (ZARF_ARKA, zarf_arka), (CIZIK, cizik)): cell(n, f)
    cell(EL_YAZISI, lambda d, im: yazi(d, (6, 6, 378, 378), 8, INK, 8))
    cell(SATIR, lambda d, im: yazi(d, (4, 120, 380, 260), 1, (92, 206, 255, 255), 16, .16))
    path = pathlib.Path(tempfile.mkdtemp()) / "posta.png"; sheet.save(path); _sheet[0] = str(path); return _sheet[0]

def damga(m, cell, at, n, up, w, h=None, derin=.12, guc=1.0, don=0.0, yuz=.2, tekrar=None):
    """Resmi `at` noktasına, `n` yönünden bakınca düz görünecek biçimde boyaya izdüşürür (üçgen harcamaz). don: resim düzleminde dönüş."""
    d = Dugum(m); c, hgt = d.boya(); n = V(n).normalized(); right = V(up).cross(n).normalized(); u = n.cross(right)
    right, u = right * math.cos(don) + u * math.sin(don), u * math.cos(don) - right * math.sin(don); h = h or w
    geo = d.nt.nodes.new("ShaderNodeNewGeometry"); rel = d.n("ShaderNodeVectorMath", "SUBTRACT", i0=geo.outputs["Position"], i1=V(at)).outputs[0]
    dot = lambda a, b: d.n("ShaderNodeVectorMath", "DOT_PRODUCT", i0=a, i1=V(b)).outputs["Value"]
    x = d.M("ADD", d.M("DIVIDE", dot(rel, right), w), .5); y = d.M("ADD", d.M("DIVIDE", dot(rel, u), h), .5)
    inside = lambda q: d.M("MULTIPLY", d.M("GREATER_THAN", q, .004), d.M("LESS_THAN", q, .996))
    near = d.M("LESS_THAN", d.M("ABSOLUTE", dot(rel, n)), derin); face = d.M("GREATER_THAN", dot(geo.outputs["Normal"], n), yuz)
    if tekrar: x, y = d.M("FRACT", d.M("MULTIPLY", x, tekrar)), d.M("FRACT", d.M("MULTIPLY", y, tekrar)); box = 1.0
    else: box = d.M("MULTIPLY", inside(x), inside(y))
    t = d.nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(resimler(), check_existing=True); t.extension = 'CLIP'
    uv = d.com(d.M("DIVIDE", d.M("ADD", x, cell % 4), 4.0), d.M("DIVIDE", d.M("ADD", y, 3 - cell // 4), 4.0)); d.nt.links.new(uv, t.inputs[0])
    a = d.M("MULTIPLY", d.M("MULTIPLY", t.outputs[1], box), d.M("MULTIPLY", d.M("MULTIPLY", near, face), guc))
    # Boyanın lekesi resmin üstünde de kalsın: yeni yapıştırılmış gibi durmaz.
    worn = d.X(.45, t.outputs[0], d.X(1.0, t.outputs[0], d.n("ShaderNodeVectorMath", "SCALE", i0=c, i3=3.2).outputs[0], "MULTIPLY"))
    return d.bitir(d.X(a, c, worn), d.M("ADD", hgt, d.M("MULTIPLY", a, .35)))

def golgesiz(m):
    """Dinlenirken kapalı duran iç yüz: pişen köşe gölgesi onu karartmasın."""
    nt = m.node_tree; e = nt.nodes[m["renk"]]; mix = e.inputs["Color"].links[0].from_node; nt.links.new(mix.inputs[6].links[0].from_socket, e.inputs["Color"]); return m

def levha(pts, mat, front, back):
    """İnce, iki yüzlü yaprak: pts sırayla kenar noktaları (Vector), kalınlık front/back kadar."""
    bm = bmesh.new(); a = [bm.verts.new(V(p) + V(front)) for p in pts]; b = [bm.verts.new(V(p) + V(back)) for p in pts]
    bm.faces.new(a); bm.faces.new(list(reversed(b)))
    for k in range(len(pts)): n = (k + 1) % len(pts); bm.faces.new((a[k], b[k], b[n], a[n]))
    return make(bm, mat, 0, sharp=40)

def yaprak(rows, mat, kalin=.006):
    """Eğri kâğıt ya da kumaş: satır satır noktalar; iki yüzlü, kenarı kapalı."""
    bm = bmesh.new(); n, m = len(rows), len(rows[0]); P = [[V(p) for p in r] for r in rows]; S = []
    for s in (1, -1):
        g = []
        for i in range(n):
            l = []
            for j in range(m):
                du = P[i][min(j + 1, m - 1)] - P[i][max(j - 1, 0)]; dv = P[min(i + 1, n - 1)][j] - P[max(i - 1, 0)][j]; q = du.cross(dv)
                l.append(bm.verts.new(P[i][j] + (q.normalized() if q.length > 1e-9 else V((0, 0, 1))) * s * kalin))
            g.append(l)
        S.append(g)
    A, B = S
    for i in range(n - 1):
        for j in range(m - 1): bm.faces.new((A[i][j], A[i][j + 1], A[i + 1][j + 1], A[i + 1][j])); bm.faces.new((B[i][j], B[i + 1][j], B[i + 1][j + 1], B[i][j + 1]))
    rim = [(0, j) for j in range(m)] + [(i, m - 1) for i in range(1, n)] + [(n - 1, j) for j in range(m - 2, -1, -1)] + [(i, 0) for i in range(n - 2, 0, -1)]
    for (i, j), (k, l) in zip(rim, rim[1:] + rim[:1]): bm.faces.new((A[i][j], B[i][j], B[k][l], A[k][l]))
    return make(bm, mat, 0, sharp=50)

def yay(t, tur, son=4.0): return math.sin(math.tau * t * tur) * math.exp(-t * son)

class Beden:
    """Bir canavarın parçaları. koy(nesne, kemik) boyalı gövdeye, isi(nesne, kemik) parlayan yüzeye ekler."""
    def __init__(self, mid, bones): self.mid, self.arm, self.o, self.g, self.clips = mid, rig(bones), [], [], []; self.arm.name = "iskelet"; self.eklem = dict(iskelet._heads)
    def koy(self, o, how, ring=0): self.o.append(bind(o, how, ring)); return o
    def isi(self, o, how): self.g.append(bind(o, how)); return o
    def klip(self, name, sec, f): self.clips.append((name, sec, f))
    def kapat(self): self.body = join(self.o, "govde_" + self.mid); return self

def pisir(atlas, bodies, size=1024, budget=1600, yogun=None):
    print([sum(len(p.vertices) - 2 for o in [b.body] + b.g for p in o.data.polygons) for b in bodies])
    """Bedenler tek atlası paylaşır: iki canavar, bir indirme."""
    bake([b.body for b in bodies], atlas, size // 2 if FAST else size, 6 if FAST else 14, yogun)
    for b in bodies:
        iskelet._heads.clear(); iskelet._heads.update(b.eklem) # Uzuv çözücü kendi iskeletinin eklemlerini okusun
        for n, sec, f in b.clips: clip(b.arm, n, sec, f)
        export_rig(b.arm, join([b.body] + b.g, "canavar") if b.g else b.body, f"assets/models/{b.mid}.glb", budget)
