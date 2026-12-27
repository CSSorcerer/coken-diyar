"""MDL_070 Mantar Ormanı takımı: üstüne dev mantarların büyüdüğü kurye kasabası "Son Posta". Tek atlas (orman_renk, orman_kabartma).
Kim bozdu: hiçbir zaman dağıtılmayan mektuplar. Mantar onlarla beslenir; mavi ışık gömülü mektubun, kehribar ışık yaşayan birinin yeridir (GDD 15).
Yardımcılar MDL_030'un baş ve pişirme bölümünden okunur (tek kaynak orada); boyalar orman.py'de."""
import sys, pathlib
HERE = pathlib.Path(__file__).parent
sys.path.insert(0, str(HERE))
_src = (HERE / "MDL_030.py").read_text()
exec(compile(_src.split("# ================= Zemin:")[0], "MDL_030.py", "exec"))
from orman import *
_base = set(sanat._mats); oyma_ekle(OYMA); B = boyalar(crypt); globals().update(B)
for k in _base: sanat._mats.pop(k) # Zindanın boyaları bu atlasa girmez
CARD, CORD, BONE, WOOD, IRON, RUST, STONE, SOIL = KOLI, IP, KEMIK, TAHTA, DEMIR, PAS, TAS, TOPRAK
FINE.clear(); FINE.update({B[k].name: INCE.get(B[k].name, 1.0) for k in B}); FINE["orman_etek"] = .4
LAMBA = light("alev", "ffb04a")
random.seed(70); noise.seed_set(70)
P2 = math.pi / 2
UST = {} # Işığın saçıldığı yerler: ad -> [(nokta, yarıçap, renk, güç)]

# ================= Küçük yardımcılar
_shared, _block = shared, block
def block(size, mat, rough=.03, cuts=2, bevel=.03, freq=2.5, taper=0.0):
    """İnce işte pah üçgeni yok: aşınmış kenarı boya verir."""
    return _block(size, mat, rough, cuts, bevel if bevel > .021 else 0, freq, taper)
def shared(key, count, build):
    """Küçük eşler: köşe niteliği farklı olabildiği için kopya yeniden kurulur."""
    return _shared(key, count, build)
def mek(p, turn=0.0, s=1.0, rx=0.0, ry=0.0, iki=False):
    """Zarf: hafif bükük kâğıt. iki: arkası da görünür."""
    def yap(f):
        bm = bmesh.new(); vs = [[bm.verts.new((x, y, .012 * (1 - abs(x) * 12) + (.01 if (x > 0) == (y > 0) else 0) - .006 * f)) for x in (-.13, 0, .13)] for y in (-.085, .085)]
        for k in range(2): bm.faces.new((vs[0][k], vs[0][k + 1], vs[1][k + 1], vs[1][k]))
        if f: bmesh.ops.reverse_faces(bm, faces=bm.faces)
        return carve(kabuk(bm, KAGIT, 60), ZARF, (0, 0, 0), (.27, 0, 0), (0, .18, 0), (0, 0, -1 if f else 1))
    o = _shared("zarf", 5, lambda: [yap(False)]) + (_shared("zarf_arka", 2, lambda: [yap(True)]) if iki else [])
    return move(move(o, (0, 0, 0), (rx, ry, 0)), p, (0, 0, turn), s)
def basi(p, r, mat, h=.8, tilt=(0, 0), sides=8, tur=4, **k):
    """Paylaşılan küçük şapka; çok küçüğü az üçgenli."""
    if r < .125: k = {"halka": (.6,), "alt": (), **k}; sides = min(sides, 7)
    o = _shared(f"kap{mat.name}{h}{sides}{sorted(k)}", tur, lambda: [kap(.2, .2 * h, mat, sides, .08, **{"halka": (.88, .5), **k})])[0]
    put(o, rot=(0, 0, R(0, 6))); return put(o, p, (tilt[0], tilt[1], 0), r / .2)
def mantar(p, h, r, mat, sap=None, lean=(0, 0), kh=.8, sides=8, ks=5, halka=False, **k):
    """Sap ile şapka. lean: tepenin yana kayması (m)."""
    p = V(p); t = p + V((lean[0], lean[1], h)); m = p.lerp(t, .5) + V((-lean[0] * .25, -lean[1] * .25, 0)); w = r * R(.2, .27)
    o = [tube([(p - V((0, 0, .04)), w * 1.5)] + [(p.lerp(m, .35), w)] * (r > .1) + [(m, w * .85), (t, w * .7)], sap or SAP, ks if r > .1 else min(ks, 4))]
    a = (-lean[1] / max(h, .1) * 1.1 + R(-.08, .08), lean[0] / max(h, .1) * 1.1 + R(-.08, .08)); o.append(basi(t - V((0, 0, r * kh * .22)), r, mat, kh, a, sides, **k))
    if halka: o.append(put(basi((0, 0, 0), w * 2.1, SOLUK, .35, (0, 0), 7, 2), p.lerp(t, .62)))
    return o
def rafli(p, yon, r, mat=None, egim=0.0, sides=5):
    """Raf mantarı, 'yon' açısına doğru çıkar."""
    m = mat or PASLI; o = _shared(f"raf{m.name}{sides}", 4, lambda: [raf(.2, m, sides)])[0]; return put(put(o, rot=(egim, 0, 0)), p, (0, 0, yon + P2), r / .2)
def kok(pts, r, sides=5, uc=.25, mat=None, ara=(0, .5)):
    """Yumuşak kıvrılan kök: noktalar arasını böler, ucu incelir."""
    pts = [V(p) for p in pts]; out = []; n = len(pts) - 1; sides = min(sides, 4) if r < .056 else sides
    for i in range(n):
        a, b, c, d = pts[max(i - 1, 0)], pts[i], pts[i + 1], pts[min(i + 2, n)]
        for t in ara: out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    out.append(pts[-1]); m = len(out) - 1
    return tube([(p, r * (1 - (1 - uc) * (k / m) ** 1.3) * R(.88, 1.14)) for k, p in enumerate(out)], mat or KOK, sides)
def iplik(a, b, sark=0.0, r=.006, n=3): # Işıklı iplik ya da ip
    a, b = V(a), V(b); return [(a.lerp(b, k / n) - V((0, 0, sark * 4 * (k / n) * (1 - k / n))), r) for k in range(n + 1)]
def damla(p, r, mat=None): return put(_shared("damla" + (mat or NUR).name, 2, lambda: [orb(.05, mat or NUR, 1, .004)])[0], p, (0, 0, R(0, 6)), r / .05)
def kesek(p, r, s=(1.2, 1, .55)): return put(_shared("topak", 6, lambda: [orb(.2, TOPRAK, 1, .06, 7)])[0], p, (R(-.3, .3), R(-.3, .3), R(0, 6)), [r / .2 * q for q in s])
def cakil(p, r): return pebble(p, r, TAS)
def tahta(a, b, w, t, mat=None, rough=.008, roll=0.0):
    """a'dan b'ye tahta."""
    a, b = V(a), V(b); d = b - a; q = d.to_track_quat('X', 'Z').to_euler(); return put(put(block((d.length, w, t), mat or TAHTA, rough, 0, .01), rot=(roll, 0, 0)), (a + b) / 2, q)
def uzun_kemik(p, a, length=.44, r=.024, lift=0.0):
    d = V((math.cos(a), math.sin(a), lift)).normalized() * length / 2; p = V(p); return [tube([(p - d * 1.04, r * .8), (p - d * .95, r * 1.7), (p - d * .8, r), (p + d * .8, r), (p + d * .95, r * 1.7), (p + d * 1.04, r * .8)], KEMIK, 5)]
def egrelti(p, n, boy, yay=.5, mat=None):
    """Eğrelti: orta damarı bükülen, iki yanı dişli yaprak şeritleri."""
    o = []; faz = R(0, 6)
    for k in range(n):
        a = faz + math.tau * k / n + R(-.25, .25); l = boy * R(.75, 1.1); bm = bmesh.new(); c, s = math.cos(a), math.sin(a); seg = 6; mid = []
        at = lambda t: V((c * l * t * (.55 + .45 * t), s * l * t * (.55 + .45 * t), l * (yay * 2.6 * t * (1 - t * .78)))) + V((0, 0, .02))
        for i in range(seg + 1):
            t = i / seg; mid.append(bm.verts.new(at(t)))
        for i in range(1, seg):
            t = i / seg; w = l * .26 * math.sin(math.pi * min(1, t * .85 + .12)); q = at(t + .13)
            for sd in (-1, 1):
                tip = bm.verts.new(q + V((-s * w * sd, c * w * sd, -w * .25))); f = (mid[i - 1], mid[i], tip) if sd > 0 else (mid[i], mid[i - 1], tip); bm.faces.new(f if i > 1 else f)
                tip2 = bm.verts.new(at(t + .02) + V((-s * w * .8 * sd, c * w * .8 * sd, -w * .2))); bm.faces.new((mid[i - 1], tip, tip2) if sd > 0 else (mid[i - 1], tip2, tip))
        bm.normal_update()
        for f in bm.faces:
            if f.normal.z < 0: f.normal_flip()
        o.append(kabuk(bm, mat or OT, 85))
    return o
def isit(objs, *isik):
    for c, r, h, g in isik: nur(objs, c, r, h, g)
    return objs
def ekle(name, *objs, isik=()):
    o = [x for y in objs for x in (y if isinstance(y, (list, tuple)) else [y])]; isit(o, *isik); add(name, *o)

# ================= Zemin: köşeler ve kıyılar 4x4 desende ortak; toprak komşusuna dikişsiz geçer.
jit = {(x, y): (R(-.26, .26), R(-.26, .26)) for x in range(4) for y in range(4)}
kiyi = {(x, y, d, k): V((R(-.1, .1), R(-.1, .1))) for x in range(4) for y in range(4) for d in "xy" for k in (1, 2, 3)}
def corner(cx, cz, vx, vz):
    jx, jz = jit[((vx + cx) % 4, (vz + cz) % 4)]; return V((-1 + 2 * cx + jx, 1 - 2 * cz - jz))
ETEK = isikli(crypt("orman_etek", "07060c", "17131f", "2c2534", scale=1.8, bump=.8, edge=.2, moss=.1, moss_color="1f4a3c"))
class Karo:
    N = 4
    def __init__(s, n):
        s.n, s.vx, s.vz = n, n % 4, n // 4; vx, vz, N = s.vx, s.vz, s.N; q = {(a, b): corner(a, b, vx, vz) for a in (0, 1) for b in (0, 1)}
        def side(a, b, key): return [a.lerp(b, k / N) + (kiyi[(*key, k)] if 0 < k < N else V((0, 0))) for k in range(N + 1)]
        ust, alt = side(q[0, 0], q[1, 0], (vx, vz, "x")), side(q[0, 1], q[1, 1], (vx, (vz + 1) % 4, "x")); sol, sag = side(q[0, 0], q[0, 1], (vx, vz, "y")), side(q[1, 0], q[1, 1], ((vx + 1) % 4, vz, "y"))
        def pt(u, v): # Coons yaması; u sağa, v aşağı (kameraya)
            f = lambda L, t: L[min(N - 1, int(t * N))].lerp(L[min(N - 1, int(t * N)) + 1], t * N - min(N - 1, int(t * N)))
            return f(ust, u) * (1 - v) + f(alt, u) * v + f(sol, v) * (1 - u) + f(sag, v) * u - (q[0, 0] * (1 - u) * (1 - v) + q[1, 0] * u * (1 - v) + q[0, 1] * (1 - u) * v + q[1, 1] * u * v)
        s.pt = pt; s.objs = []; s.tum = []; s.off = R(0, 90)
    def __call__(s, u, v, z=0.0): p = s.pt(u, v); return V((p.x, p.y, z))
    def z(s, u, v): # Tümsek; kıyıda sıfır
        e = min(u, 1 - u, v, 1 - v); return min(1, e * 4) * (.035 * noise.noise(V((u * 2.6, v * 2.6, s.off))) - .02 + sum(h * math.exp(-((u - a) ** 2 + (v - b) ** 2) / w) for a, b, h, w in s.tum))
    def ust(s, u, v, z=0.0): p = s.pt(u, v); return V((p.x, p.y, s.z(u, v) + z))
    def koy(s, *o):
        for x in o: s.objs += list(x) if isinstance(x, (list, tuple)) else [x]
    def bitir(s, *isik):
        N = s.N; bm = bmesh.new(); g = [[bm.verts.new(s.ust(i / N, j / N)) for i in range(N + 1)] for j in range(N + 1)]
        for j in range(N):
            for i in range(N):
                a, b, c, d = g[j][i], g[j + 1][i], g[j + 1][i + 1], g[j][i + 1]
                if (i + j) % 2: bm.faces.new((a, b, c)); bm.faces.new((a, c, d))
                else: bm.faces.new((a, b, d)); bm.faces.new((b, c, d))
        yer = [(s.vx * 2 + 1 + v.co.x, 8 - (s.vz * 2 + 1) + v.co.y, 0) for v in bm.verts]; top = yer_ver(kabuk(bm, YER, 80), yer); unfold(top, lambda ids: [(top.data.vertices[i].co.x, top.data.vertices[i].co.y) for i in ids])
        ring = [(i / N, 0) for i in range(N)] + [(1, j / N) for j in range(N)] + [(1 - i / N, 1) for i in range(N)] + [(0, 1 - j / N) for j in range(N)]; c = s(.5, .5); bm = bmesh.new(); rows = []
        for z, pull in ((0, 0), (-.22, .05), (-.75, .26)): rows.append([bm.verts.new(s(*q).lerp(c, pull + (R(-.03, .05) if pull else 0)) + V((0, 0, z + (R(-.12, .1) if pull > .1 else 0)))) for q in ring])
        m = len(ring)
        for a, b in zip(rows, rows[1:]):
            for k in range(m): bm.faces.new((a[k], a[(k + 1) % m], b[(k + 1) % m], b[k]))
        bm.normal_update()
        if bm.faces[:][0].normal.dot(bm.faces[:][0].calc_center_median() - c) < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
        et = grid(kabuk(bm, ETEK, 70), m, 8.0, [0, .23, .8], False); o = [top, et] + s.objs
        for a in isik: nur(o, *a)
        add(f"zemin_{s.n}", *o)
    def tas(s, *uv, z=.02, cell=None, gap=.02, thick=.14, tilt=.05, chip=.35):
        """Eski yolun taşı."""
        poly = [tuple(s.pt(*q)) for q in uv]; f = flag(poly, TAS, thick, gap, .5, chip); c = sum((V(p) for p in poly), V((0, 0))) / len(poly)
        if cell is not None: ex = (V(poly[1]) - V(poly[0])); ey = V(poly[0]) - V(poly[-1]); carve(f, cell, (*c, 0), (*ex, 0), (*ey, 0), (0, 0, 1))
        t = (R(-tilt, tilt), R(-tilt, tilt))
        for v in f.data.vertices: v.co.z += z + (v.co.x - c.x) * t[0] + (v.co.y - c.y) * t[1]
        s.koy(f)
    def kok(s, *uv, r=.05, sides=5, uc=.3): s.koy(kok([s.ust(u, v, z) for u, v, z in uv], r, sides if r > .06 else 4, uc))
    def su(s, u, v, r, rx=1.0, ry=.8, sides=13): p = s(u, v); s.koy(put(leke_(r, SU, sides, rx, ry, .012), (p.x, p.y, max(-.005, s.z(u, v)) + .004)))
    def cay(s, u, v, n, r, mat=None, yay=.12): # Küçük mantar kümesi
        for _ in range(n): a, b = u + R(-yay, yay), v + R(-yay, yay); s.koy(mantar(s.ust(a, b), R(.06, .15) * r / .06, r * R(.7, 1.25), mat or MAVIS, lean=(R(-.03, .03), R(-.03, .03)), ks=3, sides=6))
    def cakil(s, n, u0=.05, v0=.05, u1=.95, v1=.95): s.koy([cakil(s.ust(*(q := (R(u0, u1), R(v0, v1))), .012), R(.035, .07)) for _ in range(max(1, n - 2))])

def zeminler():
    k = Karo(0) # Yolu kesen ana kök; altına bir mektup sıkışmış, kök onun çevresinde kalınlaşmış.
    k.kok((-.0, .30, -.05), (.25, .36, .02), (.5, .5, .03), (.72, .52, .01), (.98, .66, -.06), r=.085, sides=6, uc=.6); k.kok((.45, .48, .01), (.4, .7, .02), (.52, .93, -.06), r=.05); k.kok((.62, .52, .02), (.75, .3, .015), (.7, .06, -.05), r=.045)
    k.koy(mek(k(.56, .6, .05), .5, .9, .35)); k.cakil(5); k.bitir((k(.56, .6, .02), .5, MAVI, .5))
    k = Karo(1) # Son Posta'nın ana yolu: taşlar oynamış ama lonca yazısı hâlâ okunur.
    k.tas((.05, .5), (.42, .55), (.4, .95), (.06, .9)); k.tas((.45, .5), (.93, .45), (.95, .92), (.44, .96), cell=TABLET); k.tas((.1, .07), (.62, .1), (.6, .44), (.08, .46), cell=OK); k.tas((.66, .08), (.95, .1), (.94, .4), (.64, .43), z=.025, tilt=.04); k.cakil(5); k.bitir()
    k = Karo(2) # Su birikintisi: dibinde ıslanmış bir mektup ışır.
    k.tum = [(.5, .52, -.05, .06)]; k.su(.5, .54, .62, 1.1, .8, 15); k.koy(mek(k(.42, .56, .012), .7, .85)); k.cay(.86, .22, 3, .05); k.cakil(7); k.bitir((k(.42, .56), .5, MAVI, .9), (k(.86, .22), .45, MAVI, .6))
    k = Karo(3) # Ağın düğümü: iplikler bir yazı destesine toplanır.
    d = k.ust(.5, .5)
    for a in (.2, 1.3, 2.2, 3.4, 4.3, 5.4): l = R(.45, .72); k.koy(tube([(d + V((math.cos(a) * l * t, math.sin(a) * l * t * .9 + .06 * math.sin(t * 5 + a), .012 - .02 * t)), .016 * (1 - t * .8)) for t in (0, .35, .7, 1)], NUR, 3))
    k.koy(mek(d + V((-.05, .02, .03)), .3, 1), mek(d + V((.06, -.04, .05)), -.7, .9, .1)); k.cay(.44, .36, 3, .05, yay=.05); k.bitir((d, .85, MAVI, 1.1))
    k = Karo(4) # Yaprak altından çıkan düğmeler: bir ayak izinin içinde büyümüşler.
    k.tum = [(.42, .55, -.05, .012), (.62, .3, -.05, .012)]; k.cay(.42, .55, 4, .055, yay=.07); k.cay(.62, .3, 3, .045, yay=.05); k.kok((.05, .9, -.03), (.35, .8, .01), (.7, .86, .01), (.95, .74, -.05), r=.04); k.cakil(4); k.bitir((k(.42, .55), .55, MAVI, .8), (k(.62, .3), .4, MAVI, .6))
    k = Karo(7) # Yolun oluklu taşları: posta arabası yıllarca buradan geçmiş.
    k.tas((.05, .05), (.48, .07), (.46, .5), (.04, .47)); k.tas((.52, .06), (.95, .05), (.95, .4), (.5, .42), cell=BAND); k.tas((.05, .52), (.36, .54), (.38, .95), (.06, .94), z=.015, tilt=.03); k.tas((.52, .48), (.94, .46), (.93, .93), (.6, .95), (.42, .7)); k.cakil(4); k.cay(.4, .5, 2, .04, yay=.03); k.bitir()
    k = Karo(6) # Kökler bir kapı levhasını toprağın altına çekiyor.
    pl = carve(put(block((.42, .3, .03), PAS, .006, 0, .008), (0, 0, 0)), KAPI_NO, (0, 0, .015), (.42, 0, 0), (0, .3, 0), (0, 0, 1)); q = k.ust(.5, .5, .04); k.koy(put(pl, q, (.12, .1, .4)))
    k.kok((.02, .5, -.05), (.3, .4, .03), (.5, .52, .09), (.72, .46, .02), (.98, .56, -.06), r=.055, uc=.5); k.kok((.36, .02, -.05), (.44, .3, .03), (.4, .6, .06), (.5, .95, -.05), r=.045); k.kok((.8, .05, -.05), (.66, .35, .03), (.62, .62, .05), (.85, .92, -.05), r=.05); k.cakil(4); k.bitir()
    k = Karo(5) # Koşan birinin düşürdüğü zarflar; üstlerine basılmış.
    for u, v, t in ((.34, .4, .4), (.55, .52, -.5)): k.koy(mek(k.ust(u, v, .02), t, R(.85, 1.05), R(-.1, .1), R(-.1, .1)))
    k.cay(.6, .44, 2, .045, yay=.04); k.kok((.72, .02, -.04), (.8, .3, .01), (.93, .55, -.04), r=.035); k.cakil(5); k.bitir((k(.52, .5), .6, MAVI, .5))
    k = Karo(8) # Yarı batmış taşlar: biri dikilmiş, altından ağ ışığı sızar.
    k.tas((.08, .1), (.5, .08), (.52, .5), (.1, .48), z=.03, tilt=.02); k.tas((.55, .55), (.95, .5), (.92, .93), (.52, .92), z=.05, tilt=.0, cell=SEAL)
    k.objs[-1] = put(k.objs[-1], (0, 0, .02), (0, .0, 0)); k.kok((.98, .2, -.05), (.7, .3, .02), (.54, .5, .05), (.3, .62, .02), (.04, .82, -.05), r=.055); k.cakil(5); k.bitir((k(.54, .5), .7, MAVI, .7))
    k = Karo(9) # Büyük birikinti, ortasında devrilmiş yol taşı ada olmuş.
    k.tum = [(.45, .5, -.05, .08)]; k.su(.46, .5, .78, 1.05, .82, 16); k.tas((.42, .4), (.66, .36), (.68, .6), (.46, .62), z=.05, tilt=.1); k.cay(.56, .5, 3, .045, yay=.05); k.cakil(6); k.bitir((k(.56, .5, .1), .6, MAVI, .7))
    k = Karo(10) # Peri halkası: ortası çıplak, çünkü altında bir mektup sandığı çürümüş.
    for n in range(8):
        if n == 5: continue
        a = math.tau * n / 8; u, v = .5 + math.cos(a) * .29, .5 + math.sin(a) * .29; k.koy(mantar(k.ust(u, v), R(.08, .15), R(.045, .075), MAVIS if n % 3 else SOLUK, ks=3, sides=6))
    k.bitir((k(.5, .5), .75, MAVI, .75))
    k = Karo(11) # Çürüyen yaprak ve kemirilmiş kozalak; yanda yenmiş bir şapka.
    k.koy([kesek(k.ust(R(.15, .85), R(.15, .85), .0), R(.05, .09)) for _ in range(3)], put(kap(.13, .07, BENEKLI, 8, .1, isirik=1.0, halka=(.7,), alt=()), k.ust(.34, .4, .03), (.5, .1, 0))); k.kok((.98, .1, -.05), (.75, .25, .015), (.6, .12, .01), (.45, .02, -.05), r=.035); k.cakil(7); k.bitir()
    k = Karo(14) # Lonca meydanının mühür taşı: kırığından ışık büyür.
    k.tas((.12, .12), (.88, .1), (.9, .46), (.5, .55), (.12, .44), cell=SEAL, chip=.1); k.tas((.12, .5), (.48, .6), (.46, .9), (.14, .88), z=.03, tilt=.03); k.tas((.55, .6), (.9, .52), (.88, .9), (.54, .9), z=.03, tilt=.05); k.cay(.5, .57, 4, .045, yay=.05); k.cakil(3); k.bitir((k(.5, .57), .65, MAVI, .9))
    k = Karo(13) # Yosun yastığı ve eğrelti sürgünü
    k.tum = [(.35, .4, .05, .04), (.7, .68, .04, .03)]; k.koy(egrelti(k.ust(.35, .4), 5, .3, .5), egrelti(k.ust(.72, .7), 4, .2, .5)); k.cakil(5); k.kok((.02, .85, -.05), (.3, .78, .01), (.5, .9, .01), (.6, .99, -.04), r=.035); k.bitir()
    k = Karo(12) # Kökün yumruğu: üç parmağı bir koliyi tutmuş, bırakmıyor.
    q = k.ust(.5, .52); k.koy(parcel_box(q + V((0, 0, -.06)), .5, (.34, .26, .2), LABEL)); k.kok((.05, .2, -.05), (.3, .34, .05), (.44, .44, .17), (.52, .56, .18), (.58, .7, .02), r=.05); k.kok((.95, .3, -.05), (.72, .4, .06), (.58, .46, .17), (.44, .58, .15), (.4, .72, .0), r=.045); k.kok((.5, .98, -.05), (.52, .8, .06), (.5, .62, .17), (.54, .46, .15), r=.045); k.cakil(4); k.bitir((q, .6, MAVI, .7))
    k = Karo(15) # Yolun bittiği yer: tek taş, ok işareti ormanın içini gösterir.
    k.tas((.28, .3), (.74, .26), (.76, .66), (.3, .7), cell=OK, z=.02, chip=.15); k.cakil(9); k.su(.82, .84, .24, 1.1, .8, 10); k.kok((.02, .1, -.05), (.2, .24, .02), (.16, .55, .02), (.03, .8, -.05), r=.045); k.bitir()
zeminler()

# ================= Kök ve mantar seti: karo dolu; kıyısı hep 1.15 m, komşusuna oturur.
def yuz(si): n, t = SIDES[si]; return lambda x, z, d=1.0: V((n[0] * d + t[0] * x, n[1] * d + t[1] * x, z))
SIDES = [((0, -1), (1, 0)), ((1, 0), (0, 1)), ((0, 1), (-1, 0)), ((-1, 0), (0, -1))]
def govde(tepe, oyuk=None):
    """tepe(x, y): omuzdan yukarı yükseklik. Dibi karoyu doldurur, omzu içeri çekilir: yan yana gelen setler tümsek sırası gibi görünür."""
    o = []; f = R(0, 60); N = 5; Z = (-.1, .22, .55, .84, 1.02); IC = (0, .02, .05, .12, .27)
    def yan(si, x, i, zi):
        e = min(1, (1 - abs(x)) * 3); kose = max(0, abs(x) - .5) * 2; ic = IC[zi]; d = 1 - ic - e * .09 * (noise.noise(V((x * 1.7, Z[zi] * 2.2, f + si * 9))) + .5) - kose * ic * .35
        if oyuk and si == 0 and abs(x) < .6 and zi in (1, 2, 3): d = min(d, oyuk)
        return yuz(si)(x * (1 - ic * (1 + kose * .35)) if abs(x) > .99 else x * (1 - ic * .9), Z[zi] + (.05 * noise.noise(V((x * 2, si * 5, f))) if 0 < zi else 0) - kose * .1 * (zi / 4) ** 2, d)
    omuz = []
    for si in range(4):
        bm = bmesh.new(); g = [[bm.verts.new(yan(si, -1 + 2 * i / N, i, zi)) for i in range(N + 1)] for zi in range(5)]
        for row in g: # Köşe iki yanda aynı noktada
            for i, s_, x in ((0, (si - 1) % 4, 1), (N, (si + 1) % 4, -1)): zi = g.index(row); row[i].co = (yan(si, -1 if i == 0 else 1, i, zi) + yan(s_, x, 0, zi)) / 2
        omuz += [v.co.copy() for v in g[-1][:-1]]
        for a, b in zip(g, g[1:]):
            for i in range(N): bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
        o.append(kabuk(bm, TOPRAK, 80))
    bm = bmesh.new(); m = len(omuz); rings = [[bm.verts.new(p) for p in omuz]]
    for t in (.62, .28): rings.append([bm.verts.new(V((p.x * t, p.y * t, 1.02 + .12 * (1 - t) + max(0, tepe(p.x * t, p.y * t)) + .09 * noise.noise(V((p.x * 2 * t, p.y * 2 * t, f)))))) for p in (omuz if t > .5 else omuz[::2])])
    c = bm.verts.new((0, 0, 1.16 + max(0, tepe(0, 0)))); A, B_, C = rings
    for k in range(m): bm.faces.new((A[k], A[(k + 1) % m], B_[(k + 1) % m], B_[k]))
    for k in range(m // 2): n = (k + 1) % (m // 2); bm.faces.new((B_[2 * k], B_[2 * k + 1], C[k])); bm.faces.new((B_[2 * k + 1], B_[(2 * k + 2) % m], C[n], C[k])); bm.faces.new((C[k], C[n], c))
    o.append(kabuk(bm, YOSUN_UST, 80)); return o
YOSUN_UST = isikli(crypt("o_yosun_ust", "09100f", "20302a", "4c6050", scale=2.4, bump=1.0, edge=.4, moss=.45, moss_color="2f6b50")); FINE[YOSUN_UST.name] = .8
def sarkan(si, x, boy, r=.05, dal=True): # Üstten sarkan kök
    P = yuz(si); o = [kok([P(x * .8, 1.16, .45), P(x * .85 + R(-.04, .04), 1.06, .72), P(x * .9 + R(-.06, .06), .84, .89), P(x + R(-.1, .1), .5, .955), P(x + R(-.2, .2), max(.05, 1.1 - boy), .955)], r, 5, .35, None, (0,) if si else (0, .5))]
    if dal: o.append(kok([P(x * .9, .88, .86), P(x + .16 * R(.6, 1.3), .62, .93), P(x + .25 * R(.6, 1.3), .4, .95)], r * .55, 4, .3, None, (0,)))
    return o
def yanraf(si, x, z, r, mat=None): P = yuz(si); n = SIDES[si][0]; return rafli(P(x, z, min(.97, 1.0 - r * .6 - max(0, z - .5) * .25)), math.atan2(n[1], n[0]), r, mat)
hump = lambda *b: (lambda x, y: sum(h * math.exp(-((x - a) ** 2 + (y - c) ** 2) / w) for a, c, h, w in b))
def duvarlar():
    # 0: kök perdesi; raflar basamak gibi tırmanır, sonuncusunda bir kuş yuvası gibi örülmüş mektuplar.
    o = govde(hump((-.3, .2, .42, .3), (.5, -.3, .25, .2)))
    for si, xs in ((0, (-.75, -.3, .2, .72)), (1, (-.5, .3)), (2, (-.6, .1, .7)), (3, (-.2, .55))): o += [y for x in xs for y in sarkan(si, x, R(.7, 1.15), R(.045, .075), si == 0)]
    o += [yanraf(0, -.5, .45, .2), yanraf(0, -.05, .7, .23), yanraf(0, .45, .92, .26), yanraf(1, 0, .8, .22), yanraf(2, .4, .6, .2), yanraf(3, .1, .7, .24)]
    o += mantar((-.35, .25, 1.45), .2, .17, MOR, lean=(-.06, -.04)) + mantar((-.1, .42, 1.38), .13, .11, MOR) + mek((.45, -.42, 1.4), .4, 1, .2) + mek((.55, -.32, 1.42), -.6, 1, -.1)
    ekle("duvar_0", o, isik=[((.45, -.4, 1.45), .5, MAVI, .6)])
    # 1: postanenin gözlü dolabı setin içinde kalmış; her gözde bekleyen mektup ışır.
    o = govde(hump((0, .1, .35, .5)), .45); X, Z, y0 = (-.56, -.19, .19, .56), (.28, .56, .84), -.9
    o += [put(block((1.2, .06, .92), TAHTA, .006, 0, .01), (0, -.52, .56)), *[tahta((-.6, y0 + .16, z), (.6, y0 + .16, z), .4, .035) for z in (.2, .48, .76, 1.04)], *[put(block((.035, .38, .84), TAHTA, .004, 0, .008), (x, y0 + .16, .62)) for x in (-.58, -.19, .19, .58)]]
    kn = [((-.38, .22), 3), ((0, .22), 1), ((.38, .22), 0), ((-.38, .5), 1), ((0, .5), 4), ((.38, .5), 2), ((-.38, .78), 0), ((0, .78), 2), ((.38, .78), 3)]; ises = []
    for (x, z), n in kn:
        for i in range(n): o += mek((x + R(-.05, .05), y0 + .12 + R(-.02, .04), z + .03 + i * .022), R(-.3, .3) + P2 * (i % 2), .95, .1)
        if n > 1: ises.append(((x, y0 + .1, z + .12), .3, MAVI, .9)); o.append(damla((x + .08, y0 + .1, z + .11), .022))
    o += mantar((.38, y0 + .08, .23), .13, .08, MAVIS) + [kok([yuz(0)(-.85, 1.2, .7), yuz(0)(-.7, 1.1, .95), yuz(0)(-.45, .8, .97), yuz(0)(-.62, .4, .97), yuz(0)(-.5, .05, .96)], .06, 5, .4), kok([yuz(0)(.8, 1.2, .7), yuz(0)(.72, 1.05, .95), yuz(0)(.5, .62, .97), yuz(0)(.72, .25, .96), yuz(0)(.66, 0, .95)], .055, 5, .4), kok([yuz(0)(.1, 1.22, .6), yuz(0)(.16, 1.1, .96), yuz(0)(.02, .9, .97), yuz(0)(-.12, .72, .97)], .035, 4, .3)]
    for si, xs in ((1, (-.6, .2)), (2, (-.3, .5)), (3, (-.5, .4))): o += [y for x in xs for y in sarkan(si, x, R(.7, 1.1), R(.045, .07), False)]
    o += [yanraf(1, .55, .6, .2), yanraf(2, .1, .8, .24), yanraf(3, 0, .55, .2)] + mantar((.5, .4, 1.3), .22, .19, SOLUK, lean=(.05, -.05)) + mantar((.3, .55, 1.28), .12, .1, SOLUK)
    ekle("duvar_1", o, isik=ises)
    # 2: yutulmuş ev duvarı: çapraz ahşap, sıva; pencereyi içeriden tahtalamışlar.
    o = govde(hump((-.5, .3, .4, .25), (.5, .2, .3, .2)), .82)
    o += [carve(put(block((1.24, .1, .95), SIVA, .02, 1, .02), (0, -.86, .58)), KALP, (.42, -.9, .38), (.34, 0, 0), (0, 0, .3), (0, -1, 0)), tahta((-.62, -.92, .02), (-.62, -.92, 1.12), .1, .1), tahta((.62, -.92, .02), (.62, -.92, 1.1), .1, .1), tahta((-.66, -.93, 1.08), (.66, -.93, 1.05), .1, .1), tahta((-.58, -.92, .08), (-.24, -.92, 1.02), .09, .07), tahta((-.6, -.925, .24), (.6, -.925, .22), .08, .07)]
    o += [put(block((.44, .06, .44), KARA, 0, 0, 0), (.2, -.9, .66)), *[tahta((-.04 + .0, -.955, .5 + k * .15), (.44, -.955, .47 + k * .17), .1, .025, roll=R(-.1, .1)) for k in range(3)], put(block((.03, .03, .4), KOR, 0, 0, 0), (.2, -.925, .66))]
    o += [y for x in (-.86, .84) for y in sarkan(0, x, 1.1, .07, False)] + [kok([yuz(0)(-.2, 1.22, .6), yuz(0)(-.1, 1.12, .97), yuz(0)(-.3, .8, .985), yuz(0)(-.15, .45, .985), yuz(0)(-.35, .1, .97)], .05, 5, .3)]
    for si, xs in ((1, (-.3, .5)), (2, (-.6, .2)), (3, (-.1, .6))): o += [y for x in xs for y in sarkan(si, x, R(.7, 1.1), R(.045, .07), False)]
    o += [yanraf(1, .1, .7, .22, SOLUK), yanraf(2, -.2, .5, .22), yanraf(3, .25, .75, .2, SOLUK), yanraf(0, .78, .78, .17, SOLUK)] + mantar((-.5, .2, 1.45), .18, .2, BENEKLI, lean=(-.04, -.05)) + [cakil((R(-.7, .7), R(-.7, .7), 1.25), R(.05, .08)) for _ in range(4)]
    ekle("duvar_2", o, isik=[((.2, -1.0, .66), .4, KEHRIBAR, 1.0)])
    # 3: setin içinde bir kapı. Halkası parlak: birileri hâlâ kullanıyor. Eşiğinde kurumuş çizme izi.
    o = govde(hump((.2, .1, .5, .35)), .8)
    o += [carve(put(block((.66, .07, .98), TAHTA, .008, 1, .012), (-.05, -.9, .5)), KAPI_NO, (-.05, -.94, .8), (.26, 0, 0), (0, 0, .22), (0, -1, 0)), tahta((-.44, -.92, 0), (-.44, -.92, 1.06), .13, .12), tahta((.34, -.92, 0), (.34, -.92, 1.04), .13, .12), tahta((-.52, -.93, 1.07), (.42, -.93, 1.05), .14, .13)]
    o += [put(block((.6, .03, .05), PAS, .004, 0, .006), (-.05, -.945, z)) for z in (.2, .64)] + [link((.18, -.965, .46), (0, 0, 1), (1, 0, 0), .13, .12, .013, KOR, 7), put(block((.8, .2, .07), TAS, .015, 0, .02), (-.05, -.9, .0)), put(block((.5, .02, .02), KOR, 0, 0, 0), (-.05, -.94, .03))]
    o += [kok([yuz(0)(-.7, 1.22, .5), yuz(0)(-.64, 1.14, .95), yuz(0)(-.62, .7, .97), yuz(0)(-.72, .3, .95), yuz(0)(-.6, 0, .97)], .075, 5, .5), kok([yuz(0)(.62, 1.22, .5), yuz(0)(.55, 1.14, .95), yuz(0)(.6, .7, .97), yuz(0)(.5, .35, .97), yuz(0)(.66, 0, .97)], .07, 5, .5), kok([yuz(0)(-.3, 1.25, .5), yuz(0)(0, 1.2, .96), yuz(0)(.3, 1.16, .97), yuz(0)(.52, 1.0, .96)], .05, 5, .5)]
    for si, xs in ((1, (-.6, .1, .6)), (2, (-.4, .3)), (3, (-.6, .2))): o += [y for x in xs for y in sarkan(si, x, R(.7, 1.1), R(.045, .07), False)]
    o += [yanraf(0, .78, .5, .17), yanraf(0, .82, .8, .15), yanraf(1, .3, .6, .24), yanraf(2, 0, .75, .22), yanraf(3, -.2, .5, .22)] + mantar((.2, .05, 1.6), .13, .24, MOR, lean=(.03, -.03), sides=10) + mantar((-.1, .3, 1.5), .14, .12, MOR)
    ekle("duvar_3", o, isik=[((-.05, -1.05, .02), .55, KEHRIBAR, 1.0)])
duvarlar()

# ================= Sütun yerine dev sap: Son Posta'nın sokak direkleri mantarın içinde kalmış.
def dip(r, n, uz, mat=None, kal=.09, faz=0.0): # Kök ayaklar
    return [kok([V((math.cos(a) * r * .55, math.sin(a) * r * .55, .42)), V((math.cos(a) * r, math.sin(a) * r, .2)), V((math.cos(a + .15) * (r + uz * .5), math.sin(a + .15) * (r + uz * .5), .05)), V((math.cos(a + .1) * (r + uz), math.sin(a + .1) * (r + uz), -.04))], kal, 5, .3, mat, (0,)) for a in [faz + math.tau * k / n + R(-.2, .2) for k in range(n)]]
def sutunlar():
    o = [lathe([(.5, -.05), (.46, .12), (.36, .4), (.30, .9), (.27, 1.5), (.26, 2.1), (.30, 2.62)], SAP2, 12, .03, 3)] + dip(.36, 5, .42, SAP2)
    o += [put(kap(1.05, .62, MOR, 16, .05, sark=.16, halka=(.97, .84, .62, .36, .14), ic=.26), (0, 0, 2.55), (.06, -.05, .4)), put(kap(.42, .1, SOLUK, 11, .12, sark=.12, halka=(.9, .7), ic=.6), (0, 0, 2.02), (.05, .04, 0))]
    o += [rafli((0, 0, z) + V((math.cos(a) * .25, math.sin(a) * .25, 0)), a, r) for z, a, r in ((.75, -1.3, .2), (1.0, -1.75, .17), (1.25, -1.2, .14), (1.1, .6, .18), (.8, 2.8, .2))] if False else []
    for z, a, r in ((.72, -1.25, .24), (.98, -1.75, .2), (1.22, -1.15, .16), (1.1, .5, .2), (.8, 2.7, .24)): o.append(rafli((math.cos(a) * .27, math.sin(a) * .27, z), a, r))
    # Sokak levhası sapın içine gömülmüş; ok hâlâ postaneyi gösterir. İki tarafına mektup çivilenmiş.
    o += [carve(put(block((.62, .05, .2), TAHTA, .006, 0, .012), (.22, -.27, 1.68), (.05, .08, -.12)), OK, (.24, -.3, 1.68), (.5, 0, 0), (0, 0, .2), (0, -1, 0)), *move(mek((0, 0, 0), 0, .9, P2), (-.12, -.3, 1.38), (0, .15, 0)), *[tube(iplik((math.cos(a) * .85, math.sin(a) * .85, 2.44), (math.cos(a) * .85, math.sin(a) * .85, 2.44 - l), 0, .008, 2), NUR, 3) for a, l in ((-.6, .3), (-1.3, .42), (-2.2, .26), (-1.9, .16), (.3, .3), (3.4, .28))]]
    o += mantar((.52, -.42, 0), .2, .12, MOR, lean=(.05, -.05)) + mantar((.66, -.28, 0), .12, .08, MOR)
    ekle("sutun", o, isik=[((0, -.3, 2.3), .7, MAVI, .5)])
    o = [lathe([(.5, -.05), (.46, .12), (.37, .4), (.32, .85), (.30, 1.25), (.31, 1.38)], SAP2, 12, .03, 3, jag=.24)] + dip(.36, 5, .4, SAP2, faz=.5)
    o += [put(leke_(.27, ET, 10, 1, 1, .0, .1), (0, 0, 1.26), (.1, .05, 0))] + [tube([(V((math.cos(a) * .24, math.sin(a) * .24, 1.2)), .05), (V((math.cos(a) * .27, math.sin(a) * .27, 1.5 + R(-.06, .14))), .004)], ET, 4) for a in [k * .7 for k in range(9)]]
    # Kopan şapka solungaçları yukarı devrilmiş: ışık hâlâ sönmemiş.
    o += [put(kap(.72, .4, MOR, 15, .07, sark=.06, halka=(.96, .75, .4), ic=.24), (.52, -.62, .36), (2.5, .35, .3)), put(lathe([(.17, 0), (.15, .12), (.16, .2)], SAP2, 9, .01, 4, jag=.06), (.44, -.55, .42), (-.62, .3, 0)), rafli((.05, -.33, .8), -1.4, .2), rafli((-.22, -.24, .55), -2.2, .22), rafli((-.3, .06, .95), 3.0, .18)]
    o += [damla((-.05, -.05, 1.34), .05), damla((.1, .05, 1.36), .035), *mek((-.45, -.5, .02), .5, 1)] + mantar((-.5, -.3, 0), .15, .08, MOR)
    ekle("sutun_kirik", o, isik=[((.5, -.7, .5), .8, MAVI, .9), ((0, 0, 1.4), .4, MAVI, .7)])
sutunlar()

# ================= Kenarın devleri
def devler():
    # 0: "Nöbetçi". Lonca gözcüsü sapına merdiven ve sahanlık çakmış; feneri hâlâ asılı, içi mavi: artık onu orman yakıyor.
    pts = [(V((0, 0, -.2)), 1.0), (V((.05, 0, .5)), .74), (V((.22, .05, 1.8)), .55), (V((.32, .1, 3.4)), .48), (V((.2, .2, 5.0)), .45), (V((0, .3, 6.5)), .55)]
    o = [tube(pts, SAP2, 14, .05)] + dip(.75, 7, 1.0, SAP2, .2)
    o += [put(kap(3.3, 1.7, BENEKLI, 22, .05, sark=.55, halka=(.98, .84, .6, .32), ic=.17, derin=.42), (0, .25, 6.5), (-.42, .06, 0)), put(kap(1.05, .2, SOLUK, 14, .12, sark=.35, halka=(.9, .6), ic=.5), (.18, .2, 5.0), (-.1, .08, 0))]
    for z, a, r in ((1.2, -1.0, .55), (1.75, -1.9, .48), (2.3, -.9, .42), (2.0, .4, .5), (1.4, 2.6, .5)): o.append(rafli((.2 + math.cos(a) * .5, .05 + math.sin(a) * .5, z), a, r, PASLI, 0, 8))
    for k in range(9): z = .55 + k * .36; o.append(tahta((-.2 + z * .06, -.62 + min(z, 1.6) * .06, z), (.42 + z * .03, -.62 + min(z, 1.6) * .06, z + R(-.04, .04)), .07, .04) if k != 4 else tahta((.1, -.56, z - .1), (.5, -.56, z - .42), .07, .04)) # Beşinci basamak kopmuş
    o += [tahta((-.7 + k * .28, -1.15, 3.8), (-.7 + k * .28, .1, 3.86), .24, .05) for k in range(6) if k != 1] + [tahta((-.8, -1.1, 3.74), (.95, -1.1, 3.76), .09, .09), tahta((-.55, -1.0, 3.7), (.1, -.35, 2.9), .08, .08), tahta((.75, -1.0, 3.7), (.4, -.35, 2.9), .08, .08), tahta((-.72, -1.1, 3.8), (-.74, -1.12, 4.55), .06, .06), tahta((.9, -1.1, 3.8), (.92, -1.1, 4.5), .06, .06)]
    o += [tube(iplik((-.74, -1.12, 4.5), (.92, -1.1, 4.45), .1, .014, 4), IP, 3), put(lathe([(.03, .3), (.13, .22), (.12, .02), (.05, 0)], DEMIR, 6, 0), (.92, -1.22, 4.0)), damla((.92, -1.22, 4.13), .075)]
    o += [y for a, l in ((-1.2, .9), (-1.9, 1.3), (-.6, .7), (-2.5, .8), (-1.55, .5)) for y in [tube(iplik((math.cos(a) * 2.5, .25 + math.sin(a) * 2.5, 6.9), (math.cos(a) * 2.5, .25 + math.sin(a) * 2.5, 6.9 - l), 0, .016, 2), NUR, 3), damla((math.cos(a) * 2.5, .25 + math.sin(a) * 2.5, 6.9 - l), .06)]]
    o += mantar((1.0, -.9, 0), .7, .42, BENEKLI, SAP2, (.15, -.15), sides=10, ks=6) + mantar((1.4, -.5, 0), .4, .28, BENEKLI, SAP2, (.1, .0)) + mek((-.6, -1.3, .04), .4, 1.1)
    ekle("mantar_dev_0", o, isik=[((0, -.6, 6.0), 2.6, MAVI, .7), ((.92, -1.2, 4.1), .8, MAVI, 1.0)])
    # 1: "Üç Kardeş". Çan biçimli, tülü sarkan üç dev; aralarına gerilen posta teli kopmuş, zarflar telde kalmış.
    o = []; tops = []
    for x, y, h, r, l, mat in ((-.1, .35, 7.2, 1.9, (-.5, .3), MAVIS), (1.35, -.1, 4.7, 1.35, (.7, -.2), MAVIS), (-1.4, -.35, 3.5, 1.05, (-.55, -.2), MAVIS)):
        a, t = V((x, y, -.2)), V((x + l[0], y + l[1], h)); m = a.lerp(t, .5) - V((l[0] * .5, l[1] * .5, 0)); q = [a, a.lerp(m, .4), m, m.lerp(t, .55), t]
        o.append(tube([(p, r * w) for p, w in zip(q, (.34, .22, .17, .15, .17))], SAP, 11, .03)); tops.append(t)
        o.append(put(kap(r, r * 1.05, mat, 14, .05, sark=r * .32, halka=(.96, .82, .55, .22), ic=.16, derin=.5), t - V((0, 0, r * .3)), (-l[1] * .3 - .16, l[0] * .25, R(0, 6))))
        for k in range(8): b = k * .785 + .1; c = t + V((math.cos(b) * r * .93, math.sin(b) * r * .93, -r * .55)); o.append(tube(iplik(c, c - V((0, 0, r * R(.35, .8))), 0, .016, 1), NUR, 3))
        o += [put(kap(r * .3, r * .06, SOLUK, 10, .12, sark=r * .1, halka=(.85, .5), ic=.6), m.lerp(t, .5))]
    o += dip(.62, 4, .7, KOK, .16) + [put(x, (1.35, -.1, 0)) for x in dip(.35, 4, .5, KOK, .11, .4)] + [put(x, (-1.4, -.35, 0)) for x in dip(.28, 4, .5, KOK, .1, .2)]
    w = iplik(tops[2] + V((.3, .1, -1.1)), tops[1] + V((-.45, .1, -2.0)), .4, .014, 7); o.append(tube(w, IP, 3))
    for k, (p, _) in enumerate(w[1:6]): o += move(mek((0, 0, 0), 0, 1.35, P2, 0, True), p - V((0, 0, .13)), (0, R(-.3, .3), R(-.5, .5)))
    o += mantar((.5, -1.0, 0), .55, .3, MAVIS, lean=(.1, -.1), kh=1.1) + mantar((.8, -.8, 0), .32, .2, MAVIS, kh=1.1) + mantar((-.5, -1.0, 0), .3, .17, MAVIS, kh=1.1)
    ekle("mantar_dev_1", o, isik=[(tops[0] - V((0, .4, 1.6)), 1.6, MAVI, .8), (tops[1] - V((0, .3, 1.2)), 1.2, MAVI, .8), (tops[2] - V((0, .3, 1.0)), 1.0, MAVI, .8), ((0, -.8, .1), 1.2, MAVI, .5)])
devler()

# ================= Küçük kümeler
def kume():
    o = [] # 0: çan başlı mavi ışıklar; dibinde, onları besleyen açılmamış mektup.
    for x, y, h, r, l in ((0, .05, .62, .15, (.04, -.06)), (-.17, -.03, .44, .12, (-.1, -.06)), (.17, -.02, .5, .125, (.13, .0)), (.05, -.2, .27, .09, (.02, -.09)), (-.1, .2, .34, .1, (-.08, .05)), (.24, .17, .24, .08, (.08, .02))): o += mantar((x, y, 0), h, r, MAVIS, lean=l, kh=1.15, ks=4)
    o += mek((-.14, -.27, .02), .5, 1, .12) + [kesek((.02, .02, -.02), .2, (1.5, 1.3, .3))]; ekle("mantar_0", o, isik=[((0, -.1, .1), .55, MAVI, 1.1)])
    o = [put(kap(.34, .22, MOR, 14, .06, halka=(.94, .7, .35)), (0, .06, .42), (.12, .06, 0)), tube([(V((0, .06, -.04)), .15), (V((-.01, .06, .16)), .1), (V((0, .06, .42)), .085)], SAP, 8)] # 1: tombul mor; kenarını bir salyangoz ya da aç bir kurye ısırmış.
    o += [put(kap(.24, .15, MOR, 12, .06, isirik=-1.2, halka=(.94, .6, .3)), (-.36, -.12, .24), (.25, -.25, 0)), tube([(V((-.28, -.1, -.04)), .1), (V((-.33, -.11, .24)), .06)], SAP, 6)] + mantar((.3, -.2, 0), .15, .13, MOR, lean=(.04, -.05)) + mantar((.38, .08, 0), .1, .08, MOR) + [kesek((0, 0, -.02), .24, (1.7, 1.3, .3)), put(orb(.05, KEMIK, 1, .006, scale=(1, .8, .9)), (-.42, -.33, .05))]
    ekle("mantar_1", o)
    o = [] # 2: pas renkli huniler; toplayıcı ikisini kesip almış, kökleri duruyor.
    for x, y, h, r in ((0, .04, .34, .23), (-.25, -.06, .24, .17), (.22, -.12, .2, .15), (.12, .24, .22, .14)):
        l = (x * .25, y * .2 - .04); o += [tube([(V((x, y, -.03)), .05), (V((x + l[0] * .5, y + l[1] * .5, h * .5)), .045), (V((x + l[0], y + l[1], h * .9)), r * .5)], SAP, 6), put(kap(r, r * .55, PASLI, 9, .14, cukur=.35, halka=(.9, .6, .3), ic=.3), (x + l[0], y + l[1], h), (.22, l[0] * 2, 0))]
    for x, y in ((-.08, -.27), (-.38, .14)): o += [put(lathe([(.055, -.02), (.045, .06), (.043, .065)], ET, 7, .003), (x, y, 0))]
    o += [kesek((0, 0, -.02), .22, (1.6, 1.4, .3))] + mek((.36, -.3, .02), -.4, .9); ekle("mantar_2", o, isik=[((0, 0, .32), .4, KEHRIBAR, .35)])
    o = [] # 3: mercan mantarı; uçları göz gibi yanar, dalları eski bir kurye borusunu sarmış.
    def dal(p, d, l, r, n):
        t = p + d * l; o.append(tube([(p, r), (p.lerp(t, .5) + V((R(-.02, .02), R(-.02, .02), 0)), r * .8), (t, r * .6)][::2], SOLUK_DAL, 4 if n else 3))
        if n == 0: o.append(damla(t + d * .01, r * 1.15)); return
        for s in range(2 if n > 1 else 2): a = R(0, 6.3); dal(t, (d + V((math.cos(a) * .55, math.sin(a) * .55, .15))).normalized(), l * .72, r * .62, n - 1)
    for a in (.3, 2.1, 3.4, 4.9): dal(V((math.cos(a) * .07, math.sin(a) * .07, -.02)), V((math.cos(a) * .55, math.sin(a) * .55, 1)).normalized(), .2, .045, 2)
    o += [kesek((0, 0, -.02), .16, (1.5, 1.3, .3)), tube([(V((-.3, -.24, .03)), .018), (V((-.12, -.3, .05)), .022), (V((.04, -.26, .06)), .03), (V((.12, -.2, .08)), .075)], PAS, 7)]; ekle("mantar_3", o, isik=[((0, 0, .35), .5, MAVI, .8)])
    o = [] # 4: puf mantarları; biri patlamış, içi boş ve ışıyor.
    for x, y, r in ((-.12, .08, .2), (.18, .12, .14), (-.3, -.15, .1), (.3, -.1, .085)): o += [put(lathe([(.35, -.1), (.8, .22), (1.0, .7), (.92, 1.15), (.55, 1.5), (.2, 1.58), (.1, 1.5)], SOLUK_DAL, 8, .05, 2), (x, y, 0), (R(-.1, .1), R(-.1, .1), 0), r), damla((x, y - r * .1, r * 1.5), r * .16)]
    o += [put(lathe([(.35, -.1), (.85, .22), (1.0, .6), (.98, .72), (.9, .7), (.8, .4), (.3, .2)], SOLUK_DAL, 11, .06, 2, jag=.1), (.05, -.24, 0), (.1, .05, 0), .17), put(leke_(.11, NUR, 8, 1, 1, .0, .1), (.05, -.24, .075))] + [kesek((0, 0, -.03), .22, (1.7, 1.4, .3))]
    ekle("mantar_4", o, isik=[((.05, -.24, .15), .35, MAVI, 1.2), ((-.12, .08, .32), .2, MAVI, .6)])
SOLUK_DAL = isikli(crypt("o_dal", "564c64", "a8989c", "e6d6c2", scale=2.4, bump=.5, edge=.5, moss=.08, moss_color="2f6b56")); FINE[SOLUK_DAL.name] = 1.0
kume()

# ================= Zıplatan: gergin, yaylı şapka. Ortasındaki parlaklık yüzlerce kuryenin tabanından.
def yay():
    o = [put(kap(.8, .3, MAVIS, 20, .02, sark=.05, halka=(.97, .86, .7, .52, .34, .16), ic=.45, derin=.3), (0, 0, .2)), lathe([(.5, -.03), (.44, .06), (.52, .16), (.46, .24)], SAP, 14, .015)]
    for v in o[0].data.vertices: # Körük kıvrımı ve ortası çökmüş minder
        d = math.hypot(v.co.x, v.co.y) / .8; v.co.z = min(v.co.z, .5) + (.022 if .45 < d < .6 or .8 < d < .9 else 0) - (.09 * max(0, 1 - d / .4) if v.co.z > .3 else 0)
    o += [damla((math.cos(a) * .72, math.sin(a) * .72, .3), .032) for a in [math.tau * k / 9 for k in range(9)]] + dip(.42, 4, .3, KOK, .05, .4) + mantar((.8, -.45, 0), .12, .08, MAVIS) + mantar((-.82, -.35, 0), .16, .09, MAVIS)
    ekle("ziplatan", o, isik=[((0, 0, .1), 1.1, MAVI, .6)])
yay()

# ================= Spor kesesi: nefes alır gibi şişmiş; içindeki kehribar toz tehlikenin rengidir. Yanında maskesiyle kaçamamış bir kuş.
def kese():
    m = sapka(isikli(crypt("o_kese", "2a1a30", "82586c", "d6a898", scale=1.6, edge=.5, bump=.6)), glow=KEHRIBAR, damar=.55, kenar=0, ic="4a2438", ust_iz=.7); FINE[m.name] = 1.1
    b = lathe([(.22, -.03), (.34, .1), (.5, .32), (.55, .55), (.47, .78), (.3, .93), (.15, 1.0), (.09, 1.05), (.05, .98)], m, 14, .04, 2.2); yer_ver(b, [(v.co.x * 1.5, v.co.y * 1.5 + v.co.z * .9, 1) for v in b.data.vertices]); put(b, scale=(.86, .86, 1.12)); o = [b]
    o += [put(lathe([(.09, 0), (.075, .05), (.05, .06), (.03, .02)], PASLI_DUZ, 7, .006), (x, y, z), (.7, x * 2.2, 0)) for x, y, z in ((.22, -.24, .95), (-.26, -.18, .91), (.02, -.37, .78))] + [damla((.22, -.27, .99), .035, KOR), damla((-.26, -.21, .95), .035, KOR), damla((.02, -.42, .81), .035, KOR), damla((0, 0, 1.15), .05, KOR)]
    o += [kok([(math.cos(a) * .1, math.sin(a) * .1, 1.02), (math.cos(a) * .4, math.sin(a) * .4, .9), (math.cos(a + .1) * .5, math.sin(a + .1) * .5, .56), (math.cos(a) * .44, math.sin(a) * .44, .18), (math.cos(a) * .75, math.sin(a) * .75, -.03)], .032, 4, .7) for a in (.4, 1.9, 3.3, 5.15)]
    o += [kesek((0, 0, 0), .36, (1.6, 1.4, .3))] + bone((.5, -.45, .03), .4, .2, .009) + bone((.6, -.38, .03), 1.4, .17, .008) + [put(orb(.045, KEMIK, 1, .003, scale=(1, 1.5, .9)), (.42, -.55, .05), (0, 0, .6))]
    ekle("spor_kesesi", o, isik=[((0, -.3, .2), .8, KEHRIBAR, .45)])
PASLI_DUZ = isikli(crypt("o_agiz", "2a0e06", "6e3014", "b8703a", scale=2.0, edge=.6)); FINE[PASLI_DUZ.name] = .8
kese()

# ================= Ölü ağaç: raflar gövdeyi yiyor. Kovuğunda bırakılmış posta: buluşma yeriydi. Dalında kesilmiş salıncak ipi.
def agac():
    random.seed(706); g, pts = branch((0, 0, -.1), (.12, .05, 1), 3.3, .46, KABUK, 7, .2); o = [g]
    o += [kok([V((math.cos(a) * .2, math.sin(a) * .2, .6)), V((math.cos(a) * .46, math.sin(a) * .46, .25)), V((math.cos(a + .2) * .8, math.sin(a + .2) * .8, .06)), V((math.cos(a + .1) * R(1.05, 1.35), math.sin(a + .1) * R(1.05, 1.35), -.05))], .15, 6, .25, KABUK, (0,)) for a in [k * 1.05 + .2 for k in range(6)]]
    def grow(p, d, l, r, n):
        b, q = branch(p, d, l, r, KABUK, 5, .34, -.02); o.append(b)
        if n:
            for i in (2, 4)[:n]:
                grow(q[i][0], (V(d) + V((R(-1, 1), R(-1, 1), R(-.2, .6)))).normalized(), l * R(.45, .62), q[i][1] * .72, n - 1)
    for n, a in ((4, .5), (5, 2.7), (6, 4.6), (7, 1.5), (7, 5.6)): grow(pts[n][0], V((math.cos(a), math.sin(a), R(.3, .75))).normalized(), R(1.2, 1.8), .16, 2 if n > 6 else 1)
    for z, a, r in ((.8, -.9, .34), (1.1, -1.5, .4), (1.45, -1.0, .33), (1.8, -1.7, .28), (2.15, -1.1, .22), (1.3, .4, .36), (1.7, .8, .26), (1.2, 2.9, .36), (1.9, 3.4, .26)):
        i = min(range(len(pts)), key=lambda k: abs(pts[k][0].z - z)); c, w = pts[i]; o.append(rafli((c.x + math.cos(a) * w * .75, c.y + math.sin(a) * w * .75, z), a, r, PASLI))
    c = pts[1][0]; o += [put(leke_(.17, KARA, 10, .9, 1.3, .0, .1), (c.x - .1, c.y - .47, .55), (P2 - .12, 0, -.1))] + move(mek((0, 0, 0), 0, .8, P2 - .3), (c.x - .1, c.y - .5, .5), (0, .2, 0)) + [damla((c.x - .14, c.y - .49, .62), .025)]
    o += [tube([(V((.75, -.5, 2.6)), .016), (V((.77, -.5, 2.1)), .015), (V((.74, -.5, 1.75)), .013)], IP, 4)] + mantar((.75, -.75, 0), .2, .13, PASLI, lean=(.05, -.03)) + mantar((-.7, -.65, 0), .16, .11, PASLI)
    ekle("agac", o, isik=[((c.x - .1, c.y - .6, .5), .45, MAVI, 1.0)])
agac()

# ================= Kök kemeri: kasabanın kapısıydı; tak çürüdü, onu taşıyan kökler kaldı. Lonca levhası kökün lokmasında.
def kemer():
    o = []; H = 3.6
    def yay_(faz, r, a0, a1, w, s=6, n=12): return tube([(V((-math.cos(a) * 2.5, math.sin(a * 4 + faz) * w + R(-.04, .04), math.sin(a) * H * (1 + .06 * math.sin(a * 3 + faz)) + .16 * math.cos(a * 4 + faz) * math.sin(a))), r * (1.25 - .5 * math.sin(a)) * R(.9, 1.1)) for a in [a0 + (a1 - a0) * k / n for k in range(n + 1)]], KOK, s, .02)
    o += [yay_(0, .30, -.08, math.pi + .08, .16, 7, 12), yay_(2.1, .19, -.08, math.pi + .08, .28, 5, 12), yay_(4.2, .16, -.08, math.pi + .08, .3, 5, 12), yay_(3.2, .1, .3, 2.2, .36, 5, 10)]
    for s in (-1, 1): o += [kok([V((s * 2.45, 0, .5)), V((s * 2.5 + math.cos(a) * .4, math.sin(a) * .4, .18)), V((s * 2.5 + math.cos(a) * .75, math.sin(a) * .7, -.04))], .14, 5, .3, None, (0,)) for a in (.4, 1.8, 3.4, 4.7, 5.6)] + [put(block((.5, .6, .5), TAS, .04, 0, .04), (s * 2.5, .12, .2), (0, 0, s * .2)), put(block((.42, .5, .4), TAS, .04, 0, .04), (s * 2.46, .1, .62), (.05, .08 * s, .4))]
    for a, r in ((.5, .3), (.75, .26), (1.05, .2), (2.3, .3), (2.6, .26), (1.9, .2)): o.append(rafli((-math.cos(a) * 2.5, -.2, math.sin(a) * H * .97), -P2, r, PASLI))
    o += [carve(put(block((1.15, .07, .55), TAHTA, .008, 0, .02), (0, 0, 0)), PARCEL, (0, -.04, 0), (.6, 0, 0), (0, 0, .55), (0, -1, 0))]; put(o[-1], (.12, -.24, 2.72), (.08, .14, .05)); o += chain([(-.35, -.2, 3.4), (-.36, -.24, 2.95)], PAS, .2, .016) + [tube(iplik((.62, -.2, 3.25), (.6, -.24, 2.88), 0, .016, 2), IP, 4)]
    for a, l, m in ((.7, .8, 1), (.95, 1.25, 0), (1.3, .6, 0), (2.0, .95, 1), (2.25, 1.3, 0), (2.5, .5, 0), (1.75, .5, 0)): # Sarkan iplikler; ikisinde asılı zarf
        p = V((-math.cos(a) * 2.4, -.1, math.sin(a) * H * .93)); o.append(tube(iplik(p, p - V((0, 0, l)), 0, .01, 2), IP if m else NUR, 3)); o += move(mek((0, 0, 0), 0, 1.1, P2, 0, True), p - V((0, 0, l + .08)), (0, .2, R(-.4, .4))) if m else [damla(p - V((0, 0, l)), .035)]
    o += mantar((-2.0, -.55, 0), .3, .18, MAVIS, lean=(.06, -.06)) + mantar((-1.8, -.4, 0), .18, .11, MAVIS) + mantar((2.95, -.5, 0), .24, .16, MOR, lean=(.05, -.05)) + mantar((-.9, 0, 3.55), .22, .2, MOR, lean=(-.05, 0)) + mantar((-.6, 0, 3.7), .14, .12, MOR)
    ekle("kok_kemer", o, isik=[((-1.9, -.5, .1), .7, MAVI, .9), ((-1.4, -.2, 2.2), .8, MAVI, .4), ((1.6, -.2, 2.2), .8, MAVI, .4)])
kemer()

# ================= Orman feneri: eski kurye direği. Yağı yok; toplayıcılar içine kor koyar. Alev merkezi (0.62, 0, 2.14).
def fener():
    o = [tube([(V((-.02, 0, -.1)), .12), (V((0, 0, .5)), .1), (V((.02, .01, 1.5)), .088), (V((0, 0, 2.55)), .08)], TAHTA, 8, .012), put(lathe([(.1, 0), (.11, .04), (.02, .16)], PAS, 8, 0), (0, 0, 2.52)), tahta((-.12, 0, 2.38), (.72, 0, 2.62), .075, .08), tahta((.04, 0, 1.95), (.42, 0, 2.5), .055, .055)]
    o += [kok([(.24, .1, -.05), (.1, -.12, .3), (-.13, -.02, .75), (.02, .13, 1.15), (.12, -.05, 1.6), (-.06, -.11, 1.98), (-.1, .04, 2.3)], .045, 5, .4), kok([(-.3, -.12, -.05), (-.12, -.1, .25), (.06, -.13, .6), (.13, .04, .95), (0, .12, 1.3)], .04, 5, .3), *dip(.12, 4, .3, KOK, .055, .3)]
    x = .62; o += [link((x, 0, 2.52), (0, 0, 1), (1, 0, 0), .14, .1, .012, PAS, 6), put(lathe([(.21, 0), (.17, .07), (.07, .15), (.03, .2)], PAS, 6, .003), (x, 0, 2.3)), put(lathe([(.13, 0), (.18, .03), (.18, .06), (.15, .07)], PAS, 6, .002), (x, 0, 1.92))]
    o += [tube([(V((x + math.cos(a) * .165, math.sin(a) * .165, 1.96)), .012), (V((x + math.cos(a) * .185, math.sin(a) * .185, 2.14)), .012), (V((x + math.cos(a) * .17, math.sin(a) * .17, 2.32)), .012)], DEMIR, 3) for a in [math.tau * k / 6 + .52 for k in range(6)]]
    o += [carve(put(block((.52, .035, .17), TAHTA, .005, 0, .01), (0, 0, 0)), OK, (0, -.02, 0), (.46, 0, 0), (0, 0, .17), (0, -1, 0))]; put(o[-1], (-.1, -.12, 1.5), (0, .1, .1))
    o += [carve(put(block((.24, .15, .3), PAS, .006, 0, .02), (.0, -.17, 1.02)), YARIK, (0, -.25, 1.02), (.22, 0, 0), (0, 0, .27), (0, -1, 0))] + move(mek((0, 0, 0), .0, .7, 1.2, 0, True), (.02, -.26, 1.17), (0, 0, .1))
    for z, a, r in ((1.72, 2.4, .13), (1.86, 2.9, .1), (.62, -2.3, .16), (.45, -1.7, .13), (1.3, 1.2, .12)): o.append(rafli((math.cos(a) * .08, math.sin(a) * .08, z), a, r, SOLUK))
    o += mantar((-.05, .02, 2.6), .12, .1, MOR, lean=(-.04, -.02)) + mantar((-.3, .16, 0), .15, .09, MOR) + mantar((.34, -.2, 0), .1, .07, SOLUK) + [cakil((R(-.3, .3), R(-.3, .3), .02), R(.05, .08)) for _ in range(4)]
    isit(o, ((x, 0, 2.14), .55, KEHRIBAR, .9)); ekle("fener", o)
    def alev(p, s): q = flame((0, 0, 0), s); q.data.materials[0] = LAMBA; return put(q, p)
    glow("fener", alev((x, 0, 2.14), 1.15), alev((x + .05, .03, 2.1), .75), alev((x - .05, -.02, 2.09), .7))
fener()

# ================= "Mumlar": biri kütüğün üstüne ışıklı şapkaları mum gibi dizmiş; ortada son mektup, çevrede bırakılan düğme ve para.
def mumluk():
    o = [lathe([(.36, -.03), (.32, .08), (.29, .19), (.30, .22), (.27, .23)], KABUK, 12, .012, 4), put(leke_(.27, HALKA, 12, 1, 1, .0, .03), (0, 0, .232))] + dip(.26, 4, .2, KABUK, .06, .7); f = []
    for k, (x, y, h, r) in enumerate(((0, .12, .2, .065), (.15, .02, .13, .055), (-.15, .04, .15, .058), (.08, -.14, .07, .045), (-.1, -.12, .09, .05), (.36, -.22, .1, .05), (-.38, -.12, .08, .045))):
        z = .23 if k < 5 else 0; o += [tube([(V((x, y, z)), .02), (V((x, y, z + h)), .014)], SAP, 5)]; c = kap(r, r * 1.2, PASLI, 8, .05, halka=(.8, .4)); c.data.materials[0] = LAMBA; f.append(put(c, (x, y, z + h - .01), (R(-.15, .15), R(-.15, .15), 0)))
    o += mek((.02, -.02, .245), .3, .75) + [put(lathe([(.022, 0), (.022, .008)], KOR if k % 2 else PAS, 6, 0), (x, y, z), (.1, 0, 0)) for k, (x, y, z) in enumerate(((.2, -.1, .235), (-.2, -.05, .235), (.28, -.34, .01), (.18, -.38, .01), (-.24, -.33, .01)))] + [tube([(V((-.3, -.3, .02)), .008), (V((-.18, -.36, .025)), .008), (V((-.06, -.36, .02)), .008)], IP, 3)]
    isit(o, ((0, 0, .4), .5, KEHRIBAR, .8), ((0, -.2, 0), .5, KEHRIBAR, .35)); ekle("mumlar", o); glow("mumlar", *f)
HALKA = isikli(crypt("o_kesik", "3a2a26", "7c604c", "b89a78", scale=2.2, edge=.4, bump=.5)); FINE[HALKA.name] = 1.0
mumluk()

# ================= Moloz: beş ayrı kalıntı
def molozlar():
    ekle("moloz_0", [kesek((0, 0, .06), .3, (1.2, 1, .7)), kesek((.34, -.1, .03), .18), kesek((-.3, -.16, .02), .14), kok([(-.45, .2, -.03), (-.2, .12, .2), (.1, .05, .27), (.36, -.12, .16), (.5, -.3, -.02)], .045, 5, .4), kok([(.05, .08, .24), (.14, -.18, .2), (.08, -.4, -.02)], .03, 4, .4)], mantar((-.08, -.12, .2), .1, .06, MAVIS), [cakil((R(-.4, .4), R(-.4, .3), .02), R(.03, .06)) for _ in range(5)]) # Sökülen kök topağı
    ekle("moloz_1", [carve(put(block((.62, .5, .18), TAS, .03, 0, .03), (0, 0, .2), (.4, .1, .3)), BAND, (0, 0, .28), (.65, .15, 0), (-.1, .3, 0), (0, -.3, .95)), put(block((.42, .34, .2), TAS, .04, 0, .035), (-.14, .26, .1), (.1, -.1, .6)), put(block((.26, .22, .16), TAS, .04, 0, .03), (.42, .08, .07), (0, .2, 1.2)), *[cakil((R(-.4, .5), R(-.45, -.2), .03), R(.04, .08)) for _ in range(5)]], mantar((-.3, -.2, 0), .13, .08, MOR), egrelti((.3, .3, 0), 4, .25)) # Kaldırılan yol taşı
    ekle("moloz_2", [put(kap(.36, .2, BENEKLI, 13, .08, halka=(.94, .6, .3)), (0, .05, .16), (2.7, .2, .4)), put(kap(.2, .12, BENEKLI, 10, .08, isirik=1.0, halka=(.9, .5)), (.36, -.2, .05), (.5, .3, 0)), tube([(V((-.42, -.2, .06)), .075), (V((-.2, -.27, .07)), .06), (V((.02, -.3, .05)), .05)], SAP, 7, .008), put(orb(.07, ET, 1, .02, 9), (-.44, -.2, .06)), put(block((.14, .1, .06), ET, .015, 0, .01), (.2, .3, .03), (.2, .1, .8))], isik=[((0, 0, .25), .5, MAVI, .9)]) # Düşen şapka
    o = [kesek((0, 0, .0), .24, (1.4, 1.1, .4))] # Islanıp hamur olmuş mektup yığını; üstünde hâlâ kuru kalan bir tane.
    for k in range(9): a = R(0, 6.3); d = R(.05, .34); o += mek((math.cos(a) * d, math.sin(a) * d * .8, .16 - d * .35), a, R(.9, 1.1), R(-.25, .25), R(-.25, .25))
    ekle("moloz_3", o, mantar((.1, .1, .12), .14, .08, MAVIS), mantar((-.05, .14, .12), .09, .055, MAVIS), isik=[((0, 0, .1), .55, MAVI, 1.1)])
    ekle("moloz_4", [tahta((-.5, .1, .06), (.45, -.12, .2), .13, .07), tahta((-.3, -.3, .05), (.35, .28, .1), .11, .05), tahta((.1, .3, .04), (.5, .05, .3), .09, .05), *[put(block((.2, .26, .025), KIREMIT, .006, 0, .008), (x, y, z), (R(-.3, .3), R(-.3, .3), R(0, 3))) for x, y, z in ((-.32, .22, .05), (.0, -.32, .04), (.3, -.36, .05), (-.05, .02, .19), (.48, .3, .04))], tube([(V((-.2, .07, .16)), .008), (V((-.2, .06, .24)), .007)], DEMIR, 3), tube([(V((.2, .14, .14)), .008), (V((.23, .15, .2)), .007)], DEMIR, 3)], [rafli((-.4, .04, .1), -1.6, .1, SOLUK)], [cakil((R(-.4, .4), R(-.4, .4), .02), R(.03, .05)) for _ in range(4)]) # Bir evin çatısından
molozlar()

# ================= Posta kutusu: mantar kutuyu içeriden yarmış; mektuplar yaprak gibi açmış. Orman ilk buradan beslendi.
def kutu():
    o = [tube([(V((0, 0, -.1)), .09), (V((.02, 0, .4)), .08), (V((0, 0, .85)), .075)], TAHTA, 8, .01), put(block((.6, .42, .06), TAHTA, .006, 0, .012), (0, 0, .84), (.03, .05, 0))]
    def yan(w, h, p, r, cell=None):
        b = put(block((w, .025, h), PAS, .006, 1, .006), (0, 0, h / 2))
        if cell is not None: carve(b, cell, (0, 0, h / 2), (w * .92, 0, 0), (0, 0, h * .92), (0, -1, 0))
        return put(b, p, r)
    o += [yan(.56, .46, (0, -.2, .87), (.16, 0, 0), YARIK), yan(.56, .42, (0, .2, .87), (-.2, 0, 0)), yan(.4, .4, (-.28, 0, .87), (.0, -.0, P2)), yan(.4, .4, (.28, 0, .87), (0, .3, P2))]
    # Kapağı ikiye ayrılmış, yarım silindirin yarıları iki yana düşmüş.
    for s in (-1, 1):
        bm = bmesh.new()
        for rr, ters in ((.3, False), (.285, True)): # Dış ve iç yüz
            rows = [[bm.verts.new((s * (.3 - rr * math.sin(a)), y, rr * math.cos(a))) for a in (P2, .95, .45, .05)] for y in (-.23, .23)]
            for k in range(3): q = (rows[0][k], rows[0][k + 1], rows[1][k + 1], rows[1][k]); bm.faces.new(q if (s < 0) != ters else q[::-1])
        bm.normal_update(); o.append(put(kabuk(bm, PAS, 60), (s * .3, 0, 1.26), (0, s * .95, 0)))
    g = V((0, 0, .95)); o += [tube([(g, .13), (g + V((.02, 0, .35)), .1), (g + V((-.03, .12, .64)), .085)], SAP, 9, .012), put(kap(.36, .24, MAVIS, 14, .07, sark=.05, halka=(.95, .75, .4)), g + V((-.03, .14, .6)), (-.3, -.1, 0))]
    for a, h, l, t in ((-2.4, .3, .2, .5), (-1.9, .24, .26, .8), (-1.3, .34, .22, .55), (-.7, .26, .25, .75), (-.1, .32, .2, .5), (.9, .3, .2, .5), (2.4, .32, .22, .6), (-1.6, .1, .34, 1.15), (-.95, .08, .36, 1.2)): # Mektup yaprakları
        o += move(move(mek((0, 0, 0), 0, 1.05, P2 - t, 0, True), (0, -l, h)), g, (0, 0, a + P2))
    o += [kok([(.1, -.05, .95), (.32, -.14, .8), (.2, -.2, .45), (.1, -.12, .15), (.35, -.35, -.03)], .035, 4, .5), kok([(-.1, -.05, .95), (-.33, -.1, .75), (-.16, -.14, .4), (-.3, -.3, -.03)], .032, 4, .5), kok([(0, .1, .95), (.1, .28, .6), (.25, .35, -.03)], .032, 4, .5)] + mantar((-.33, -.22, 0), .16, .09, MAVIS) + mek((.35, -.42, .02), .8, 1) + mek((.1, -.55, .015), -.3, 1) + mantar((.3, -.02, .88), .1, .06, MAVIS, lean=(.06, -.04))
    ekle("posta_kutusu", o, isik=[(g + V((0, -.1, .3)), .6, MAVI, 1.1), ((0, -.4, 0), .5, MAVI, .4)])
kutu()

# ================= Yıkık ev: çatısına kadar batmış. Tavan arasında ışık var; biri sepetle mektup alıp veriyor.
def ev():
    o = []; W, D, zr, ze = 1.75, 1.35, 2.05, .42 # yarı boy, yarı en, mahya ve saçak yüksekliği
    slope = lambda s, x, t, up=0.0: V((x, s * D * t, zr + (ze - zr) * t)) + V((0, s * (zr - ze), D)).normalized() * up
    def cati(s, rows, cols, delik=()):
        bm = bmesh.new(); kay = []
        for r in range(rows):
            t0, t1 = r / rows, (r + 1.18) / rows; x = -W - R(0, .1)
            while x < W:
                w = 2 * W / cols * R(.8, 1.2); x1 = min(x + w, W + .06); j = R(-.012, .012); skew = R(-.02, .02)
                if not any(a < (x + x1) / 2 < b and c <= r < d for a, b, c, d in delik):
                    a, b, c, d = slope(s, x + .008, t0, .02 + j), slope(s, x1 - .008, t0, .02 + j), slope(s, x1 - .008, t1 + skew, .075 + j), slope(s, x + .008, t1 - skew, .075 + j); e, f = slope(s, x1 - .008, t1 + skew, .02), slope(s, x + .008, t1 - skew, .02); vs = [bm.verts.new(q) for q in (a, b, c, d, e, f)]
                    for q in ((0, 1, 2, 3), (3, 2, 4, 5)): bm.faces.new([vs[i] for i in (q if s > 0 else q[::-1])][::-1])
                    kay += [(R(-40, 40), R(-40, 40), R(-40, 40))] * 6
                x = x1
        bm.normal_update(); fs = bm.faces[:]
        for f in fs:
            if len(f.verts) == 4 and f.normal.dot(V((0, s, .6))) < 0: f.normal_flip()
        q = kabuk(bm, KIREMIT, 20); q.data.attributes["kayma"].data.foreach_set("vector", [c for k in kay for c in k]); return q
    o += [cati(-1, 7, 10, ((-.62, .3, 2, 5), (1.0, 1.36, 3, 5), (-1.6, -1.3, 4, 6))), cati(1, 3, 6)]
    for s, t0, t1 in ((-1, 0, 1.02), (1, 0, 1.02)): a, b, c, d = slope(s, -W, t0), slope(s, W, t0), slope(s, W, t1), slope(s, -W, t1); o.append(quad(a, b, c, d, KARA, (0, s, .8)))
    for x in (-W, W): # Kalkan duvarı ve kirişler
        bm = bmesh.new(); f = bm.faces.new([bm.verts.new(p) for p in ((x * .96, -D * .95, -.1), (x * .96, D * .95, -.1), (x * .96, D * .95, ze + .05), (x * .96, 0, zr - .05), (x * .96, -D * .95, ze + .05))]); f.normal_update()
        if f.normal.x * x < 0: f.normal_flip()
        o.append(kabuk(bm, SIVA)); o += [tahta((x * .99, 0, 0), (x * .99, 0, zr - .1), .1, .1), tahta((x * .99, -D * .9, .4), (x * .99, D * .9, .42), .1, .1)] + [tahta((x * 1.02, s * .02, zr + .06), (x * 1.02, s * D * 1.06, ze + .0), .07, .14) for s in (-1, 1)]
    o += [quad((-W * .96, -D * .93, -.1), (W * .96, -D * .93, -.1), (W * .96, -D * .93, ze + .1), (-W * .96, -D * .93, ze + .1), SIVA, (0, -1, 0)), tahta((-W - .1, 0, zr + .07), (.3, 0, zr + .05), .16, .1), tahta((.34, 0, zr + .03), (W + .1, 0, zr + .06), .16, .1)] + [tahta((x, -D * .95, -.1), (x + .02, -D * .95, ze + .05), .1, .08) for x in (-1.6, -.75, .4, 1.6)]
    # Çatı penceresi (cumba)
    cx, y0, z0, w, h = -.16, -.98, .78, .34, .62; o += [put(block((.05, .62, h), TAHTA, .005, 0, .008), (cx + s * w, y0 + .3, z0 + h / 2)) for s in (-1, 1)] + [tahta((cx - w, y0, z0), (cx + w, y0, z0), .09, .06), tahta((cx - w, y0, z0 + h), (cx + w, y0, z0 + h), .08, .06), tahta((cx, y0 - .012, z0), (cx, y0 - .012, z0 + h), .03, .03), tahta((cx - w, y0 - .012, z0 + h * .55), (cx + w, y0 - .012, z0 + h * .55), .03, .03)]
    for s in (-1, 1): # Cumbanın küçük çatısı
        for k in range(3): o.append(put(block((.5, .27, .035), KIREMIT, .008, 0, .008), (cx + s * .22, y0 - .02 + k * .24, z0 + h + .15 + k * .012), (.03, s * .55, 0)))
    o += [quad((cx - w, y0 + .06, z0 + h), (cx + w, y0 + .06, z0 + h), (cx + .01, y0 + .06, z0 + h + .27), (cx - .01, y0 + .06, z0 + h + .27), TAHTA, (0, -1, 0)), carve(put(block((.24, .02, .15), PAS, .003, 0, .005), (cx, y0 + .02, z0 + h + .1)), KAPI_NO, (cx, y0, z0 + h + .1), (.22, 0, 0), (0, 0, .15), (0, -1, 0))]
    # İçerideki: camın ardında başlıklı bir karaltı, elini cama dayamış.
    s_ = [put(orb(.095, KARA, 1, .004, scale=(1, .3, 1.15)), (cx + .11, y0 + .035, z0 + .33)), put(lathe([(.17, 0), (.15, .12), (.07, .24)], KARA, 6, .004), (cx + .11, y0 + .04, z0 + .0), (0, 0, 0), (1, .25, 1)), tube([(V((cx - .02, y0 + .03, z0 + .08)), .03), (V((cx - .12, y0 + .025, z0 + .22)), .024), (V((cx - .13, y0 + .02, z0 + .3)), .035)], KARA, 5)]; o += s_
    # Baca, ondan çıkan mantar, sepetli makara
    o += [put(block((.42, .42, .95), TAS, .02, 1, .03), (1.12, .25, 1.95), (.02, .05, .1)), put(block((.52, .52, .1), TAS, .015, 0, .02), (1.14, .25, 2.44), (.02, .05, .1)), put(kap(.42, .24, SOLUK, 13, .08, sark=.05, halka=(.94, .7, .4)), (1.16, .22, 2.62), (.1, .1, 0)), tube([(V((1.13, .25, 2.4)), .11), (V((1.16, .22, 2.66)), .08)], SAP, 7)]
    o += [tahta((cx + w + .05, y0 + .1, z0 + h + .05), (cx + w + .2, y0 - .5, z0 + h + .18), .05, .05), tube(iplik((cx + w + .19, y0 - .47, z0 + h + .16), (cx + w + .2, y0 - .5, .4), 0, .01, 2), IP, 3), put(lathe([(.09, 0), (.13, .12), (.125, .13), (.08, .03)], DERI, 8, .004), (cx + w + .2, y0 - .5, .16)), *[tube([(V((cx + w + .2 + s * .12, y0 - .5, .28)), .007), (V((cx + w + .2, y0 - .5, .42)), .007)], IP, 3) for s in (-1, 1)]] + move(mek((0, 0, 0), 0, .8, 1.1, 0, True), (cx + w + .2, y0 - .52, .3), (0, 0, .2))
    # Orman: mahyadan patlayan büyük şapka, saçakta raflar, yosunlu kökler
    o += [put(kap(.75, .5, MOR, 17, .06, sark=.12, halka=(.96, .8, .55, .28)), (-1.0, .1, 2.45), (.16, -.14, 0)), tube([(V((-.85, .1, 1.7)), .2), (V((-.92, .1, 2.15)), .15), (V((-1.0, .1, 2.5)), .13)], SAP2, 9, .015)] + mantar((-1.45, -.3, 1.7), .3, .24, MOR, SAP2, (-.1, -.12), sides=10) + mantar((-.5, .1, 2.05), .16, .13, MOR)
    o += [kok([(W, .6, 1.5), (1.5, -.1, 2.0), (1.3, -.62, 1.36), (1.52, -1.1, .85), (1.4, -1.5, .3), (1.6, -1.9, -.05)], .09, 6, .4), kok([(-1.2, .3, 2.0), (-1.05, -.3, 1.8), (-1.3, -.8, 1.2), (-1.12, -1.25, .65), (-1.4, -1.6, .1), (-1.3, -1.95, -.05)], .08, 6, .4), kok([(.7, .2, 2.0), (.62, -.4, 1.68), (.78, -.9, 1.1), (.66, -1.35, .55), (.8, -1.7, -.03)], .055, 5, .4)]
    for x, t, r in ((.5, .93, .2), (.95, .98, .17), (-.55, .98, .2), (1.2, .62, .15)): p = slope(-1, x, t, .05); o.append(rafli(p, -P2, r, PASLI))
    o += [kesek((x, y, .0), r, (1.5, 1, .6)) for x, y, r in ((-1.5, -1.45, .3), (0.1, -1.5, .22), (1.1, -1.5, .3), (1.9, -.6, .3), (-1.95, .2, .32), (1.85, .7, .3), (-1.0, 1.5, .3), (.8, 1.5, .3))] + egrelti((-.55, -1.6, 0), 5, .35) + mantar((.55, -1.72, 0), .18, .1, MAVIS) + mantar((.68, -1.62, 0), .11, .07, MAVIS) + [y for k in range(3) for y in mek((-.05 + k * .13, -1.68 + k * .05, .03 + k * .01), k * .9, .95)]
    ekle("ev_yikik", o, isik=[((cx, y0 - .15, z0 + .3), .75, KEHRIBAR, 1.1), ((cx, -1.7, 0), .7, KEHRIBAR, .35), ((.6, -1.65, 0), .5, MAVI, .7)])
    cam = quad((cx - w, y0 + .07, z0), (cx + w, y0 + .07, z0), (cx + w, y0 + .07, z0 + h), (cx - w, y0 + .07, z0 + h), LAMBA, (0, -1, 0)); glow("ev_yikik", cam)
ev()

# ================= Posta arabası: atları kök çekti. Koşum yere giriyor; kapısı içeriden kilitli.
def cark(r, n=12, eksik=()):
    o = [tube([(V((math.cos(a) * r, 0, math.sin(a) * r)), .042) for a in [math.tau * k / n for k in range(n - len(eksik) + 1)]], TAHTA, 4), put(lathe([(.09, -.07), (.09, .07)], TAHTA, 8, 0), rot=(P2, 0, 0)), put(lathe([(.045, 0), (.03, .05)], PAS, 6, 0), (0, -.07, 0), (P2, 0, 0))]
    return o + [tube([(V((0, 0, 0)), .025), (V((math.cos(a) * r, 0, math.sin(a) * r)), .022)], TAHTA, 3) for k, a in enumerate([math.tau * k / 7 + .2 for k in range(7)]) if k not in eksik]
def araba():
    g = []; L, D, z0, z1 = 1.0, .58, .5, 1.42
    g += [carve(put(block((L * 2, .05, z1 - z0), TAHTA, .01, 2, .012), (0, -D, (z0 + z1) / 2)), PARCEL, (0, -D, .82), (.52, 0, 0), (0, 0, .5), (0, -1, 0)), put(block((L * 2, .05, z1 - z0), TAHTA, .01, 1, .012), (0, D, (z0 + z1) / 2))] + [put(block((.05, D * 2, z1 - z0), TAHTA, .01, 1, .012), (s * L, 0, (z0 + z1) / 2)) for s in (-1, 1)]
    for x in (-.98, -.36, .36, .98): g.append(tahta((x, -D - .035, z0 - .03), (x, -D - .035, z1 + .02), .07, .035))
    g += [tahta((-L - .02, -D - .035, z), (L + .02, -D - .035, z), .07, .035) for z in (z0, z1)] + [put(block((.36, .03, .3), KARA, 0, 0, 0), (x, -D - .012, 1.16)) for x in (-.67, .67)] + [put(block((.4, .025, .045), PAS, .002, 0, .004), (0.0, -D - .05, z)) for z in (.62, 1.2)] + [link((.26, -D - .07, .9), (0, 0, 1), (1, 0, 0), .1, .08, .01, PAS, 6)]
    bm = bmesh.new(); rows = [] # Kubbeli dam
    for x in (-L - .1, -.35, .35, L + .1): rows.append([bm.verts.new((x, y, z1 + .02 + .24 * (1 - (y / (D + .1)) ** 2) + R(-.015, .015))) for y in [(-1 + 2 * k / 6) * (D + .1) for k in range(7)]])
    for a, b in zip(rows, rows[1:]):
        for k in range(6): bm.faces.new((a[k], b[k], b[k + 1], a[k + 1]))
    d = kabuk(bm, DERI, 60); g += [d, quad((-L - .1, -D - .1, z1 + .02), (L + .1, -D - .1, z1 + .02), (L + .1, -D - .08, z1 - .06), (-L - .1, -D - .08, z1 - .06), TAHTA, (0, -1, 0))]
    g += [tahta((-1.0, -.3, z0 - .08), (1.5, -.3, z0 - .1), .1, .09), tahta((-1.0, .3, z0 - .08), (1.5, .3, z0 - .1), .1, .09), put(block((.4, 1.0, .06), DERI, .01, 0, .015), (1.25, 0, .82)), put(block((.06, 1.0, .5), TAHTA, .008, 0, .01), (1.5, 0, .72), (0, .3, 0)), tahta((1.02, 0, z0), (1.45, 0, .8), .9, .05)]
    g += [*parcel_box((-.55, .05, 1.63), .2, (.42, .32, .26), LABEL), *parcel_box((-.1, -.12, 1.65), -.4, (.3, .24, .18), None), *parcel_box((-.5, .06, 1.88), .7, (.26, .22, .16), None)]
    g += [tahta((.35, -.5, 1.6), (.85, -.5, 1.55), .04, .04), tahta((.35, .5, 1.6), (.85, .5, 1.55), .04, .04)] + [put(x, (-.72, -D - .14, .42)) for x in cark(.42)] + [put(x, (.85, -D - .14, .33), (0, .3, 0)) for x in cark(.33, 11, (2,))]
    move(g, (0, 0, -.13), (.05, .11, 0)); o = g
    o += [put(kap(.55, .36, MOR, 16, .07, sark=.1, halka=(.96, .8, .5, .22)), (.42, .1, 1.95), (.14, .1, 0)), tube([(V((.36, .1, 1.3)), .17), (V((.4, .1, 1.7)), .12), (V((.42, .1, 1.98)), .11)], SAP2, 8)] + mantar((.05, .3, 1.5), .22, .17, MOR, SAP2) + mantar((.75, -.3, 1.38), .16, .13, MOR, SAP2, (.05, -.08))
    for x, a in ((-1.05, .15), (-.35, -.1), (.55, .1), (1.02, -.1)): o.append(kok([(x + a, .5, 1.3), (x, 0, 1.62 - x * .11), (x - a, -.6, 1.34 - x * .11), (x - a * .4, -.74, .95), (x + a, -.76, .5), (x + a * 1.5, -.95, -.04)], .06, 5, .45))
    for x, z, r in ((-.68, .78, .2), (-.48, .95, .15), (.62, .66, .18), (-1.02, 1.1, .16)): o.append(rafli((x, -.66, z), -P2, r, PASLI))
    # Koşum: iki ok ve dizgin toprağa çekilmiş; ucunda bir at nalı.
    o += [tahta((1.3, -.25, .25), (2.35, -.33, .02), .07, .06), tahta((1.3, .3, .25), (2.1, .42, .06), .07, .06), tube(iplik((1.4, -.1, .62), (2.4, -.05, -.02), .1, .013, 4), DERI, 3), tube(iplik((1.4, .1, .62), (2.35, .2, -.02), .15, .013, 4), DERI, 3), tube([(V((2.45 + math.cos(a) * .08, -.3 + math.sin(a) * .1, .03)), .014) for a in (-.6, .3, 1.2, 2.2, 3.1, 3.9)], PAS, 4)] + [kok([(2.0, .3, -.05), (2.2, 0, .1), (2.35, -.2, .06), (2.6, -.45, -.05)], .055, 5, .4)]
    o += mek((-.2, -1.05, .02), .3, 1) + mek((.1, -1.15, .02), -.6, 1) + [kesek((x, y, 0), r, (1.6, 1, .5)) for x, y, r in ((-.9, -.95, .25), (.3, -.85, .25), (1.2, -.9, .22), (-1.3, .2, .28), (0, .85, .3))] + mantar((-1.25, -.9, 0), .22, .12, MAVIS) + mantar((-1.12, -1.02, 0), .13, .08, MAVIS) + egrelti((.75, -1.1, 0), 5, .3)
    ekle("kervan", o, isik=[((-1.2, -.95, .1), .55, MAVI, .9), ((-.67, -.7, 1.0), .35, MAVI, .5)])
araba()

# ================= Kurye: oturup bir şarkı kadar dinlenmek istedi. Çantası kucağında, açılmamış; mantar en çok onu sevmiş.
def kurye():
    o = [kesek((0, .32, .15), .42, (1.2, .9, 1.0)), kok([(-.75, .7, -.05), (-.4, .72, .12), (0, .78, .2), (.45, .7, .1), (.9, .5, -.05)], .1, 6, .4)]
    o += move(ribs((0, 0, 0), 0, 5, 1.1), (0, .16, .2), (-1.25 + math.pi, 0, math.pi)) if False else []
    o += [tube([(V((0, .02, .1)), .035), (V((0, .1, .32)), .03), (V((0, .13, .55)), .028), (V((.02, .08, .72)), .025)], KEMIK, 5)]
    for k in range(5):
        for s in (-1, 1):
            z = .3 + k * .075; w = .17 - abs(k - 2.4) * .018; o.append(tube([(V((s * w * math.sin(t), .11 - w * .85 * (1 - math.cos(t)), z - .02 * t)), .013) for t in (.15, .9, 1.6, 2.3)], KEMIK, 4))
    o += skull((.06, .02, .7), .25, 1.0, .25) + uzun_kemik((-.13, -.18, .14), -P2 - .25, .46, .028, .12) + uzun_kemik((.15, -.18, .14), -P2 + .22, .46, .028, .1) + uzun_kemik((-.22, -.55, .1), -P2 + .1, .42, .024, -.25) + uzun_kemik((.24, -.55, .1), -P2 - .05, .42, .024, -.25)
    for s in (-1, 1): o += [put(block((.11, .26, .12), DERI, .01, 0, .03), (s * .25, -.83, .06), (.0, 0, s * .3)), put(lathe([(.07, 0), (.06, .14), (.075, .17)], DERI, 7, .006), (s * .25, -.74, .06))]
    o += [tube([(V((s * .2, .12, .62)), .026), (V((s * .3, -.02, .42)), .022), (V((s * .26, -.18, .33)), .02), (V((s * .1, -.29, .33)), .018)], KEMIK, 5) for s in (-1, 1)]
    # Soluk pelerin: yıllar rengini almış, yosun yerine koymuş.
    bm = bmesh.new(); rows = []
    for r, z, y in ((.44, .0, .22), (.36, .28, .2), (.27, .52, .16), (.2, .68, .12), (.17, .82, .1), (.12, .95, .12)): rows.append([bm.verts.new((math.cos(a) * r * (1 + .1 * math.sin(a * 5 + z * 4)), y + math.sin(a) * r * .8, z)) for a in [math.radians(-42 + 264 * k / 12) for k in range(13)]])
    for a, b in zip(rows, rows[1:]):
        for k in range(12): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k])); 
    bm.faces.new(rows[-1]); c = kabuk(bm, BEZ, 70); o.append(c)
    b = V((0, -.24, .24)); o += [put(block((.42, .24, .28), DERI, .015, 1, .035), b, (.15, 0, .05)), carve(put(block((.4, .03, .2), DERI, .006, 0, .01), b + V((0, -.14, .05)), (.1, 0, .05)), PARCEL, b + V((0, -.16, .03)), (.3, 0, 0), (0, 0, .2), (0, -1, 0)), tube([(V((-.18, .1, .66)), .018), (V((-.24, -.08, .5)), .018), (b + V((-.2, 0, .12)), .018)], DERI, 4), put(block((.05, .02, .05), KOR, 0, 0, .006), b + V((0, -.175, -.03)))]
    for k, (x, t) in enumerate(((-.1, .3), (.03, -.15), (.12, .4))): o += move(mek((0, 0, 0), 0, .8, 1.25, 0, True), b + V((x, .02 + k * .02, .19)), (0, t, .1))
    o += mantar(b + V((-.12, .04, .1)), .2, .09, MAVIS, lean=(-.04, -.05)) + mantar(b + V((.16, .02, .1)), .15, .07, MAVIS, lean=(.05, -.05)) + mantar((.15, .1, .9), .13, .085, MAVIS, lean=(.08, .03)) + mantar((.04, .13, .94), .07, .05, MAVIS) + mantar((-.42, .0, 0), .22, .12, MAVIS, lean=(-.05, -.05)) + mantar((.45, -.1, 0), .14, .08, MAVIS)
    o += [kok([(.7, -.2, -.04), (.42, -.4, .06), (.2, -.5, .2), (-.08, -.52, .18), (-.4, -.6, -.03)], .035, 5, .5)]
    ekle("iskelet", o, isik=[(b + V((0, 0, .2)), .55, MAVI, 1.1), ((.08, 0, .95), .3, MAVI, .6)])
kurye()

# ================= Toplayıcının kampı: çorba hâlâ kaynıyor. Yanında okunmuş, düzgün katlanmış bir mektup: ormana yem etmiyor.
def kamp():
    o = []; c = V((-.35, 0, 0)); tepe = c + V((0, 0, 1.45))
    for a in (.5, 2.6, 4.7): b = c + V((math.cos(a) * .55, math.sin(a) * .55, -.03)); o.append(tube([(b, .03), (tepe + (tepe - b).normalized() * .16, .024)], TAHTA, 5))
    o += [tube([(tepe + V((-.05, 0, -.03)), .02), (tepe + V((.06, .02, .0)), .022)], IP, 5), *chain([tepe - V((0, 0, .05)), c + V((0, 0, .78))], PAS, .19, .012), put(lathe([(.1, 0), (.21, .06), (.25, .18), (.22, .3), (.25, .33), (.22, .34), (.2, .28)], DEMIR, 12, .004), c + V((0, 0, .36))), tube([(c + V((math.cos(a) * .22, 0, .68 + math.sin(a) * .14)), .01) for a in (0, .8, 1.57, 2.3, 3.14)], DEMIR, 4), put(leke_(.205, CORBA, 11, 1, 1, .0, .02), c + V((0, 0, .66))), *basi_dizi([(c + V((.06, .05, .665)), .05), (c + V((-.08, -.04, .665)), .045)], SOLUK), tahta(c + V((.05, -.08, .62)), c + V((.27, -.26, .86)), .025, .02)]
    o += [cakil(c + V((math.cos(a) * .33, math.sin(a) * .33, .03)), R(.07, .1)) for a in [k * .79 for k in range(8)]] + [tube([(c + V((math.cos(a) * .3, math.sin(a) * .3, .03)), .035), (c + V((math.cos(a + .2) * .03, math.sin(a + .2) * .03, .1)), .03)], KABUK, 5) for a in (.2, 1.5, 2.9, 4.1, 5.3)] + [damla(c + V((R(-.12, .12), R(-.12, .12), .06)), R(.035, .06), KOR) for _ in range(5)]
    # Kurutma sırığı: şapkalar boy sırasında, biri eksik.
    for x, y in ((.45, .48), (1.35, .4)): o += [tube([(V((x, y, -.05)), .035), (V((x + R(-.03, .03), y, 1.12)), .028)], TAHTA, 5), tube([(V((x, y, 1.05)), .022), (V((x + .02, y - .08, 1.22)), .015)], TAHTA, 4), tube([(V((x, y, 1.05)), .022), (V((x + .02, y + .08, 1.22)), .015)], TAHTA, 4)]
    o.append(tube([(V((.35, .48, 1.14)), .022), (V((1.46, .4, 1.13)), .02)], TAHTA, 5)); s2 = iplik((.45, .46, .78), (1.35, .38, .76), .06, .009, 4); o.append(tube(s2, IP, 3))
    for k in range(6):
        if k == 3: continue
        x = .54 + k * .15; r = .05 + k * .01; o += [tube([(V((x, .465 - k * .013, 1.13)), .005), (V((x, .465 - k * .013, .99)), .005)], IP, 3), basi((x, .465 - k * .013, .93), r, PASLI if k % 2 else MOR, .8, (R(-.5, .1), R(-.3, .3)))]
    for k in range(4): p = s2[0][0].lerp(s2[-1][0], (k + .5) / 4); o.append(basi(p - V((0, 0, .1)), .055, SOLUK if k % 2 else PASLI, .8, (-.5, R(-.3, .3))))
    # Yatak rulosu, sepet, bıçaklı kütük, mektup
    o += [put(lathe([(.02, -.36), (.13, -.35), (.14, 0), (.13, .35), (.02, .36)], BEZ, 10, .008), (.95, -.42, .13), (P2, 0, 1.2)), *[put(lathe([(.143, 0), (.148, .02), (.143, .04)], DERI, 10, 0), (.95 + math.sin(1.2) * d, -.42 - math.cos(1.2) * d, .13), (P2, 0, 1.2)) for d in (-.2, .17)], put(lathe([(.14, 0), (.19, .1), (.21, .2), (.2, .21), (.16, .1)], DERI, 10, .006), (.25, -.55, 0)), tube([(V((.25 + math.cos(a) * .2, -.55, .19 + math.sin(a) * .18)), .012) for a in (0, .8, 1.57, 2.3, 3.14)], DERI, 4)] + basi_dizi([((.2, -.58, .19), .08), ((.31, -.5, .2), .075), ((.29, -.62, .2), .06), ((.18, -.47, .19), .06)], MOR)
    o += [lathe_at([(.17, -.03), (.16, .2), (.15, .22)], KABUK, (-1.0, -.35, 0)), put(leke_(.15, HALKA, 10, 1, 1, 0, .03), (-1.0, -.35, .222)), put(block((.16, .025, .006), DEMIR, 0, 0, 0), (-.96, -.34, .3), (0, 1.1, .4)), put(block((.1, .03, .025), TAHTA, 0, 0, .005), (-.91, -.32, .4), (0, 1.1, .4))] + mek((-1.03, -.4, .235), .5, .8) + [put(lathe([(.045, 0), (.05, .07), (.045, .075), (.04, .02)], CLAY_, 8, .002), (-.72, -.5, 0))]
    ekle("kamp", o, isik=[(c + V((0, 0, .08)), .75, KEHRIBAR, 1.3), (c + V((0, 0, .6)), .45, KEHRIBAR, .35)])
CORBA = isikli(crypt("o_corba", "3a1c0a", "8a5220", "d09a4a", scale=3.0, edge=.2)); CLAY_ = isikli(crypt("o_comlek", "221c1a", "6a5344", "a88b70", scale=2.0, edge=.7)); FINE[CORBA.name] = FINE[CLAY_.name] = 1.0
basi_dizi = lambda lst, mat: [basi(p, r, mat, .8, (R(-.4, .4), R(-.4, .4))) for p, r in lst]
lathe_at = lambda pr, mat, p, r=(0, 0, 0): put(lathe(pr, mat, 10, .01, 4), p, r)
kamp()

# ================= Taş çember: kasabadan da eski. Her taşta bir kapı numarası; sonuncusu henüz boş.
def cember():
    o = [put(leke_(.72, YER_NUR, 14, 1, .95, .012, .25), (0, 0, 0))]
    for k in range(7):
        a = math.tau * k / 7 + .22; h = (1.15, .85, 1.0, .7, 1.2, .9, 1.05)[k]; p = V((math.cos(a) * 1.3, math.sin(a) * 1.25, 0)); t = a + P2 # yüzü içe bakar ama kamera için -Y yüzü de oymalı
        if k == 5: b = put(put(block((.4, .26, 1.0), TAS, .035, 0, .05, taper=.15), rot=(P2 - .1, 0, .5)), p + V((0, .1, .12)))
        else: b = put(put(block((.42, .24, h), TAS, .035, k % 2, .05, taper=.2), (0, 0, h / 2 - .06), (R(-.06, .06), R(-.08, .08), R(-.35, .35) if p.y > -.4 else R(-.4, .4))), p); carve(b, (KAPI_NO, TALLY, KAPI_NO, BAND, KAPI_NO, 0, 1)[k] if k != 6 else KAPI_NO, p + V((0, -.12, h * .55)), (.32, 0, 0), (0, 0, .3), (0, -1, 0)) if k != 6 else None
        o.append(b); q = p * .8; o += mantar((q.x, q.y, 0), R(.1, .2), R(.06, .1), MAVIS, lean=(-q.x * .05, -q.y * .05))
        if k in (0, 2, 4): o.append(rafli(p + V((.02, -.12, h * .3)), -P2, .11, PASLI))
    for k in range(7): a = math.tau * k / 7; q = V((math.cos(a) * .78, math.sin(a) * .74, 0)); o += mantar(q, R(.06, .13), R(.04, .07), MAVIS, ks=3, sides=6)
    o += mek((.05, 0, .03), .3, 1) + mek((-.08, .06, .025), -.5, 1); ekle("tas_cember", o, isik=[((0, 0, .1), 1.5, MAVI, 1.0)])
YER_NUR = sapka(isikli(crypt("o_ag", "0a0c18", "16203a", "2c4468", scale=2.0, edge=.1, bump=.5, moss=.1, moss_color="2f6b56")), damar=1.0, kenar=0, ust_iz=.2); FINE[YER_NUR.name] = .9
cember()

# ================= Kütük: içi boş; birinin saklandığı yerdi (battaniye ucu görünür).
def kutuk():
    pr = [(.24, -1.05), (.3, -1.0), (.29, -.4), (.27, .2), (.28, .75), (.31, .98), (.24, 1.05), (.17, .8)]
    g = put(lathe(pr, KABUK, 11, .035, 2.5), rot=(0, P2, 0)); o = [put(g, (0, 0, .24), (0, .03, 0)), put(leke_(.2, KARA, 9, 1, 1, 0, .05), (.95, 0, .22), (0, P2, 0)), put(leke_(.27, HALKA, 10, 1, 1, 0, .06), (-1.03, 0, .27), (0, -P2, 0))]
    for x, y, z, r in ((-.7, -.24, .32, .2), (-.42, -.25, .24, .24), (-.1, -.23, .36, .18), (.3, -.25, .27, .22), (.6, -.24, .38, .16)): o.append(rafli((x, y, z), -P2, r, PASLI))
    o += mantar((-.3, .02, .5), .15, .11, MOR, lean=(-.03, -.04)) + mantar((-.12, .06, .5), .1, .08, MOR) + mantar((.45, .0, .48), .17, .1, MAVIS, lean=(.04, -.04)) + [tube([(V((.2, .1, .4)), .07), (V((.3, .2, .7)), .05), (V((.28, .25, .9)), .02)], KABUK, 6), put(block((.34, .3, .05), BEZ, .025, 1, .01), (1.02, -.05, .05), (.1, .15, .2))] + egrelti((-.95, .28, 0), 4, .3) + [kesek((x, -.22, 0), .14, (1.6, .8, .5)) for x in (-.8, 0, .7)]
    ekle("kutuk", o, isik=[((.45, -.1, .55), .4, MAVI, .8)])
kutuk()
ekle("egrelti", egrelti((0, 0, 0), 9, .62, .55), egrelti((.03, .02, 0), 5, .36, .9), [tube([(V((.02, .03, 0)), .014), (V((.05, .02, .22)), .012), (V((.02, .0, .32)), .012), (V((-.03, .0, .3)), .012), (V((-.02, .0, .25)), .01)], OT, 4)], mantar((.2, -.22, 0), .09, .05, MAVIS), isik=[((.2, -.22, .05), .35, MAVI, .7)]) # Açılmamış sarmal sürgün: her sabah biraz daha

# ================= Köprü: iki yakayı kökler tuttu, tahtaları birileri hâlâ yeniliyor (ikisi yeni). X boyunca 4 m.
def kopru():
    o = []; yz = lambda x: .05 - .1 * (1 - (x / 2.1) ** 2)
    for s in (-1, 1): o += [kok([(-2.35, s * .62, .1), (-1.9, s * .74, -.02), (-1, s * .7, yz(-1) - .14), (0, s * .72, yz(0) - .16), (1, s * .7, yz(1) - .14), (1.9, s * .76, -.02), (2.35, s * .6, .1)], .13, 7, .8), kok([(-2.2, s * .4, -.1), (-1.2, s * .3, -.45), (0, s * .45, -.38), (1.2, s * .25, -.5), (2.2, s * .5, -.1)], .09, 5, .7)]
    x = -1.95; k = 0
    while x < 1.95:
        w = R(.2, .27)
        if k != 9: yeni = k in (4, 11); o.append(put(block((w - .02, 1.62 + R(-.12, .1), .055), HALKA if yeni else TAHTA, .01, 0, .01), (x + w / 2, R(-.05, .05), yz(x + w / 2) - .02 + R(-.012, .012)), (R(-.03, .03), R(-.05, .05), R(-.05, .05))))
        x += w; k += 1
    for s in (-1, 1):
        for x in (-1.95, 0, 1.95): o += [tube([(V((x, s * .84, yz(x) - .2)), .045), (V((x + R(-.03, .03), s * .88, yz(x) + .72)), .035)], KOK if x else TAHTA, 6)]
        for a, b in ((-1.95, 0), (0, 1.95)): o.append(tube(iplik((a, s * .88, yz(a) + .66), (b, s * .88, yz(b) + .66), .1, .018, 5), IP, 4))
        o += [rafli((x, s * .84, .0), s * P2, .13, SOLUK) for x in (-1.2, .8)]
    # Geçenler dilek yerine zarf bağlamış; mantar alttan uzanıp okumaya çalışır.
    for x, t in ((-1.3, .2), (-.6, -.2), (1.0, .15)): o += move(mek((0, 0, 0), 0, .9, P2, 0, True), (x, -.9, yz(x) + .5), (0, t, 0)) + [tube(iplik((x, -.88, yz(x) + .64), (x, -.9, yz(x) + .56), 0, .006, 1), IP, 3)]
    o += mantar((-2.05, -.98, 0), .2, .12, MAVIS, lean=(.05, -.03)) + mantar((2.1, -.95, 0), .16, .1, MAVIS); ekle("kopru", o, isik=[((-2.05, -1, .1), .5, MAVI, .7), ((2.1, -.95, .1), .5, MAVI, .7)])
kopru()

if "--olc" in sys.argv:
    print("üçgen:", {n: sum(len(p.vertices) - 2 for p in o.data.polygons) for n, o in parts.items()}); sys.exit()

# ================= Pişirme (yöntem MDL_030'da)
for n, o in parts.items(): o.name = o.data.name = n
exec(compile("# ================= Hiç" + _src.split("# ================= Hiç")[1].split("bake_weighted(list(")[0], "MDL_030.py", "exec"))
_n = sum(len(o.data.polygons) for o in [*parts.values(), *lights.values()]); print("kulesiz üçgen:", _n); assert _n < 41800 # Kuleler 3100 kadar; bütçeyi uzun pişirmeden önce denetle
bake_weighted(list(parts.values()), "orman", (1024 if "--taslak" in sys.argv else 2048), 2 if FAST else 8)
for name, l in lights.items(): parts[name] = join([parts[name], l], name)

# ================= Uzak silüetler: titan mantarlar ve eğilmiş çan kulesi. Dokuda yer tutmaz; ışıklı yeri parlak bir dokuyu paylaşır.
def yerbul(name, test): # Karodan bir yüz seç, orta uv'si
    me = parts[name].data; p = max((p for p in me.polygons if test(p)), key=lambda p: p.area); return sum((me.uv_layers[0].data[l].uv for l in p.loop_indices), V((0, 0))) / len(p.loop_indices)
KOYU = yerbul("zemin_15", lambda p: p.normal.z > .95 and abs(p.center.z) < .03); PARLAK = None
def uzak(name, *objs):
    o = [x for y in objs for x in (y if isinstance(y, (list, tuple)) else [y])]; t = join(o, name); nurlu = [t.data.materials[p.material_index].name in ("o_nur", "o_kor") for p in t.data.polygons]; kor = [t.data.materials[p.material_index].name == "o_kor" for p in t.data.polygons]
    t.data.materials.clear(); t.data.materials.append(bpy.data.materials["boya"])
    while t.data.uv_layers: t.data.uv_layers.remove(t.data.uv_layers[0])
    uv = t.data.uv_layers.new(name="UVMap").data
    for p in t.data.polygons:
        p.material_index = 0
        for l in p.loop_indices: c = t.data.vertices[t.data.loops[l].vertex_index].co; uv[l].uv = (ISIK_KOR if kor[p.index] else ISIK_NUR) if nurlu[p.index] else KOYU + V((math.sin(c.x * .7 + c.y), math.sin(c.z * .5 + c.y))) * .004
    parts[name] = t
def isik_uv(name, renk): # Atlastan en doygun noktayı bul
    img = bpy.data.images["orman_renk"]; import numpy as np
    a = np.array(img.pixels[:]).reshape(img.size[1], img.size[0], 4); s = np.minimum(a[..., 1], a[..., 2]) - a[..., 0] if renk == "mavi" else a[..., 0] - a[..., 2] * 1.6
    k = 12; t = s[: s.shape[0] // k * k, : s.shape[1] // k * k].reshape(s.shape[0] // k, k, s.shape[1] // k, k).min((1, 3)); y, x = np.unravel_index(t.argmax(), t.shape); return V(((x + .5) * k / img.size[0], (y + .5) * k / img.size[1]))
ISIK_NUR, ISIK_KOR = isik_uv("nur", "mavi"), isik_uv("kor", "kor")
def titan(x, y, h, r, l, sides=12, kh=.5, sark=.25, isik=5):
    sides = max(8, sides - 4)
    a, t = V((x, y, 0)), V((x + l, y, h)); m = a.lerp(t, .5) - V((l * .4, 0, 0)); o = [tube([(a, r * .3), (a.lerp(m, .5), r * .19), (m, r * .15), (m.lerp(t, .6), r * .13), (t, r * .17)], TAS, 5, .15), put(kap(r, r * kh, TAS, sides, .06, sark=r * sark, halka=(.95, .75, .45, .18), ic=.2), t - V((0, 0, r * .12)), (-.12, l * .03, 0)), put(kap(r * .34, r * .05, TAS, 9, .1, sark=r * .1, halka=(.8, .4), ic=.6), m.lerp(t, .55))]
    for k in range(isik): b = -math.pi * (k + .5) / isik; q = t + V((math.cos(b) * r * .97, math.sin(b) * r * .97, -r * (sark + .1))); o.append(tube([(q + V((0, 0, .1)), .08), (q - V((0, 0, r * R(.1, .38))), .03)], NUR, 3))
    return o
def yama(p, r, ax=0.0): return put(leke_(r, NUR, 6, 1, .8, 0, .3), p, (P2, 0, ax))
uzak("kule_0", titan(0, 0, 17, 6.5, 1.2, 16, .5, .22, 10), titan(5.5, 1, 9.5, 3.2, 1.0, 11, isik=5), titan(-4.8, -1, 7, 2.4, -.8, 10, isik=4), [yama((x, -5.4 + abs(x) * .3, z), q) for x, z, q in ((-3.6, 18.1, .16), (-2.7, 18.9, .24), (-1.2, 18.0, .14), (.2, 19.2, .2), (1.5, 18.3, .28), (2.6, 19.0, .13), (3.9, 18.0, .2))])
uzak("kule_1", titan(0, 0, 21, 4.0, -1.5, 14, 1.0, .35, 8), titan(-3.8, .5, 14.5, 2.8, -1.0, 11, 1.0, .35), titan(3.2, -.5, 11, 2.3, 1.2, 10, 1.0, .35))
def can(): # Postanenin çan kulesi: eğilmiş, çanı düşmemiş; içinde kehribar bir ışık, demek biri kulede.
    o = [put(block((3.0, 3.0, 11), TAS, .12, 1, 0, taper=.12), (0, 0, 5.5)), put(block((3.3, 3.3, .5), TAS, .05, 0, 0), (0, 0, 11.2))] + [put(block((.5, .5, 2.6), TAS, .04, 0, 0), (x * 1.2, y * 1.2, 12.6)) for x in (-1, 1) for y in (-1, 1)] + [put(block((3.2, 3.2, .4), TAS, .05, 0, 0), (0, 0, 14.0)), put(lathe([(2.4, 0), (1.5, 1.4), (.6, 3.6), (.05, 5.6)], KIREMIT, 4, .08), (0, 0, 14.1), (0, 0, math.pi / 4)), put(lathe([(.8, 0), (.55, .4), (.42, 1.0), (.1, 1.3)], PAS, 7, 0), (.1, 0, 12.1), (0, .25, 0)), put(orb(.3, KOR, 1, 0), (-.5, -.7, 11.8))]
    o += [put(block((.5, .1, 1.1), KOR, 0, 0, 0), (.1, -1.42, 7.4))]; [put(x, rot=(0, .13, 0)) for x in o]
    return o + titan(-2.2, -1, 8.5, 2.6, -1.4, 11) + titan(3.0, -1.2, 5.6, 1.9, .9, 10) + [put(kap(1.5, .7, TAS, 10, .08, sark=.3, halka=(.9, .5)), (3.2, -.6, 13.2), (.1, .3, 0)), put(kap(1.1, .5, TAS, 9, .08, sark=.2, halka=(.9, .5)), (.4, -1.3, 10.2), (.4, 0, 0)), yama((3.2, -2.1, 13.1), .35), yama((.4, -2.5, 9.9), .3)]
uzak("kule_2", can())
for o in parts.values():
    for a in ("oyma", "yon", "kayma", "acik", "pay", "yer", "nur"):
        if a in o.data.attributes: o.data.attributes.remove(o.data.attributes[a])
export(list(parts.values()), "assets/models/MDL_070.glb", 90000 if FAST else 45000)
