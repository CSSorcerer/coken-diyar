"""3. perde canavarlarının ortak işi (T-F13): plaka, tebeşir, ilahi, kafes levhası resimleri; buz boyası; kırağı; sarkıt.
Ocağın yasası: donma tek anda ve tek yönden geldi. Bu yüzden her bedende buz YANA uzar (+x'e, rüzgâr gibi), dökülen çay havada kalmıştır, alev bile yatık donmuştur.
Kehribar = yaşayan birinin yaktığı (ya da ondan çalınan) ışık, solgun buz = o anda donmuş alev, yeşil = canavarın gözü."""
from posta import *
import posta
from mathutils import Matrix, Euler

PLAKA, OCAK_ZARF, GUNES, VAGON_NO, CETELE, ILAHI, KAPASITE, KART, KUS_ETIKET, KUMPANYA, USTABASI, KIRAGI_, KOL_SAATI, EL_IZI, SU_IZI, CIZIK_ = range(16)
KEHRI, DONUK = "ffb04a", "d4efff"
RUZGAR = V((1, .12, .10)).normalized() # Donmanın estiği yön: her bedende aynı

def resimler():
    c = 384; sheet = Image.new("RGBA", (c * 4, c * 4), (0, 0, 0, 0)); rnd = random.Random(23)
    F = lambda s, f=FONT: ImageFont.truetype(str(f), s)
    def cell(n, f):
        im = Image.new("RGBA", (c, c), (0, 0, 0, 0)); f(ImageDraw.Draw(im)); sheet.paste(im, ((n % 4) * c, (n // 4) * c))
    def orta(d, y, t, s, col, w=2, f=FONT): d.text((192, y), t, font=F(s, f), fill=col, anchor="ma", stroke_width=w, stroke_fill=col)
    PIR, KOYU, TEB = (232, 190, 104, 255), (34, 20, 12, 255), (226, 228, 222, 255)
    def yazi(d, box, n, ink, lw):
        x0, y0, x1, y1 = box; step = (y1 - y0) / n
        for k in range(n):
            y, x, end = y0 + step * (k + .6), x0, x1 if k < n - 1 else x0 + (x1 - x0) * .5
            while x < end:
                w = rnd.uniform(.1, .22) * (x1 - x0); pts = [(x + w * t / 7, y + rnd.uniform(-1, .55) * step * .34) for t in range(8)]
                d.line([q for q in pts if q[0] < x1], fill=ink, width=lw, joint="curve"); x += w + step * .3
    def plaka(d): # Ad satırı kazınmış: kim olduğunu kendi de unuttu, numarası kaldı
        d.ellipse([8, 8, 376, 376], fill=(170, 118, 50, 255), outline=(246, 210, 130, 255), width=20); d.ellipse([172, 30, 212, 70], fill=(10, 8, 12, 255))
        orta(d, 74, "PIT 3", 84, KOYU, 3); orta(d, 160, "No. 23", 96, KOYU, 3)
        for k in range(7): y = 284 + rnd.uniform(-14, 14); d.line([(88, y), (296, y + rnd.uniform(-16, 16))], fill=(250, 220, 150, 255), width=6)
    def zarf(d): # Pulu var, damgası yok: hiç yollanmadı
        d.rectangle([4, 50, 380, 334], fill=(224, 210, 176, 255), outline=(110, 90, 62, 255), width=8); d.rectangle([286, 74, 356, 160], fill=(150, 104, 44, 255), outline=(244, 236, 210, 255), width=7)
        d.text((40, 150), "To Mina,", font=F(80), fill=(28, 24, 44, 255), stroke_width=2); d.text((40, 232), "top of the hill", font=F(56), fill=(28, 24, 44, 255), stroke_width=1)
    def gunes(d): # Gözbağına işlenmiş güneş: at onu hiç görmedi, seyis anlatmak istedi
        g = (255, 206, 92, 255); d.ellipse([122, 122, 262, 262], outline=g, width=16)
        for k in range(26): a = k * .62; r = k * 2.4; d.ellipse([192 + math.cos(a) * r - 8, 192 + math.sin(a) * r - 8, 192 + math.cos(a) * r + 8, 192 + math.sin(a) * r + 8], fill=g)
        for k in range(12):
            a = math.tau * k / 12; r1 = 178 if k % 2 else 146
            for t in (0, .36, .72): d.line([(192 + math.cos(a) * (88 + (r1 - 88) * t), 192 + math.sin(a) * (88 + (r1 - 88) * t)), (192 + math.cos(a) * (88 + (r1 - 88) * (t + .27)), 192 + math.sin(a) * (88 + (r1 - 88) * (t + .27)))], fill=g, width=17)
    def vagon(d):
        orta(d, 10, "TUB 7", 128, TEB, 4, SANS); orta(d, 158, "9 CWT", 84, TEB, 2, SANS); d.line([(20, 276), (364, 276)], fill=TEB, width=12); orta(d, 286, "ICE ONLY", 66, TEB, 2, SANS)
        for _ in range(26): x, y = rnd.uniform(0, 384), rnd.uniform(0, 384); d.line([(x, y), (x + rnd.uniform(-70, 70), y + rnd.uniform(-8, 8))], fill=(0, 0, 0, 0), width=7)
    def cetele(d): # Tebeşir: günler, altında bir söz; son çizgi yarım
        for r in range(2):
            for g in range(3 - r):
                x, y = 22 + g * 122, 16 + r * 104
                for k in range(4): d.line([(x + k * 22, y + rnd.uniform(-5, 5)), (x + k * 22 + rnd.uniform(-5, 5), y + 80)], fill=TEB, width=10)
                d.line([(x - 12, y + 66), (x + 80, y + 14)], fill=TEB, width=10)
        d.line([(270, 122), (274, 160)], fill=TEB, width=10); orta(d, 226, "HOME BY", 84, TEB, 2); orta(d, 300, "SUPPER", 84, TEB, 2)
    def ilahi(d):
        for k, t in enumerate(("BRING", "THEM", "UP")): orta(d, 6 + k * 122, t, 138, (14, 34, 62, 255), 5); d.text((195, 9 + k * 122), t, font=F(138), fill=(226, 246, 255, 255), anchor="ma")
    def kapasite(d):
        d.rectangle([6, 60, 378, 324], fill=(38, 38, 46, 255), outline=(206, 180, 120, 255), width=14); orta(d, 66, "CAGE 1", 78, (232, 206, 140, 255), 2, SANS); orta(d, 144, "MAX 8", 104, (232, 206, 140, 255), 4, SANS); orta(d, 244, "MEN", 66, (232, 206, 140, 255), 2, SANS)
    def kart(d): # Vardiya tahtası
        d.rectangle([4, 4, 380, 380], fill=(30, 26, 26, 255), outline=(150, 112, 64, 255), width=16); orta(d, 14, "SHIFT 3", 78, TEB, 2)
        d.line([(30, 104), (354, 104)], fill=TEB, width=6); d.text((34, 106), "DOWN", font=F(84), fill=TEB, stroke_width=2); d.text((350, 100), "23", font=F(104), fill=PIR, anchor="ra", stroke_width=4)
        d.text((34, 212), "UP", font=F(84), fill=TEB, stroke_width=2); d.text((350, 206), "0", font=F(104), fill=PIR, anchor="ra", stroke_width=4); d.text((40, 318), "whistle: not yet", font=F(44), fill=TEB)
    def etiket(d):
        d.rectangle([4, 30, 380, 354], fill=(222, 204, 160, 255), outline=(96, 70, 40, 255), width=10); orta(d, 40, "IF I", 86, KOYU, 3); orta(d, 128, "STOP", 118, KOYU, 5); orta(d, 246, "RUN", 100, KOYU, 4)
    def kumpanya(d): # Kumpanya arması: maşaya alınmış buz bloğu, üstünde saat
        g = (214, 186, 122, 255); d.ellipse([14, 14, 370, 370], outline=g, width=18); d.rectangle([128, 176, 256, 296], outline=g, width=16); d.line([(128, 176), (164, 146), (290, 146), (256, 176)], fill=g, width=12); d.line([(290, 146), (290, 262), (256, 296)], fill=g, width=12)
        d.line([(192, 60), (96, 150), (120, 236)], fill=g, width=16); d.line([(192, 60), (322, 150), (300, 236)], fill=g, width=16); d.ellipse([160, 36, 224, 100], fill=(20, 16, 20, 255), outline=g, width=10); d.line([(192, 68), (192, 48)], fill=g, width=7); d.line([(192, 68), (206, 76)], fill=g, width=7)
    def usta(d): d.rectangle([4, 110, 380, 274], fill=(150, 104, 46, 255), outline=(248, 214, 140, 255), width=12); orta(d, 134, "FOREMAN", 88, KOYU, 4, SANS)
    def kiragi(d): # Kırağı eğreltisi
        def dal(x, y, a, l, n):
            x1, y1 = x + math.cos(a) * l, y + math.sin(a) * l; d.line([(x, y), (x1, y1)], fill=(232, 247, 255, 235), width=max(3, int(l / 9)))
            if n:
                for t in (.3, .5, .7, .9):
                    for s in (-1, 1): dal(x + (x1 - x) * t, y + (y1 - y) * t, a + s * .95, l * .40 * (1.15 - t * .5), n - 1)
        for a, l in ((-.2, 300), (.75, 330), (1.6, 300)): dal(6, 6, a + .1, l, 2)
    def saat(d): # 5'e bir kala durmuş kol saati
        d.ellipse([10, 10, 374, 374], fill=(226, 218, 190, 255), outline=(206, 160, 84, 255), width=30)
        for k in range(12): a = math.tau * k / 12; d.line([(192 + math.cos(a) * 116, 192 + math.sin(a) * 116), (192 + math.cos(a) * 146, 192 + math.sin(a) * 146)], fill=KOYU, width=12)
        d.line([(192, 192), (192 + math.sin(math.tau * 4.98 / 12) * 78, 192 - math.cos(math.tau * 4.98 / 12) * 78)], fill=KOYU, width=20); d.line([(192, 192), (192 - math.sin(math.tau / 60) * 122, 192 - 122)], fill=KOYU, width=14)
    def el(d):
        s = (10, 8, 12, 225); d.ellipse([120, 180, 264, 330], fill=s)
        for x, y, r in ((106, 70, 24), (160, 34, 25), (212, 30, 25), (260, 62, 22), (330, 190, 26)): d.line([(192, 230), (x, y)], fill=s, width=r * 2 - 8); d.ellipse([x - r, y - r, x + r, y + r], fill=s)
    def su(d):
        for k in range(14): x = rnd.uniform(10, 374); l = rnd.uniform(120, 370); d.line([(x, 0), (x + rnd.uniform(-10, 10), l)], fill=(8, 7, 10, 210), width=rnd.randint(8, 22)); d.ellipse([x - 12, l - 12, x + 12, l + 16], fill=(8, 7, 10, 210))
    def cizik(d):
        for k in range(26): x, y = rnd.uniform(0, 384), rnd.uniform(0, 384); d.line([(x, y), (x + 90, y + rnd.uniform(-30, 30))], fill=(8, 7, 12, 200), width=rnd.randint(4, 9))
    for n, f in enumerate((plaka, zarf, gunes, vagon, cetele, ilahi, kapasite, kart, etiket, kumpanya, usta, kiragi, saat, el, su, cizik)): cell(n, f)
    p = pathlib.Path(tempfile.mkdtemp()) / "ocak.png"; sheet.save(p); return str(p)
posta._sheet[0] = resimler()

def kiragi(m, guc=.8, yon=(-.6, -.05, .85), renk="d8ecf6", olcek=1.0):
    """Donmanın geldiği yana bakan yüzler ve üstler kırağı tutar; sınırı tüy tüy. guc: ne kadarının tuttuğu (1 = üstü hep kar, .3 = birkaç leke); solukluk değil."""
    d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry"); n = d.n("ShaderNodeVectorMath", "DOT_PRODUCT", i0=geo.outputs["Normal"], i1=V(yon).normalized()).outputs["Value"]
    f = d.noi(geo.outputs["Position"], 6.0 * olcek, 5.0, .7); g = d.noi(geo.outputs["Position"], 34.0 * olcek, 2.0, .7); a = d.S(d.M("ADD", n, d.M("MULTIPLY", d.M("SUBTRACT", f, .5), 1.9)), .54 + (1 - guc) * .55, .74 + (1 - guc) * .55)
    a = d.M("MULTIPLY", d.M("MULTIPLY", a, d.M("ADD", .82, d.M("MULTIPLY", g, .3))), .82)
    return d.bitir(d.X(a, c, linear(renk)), d.M("ADD", h, d.M("MULTIPLY", a, .8)))

def buz(name, dark="0c2240", mid="4684ac", light_="eefaff", damar=.8, **kw):
    """Buz: koyu göbek, sütlü damar, kırık ışığı; kenarı bembeyaz."""
    m = paint(name, dark, mid, light_, **{**dict(scale=1.8, stroke=(1.6, 1.6, .35), crack=.8, edge=1.0, bump=.45, stain="2a2a78"), **kw}); d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry")
    w = d.n("ShaderNodeVectorMath", "ADD", i0=geo.outputs["Position"], i1=d.at("kayma")).outputs[0]; e = d.vor(d.n("ShaderNodeMapping", i0=w, i3=V((1, 1, .4))).outputs[0], 3.4 * kw.get("scale", 1.8), True).outputs[0]
    v = d.M("MULTIPLY", d.S(e, .05, .0), d.S(d.noi(w, 2.6), .42, .58)); return d.bitir(d.X(d.M("MULTIPLY", v, damar), c, linear("eafaff")), h)

def diken(p, tip, r, mat, n=4, sis=0.0):
    """Sarkıt/kristal: tabanı açık koni; sis > 0 ise ortası dolgun (üçgen: n ya da 3n)."""
    p, tip = V(p), V(tip); q = (tip - p).to_track_quat('Z', 'Y'); l = (tip - p).length; o = R(0, 6); bm = bmesh.new(); t = bm.verts.new(tip)
    ring = lambda z, k: [bm.verts.new(p + q @ V((math.cos(o + math.tau * i / n) * r * k, math.sin(o + math.tau * i / n) * r * k, l * z))) for i in range(n)]
    A = ring(0, 1); rows = [A] + ([ring(sis, .85)] if sis else [])
    for a, b in zip(rows, rows[1:]):
        for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    for i in range(n): bm.faces.new((rows[-1][i], rows[-1][(i + 1) % n], t))
    bm.normal_update(); return kabuk(bm, mat, 30 if n < 5 else 50)

def ikiyuz(pts, mat):
    """Kalınlıksız, iki yüzlü yaprak (tüy, tel örgü): kenar harcamaz."""
    bm = bmesh.new(); n = (V(pts[1]) - V(pts[0])).cross(V(pts[2]) - V(pts[0])).normalized() * .002; bm.faces.new([bm.verts.new(V(p) + n) for p in pts]); bm.faces.new([bm.verts.new(V(p) - n) for p in reversed(pts)]); bm.normal_update(); return kabuk(bm, mat)
def cember(prof, mat, sides=10):
    """Ortası boş çember: profil kapalı bir halkadır; iç yüzü çizilmez."""
    bm = bmesh.new(); S = [[bm.verts.new((math.cos(a) * r, math.sin(a) * r, z)) for a in [math.tau * k / sides for k in range(sides)]] for r, z in prof]
    for a, b in zip(S, S[1:]):
        for k in range(sides): bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    bm.normal_update(); return kabuk(bm, mat, 38)

def cubuk(a, b, w, h, mat, up=(0, 0, 1), rough=0.0):
    """İki nokta arasında kalas (12 üçgen)."""
    a, b = V(a), V(b); y = (b - a).normalized(); x = y.cross(V(up)).normalized(); z = x.cross(y); m = Matrix.Translation((a + b) / 2) @ Matrix((x, y, z)).transposed().to_4x4()
    o = block((w, (b - a).length, h), mat, rough, 0, 0); o.data.transform(m); return o

def tr(o, m): o.data.transform(m); return o
def yonel(p, n, up=(0, 0, 1)):
    """+Z'si n'ye bakan yerleşim matrisi."""
    n = V(n).normalized(); x = V(up).cross(n); x = x.normalized() if x.length > .01 else V((1, 0, 0)); y = n.cross(x); return Matrix.Translation(V(p)) @ Matrix((x, y, n)).transposed().to_4x4()

def ekle(*ds):
    """Pozları toplar (ölçekler çarpılır)."""
    out = {}
    for d in ds:
        for k, v in d.items():
            if k.endswith(".s"):
                a, b = out.get(k, 1.0), v; a = a if hasattr(a, "__len__") else (a,) * 3; b = b if hasattr(b, "__len__") else (b,) * 3; out[k] = tuple(x * y for x, y in zip(a, b))
            else: o = out.get(k, (0, 0, 0)); out[k] = tuple(x + y for x, y in zip(o, v))
    return out
def kat(p, s): return {k: (tuple(1 + (x - 1) * s for x in (v if hasattr(v, "__len__") else (v,) * 3)) if k.endswith(".s") else tuple(x * s for x in v)) for k, v in p.items()}
def arasi(a, b, s): return ekle(kat(a, 1 - s), kat(b, s))

# ---------- Uzuv çözücü: eli ya da ayağı dünyadaki bir noktaya götürür (boss klipleri için)
def dunya(p, zincir):
    """Pozdaki kemik zincirinin dünya dönüşümü."""
    M = Matrix.Identity(4)
    for n in zincir:
        h = iskelet._heads[n]; s = p.get(n + ".s", 1.0); s = s if hasattr(s, "__len__") else (s,) * 3
        M = M @ Matrix.LocRotScale(h + V(p.get(n + ".p", (0, 0, 0))), Euler(p.get(n, (0, 0, 0)), 'XYZ'), V(s)) @ Matrix.Translation(-h)
    return M
def _cevir(a, b, bukum0, bukum1):
    """a yönünü b'ye, bükülme düzlemini de birlikte taşıyan dönüş (el burkulmaz)."""
    def tri(x, y): x = x.normalized(); z = x.cross(y); z = z.normalized() if z.length > 1e-5 else x.orthogonal().normalized(); return Matrix((x, z.cross(x), z)).transposed()
    return tri(b, bukum1) @ tri(a, bukum0).transposed()
def uzuv(p, zincir, uc, hedef, dirsek, son=None):
    """zincir: üst kemikler; uc: (kol, ön, el) adları; hedef: elin dünya noktası; dirsek: dirseğin itildiği dünya yönü; son: elin dünya dönüşü (Euler)."""
    M = dunya(p, zincir); Mi = M.inverted(); S, E, W = (iskelet._heads[n] for n in uc); T = Mi @ V(hedef); pole = (Mi.to_3x3() @ V(dirsek)).normalized()
    l1, l2 = (E - S).length, (W - E).length; d = T - S; L = max(abs(l1 - l2) + .01, min(d.length, (l1 + l2) * .999)); u = d.normalized(); a = (l1 * l1 - l2 * l2 + L * L) / (2 * L); hgt = math.sqrt(max(0, l1 * l1 - a * a))
    side = (pole - u * pole.dot(u)).normalized(); E1 = S + u * a + side * hgt; W1 = S + u * L; b0 = (E - (S + W) / 2); b1 = side
    R1 = _cevir(E - S, E1 - S, b0, b1); R2 = _cevir(W - E, W1 - E1, b0, b1); R3 = (Mi.to_3x3().normalized() @ Euler(son).to_matrix()) if son is not None else R2
    for n, R_ in zip(uc, (R1, R1.transposed() @ R2, R2.transposed() @ R3)): e = R_.to_euler('XYZ'); p[n] = (e.x, e.y, e.z)
    return p
def yol(t, *k): """(zaman, nokta) anahtarları arasında yumuşak yol."""; return V([key(t, *[(q, v[i]) for q, v in k]) for i in range(3)])
