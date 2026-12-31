"""Düşen Sokak'ın ortak işi (MDL_131 ev, MDL_132 sandalye): yazı ve resimler, köy evlerinin boyaları (MDL_031 ile aynı renkler), kalkık kiremit, kaplama tahtası.
Yasa: ev Fenerli Köy'ün evlerinden biridir; sıva, kiriş ve kayrak oranın rengindedir, yalnız daha solgun ve ıslaktır. Yeşil = arayan göz, altın = birinin beklendiği pencere, kehribar = sönmeyen ocak."""
from saat import *
import posta
from orman import isikli, nur

NUMARA, PASPAS, POSTA_Y, ADRES, SOKAK, BILINMIYOR, KALP_, BOY, EKOSE, YAMA, SU_, CATLAK = range(12)

def resimler():
    c = 384; sheet = Image.new("RGBA", (c * 4, c * 4), (0, 0, 0, 0)); rnd = random.Random(131)
    F = lambda s, f=FONT: ImageFont.truetype(str(f), s)
    def cell(n, f): im = Image.new("RGBA", (c, c), (0, 0, 0, 0)); f(ImageDraw.Draw(im)); sheet.paste(im, ((n % 4) * c, (n // 4) * c))
    def orta(d, y, t, s, col, w=2, f=FONT, x=192): d.text((x, y), t, font=F(s, f), fill=col, anchor="ma", stroke_width=w, stroke_fill=col)
    KOYU, KIREC = (30, 18, 14, 255), (226, 214, 184, 255)
    def numara(d): # Numaranın yeri: güneş görmemiş açık tahta, dört çivi deliği, sökülmüş rakamların gölgesi
        d.rounded_rectangle([14, 60, 370, 324], 60, fill=(222, 196, 146, 255), outline=(66, 40, 24, 255), width=20)
        for x, y in ((62, 108), (322, 108), (62, 276), (322, 276)): d.ellipse([x - 15, y - 15, x + 15, y + 15], fill=KOYU)
        orta(d, 84, "?", 190, (196, 164, 112, 255), 2)
        d.line([(322, 276), (336, 316)], fill=(150, 76, 34, 255), width=12)
    def paspas(d):
        d.rectangle([0, 0, 384, 384], fill=(126, 84, 44, 255)); d.rectangle([16, 16, 368, 368], outline=(48, 26, 18, 255), width=18)
        for t, y, s in (("WIPE", 16, 118), ("YOUR", 126, 118), ("FEET", 236, 118)): orta(d, y, t, s, KOYU, 7)
        for _ in range(140): x, y = rnd.uniform(0, 384), rnd.uniform(0, 384); d.line([(x, y), (x + rnd.uniform(-9, 9), y + 20)], fill=(196, 146, 84, 130), width=4)
    def post(d): d.rectangle([44, 36, 340, 106], fill=(8, 6, 8, 255), outline=(236, 196, 116, 255), width=14); orta(d, 150, "POST", 158, (244, 226, 180, 255), 7, SANS)
    def adres(d): # Kapı kapı denediği adresler; hepsinin üstü çizik
        T = ("12 ASH LANE", "3 MILL ROW", "9 HIGH ST", "2 WELL END")
        for k, t in enumerate(T):
            y = 4 + k * 78; d.text((14 + 8 * (k % 2), y), t, font=F(66), fill=KOYU, stroke_width=3, stroke_fill=KOYU); d.line([(6, y + 48 + rnd.uniform(-8, 8)), (372, y + 40 + rnd.uniform(-10, 10))], fill=(170, 48, 30, 255), width=13)
        d.text((60, 312), "HERE?", font=F(66), fill=KOYU, stroke_width=3, stroke_fill=KOYU)
    def sokak(d): # Sokak levhası: adı pasla gitmiş, yalnız "LANE" kalmış
        d.rectangle([4, 96, 380, 288], fill=(34, 62, 104, 255), outline=(226, 218, 190, 255), width=16); orta(d, 116, "LANE", 118, KIREC, 5, SANS, 252)
        for _ in range(9): x, y = rnd.uniform(26, 118), rnd.uniform(120, 262); r = rnd.uniform(16, 36); d.ellipse([x - r, y - r * .8, x + r, y + r * .8], fill=(132, 66, 30, 255))
    def bilinmiyor(d): col = (150, 46, 34, 255); d.rectangle([12, 70, 372, 314], outline=col, width=16); orta(d, 76, "ADDRESS", 98, col, 4); orta(d, 180, "UNKNOWN", 98, col, 4)
    def kalp(d): # Çakıyla oyulmuş kalp
        for r, col in ((0, KOYU), (22, (214, 168, 104, 255))):
            p = [(192 + 9.2 * 16 * math.sin(a) ** 3 * (1 - r / 130), 176 - 9.2 * (13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)) * (1 - r / 130)) for a in [math.tau * k / 40 for k in range(40)]]; d.polygon(p, fill=col)
    def boy(d): # Kapı yanındaki boy çizgileri; en üstteki en eskisi değil, sonuncusu
        for y, t in ((330, "me, 4"), (232, "me, 5"), (138, "me, 6"), (52, "me, 7")): d.line([(20, y), (190, y - 4)], fill=KOYU, width=14); d.text((200, y - 48), t, font=F(74), fill=KOYU, stroke_width=3, stroke_fill=KOYU)
    def ekose(d):
        d.rectangle([0, 0, 384, 384], fill=(232, 222, 194, 255))
        for k in range(4): d.rectangle([k * 96, 0, k * 96 + 48, 384], fill=(186, 66, 48, 255))
        im2 = Image.new("RGBA", (384, 384), (0, 0, 0, 0)); e = ImageDraw.Draw(im2)
        for k in range(4): e.rectangle([0, k * 96, 384, k * 96 + 48], fill=(150, 34, 30, 150))
        d._image.alpha_composite(im2)
    def yama(d): # Minderin yamaları ve iri dikişleri
        for x, y, w, h, col in ((0, 0, 192, 192, (170, 122, 50, 255)), (192, 0, 192, 192, (54, 82, 122, 255)), (0, 192, 192, 192, (118, 56, 44, 255)), (192, 192, 192, 192, (196, 168, 108, 255))): d.rectangle([x, y, x + w, y + h], fill=col)
        for k in range(12): t = k * 32; [d.line(q, fill=(240, 226, 186, 255), width=8) for q in ([(t + 8, 182), (t + 20, 202)], [(182, t + 8), (202, t + 20)])]
    def su(d):
        for k in range(16): x = rnd.uniform(8, 376); l = rnd.uniform(110, 372); d.line([(x, 0), (x + rnd.uniform(-8, 8), l)], fill=(34, 24, 28, 150), width=rnd.randint(8, 24)); d.ellipse([x - 9, l - 9, x + 9, l + 14], fill=(34, 24, 28, 150))
    def catlak(d): # Sıvası dökülen yer: altından tuğla ve çıta
        p = [(192 + math.cos(a) * r, 192 + math.sin(a) * r * .8) for a, r in [(math.tau * k / 15, rnd.uniform(105, 182)) for k in range(15)]]; d.polygon(p, fill=(74, 46, 32, 255), outline=(236, 214, 168, 255), width=10)
        m = Image.new("L", (384, 384), 0); ImageDraw.Draw(m).polygon([(192 + (x - 192) * .92, 192 + (y - 192) * .92) for x, y in p], fill=255); t = Image.new("RGBA", (384, 384), (0, 0, 0, 0)); e = ImageDraw.Draw(t)
        for r in range(8):
            for k in range(-1, 5): x = k * 92 + 46 * (r % 2); e.rectangle([x + 5, r * 48 + 5, x + 86, r * 48 + 42], fill=(150 + rnd.randint(-24, 20), 78 + rnd.randint(-14, 14), 50, 255))
        d._image.paste(t, (0, 0), Image.composite(t.split()[3], Image.new("L", (384, 384), 0), m))
    for n, f in enumerate((numara, paspas, post, adres, sokak, bilinmiyor, kalp, boy, ekose, yama, su, catlak)): cell(n, f)
    p = pathlib.Path(tempfile.mkdtemp()) / "adressiz.png"; sheet.save(p); return str(p)
posta._sheet[0] = resimler()

def tahtali(m, adim=.13, eksen=2, guc=.9):
    """Bindirme kaplama: her tahta ayrı tonda, altında gölge çizgisi. 'yer' = eğilmeden önceki konum, çizgiler evle birlikte eğilir."""
    d = Dugum(m); c, h = d.boya(); q = d.sep(d.at("yer")); z = d.M("DIVIDE", d.M("ADD", q[eksen], 20.0), adim); f = d.M("FRACT", z); k = d.M("FLOOR", z)
    boy = d.M("ADD", q[0], q[1]); par = d.M("FLOOR", d.M("ADD", d.M("MULTIPLY", boy, 1.3), d.M("MULTIPLY", d.M("FRACT", d.M("MULTIPLY", k, .618)), 7.0))) # Tahtanın ek yeri
    ton = d.n("ShaderNodeTexWhiteNoise", i0=d.com(k, par, 3.0)); ton.noise_dimensions = '3D'; t = d.ramp(ton.outputs[0], [(0, (.52, .52, .64)), (.5, (.92, .88, .84)), (1, (1.38, 1.24, 1.05))])
    c = d.X(guc, c, d.X(1.0, c, t, "MULTIPLY")); g = d.M("SUBTRACT", 1.0, d.S(f, .04, .17)); c = d.X(d.M("MULTIPLY", g, .9), c, (.012, .009, .014)); lip = d.M("MULTIPLY", d.S(f, .18, .24), d.S(f, .40, .26)); c = d.X(d.M("MULTIPLY", lip, .30), c, linear("d8b684"))
    return d.bitir(c, d.M("SUBTRACT", d.M("ADD", h, d.M("MULTIPLY", f, -.5)), d.M("MULTIPLY", g, 1.2)))

def tonlu(m):
    """Her kiremit kendi tonunda: 'yer' x = 0-1 rastgele, z = saçağa yakınlık (yosun ve ıslaklık)."""
    d = Dugum(m); c, h = d.boya(); q = d.sep(d.at("yer")); t = d.ramp(q[0], [(0, (.50, .54, .72)), (.35, (.86, .90, 1.0)), (.62, (1.12, 1.08, 1.02)), (.82, (1.5, 1.36, 1.14)), (1, (1.30, .92, .66))]); c = d.X(1.0, c, t, "MULTIPLY")
    return d.bitir(d.X(d.M("MULTIPLY", q[1], .75), c, (.02, .018, .035)), h) # y: kiremidin üstte kalan, örtülü kökü

def orgu(m, olcek=4.2, harc=(.035, .028, .026)):
    """Moloz taş ya da tuğla örgü."""
    d = Dugum(m); c, h = d.boya(); p = d.n("ShaderNodeVectorMath", "MULTIPLY", i0=d.at("yer"), i1=V((1, 1, 1.7))).outputs[0]; e = d.vor(p, olcek, True).outputs[0]; k = d.sep(d.vor(p, olcek).outputs[1])[0]
    c = d.X(1.0, c, d.ramp(k, [(0, (.6, .58, .68)), (.5, (1.0, .96, .92)), (1, (1.45, 1.3, 1.1))]), "MULTIPLY"); a = d.S(e, .075, .02); return d.bitir(d.X(d.M("MULTIPLY", a, .92), c, harc), d.M("SUBTRACT", h, d.M("MULTIPLY", a, 1.3)))

def boyalar():
    P = paint
    return dict(
        SIVA=P("e_siva", "5a4636", "a88a62", "dcc294", scale=1.5, stain="6a4528", crack=.6, edge=.5, bump=.5),
        KIRIS=P("e_kiris", "1c1210", "523828", "987450", scale=1.8, stroke=(2, 2, .5), bump=.8, edge=.85, crack=.4, stain="6a3f22"),
        KAPLAMA=tahtali(P("e_kaplama", "3a281c", "7c5c40", "b8946a", scale=1.6, stroke=(.5, .5, 3), bump=.7, edge=.6, crack=.35, stain="4a4a5a")),
        ACIK=P("e_tahta", "46301e", "8c6a44", "ccA670", scale=2.0, stroke=(.6, 2, 2), bump=.6, edge=.8, crack=.3, stain="6a3f22"),
        KAYRAK=tonlu(P("e_kayrak", "1c2030", "46526a", "8a9aa8", moss=.30, moss_color="4f7050", edge=.9, bump=.5, scale=2.0)),
        TAS=P("e_tas", "2c2a2e", "6e675e", "b8aa92", moss=.30, moss_color="4c6a48", crack=.6, stain="7a5a3c", edge=.9, scale=1.6, bump=.6),
        BACA=orgu(P("e_baca", "2c2020", "7c5646", "b88a6c", moss=.18, moss_color="4c6a48", stain="4a3438", edge=.8, scale=1.6)),
        DEMIR=P("e_demir", "101016", "32323e", "7c7884", scale=2.2, stain="a0582c", edge=1.0),
        PIRINC=P("e_pirinc", "2e1c0c", "9a6a2a", "f2cc7c", scale=2.4, edge=1.0),
        KUTU=P("e_kutu", "2c0e0c", "8a3022", "d07a50", scale=2.0, edge=1.0, stain="4a2a20", crack=.3),
        KARA=P("e_kara", "030307", "0b0a12", "181620", edge=.1),
        KOK=P("e_kok", "1e1512", "5c4434", "a08464", scale=2.4, stroke=(1.6, 1.6, .5), bump=.9, edge=.9),
        TOPRAK=P("e_toprak", "120c0a", "3a281e", "6c5038", scale=2.6, bump=1.0, edge=.7, moss=.45, moss_color="4a6a3a", crack=.5),
        PASPAS=P("e_paspas", "2e1c10", "7a5430", "b88a54", scale=3.5, stroke=(1, 3, 1), bump=.9, edge=.7),
        KURU=P("e_kuru", "2a2214", "6e6034", "b4a05c", scale=3.0, edge=.7),
        OT=P("e_ot", "16281a", "44683a", "92a860", scale=2.5, edge=.6),
        IP=P("e_ip", "3c3022", "8a724e", "c8ae7c", scale=4, edge=.5),
        IC=isikli(golgesiz(P("e_ic", "1a1210", "4e3626", "8a6444", scale=1.8, stroke=(.5, 2, 2), edge=.7, bump=.5))),
        SOFRA=isikli(golgesiz(P("e_sofra", "6a5c44", "b0a07a", "dcd0a8", scale=2.4, edge=.6, bump=.3))))
