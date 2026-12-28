"""4. perde canavarlarının ortak işi (T-F14): sicil, iade damgası, kayıp ilanı, emir, kadran, sözleşme, kara kenarlı zarf resimleri; asılı su, midye ve kor yazı boyaları.
Dakikanın yasası: burada hiçbir şey bitmedi. Dalga inerken durdu (su bedende asılı kalır, damlalar yere değmez), mektup yanarken durdu (kor sönmez, kâğıt bitmez),
saniye vururken durdu. Her kadran on ikiye bir kalayı gösterir ve hiçbirinin vurduğu görülmez.
Deniz yeşili = asılı dalga, kehribar = yanmayan yazının koru, yeşil = canavarın gözü (yolda kalmışın mührü), altın göz = varan (yalnız Müdür'ün son kliplerinde)."""
from ocak import *
from orman import yer_ver
import posta

KADRAN, SICIL, IADE_, BALIK, ILAN, SANDIK, YUZ, EMIR, KOR_YAZI, RESIM, BEKCI, SANIYE, SOZLESME, FENER_ARMA, KARA_ZARF, YARIN = range(16)
KOR = "ff9a34"

def resimler():
    c = 384; sheet = Image.new("RGBA", (c * 4, c * 4), (0, 0, 0, 0)); rnd = random.Random(1159); F = lambda s, f=FONT: ImageFont.truetype(str(f), s)
    def cell(n, f):
        im = Image.new("RGBA", (c, c), (0, 0, 0, 0)); d = ImageDraw.Draw(im); d.resim = im; f(d); sheet.paste(im, ((n % 4) * c, (n // 4) * c))
    def orta(d, y, t, s, col, w=2, f=FONT, x=192): d.text((x, y), t, font=F(s, f), fill=col, anchor="ma", stroke_width=w, stroke_fill=col)
    INK, KAGIT, PIR, KOYU, IS = (26, 24, 40, 255), (226, 212, 176, 255), (236, 196, 112, 255), (24, 16, 14, 255), (96, 30, 24, 255)
    def yazi(d, box, n, ink, lw, son=.55):
        x0, y0, x1, y1 = box; step = (y1 - y0) / n
        for k in range(n):
            y, x, end = y0 + step * (k + .6), x0, x1 if k < n - 1 else x0 + (x1 - x0) * son
            while x < end:
                w = rnd.uniform(.1, .22) * (x1 - x0); pts = [(x + w * t / 7, y + rnd.uniform(-1, .55) * step * .34) for t in range(8)]
                d.line([q for q in pts if q[0] < x1] or [pts[0], pts[0]], fill=ink, width=lw, joint="curve"); x += w + step * .3
    def ibre(d, a, l, w, col, kuyruk=0): d.line([(192 - math.sin(a) * kuyruk, 192 + math.cos(a) * kuyruk), (192 + math.sin(a) * l, 192 - math.cos(a) * l)], fill=col, width=w)
    def kadran(d): # Büyük Saat'in yüzü: on ikiye bir kala. On iki rakamı silinmiş; oraya bakmaktan aşınmış
        d.ellipse([6, 6, 378, 378], fill=(222, 210, 178, 255), outline=PIR, width=26)
        for k, r in enumerate(("XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI")):
            a = math.tau * k / 12; im = Image.new("RGBA", (110, 70), (0, 0, 0, 0)); ImageDraw.Draw(im).text((55, 2), r, font=F(50), fill=(26, 24, 40, 80 if k == 0 else 255), anchor="ma", stroke_width=2); im = im.rotate(-k * 30, expand=True)
            x, y = 192 + math.sin(a) * 128, 192 - math.cos(a) * 128; d.resim.paste(im, (int(x - im.width / 2), int(y - im.height / 2)), im)
        for k in range(60): a = math.tau * k / 60; r = 158; d.line([(192 + math.sin(a) * r, 192 - math.cos(a) * r), (192 + math.sin(a) * 165, 192 - math.cos(a) * 165)], fill=INK, width=5)
        ibre(d, math.tau * 11.983 / 12, 78, 20, INK, 20); ibre(d, -math.tau / 60, 122, 12, INK, 30); d.ellipse([174, 174, 210, 210], fill=PIR, outline=INK, width=6)
    def sicil(d): # Defter: dalganın geldiği gece yazılan son satırlar
        d.rectangle([0, 0, 384, 384], fill=KAGIT); d.line([(0, 82), (384, 82)], fill=IS, width=6); d.line([(262, 0), (262, 384)], fill=IS, width=5)
        for x, t in ((14, "To"), (276, "Why")): d.text((x, 6), t, font=F(66), fill=INK, stroke_width=1)
        for k, (a, b) in enumerate((("Fountain St", "sea"), ("Low Lane", "sea"), ("A. Fisher", "fish"), ("Harbour 4", "sea"))): y = 92 + k * 72; d.text((14, y), a, font=F(54), fill=INK, stroke_width=2); d.text((274, y), b, font=F(54), fill=IS, stroke_width=2); d.line([(0, y + 70), (384, y + 70)], fill=(120, 130, 160, 255), width=3)
    def iade(d): col = (150, 36, 30, 255); d.rectangle([10, 70, 374, 314], outline=col, width=18); orta(d, 72, "RETURNED", 70, col, 2); orta(d, 144, "no such", 66, col, 1); orta(d, 206, "street", 66, col, 1)
    def balik(d): # Alıcı balık
        for k in range(9):
            for a, b in ((30 + k * 40, 24), (30 + k * 40, 360), (24, 30 + k * 40), (360, 30 + k * 40)): d.ellipse([a - 17, b - 17, a + 17, b + 17], fill=KAGIT)
        d.rectangle([24, 24, 360, 360], fill=KAGIT); d.rectangle([52, 52, 332, 332], fill=(40, 108, 116, 255)); d.ellipse([80, 130, 270, 254], fill=(236, 226, 196, 255)); d.polygon([(250, 192), (318, 130), (318, 254)], fill=(236, 226, 196, 255)); d.ellipse([112, 166, 138, 192], fill=INK)
        for x in (160, 190, 220): d.arc([x - 22, 152, x + 22, 232], -80, 80, fill=(40, 108, 116, 255), width=7)
    def ilan(d): # Direğe yapıştırılmış kayıp ilanı: kaybolan bir sokak
        d.polygon([(8, 14), (376, 4), (380, 360), (300, 372), (12, 380)], fill=KAGIT); orta(d, 4, "LOST", 140, IS, 6); orta(d, 156, "one street", 84, INK, 3); orta(d, 240, "last seen", 62, INK, 1); orta(d, 296, "under sea", 62, INK, 1)
    def sandik(d): # Yukarı oku: deniz artık yukarıda
        y = (238, 222, 180, 255); d.rectangle([8, 8, 376, 376], outline=y, width=14); orta(d, 22, "FORTUNE", 84, y, 3, SANS); orta(d, 112, "PIER 4", 76, y, 2, SANS); orta(d, 284, "SEA THIS WAY", 56, y, 2, SANS)
        for x in (110, 274): d.line([(x, 284), (x, 214)], fill=y, width=18); d.polygon([(x - 40, 226), (x, 188), (x + 40, 226)], fill=y)
    def yuz(d): # Kâtibin yüzü olan mektup: hitap okunur, gerisi okunamayacak kadar çok okunmuş
        orta(d, 14, "My dearest", 86, INK, 2); yazi(d, (40, 210, 344, 372), 4, INK, 9)
    def emir(d): d.rectangle([0, 0, 384, 384], fill=KAGIT); orta(d, 6, "ORDER", 110, INK, 4); orta(d, 64, "13", 180, IS, 6); yazi(d, (40, 304, 344, 378), 2, INK, 9)
    def kor_yazi(d): # Yanmayan mürekkep: kor hâlinde el yazısı; kenarı koyu, içi parlak
        st = rnd.getstate(); yazi(d, (4, 10, 380, 374), 4, (150, 44, 12, 255), 24, .8); rnd.setstate(st); yazi(d, (4, 10, 380, 374), 4, (255, 170, 58, 255), 13, .8)
    def resim(d): # Elif'in çizdiği: geceye karşı bir fener, masada çalışan babası, kapıda bekleyen kendisi
        d.rectangle([2, 2, 382, 382], fill=(232, 220, 186, 255), outline=(150, 130, 96, 255), width=8); L, G = (74, 66, 130, 255), (232, 150, 40, 255)
        d.line([(36, 214), (196, 214)], fill=L, width=13); d.line([(56, 214), (56, 286)], fill=L, width=11); d.line([(176, 214), (176, 286)], fill=L, width=11); d.ellipse([86, 100, 140, 154], outline=L, width=11); d.line([(113, 154), (113, 212)], fill=L, width=12); d.line([(113, 170), (164, 206)], fill=L, width=10); d.line([(84, 96), (142, 96)], fill=L, width=12)
        d.ellipse([270, 156, 312, 198], outline=L, width=10); d.line([(291, 198), (291, 250), (272, 288)], fill=L, width=10); d.line([(291, 250), (312, 288)], fill=L, width=10); d.line([(291, 214), (330, 196)], fill=L, width=10); d.rectangle([318, 196, 350, 236], fill=G, outline=L, width=7)
        for k in range(8): a = math.tau * k / 8; d.line([(334 + math.cos(a) * 32, 216 + math.sin(a) * 32), (334 + math.cos(a) * 46, 216 + math.sin(a) * 46)], fill=G, width=8)
        orta(d, 0, "PAPA WORKS", 60, L, 1); orta(d, 282, "LATE", 66, L, 2)
    def bekci(d): d.ellipse([6, 6, 378, 378], fill=(150, 104, 46, 255), outline=(250, 216, 140, 255), width=20); orta(d, 40, "GOOD", 96, KOYU, 4); orta(d, 126, "BOY", 110, KOYU, 5); orta(d, 262, "No. 7", 60, KOYU, 2)
    def saniye(d): # Saniye kadranı: elli dokuzuncudan sonrası kazınmış
        d.ellipse([6, 6, 378, 378], fill=(30, 32, 48, 255), outline=PIR, width=22)
        for k in range(60):
            if k in (0,): continue
            a = math.tau * k / 60; r = 118 if k % 5 == 0 else 138; d.line([(192 + math.sin(a) * r, 192 - math.cos(a) * r), (192 + math.sin(a) * 158, 192 - math.cos(a) * 158)], fill=(236, 226, 196, 255), width=13 if k % 5 == 0 else 6)
        for k in range(5): d.line([(168 + k * 10, 24), (178 + k * 9, 84)], fill=(12, 10, 14, 255), width=6)
        orta(d, 150, "59", 110, PIR, 4)
    def sozlesme(d): # İşe alım kâğıdı: ant yazılı, imza yeri boş
        d.rectangle([0, 0, 384, 384], fill=(230, 224, 206, 255), outline=(120, 110, 96, 255), width=8); orta(d, -18, "I WILL", 100, INK, 3); orta(d, 76, "CARRY", 100, INK, 3); yazi(d, (40, 206, 344, 262), 1, INK, 9, 1); d.text((22, 240), "X", font=F(100), fill=IS, stroke_width=4); d.line([(100, 356), (356, 356)], fill=INK, width=10)
    def arma(d): # Fener Postası: önce ışık, sonra koli
        g = (240, 206, 126, 255); d.ellipse([14, 14, 370, 370], outline=g, width=18); d.polygon([(142, 92), (242, 92), (262, 208), (122, 208)], outline=g, width=14); d.arc([152, 44, 232, 124], 180, 360, fill=g, width=12); d.line([(192, 120), (192, 188)], fill=g, width=26); d.rectangle([120, 236, 264, 318], outline=g, width=14); d.line([(192, 236), (192, 318)], fill=g, width=10); d.line([(120, 274), (264, 274)], fill=g, width=10)
    def kara_zarf(d): d.rectangle([2, 52, 382, 332], fill=(236, 230, 214, 255), outline=(8, 6, 10, 255), width=34); orta(d, 88, "To the", 72, INK, 1); orta(d, 178, "Postmaster", 68, INK, 1)
    def yarin(d): col = (28, 14, 20, 255); d.rectangle([14, 60, 370, 324], outline=col, width=18); orta(d, 54, "COME BACK", 64, col, 2); orta(d, 134, "TOMORROW", 64, col, 2); orta(d, 214, "11:59", 72, col, 2)
    for n, f in enumerate((kadran, sicil, iade, balik, ilan, sandik, yuz, emir, kor_yazi, resim, bekci, saniye, sozlesme, arma, kara_zarf, yarin)): cell(n, f)
    p = pathlib.Path(tempfile.mkdtemp()) / "saat.png"; sheet.save(p); return str(p)
posta._sheet[0] = resimler()

def dalga(name, dark="03191f", mid="0f5c66", light_="7fd2e4", kopuk_=.75, **kw):
    """Asılı deniz: dipte kara yeşil, sırtında ışık ağı, üst kenarında köpük. Işık ağı doygundur; oyunda ağır ağır parlar (`nur`)."""
    m = paint(name, dark, mid, light_, **{**dict(scale=1.8, stroke=(1.2, 1.2, 2.4), edge=1.0, bump=.5), **kw}); d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry"); w = d.n("ShaderNodeVectorMath", "ADD", i0=geo.outputs["Position"], i1=d.at("kayma")).outputs[0]
    q = d.n("ShaderNodeVectorMath", "ADD", i0=w, i1=d.n("ShaderNodeVectorMath", "SCALE", i0=d.n("ShaderNodeTexNoise", i0=w, i2=4.0).outputs[1], i3=.22).outputs[0]).outputs[0]
    e = d.vor(d.n("ShaderNodeMapping", i0=q, i3=V((1, 1, .55))).outputs[0], 6.5, True).outputs[0]; a = d.S(e, .085, .012); c = d.X(d.M("MULTIPLY", a, .8), c, linear("52c4e0")); up = d.sep(geo.outputs["Normal"])[2]
    kopuk = d.M("MULTIPLY", d.S(d.M("ADD", up, d.M("MULTIPLY", d.M("SUBTRACT", d.noi(w, 9.0, 4.0, .7), .5), 1.6)), .62, .86), kopuk_); return d.bitir(d.X(kopuk, c, linear("e4fbf2")), d.M("ADD", h, d.M("MULTIPLY", a, .5)))

def midyeli(m, guc=.6, renk="c9c4b0"):
    """Yüzeye yapışmış küçük midyeler: üçgen istemeyen kabartı."""
    d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry"); w = d.n("ShaderNodeVectorMath", "ADD", i0=geo.outputs["Position"], i1=d.at("kayma")).outputs[0]
    v = d.vor(w, 17.0).outputs[0]; yer = d.S(d.noi(w, 2.6, 3.0), .62 - guc * .25, .70 - guc * .25); dis = d.M("MULTIPLY", d.S(v, .46, .36), yer); ic_ = d.M("MULTIPLY", d.S(v, .16, .10), yer); halka = d.M("MULTIPLY", d.S(d.M("SINE", d.M("MULTIPLY", v, 70.0)), -.2, .8), .5)
    c = d.X(dis, c, d.X(halka, linear(renk), linear("6e7470"))); c = d.X(ic_, c, linear("0a0c10")); return d.bitir(c, d.M("ADD", h, d.M("SUBTRACT", d.M("MULTIPLY", dis, 1.4), d.M("MULTIPLY", ic_, 1.6))))

def islak(m, z0, z1, renk="0a2a30", guc=.75):
    """z1'den z0'a inildikçe ıslanan, tuz çizgisi tutmuş kumaş."""
    d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry"); z = d.M("ADD", d.sep(geo.outputs["Position"])[2], d.M("MULTIPLY", d.M("SUBTRACT", d.noi(geo.outputs["Position"], 5.0, 4.0), .5), .30)); a = d.S(z, z1, z0)
    tuz = d.M("MULTIPLY", d.S(z, z1 - .02, z1 + .01), d.S(z, z1 + .035, z1 + .015)); c = d.X(d.M("MULTIPLY", a, guc), c, linear(renk)); return d.bitir(d.X(d.M("MULTIPLY", tuz, .7), c, linear("cfe0d4")), h)

def yanik(m, guc=.5, kor=True, olcek=1.0):
    """Yanık kâğıt: leke leke kömür, sınırında hâlâ sönmemiş ince kor çizgisi. Köşenin `yer` z'si (0-1) yanmaya yakınlığıdır (etek ucu)."""
    d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry"); w = d.n("ShaderNodeVectorMath", "ADD", i0=geo.outputs["Position"], i1=d.at("kayma")).outputs[0]; n = d.M("ADD", d.noi(w, 3.4 * olcek, 6.0, .72), d.M("MULTIPLY", d.M("POWER", d.sep(d.at("yer"))[2], 3.0), .30)); e = .66 - guc * .32
    c = d.X(d.S(n, e - .09, e), c, linear("5a2e16")); c = d.X(d.S(n, e - .02, e + .012), c, linear("0b0809"))
    if kor: b = d.M("MULTIPLY", d.S(n, e - .018, e - .004), d.S(n, e + .022, e + .006)); c = d.X(b, c, linear("ffae3c"))
    return d.bitir(c, d.M("SUBTRACT", h, d.M("MULTIPLY", d.S(n, e - .02, e + .02), .5)))

def damla(p, r, mat, n=4):
    """Yere değmeyen damla: sivri ucu yukarıda."""
    return tube([(V(p) + V((0, 0, -r)), r * .45), (V(p), r), (V(p) + V((0, 0, r * 1.1)), r * .55), (V(p) + V((0, 0, r * 2.6)), r * .06)], mat, n)

def halka_yol(r, z, n, ry=None, a0=0.0, y=0.0, x=0.0): return [V((x + math.sin(a0 + math.tau * k / n) * r, y - math.cos(a0 + math.tau * k / n) * (ry or r), z)) for k in range(n + 1)]

def etek(prof, a0, a1, n, mat, kalin=.008, dis=None):
    """Kumaş dilimi: prof = [(rx, ry, z, x, y)], a0-a1 açı aralığı (0 = ön). dis: son sıranın diş diş yırtığı (m)."""
    rows = []
    for i, (rx, ry, z, x, y) in enumerate(prof):
        rows.append([V((x + math.sin(a) * rx, y - math.cos(a) * ry, z + (dis * (1 if j % 2 else -1) * .5 if dis and i == len(prof) - 1 else 0))) for j, a in enumerate([a0 + (a1 - a0) * k / n for k in range(n + 1)])])
    return yaprak(rows, mat, kalin)

def goz_kirp(t, a): return key(t, (a - .025, 1), (a, .1), (a + .025, 1))

def cizgili(m, renk, adim=.075, eksen=2, oran=.5, guc=.85):
    """Enine çizgili kumaş (tayfa fanilası) ya da yiv."""
    d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry"); z = d.M("ADD", d.sep(geo.outputs["Position"])[eksen], d.M("MULTIPLY", d.noi(geo.outputs["Position"], 4.0), .02)); f = d.M("FRACT", d.M("DIVIDE", z, adim))
    return d.bitir(d.X(d.M("MULTIPLY", d.S(d.M("ABSOLUTE", d.M("SUBTRACT", f, .5)), oran * .5 + .04, oran * .5 - .04), guc), c, linear(renk)), h)

def midye(p, n, r, h, mat, ic, k=6):
    """Ağzı açık tek midye: konik kabuk, koyu ağız (4k + k-2 üçgen)."""
    out = []; m = yonel(p, n); o = R(0, 6)
    for prof, mt, cap in (([(1, 0), (.62, 1), (.46, .98)], mat, 0), ([(.46, .98), (.36, .5)], ic, 1)):
        bm = bmesh.new(); S = [[bm.verts.new(m @ V((math.cos(o + math.tau * j / k) * r * q, math.sin(o + math.tau * j / k) * r * q, h * z))) for j in range(k)] for q, z in prof]
        for a, b in zip(S, S[1:]):
            for j in range(k): bm.faces.new((a[j], a[(j + 1) % k], b[(j + 1) % k], b[j]))
        if cap: bm.faces.new(S[-1])
        bm.normal_update(); out.append(kabuk(bm, mt, 38))
    return out

def yigin(mat, r=.42, h=.10, n=9):
    """Kül ya da cüruf öbeği; ölünce büyür."""
    return tube([(V((0, 0, .003)), r), (V((.02, 0, h * .45)), r * .62), (V((.0, .01, h)), r * .12)], mat, n, .02)

def curuf(name, dark="060508", mid="1c1a22", light_="5a5a6c", olcek=5.0, kalin=.07, **kw):
    """Soğuyan cüruf: üstü kara cam, çatlaklarında hâlâ akan kor; alta indikçe kor artar."""
    m = paint(name, dark, mid, light_, **{**dict(scale=2.0, bump=.8, edge=1.0, stain="3a2a5a"), **kw}); d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry"); w = d.n("ShaderNodeVectorMath", "ADD", i0=geo.outputs["Position"], i1=d.at("kayma")).outputs[0]
    q = d.n("ShaderNodeVectorMath", "ADD", i0=w, i1=d.n("ShaderNodeVectorMath", "SCALE", i0=d.n("ShaderNodeTexNoise", i0=w, i2=4.0).outputs[1], i3=.16).outputs[0]).outputs[0]; e = d.vor(q, olcek, True).outputs[0]; z = d.sep(geo.outputs["Position"])[2]
    gen = d.M("ADD", kalin * .45, d.M("MULTIPLY", d.S(z, .55, .02), kalin)); yer = d.S(d.M("ADD", d.noi(w, 2.2, 3.0), d.M("MULTIPLY", d.S(z, .7, .0), .30)), .46, .60); a = d.M("MULTIPLY", d.S(d.M("DIVIDE", e, gen), 1.0, .35), yer); oz = d.M("MULTIPLY", d.S(d.M("DIVIDE", e, gen), .45, .05), yer)
    c = d.X(a, c, linear("c8480c")); return d.bitir(d.X(oz, c, linear("ffc452")), d.M("SUBTRACT", h, d.M("MULTIPLY", a, 1.2)))

def dunyada(p, zincir, kemik, Mw):
    """Kemiği üst kemiklerinden kurtarır: Mw onun dünyadaki dönüşümüdür (bırakılan kılıç, düşen kasket)."""
    h = iskelet._heads[kemik]; M = Matrix.Translation(-h) @ dunya(p, zincir).inverted() @ Mw @ Matrix.Translation(h); loc, rot, sc = M.decompose(); e = rot.to_euler('XYZ'); p[kemik + ".p"] = tuple(loc); p[kemik] = (e.x, e.y, e.z); p[kemik + ".s"] = tuple(sc); return p

def acik(prof, mat, ic, n=9, sx=1.0, y=0.0):
    """Ağzı açık, içi karanlık kumaş boru (boş yaka, boş yen): prof [(r, z)] alttan üste; üst ağız açık."""
    out = []
    for pr, m, cap in ((prof, mat, 0), ([prof[-1], (prof[-1][0] * .82, prof[-1][1] - .01), (prof[-1][0] * .7, prof[-1][1] - .10)], ic, 1)):
        bm = bmesh.new(); S = [[bm.verts.new((math.cos(a) * r * sx, y + math.sin(a) * r, z)) for a in [math.tau * (k + .5) / n for k in range(n)]] for r, z in pr]
        for q, w in zip(S, S[1:]):
            for k in range(n): bm.faces.new((q[k], q[(k + 1) % n], w[(k + 1) % n], w[k]))
        if cap: bm.faces.new(S[-1])
        bm.normal_update(); out.append(kabuk(bm, m, 50))
    return out

def aydinlik(m, renk, k=.7):
    """Yere bakan ama kaldırılınca okunması gereken yüz: pişen gölgesi hafifletilir."""
    d = Dugum(m); c, h = d.boya(); return d.bitir(d.X(k, c, linear(renk)), h)
