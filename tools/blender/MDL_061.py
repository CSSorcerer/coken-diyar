"""MDL_061 Yasçı (boyanmış): loncanın cenaze çancısı. Dönmeyen her ulak için bir kez çalardı; çalması gereken çan hiç bitmedi.
Yüzü örtülü, elinde cenaze çanı, belinde okunmamış isim künyeleri. Klipler: idle run attack hit die + cal (çanı kaldırıp çalar)."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(61)
ROBE = paint("yas", "0a0910", "2a2738", "625c7a", scale=1.9, stroke=(2.6, 2.6, .3), bump=.4, edge=.6, stain="3a1c34")
VEIL = paint("tul", "2c2a3a", "8a869c", "e2dbe4", scale=2.2, stroke=(4, 4, .3), bump=.3, edge=.35, stain="4a4260")
SASH = paint("kusak", "14060a", "4c1420", "94383a", scale=3, stroke=(1, 1, 3), edge=.6)
SKIN = paint("el", "2c2a2e", "837d7c", "cfc7b8", scale=4, crack=.3, edge=.7)
BELL = paint("tunc", "2a1a10", "8e6428", "f0c468", scale=2, stroke=(1, 1, .4), stain="2e7a68", moss=.35, moss_color="4aa088", edge=1.0, bump=.4, crack=.4)
IRON = paint("demir", "101117", "343742", "8a8c96", scale=4, edge=.9)
BONE = paint("kunye", "3c3024", "a68e66", "ecd8a8", scale=5, edge=.8, crack=.3)
WAX = paint("mum", "6a5838", "c2ac80", "f4e6c0", scale=3, edge=.3)
EYE, FLAME = light("goz", "3dff9a"), light("alev", "ffc46a")
R = random.uniform; V = lambda *a: Vector(a)
arm = rig({"kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, .8)), "gogus": ("govde", (0, .02, 1.12)), "bas": ("gogus", (0, -.03, 1.46)), "tul": ("bas", (0, -.16, 1.4)), "tul2": ("tul", (0, -.2, 1.16)),
    "etek": ("govde", (0, .02, .66)), "etek2": ("etek", (0, .1, .32)), "kol_sag": ("gogus", (-.2, 0, 1.33)), "dirsek_sag": ("kol_sag", (-.4, -.06, 1.08)), "el_sag": ("dirsek_sag", (-.4, -.34, .98)), "can": ("el_sag", (-.4, -.42, .92)), "dil": ("can", (-.4, -.42, .72)),
    "kol_sol": ("gogus", (.2, 0, 1.33)), "dirsek_sol": ("kol_sol", (.36, -.06, 1.06)), "el_sol": ("dirsek_sol", (.16, -.27, 1.06)), "kunye": ("govde", (.2, -.2, .84))}); o = []
def robe(prof, folds, deep, sides, hem, back=0.0, mat=ROBE):
    bm = bmesh.new(); rows = []; low, high = prof[0][1], prof[-1][1]
    for n, (r, z) in enumerate(prof):
        d = 1 - (z - low) / (high - low)
        rows.append([bm.verts.new((math.cos(a) * r * (1 + deep * d * math.sin(a * folds + n * .3)), math.sin(a) * r * .86 * (1 + deep * d * math.sin(a * folds + n * .3)) + back * d * d, z + (R(-hem, hem) if n == 0 else 0))) for a in [math.tau * k / sides for k in range(sides)]])
    for a, b in zip(rows, rows[1:]):
        for k in range(sides): bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    bm.faces.new(rows[-1]); bm.faces.new(list(reversed(rows[0]))); return make(bm, mat, .006, sharp=70)
o += [bind(robe([(.44, .03), (.4, .16), (.33, .38), (.27, .62), (.23, .82), (.22, .98), (.25, 1.18), (.22, 1.34), (.1, 1.44)], 7, .16, 20, .03, .14), chain(["gogus", "govde", "etek", "etek2"], .12)),
      bind(robe([(.33, 1.02), (.31, 1.14), (.27, 1.28), (.18, 1.4), (.1, 1.46)], 6, .14, 16, .06, .05), "gogus")] # Omuz örtüsü
o += [bind(put(orb(.17, ROBE, 3, .008, scale=(.92, 1.04, 1.12)), (0, .0, 1.56)), "bas")]
# Taç gibi dizilmiş, yarısı yanmış cenaze mumları: her biri bir gece nöbeti.
glow = []
for k in range(5):
    a = math.pi * (1.1 + .2 * k); h = (.06, .12, .17, .1, .05)[k]; x, y = math.cos(a) * .125, math.sin(a) * .1 + .02
    o.append(bind(put(lathe([(.032, 0), (.024, .02), (.022, h), (.012, h + .004)], WAX, 6, .003), (x, y, 1.7)), "bas"))
    if k in (1, 2, 3): glow.append(bind(put(lathe([(.007, 0), (.018, .025), (.002, .08)], FLAME, 5, 0), (x, y, 1.705 + h)), "bas"))
o.append(bind(tube([(V(math.cos(a) * .165, math.sin(a) * .165 + .01, 1.67), .024) for a in [math.tau * k / 10 for k in range(11)]], IRON, 4), "bas"))
# Tül: yüzün önünden göğse iner; arkasından iki göz seçilir.
bm = bmesh.new(); rows = []
for k, (r, z, f) in enumerate(((.175, 1.68, .0), (.195, 1.56, .02), (.21, 1.42, .09), (.24, 1.26, .17), (.27, 1.1, .24), (.29, .96, .27))):
    rows.append([bm.verts.new((math.cos(a) * r * (1 + .05 * k * math.sin(i * 1.9)), math.sin(a) * r - f * .5, z + (R(-.05, .05) if k == 5 else 0))) for i, a in enumerate([math.pi * (1.0 + i / 10) for i in range(11)])])
for a, b in zip(rows, rows[1:]):
    for i in range(10): bm.faces.new((a[i], b[i], b[i + 1], a[i + 1]))
veil = make(bm, VEIL, .004, sharp=80)
if sum(f.normal.y for f in veil.data.polygons) > 0: veil.data.flip_normals()
o.append(bind(veil, chain(["bas", "tul", "tul2"], .08)))
for s in (-1, 1): glow.append(bind(put(orb(.03, EYE, 1, 0, scale=(1.25, .5, .6)), (s * .065, -.205, 1.545), (0, s * .3, 0)), "bas"))
for s in (-1, 1): # Tülün altından akan kara yaş izleri.
    o.append(bind(tube([(V(s * .066, -.222, 1.5), .012), (V(s * .07, -.24, 1.36), .01), (V(s * .064, -.262, 1.22), .002)], ROBE, 3), chain(["bas", "tul", "tul2"], .08)))
# Kollar: geniş yen, sağda çan, solda göğse bastırılan el.
for s, n, pts in ((-1, "sag", ((-.12, .01, 1.36, .08), (-.24, -.01, 1.28, .09), (-.4, -.06, 1.08, .095), (-.41, -.2, 1.03, .12), (-.4, -.29, 1.0, .135))), (1, "sol", ((.12, .01, 1.36, .08), (.24, -.01, 1.27, .09), (.36, -.06, 1.06, .095), (.28, -.18, 1.06, .115), (.2, -.24, 1.07, .125)))):
    o.append(bind(tube([(V(*p[:3]), p[3]) for p in pts], ROBE, 8, .008), chain(["gogus", "kol_" + n, "dirsek_" + n], .06), 8))
o.append(bind(put(orb(.05, SKIN, 1, .004, scale=(.9, 1.3, .8)), (-.4, -.38, .98)), "el_sag")); o.append(bind(put(orb(.05, SKIN, 1, .004, scale=(1.3, .8, .8)), (.12, -.29, 1.07)), "el_sol"))
for k in range(4):
    o.append(bind(tube([(V(-.44 + k * .026, -.42, 1.0), .014), (V(-.44 + k * .026, -.455, .975), .015), (V(-.44 + k * .026, -.44, .94), .007)], SKIN, 4), "el_sag")); o.append(bind(tube([(V(.09, -.3, 1.04 + k * .022), .013), (V(.02, -.31, 1.05 + k * .026), .012), (V(-.03, -.29, 1.06 + k * .028), .004)], SKIN, 4), "el_sol"))
# Cenaze çanı: sapı kemikten, ağzı çatlak, tokmağı görünür.
o += [bind(tube([(V(-.4, -.42, 1.06), .024), (V(-.4, -.42, .96), .018), (V(-.4, -.42, .86), .026)], BONE, 5), "can"), bind(put(lathe([(.17, 0), (.18, .012), (.165, .045), (.125, .1), (.105, .18), (.095, .22), (.05, .26), (.02, .275)], BELL, 12, .003), (-.4, -.42, .6)), "can"), bind(put(lathe([(.155, 0), (.15, .004)], IRON, 12, 0), (-.4, -.42, .597)), "can"), bind(tube([(V(-.4, -.42, .7), .014), (V(-.4, -.42, .6), .014), (V(-.4, -.42, .575), .036), (V(-.4, -.42, .54), .012)], IRON, 5), "dil")]
for a in (0.4, 2.6, 4.4): o.append(bind(put(block((.05, .012, .05), IRON, 0, 0, .004), (-.4 + math.cos(a) * .125, -.42 + math.sin(a) * .125, .71), (0, 0, a + math.pi / 2)), "can"))
o.append(bind(tube([(V(-.36, -.5, .96), .02), (V(-.33, -.56, .82), .028), (V(-.35, -.55, .66), .004)], SASH, 4), "can")) # Yas kurdelesi
# Kuşak ve isim künyeleri: teslim edilemeyen ulakların adları.
o.append(bind(tube([(V(math.cos(a) * .24, math.sin(a) * .215, .86 + .02 * math.sin(a * 2)), .04) for a in [math.tau * k / 12 for k in range(13)]], SASH, 5), "govde"))
o += [bind(tube([(V(.1, -.22, .86), .045), (V(.12, -.27, .66), .055), (V(.1, -.3, .42), .06), (V(.12, -.3, .3), .008)], SASH, 5), chain(["govde", "etek", "etek2"], .1))]
for k in range(7): a = -2.3 + k * .33; o += [bind(put(block((.065, .012, .1), BONE, .002, 0, .006), (math.cos(a) * .285, math.sin(a) * .26, .72 - .035 * (k % 3)), (R(-.1, .1), R(-.15, .15), a + math.pi / 2)), "kunye"), bind(tube([(V(math.cos(a) * .26, math.sin(a) * .235, .86), .006), (V(math.cos(a) * .285, math.sin(a) * .26, .77 - .035 * (k % 3)), .006)], IRON, 3), "kunye")]
body = join(o, "yasci")
bake([body], "yasci", 512, 8 if FAST else 12)

def glide(t, lean=0.0):
    s = wave(t); return {"govde.p": (0, 0, .015 * wave(t, 2)), "govde": (lean, .035 * s, 0), "gogus": (lean * .4 + .02 * s, 0, 0), "bas": (.18 - lean * .7 + .03 * s, .04 * wave(t, 1, .2), 0), "tul": (.02 + lean * .5, .05 * wave(t, 1, .1), 0), "tul2": (.05 * wave(t, 2, .1) + lean * .5, 0, 0), "etek": (lean * .6, .05 * wave(t, 1, -.1), 0), "etek2": (lean * 1.1 + .06 * wave(t, 2, .2), .08 * wave(t, 1, -.2), 0), "can": (.12 * wave(t, 1, .15) - lean, 0, 0), "dil": (.3 * wave(t, 1, -.1), 0, 0), "kunye": (.05 * wave(t, 2), .05 * s, 0)}
def idle(t):
    """Başı önde, ağıt mırıldanır gibi sallanır."""
    p = glide(t); p["bas"] = (.24 + .05 * wave(t), 0, .12 * wave(t, 1, .25)); return p
def run(t):
    p = glide(t, .2); p["kol_sag"] = (-.25 + .1 * wave(t), 0, 0); p["kol_sol"] = (.05 * wave(t), 0, 0); return p
def toll(t):
    """Çanı başının üstüne kaldırır, üç kez sallar; tülü çanın rüzgârıyla kalkar."""
    u = key(t, (0, 0), (.28, 1), (.86, 1), (1, 0)); s = u * wave(t, 4, .1) * key(t, (.28, 0), (.36, 1), (.8, 1), (.88, 0))
    p = glide(t); p.update({"govde": (-.1 * u, .06 * s, 0), "gogus": (-.12 * u, .08 * s, 0), "bas": (.2 - .55 * u, 0, .08 * s), "tul": (-.2 * u + .15 * s, 0, 0), "tul2": (-.35 * u + .25 * s, 0, 0), "kol_sag": (-2.0 * u, .25 * u + .25 * s, 0), "dirsek_sag": (.45 * u, .2 * s, 0), "can": (1.3 * u, .75 * s, 0), "dil": (0, -1.0 * s, 0), "kol_sol": (-.4 * u, -.6 * u, 0), "etek2": (.1 * u, .1 * s, 0)}); return p
def attack(t):
    """Çanı savurarak vurur: soğuk ses halkası."""
    w = key(t, (0, 0), (.4, -1), (.58, 1), (1, 0)); p = glide(t); p.update({"govde": (.18 * w, 0, 0), "gogus": (.14 * w, 0, .3 * w), "kol_sag": (-1.1 * max(0, -w) - .9 * max(0, w), .5 * max(0, -w), -.5 * max(0, w)), "dirsek_sag": (-.3 * max(0, -w), 0, 0), "can": (-.5 * w, 0, 0), "dil": (1.1 * w, 0, 0), "tul2": (.4 * w, 0, 0)}); return p
def hit(t):
    v = key(t, (0, .4), (.25, 1), (1, 0)); p = {"govde": (-.25 * v, .1 * v, .15 * v), "govde.p": (0, .1 * v, 0), "gogus": (-.2 * v, 0, .15 * v), "bas": (-.35 * v, .25 * v, 0), "tul": (-.4 * v, 0, 0), "tul2": (-.6 * v, 0, 0), "etek2": (-.3 * v, 0, 0), "can": (.8 * v, 0, 0), "dil": (-.8 * v, 0, 0), "kol_sag": (-.3 * v, .3 * v, 0)}; return p
def die(t):
    """Çan elinden kayar, kendisi dizlerinin üstüne çöker; mumları öne devrilir."""
    d = key(t, (.05, 0), (.6, 1)); f = key(t, (.5, 0), (.9, 1)); b = key(t, (.1, 0), (.45, 1)); j = key(t, (.45, 0), (.55, 1), (.7, 0))
    p = {"govde.p": (0, -.06 * f, -.5 * d - .1 * f), "govde": (.15 * d + .5 * f, .1 * f, 0), "gogus": (.2 * d + .45 * f, 0, 0), "bas": (.25 * d + .3 * f, .15 * f, 0), "tul": (-.2 * f, 0, 0), "tul2": (-.4 * f, 0, 0), "etek": (.35 * d, 0, 0), "etek2": (1.1 * d, 0, 0), "kol_sag": (-.5 * d, .3 * d, 0), "can.p": (-.1 * b, -.12 * b, -.36 * b + .08 * j), "can": (1.45 * b, 0, .5 * b), "dil": (.4 * j, 0, 0), "kol_sol": (-.5 * f, 0, 0), "kunye": (-.4 * d, 0, 0)}; return p
for n, sec, f in (("idle", 3.0, idle), ("run", 1.1, run), ("attack", .8, attack), ("hit", .27, hit), ("die", 1.2, die), ("cal", 1.4, toll)): clip(arm, n, sec, f)
export_rig(arm, join([body] + glow, "yasci"), "assets/models/MDL_061.glb", 3000)
