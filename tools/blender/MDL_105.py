#!/usr/bin/env python3
"""MDL_105 Gelgit Konağı ve 4. perdenin küçük eşyaları. Tek 1024 atlas: gelgit. python3 tools/blender/MDL_105.py [--hizli]
Konağın yasası: deniz gitti, iskele kaldı. Yan yatmış posta gemisinin güvertesi şimdi ev cephesidir; ambar kapağı kapı, lombozlar pencere.
İkinci yarı GDD 16'nın 35-43. satırlarının dokunulan parçalarıdır (quests/tales.gd) ve QST_020, 022, 023'ün nesneleri. Ön yüz -Y."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from koylu import *
from parca import *
reset(105)
FAST = "--hizli" in sys.argv
r_ = random.Random(105); RR = r_.uniform
# Boyalar: tuzlu gri tahta, lonca mavisi, yeşermiş bakır, kum; sıcak renk yalnız insanın dokunduğunda.
KARINA = paint("karina", "142834", "2c5464", "7ea6a4", scale=1.3, stroke=(.3, 2.2, 2.2), bump=.7, edge=.8, moss=.35, moss_color="3f6a58", stain="7a5a34"); GUVERTE = paint("guverte", "3a2c22", "8c7254", "d4bc90", scale=1.5, stroke=(.3, 2.4, 2.4), bump=.6, edge=.7, stain="4a6a6a")
DIREK = paint("direk", "20180f", "5e4a34", "a68a60", scale=1.7, stroke=(2, 2, .4), bump=.7, edge=.8, stain="35565a"); MAVI = paint("mavi", "10243c", "2f5a86", "86acc8", scale=1.6, stroke=(.4, 2, 2), bump=.5, edge=.9, stain="7a8a80"); BAKIR = paint("bakir", "143c38", "3f8a78", "a8dcc0", scale=2, edge=1.0, bump=.3, stain="6a4020")
PIRINC = paint("pirinc", "4a2c0c", "b4822e", "ffe290", scale=3, edge=1.0, stain="2f6a5c"); DEMIR = paint("demir", "10161a", "343e42", "88989a", scale=2.4, edge=1, stain="8a4a28"); PAS = paint("pas", "1e120c", "6a3e26", "b87a50", scale=2.6, edge=.8, bump=.6)
YELKEN = paint("yelken", "5a6460", "b4b49e", "f0ecd2", scale=1.2, bump=.6, edge=.5, stain="7a9a90"); IP = paint("ip", "3c3020", "94805a", "dccba0", scale=5, bump=.6, edge=.5); KUM = paint("kum", "3a372c", "7c7458", "a89c78", scale=1.6, stroke=(.5, 2.4, 1), bump=.7, edge=.1, stain="56665c"); NEMLI = paint("nemli", "2c302a", "5a5a48", "78765c", scale=1.8, stroke=(.5, 2.4, 1), bump=.6, edge=.05, stain="3a5a58"); ISLAK = paint("islak", "1e2c2c", "3a4c48", "52625a", scale=2, stroke=(.5, 2.4, 1), bump=.4, edge=0, stain="2c5050"); KUL = paint("kul", "24222a", "5a565c", "a09c98", scale=1.6, bump=.6, edge=.3)
KAGIT = paint("kagit", "9a865c", "ead9aa", "fff8dc", scale=2, stroke=(.6, 2, 2), edge=.6, stain="b08a50"); MUREKKEP = paint("murekkep", "120e14", "2a2028", "4c3c40", edge=.1); MUHUR = paint("muhur", "56090f", "b01e22", "f2705c", scale=2.2, edge=.8); BEZ = paint("bez", "7a2a20", "bc5038", "f09a74", scale=2.2, stroke=(2, .6, 1), edge=.5); SARI = paint("sari", "7a5414", "dca63a", "ffe48c", scale=2, edge=.5)
MIDYE = paint("midye", "141a2c", "38486c", "a4b8cc", scale=3, edge=1, bump=.5); SEDEF = paint("sedef", "9a8a90", "d8c8c4", "fff4ea", scale=2.6, edge=.5); YOSUN = paint("yosun", "0a201a", "1f4a3a", "5a9270", scale=2.2, bump=.6, edge=.5); TUGLA = paint("tugla", "2a1412", "6a3428", "a8644c", scale=1.4, crack=.6, bump=.7, edge=.7); OYUK = paint("oyuk", "06080c", "10141a", "1e262c", edge=.05); KETEN = paint("keten", "6c7c84", "bccac8", "f8f8ea", scale=1.6, bump=.5, edge=.5); LACI = paint("laci", "14203a", "33507c", "84a0c8", scale=1.8, stroke=(2.2, 2.2, .5), edge=.6); SU = paint("su", "06303c", "177078", "8ae0d4", scale=1.1, edge=.4, bump=.1); ISLAK = paint("islak", "0c2028", "1c4450", "4c8c94", scale=1.4, edge=.1, bump=.1); PARLAK = paint("parlak", "a87820", "f0c860", "fffbe0", scale=1, edge=.3, bump=.05)
PENCERE, ALEV, KOZ, SICAK = light("pencere", "ffa63c"), light("alev", "ffc861"), light("koz", "ff7a24"), light("sicak", "ffd88a")
parca, isik, KUC = {}, {}, {}
def duz(l): return [y for x in l for y in (duz(x) if isinstance(x, (list, tuple)) else [x])]
def ekle(ad, objs, lit=(), k=0): parca[ad] = join(duz(objs), ad); isik[ad] = join(duz(lit), ad + "_i") if lit else None; KUC[ad] = k
def B(size, mat, pos, rot=(0, 0, 0), rough=.012, bevel=.02): return put(solid(size, mat, rough, bevel), pos, rot)
def ip(a, b, sark=.0, r=.014, n=4, mat=None): a, b = V(*a), V(*b); return boru([(a.lerp(b, k / n) + V(0, 0, -sark * 4 * (k / n) * (1 - k / n)), r) for k in range(n + 1)], mat or IP, 4)
def midye(p, r, way=(0, 0, 1)): q = Vector(way).to_track_quat('Z', 'Y').to_euler(); return put(lathe([(r * .3, 0), (r * .8, r * .7), (r * .55, r * 1.4), (.004, r * 1.9)], MIDYE if RR(0, 1) < .6 else SEDEF, 5, r * .06), p, (q.x, q.y, RR(0, 6)), (1, .55, 1))
def tepe(x, y, rx, ry, h, mat=None, n=11): return put(orb(1, mat or KUM, 1, .12, scale=(rx, ry, h)), (x, y, -.02))
def yosun(p, l, a=0.0): q = V(*p); return boru([(q, l * .06), (q + V(math.cos(a) * l * .12, math.sin(a) * l * .12, l * .4), l * .075), (q + V(-math.cos(a) * l * .06, 0, l * .75), l * .05), (q + V(math.cos(a) * l * .1, 0, l), .004)], YOSUN, 4, .3) # Deniz gitti, yosun bilmiyor: hâlâ yukarı süzülür
def zarf(p, rot, s=.3, muhur=True): return turn([plate([(-s / 2, -s * .33), (s / 2, -s * .33), (s / 2, s * .33), (-s / 2, s * .33)], .014, KAGIT, under=True)] + ([put(lathe([(s * .1, 0), (s * .08, .012)], MUHUR, 7, 0), (0, 0, .014))] if muhur else []), p, rot)
def civi(p, r=.03, way=(0, -1, 0)): return put(orb(r, PIRINC, 1, 0), p)

# ================= Posta gemisi: 8,6 m, sancağına yatmış. Güverte cephe, karina arka ve çatı.
o, L = [], []; ZC, N = 1.78, 15
def en(t): return 1.86 * (1 - abs(t) ** 3.2 * (1.0 if t < 0 else .72)) ** .62 if abs(t) < 1 else .02 # Baş (sol) sivri, kıç küt
bm = bmesh.new(); halka = []
for k in range(N):
    t = -.985 + 1.955 * k / (N - 1); x = t * 4.25; b = max(en(t), .05); d = 1.55 * (.35 + .65 * b / 1.86); kalk = .55 * max(0, -t - .45) ** 2 * 3
    halka.append([bm.verts.new((x, -.42 * (1 - a) + 0, 0) if False else (x, d * math.sin(math.pi * a) ** .8 - .05, ZC + kalk + b * math.cos(math.pi * a))) for a in [j / 8 for j in range(9)]])
for p, q in zip(halka, halka[1:]):
    for j in range(8): bm.faces.new((p[j], q[j], q[j + 1], p[j + 1]))
bm.faces.new(halka[0]); bm.faces.new(list(reversed(halka[-1])))
o.append(make(bm, KARINA, .02, 2.0, sharp=50))
for j in (1, 2, 3): # Karinanın kaplama kuşakları: çatıdan bakınca tahta sıraları okunur
    o.append(boru([(V(*h[j].co) if False else V(-.985 * 4.25 + 1.955 * 4.25 * k / (N - 1), 1.55 * (.35 + .65 * max(en(-.985 + 1.955 * k / (N - 1)), .05) / 1.86) * math.sin(math.pi * j / 8) ** .8 - .05 + .012, ZC + .55 * max(0, .985 - 1.955 * k / (N - 1) - .45) ** 2 * 3 + max(en(-.985 + 1.955 * k / (N - 1)), .05) * math.cos(math.pi * j / 8) + .012), .035 if j == 1 else .025) for k, h in enumerate(halka)], BAKIR if j == 1 else KARINA, 4))
for s in (1, -1): # Küpeşte: üstte ve altta kalın kenar
    o.append(boru([(V(-.985 * 4.25 + 1.955 * 4.25 * k / (N - 1), -.12, ZC + .55 * max(0, .985 - 1.955 * k / (N - 1) - .45) ** 2 * 3 + s * max(en(-.985 + 1.955 * k / (N - 1)), .05)), .1) for k in range(N)], MAVI, 6))
for n in range(9): # Güverte tahtaları: yan yatmış, sıra sıra
    z = -1.6 + n * .4; xs = [t for t in [k / 40 for k in range(-39, 40)] if en(t) > abs(z) + .1]
    if xs: o.append(B(((xs[-1] - xs[0]) * 4.25, .08, .385), GUVERTE, ((xs[0] + xs[-1]) / 2 * 4.25, .16, ZC + z), (0, RR(-.004, .004), 0), .012, .015))
o += [B((8.1, .3, .16), DIREK, (.1, .1, .05), rough=.03)]
# Ambar kapısı (yan yatmış mazgal): ışık içeriden; eşik iki sandık
o += [B((1.5, .22, .2), DIREK, (.95, .02, 2.32)), B((.2, .22, 2.2), DIREK, (.26, .02, 1.2)), B((.2, .22, 2.2), DIREK, (1.64, .02, 1.2)), B((1.2, .04, 2.1), OYUK, (.95, .11, 1.2), rough=0, bevel=0)]
L.append(put(plate([(-.5, 0), (.02, 0), (.02, 1.95), (-.5, 1.95)], .02, PENCERE), (.95, .085, .22), (math.pi / 2, 0, 0)))
for k in range(4): o.append(B((.07, .05, 1.9), DIREK, (1.12 + k * .13, -.12 - k * .12, 1.16), (0, 0, -.75), .006, 0)) # Açık mazgal kanadı
for z in (.6, 1.1, 1.65): o.append(B((.62, .05, .07), DIREK, (1.32, -.3, z), (0, 0, -.75), .004, 0))
o += [B((1.5, .7, .2), GUVERTE, (.95, -.5, .1), (0, 0, .03), .02), B((1.2, .4, .12), GUVERTE, (1.0, -.95, .05), (0, 0, -.04), .02)]
# Kamara: güverteden öne çıkan ev; iki lomboz yanıyor, saçağında kurumuş ağ
o += [B((2.3, .95, 1.55), MAVI, (-1.75, -.3, 1.2), rough=.02, bevel=.04), B((2.6, 1.2, .14), BAKIR, (-1.75, -.36, 2.05), (.14, 0, .01), .02, .03), B((2.4, .1, .12), PIRINC, (-1.75, -.8, .5), rough=.004), B((2.4, .1, .1), DIREK, (-1.75, -.8, 1.9), rough=.01)]
for x in (-2.35, -1.2):
    L.append(put(lathe([(.27, 0), (.02, .02)], PENCERE, 12, 0), (x, -.775, 1.25), (math.pi / 2, 0, 0))); o += [put(ring(.31, .06, PIRINC, 12, 5), (x, -.79, 1.25), (math.pi / 2, 0, 0)), B((.04, .03, .5), PIRINC, (x, -.82, 1.25), rough=0, bevel=0), B((.5, .03, .04), PIRINC, (x, -.82, 1.25), rough=0, bevel=0)] + [civi((x + math.cos(a) * .33, -.84, 1.25 + math.sin(a) * .33), .028) for a in (.4, 1.9, 3.5, 5.1)]
o += [B((.9, .05, .3), GUVERTE, (-1.77, -.84, 1.72), (0, .02, 0), .006), zarf((-1.77, -.88, 1.72), (math.pi / 2, 0, 0), .26)] # İsim levhası: ad yok, zarf var
for k in range(9): o.append(ip((-2.95 + k * .3, -.95, 2.0), (-2.85 + k * .28, -.99, 2.0 - RR(.25, .6)), 0, .008, 1))
o += [ip((-2.95, -.97, 1.86), (-.6, -.97, 1.84), .1, .009, 6), ip((-2.9, -.97, 1.7), (-.8, -.97, 1.72), .13, .008, 6)]
# Dümen: kimse çevirmiyor, hâlâ yarım tur iskelede. Üstünde kurumaya asılı bir havlu.
o += [B((.36, .5, .3), DIREK, (2.75, -.02, 1.7), rough=.01), put(ring(.52, .045, DIREK, 14, 5), (2.75, -.34, 1.7), (math.pi / 2, .35, 0)), put(lathe([(.13, 0), (.1, .1)], PIRINC, 9, 0), (2.75, -.32, 1.7), (math.pi / 2, 0, 0))] + [boru([(V(2.75, -.34, 1.7), .025), (V(2.75 + math.cos(a) * .7, -.34, 1.7 + math.sin(a) * .7), .032)], DIREK, 5) for a in [math.tau * k / 8 + .35 for k in range(8)]] + [put(plate([(-.17, 0), (.17, 0), (.2, -.5), (.05, -.46), (-.16, -.53)], .03, BEZ, under=True), (2.98, -.42, 2.16), (math.pi / 2, 0, .05))]
# Baş: kırık cıvadra yukarı; uçta lonca feneri. Kıç: dümen palası havada, midye bağlamış.
o += [boru([(V(-3.7, -.05, 2.35), .15), (V(-4.6, -.12, 3.0), .11), (V(-5.05, -.15, 3.4), .07)], DIREK, 6, rough=.02), ip((-4.9, -.15, 3.28), (-2.9, -.1, 3.5), .12), ip((-4.9, -.15, 3.28), (-3.4, -.4, .1), .05)]
F = V(-4.86, -.16, 2.78); o += [ip(F + V(0, 0, .5), F + V(0, 0, .26), 0, .012, 1), put(lathe([(.13, .2), (.03, .3)], BAKIR, 6, 0), F), put(lathe([(.11, -.02), (.13, .02), (.12, .04)], BAKIR, 6, 0), F)] + [boru([(F + V(math.cos(a) * .1, math.sin(a) * .1, .02), .01), (F + V(math.cos(a) * .11, math.sin(a) * .11, .22), .01)], PIRINC, 3) for a in (.5, 1.6, 2.6, 3.7, 4.7, 5.8)]; L.append(put(orb(.055, ALEV, 1, 0, scale=(.8, .8, 1.7)), F + V(0, 0, .11)))
o += [put(plate([(-.1, -.5), (.75, -.75), (.95, -.1), (.75, .6), (-.1, .5)], .14, KARINA, .02, .02, under=True), (4.1, .55, 1.9), (math.pi / 2 - .1, 0, .1))] + [B((.5, .2, .08), PAS, (4.15, .5, z), rough=.005) for z in (1.55, 2.2)]
o += [boru([(V(-.45, .2, 1.95), .2), (V(-.45, -.25, 2.0), .19), (V(-.42, -.62, 2.03), .17)], DIREK, 8, rough=.02), put(orb(.17, GUVERTE, 1, .05, 8), (-.42, -.62, 2.03))] # Direğin kütüğü
o += [put(ring(.21, .03, DEMIR, 9, 4), (-.45, -.3, 2.0), (math.pi / 2, 0, 0))]
for x, y, rx, ry, h in ((-3.3, -.25, 1.1, .6, .32), (3.4, -.1, 1.3, .7, .4), (0, 1.0, 3.9, .9, .4), (-1.7, -.85, 1.4, .3, .14)): o.append(tepe(x, y, rx, ry, h))
for k in range(22): x = RR(-3.5, 3.9); a = RR(.12, .42); t = x / 4.25; o.append(midye((x, 1.55 * (.35 + .65 * en(t) / 1.86) * math.sin(math.pi * a) ** .8 - .04, ZC + en(t) * math.cos(math.pi * a)), RR(.05, .1), (0, math.sin(math.pi * a), math.cos(math.pi * a) + .2)))
o += [yosun((x, .25, ZC + en(x / 4.25) - .02), l, a) for x, l, a in ((-2.6, .5, .3), (-1.1, .7, 1.2), (.7, .45, 2.4), (2.3, .65, .8), (3.1, .4, 3.0))]
ekle("gemi", o, L)

# ================= Nazlı'nın tezgâhı: ters dönmüş sandal, üstünde pul tepsisi, bilet zımbası, bekleyen iki termos. Karşıya kimse geçmez, bilet satılır.
def tekne(l, w, h, mat, ic=None):
    bm = bmesh.new(); st = [(-1, .4, .1), (-.7, .85, .02), (-.2, 1, 0), (.35, .92, .02), (.78, .52, .1), (1, .04, .28)]; rs = []
    for t, b_, y in st: rs.append([bm.verts.new((t * l / 2, a * w / 2 * b_, z * h + y * h * (1.4 if z == 1 else .8))) for a, z in ((-1, 1), (-.84, .45), (-.36, .05), (0, 0), (.36, .05), (.84, .45), (1, 1))])
    for a, b_ in zip(rs, rs[1:]):
        for k in range(6): bm.faces.new((a[k], a[k + 1], b_[k + 1], b_[k]))
    bm.faces.new(rs[0]); out = [make(bm, mat, .006, sharp=40)]
    kenar = [[(V(t * l / 2, s * w / 2 * b_, h + y * h * 1.4), .035) for t, b_, y in st] for s in (-1, 1)]; out += [boru(k, DIREK, 4) for k in kenar]
    if ic: # İç yüz: aynı kabuğun ters çevrilmişi, biraz küçük
        m = out[0].copy(); m.data = out[0].data.copy(); bpy.context.scene.collection.objects.link(m); m.data.flip_normals(); m.data.materials.clear(); m.data.materials.append(ic)
        for v in m.data.vertices: v.co.x *= .97; v.co.y *= .93; v.co.z = v.co.z * .96 + .03
        out.append(m)
    return out
o = turn(tekne(2.7, 1.0, .5, MAVI), (0, 0, 1.02), (math.pi, 0, 0)) + [B((2.1, .74, .06), GUVERTE, (-.08, 0, 1.03), (0, 0, .01), .01, .015)]
o += [B((.1, .1, .62), DIREK, (x, y, .28), (0, x * .06, 0), .01, 0) for x in (-.85, .8) for y in (-.3, .3)] + [B((1.7, .5, .06), GUVERTE, (0, 0, .2), rough=.01, bevel=0)]
o += [B((.62, .4, .06), DIREK, (-.55, -.12, 1.09), (0, 0, .08), .004)] + [put(plate([(-.05, -.06), (.05, -.06), (.05, .06), (-.05, .06)], .012, (BEZ, SARI, LACI, KAGIT, BAKIR)[k % 5]), (-.76 + (k % 4) * .14, -.22 + (k // 4) * .17, 1.12), (0, 0, RR(-.15, .15))) for k in range(8)]
o += [put(lathe([(.08, 0), (.085, .22), (.05, .27), (.055, .33), (.01, .34)], (BAKIR, BEZ)[k], 9, .003), (.2 + k * .2, .14, 1.06)) for k in (0, 1)] + [B((.16, .09, .05), PIRINC, (.24, -.2, 1.1), (0, 0, .4), 0, .008), B((.18, .05, .03), PIRINC, (.25, -.2, 1.17), (0, -.3, .4), 0, 0)]
o += [zarf((.62, -.12, 1.08), (0, 0, .5), .2, False), zarf((.66, -.05, 1.1), (0, 0, .1), .2)] + [put(ring(.2, .04, IP, 10, 4), (.75, .1, 1.1 + k * .06), (0, 0, k)) for k in range(3)]
o += [boru([(V(1.5, .1, 0), .03), (V(1.35, .16, 2.0), .025)], DIREK, 5), put(plate([(-.09, 0), (.09, 0), (.12, .5), (.05, .62), (-.05, .62), (-.12, .5)], .035, MAVI, .004, under=True), (1.345, .16, 1.9), (math.pi / 2, 0, .15)), tepe(-.9, -.2, .7, .5, .12), tepe(1.3, .1, .5, .4, .14)] # Yaslı kürek
o += [midye((-1.05 + k * .12, -.42, .06 + (k % 2) * .05), .06, (RR(-.5, .5), -.6, 1)) for k in range(5)]
ekle("tezgah", o)

# Çan askısı: beş çengel, beş ad levhası; beşincinin adı silinmiş. Çanlar QST_020 bitince döner.
o = [boru([(V(s * 1.5, 0, -.05), .1), (V(s * 1.46, .02, 1.3), .085), (V(s * 1.5, 0, 2.45), .09)], DIREK, 6, rough=.02) for s in (-1, 1)] + [boru([(V(-1.75, 0, 2.35), .09), (V(0, .01, 2.42), .085), (V(1.75, 0, 2.35), .09)], DIREK, 6, rough=.02), B((3.0, .06, .22), MAVI, (0, -.03, 1.0), (0, .006, 0), .008), B((3.0, .1, .08), DIREK, (0, 0, 1.15), rough=.01)]
for k in range(5):
    x = -1.1 + k * .55; o += [boru([(V(x, 0, 2.34), .018), (V(x, 0, 2.24), .018), (V(x + .04, -.02, 2.19), .016), (V(x + .07, -.02, 2.24), .012)], DEMIR, 4), B((.4, .03, .13), PIRINC, (x, -.075, 1.0), (0, RR(-.05, .05), 0), .002, .006)] + ([B((RR(.05, .09), .008, .05), MUREKKEP, (x - .12 + j * .08, -.094, 1.0), rough=0, bevel=0) for j in range(4)] if k < 4 else [])
o += [ip((-1.5, .04, 2.2), (-1.95, .1, .02), .04), ip((1.5, .04, 2.2), (1.95, .1, .02), .04), tepe(-1.5, 0, .4, .35, .13), tepe(1.5, 0, .4, .35, .13), yosun((-1.35, -.06, .05), .5, .4), put(ring(.14, .03, IP, 8, 4), (1.5, -.12, 1.75), (math.pi / 2, .2, 0))]
ekle("can_askisi", o)
# Gemi çanı: ağzı aşağı, tokmağı ipli; üstünde kabartma dalga. Yerde yan yatar, askıda dik asılır (üst ucu z=0).
def can(): return [lathe([(.03, 0), (.055, -.03), (.12, -.07), (.15, -.2), (.17, -.33), (.235, -.42), (.24, -.45), (.2, -.44), (.13, -.3)], PIRINC, 13, .002), put(ring(.045, .014, PIRINC, 8, 4), (0, 0, .035), (math.pi / 2, 0, 0)), put(ring(.158, .012, BAKIR, 13, 4), (0, 0, -.24)), put(orb(.05, DEMIR, 1, 0), (0, 0, -.43)), ip((0, 0, -.45), (.02, 0, -.68), 0, .014, 2), put(orb(.03, IP, 1, 0), (.02, 0, -.68))]
ekle("can", can())
o = turn(can(), (0, 0, .3), (1.25, .2, .5), 1.45) + [tepe(0, .15, .62, .45, .17), midye((-.34, -.1, .08), .08), midye((.4, .2, .08), .07), midye((.1, .42, .14), .06), yosun((-.3, .28, .1), .42, 1.0), yosun((.42, -.05, .06), .3, 2.0)] + [ip((-.1, -.2, .25), (-.65, -.35, .02), .05, .02), put(orb(.1, SEDEF, 1, 0, scale=(1, 1, .3)), (.3, -.32, .07))]
ekle("gemi_cani", o)

# ================= Yusuf'un köşesi: şamandıradan soba, kova deniz suyu, sargı bezi; iki kürek, biri küçük (16: 40). Yaktığı kadar su taşır.
o, L = [], []
o += [put(lathe([(.62, 0), (.66, .1), (.5, .16)], TUGLA, 11, .03), (0, 0, 0)), put(orb(.62, PAS, 2, .01, scale=(1, .95, .95)), (0, .02, .74)), put(ring(.61, .05, BEZ, 14, 4, (1, .95, 1)), (0, .02, .74)), put(ring(.2, .03, DEMIR, 8, 4), (0, .02, 1.36)), boru([(V(.18, .3, 1.15), .11), (V(.2, .34, 2.0), .1), (V(.0, .36, 2.35), .1), (V(-.02, .36, 2.9), .11)], DEMIR, 7), put(lathe([(.2, 0), (.03, .16)], DEMIR, 7, .008), (-.02, .36, 2.95))]
o += [B((.52, .16, .4), OYUK, (0, -.54, .72), rough=0, bevel=0), put(ring(.29, .04, DEMIR, 10, 4), (0, -.6, .72), (math.pi / 2, 0, 0)), put(plate([(math.cos(a) * .27, math.sin(a) * .27) for a in [k * math.pi / 5 for k in range(10)]], .04, DEMIR, .006, under=True), (.42, -.78, .72), (math.pi / 2, 0, 1.0))]
L += [put(orb(RR(.05, .08), KOZ if k % 3 else SICAK, 1, 0, scale=(1.2, .7, .8)), (-.17 + (k % 4) * .11, -.62, .57 + (k // 4) * .07)) for k in range(7)] + [put(orb(s, SICAK, 1, 0, scale=(.6, .4, 1.9)), (x, -.6, .72)) for x, s in ((-.09, .08), (.05, .11), (.14, .06))]
o += [put(lathe([(.19, 0), (.25, .34), (.26, .36), (.22, .34), (.21, .28)], BAKIR, 11, .004), (-1.02, -.35, 0)), put(lathe([(.215, 0), (.02, .008)], SU, 11, 0), (-1.02, -.35, .27)), boru([(V(-1.27, -.35, .33), .012), (V(-1.02, -.4, .6), .012), (V(-.77, -.35, .33), .012)], DEMIR, 4)]
o += [B((.95, .5, .07), GUVERTE, (1.15, -.1, .62), (0, 0, -.1), .01), B((.07, .4, .6), DIREK, (.78, -.1, .3), rough=.01, bevel=0), B((.07, .4, .6), DIREK, (1.52, -.14, .3), rough=.01, bevel=0)] + [put(lathe([(.075, 0), (.08, .13), (.02, .135)], KETEN, 9, .004), (x, y, .66), rot) for x, y, rot in ((.9, .0, (0, 0, 0)), (1.08, .05, (0, 0, 0)), (1.0, -.22, (math.pi / 2, 0, .4)))] + [put(plate([(-.05, 0), (.05, 0), (.06, -.34), (0, -.3), (-.05, -.36)], .012, KETEN, under=True), (1.0, -.36, .7), (math.pi / 2, 0, .1)), put(lathe([(.05, 0), (.055, .12), (.03, .15), (.035, .19)], SU, 8, 0), (1.35, -.08, .66)), put(lathe([(.045, 0), (.05, .1), (.03, .13), (.03, .16)], BEZ, 8, 0), (1.42, -.24, .65))]
def kurek(p, rot, s): return turn([boru([(V(0, 0, .3), .022), (V(0, 0, 1.25), .02)], DIREK, 5), B((.18, .035, .04), DIREK, (0, 0, 1.27), rough=0, bevel=0), put(plate([(-.12, 0), (.12, 0), (.14, .22), (.1, .34), (-.1, .34), (-.14, .22)], .025, DEMIR, .004, under=True), (0, 0, 0), (math.pi / 2, 0, 0))], p, rot, s)
o += kurek((-.66, .42, 0), (-.18, .1, .2), 1.15) + kurek((-.95, .36, 0), (-.2, -.06, -.1), .72) + [tepe(-.2, -.95, .55, .3, .06, KUL), tepe(1.7, .25, .4, .3, .1)]
ekle("sifa_kose", o, L)

# Gece Memuru'nun gişesi: gemi kapısından bozma; numaratör 1'de, yerde birikmiş ikiler. Kepenk iner ama kilitlenmez.
o, L = [], []
o += [B((2.0, .7, .95), MAVI, (0, 0, .47), rough=.012, bevel=.03), B((2.2, .86, .09), GUVERTE, (0, -.02, .99), (0, 0, .006), .008), B((.12, .12, 1.3), DIREK, (-.98, .1, 1.65), rough=.01), B((.12, .12, 1.3), DIREK, (.98, .1, 1.65), rough=.01), B((2.25, .3, .3), MAVI, (0, .08, 2.36), rough=.01), B((1.84, .06, .3), GUVERTE, (0, .1, 2.08), rough=.01)] + [B((1.84, .05, .035), DIREK, (0, .06, 1.96 + k * .07), rough=.002, bevel=0) for k in range(4)]
o += [B((1.6, .03, .16), KAGIT, (0, -.085, 2.36), (0, -.006, 0), .002, 0), B((.05, .015, .11), MUREKKEP, (0, -.105, 2.36), rough=0, bevel=0), B((.05, .015, .03), MUREKKEP, (-.025, -.105, 2.405), rough=0, bevel=0)] # Tek rakam: 1
o += [B((.42, .34, .3), PIRINC, (.55, -.05, 1.19), (0, 0, -.12), .004, .02), B((.26, .02, .16), KAGIT, (.53, -.225, 1.22), (0, 0, -.12), 0, 0), B((.14, .02, .04), OYUK, (.535, -.232, 1.09), (0, 0, -.12), 0, 0)] + [put(lathe([(.05, 0), (.02, .03), (.05, .06), (.06, .12)], DIREK, 7, 0), (-.62 + k * .14, -.1, 1.04)) for k in range(3)] + [B((.3, .22, .04), DEMIR, (-.2, -.14, 1.05), (0, 0, .1), .002), B((.26, .18, .02), BEZ, (-.2, -.14, 1.075), (0, 0, .1), 0, 0), zarf((.12, -.2, 1.05), (0, 0, .4), .26, False)]
def iki(p, s=1.0, a=None): # Üstünde 2 yazan fiş
    q = [plate([(-.09, -.14), (.09, -.14), (.09, .14), (-.09, .14)], .006, KAGIT, under=True)] + [B((w, h, .004), MUREKKEP, (x, y, .008), rough=0, bevel=0) for x, y, w, h in ((0, .07, .08, .018), (.036, .04, .018, .06), (0, .01, .08, .018), (-.036, -.022, .018, .06), (0, -.052, .08, .018))]; return turn(q, p, (RR(-.1, .1), RR(-.1, .1), RR(0, 6)) if a is None else a, s)
for k in range(11): o += iki((RR(-.9, 1.1), -.5 - RR(0, .45), .02 + .006 * k))
F = V(-.85, -.2, 1.12); o += [put(lathe([(.1, 0), (.11, .03), (.05, .06), (.04, .12)], PIRINC, 8, 0), (F.x, F.y, 1.03)), put(lathe([(.06, .0), (.09, .06), (.06, .16)], KETEN, 8, 0), (F.x, F.y, 1.15))]; L.append(put(orb(.05, ALEV, 1, 0, scale=(.8, .8, 1.6)), (F.x, F.y - .05, 1.25)))
o += [B((.5, .03, .32), KAGIT, (.45, -.365, .55), (0, .04, 0), .002, 0)] + [B((.36 - (k % 2) * .1, .008, .02), MUREKKEP, (.45 - (k % 2) * .05, -.384, .65 - k * .05), (0, .04, 0), 0, 0) for k in range(4)]
ekle("gise", o, L)

# Elif'in köşesi: ters kasa masa, boya kalemleri, yapıştırılmayı bekleyen pullar, su dolu bir kâse (fırça için). Altında ıslak halka; tabure alçak.
o = [B((.8, .6, .46), GUVERTE, (0, 0, .24), (0, 0, .1), .012)] + [B((.84, .03, .07), DIREK, (0 + .03, -.31, z), (0, 0, .1), .003, 0) for z in (.1, .38)] + [put(plate([(-.24, -.17), (.24, -.17), (.24, .17), (-.24, .17)], .01, KAGIT), (-.08, -.04, .475), (0, 0, .25)), put(plate([(-.07, -.05), (.07, -.05), (.07, .03), (0, .1), (-.07, .03)], .006, SARI), (-.13, -.02, .485), (0, 0, .25)), put(lathe([(.045, 0), (.04, .006)], SARI, 9, 0), (.05, .07, .485)), B((.18, .015, .004), LACI, (-.05, -.13, .488), (0, 0, .25), 0, 0)]
o += [boru([(V(x, y, .49), .012), (V(x + math.cos(a) * .13, y + math.sin(a) * .13, .49), .011), (V(x + math.cos(a) * .16, y + math.sin(a) * .16, .49), .002)], m, 5) for x, y, a, m in ((.2, -.16, .4, BEZ), (.24, .06, 1.9, LACI), (.16, -.2, 1.0, YOSUN), (-.36, .1, .2, SARI))] + [put(lathe([(.05, 0), (.09, .05), (.085, .07), (.07, .05)], KETEN, 10, 0), (.28, .16, .47)), put(lathe([(.075, 0), (.01, .003)], SU, 10, 0), (.28, .16, .525))]
o += [put(lathe([(.2, 0), (.19, .05), (.02, .055)], GUVERTE, 9, .006), (-.1, -.72, .26))] + [boru([(V(-.1 + math.cos(a) * .15, -.72 + math.sin(a) * .15, .27), .022), (V(-.1 + math.cos(a) * .2, -.72 + math.sin(a) * .2, 0), .02)], DIREK, 4) for a in (.4, 2.5, 4.6)] + [put(lathe([(.27, .0), (.25, .012), (.02, .014)], ISLAK, 12, .02), (-.1, -.72, 0), scale=(1.1, .8, 1))]
ekle("elif_kose", o)

# Gelgit ölçeği (SIGN_09): kademeli direk; son çentikten sonrası bir ok, dümdüz yukarı.
o = [B((.34, .16, 3.0), KETEN, (0, 0, 1.5), (0, .012, 0), .012, .015), B((.42, .24, .12), DIREK, (0, 0, .05), rough=.01), tepe(0, 0, .55, .45, .16)] + [B((.2 if k % 4 else .3, .02, .035), MUREKKEP if k % 4 else BEZ, (-.04 if k % 4 else 0, -.09, .3 + k * .17), rough=0, bevel=0) for k in range(14)]
o += [put(plate([(-.1, 0), (.1, 0), (.1, .5), (.27, .5), (0, .95), (-.27, .5), (-.1, .5)], .06, BEZ, .008, .004, under=True), (0, .03, 2.85), (math.pi / 2, 0, 0))] + [midye((RR(-.2, .2), -.1, .2 + k * .13), .055, (RR(-.4, .4), -1, .2)) for k in range(8)] + [yosun((.18, -.05, .2), .7, .5), B((.3, .012, .05), SU, (0, -.092, 2.72), rough=0, bevel=0)]
ekle("gelgit_olcegi", o)

# Bağlı kayık (16: 33): kumda oturur, ipi 7 m yukarı gergindir. Deniz yukarıda. Dönme yeri omurgası.
o = turn(tekne(2.6, 1.05, .52, MAVI, GUVERTE), (0, 0, .1), (.05, 0, 0)) + [B((.2, .92, .05), DIREK, (x, 0, .5), rough=.006) for x in (-.55, .3)] + [B((.4, .3, .26), GUVERTE, (-.1, .1, .3), (0, 0, .3), .008), zarf((-.1, .1, .44), (0, 0, .5), .26)] + [boru([(V(.98, 0, .72), .02), (V(1.02, -.01, 3.2), .018), (V(1.12, .02, 7.4), .014)], IP, 5), put(ring(.07, .02, DEMIR, 8, 4), (.98, 0, .7), (math.pi / 2, 0, 0)), boru([(V(-.9, -.3, .62), .022), (V(.9, -.62, .42), .022)], DIREK, 5), put(plate([(-.06, 0), (.06, 0), (.09, .38), (.03, .46), (-.03, .46), (-.09, .38)], .03, DIREK, .004, under=True), (.86, -.61, .42), (0, 1.45, -.15))]
ekle("kayik", o)

# Sürüklenmiş kum: iskelenin taşını örten alçak yayla; üstünde dalganın çekilirken bıraktığı kıvrımlar, kabuk ve bir çift çıplak ayak izi.
def yayla(ad, rx, ry, n):
    """Kıyısı parmak parmak çekilmiş; dışı ıslak ve taşın rengine yakın, içi kurumuş ve açık: leke değil, incelerek biten kum."""
    N = 52; hal = []; s_ = RR(0, 50); kat = (ISLAK, NEMLI, KUM); g = []
    def kiyi(a, t): u, v = math.cos(a), math.sin(a); parmak = .30 * max(0, noise.noise(V(u * 5.5, v * 5.5, s_ + 9))) * abs(u) - .20 * max(0, noise.noise(V(u * 8, v * 8, s_ + 3))); return 1 + .34 * noise.noise(V(u * 1.4, v * 1.4, s_)) + (.10 * noise.noise(V(u * 9, v * 9, s_ + t))) + parmak * (1.6 if t > .9 else 1.1)
    for t, z in ((1, -.012), (.80, .018), (.60, .034), (.34, .05)): hal.append([(math.cos(a) * rx * t * kiyi(a, t), math.sin(a) * ry * t * kiyi(a, t), z + .008 * math.sin(a * 5 + t * 9)) for a in [math.tau * k / N for k in range(N)]])
    for m, a, b_ in zip(kat, hal, hal[1:]):
        bm = bmesh.new(); x, y = [[bm.verts.new(c) for c in h] for h in (a, b_)]
        for k in range(N): bm.faces.new((x[k], x[(k + 1) % N], y[(k + 1) % N], y[k]))
        if m is KUM: bm.faces.new(y)
        g.append(make(bm, m, .0, 2, sharp=80))
    for k in range(9): a = RR(0, math.tau); d = RR(1.02, 1.22) * kiyi(a, 1); r = RR(.05, .15); g.append(put(orb(1, NEMLI, 1, .1, scale=(r * 1.7, r * .8, .02)), (math.cos(a) * rx * d, math.sin(a) * ry * d, .004), (0, 0, RR(-.3, .3)))) # Savrulan serpinti
    for k in range(5): y = -ry * .6 + k * ry * .3; w = rx * .7 * math.sqrt(max(.05, 1 - (y / ry) ** 2)); g.append(boru([(V(-w + 2 * w * j / 6, y + .08 * math.sin(j * 1.3 + k), .034 if abs(y) < ry * .5 else .02), .017) for j in range(7)], KUM, 4, .5))
    g += [midye((RR(-rx, rx) * .6, RR(-ry, ry) * .6, .03), RR(.05, .08), (RR(-1, 1), RR(-1, 1), .5)) for k in range(n)] + [put(orb(.09, SEDEF, 1, .02, scale=(1.2, .8, .3)), (rx * .3, -ry * .35, .07))]
    return g
# Altı mektup, sobanın üstünde ipte kurur (QST_022 bitince): Yusuf ilk kez bir şeyi ateşin yanında yakmadan tutuyor.
o = [boru([(V(-1.0, 0, -.05), .04), (V(-.98, 0, 1.75), .032)], DIREK, 5), boru([(V(1.0, 0, -.05), .04), (V(.98, 0, 1.75), .032)], DIREK, 5), ip((-.98, 0, 1.7), (.98, 0, 1.7), .07, .01, 6)]
for k in range(6): x = -.75 + k * .3; o += zarf((x, -.02, 1.5 - .06 * (1 - (x / .98) ** 2)), (math.pi / 2, RR(-.12, .12), 0), .24, k != 3) + [B((.02, .03, .07), GUVERTE, (x, -.01, 1.63 - .06 * (1 - (x / .98) ** 2)), rough=0, bevel=0)]
ekle("mektup_ipi", o)
ekle("kum_0", yayla("kum_0", 2.3, 1.05, 4)); ekle("kum_1", yayla("kum_1", 1.5, .8, 2) + [yosun((-.6, .3, .04), .35, 1.0), ip((-.5, -.5, .07), (.6, -.2, .07), -.0, .02, 6)])

# ================= Şehir: çamaşır ipi (16: 36). Hepsi yana uçmuşken durmuş; ucunda tek çorap. "camasir"ın dönme yeri iptir (z=0).
def corap(x, m): return put(plate([(-.05, 0), (.05, 0), (.055, -.24), (.17, -.3), (.16, -.37), (-.04, -.36), (-.05, -.24)], .03, m, .004, under=True), (x, 0, -.02), (math.pi / 2, 0, 0))
o = [boru([(V(s * 1.45, 0, -.05), .07), (V(s * 1.42, 0, 2.3), .055)], DIREK, 6, rough=.02) for s in (-1, 1)] + [B((.5, .07, .07), DIREK, (s * 1.43, 0, 2.2), rough=.01, bevel=0) for s in (-1, 1)] + [ip((-1.42, 0, 2.14), (1.42, 0, 2.14), .05, .014, 6), tepe(-1.45, 0, .35, .3, .12), tepe(1.45, 0, .35, .3, .12), put(lathe([(.24, 0), (.3, .2), (.28, .22), (.24, .18), (.02, .16)], IP, 11, .01), (.75, -.5, 0)), put(orb(.2, KETEN, 1, .05, scale=(1, 1, .45)), (.75, -.5, .2)), yosun((-1.35, -.08, .05), .6, .6), midye((1.35, -.12, .08), .07)]
ekle("camasir_ip", o)
def gomlek(x, m): return [put(plate([(-.24, 0), (.24, 0), (.48, -.2), (.4, -.33), (.25, -.24), (.27, -.72), (-.27, -.72), (-.25, -.24), (-.4, -.33), (-.48, -.2)], .03, m, .004, .02, under=True), (x, 0, 0), (math.pi / 2, 0, 0))]
o = gomlek(-.82, LACI) + [put(plate([(-.22, 0), (.22, 0), (.24, -.42), (.2, -.95), (.06, -.95), (.0, -.45), (-.06, -.95), (-.2, -.95), (-.24, -.42)], .03, KETEN, .004, .02, under=True), (.1, 0, 0), (math.pi / 2, 0, 0)), put(plate([(-.2, 0), (.2, 0), (.22, -.6), (.07, -.55), (-.08, -.62), (-.21, -.57)], .02, BEZ, 0, .02, under=True), (.72, 0, 0), (math.pi / 2, 0, 0)), corap(1.12, SARI)] + [B((.025, .04, .09), GUVERTE, (x, 0, .01), rough=0, bevel=0) for x in (-1.02, -.64, -.08, .28, .56, .88, 1.12)] + [civi((-.82, -.035, -.2 - k * .14), .018) for k in range(4)]
for p in duz(o): # Rüzgârın durduğu an: uçları -X'e ve öne savrulmuş
    for v in p.data.vertices: d = max(0, -v.co.z); v.co.x -= d * d * .42; v.co.y -= d * (.35 + .1 * math.sin(v.co.x * 5)); v.co.z += d * d * .25
ekle("camasir", o)

# ================= Ocak: emir kâğıdı (38; yazısı üstte, arkası boş), çocuk resimleri (39), altı küçük ağız (QST_022), kurtarılan mektup.
o = [plate([(-.24, -.33), (.24, -.33), (.24, .33), (-.24, .33)], .008, KAGIT, under=True)] + [B((.36 - (k % 3) * .07, .018, .004), MUREKKEP, (-(k % 3) * .035, .2 - k * .065, .011), rough=0, bevel=0) for k in range(6)] + [B((.3, .035, .004), MUREKKEP, (0, .28, .011), rough=0, bevel=0), put(lathe([(.06, 0), (.045, .012)], MUHUR, 9, .003), (.13, -.24, .008))]
ekle("emir", o)
def resim(ad, ici): ekle(ad, [plate([(-.23, -.17), (.23, -.17), (.23, .17), (-.23, .17)], .006, KAGIT, under=True)] + ici + [put(orb(.016, PIRINC, 1, 0), (0, .15, .01))])
ekle("cizim_yer", [plate([(-.23, -.17), (.23, -.17), (.23, .17), (-.23, .17)], .006, KETEN)] + [put(orb(.016, PIRINC, 1, 0), (0, .15, .008))]) # Duvarda resmin açık renkli yeri
C = lambda pts, m, z=.007: put(plate(pts, .004, m), (0, 0, z))
resim("cizim_0", [C([(-.1, -.12), (.06, -.12), (.06, .0), (-.02, .09), (-.1, 0)], BEZ), C([(-.05, -.12), (0, -.12), (0, -.05), (-.05, -.05)], SARI, .011), put(lathe([(.045, 0), (.04, .004)], SARI, 9, 0), (.15, .09, .007)), B((.42, .02, .004), YOSUN, (0, -.13, .009), rough=0, bevel=0)]) # Ev
resim("cizim_1", [C([(-.15, -.05), (.12, -.05), (.07, -.11), (-.1, -.11)], LACI), C([(-.02, -.04), (-.02, .11), (.1, -.02)], KETEN), B((.4, .02, .004), SU, (0, -.13, .009), rough=0, bevel=0), B((.12, .012, .004), LACI, (.12, .11, .009), (0, 0, .3), 0, 0)]) # Kayık, denizi altında
resim("cizim_2", [put(lathe([(.035, 0), (.03, .004)], BEZ, 8, 0), (-.08, .06, .007)), C([(-.12, -.12), (-.04, -.12), (-.06, .03), (-.1, .03)], LACI), put(lathe([(.025, 0), (.02, .004)], BEZ, 8, 0), (.05, .0, .007)), C([(.02, -.12), (.08, -.12), (.06, -.02), (.04, -.02)], SARI), B((.08, .01, .004), MUREKKEP, (-.02, -.04, .012), (0, 0, -.3), 0, 0), put(lathe([(.03, 0), (.025, .004)], SARI, 6, 0), (.13, -.03, .007))]) # Büyük, küçük ve fener
def agiz(kapali):
    o, L = [], []; r_.seed(9)
    for s in (-1, 1): o += [B((.3, .55, 1.12), TUGLA, (s * .56, 0, .55), rough=.02, bevel=.03), B((.36, .62, .1), DEMIR, (s * .56, 0, .05), rough=.006)]
    o += [B((1.5, .62, .3), TUGLA, (0, 0, 1.24), rough=.02, bevel=.03), B((1.6, .7, .08), DEMIR, (0, 0, 1.42), rough=.006), boru([(V(.3, .1, 1.4), .13), (V(.3, .14, 1.95), .12), (V(.3, .5, 2.15), .12)], PAS, 7), put(ring(.14, .03, DEMIR, 8, 4), (.3, .12, 1.6)), B((.84, .3, 1.05), OYUK, (0, .16, .55), rough=0, bevel=0), B((.44, .02, .13), PIRINC, (0, -.325, 1.25), rough=.002)] + [B((.05, .008, .06), MUREKKEP, (-.13 + k * .085, -.34, 1.25), rough=0, bevel=0) for k in range(4)]
    o += [tepe(-.15, -.55, .62, .28, .07, KUL), tepe(.4, -.4, .3, .2, .06, KUL)]
    kap = [put(plate([(0, 0), (.8, 0), (.8, .72), (.6, .9), (.2, .9), (0, .72)], .06, DEMIR, .01, .003, under=True), (0, 0, 0), (math.pi / 2, 0, 0)), B((.7, .02, .06), PAS, (.4, -.075, .2), rough=0, bevel=0), B((.7, .02, .06), PAS, (.4, -.075, .68), rough=0, bevel=0), put(ring(.07, .018, PIRINC, 8, 4), (.68, -.1, .45), (math.pi / 2, 0, 0))]
    o += turn(kap, (-.4, -.2, .1), (0, 0, 0 if kapali else -2.1))
    if kapali: L += [B((.5, .02, .025), KOZ, (0, -.262, .115), rough=0, bevel=0), B((.02, .02, .4), KOZ, (.405, -.25, .5), rough=0, bevel=0)]; o.append(zarf((-.1, -.62, .07), (.1, 0, .5), .28, False))
    else:
        o += [boru([(V(x, -.12, .12), .022), (V(x, -.12, .52), .02)], DEMIR, 4) for x in (-.28, -.1, .1, .28)] + zarf((-.16, -.1, .3), (1.2, .1, .15), .3) + zarf((.17, -.16, .2), (1.0, -.2, -.3), .26)
        L += [put(orb(RR(.07, .1), KOZ if k % 3 else SICAK, 1, 0, scale=(1.3, .8, .7)), (-.28 + (k % 5) * .14, .0, .14 + (k // 5) * .08)) for k in range(9)] + [put(orb(s, m, 1, 0, scale=(.6, .4, 1.9)), (x, .02, .42)) for x, s, m in ((-.2, .13, KOZ), (.0, .19, SICAK), (.2, .14, KOZ))]
    return o, L
ekle("agiz_acik", *agiz(False)); ekle("agiz_kapali", *agiz(True))

# ================= Kule: regülatörün sarkacına sıkıştırılan zarf (QST_023), sökülmüş zilin yeri (42, SIGN_14), numara fişi (41).
o = zarf((0, 0, 0), (math.pi / 2 - .1, .5, 0), .42) + [put(plate([(-.2, 0), (.2, 0), (.03, .16), (-.03, .16)], .02, KAGIT, under=True), (.03, -.02, .02), (math.pi / 2 - .3, .5, .1)), ip((-.14, -.03, .1), (.16, -.03, -.14), 0, .012, 2, BEZ), ip((-.14, -.03, .1), (-.2, -.1, -.3), .02, .01, 3, BEZ)]
ekle("takoz", o)
o = [B((1.0, .5, .16), DIREK, (0, 0, .07), rough=.012), B((.86, .16, 1.75), GUVERTE, (0, .02, 1.0), (0, .008, 0), .014, .02), B((.98, .22, .12), DIREK, (0, .01, 1.92), rough=.01), B((.5, .03, .62), PIRINC, (0, -.075, 1.25), rough=.003, bevel=.01), put(lathe([(.16, 0), (.15, .012)], BAKIR, 14, .002), (0, -.09, 1.27), (math.pi / 2, 0, 0)), put(lathe([(.075, 0), (.06, .014)], PARLAK, 12, 0), (0, -.102, 1.27), (math.pi / 2, 0, 0))]
o += [put(orb(.016, DEMIR, 1, 0), (x, -.1, 1.27 + z)) for x, z in ((-.11, .11), (.11, .11), (-.11, -.11), (.11, -.11))] + [ip((.03, -.09, 1.42), (.12, -.17, 1.62), -.03, .01, 3, BEZ), ip((-.03, -.09, 1.42), (-.1, -.2, 1.55), -.02, .01, 3, LACI), B((.4, .02, .12), KAGIT, (0, -.09, .84), (0, -.02, 0), .001, 0)] + [B((.28 - k * .08, .006, .016), MUREKKEP, (-k * .03, -.103, .865 - k * .035), (0, -.02, 0), 0, 0) for k in range(2)] + [B((.7, .5, .05), BEZ, (0, -.5, .02), (0, 0, .05), .008), put(lathe([(.07, 0), (.06, .1), (.09, .16)], PAS, 8, .004), (.42, -.22, .15))]
ekle("zil_yeri", o)
ekle("fis", iki((0, 0, 0), 1.35, (0, 0, 0)))

for ad, x in parca.items(): x.name = x.data.name = ad
say = {a: sum(len(p.vertices) - 2 for p in x.data.polygons) + (sum(len(p.vertices) - 2 for p in isik[a].data.polygons) if isik[a] else 0) for a, x in parca.items()}; print("üçgen:", sum(say.values()), say)
# Atlasta küçük eşya büyük yer tutsun: pişerken büyür, sonra iner. Işık ve AO kendi içinde kalsın diye parçalar ayrı durur.
for n, x in enumerate(parca.values()): x.location = (n * 14, 0, 0)
BUY = {"can": 1.4, "emir": 1.7, "fis": 1.5, "cizim_0": 1.6, "cizim_1": 1.6, "cizim_2": 1.6, "takoz": 1.3, "zil_yeri": 1.4, "elif_kose": 1.4, "gemi": .72, "kayik": .85, "can_askisi": .85, "camasir_ip": .8, "kum_0": .7, "kum_1": .8, "gelgit_olcegi": .85}
uygun = list(parca.values())
def pis(objects, name, size, samples):
    """sanat.bake gibi; ama parça başına doku payı ayrı (BUY)."""
    sc = bpy.context.scene
    for o in sc.objects: o.select_set(o in objects)
    bpy.context.view_layer.objects.active = objects[0]
    for o in objects:
        if not o.data.uv_layers: o.data.uv_layers.new(name="UVMap")
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=0.0); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
    for o in objects:
        k = BUY.get(o.name, 1.0)
        for l in o.data.uv_layers.active.data: l.uv = l.uv * k
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(margin=2.0 / size, rotate=True); bpy.ops.object.mode_set(mode='OBJECT')
    sc.render.engine = 'CYCLES'; sc.cycles.use_denoising = False; sc.render.bake.margin = 4
    for kind, tur in (("renk", 'EMIT'), ("kabartma", 'NORMAL')):
        img = bpy.data.images.new(f"{name}_{kind}", size, size, alpha=False)
        if kind == "kabartma": img.colorspace_settings.name = 'Non-Color'
        import sanat
        for m in sanat._mats.values():
            nt = m.node_tree; t = nt.nodes.get("hedef") or nt.nodes.new("ShaderNodeTexImage"); t.name = "hedef"; t.image = img; nt.nodes.active = t; nt.links.new(nt.nodes[m[kind]].outputs[0], nt.nodes[m["cikis"]].inputs[0])
        sc.cycles.samples = samples if kind == "renk" else 4; bpy.ops.object.bake(type=tur); img.filepath_raw = str(ROOT / f"assets/textures/{name}_{kind}.{'jpg' if kind == 'renk' else 'png'}"); img.file_format = 'JPEG' if kind == "renk" else 'PNG'; sc.render.image_settings.quality = 90; img.save()
    plain = bpy.data.materials.new("boya")
    for o in objects: o.data.materials.clear(); o.data.materials.append(plain)
pis(uygun, "gelgit", 512 if FAST else 1024, 6 if FAST else 24)
for x in parca.values(): x.location = (0, 0, 0)
for ad in list(parca):
    if isik[ad]: parca[ad] = join([parca[ad], isik[ad]], ad)
export(list(parca.values()), "assets/models/MDL_105.glb", 40000)
