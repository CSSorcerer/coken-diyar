"""MDL_130 The Sorting Engine / Ayıklama Makinesi (BOS_005): loncanın büyük ayıklama dolabı. Saat durduğunda haznesinde tek mektup kaldı; zarfın adres yeri boştu. Kimse gelip kapatmadı.
Önü geriye yatık kırk mektup gözü (8x5). Biri "NOT FOUND": ağzına kadar dolu, taşmış. Alnındaki sayaç her şeyi anlatır: SORTED 4,812,006 / NOT FOUND 1. Kuğu boynunda yeşil okuma merceği (gözü);
solunda (+X) damga presi, sağında (-X) mektup tırmığı, tepesinde çan (RING WHEN DONE: hiç çalmadı) ve kayışla bağlı üç makara. Yürümez: kendi bandından yapılma paletlerin üstünde kayar.
Haznesi parmaklıklıdır; son mektup iki dişli merdanenin üstünde, parmaklığın arkasında durur ve hep görünür. Yanında gece kâtibinin iğnelediği not: LEAVE ON, one letter left.
Klipler ve darbe anı (%70 = uyarı sonu): idle run fan(.7) press(.9) sort(1.3) belts(1.0) cast(1.0) gulp(3.2 sn; kapak 1.2'de açıktır, açık kalır) jam(döngü) hurt stage(2.0)
Son: die(8.0: çan bir kez çalar, kırk göz sırayla kapanır, tırmık son mektubu "Not Found"a götürürken durur, mercek bakar, yeşilden altına döner, mektup boş bir göze girer) -> stay(döngü).
Kemik `goz` yeşil, `altin` altın mercek; `isik` ölünce yanan tek göz; `kor` haznenin ateşi; `deste` yelpaze mektupları; `kepenk0-5` göz kapakları: bir kapak iki komşu kemiğe bağlıdır,
kemikler sırayla inince kırk kapak soldan sağa, üstten alta tek tek kapanır. Atlas tek başına: assets/textures/ayiklama_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from saat import *

# ================= Resimler
SAYAC, YOK, KIRPIK, SON_ZARF, OK_, YUZU, CAN_, NOT_, ARMA_, ZARF_, YONLER, BAKIM = range(12)
def resimler2():
    c = 384; sheet = Image.new("RGBA", (c * 4, c * 4), (0, 0, 0, 0)); rnd = random.Random(130); F = lambda s, f=FONT: ImageFont.truetype(str(f), s)
    KAGIT, INK, PIR, KOYU, IS = (240, 230, 200, 255), (26, 24, 44, 255), (246, 206, 118, 255), (22, 14, 12, 255), (120, 30, 24, 255)
    def cell(n, f, w=384, h=384):
        im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); f(ImageDraw.Draw(im), w, h); sheet.paste(im.resize((c, c), Image.LANCZOS), ((n % 4) * c, (n // 4) * c))
    def orta(d, x, y, t, s, col, w=2, f=FONT, a="mm"): d.text((x, y), t, font=F(s, f), fill=col, anchor=a, stroke_width=w, stroke_fill=col)
    def sayac(d, w, h): # Alın levhası: 4,812,006 mektup yerini buldu, biri bulmadı
        d.rectangle([0, 0, w, h], fill=(20, 24, 30, 255)); d.rectangle([12, 12, w - 12, h - 12], outline=PIR, width=12)
        orta(d, 52, 98, "SORTED", 122, PIR, 3, a="lm"); orta(d, w - 50, 98, "4,812,006", 122, KAGIT, 3, a="rm"); d.line([(40, h / 2), (w - 40, h / 2)], fill=PIR, width=5)
        orta(d, 52, 218, "NOT FOUND", 122, PIR, 3, a="lm"); d.rectangle([w - 170, 166, w - 46, 280], fill=(255, 150, 60, 255)); orta(d, w - 108, 220, "1", 128, KOYU, 6)
    def yok(d, w, h): d.rectangle([0, 0, w, h], fill=(214, 156, 72, 255), outline=(255, 226, 150, 255), width=10); orta(d, w / 2, h / 2 + 2, "NOT FOUND", 128, KOYU, 5, SANS)
    def kirpik(d, w, h): # Kapanan göz: kapak çizgisi ve altı kirpik
        d.rectangle([10, 10, w - 10, h - 10], outline=(60, 34, 16, 255), width=10); d.arc([70, 40, w - 70, 250], 20, 160, fill=(40, 22, 14, 255), width=20)
        for k in range(5): a = math.radians(34 + k * 28); x, y = w / 2 + math.cos(a) * 122, 145 + math.sin(a) * 105; d.line([(x, y), (x + math.cos(a) * 44, y + math.sin(a) * 40)], fill=(40, 22, 14, 255), width=15)
    def son(d, w, h): # Son mektup: pulu var, "To" var, gerisi boş
        d.rectangle([0, 0, w, h], fill=(252, 244, 218, 255), outline=(176, 146, 96, 255), width=9); d.rectangle([w - 112, 24, w - 28, 124], fill=(64, 116, 122, 255), outline=(250, 244, 222, 255), width=7); d.ellipse([w - 92, 48, w - 48, 92], fill=(246, 206, 118, 255))
        orta(d, 40, 118, "To", 112, INK, 3, a="lm")
        for y in (196, 256): d.line([(48, y), (w - 60, y)], fill=(150, 140, 150, 255), width=6)
    def ok(d, w, h):
        for y in (40, 232): d.line([(70, y + 84), (192, y), (314, y + 84)], fill=PIR, width=40, joint="curve")
    def yuzu(d, w, h): d.ellipse([4, 4, w - 4, h - 4], fill=(150, 48, 40, 255)); d.ellipse([26, 26, w - 26, h - 26], outline=(250, 214, 190, 255), width=10); orta(d, w / 2, 140, "NOT", 128, (255, 226, 200, 255), 4); orta(d, w / 2, 248, "FOUND", 112, (255, 226, 200, 255), 4)
    def can(d, w, h): orta(d, w / 2, 100, "RING", 150, KOYU, 5); orta(d, w / 2, 250, "WHEN DONE", 92, KOYU, 4)
    def not_(d, w, h):
        d.polygon([(8, 14), (376, 4), (380, 360), (290, 376), (12, 380)], fill=KAGIT); orta(d, 192, 76, "LEAVE", 116, IS, 4); orta(d, 192, 170, "ON", 122, IS, 5); orta(d, 192, 262, "one letter", 76, INK, 2); orta(d, 192, 328, "left", 80, INK, 2)
    def arma(d, w, h): # Fener Postası: önce ışık, sonra koli
        g = PIR; d.ellipse([14, 14, 370, 370], outline=g, width=20); d.polygon([(142, 92), (242, 92), (262, 208), (122, 208)], outline=g, width=16); d.arc([152, 44, 232, 124], 180, 360, fill=g, width=14); d.line([(192, 120), (192, 188)], fill=g, width=28); d.rectangle([120, 236, 264, 318], outline=g, width=16); d.line([(192, 236), (192, 318)], fill=g, width=12); d.line([(120, 274), (264, 274)], fill=g, width=12)
    def zarf(d, w, h):
        d.rectangle([0, 0, w, h], outline=(130, 108, 78, 255), width=8); d.rectangle([w - 90, 24, w - 26, 100], fill=(110, 70, 60, 255))
        for k in range(3): y = 130 + k * 42; pts = [(40 + q * 22, y + rnd.uniform(-12, 8)) for q in range(int(rnd.uniform(6, 11)))]; d.line(pts, fill=INK, width=9, joint="curve")
    def yonler(d, w, h): # Raf şeridi: mektubun gittiği yerler
        for k, t in enumerate(("Mossgate", "Low Lane", "Fountain St", "The Hill")): x = (k + .5) * w / 4; d.rectangle([x - w / 8 + 14, 14, x + w / 8 - 14, h - 14], fill=KAGIT, outline=(120, 86, 40, 255), width=7); orta(d, x, h / 2, t, 58, INK, 2)
    def bakim(d, w, h): d.rectangle([6, 6, w - 6, h - 6], fill=(34, 34, 42, 255), outline=PIR, width=14); orta(d, w / 2, 78, "SERVICED", 74, PIR, 2); orta(d, w / 2, 176, "11:59", 124, KAGIT, 4); orta(d, w / 2, 292, "NEXT: soon", 66, PIR, 2)
    for n, f, w, h in ((SAYAC, sayac, 1180, 300), (YOK, yok, 760, 170), (KIRPIK, kirpik, 384, 384), (SON_ZARF, son, 460, 310), (OK_, ok, 384, 384), (YUZU, yuzu, 384, 384), (CAN_, can, 500, 330), (NOT_, not_, 384, 384), (ARMA_, arma, 384, 384), (ZARF_, zarf, 420, 280), (YONLER, yonler, 1240, 110), (BAKIM, bakim, 384, 384)): cell(n, f, w, h)
    p = pathlib.Path(tempfile.mkdtemp()) / "ayiklama.png"; sheet.save(p); return str(p)
posta._sheet[0] = resimler2()

# ================= Ölçüler
P0, EU, EN = V((0, -.60, 1.14)), V((0, .2095, .9778)), V((0, -.9778, .2095)) # Kırk gözün yatık düzlemi: taban, yukarı, dışarı
YUZ_ = Matrix.Translation(P0) @ Matrix((V((1, 0, 0)), EU, EN)).transposed().to_4x4()
CP, RP, V0 = .187, .208, .055 # Göz aralığı, sıra aralığı, ilk sıranın başı
def goz_yer(r, c, d=0.0, du=0.0, dv=0.0): return YUZ_ @ V(((c - 3.5) * CP + du, V0 + (r + .5) * RP + dv, d)) # r: alttan, c: soldan (bakana göre)
YOK_R, YOK_C, BOS_R, BOS_C = 2, 5, 3, 2 # "Not Found" ve sonunda mektubun girdiği boş göz
LC = V((0, -.86, 3.04)); LN = V((0, -1, .10)).normalized() # Mercek
MK = [("makara_a", -.60, .27, 2.63), ("makara_b", 0, .33, 2.72), ("makara_c", .60, .29, 2.65)]; MY = .33 # Makaralar (Y ekseninde)
TP, TR, TY, TZ_ = .2042, .26, -.66, .315; TL = TP * 6 # Palet: adım, yarıçap, ön teker, yükseklik, düz boy
HK, HA, HB = V((0, -1.04, 1.02)), V((0, -.915, .83)), V((0, -.690, .83)) # Kapak menteşesi, merdaneler
MM = V((0, -.80, .955)); MN = V((0, -.22, 1)).normalized() # Haznedeki son mektup
SH, EL, WR = V((-.90, -.05, 1.95)), V((-1.55, .15, 2.46)), V((-1.30, -.78, 1.50)); TD = V((.05, -.40, -.92)).normalized() # Tırmık kolu
PB, PX_ = V((.86, -.16, 1.62)), V((1.36, -.18, 0)) # Pres kolu ve ekseni
DC = V((0, -2.0, 1.75)) # Yelpaze destesinin yayı

def derin(m, taban=.16, y0=-.21, y1=.03):
    """Gözün dibi karanlık, ağzı aydınlık: yatık düzleme olan derinlik boyaya işlenir."""
    golgesiz(m); d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry"); rel = d.n("ShaderNodeVectorMath", "SUBTRACT", i0=geo.outputs["Position"], i1=P0).outputs[0]
    q = d.n("ShaderNodeVectorMath", "DOT_PRODUCT", i0=rel, i1=EN).outputs["Value"]; k = d.M("ADD", taban, d.M("MULTIPLY", d.S(q, y0, y1), 1 - taban)); return d.bitir(d.n("ShaderNodeVectorMath", "SCALE", i0=c).outputs[0] if False else d.X(k, (0.004, .003, .006), c), h)

def band(yol_, w, kal, mat):
    """Kapalı kayış: yol_ (x, z) noktaları; dış, iç ve ön yüz."""
    bm = bmesh.new(); n = len(yol_); cx, cz = sum(p[0] for p in yol_) / n, sum(p[1] for p in yol_) / n; S = []
    for x, z in yol_:
        k = V((x - cx, 0, z - cz)).normalized() * kal; S.append([bm.verts.new((x + k.x * a, MY + b, z + k.z * a)) for a, b in ((0, -w), (1, -w), (1, w), (0, w))])
    for k in range(n):
        a, b = S[k], S[(k + 1) % n]
        for i in range(4): bm.faces.new((a[i], a[(i + 1) % 4], b[(i + 1) % 4], b[i]))
    return make(bm, mat, 0, sharp=40)

def zarf_(mat, w=.24, h=.16, k=.004): return levha([(-w / 2, -h / 2, 0), (w / 2, -h / 2, 0), (w / 2, h / 2, 0), (-w / 2, h / 2, 0)], mat, (0, 0, k), (0, 0, -k))

def makine():
    WOOD = paint("a_ceviz", "1c0c07", "5c311b", "b06e3c", scale=1.5, stroke=(2.6, 2.6, .30), bump=.7, edge=1.0, crack=.25, stain="3a1c2a"); WOODX = paint("a_ceviz_yatay", "1c0c07", "643720", "bc7844", scale=1.5, stroke=(.30, 2.6, 2.6), bump=.7, edge=1.0, crack=.2); PANEL = paint("a_ayna", "120806", "3c2016", "7c4a2c", scale=1.6, stroke=(2.4, 2.4, .35), bump=.5, edge=.9)
    BRASS = paint("a_pirinc", "3a200a", "aa7628", "ffd880", scale=1.9, edge=1.0, bump=.35, crack=.1, stain="2a6a5a"); OLD = paint("a_pirinc_eski", "2a1a0c", "7e5a28", "dcae62", scale=2.2, edge=1.0, bump=.5, stain="1a5a50"); IRON = paint("a_demir", "0a0c12", "2e323e", "8e98ac", scale=1.7, edge=1.0, bump=.5, stain="6a3a1c"); COPPER = paint("a_bakir", "2a0e08", "8a4426", "e89a66", scale=2, edge=1.0, bump=.4, stain="1a6a5a")
    BELT = paint("a_kayis", "140c0a", "48332a", "8e6e58", scale=2.6, stroke=(1, 1, 1), edge=1.0, bump=.6, crack=.3); PAD = paint("a_palet", "120d0c", "3e3230", "8c7870", scale=2.0, edge=1.0, bump=.7, crack=.3); DARK = paint("a_kara", "020204", "07070c", "12121a", edge=.1); GLASS = paint("a_cam", "04100e", "0c2824", "3c7468", scale=1.4, edge=.6, bump=.1)
    RAF = derin(paint("a_raf", "2a140a", "7a4526", "cc8a50", scale=1.8, stroke=(1.6, 1.6, .5), edge=1.0, bump=.5)); DIP = derin(paint("a_dip", "0c0708", "241614", "3c2620", scale=1.6, edge=.2, bump=.4), .12)
    ENV = derin(paint("a_zarf", "9a8a68", "e2d4ac", "fdf4d6", scale=2.2, edge=.7, bump=.25), .42); DESTE = derin(cizgili(paint("a_deste", "8a7a58", "d8c89c", "f8ecc8", scale=3, edge=.4, bump=.6), "4a3a28", .021, 2, .30, .85), .38); PAPER = paint("a_kagit", "a8987a", "ece0ba", "fff8e0", scale=2, edge=.5, bump=.2); SON = golgesiz(paint("a_son", "e8dcb8", "fbf3d6", "fffdf0", scale=2, edge=.2, bump=.1))
    LID = paint("a_kepenk", "5a3812", "b8842e", "f4cc78", scale=2.2, edge=.7, bump=.25); INK_ = paint("a_murekkep", "3a0e12", "963a34", "e08a78", scale=2.4, edge=.9, bump=.3); BOARD = paint("a_tahta", "0a0c10", "1a1e26", "4a5260", scale=1.6, edge=.8, bump=.2); ROL = golgesiz(paint("a_merdane", "1a1008", "7a5426", "e0b060", scale=2.4, edge=1.0, bump=.5))
    EYE, EYE2, GL1, GL2, FIRE, CORE, SEAL, NUR_ = light("goz", "3dff9a"), light("goz_ic", "b4ffd6"), light("altin", "ffc04a"), light("altin_ic", "fff0b8"), light("kor", "ff7a2e"), light("oz", "ffc860"), light("muhur", "ff8a34"), light("nur", "ffd672")
    # Yazılar
    SC, SN_ = V((0, -.46, 2.42)), V((0, -.80, .60)).normalized(); damga(BOARD, SAYAC, SC, SN_, (0, 0, 1), 1.24, .33, .1, yuz=.6); nf = goz_yer(YOK_R, YOK_C, .05, 0, -.118); damga(BRASS, YOK, nf, EN, EU, .35, .085, .03, yuz=.7)
    damga(LID, KIRPIK, goz_yer(0, 0), EN, EU, CP * 8, RP * 8, .06, tekrar=8, yuz=.7, guc=.8); damga(SON, SON_ZARF, MM, MN, (0, 1, 0), .46, .31, .05, yuz=.5); damga(PAPER, ZARF_, DC, (0, -1, 0), (0, 0, 1), .30, .20, .01)
    damga(OLD, YUZU, (PX_.x, PX_.y - .36, .80), (0, -1, 0), (0, 0, 1), .36, .30, .16, yuz=.35); damga(INK_, YUZU, (PX_.x, PX_.y, .55), (0, 0, -1), (0, -1, 0), .60, .60, .06); damga(BRASS, CAN_, (0, .02, 3.20), (0, -1, 0), (0, 0, 1), .30, .22, .14, yuz=.35)
    damga(PANEL, ARMA_, (.89, .02, 1.72), (1, 0, 0), (0, 0, 1), .56, .56, .12); damga(PANEL, ARMA_, (-.89, .02, 1.36), (-1, 0, 0), (0, 0, 1), .50, .50, .12); damga(PAPER, NOT_, (.93, -.36, 1.06), (1, 0, 0), (0, 0, 1), .30, .30, .05); damga(BOARD, BAKIM, (0, .55, 1.95), (0, 1, 0), (0, 0, 1), .44, .44, .08, yuz=.6)
    damga(BELT, OK_, (0, MY, 2.6), (0, -1, 0), (1, 0, 0), .01, .01, .001)
    for r in (0, 4): damga(RAF, YONLER, YUZ_ @ V((0, V0 + (r + (0 if r == 0 else 1)) * RP + (-.012 if r == 0 else .012), .03)), EN, EU, CP * 8, .06, .02, yuz=.8)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, .66)), "teker_on": ("kok", (0, TY, TZ_)), "teker_ark": ("kok", (0, TY + TL, TZ_)), "palet": ("kok", (0, 0, TZ_ + TR)),
        "boyun1": ("govde", (0, -.20, 2.32)), "boyun2": ("boyun1", (0, -.10, 2.90)), "mercek": ("boyun2", (0, -.70, 3.08)), "goz": ("mercek", tuple(LC - LN * .02)), "altin": ("mercek", tuple(LC - LN * .02)), "can": ("govde", (0, .16, 3.50)),
        "kapak": ("govde", tuple(HK)), "disli_a": ("govde", tuple(HA)), "disli_b": ("govde", tuple(HB)), "mektup": ("govde", tuple(MM)), "kor": ("govde", (0, -.80, .70)), "isik": ("govde", tuple(goz_yer(BOS_R, BOS_C, -.17))), "deste": ("govde", tuple(DC)),
        "tirmik_kol": ("govde", tuple(SH)), "tirmik_on": ("tirmik_kol", tuple(EL)), "tirmik": ("tirmik_on", tuple(WR)), "pres_kol": ("govde", tuple(PB)), "pres": ("pres_kol", (PX_.x, PX_.y, 1.62))}
    for n, x, r, z in MK: bones[n] = ("govde", (x, MY, z))
    for k in range(6): bones["kepenk%d" % k] = ("govde", (0, -.48 + .04 * (5 - k), 2.1 - .2 * k))
    b = Beden("MDL_130", bones); K = lambda o, h="govde": b.koy(o, h)
    # ---- Gövde: iki yan duvar (önü yatık), taban, tepe, arka
    PR = [(.50, .74), (.50, 2.30), (-.375, 2.30), (-.615, 1.14), (-.615, .74)]
    for s in (-1, 1):
        K(levha([(s * .83, y, z) for y, z in PR], WOOD, (.05, 0, 0), (-.05, 0, 0)))
        K(levha([(s * .885, y, z) for y, z in ((.38, .92), (.38, 2.14), (-.29, 2.14), (-.47, 1.20), (-.47, .92))], PANEL, (.008 * s, 0, 0), (-.012 * s, 0, 0)))
        for (y, z), (y2, z2) in (((-.375, 2.30), (-.615, 1.14)), ((-.615, 1.14), (-.615, .74))): K(cubuk((s * .85, y - .01, z), (s * .85, y2 - .01, z2), .09, .05, BRASS, (0, -1, .2)))
        K(cubuk((s * .85, .50, .74), (s * .85, .50, 2.32), .09, .05, BRASS, (0, 1, 0)))
        for y, z in ((.30, .84), (-.52, .84), (.30, 2.22), (-.32, 2.22)): K(tr(lathe([(.030, 0), (.018, .022)], BRASS, 6, 0), yonel((s * .885, y, z), (s, 0, 0))))
    K(put(block((1.74, 1.18, .10), IRON, 0, 0, .02), (0, -.05, .70))); K(put(block((1.10, 1.30, .34), IRON, 0, 0, .04), (0, -.05, .46)), "kok"); K(put(block((1.64, .05, 1.52), PANEL, .0, 0, 0), (0, .485, 1.52)))
    K(put(block((1.80, .98, .07), WOODX, 0, 0, .02), (0, .055, 2.315))); K(put(block((1.62, .05, .42), WOODX, 0, 0, 0), (0, -.595, .93)))
    K(cubuk((-.90, -.435, 2.345), (.90, -.435, 2.345), .05, .05, BRASS)); K(cubuk((-.90, .545, 2.345), (.90, .545, 2.345), .05, .05, BRASS))
    # Kırk göz: dip, 9 dikme, 6 raf
    K(tr(put(block((8 * CP + .1, 5 * RP + .1, .02), DIP, 0, 0, 0), (0, V0 + 2.5 * RP, -.205)), YUZ_))
    for c in range(9): K(tr(put(block((.024 if c % 8 else .10, 5 * RP + .06, .22), RAF, 0, 0, 0), ((c - 4) * CP + (0 if c % 8 else .04 * (1 if c else -1)), V0 + 2.5 * RP, -.09)), YUZ_))
    for r in range(6): K(tr(put(block((8 * CP + .16, .026 if r % 5 else .066, .235), RAF, 0, 0, 0), (0, V0 + r * RP + (0 if r % 5 else .018 * (1 if r else -1)), -.085)), YUZ_))
    # Kapaklar: dinlenişte kapalı durur, klipler açar; alt kenarı iki komşu kepenk kemiğine bağlı
    for n in range(40):
        r, c = 4 - n // 8, n % 8
        if (r, c) in ((YOK_R, YOK_C), (BOS_R, BOS_C)): continue
        w, h_ = CP / 2 - .012, RP / 2 - .013; k, f = n // 8, (n % 8) / 8; q = quad4([goz_yer(r, c, -.012, x, y) for x, y in ((-w, -h_), (w, -h_), (w, h_), (-w, h_))], LID); ust = (goz_yer(r, c, 0, 0, 0) - P0).dot(EU); K(q, lambda co, ust=ust, k=k, f=f: {"govde": 1.0} if (co - P0).dot(EU) > ust else {"kepenk%d" % k: 1 - f, "kepenk%d" % (k + 1): f})
    # Gözlerdeki mektuplar: kimi dolu, kimi tek, çoğu boş (yerini bulmuş)
    dolu = {(4, 0): 2, (4, 3): 1, (4, 6): 3, (3, 0): 1, (3, 4): 2, (3, 7): 1, (2, 1): 3, (2, 3): 1, (2, 7): 2, (1, 0): 2, (1, 2): 1, (1, 6): 1, (0, 1): 1, (0, 3): 3, (0, 7): 2, (1, 4): 2, (0, 5): 1}
    for (r, c), n in dolu.items():
        if n > 1: h_ = .045 * n; K(tr(put(block((.135, h_, .15), DESTE, 0, 0, 0), (0, -.09 + h_ / 2, 0), (0, 0, R(-.05, .05))), Matrix.Translation(goz_yer(r, c, -.10)) @ YUZ_.to_3x3().to_4x4()))
        if n != 2: K(tr(zarf_(ENV, .145, .115, .003), Matrix.Translation(goz_yer(r, c, -.05, R(-.01, .01), -.03)) @ YUZ_.to_3x3().to_4x4() @ Euler((-.35, 0, R(-.2, .2))).to_matrix().to_4x4()))
    # "Not Found": taşmış göz, eğri çakılmış levhası, altına dökülenler
    for k in range(7): a = R(-.35, .35); K(tr(zarf_(PAPER, .19, .13, .004), Matrix.Translation(goz_yer(YOK_R, YOK_C, .01 + k * .014, R(-.03, .03), -.055 + k * .022)) @ YUZ_.to_3x3().to_4x4() @ Euler((-.95 + k * .10, R(-.15, .15), a)).to_matrix().to_4x4()))
    K(tr(put(block((.36, .095, .016), BRASS, 0, 0, 0), (0, 0, 0)), Matrix.Translation(nf - EN * .008) @ YUZ_.to_3x3().to_4x4() @ Matrix.Rotation(-.06, 4, 'Z')))
    for x, y, z, a in ((.30, -.66, 1.155, .4), (.52, -.665, 1.15, -.5), (.62, -.67, 1.16, 1.2)): K(put(zarf_(PAPER, .20, .14), (x, y - .02, z), (.25, R(-.1, .1), a)))
    K(put(block((1.72, .17, .05), WOODX, 0, 0, .012), (0, -.675, 1.115))) # Tezgâh kenarı
    # Alın levhası: sayaç
    m = yonel(SC, SN_); K(tr(put(block((1.34, .40, .05), WOODX, 0, 0, .012), (0, 0, -.035)), m)); K(tr(put(block((1.24, .33, .02), BOARD, 0, 0, 0), (0, 0, -.005)), m))
    for x in (-1, 1): K(tr(lathe([(.040, 0), (.026, .035), (.006, .045)], BRASS, 7, 0), m @ Matrix.Translation((x * .65, 0, -.01)))); K(cubuk((x * .5, -.42, 2.33), (x * .5, -.28, 2.52), .05, .05, IRON, (1, 0, 0)))
    # ---- Hazne: öne çıkan ağız; içinde iki dişli merdane, son mektup, dipte kor
    K(levha([(x, -1.04, 1.02) if k < 2 else (x, -.93, .58) for k, x in enumerate((-.54, .54, .50, -.50))], WOODX, (0, -.02, 0), (0, .02, 0))); K(put(block((1.0, .36, .04), IRON, 0, 0, 0), (0, -.76, .60)))
    for s in (-1, 1): K(levha([(s * .53, y, z) for y, z in ((-1.04, 1.02), (-.60, 1.12), (-.60, .58), (-.93, .58))], WOOD, (.025, 0, 0), (-.025, 0, 0))); K(cubuk((s * .53, -1.06, 1.03), (s * .53, -.62, 1.13), .075, .04, BRASS)); K(quad4([(s * .503, y, z) for y, z in (((-1.02, 1.01), (-.62, 1.10), (-.62, .62), (-.92, .62)) if s > 0 else ((-.92, .62), (-.62, .62), (-.62, 1.10), (-1.02, 1.01)))], DARK))
    K(cubuk((-.57, -1.05, 1.03), (.57, -1.05, 1.03), .07, .05, BRASS)); K(quad4([(-.5, -1.015, 1.01), (-.5, -.905, .62), (.5, -.905, .62), (.5, -1.015, 1.01)], DARK)); K(quad4([(-.5, -.625, .62), (-.5, -.625, 1.1), (.5, -.625, 1.1), (.5, -.625, .62)], DARK))
    for bn, C in (("disli_a", HA), ("disli_b", HB)):
        prof = [(.062 if k % 2 else .108) for k in range(16)]; bm = bmesh.new(); S = [[bm.verts.new((x, C.y + math.cos(math.tau * k / 16) * q, C.z + math.sin(math.tau * k / 16) * q)) for k, q in enumerate(prof)] for x in (-.46, .46)]
        for k in range(16): bm.faces.new((S[0][k], S[0][(k + 1) % 16], S[1][(k + 1) % 16], S[1][k]))
        K(make(bm, ROL, 0, sharp=30), bn)
    K(tr(zarf_(SON, .46, .31, .006), yonel(MM, MN, (0, 1, 0))), "mektup")
    b.isi(quad4([(-.46, -.90, .68), (.46, -.90, .68), (.46, -.64, .68), (-.46, -.64, .68)], FIRE), "kor"); b.isi(quad4([(-.34, -.84, .70), (.34, -.84, .70), (.34, -.72, .70), (-.34, -.72, .70)], CORE), "kor")
    for k in range(5): x = -.36 + k * .18; b.isi(tube([(V((x, -.80, .70)), .06), (V((x + .01, -.80, .80)), .045), (V((x - .01, -.80, .95 + .05 * (k % 2))), .003)], FIRE if k % 2 else CORE, 4), "kor")
    # Parmaklık kapak: alt çene; dişleri arkada tezgâha değer
    KE = V((0, -.625, 1.125)); kd = KE - HK
    for x in (-.45, -.225, 0, .225, .45): K(tube([(V((x, HK.y, HK.z + .03)), .016), (V((x, HK.y, HK.z + .03)) + kd * .5 + V((0, 0, .035)), .017), (V((x, KE.y, KE.z + .02)), .016)], BRASS, 4), "kapak")
    K(cubuk((-.49, HK.y, HK.z + .035), (.49, HK.y, HK.z + .035), .05, .045, OLD), "kapak"); K(cubuk((-.49, KE.y, KE.z + .025), (.49, KE.y, KE.z + .025), .045, .04, BRASS), "kapak")
    for k in range(8): x = -.42 + k * .12; K(diken((x, KE.y - .01, KE.z + .02), (x, KE.y + .035, KE.z + .11), .028, BRASS, 4), "kapak")
    K(tube([(V((-.10, HK.y - .03, .96)), .014), (V((-.08, HK.y - .09, .90)), .016), (V((.08, HK.y - .09, .90)), .016), (V((.10, HK.y - .03, .96)), .014)], BRASS, 4), "kapak")
    # ---- Makaralar, kayış, yatakları
    for n, x, r, z in MK:
        m = Matrix.Translation((x, MY, z)) @ Matrix.Rotation(math.pi / 2, 4, 'X'); K(tr(cember([(r - .07, -.055), (r, -.055), (r - .03, 0), (r, .055), (r - .07, .055)], BRASS, 16), m), n); K(tr(cember([(r - .07, .055), (r - .075, 0), (r - .07, -.055)], OLD, 16), m), n); K(tr(lathe([(.075, -.08), (.075, .07), (.035, .10)], OLD, 8, 0), m), n)
        for k in range(5): a = math.tau * k / 5 + .3; d = V((math.cos(a), 0, math.sin(a))); K(cubuk(V((x, MY, z)) + d * .06, V((x, MY, z)) + d * (r - .05), .035, .05, COPPER if n == "makara_b" else BRASS, (0, 1, 0)), n)
        K(levha([(x - .11, MY + .11, 2.33), (x + .11, MY + .11, 2.33), (x + .05, MY + .11, z + .05), (x - .05, MY + .11, z + .05)], IRON, (0, .02, 0), (0, -.02, 0)))
    pts = [(x + math.cos(a) * r, z + math.sin(a) * r) for _, x, r, z in MK for a in [math.tau * k / 16 for k in range(16)]]; K(band(zarfla(pts), .035, .022, BELT))
    # ---- Çan: iki direk, boyunduruk; hiç çalmadı, o yüzden pırıl pırıl
    for s in (-1, 1): K(tube([(V((s * .36, .16, 2.33)), .035), (V((s * .30, .16, 2.95)), .028), (V((s * .27, .16, 3.50)), .030)], IRON, 5)); K(put(orb(.045, BRASS, 1, 0), (s * .27, .16, 3.55)))
    K(cubuk((-.29, .16, 3.50), (.29, .16, 3.50), .05, .05, IRON)); K(put(lathe([(.205, 0), (.215, .025), (.165, .09), (.135, .20), (.115, .28), (.06, .325), (.03, .37)], BRASS, 14, 0), (0, .16, 3.10)), "can"); K(put(lathe([(.15, .02), (.19, .005)], DARK, 12, 0), (0, .16, 3.10)), "can"); K(tube([(V((0, .16, 3.25)), .015), (V((0, .16, 3.09)), .02), (V((0, .16, 3.05)), .045), (V((0, .16, 3.00)), .02)], IRON, 5), "can")
    K(cubuk((0, .12, 3.52), (0, .20, 3.52), .10, .09, OLD), "can")
    # ---- Kuğu boyun: halka halka pirinç; ucunda okuma merceği
    N_ = [V(p) for p in ((0, -.20, 2.33), (0, -.11, 2.52), (0, -.075, 2.75), (0, -.12, 2.97), (0, -.27, 3.14), (0, -.48, 3.19), (0, -.66, 3.12), (0, -.74, 3.06))]; pt = []
    for a, c_ in zip(N_, N_[1:]): pt += [(a, .058), (a.lerp(c_, .5), .082)]
    K(tube(pt + [(N_[-1], .06)], BRASS, 7), chain(["boyun1", "boyun2", "mercek"], .16)); K(put(lathe([(.17, 0), (.17, .05), (.10, .09), (.085, .14)], OLD, 10, 0), (0, -.20, 2.345)), "boyun1")
    m = yonel(LC, LN); K(tr(lathe([(.07, -.20), (.13, -.16), (.25, -.07), (.315, -.045), (.330, .0), (.330, .05), (.300, .075), (.268, .06)], BRASS, 16, 0), m), "mercek"); K(tr(lathe([(.27, .045), (.27, .052)], GLASS, 14, 0), m), "mercek")
    def cam(m1, m2, bn): b.isi(tr(kase([(.262, .054), (.215, .105), (.135, .138)], m1, 14, False), m), bn); b.isi(tr(kase([(.135, .138), (.085, .150)], m2, 14, False), m), bn); b.isi(tr(put(orb(.030, m2, 1, 0, scale=(1.5, .8, .4)), (-.12, .125, .128), (0, 0, .7)), m), bn)
    cam(EYE, EYE2, "goz"); cam(GL1, GL2, "altin"); K(tr(kase([(.088, .149), (.05, .158), (.0, .160)], DARK, 12, True), m), "mercek")
    for k in range(8): a = math.tau * k / 8 + .2; K(tr(put(orb(.020, OLD, 0, 0), (math.cos(a) * .318, math.sin(a) * .318, .068)), m), "mercek")
    K(tr(tube([(V((0, -.32, .01)), .035), (V((0, -.37, .01)), .028)], BRASS, 6), m), "mercek"); K(tr(tube([(V((0, -.37, .01)), .034), (V((0, -.46, .01)), .044), (V((0, -.58, .01)), .036), (V((0, -.60, .01)), .016)], WOOD, 6), m), "mercek") # Sapı: bir zamanlar bir elin tuttuğu mercek
    K(tr(cember([(.085, -.012), (.110, -.012), (.110, .012), (.085, .012)], COPPER, 9), m @ Matrix.Translation((.36, .20, .06)) @ Matrix.Rotation(-.5, 4, 'Y')), "mercek"); K(tr(cubuk((.26, .14, .03), (.31, .17, .05), .03, .02, COPPER), m), "mercek")
    # ---- Tırmık (sağ): iki çubuklu üst kol, ceviz ön kol, altı pirinç parmak
    K(tr(lathe([(.17, -.02), (.17, .08), (.10, .13)], OLD, 10, 0), yonel(SH + V((.03, 0, 0)), (-1, 0, 0))))
    d = (EL - SH).normalized()
    for y in (-.065, .065): K(tube([(SH + V((0, y, 0)), .034), (EL + V((0, y, 0)), .030)], IRON, 5), "tirmik_kol")
    K(cubuk(SH.lerp(EL, .30), SH.lerp(EL, .62), .10, .12, BRASS), "tirmik_kol")
    for C, r, bn in ((EL, .125, "tirmik_on"), (WR, .085, "tirmik")): K(tr(lathe([(r * .7, -.11), (r, -.08), (r, .08), (r * .7, .11)], BRASS, 9, 0), yonel(C, (.2, 1, .2) if bn == "tirmik_on" else (1, 0, 0))), bn)
    fd = (WR - EL).normalized(); K(tube([(EL + fd * .08, .055), (EL.lerp(WR, .35), .070), (EL.lerp(WR, .85), .050), (WR, .045)], WOOD, 7), "tirmik_on")
    for t in (.16, .80): K(tube([(EL.lerp(WR, t), .078), (EL.lerp(WR, t + .06), .076)], BRASS, 7), "tirmik_on")
    TB = WR + TD * .30; K(tube([(WR, .035), (TB, .032)], IRON, 5), "tirmik"); K(cubuk(TB + V((-.27, 0, 0)), TB + V((.27, 0, 0)), .07, .06, BRASS), "tirmik"); back = V((0, .92, -.40)).normalized()
    for k in range(6): x = -.235 + k * .094; o = TB + V((x, 0, 0)); K(tube([(o, .024), (o + TD * .12 - back * .04, .022), (o + TD * .24, .018), (o + TD * .30 + back * .07, .004)], BRASS, 4), "tirmik")
    # ---- Pres (sol): iki kirişli kol, yatak, vidalı mil, el çarkı, "NOT FOUND" başlığı
    X, Y = PX_.x, PX_.y; K(tr(lathe([(.16, -.03), (.16, .06), (.10, .10)], OLD, 10, 0), yonel(PB - V((.0, 0, -.12)), (1, 0, 0))))
    for z in (1.44, 1.80): K(cubuk((PB.x - .02, Y, z), (X, Y, z), .12, .09, IRON), "pres_kol")
    K(cubuk((PB.x + .02, Y, 1.46), (X - .16, Y, 1.78), .06, .06, OLD), "pres_kol"); K(put(lathe([(.19, 1.34), (.21, 1.38), (.17, 1.46), (.17, 1.78), (.21, 1.86), (.18, 1.90)], IRON, 11, 0), (X, Y, 0)), "pres_kol")
    for z in (1.50, 1.74): K(put(cember([(.17, -.025), (.195, -.025), (.195, .025), (.17, .025)], BRASS, 11), (X, Y, z)), "pres_kol")
    K(tube([(V((X, Y, z)), .066 if k % 2 else .082) for k, z in enumerate([.98 + q * .115 for q in range(15)])], IRON, 7), "pres")
    K(put(cember([(.215, -.03), (.265, -.03), (.265, .03), (.215, .03)], BRASS, 14), (X, Y, 2.66)), "pres"); K(put(cember([(.215, .03), (.215, -.03)], OLD, 14), (X, Y, 2.66)), "pres"); K(put(lathe([(.09, -.05), (.09, .05), (.04, .11)], BRASS, 8, 0), (X, Y, 2.66)), "pres")
    for k in range(4): a = math.tau * k / 4 + .4; e = V((math.cos(a), math.sin(a), 0)); K(cubuk(V((X, Y, 2.66)) + e * .06, V((X, Y, 2.66)) + e * .23, .045, .035, BRASS), "pres")
    K(put(orb(.045, WOOD, 1, 0), (X + math.cos(-2.0) * .24, Y + math.sin(-2.0) * .24, 2.74)), "pres")
    K(put(lathe([(.33, .60), (.36, .64), (.36, .88), (.33, .92), (.17, .99), (.12, 1.08)], OLD, 16, 0), (X, Y, 0)), "pres"); K(put(lathe([(.33, .54), (.345, .60)], INK_, 16, 0), (X, Y, 0)), "pres")
    for z in (.665, .875): K(put(cember([(.355, -.018), (.380, -.018), (.380, .018), (.355, .018)], BRASS, 16), (X, Y, z)), "pres")
    # ---- Paletler: kendi bandı; üst sıra kayar, ön ve arka teker döner
    for s in (-1, 1):
        x = s * .80; K(put(block((.30, TL, .46), BELT, 0, 0, 0), (x, TY + TL / 2, TZ_)), "kok")
        for bn, y, sg in (("teker_on", TY, -1), ("teker_ark", TY + TL, 1)):
            m = Matrix.Translation((x, y, TZ_)) @ Matrix.Rotation(math.pi / 2, 4, 'Y'); K(tr(lathe([(.18, -.185), (.235, -.17), (.235, .17), (.18, .185)], BELT, 12, 0), m), bn); K(tr(lathe([(.17, .18), (.15, .20), (.06, .20), (.05, .235)] if s > 0 else [(.05, -.235), (.06, -.20), (.15, -.20), (.17, -.18)], BRASS, 9, 0), m), bn)
            for k in range(4): a = math.pi * (k + .5) / 4; q = V((0, math.sin(a) * sg, math.cos(a))); o = put(block((.40, .165, .055), PAD, 0, 0, 0), (0, 0, 0)); K(tr(o, Matrix.Translation(V((x, y, TZ_)) + q * (TR + .012)) @ Matrix.Rotation(-a * sg, 4, 'X')), bn)
        for k in range(6): K(put(block((.40, .165, .055), PAD, 0, 0, 0), (x, TY + (k + .5) * TP, TZ_ + TR + .012)), "palet")
        for k in range(3): K(tr(lathe([(.12, .10), (.11, .185), (.04, .20)] if s > 0 else [(.04, -.20), (.11, -.185), (.12, -.10)], OLD, 9, 0), Matrix.Translation((x, TY + TL * (k + 1) / 4 , TZ_ - .08)) @ Matrix.Rotation(math.pi / 2, 4, 'Y')), "kok")
    # ---- Yanlar ve arka: açık/kapalı kolu ve not, hava boruları
    K(put(block((.03, .17, .34), IRON, 0, 0, .008), (.90, .24, 1.10))); K(tube([(V((.92, .24, 1.06)), .020), (V((1.02, .22, 1.22)), .018)], BRASS, 5)); K(put(orb(.040, INK_, 1, 0), (1.03, .22, 1.24))); K(put(levha([(0, -.15, -.15), (0, .15, -.15), (0, .15, .15), (0, -.15, .15)], PAPER, (.004, 0, 0), (-.004, 0, 0)), (.925, -.36, 1.06), (.0, -.12, 0)))
    for x in (-.52, .52): K(tube([(V((x, .56, .78)), .075), (V((x, .58, 1.60)), .075), (V((x * .96, .56, 2.12)), .075), (V((x * .9, .44, 2.36)), .070)], COPPER, 7)); [K(tube([(V((x, .57, z)), .098), (V((x, .57, z + .06)), .098)], BRASS, 7)) for z in (1.02, 1.62)]
    K(put(block((.48, .03, .48), BOARD, 0, 0, .008), (0, .52, 1.95))); K(put(zarf_(PAPER, .22, .15), (-.52, .02, 2.36), (0, 0, .5))); K(put(zarf_(PAPER, .22, .15), (-.40, -.08, 2.368), (0, .05, -.4)))
    # ---- Saklılar: dokuz mektupluk yelpaze, tek ışıklı göz
    for k in range(9): a = -1.15 + 2.3 * k / 8; q = DC + V((math.sin(a) * .95, -.22 * math.cos(a), -.35 + .62 * math.cos(a))); m = yonel(q, (math.sin(a) * .5, -1, .55)) @ Matrix.Rotation(-a * .55, 4, "Z"); K(tr(zarf_(PAPER, .27, .18, .004), m), "deste"); b.isi(tr(kase([(.042, .006), (.030, .016), (0, .018)], SEAL, 6, True), m), "deste")
    c = goz_yer(BOS_R, BOS_C, -.18); w, h_ = CP / 2 - .014, RP / 2 - .015; b.isi(quad4([goz_yer(BOS_R, BOS_C, -.18, x, y) for x, y in ((-w, -h_), (w, -h_), (w, h_), (-w, h_))], NUR_), "isik")
    for s in (-1, 1): b.isi(quad4([goz_yer(BOS_R, BOS_C, d_, s * w * .99, y) for d_, y in (((-.18, -h_), (-.02, -h_), (-.02, h_), (-.18, h_)) if s < 0 else ((-.02, -h_), (-.18, -h_), (-.18, h_), (-.02, h_)))], GL1), "isik")
    b.isi(quad4([goz_yer(BOS_R, BOS_C, d_, x, -h_ * .99) for x, d_ in ((-w, -.02), (w, -.02), (w, -.18), (-w, -.18))], GL1), "isik")
    klipler(b); return b.kapat()

def quad4(pts, mat):
    bm = bmesh.new(); bm.faces.new([bm.verts.new(V(p)) for p in pts]); bm.normal_update(); return kabuk(bm, mat)
def kase(prof, mat, n, kapali):
    """Dışa bombeli cam: profil dıştan içe; kapali ise ucu tek noktadır."""
    bm = bmesh.new(); S = [[bm.verts.new((math.cos(a) * r, math.sin(a) * r, z)) for a in [math.tau * k / n for k in range(n)]] for r, z in (prof[:-1] if kapali else prof)]
    for a, b in zip(S, S[1:]):
        for k in range(n): bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    if kapali:
        t = bm.verts.new((0, 0, prof[-1][1]))
        for k in range(n): bm.faces.new((S[-1][k], S[-1][(k + 1) % n], t))
    bm.normal_update(); return kabuk(bm, mat, 80)
def zarfla(pts):
    """Dış sınır (dışbükey zarf): kayışın yolu."""
    P = sorted(set((round(x, 4), round(z, 4)) for x, z in pts)); cr = lambda o, a, b: (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]); out = []
    for seq in (P, P[::-1]):
        h = []
        for p in seq:
            while len(h) > 1 and cr(h[-2], h[-1], p) <= 1e-6: h.pop()
            h.append(p)
        out += h[:-1]
    return out

# ================= Duruş yardımcıları
ACIK = .176 # Kapağın kalkma boyu
KOL = ("tirmik_kol", "tirmik_on", "tirmik"); UST_ = ("kok", "govde")
def kur(p, tir=None, yon=None, burk=0.0, goz=1.0, dirsek=(-.55, .35, .8)):
    """Eksikleri tamamlar: saklılar saklı, kapaklar açık (goz: 0 kapalı-1 açık, ya da altı değer), tırmık hedefte."""
    for k, v in {"altin.s": .02, "kor.s": .02, "isik.s": .02, "deste.s": .02, "deste.p": (0, .9, -.2)}.items(): p.setdefault(k, v)
    g = goz if hasattr(goz, "__len__") else [goz] * 6
    for k in range(6): p["kepenk%d.p" % k] = tuple(EU * ACIK * g[k])
    y = TD if yon is None else V(yon).normalized(); q = Matrix.Rotation(burk, 3, y) @ TD.rotation_difference(y).to_matrix(); e = q.to_euler('XYZ')
    return uzuv(p, UST_, KOL, WR if tir is None else tir, dirsek, (e.x, e.y, e.z))
def donen(p, a, b=None, m=0.0):
    """Makaralar (a: beşte bir tur sayısı) ve merdaneler (m: diş sayısı)."""
    u = math.tau / 5; p["makara_a"] = (0, -u * a * 1.25, 0); p["makara_b"] = (0, -u * a, 0); p["makara_c"] = (0, -u * a * 1.25, 0); v = math.tau / 8; p["disli_a"] = (v * m, 0, 0); p["disli_b"] = (-v * m, 0, 0); return p
def palet(p, n): p["palet.p"] = (0, -TP * (n % 1.0), 0); p["teker_on"] = p["teker_ark"] = (math.pi / 4 * n, 0, 0); return p
def kirp(t, *anlar):
    """Kırk gözün kırpması: dalga soldan sağa, üstten alta geçer."""
    return [min([1.0] + [1 - .92 * max(0, 1 - abs(t - a - k * .008) / .016) for a in anlar]) for k in range(6)]

def klipler(b):
    T = math.tau
    BO = lambda x=0, z=0, x2=0, z2=0, mx=0, mz=0, my=0: {"boyun1": (x, 0, z), "boyun2": (x2, 0, z2), "mercek": (mx, my, mz)}
    BAS = BO(0, 0, .04, 0, -.18) # Mercek hep azıcık yukarı bakar: yukarıdaki oyuncu yüzünü görsün
    def soluk(t, n=1, g=1.0):
        s = wave(t, n) * g; return {"govde.p": (0, 0, .008 * s), "boyun1": (.02 * wave(t, n, -.1) * g, 0, 0), "boyun2": (.03 * wave(t, n, -.2) * g, 0, 0), "can": (.03 * wave(t, 2 * n, -.1) * g, 0, 0), "pres.p": (0, 0, .015 * wave(t, n, .3) * g)}
    def idle(t):
        """Boşta çalışır: makaralar döner, sıradaki mektubu bekler. Mercek salona bakar, sonra eğilip parmaklığın arkasındaki mektuba: adres yazılmış mı? Yazılmamış. Tırmığı parmaklığa iki kez dokunur, geri çekilir."""
        h = key(t, (.34, 0), (.46, 1), (.70, 1), (.82, 0)); y = key(t, (.04, 0), (.14, 1), (.22, 1), (.32, 0)); ta = max(0, 1 - abs(t - .53) / .025) + max(0, 1 - abs(t - .60) / .025); r = key(t, (.38, 0), (.49, 1), (.63, 1), (.76, 0)); n = key(t, (.63, 0), (.66, 1), (.70, 0))
        p = ekle(soluk(t, 2), BAS, BO(.34 * h, .45 * y, .42 * h, .10 * y, .30 * h + .10 * n, .12 * y - .10 * h, .16 * y - .22 * n), {"pres_kol": (0, 0, .04 * wave(t)), "goz.s": (1, (1 - .85 * (1 - goz_kirp(t, .27)) - .5 * (1 - goz_kirp(t, .66))),) * 1 + (1,) if False else 1.0})
        donen(p, 4 * t, m=0); kur(p, WR + V((.02 * wave(t), .02 * wave(t, 1, .2), .025 * wave(t, 2, .1))) + (V((-.42, -1.22, 1.62)) - WR) * r + V((0, 0, -.10)) * ta, TD.lerp(V((.35, .10, -1)), r), goz=kirp(t, .16, .86)); return p
    def run(t):
        """Yürümez, kayar: palet tam bir tur döner, dolap ağır ağır yaylanır, çan ve mercek geride kalıp yetişir, gözlerdeki mektuplar titrer."""
        s = wave(t, 2); r = .008 * wave(t, 8); p = ekle(BAS, BO(.10 + .03 * s, .05 * wave(t), .06 * wave(t, 2, -.15), 0, .02 * wave(t, 2, -.3)), {"govde.p": (0, 0, .014 * s + r), "govde": (.035 + .012 * wave(t, 2, .2), .010 * wave(t), 0), "can": (.10 * wave(t, 2, -.2), .05 * wave(t), 0), "pres_kol": (0, 0, .05 * wave(t, 1, .3)), "pres.p": (0, 0, .03 * wave(t, 2, -.25)), "kapak": (-.03 * max(0, wave(t, 4)), 0, 0)})
        donen(p, 5 * t if False else 4 * t, m=0); palet(p, 8 * t); return kur(p, WR + V((-.02, -.10 + .05 * wave(t, 1, .1), .05 + .04 * wave(t, 2, -.2))), TD + V((0, .15 * wave(t, 1, -.1), 0)))
    def fan(t):
        """1.0 sn, .7'de: makaralar hızlanır, gözlerden dokuz mektup süzülüp dolabın önünde yelpaze olur, mühürleri yanar (uyarı). Dolap geri yaslanır ve hepsini birden öksürür; tırmık yelpazeyi iter."""
        u = key(t, (.04, 0), (.48, 1), (.62, 1.06), (.70, 1)); d = key(t, (.62, 0), (.70, 1), (.84, .85), (1, 0)); r = key(t, (.20, 0), (.58, 1), (.64, 1), (.70, 0)); j = yay((t - .7) * 2.4, 2, 4) if t > .7 else 0
        p = ekle(soluk(t, 1, .3), BAS, BO(-.16 * r + .26 * d, 0, -.12 * r + .10 * d, 0, .10 * r - .06 * d), {"govde": (-.06 * r + .09 * d, 0, 0), "govde.p": (0, .10 * r - .14 * d, .02 * j), "can": (.3 * j, 0, 0), "pres.p": (0, 0, .10 * r - .05 * d + .04 * j), "pres_kol": (0, 0, .12 * r - .08 * d), "kapak": (-.12 * d, 0, 0), "goz.s": 1 + .10 * r})
        v = max(.02, u) if t < .72 else max(.02, 1 - key(t, (.72, 0), (.78, 1))); p["deste.s"] = v; p["deste.p"] = (0, 1.25 - .55 * min(1, u) + .10 * r - 1.3 * key(t, (.66, 0), (.76, 1)), .10 * r + .03 * wave(t, 3) * u) if t < .79 else (0, .9, -.2)
        donen(p, 6 * key(t, (0, 0), (1, 1))); return kur(p, yol(t, (0, WR), (.40, (-1.62, -.40, 2.10)), (.62, (-1.66, -.30, 2.16)), (.70, (-1.05, -1.50, 1.75)), (.84, (-.90, -1.50, 1.65)), (1, WR)), yol(t, (0, TD), (.40, (-.4, -.3, .8)), (.62, (-.4, -.2, .9)), (.70, (.3, -1, -.2)), (.84, (.4, -.9, -.4)), (1, TD)), goz=[1 - .9 * max(0, 1 - abs(t - .70 - .012 * k) / .07) for k in range(6)])
    def press(t):
        """1.286 sn, .9'da: kol öne döner, el çarkı döne döne mil yükselir, dolap o yana ağır basar. Bir an durur; damga yere iner: NOT FOUND. Bütün mektuplar hoplar."""
        u = key(t, (.02, 0), (.44, 1), (.61, 1.05), (.66, 1)); d = key(t, (.63, 0), (.70, 1), (.84, 1), (1, 0)); q = u * (1 - d) if t > .6 else u; j = yay((t - .7) * 2.4, 2.5, 4) if t > .7 else 0; sh = .008 * wave(t, 16) * q
        p = ekle(soluk(t, 1, .3), BAS, BO(.05 * q + .22 * d, .34 * max(q, d), .10 * d + .10 * j, .10 * q, .10 * d, .06), {"govde": (-.05 * q + .10 * d, -.035 * q + .05 * d, -.10 * q + .12 * d), "govde.p": (sh, .06 * q - .22 * d, .015 * q - .04 * d + .04 * max(0, j)), "pres_kol": (0, 0, -.95 * max(q, d)), "pres.p": (0, 0, .46 * q - .52 * d), "pres": (0, 0, 3.6 * q), "can": (.25 * j, .1 * j, 0), "kapak": (-.18 * max(0, j), 0, 0), "mektup.p": (0, 0, .03 * max(0, j)), "goz.s": 1 + .10 * q})
        donen(p, 3 * t); palet(p, -.3 * q + .7 * d if t < .86 else .7 * d); return kur(p, WR + V((-.10, .30, .22)) * q + V((-.15, .35, .10)) * d, TD + V((-.2, .3, 0)) * d, goz=[1 - .5 * max(0, j)] * 6)
    def sort(t):
        """1.857 sn, 1.3'te: mercek boynunu uzatıp salonu baştan başa okur (sol, sağ, sen), gözler arkasından kırpılır. Tırmık başının üstüne kalkar; hüküm verilince iner, yere değer ve bir şerit boyu çeker."""
        y = key(t, (.0, 0), (.14, 1), (.24, 1), (.46, -1), (.56, -.95), (.64, 0)); u = key(t, (.10, 0), (.46, 1), (.62, 1.05), (.70, 0)); d = key(t, (.63, 0), (.70, 1), (.90, 1), (1, 0)); c = key(t, (.72, 0), (.88, 1)); e = key(t, (0, 0), (.14, 1), (.56, 1), (.70, 0)); j = yay((t - .7) * 2.4, 2, 4) if t > .7 else 0
        p = ekle(soluk(t, 1, .3), BAS, BO(-.02 * e + .24 * d, .80 * y, .22 * e + .08 * d, .22 * y, -.16 * e + .06 * d, .10 * y, -.12 * y), {"govde": (-.04 * u + .08 * d, .02 * y, .05 * y - .05 * d), "govde.p": (0, .04 * u - .12 * d, .02 * max(0, j)), "can": (.2 * j, .10 * y, 0), "pres_kol": (0, 0, .10 * u), "pres.p": (0, 0, .12 * u - .10 * d + .04 * j), "kapak": (-.10 * max(0, j), 0, 0), "goz.s": (1 + .14 * e,) * 3})
        donen(p, 8 * key(t, (0, 0), (.6, .5), (1, 1))); return kur(p, yol(t, (0, WR), (.20, (-1.70, -.50, 1.95)), (.46, (-1.35, -.55, 3.00)), (.62, (-1.30, -.50, 3.05)), (.66, (-1.05, -1.25, 2.20)), (.70, (-.95, -1.52, .58)), (.76, (-.95, -1.52, .60)), (.88, (-1.05, -1.05, .60)), (1, WR)), yol(t, (0, TD), (.20, (-.3, -.6, .1)), (.46, (0, -.35, .95)), (.62, (0, -.25, 1)), (.66, (0, -1, .1)), (.70, (0, -.35, -1)), (.88, (0, -.15, -1)), (1, TD)), goz=[1 - .85 * max(0, 1 - abs(t - .20 - .06 * k) / .05) for k in range(6)])
    def belts(t):
        """1.43 sn, 1.0'da: kol boşa alınır, makaralar inleyerek hızlanır; dolap titrer, çan zangırdar. Paletler yerinde patinaj yapar: salonun bantları uyanır."""
        w = key(t, (0, 0), (.70, 1)); g = key(t, (.05, 0), (.60, 1), (.84, 1), (1, 0)); d = key(t, (.64, 0), (.70, 1), (.90, .6), (1, 0)); sh = .014 * wave(t, 20) * g; N = 15 * t ** 2.2
        p = ekle(soluk(t, 1, .3), BAS, BO(-.14 * g, .12 * wave(t, 4) * g, -.20 * g + .15 * d, 0, .16 * g, 0, .10 * wave(t, 5) * g), {"govde.p": (sh, 0, .012 * wave(t, 23) * g + .03 * d), "govde": (-.03 * g, .010 * wave(t, 9) * g, 0), "can": (.12 * wave(t, 9) * g, .10 * wave(t, 7) * g, 0), "kapak": (-.10 * abs(wave(t, 10)) * g, 0, 0), "pres.p": (0, 0, .10 * g + .02 * wave(t, 12) * g), "pres": (0, 0, 2 * w * T if False else 0), "goz.s": 1 + .12 * g})
        donen(p, round(N * 4) / 4 if False else N, m=N); palet(p, 4 * t * t); return kur(p, yol(t, (0, WR), (.30, (-1.55, -.55, 2.10)), (.62, (-1.60, -.45, 2.45)), (.70, (-1.70, -.60, 1.75)), (.90, (-1.65, -.60, 1.75)), (1, WR)) + V((sh, 0, 0)), yol(t, (0, TD), (.50, (-.5, -.4, .7)), (.62, (-.5, -.4, .8)), (.70, (-.7, -.5, -.6)), (.90, (-.6, -.5, -.6)), (1, TD)), goz=[1 - .5 * g * (.5 + .5 * wave(t, 6, k / 6)) for k in range(6)])
    def cast(t):
        """1.43 sn, 1.0'da: tırmığını çana uzatır, çan üç kez sallanır (mesai zili); mercek yukarı, kapılara bakar. İmzasızlar gelir."""
        g = key(t, (.04, 0), (.30, 1), (.84, 1), (1, 0)); d = key(t, (.62, 0), (.70, 1), (.88, .8), (1, 0)); c = key(t, (.28, 0), (.36, 1), (.86, .8), (1, 0)); sw = math.sin(T * (t - .30) / .20) * c
        p = ekle(soluk(t, 1, .3), BAS, BO(-.22 * g, -.10 * g, -.30 * g, 0, .10 * g - .12 * d, 0, .12 * wave(t, 3) * g), {"govde": (-.05 * g, .02 * sw, 0), "govde.p": (0, .03 * g, .015 * abs(sw) + .02 * d), "can": (.0, .62 * sw, 0), "pres.p": (0, 0, .20 * g - .28 * d), "goz.s": 1 + .14 * d})
        donen(p, 4 * t); return kur(p, yol(t, (0, WR), (.18, (-1.45, -.45, 2.55)), (.32, (-.92, -.12, 3.36)), (.84, (-.92, -.12, 3.36)), (1, WR)) + V((.10 * sw, 0, 0)) * g, yol(t, (0, TD), (.18, (.1, -.5, .6)), (.32, (.8, .3, -.1)), (.84, (.8, .3, -.1)), (1, TD)), dirsek=(-.8, .3, .5), goz=[1 - .4 * abs(sw) * (k % 2) for k in range(6)])
    def ac(g, w=0.0): return {"kapak": (2.35 * g + w, 0, 0)} # Çene öne ve aşağı açılır
    def gulp(t):
        """3.2 sn, 1.2'de: önce titrer, sonra çenesi açılır (.375'te tam açık), içinde kor uyanır, merdaneler içeri döner. Açık kalır ve çeker; mercek ağzının içine bakar gibi eğilir. Sonunda çat diye kapanır."""
        q = t * 3.2; o = key(q, (.35, 0), (.80, .75), (1.0, .72), (1.2, 1), (2.78, 1), (2.96, 0)); a = key(q, (1.0, 0), (1.25, 1), (2.7, 1), (2.95, 0)); pre = key(q, (0, 0), (.3, 1), (1.1, 1), (1.3, 0)); ka = yay((q - 2.96) * 1.6, 2.5, 5) if q > 2.96 else 0; fl = 1 + .10 * wave(q, 5) + .06 * wave(q, 8.3); sh = .008 * wave(q, 11) * max(pre, a)
        p = ekle(soluk(t, 2, .5), BAS, BO(-.18 * pre + .20 * a, .10 * wave(q, .8) * a, -.12 * pre + .30 * a, 0, .10 * pre + .08 * a), {"govde": (-.09 * pre + .10 * a + .05 * ka, 0, .015 * wave(q, 2.1) * a), "govde.p": (sh, .10 * pre - .10 * a, .012 * wave(q, 13) * a + .03 * ka), "can": (.06 * wave(q, 5) * a, 0, 0), "pres_kol": (0, 0, .30 * pre + .34 * a), "pres.p": (0, 0, .18 * pre + .10 * a), "kapak": ac(o, .04 * wave(q, 9) * a)["kapak"], "goz.s": 1 + .10 * a, "mektup.p": (0, .02 * wave(q, 6) * a, .035 * a + .02 * wave(q, 7) * a), "mektup": (.12 * wave(q, 5) * a, .10 * wave(q, 4) * a, 0)})
        k = max(.02, key(q, (.5, 0), (1.2, 1), (2.7, 1), (2.95, 0))); p["kor.s"] = (k, k, k * fl); donen(p, 4 * key(q, (0, 0), (3.2, 5)), m=-2 * key(q, (.5, 0), (3.0, 12))); L_ = V((-1.62, -.72, 1.95))
        return kur(p, yol(q, (0, WR), (.9, L_), (2.7, L_ + V((.1, -.1, -.1))), (3.2, WR)) + V((.05 * wave(q, 1.2), .05 * wave(q, 1.7), 0)) * a, yol(q, (0, TD), (.9, (-.5, -.6, .1)), (2.7, (-.2, -.9, .0)), (3.2, TD)), goz=[1 - .45 * a * (.5 + .5 * wave(q, 2, -k_ / 6)) for k_ in range(6)])
    def jam(t):
        """Döngü: son mektup dişlilere sıkışmış; çene açık sarkar, merdaneler bir diş ileri bir diş geri zorlar, makaralar kasılır, kayış kaydırır. Mercek telaşla mektuba bakar: ezilmesin."""
        k = wave(t, 3); s = wave(t, 9); g = .5 + .5 * wave(t); z = .010 * s
        p = ekle(BAS, BO(.30 + .03 * k, .10 * wave(t), .42 + .04 * wave(t, 2), 0, .34 + .05 * wave(t, 3, .2), .10 * wave(t, 2), .10 * wave(t, 1, .3)), {"govde": (.05 + .008 * k, .018 * wave(t, 1), .010 * s), "govde.p": (z, -.04, .010 * wave(t, 12)), "can": (.08 * wave(t, 6), .06 * wave(t, 4), 0), "kapak": ac(.96, .05 * wave(t, 6))["kapak"], "pres_kol": (0, 0, .16 + .02 * k), "pres.p": (0, 0, -.18 + .03 * wave(t, 3)), "goz.s": (1 - .12 * g,) * 3, "mektup": (1.12 + .05 * k, .13 + .03 * s, .22), "mektup.p": (.03, .0, .17 + .012 * s)})
        p["kor.s"] = (.7, .7, .35 + .08 * wave(t, 5)); u = T / 5
        p |= {"makara_a": (0, .10 * k, 0), "makara_b": (0, .08 * k + .02 * s, 0), "makara_c": (0, .10 * wave(t, 3, .05), 0), "disli_a": (.20 * k, 0, 0), "disli_b": (-.20 * k, 0, 0)}
        return kur(p, V((-1.62, -.62, 1.28)) + V((.02 * s, .03 * k, .05 * wave(t))), (-.25, -.10, -1), goz=[.55 + .35 * wave(t, 2, i * .37) for i in range(6)])
    def hurt(t):
        v = key(t, (0, .4), (.2, 1), (1, 0)); j = yay(t, 2, 3); return kur(donen(ekle(soluk(t, 1, .2), BAS, BO(-.22 * v, .14 * v, -.20 * v, 0, -.10 * v, 0, .22 * v), {"govde": (-.07 * v, .04 * v, .05 * v), "govde.p": (0, .08 * v, .01 * j), "can": (.2 * j, .25 * j, 0), "kapak": (.0, 0, 0), "pres.p": (0, 0, .08 * j), "pres_kol": (0, 0, .10 * v), "goz.s": (1, 1, 1) if v < .3 else (1.0, 1.0, .55)}), 0), WR + V((-.06, .16, .14)) * v, TD + V((-.2, 0, .2)) * v, goz=1 - .8 * v)
    def stage(t):
        """2.0 sn: sayacı bir an takılır, bütün gözler kapanır, mercek içine çekilir. Sonra kırkı birden açılır, çan zangırdar, mil sonuna dek kalkıp iner: iade edilenler geri gelir."""
        c = key(t, (.02, 0), (.20, 1), (.44, 1), (.52, 0)); r = key(t, (.44, 0), (.54, 1), (.80, 1), (.96, 0)); d = key(t, (.66, 0), (.72, 1), (.88, .6), (1, 0)); sh = .012 * wave(t, 24) * (r + .4 * c)
        p = ekle(soluk(t, 1, .4), BAS, BO(.30 * c - .30 * r, .18 * wave(t, 3) * r, .55 * c - .36 * r, 0, .50 * c + .02 * r, 0, .16 * wave(t, 5) * r), {"govde": (.08 * c - .08 * r + .10 * d, .012 * wave(t, 11) * r, 0), "govde.p": (sh, .04 * r - .08 * d, -.05 * c + .05 * r - .05 * d), "can": (.16 * wave(t, 10) * r, .40 * wave(t, 7) * r, 0), "pres.p": (0, 0, -.12 * c + .52 * r - .70 * d), "pres": (0, 0, 2.4 * r), "pres_kol": (0, 0, .30 * r), "kapak": ac(.35 * r * (.6 + .4 * wave(t, 6)))["kapak"], "goz.s": (1 - .1 * c + .16 * r,) * 2 + (1 - .7 * c + .16 * r,)})
        k = max(.02, .7 * r); p["kor.s"] = (k, k, k); donen(p, 14 * key(t, (.40, 0), (1, 1)), m=8 * key(t, (.40, 0), (1, 1))); return kur(p, yol(t, (0, WR), (.20, (-1.15, -.85, 1.40)), (.44, (-1.15, -.85, 1.38)), (.56, (-1.70, -.30, 2.70)), (.80, (-1.72, -.30, 2.75)), (1, WR)) + V((sh, 0, 0)), yol(t, (0, TD), (.44, TD), (.56, (-.5, -.4, .8)), (.80, (-.5, -.4, .8)), (1, TD)), goz=[key(t, (.02 + .02 * k_, 1), (.12 + .02 * k_, 0), (.45, 0), (.50, 1)) for k_ in range(6)])
    # ---- Son
    YOK_ON, BOS_ON, BOS_IC = goz_yer(YOK_R, YOK_C, .52, 0, .04), goz_yer(BOS_R, BOS_C, .30), goz_yer(BOS_R, BOS_C, -.07, 0, -.018)
    TUT = V((-.05, .16, .52)) # Mektuptan bileğe: parmaklar zarfın üstünden kavrar
    def son(q):
        """Ölümün q'uncu saniyesi (0-8)."""
        h = key(q, (0, .3), (.14, 1), (.70, 0)); bell = math.sin(T * (q - .55) / .9) * key(q, (.50, 0), (.72, 1), (1.6, .35), (2.8, 0)) if q > .55 else 0; yav = 1 - math.exp(-q * .9); al = key(q, (1.7, 0), (2.5, 1)); gt = key(q, (2.5, 0), (3.6, 1)); bak = key(q, (3.85, 0), (4.55, 1)); yes = key(q, (4.55, 1), (4.95, .02)); alt = key(q, (4.80, .02), (5.25, 1.08), (5.5, 1), (6.9, 1), (7.6, .02)); go = key(q, (5.45, 0), (6.15, 1)); gir = key(q, (6.15, 0), (6.45, 1)); isk = key(q, (6.35, .02), (6.75, 1.0)); in_ = key(q, (6.6, 0), (7.8, 1)); tit = .008 * wave(q, 7) * key(q, (3.4, 0), (3.6, 1), (4.5, 1), (4.7, 0)); ih = key(q, (5.0, 0), (5.35, 1), (5.7, .5), (6.6, 0))
        LP = MM.lerp(V((0, -1.22, 1.42)), al).lerp(YOK_ON, gt).lerp(BOS_ON, go).lerp(BOS_IC, gir) + V((tit, 0, .10 * math.sin(math.pi * go))); sc = 1 - .62 * key(q, (6.0, 0), (6.35, 1))
        nr = MN.lerp(V((0, -.80, .60)), al).normalized().lerp(EN, go).normalized()
        yaw = .34 * gt * (1 - go) - .20 * go; eg = bak * (1 - in_)
        p = ekle(soluk(q / 8, 3, .6 * (1 - in_)), BAS, BO(-.18 * h + .06 * al + .10 * eg + .28 * in_, 0, -.12 * h + .30 * eg + .52 * in_, 0, -.05 * h + .30 * eg - .10 * ih + .42 * in_, 0, .14 * ih), {"boyun1": (0, 0, .30 * eg * (1 - go) - .34 * eg * go), "mercek": (0, 0, .25 * eg * (1 - go) - .12 * eg * go)}, {"govde": (-.06 * h + .02 * eg + .025 * in_, .03 * h, 0), "govde.p": (0, .08 * h, -.045 * in_), "can": (0, .75 * bell, 0), "pres_kol": (0, 0, .06 * h - .10 * in_), "pres.p": (0, 0, .10 * h - .555 * key(q, (1.0, 0), (3.2, .55), (6.6, .55), (7.7, 1.0)) + .045 * in_), "goz.s": (yes, yes, yes) if yes > .03 else .02, "altin.s": (alt, alt, alt) if alt > .03 else .02, "isik.s": isk if isk > .03 else .02})
        kp = key(q, (1.55, 0), (1.95, 1), (2.6, 1), (3.0, 0)); p["kapak"] = (2.0 * kp, 0, 0); donen(p, 7 * yav, m=3 * yav)
        M = Matrix.Translation(LP) @ yonel((0, 0, 0), nr, (0, 1, .001) if nr.z > .9 else (0, 0, 1)) @ yonel((0, 0, 0), MN, (0, 1, 0)).inverted() @ Matrix.Scale(sc, 4) @ Matrix.Translation(-MM)
        cz = [key(q, (1.25 + .42 * k, 1), (1.72 + .42 * k, 0)) for k in range(6)]
        ta = key(q, (.9, 0), (1.75, 1)); bi = key(q, (6.40, 0), (7.5, 1)); W0 = LP + TUT * (1 - .18 * go); hed = WR.lerp(W0, ta).lerp(V((-1.34, -.72, 1.12)), bi) + V((0, 0, .16)) * math.sin(math.pi * key(q, (1.0, 0), (1.8, 1))); kur(p, hed, TD.lerp(V((.08, -.42, -1)), ta).lerp(V((.02, -.12, -1)), bi), goz=cz)
        return dunyada(p, UST_, "mektup", M)
    def die(t): return son(t * 8)
    def stay(t):
        """Döngü: sönmüş dolap ayakta durur; kırk gözden birinde ışık. Çan arada bir kıl payı kıpırdar, ışık mum gibi soluk alır."""
        p = son(8.0); k = 1 + .04 * wave(t, 2) + .025 * wave(t, 5, .3); p["isik.s"] = (1, k, 1); return ekle(p, {"can": (0, .02 * wave(t), 0), "boyun2": (.006 * wave(t), 0, 0)})
    for n, sec, f in (("idle", 6.0, idle), ("run", 1.2, run), ("fan", 1.0, fan), ("press", 1.286, press), ("sort", 1.857, sort), ("belts", 1.43, belts), ("cast", 1.43, cast), ("gulp", 3.2, gulp), ("jam", 1.2, jam), ("hurt", .4, hurt), ("stage", 2.0, stage), ("die", 8.0, die), ("stay", 3.2, stay)): b.klip(n, sec, f)

if __name__ == "__main__":
    reset(130); pisir("ayiklama", [makine()], budget=6000, yogun={"a_tahta": 2.2, "a_son": 1.8, "a_kepenk": 1.2, "a_dip": .5, "a_kara": .3, "a_demir": .85, "a_kagit": 1.1})
    if not FAST: # Kabartma yarı boyda saklanır: oyun kamerasında fark görünmez, dosya dörtte bire iner
        p = ROOT / "assets/textures/ayiklama_kabartma.png"; Image.open(p).convert("RGB").resize((512, 512), Image.BOX).save(p, optimize=True)
