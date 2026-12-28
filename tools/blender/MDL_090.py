"""MDL_090 Batık şehir takımı: denizin altında kalan posta başkenti. Tek atlas (sehir_renk 2048, sehir_kabartma 1024).
Hikâye: dalga şehrin üstüne inerken lonca saati durdurdu. Su havada asılı kaldı; altındaki sokaklar o günden beri kuru.
Sokak kumla dolu: görünen katlar evlerin üst katlarıdır. Deniz izi (midye çizgisi) suyun durduğu yükseklik. Evlerin içi hâlâ su dolu.
Boya ve deniz biçimleri deniz.py'de; döşeme, taş, zincir, zarf yardımcıları MDL_030 ve MDL_080'in baş bölümünden (tek kaynak orada)."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import deniz
for _n, _s in enumerate(deniz.baslik()): exec(compile(_s, f"deniz_{_n}", "exec"), globals())
random.seed(90); noise.seed_set(90)
parts.clear(); lights.clear()

# ================= RESİM: suyun içindekiler ve yer mozaikleri
IS_BALIK, IS_ODA, IS_LAMBA, IS_MEKTUP, IS_CAM0, IS_CAM1, MZ_DALGA, MZ_GUL, MZ_BALIK, MZ_ZARF, SAAT, ILAN = range(12)
school = lambda n, w, h, l: [q for k in range(n) for q in fish((R(-w, w), 0, R(-h, h)), l * R(.6, 1.15), 0 if k % 5 else math.pi, None, 0)]
chair = lambda p, rot, s=1.0: move([put(block((.42, .42, .05), TX, 0, 0, 0), (0, 0, .45)), put(block((.42, .05, .5), TX, 0, 0, 0), (0, .2, .72))] + [put(block((.05, .05, .45), TX, 0, 0, 0), (x, y, .22)) for x in (-.18, .18) for y in (-.18, .18)], p, rot, s)
cek(IS_BALIK, school(9, .75, .62, .34) + fish((-.1, 0, .05), .62), (0, 0, 0), (0, -1, 0), (0, 0, 1), 1.9)
cek(IS_ODA, chair((-.5, 0, -.5), (.4, .5, .2)) + chair((.55, 0, .1), (-.5, -.7, .6)) + [put(lathe([(.36, 0), (.38, .04), (.05, .05), (.05, .5), (.2, .55)], TX, 10, 0), (.05, 0, -.75), (.25, .5, 0))] + [q for k in range(6) for q in letter((R(-.8, .8), -.2, R(-.2, .8)), (1.2, R(-.6, .6), 0), 1.5)] + school(3, .7, .7, .3), (0, 0, 0), (0, -1, 0), (0, 0, 1), 2.1)
cek(IS_LAMBA, [tube([(V((0, 0, -1)), .05), (V((0, 0, .25)), .035)], IRON, 6), put(lathe([(.07, 0), (.17, .06), (.21, .36), (.05, .5), (.02, .6)], BRASS, 6, 0), (0, 0, .22))] + school(4, .8, .7, .28), (0, 0, 0), (0, -1, 0), (0, 0, 1), 2.0, lit=(256, 146, 40))
cek(IS_MEKTUP, [q for k in range(13) for q in letter((R(-.75, .75), 0, R(-.75, .75)), (R(.9, 1.6), R(-.8, .8), R(-.5, .5)), R(1.4, 2.2))], (0, 0, 0), (0, -1, 0), (0, 0, 1), 1.9, (120, 170, 160), .12)
cek(IS_CAM0, chair((-.12, 0, -.42), (0, 0, .5), .8) + fish((.12, -.3, .22), .42) + letter((-.2, -.3, .25), (1.4, .4, 0), 1.2), (0, 0, 0), (0, -1, 0), (0, 0, 1), 1.0)
cek(IS_CAM1, [put(lathe([(.1, 0), (.14, .1), (.09, .26), (.1, .3)], BRONZE, 8, 0), (.1, 0, -.42))] + [tube([(V((.1, 0, -.15)), .012), (V((.1 + a, 0, .12)), .01), (V((.1 + a * 1.8, 0, .3)), .02)], KELP, 4) for a in (-.14, -.04, .07, .16)] + fish((-.22, -.3, .1), .3, math.pi), (0, 0, 0), (0, -1, 0), (0, 0, 1), 1.0)
def mozaik(cell, draw):
    """Küçük taşlarla döşenmiş resim: her göz kendi taşının rengini alır, araları harçtır."""
    im = Image.new("RGB", (RES, RES), (196, 206, 192)); draw(ImageDraw.Draw(im), RES); out = Image.new("RGBA", (RES, RES), (52, 70, 74, 255)); d = ImageDraw.Draw(out); g = 14; rnd = random.Random(cell)
    for y in range(0, RES, g):
        for x in range(0, RES, g):
            c = im.getpixel((min(RES - 1, x + g // 2), min(RES - 1, y + g // 2))); k = rnd.uniform(.74, 1.12); d.rectangle([x + 1 + rnd.random() * 1.5, y + 1 + rnd.random() * 1.5, x + g - 2, y + g - 2], fill=(*[int(min(255, v * k)) for v in c], 255))
    pics.paste(out.filter(ImageFilter.GaussianBlur(.7)), ((cell % 4) * RES, (3 - cell // 4) * RES))
TEAL, NAVY, OCHRE, CREAM = (38, 132, 136), (28, 62, 96), (198, 150, 62), (226, 228, 206)
def _dalga(d, s):
    for j in range(4):
        y = 70 + j * 125
        for x in range(-60, s + 60, 128): c = (x + (j % 2) * 64, y); d.ellipse([c[0] - 60, y - 44, c[0] + 60, y + 76], fill=NAVY if j % 2 else TEAL); d.ellipse([c[0] - 30, y - 16, c[0] + 34, y + 48], fill=CREAM); d.ellipse([c[0] - 10, y + 4, c[0] + 22, y + 36], fill=TEAL if j % 2 else NAVY)
def _gul(d, s): # Rüzgâr gülü: dört yön, ortasında zarf. Kuzeyi gösteren kol okyanusa değil saraya bakar.
    c = s / 2; d.ellipse([14, 14, s - 14, s - 14], fill=NAVY); d.ellipse([40, 40, s - 40, s - 40], fill=CREAM)
    for k in range(8): a = k * math.pi / 4; r = (222 if k % 2 == 0 else 150); w = .30; d.polygon([(c + math.sin(a) * r, c - math.cos(a) * r), (c + math.sin(a + w * 2.4) * 62, c - math.cos(a + w * 2.4) * 62), (c, c), (c + math.sin(a - w * 2.4) * 62, c - math.cos(a - w * 2.4) * 62)], fill=OCHRE if k % 2 == 0 else TEAL)
    d.ellipse([c - 74, c - 74, c + 74, c + 74], fill=NAVY); d.rectangle([c - 50, c - 32, c + 50, c + 32], fill=CREAM); d.line([(c - 50, c - 32), (c, c + 8), (c + 50, c - 32)], fill=NAVY, width=14)
def _balik(d, s):
    d.rectangle([0, 0, s, s], fill=TEAL)
    for x, y, f in ((170, 150, 1), (350, 260, -1), (160, 380, 1)): d.ellipse([x - 92, y - 42, x + 92, y + 42], fill=OCHRE if f > 0 else CREAM); d.polygon([(x - f * 78, y), (x - f * 142, y - 44), (x - f * 142, y + 44)], fill=OCHRE if f > 0 else CREAM); d.ellipse([x + f * 52 - 9, y - 18, x + f * 52 + 9, y], fill=NAVY)
def _zarf(d, s): d.rectangle([0, 0, s, s], fill=NAVY); d.rectangle([28, 28, s - 28, s - 28], fill=CREAM); d.rectangle([90, 150, s - 90, s - 130], fill=OCHRE); d.line([(90, 150), (s / 2, 290), (s - 90, 150)], fill=NAVY, width=30); d.line([(90, s - 130), (s - 90, s - 130), (s - 90, 150), (90, 150), (90, s - 130)], fill=NAVY, width=18)
for _c, _f in ((MZ_DALGA, _dalga), (MZ_GUL, _gul), (MZ_BALIK, _balik), (MZ_ZARF, _zarf)): mozaik(_c, _f)
im = Image.new("RGBA", (RES, RES), (0, 0, 0, 0)); d_ = ImageDraw.Draw(im); d_.ellipse([10, 10, RES - 10, RES - 10], fill=(30, 52, 56, 255)); d_.ellipse([34, 34, RES - 34, RES - 34], fill=(232, 236, 214, 255)) # Saat 11.59: bir dakika kala
for k in range(60): a = k * math.pi / 30; r0 = 178 if k % 5 == 0 else 198; d_.line([(256 + math.sin(a) * r0, 256 - math.cos(a) * r0), (256 + math.sin(a) * 212, 256 - math.cos(a) * 212)], fill=(24, 44, 50, 255), width=14 if k % 5 == 0 else 5)
for a, l, w in ((-math.pi / 30, 176, 13), (-math.pi / 360, 118, 22)): d_.line([(256, 256), (256 + math.sin(a) * l, 256 - math.cos(a) * l)], fill=(18, 34, 40, 255), width=w)
d_.ellipse([236, 236, 276, 276], fill=(150, 104, 40, 255)); pics.paste(im, ((SAAT % 4) * RES, (3 - SAAT // 4) * RES))
_p = pathlib.Path(tempfile.mkdtemp()) / "resim.png"; pics.save(_p)
PICS.source = 'FILE'; PICS.filepath = str(_p); PICS.reload(); PICS.alpha_mode = 'STRAIGHT'
if "--resim" in sys.argv: pics.resize((1024, 1024)).save("/tmp/p4-sehir/resim.png"); sys.exit()
random.seed(901)

# ================= Zemin: köşeler ortak 4x4 desende oynar (MDL_024 ile aynı yöntem).
jit = {(x, y): (R(-.22, .22), R(-.22, .22)) for x in range(4) for y in range(4)}
def corner(cx, cz, vx, vz): jx, jz = jit[((vx + cx) % 4, (vz + cz) % 4)]; return V((-1 + 2 * cx + jx, 1 - 2 * cz - jz))
rows = lambda *cuts: [(a, j / len(cuts), b, (j + 1) / len(cuts)) for j, c in enumerate(cuts) for a, b in zip((0, *c), (*c, 1))]
LAY = [("tas", rows((.5,), (.34, .7))), ("tas", [(0, 0, .6, .5), (.6, 0, 1, .7), (0, .5, .6, 1), (.6, .7, 1, 1)]), ("mozaik", MZ_DALGA), ("tas", rows((.36, .7), (.5,), (.3, .66))),
    ("tas", [(0, 0, .38, 1), (.38, 0, 1, .4), (.38, .4, .7, 1), (.7, .4, 1, 1)]), ("su", None), ("tas", rows((.62,), (.38,))), ("kum", 1),
    ("mozaik", MZ_BALIK), ("tas", rows((.4, .72), (.55,))), ("mozaik", MZ_GUL), ("tas", [(0, 0, 1, .34), (0, .34, .5, 1), (.5, .34, 1, .68), (.5, .68, 1, 1)]),
    ("tas", rows((.5,), (.5,))), ("izgara", None), ("kum", 0), ("tas", [(0, 0, .5, .62), (.5, 0, 1, .38), (.5, .38, 1, 1), (0, .62, .5, 1)])]
def floor_tile(n, vx, vz):
    q = [corner(0, 1, vx, vz), corner(1, 1, vx, vz), corner(1, 0, vx, vz), corner(0, 0, vx, vz)]
    at = lambda u, v: (q[0].lerp(q[1], u)).lerp(q[3].lerp(q[2], u), v); P = lambda *uv: [tuple(at(*p)) for p in uv]; kind, a = LAY[n]; box = lambda r: P((r[0], r[1]), (r[2], r[1]), (r[2], r[3]), (r[0], r[3])); c = at(.5, .5)
    objs = [put(apron(slab([tuple(p) for p in q], R(.5, .8), DIP, .004, .22), (*q[0].lerp(q[2], .5), 0)), (0, 0, -.17), (0, 0, 0), (1.05, 1.05, 1))]
    def lay(o, sink=0.0, tilt=.013):
        t = (R(-tilt, tilt), R(-tilt, tilt)); z = R(-.022, .006) - sink
        for v in o.data.vertices: v.co.z += z + v.co.x * t[0] + v.co.y * t[1]
        objs.append(o); return o
    if kind == "tas" or kind == "kum":
        for r in (a if kind == "tas" else rows((.45,), (.6,))): lay(flag(box(r), PAVE, chip=.35, gap=.012))
    if kind == "mozaik": # Kenarı taş çerçeve, içi mozaik
        for r in ((0, 0, 1, .16), (0, .84, 1, 1), (0, .16, .16, .84), (.84, .16, 1, .84)): lay(flag(box(r), PAVE, chip=.2, gap=.010), 0, .004)
        m = lay(flag(box((.16, .16, .84, .84)), PAVE, chip=.12, gap=.012), .012, .004); picture(m, a, (c.x, c.y, 0), (at(.84, .5) - at(.16, .5)).to_3d(), (at(.5, .84) - at(.5, .16)).to_3d(), (0, 0, 1))
        for _ in range(3): objs.append(pebble((c.x + R(-.6, .6), c.y + R(-.6, .6), .0), R(.03, .05), PAVE))
    if kind == "su": # Çöken taşların yerinde kalan su: gök değil, üstteki deniz yansır
        for r in ((0, 0, .34, .5), (.34, 0, 1, .26), (.72, .26, 1, 1), (0, .5, .26, 1)): lay(flag(box(r), PAVE, chip=.6, gap=.012))
        w = put(apron(slab(P((.2, .2), (.8, .2), (.8, 1), (.2, 1)), .3, POOL, 0, .02), (*c, 0)), (0, 0, -.045)); objs.append(w); lay(flag(box((.4, .78, .72, 1)), PAVE, chip=.6), .035, .05); objs += [starfish((*at(.45, .5).xy, -.02), .1, 1.0), pebble((*at(.62, .62).xy, -.03), .07, PAVE)]
    if kind == "izgara": # Su yolu ızgarası; çubuklar arasında sıkışmış zarf
        for r in ((0, 0, .5, .3), (.5, 0, 1, .3), (0, .3, .26, .74), (.74, .3, 1, .74), (0, .74, .42, 1), (.42, .74, 1, 1)): lay(flag(box(r), PAVE, chip=.35, gap=.012))
        o0, o1 = at(.26, .3), at(.74, .74); w, h = o1.x - o0.x, o1.y - o0.y; m = at(.5, .52); objs += [put(block((abs(w) * 1.0, abs(h) * 1.0, .03), POOL, 0, 0, 0), (m.x, m.y, -.13))] + [put(block((.045, abs(h) + .02, .05), BRONZE, .002, 0, .01), (m.x + (k - 3) * w / 7, m.y, -.02)) for k in range(7)] + [put(block((abs(w) + .06, .06, .06), BRONZE, .002, 0, .01), (m.x, m.y + s * h * .5, -.015)) for s in (-1, 1)] + letter((m.x + .1, m.y - .1, .0), (.5, .1, .7))
    if kind == "kum": # Kum yığını: taşı yer yer örter; üstünde kabuklar
        objs += [dune(c.x - .15 + a * .3, c.y + .1, .88, .7, .075, R(0, 3), -.012), dune(c.x + .4 - a * .5, c.y - .5, .46, .34, .05, R(0, 3), -.008)] + [barn((c.x + R(-.5, .5), c.y + R(-.4, .4), .04), .06, (R(-1, 1), R(-1, 1), .4)) for _ in range(3)]
        if a: objs.append(starfish((c.x + .3, c.y - .25, .065), .13, .4))
    if n in (0, 6, 12): p = at(R(.2, .8), R(.2, .8)); objs.append(dune(p.x, p.y, .4, .26, .032, R(0, 3), -.012))
    if n in (3, 11): p = at(.5, 1 / 3); objs += [mussel((p.x + R(-.1, .1), p.y + R(-.06, .06), -.03), .05) for _ in range(4)] # Derzde midye
    if n == 9: objs.append(carve(put(block((.34, .26, .02), BRASS, .002, 0, .004), (c.x + .1, c.y - .1, .006), (.02, .02, .3)), SEAL, (c.x + .1, c.y - .1, .01), (.26, .08, 0), (-.08, .26, 0), (0, 0, 1))) # Caddedeki ulak plakası
    add(f"zemin_{n}", *objs)
for vz in range(4):
    for vx in range(4): floor_tile(vz * 4 + vx, vx, vz)

# ================= Duvar: 2x2 karoyu dolduran ev. Sokak kumla dolduğu için yalnız üst katı görünür.
def fit(o):
    for v in o.data.vertices: v.co.x = max(-1, min(1, v.co.x)); v.co.y = max(-1, min(1, v.co.y))
    return o
def body(w, d, h, mat, z=-.1): return put(block((w, d, h - z), mat, .012, 2, .02, 2.0), (0, 0, (h + z) / 2))
def belt(w, d, z, t=.07, mat=None): return [put(block((w + .1, .05, t), mat or STONE, .003, 0, .008), (0, s * (d / 2 + .01), z)) for s in (-1, 1)] + [put(block((.05, d + .1, t), mat or STONE, .003, 0, .008), (s * (w / 2 + .01), 0, z)) for s in (-1, 1)]
WAY = {"g": (0, -1, 0), "k": (0, 1, 0), "d": (1, 0, 0), "b": (-1, 0, 0)}
def win(side, u, z, w, h, half, **k): n = V(WAY[side]); return window(tuple(n * half + V((-n.y, n.x, 0)) * u + V((0, 0, z))), w, h, WAY[side], **k)
piles = lambda: [fit(dune(-.55, -.86, .5, .16, .16)), fit(dune(.6, .87, .45, .15, .13)), fit(dune(.88, -.3, .15, .5, .15))]
# 0: posta sarısı ev, pul çatı
add("duvar_0", body(1.72, 1.72, 1.02, WALL), belt(1.72, 1.72, 1.0), hip(1.72, 1.72, 1.04, .66), chimney(.42, .3, 1.3), win("g", -.36, .36, .36, .46, .86, pic=IS_CAM0), win("g", .42, .36, .36, .46, .86, pic=IS_BALIK), win("d", .0, .36, .4, .46, .86, pic=IS_CAM1), win("k", .3, .36, .36, .46, .86, blue=False), win("b", -.1, .36, .4, .46, .86, pic=IS_CAM0),
    piles(), crust(9, -.7, -.9, .1, .2, .03), kelp((.8, -.9, .0), .5), soguk=((0, -1.25, .6), .75))
# 1 (yüzü önde): posta kutuları duvarı. Her kutu bir hane; açık kalanların mektubu alınmamış.
def boxes(nx, nz, x0, z0, cw, ch, y, acik=()):
    o = []
    for j in range(nz):
        for i in range(nx):
            x, z = x0 + (i + .5) * cw, z0 + (j + .5) * ch
            if (i, j) in acik: o += [put(block((cw * .9, .02, ch * .86), VOID, 0, 0, 0), (x, y, z)), put(block((cw * .86, .016, ch * .82), BRASS, 0, 0, .004), (x - cw * .42, y - cw * .40, z), (0, 0, 1.75))] + letter((x + .01, y - .05, z + R(-.02, .02)), (R(1.2, 1.5), R(-.3, .3), .1), 1.0)
            else: o += [put(shared("kutu_kapak", 5, lambda: [carve(put(block((cw * .9, .03, ch * .86), BRASS, .002, 0, .008), (0, 0, 0)), LABEL, (0, -.015, -.01), (cw * .7, 0, 0), (0, 0, ch * .5), (0, -1, 0))])[0], (x, y - .005, z))]
    return o
add("duvar_1", body(1.80, 1.62, 1.30, PALE), put(block((1.86, .12, 1.02), STONE, .006, 1, .015), (0, -.84, .66)), boxes(6, 4, -.81, .22, .27, .225, -.905, ((1, 2), (4, 1), (3, 3))), put(block((1.98, .3, .1), STONE, .005, 1, .02), (0, -.82, 1.24)), belt(1.80, 1.62, 1.28, .09), hip(1.62, 1.44, 1.33, .4, .5, COPPER),
    carve(put(block((.62, .05, .26), COPPER, .003, 0, .01), (0, -.93, 1.42), (-.12, 0, 0)), PARCEL, (0, -.955, 1.42), (.3, 0, 0), (0, 0, .3), (0, -1, 0)), [fit(x) for x in letter((-.3, -.95, .16), (.9, .2, .4)) + letter((.45, -.93, .12), (.4, -.2, -.6))], fit(dune(0, -.9, .8, .1, .12)), win("d", .1, .42, .4, .46, .90, pic=IS_CAM1), win("b", -.1, .42, .4, .46, .90, pic=IS_BALIK), crust(8, .55, -.92, .1, .3, .02), soguk=((0, -1.3, .5), .55))
# 2: soluk ev; balkonunda deniz lalesi, çatısında devrik kayık küreği ve kedi yolu
rail = lambda x0, x1, y, z, n, mat=IRON: [put(block((abs(x1 - x0), .03, .03), mat, 0, 0, 0), ((x0 + x1) / 2, y, z + .26))] + [put(block((.018, .018, .26), mat, 0, 0, 0), (x0 + (x1 - x0) * k / (n - 1), y, z + .13)) for k in range(n)]
add("duvar_2", body(1.60, 1.66, 1.18, PALE), belt(1.60, 1.66, 1.16), hip(1.60, 1.66, 1.2, .56, .8), win("g", 0, .50, .42, .52, .83, pic=IS_CAM1), [put(block((1.02, .15, .06), STONE, .004, 0, .012), (0, -.90, .42))], [fit(x) for x in rail(-.5, .5, -.965, .44, 7)], win("k", 0, .42, .4, .48, .83, blue=False), win("d", -.36, .42, .34, .46, .80, pic=IS_BALIK), win("d", .4, .42, .34, .46, .80, pic=IS_CAM0), win("b", .1, .42, .4, .48, .80, pic=IS_ODA), chimney(-.46, .1, 1.42),
    [fit(kelp((x, -.90, .45), l, 4, a)) for x, l, a in ((-.36, .34, 0), (.3, .4, 3), (.12, .26, 2))], piles()[:2], crust(8, .55, -.86, .12, .2, .03), soguk=((0, -1.3, .75), .7))
# 3 (yüzü önde): asılı deniz evin yarısını yutmuş; ötekisi kuru
def slabwater(): # Evin üstünden kayıp duran su dili
    bm = bmesh.new(); lay = bm.verts.layers.float.new("kf"); n = 9; rs = []; prof = [(1.0, .5, 0), (.9, 1.0, 0), (.72, 1.56, .15), (.30, 1.92, .4), (-.25, 1.95, .55), (-.62, 1.74, .3), (-.84, 1.34, .05), (-.92, .9, 0), (-.95, .45, .2), (-.99, -.02, .9)]
    for i in range(n):
        x = -.18 + 1.16 * i / (n - 1); row = []
        for y, z, f in prof: w = noise.noise(V((x * 2, y * 2, z * 2))); v = bm.verts.new((min(1, x + (.16 * noise.noise(V((y * 3, z * 3, 4))) - (.25 if z > 1.7 else 0) * (1 - i / n) * -1 if i == 0 else 0)), max(-1, min(1, y + .05 * w)), z + .08 * w)); v[lay] = max(f, .95 if i == 0 else 0); row.append(v)
        rs.append(row)
    for a, b in zip(rs, rs[1:]):
        for k in range(len(prof) - 1): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    bm.faces.new(rs[0]); bm.faces.new(rs[-1]); ks = [v[lay] for v in bm.verts]; o = make(bm, WATER, 0, sharp=50); a = o.data.attributes.new("kopuk", 'FLOAT_VECTOR', 'POINT')
    for d, k in zip(a.data, ks): d.vector = (k, 0, 0)
    o.data.attributes.remove(o.data.attributes["kf"]); return picture(o, IS_ODA, (.42, -.93, .82), (1.24, 0, 0), (0, 0, 1.24), (0, -1, 0))
add("duvar_3", body(1.70, 1.62, 1.04, WALL), belt(1.70, 1.62, 1.02), hip(1.70, 1.62, 1.06, .62), win("g", -.52, .36, .36, .48, .81, pic=IS_CAM0), win("b", .1, .36, .4, .48, .85, pic=IS_BALIK), win("k", -.3, .36, .4, .46, .81, blue=False), slabwater(), [drop((x, y, z), r) for x, y, z, r in ((-.32, -.9, 1.2, .05), (-.42, -.8, 1.55, .035), (-.28, -.95, .7, .03), (-.5, -.9, .98, .022))], fit(dune(-.55, -.88, .4, .13, .13)), crust(6, -.7, -.88, .1, .16, .02), soguk=((-.2, -1.3, .9), .9))

# ================= Geniş cepheler (iki karo): balkonlu ev ve posta şubesi
o = [put(block((3.5, 1.42, 2.34), WALL, .014, 2, .02, 2.0), (0, .1, 1.07))] + [put(block((3.62, .06, .09), STONE, .003, 0, .01), (0, -.63, z)) for z in (1.12, 2.2)] + [put(block((.16, .08, 2.2), STONE, .004, 1, .01), (s * 1.68, -.64, 1.1)) for s in (-1, 1)] + hip(3.5, 1.42, 2.25, .74, .7, None, .1, 0, .1) + chimney(1.0, .2, 2.62) + chimney(-1.2, .25, 2.55, .24)
wn = lambda x, z, w=.42, h=.62, **k: window((x, -.61, z), w, h, (0, -1, 0), **k)
o += wn(-1.2, 1.36, pic=IS_CAM1) + wn(1.2, 1.36, pic=IS_CAM0) + wn(-1.2, .32, .42, .58, pic=IS_BALIK) + wn(1.2, .32, .42, .58, pic=IS_CAM1) + wn(0, 1.22, .5, .8, pic=IS_ODA, sill=False)
o += [put(block((1.7, .42, .07), STONE, .005, 1, .015), (0, -.80, 1.16))] + [put(block((.1, .3, .16), STONE, .004, 0, .02), (x, -.72, 1.06)) for x in (-.6, .6)] + rail(-.83, .83, -.99, 1.19, 11) + [put(block((.03, .36, .03), IRON, 0, 0, 0), (s * .83, -.82, 1.45)) for s in (-1, 1)]
door = [put(block((.62, .06, .86), PZ, .004, 0, .008), (0, -.62, .42)), put(block((.78, .1, .08), STONE, .004, 0, .012), (0, -.63, .90)), put(block((.26, .02, .07), BRASS, .001, 0, .006), (0, -.66, .5)), put(orb(.028, BRASS, 1, 0), (.22, -.67, .4))]
ln = [rope((-1.62, -.68, 2.08), (1.62, -.7, 2.02), .06, .008, 6)]; blow = [] # Çamaşır rüzgârla yana uçmuş hâlde durur; mandalı kopmuş tek çorap (MAP_022'nin anahtarı)
for x, w, h, mat in ((-1.34, .3, .42, LINEN), (-.92, .22, .3, CLOTH), (-.55, .34, .46, LINEN), (.44, .3, .4, CLOTH), (.86, .36, .5, LINEN)):
    bm = bmesh.new(); g = []
    for j in range(4): t = j / 3; g.append([bm.verts.new((x + (u - .5) * w + t * t * h * .72, -.71 - .05 * math.sin(u * 3 + t * 4) - .10 * t, 2.02 - h * t * (.80 - .1 * u))) for u in (0, .5, 1)])
    for a, b in zip(g, g[1:]):
        for k in range(2): bm.faces.new((a[k], b[k], b[k + 1], a[k + 1]))
    s_ = shell(bm, mat); s_.data.flip_normals() if s_.data.polygons[0].normal.y > 0 else None; blow.append(s_)
ln += [tube([(V((1.36, -.71, 2.02)), .035), (V((1.42, -.73, 1.90)), .032), (V((1.49, -.76, 1.82)), .036), (V((1.60, -.77, 1.82)), .02)], PEARL, 5)]
add("ev_cephe_0", o, door, ln, blow, [dune(-1.3, -.72, .7, .3, .2), dune(1.1, -.78, .62, .26, .14), dune(1.8, .1, .2, .6, .2)], crust(16, -1.4, -.66, .14, .3, .03), kelp((-.95, -.72, .05), .6), kelp((1.65, -.72, .05), .5), kelp((-.5, -.86, 1.2), .36), kelp((.62, -.86, 1.2), .3), soguk=((0, -1.25, 1.2), .9))
# Posta şubesi: tek yanan pencere. Yarıktan taşan mektuplar kapıyı kapatmış; gişeci hâlâ içeride.
o = [put(block((3.4, 1.4, 1.92), PALE, .014, 2, .02, 2.0), (0, .1, .86))] + [put(block((3.56, .07, .1), STONE, .003, 0, .01), (0, -.62, z)) for z in (1.80,)] + hip(3.4, 1.4, 1.84, .7, .7, COPPER, .1, 0, .1)
o += [put(block((.17, .12, 1.7), STONE, .004, 1, .012), (x, -.64, .85)) for x in (-1.6, -.62, .62, 1.6)] + wn(1.1, .5, .56, .84, pic=IS_ODA)
o += [put(block((.72, .05, 1.26), PZ, .004, 0, .008), (0, -.61, .62)), carve(put(block((.52, .04, .16), BRASS, .002, 0, .012), (0, -.65, .78)), LABEL, (0, -.67, .78), (.46, 0, 0), (0, 0, .13), (0, -1, 0)), put(block((.34, .05, .04), VOID, 0, 0, 0), (0, -.66, .92))]
o += [put(block((1.2, .1, .34), COPPER, .004, 0, .012), (0, -.68, 1.52)), carve(put(block((1.1, .04, .28), BRASS, .002, 0, .008), (0, -.74, 1.52)), BAND, (0, -.76, 1.52), (1.06, 0, 0), (0, 0, .24), (0, -1, 0))]
o += [q for k in range(17) for q in letter((R(-.45, .5), -.72 - R(0, .36) , .05 + R(0, .26) * (1 - k / 22)), (R(-.4, .8), R(-.4, .4), R(0, 6)), R(1.1, 1.5))] + [q for k in range(5) for q in letter((R(-.2, .25), -.72 - k * .07, .92 - k * .06), (1.1 + R(-.4, .4), R(-.5, .5), R(-.4, .4)), 1.2)] # Havada kalanlar yarıktan yeni çıkmış
o += [tube([(V((-1.1, -.6, 1.46)), .018), (V((-1.1, -1.0, 1.5)), .018)], IRON, 4), carve(put(block((.44, .035, .3), COPPER, .003, 0, .01), (-1.1, -.98, 1.24), (0, .16, 0)), PARCEL, (-1.1, -1.0, 1.24), (.36, 0, 0), (0, 0, .36), (0, -1, 0))]
awn = [slope([(1.1 - .5 + k * .2, -.63, 1.56), (1.1 - .5 + k * .2 + .2, -.63, 1.56), (1.1 - .54 + k * .216 + .216, -1.02, 1.34 + (.03 if k % 2 else 0)), (1.1 - .54 + k * .216, -1.02, 1.34 + (0 if k % 2 else .03))], CLOTH if k % 2 else LINEN) for k in range(5)]
win1 = [put(block((.5, .03, .78), WAX, 0, 0, 0), (-1.1, -.605, .92)), put(block((.62, .05, .06), STONE, 0, 0, 0), (-1.1, -.64, 1.34)), put(block((.66, .12, .05), STONE, 0, 0, 0), (-1.1, -.66, .50))] + [put(block((.028, .03, .8), PZ, 0, 0, 0), (-1.1 + x, -.635, .92)) for x in (-.26, 0, .26)] + [put(block((.52, .03, .028), PX, 0, 0, 0), (-1.1, -.635, z)) for z in (.8, 1.06)]
add("ev_cephe_1", o, awn, win1, [dune(-.9, -.8, .8, .3, .16), dune(1.5, -.76, .4, .24, .2)], crust(12, 1.45, -.68, .16, .2, .03), kelp((1.72, -.7, .1), .5), soguk=((1.1, -1.15, .8), .6), sicak=((-1.1, -1.0, .8), 1.0))
glow("ev_cephe_1", *[put(block((.20, .012, .22 if z != .92 else .22), FIRE, 0, 0, 0), (-1.1 + s * .125, -.624, z)) for s in (-1, 1) for z in (.66, .93, 1.18)])
exec(compile((pathlib.Path(__file__).parent / "sehir_sus.py").read_text(encoding="utf-8"), "sehir_sus.py", "exec"), globals())
