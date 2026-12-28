"""MDL_060 Geri Dönen (boyanmış): teslim edemeden gömülmüş ulak. Loncanın kepi, pelerininin kalan parçası, yırtık çantası üstünde.
Tırnaklarında mezar toprağı var. Klipler: idle run attack hit die + yer (gömülü, eli dışarıda) cik (topraktan çıkar) gom (geri gömülür)."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(60)
SKIN = paint("deri", "131a1c", "46565a", "97a59a", scale=2.6, crack=.35, bump=.6, edge=.75, stain="4a2c3c")
BONE = paint("kemik", "3a322c", "9c9078", "e8dcc0", scale=3.2, crack=.4, edge=.8, stain="50401f")
SOIL = paint("toprak", "0c0807", "2e1f18", "5e4632", scale=3, bump=.9, edge=.5, moss=.25)
CAPE = paint("pelerin", "14080a", "42161a", "84443a", scale=2.4, stroke=(3, 3, .4), bump=.5, edge=.5, crack=.3, stain="2a2018", moss=.18, moss_color="4a3a26")
LEATHER = paint("mesin", "140c08", "50331c", "9c6c3c", scale=3, crack=.5, edge=.9)
PAPER = paint("kagit", "8a7048", "d0b888", "efdcb4", scale=3, stain="6a3a20", edge=.15)
BRASS = paint("pirinc", "3a2410", "a8782c", "ffd878", scale=4, edge=1)
DARK = paint("oyuk", "030405", "080b0d", "121a1c", scale=2, edge=.05)
EYE = light("goz", "3dff9a")
R = random.uniform; V = lambda *a: Vector(a)
bones = {"kok": (None, (0, 0, 0)), "kalca": ("kok", (0, .1, .56)), "gogus": ("kalca", (0, .02, .78)), "kafa": ("gogus", (0, -.24, 1.08)), "cene": ("kafa", (0, -.33, 1.0)), "pelerin": ("gogus", (0, .16, 1.04)), "pelerin2": ("pelerin", (0, .3, .74)), "canta": ("kalca", (-.24, .1, .66))}
for s, n in ((1, "sol"), (-1, "sag")):
    bones["kol_" + n] = ("gogus", (s * .25, -.08, 1.02)); bones["dirsek_" + n] = ("kol_" + n, (s * .42, -.14, .68)); bones["el_" + n] = ("dirsek_" + n, (s * .4, -.38, .4))
    bones["bacak_" + n] = ("kalca", (s * .13, .1, .54)); bones["diz_" + n] = ("bacak_" + n, (s * .19, -.02, .3)); bones["ayak_" + n] = ("diz_" + n, (s * .17, .1, .06))
arm = rig(bones); o = []
# Gövde: kambur, içine göçmüş karın, sayılan kaburga.
o.append(bind(tube([(V(0, .12, .5), .13), (V(0, .1, .6), .15), (V(0, .04, .72), .115), (V(0, -.01, .86), .19), (V(0, -.03, 1.0), .23), (V(0, -.08, 1.1), .15), (V(0, -.16, 1.13), .09)], SKIN, 10, .012), chain(["kalca", "gogus"], .1)))
for k in range(4): # Kaburga: deriyi zorlayan yaylar.
    z, w = .82 + k * .068, .185 + .02 * k
    for s in (-1, 1): o.append(bind(tube([(V(s * w * .5, .13, z + .03), .012), (V(s * w * 1.12, .0, z + .01), .018), (V(s * w * .75, -.2, z - .02), .016), (V(s * .03, -.235, z - .015), .006)], BONE, 4), "gogus"))
for k in range(6): # Omurga dikenleri.
    t = k / 5; p = V(0, .24 - .06 * t + .02 * math.sin(t * 3), .58 + t * .52); o.append(bind(tube([(p, .04), (p + V(0, .09, .03), .003)], BONE, 4), "kalca" if k < 2 else "gogus"))
# Kafa: etleri çekilmiş, bir gözü sağlam, bir gözü boşalmış.
o += [bind(put(orb(.155, SKIN, 3, .01, 4, scale=(.9, 1.05, 1.05)), (0, -.27, 1.14)), "kafa"), bind(put(orb(.1, BONE, 2, .006, scale=(.95, .8, .55)), (0, -.38, 1.05)), "kafa"), bind(put(orb(.095, BONE, 2, .006, scale=(.95, .95, .45)), (0, -.36, .985)), "cene")]
o += [bind(put(orb(.048, DARK, 1, 0, scale=(1, .6, .95)), (s * .062, -.392, 1.13)), "kafa") for s in (-1, 1)] + [bind(put(orb(.022, DARK, 1, 0, scale=(.8, .6, 1.4)), (0, -.445, 1.075)), "kafa")]
for k in range(5):
    x = (k - 2) * .032; o.append(bind(tube([(V(x, -.44 + abs(k - 2) * .008, 1.035), .011), (V(x, -.448 + abs(k - 2) * .008, .998), .006)], BONE, 4), "kafa")); o.append(bind(tube([(V(x + .012, -.425 + abs(k - 2) * .008, .99), .011), (V(x + .012, -.44 + abs(k - 2) * .008, 1.025), .004)], BONE, 4), "cene"))
eyes = [bind(put(orb(.026, EYE, 1, 0, scale=(1, .6, 1)), (.062, -.42, 1.132)), "kafa"), bind(put(orb(.017, EYE, 1, 0, scale=(1, .6, 1)), (-.062, -.41, 1.13)), "kafa")]
# Lonca kepi: yana kaymış, siperi kopuk; pirinç posta borusu rozeti hâlâ parlıyor.
o += [bind(put(lathe([(.165, 0), (.175, .03), (.185, .09), (.15, .15), (.05, .165)], CAPE, 10, .008), (.02, -.24, 1.2), (.18, .22, 0)), "kafa"), bind(put(block((.24, .13, .022), LEATHER, .006, 0, .008), (.0, -.41, 1.215), (.35, .2, .1)), "kafa"), bind(put(orb(.034, BRASS, 1, 0, scale=(1, .45, 1)), (.0, -.42, 1.275)), "kafa")]
for k in range(6): a = R(0, 6.3); o.append(bind(tube([(V(math.cos(a) * .13, -.24 + math.sin(a) * .13, 1.2), .012), (V(math.cos(a) * .19, -.2 + math.sin(a) * .16, 1.0 + R(-.06, .06)), .003)], SOIL, 3), "kafa"))
# Kollar yere değecek kadar uzun; pençeler kürek gibi.
for s, n in ((1, "sol"), (-1, "sag")):
    kol = chain(["gogus", "kol_" + n, "dirsek_" + n, "el_" + n], .05)
    o.append(bind(tube([(V(s * .13, -.04, 1.06), .1), (V(s * .26, -.08, 1.02), .092), (V(s * .35, -.11, .85), .06), (V(s * .42, -.14, .68), .066), (V(s * .42, -.27, .54), .052), (V(s * .4, -.38, .4), .045)], SKIN, 7, .006), kol, 7))
    o.append(bind(tube([(V(s * .43, -.1, .7), .05), (V(s * .47, .0, .74), .004)], BONE, 4), "dirsek_" + n))
    o.append(bind(put(orb(.068, SKIN, 1, .008, scale=(.85, .8, 1.1)), (s * .4, -.41, .34)), "el_" + n))
    for k in range(4):
        x = s * (.4 + (k - 1.5) * .04); o.append(bind(tube([(V(x, -.44, .33), .022), (V(x + s * (k - 1.5) * .03, -.52, .24), .02), (V(x + s * (k - 1.5) * .035, -.53, .06), .003)], SOIL if k % 2 else BONE, 4), "el_" + n))
    o.append(bind(tube([(V(s * .12, .1, .56), .1), (V(s * .17, .02, .42), .075), (V(s * .19, -.02, .3), .06), (V(s * .18, .06, .16), .045), (V(s * .17, .1, .06), .04)], SKIN if s > 0 else CAPE, 7, .008), chain(["bacak_" + n, "diz_" + n, "ayak_" + n], .05), 7))
    if s > 0: # Bir ayağı çıplak kemik, öbüründe lonca çizmesi kalmış.
        for k in (-1, 0, 1): o.append(bind(tube([(V(s * .17 + k * .025, .08, .06), .022), (V(s * .17 + k * .05, -.12, .015), .008)], BONE, 4), "ayak_" + n))
    else: o += [bind(put(block((.12, .27, .09), LEATHER, .008, 0, .025), (s * .17, .02, .045)), "ayak_" + n), bind(put(lathe([(.062, 0), (.075, .13)], LEATHER, 7, .008), (s * .17, .1, .05)), "ayak_" + n)]
# Pelerin artığı: iki yırtık şerit.
def rag(x0, w, hem, b):
    bm = bmesh.new(); rows = []
    for k, (y, z, q) in enumerate(((.06, 1.13, 1), (.19, 1.05, 1.05), (.27, .88, 1.0), (.31, .7, .9), (.35, .52, .75))):
        rows.append([bm.verts.new((x0 + (i / 4 - .5) * w * q, y + .03 * math.sin(i * 1.7 + k), z + (R(-hem, hem) if k == 4 else 0))) for i in range(5)])
    for a, c in zip(rows, rows[1:]):
        for i in range(4): bm.faces.new((a[i], a[i + 1], c[i + 1], c[i])); bm.faces.new((c[i], c[i + 1], a[i + 1], a[i])) if False else None
    m = make(bm, CAPE, .006, sharp=80); d = m.copy(); d.data = m.data.copy(); bpy.context.scene.collection.objects.link(d); d.data.flip_normals(); d.data.transform(Matrix.Translation((0, -.012, 0)))
    return [bind(m, b), bind(d, b)]
o += rag(-.05, .42, .12, chain(["gogus", "pelerin", "pelerin2"], .08)) + [bind(tube([(V(math.cos(a) * .2, -.05 + math.sin(a) * .17, 1.09 + .03 * math.sin(a)), .035) for a in [math.tau * k / 9 for k in range(10)]], CAPE, 5), "gogus")]
# Açılmış çanta: içinden adresi silinmiş mektuplar sarkar; kayışı göğsünden geçer.
o += [bind(put(block((.12, .3, .24), LEATHER, .012, 0, .03), (-.29, .1, .56), (0, .12, 0)), "canta"), bind(put(block((.03, .28, .17), LEATHER, .01, 0, .01), (-.37, .1, .55), (0, .5, 0)), "canta"), bind(tube([(V(-.25, .02, .68), .018), (V(-.14, -.2, .82), .02), (V(.08, -.25, .98), .02), (V(.2, -.1, 1.12), .02), (V(.1, .14, 1.08), .018), (V(-.18, .2, .72), .018)], LEATHER, 4), chain(["kalca", "gogus"], .12))]
for k in range(4): o.append(bind(put(block((.016, .11, .075), PAPER, 0, 0), (-.3 - R(0, .06), .0 + k * .06, .7 + R(-.02, .04)), (R(-.5, .5), R(-.3, .3), R(-.3, .3))), "canta"))
for k in range(12): # Üstünden dökülmeyen mezar toprağı ve kökler.
    a, z = R(0, 6.3), R(.55, 1.1); p = V(math.cos(a) * .17, .02 + math.sin(a) * .17, z); o.append(bind(put(orb(R(.03, .06), SOIL, 1, .02), p), "gogus" if z > .75 else "kalca"))
body = join(o, "geri_donen")
bake([body], "geri_donen", 512, 8 if FAST else 12)

SIDES = (("sol", 1), ("sag", -1))
def idle(t):
    """Yerinde sallanır; başını kendi çantasına çevirir, elini uzatır: mektubunu arar."""
    s = wave(t); look = key(t, (.35, 0), (.5, 1), (.75, 1), (.9, 0)); p = {"kalca.p": (0, 0, .012 * s), "gogus": (.05 * s, 0, -.12 * look), "kafa": (.1 * s + .25 * look, 0, -.55 * look), "cene": (.15 + .08 * s, 0, 0), "pelerin": (.05 * s, 0, 0), "pelerin2": (.1 * wave(t, 1, -.2), 0, 0), "canta": (0, .06 * s, 0)}
    for n, k in SIDES: p["kol_" + n] = (.06 * wave(t, 1, .1 * k) - (.1 if k < 0 else 0) * look, 0, 0); p["el_" + n] = (.15 * wave(t, 2, .2 * k), 0, 0)
    p["dirsek_sag"] = (.3 * look, 0, -.3 * look); return p
def run(t):
    """Dört ayağa yakın, elleriyle yeri çeke çeke koşar."""
    p = {"kalca.p": (0, 0, -.03 + .04 * wave(t, 2)), "kalca": (.12, .08 * wave(t), 0), "gogus": (.38 + .06 * wave(t, 2), 0, .18 * wave(t)), "kafa": (-.42, 0, -.12 * wave(t)), "cene": (.35 + .1 * wave(t, 2), 0, 0), "pelerin": (.7 + .15 * wave(t, 2), 0, 0), "pelerin2": (.35 + .25 * wave(t, 2, -.2), .1 * wave(t), 0), "canta": (.25 * wave(t, 2), 0, 0)}
    for n, k in SIDES:
        u = 0 if k > 0 else .5; p["kol_" + n] = (-.55 - .85 * wave(t, 1, u), 0, 0); p["dirsek_" + n] = (-.25 + .4 * max(0, wave(t, 1, u + .3)), 0, 0); p["el_" + n] = (.5 * wave(t, 1, u + .25), 0, 0)
        p["bacak_" + n] = (-.2 - .8 * wave(t, 1, u + .5), 0, 0); p["diz_" + n] = (.35 + .8 * max(0, wave(t, 1, u + .75)), 0, 0); p["ayak_" + n] = (.2 * wave(t, 1, u), 0, 0)
    return p
def attack(t):
    """Önce sağ, hemen ardından sol pençe: iki tırmık."""
    a = key(t, (0, 0), (.22, -1), (.42, 1), (.62, .3), (1, 0)); b = key(t, (.2, 0), (.5, -1), (.7, 1), (1, 0)); lunge = key(t, (0, 0), (.22, -.4), (.42, 1), (.7, 1), (1, 0))
    p = {"kalca.p": (0, -.2 * lunge, -.03 * abs(lunge)), "gogus": (.22 * lunge, 0, .35 * a - .35 * b), "kafa": (-.2 * lunge, 0, -.25 * a + .25 * b), "cene": (.6 * max(0, lunge), 0, 0), "pelerin": (.35 * lunge, 0, 0), "pelerin2": (.3 * lunge, 0, 0)}
    for n, v in (("sag", a), ("sol", b)): k = 1 if n == "sol" else -1; p["kol_" + n] = (-1.25 * abs(v) - .5 * max(0, -v), -k * .7 * max(0, -v), -k * .6 * max(0, v)); p["dirsek_" + n] = (-.7 * max(0, -v), 0, 0); p["el_" + n] = (-.6 * max(0, -v) + .4 * max(0, v), 0, 0)
    p["bacak_sol"] = (-.45 * lunge, 0, 0); p["diz_sol"] = (.35 * max(0, lunge), 0, 0); p["bacak_sag"] = (.3 * lunge, 0, 0); return p
def hit(t):
    v = key(t, (0, .4), (.25, 1), (1, 0)); p = {"kalca.p": (0, .1 * v, -.03 * v), "gogus": (-.4 * v, .1 * v, .3 * v), "kafa": (-.4 * v, .2 * v, .35 * v), "cene": (.6 * v, 0, 0), "pelerin": (-.4 * v, 0, 0), "canta": (0, .5 * v, 0)}
    for n, k in SIDES: p["kol_" + n] = (-.5 * v, -k * .5 * v, 0); p["dirsek_" + n] = (-.3 * v, 0, 0)
    return p
def die(t):
    """Dizleri çözülür, çantasının üstüne kapanır: son hareketi mektupları tutmaktır."""
    k = key(t, (0, 0), (.35, 1)); f = key(t, (.3, 0), (.72, 1)); j = key(t, (.72, 0), (.8, 1), (.92, 0)); h = key(t, (.6, 0), (1, 1))
    p = {"kalca.p": (0, -.12 * f, -.24 * k - .17 * f + .03 * j), "kalca": (.35 * k + .75 * f, 0, .15 * f), "gogus": (.1 * k + .3 * f, 0, 0), "kafa": (-.35 * k + .25 * f, .3 * f, -.3 * h), "cene": (.4 * k, 0, 0), "pelerin": (-.3 * k - .35 * f, 0, 0), "pelerin2": (-.2 * f, 0, 0), "canta": (-.4 * f, 0, 0)}
    for n, q in SIDES: p["bacak_" + n] = (-.9 * k - .25 * f, -q * .15 * f, 0); p["diz_" + n] = (1.6 * k - .5 * f, 0, 0); p["ayak_" + n] = (.5 * k, 0, 0); p["kol_" + n] = (-.6 * k - .6 * f + (.5 * h if q < 0 else 0), -q * .5 * f, 0); p["dirsek_" + n] = (-.3 * f - (.7 * h if q < 0 else 0), 0, 0); p["el_" + n] = (-.3 * f, 0, 0)
    return p
def buried(t):
    """Yalnız sağ eli topraktan dışarıda; parmakları ara sıra kasılır."""
    g = key(t, (.55, 0), (.62, 1), (.7, .2), (.78, 1), (.9, 0)); p = {"kok.p": (.2, .25, -1.5), "kol_sag": (-2.75, 0, 0), "dirsek_sag": (.15 + .05 * wave(t), 0, .1 * wave(t)), "el_sag": (-.45 * g - .5, 0, .2 * wave(t))}; return p
def emerge(t):
    """Elini dayar, omuzunu çıkarır, kendini çekip atılır."""
    u = key(t, (0, 0), (.3, .32), (.42, .28), (.8, 1.06), (1, 1)); r = key(t, (0, 1), (.42, .85), (.8, 0)); s = key(t, (.18, 0), (.32, 1), (.7, 1), (1, 0))
    p = {"kok.p": (.2 * (1 - u), .25 * (1 - u), -1.5 * (1 - min(u, 1.06))), "kol_sag": (-2.75 * r, 0, 0), "dirsek_sag": (.15 * r - .5 * s * (1 - r), 0, 0), "el_sag": (-.5 * r, 0, 0), "kol_sol": (-1.9 * s, .3 * s, 0), "dirsek_sol": (-.6 * s, 0, 0), "gogus": (.3 * s, 0, .3 * wave(t, 3) * s), "kafa": (-.5 * s, 0, .35 * wave(t, 4) * s), "cene": (.7 * s, 0, 0), "pelerin": (-.5 * s, 0, 0)}
    for n, k in SIDES: p["bacak_" + n] = (-.5 * s * (1 + .4 * k * wave(t, 2)), 0, 0); p["diz_" + n] = (.9 * s, 0, 0)
    return p
def burrow(t):
    """Yere kapanır, iki kürek darbesiyle toprağın altına kayar."""
    d = key(t, (0, 0), (.25, .12), (1, 1)); s = key(t, (0, 0), (.2, 1), (.85, 1), (1, 0)); p = {"kok.p": (.2 * d, .25 * d - .1 * s, -1.5 * d), "gogus": (.75 * s, 0, .25 * wave(t, 3) * s), "kafa": (.2 * s, 0, 0), "cene": (.4 * s, 0, 0), "pelerin": (.9 * s, 0, 0), "pelerin2": (.5 * s, 0, 0), "kol_sag": (-1.1 * s - 2.75 * key(t, (.7, 0), (1, 1)) - .5 * wave(t, 4) * s, 0, 0), "kol_sol": (-1.1 * s + .5 * wave(t, 4) * s, 0, 0), "el_sag": (-.5 * d, 0, 0)}
    for n, k in SIDES: p["bacak_" + n] = (-.6 * s, 0, 0); p["diz_" + n] = (.8 * s, 0, 0)
    return p
for n, sec, f in (("idle", 2.6, idle), ("run", .56, run), ("attack", .7, attack), ("hit", .27, hit), ("die", 1.0, die), ("yer", 3.0, buried), ("cik", .9, emerge), ("gom", .7, burrow)): clip(arm, n, sec, f)
export_rig(arm, join([body] + eyes, "geri_donen"), "assets/models/MDL_060.glb", 3000)
