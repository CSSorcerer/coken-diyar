"""MDL_077 Log Drover / Kütük Yuvarlayan (ENM_014): posta arabasının tekerleği içinde büyüyen ağaç. Çember demirleri, parmakları ve 13 numaralı hat levhası hâlâ üstünde;
arabayı arıyor, bulamayınca kendisi yuvarlanıyor. İçine sıkışan mektuplar ancak yarılınca görünür (mavi). Yüzü kütükle birlikte döner.
Klipler: idle run attack hit die + ready (yumruklarını toprağa gömüp patinaj) charge (tam tur, döngü) stunned. Atlas MDL_075 ile ortak."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from posta import *
C, Rr, L = .56, .52, .47 # Dingil yüksekliği, yarıçap, yarı boy

def yil_halkasi(m):
    """Kesik uç: dingil çevresinde yıl halkaları; son on üçü birbirine çok yakın (aç kalan yıllar)."""
    d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry"); x, y, z = d.sep(geo.outputs["Position"]); z = d.M("SUBTRACT", z, C)
    r = d.M("ADD", d.M("SQRT", d.M("ADD", d.M("MULTIPLY", y, y), d.M("MULTIPLY", z, z))), d.M("MULTIPLY", d.M("SUBTRACT", d.noi(geo.outputs["Position"], 4.0), .5), .07))
    ring = d.S(d.M("SINE", d.M("MULTIPLY", d.M("POWER", r, 1.6), 260.0)), .1, .8); ray = d.S(d.noi(d.com(d.M("MULTIPLY", d.M("ARCTAN2", y, z), 5.0), r), 3.0), .62, .70)
    c = d.X(d.M("MULTIPLY", ring, .55), c, linear("4a2a1c")); c = d.X(d.M("MULTIPLY", ray, .7), c, linear("1c100e")); return d.bitir(c, d.M("SUBTRACT", h, d.M("MULTIPLY", ring, .5)))

def drover():
    BARK = paint("d_kabuk", "0e090d", "4a3634", "a07c64", scale=2.0, stroke=(.3, 3.4, 3.4), bump=1.0, edge=.9, crack=1.0, moss=.34, moss_color="3a7458", stain="2a2050")
    CORE = yil_halkasi(paint("d_oz", "5a3c2a", "a87c54", "dcb684", scale=1.6, bump=.5, edge=.6))
    IN = golgesiz(paint("d_ic", "6a4630", "b48658", "e6c292", scale=1.8, stroke=(.3, 2.4, 2.4), bump=.6, edge=.4))
    IRON = paint("d_demir", "14141a", "4a4a54", "a4a4ac", scale=2.2, crack=.3, edge=1.0, stain="9a5020", bump=.5)
    WOOD = paint("d_parmak", "2a1c16", "74553c", "b8926a", scale=2.2, stroke=(2, 2, 2), edge=.9)
    ROOT = paint("d_kol", "1c1418", "5a4440", "a48872", scale=2.4, stroke=(1.6, 1.6, .5), bump=.85, edge=.85, moss=.15, moss_color="3a7458")
    THIN = paint("d_ince", "2a1c20", "6e5248", "b4957c", scale=3.2, edge=.7)
    DARK = paint("d_kara", "050409", "0c0a14", "191524", edge=.1); NUR = paint("d_nur", MAVI, "2a9ad8", "8fdcff", scale=2, edge=0, bump=.1); EYE = light("goz", "3dff9a")
    CAP = sapka(paint("d_mantar", "3c1a10", "9a5a2c", "deb070", scale=2.2, edge=.7), benek=.5, benek_renk="f0e2c0", solungac=14); PLATE = paint("d_levha", "20202a", "3c3c4a", "7c7c88", scale=2, edge=.9)
    PAPER = paint("d_mektup", "7a694c", "c4b088", "efe2bc", scale=2.0, edge=.7, bump=.2)
    for s in (-1, 1): damga(PLATE, NO13, (s * .62, 0, C), (s, 0, 0), (0, 0, 1), .27, .27, .06, yuz=.5)
    for y in (-1, 1):
        damga(IN, EL_YAZISI, (0, 0, C), (0, y, 0), (0, 0, 1), .8, .9, .12, .6)
        for z in (.20, -.18): damga(IN, SATIR, (0, 0, C + z), (0, y, 0), (0, 0, 1), .85, .42, .12)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, C)), "teker": ("govde", (0, 0, C)), "on_yari": ("teker", (0, 0, C)), "ark_yari": ("teker", (0, 0, C)), "dingil": ("govde", (0, 0, C)), "goz": ("on_yari", (0, -.45, C + .22)), "dal": ("ark_yari", (.05, .3, C + .42))}
    for n, s in (("sol", 1), ("sag", -1)): bones["kol_" + n] = ("govde", (s * .64, 0, C)); bones["on_" + n] = ("kol_" + n, (s * .93, .06, .80)); bones["el_" + n] = ("on_" + n, (s * .92, -.34, .30))
    b = Beden("MDL_077", bones)
    prof = [1 + .07 * noise.noise(V((math.cos(a) * 1.7, math.sin(a) * 1.7, 3))) for a in [math.tau * k / 16 for k in range(16)]]
    def P(k, x, r): a = math.tau * (k % 16) / 16; return V((x, math.sin(a) * r * prof[k % 16], C + math.cos(a) * r * prof[k % 16])) # k=0 tepe, k 8 alt; k<8 arka, k>8 ön
    for name, a0 in (("ark_yari", 0), ("on_yari", 8)):
        ks = range(a0, a0 + 9)
        bm = bmesh.new(); rings = [[bm.verts.new(P(k, x, Rr * f)) for k in ks] for x, f in ((-L, .96), (-.2, 1.0), (.16, .97), (L, 1.02))]
        for p, q in zip(rings, rings[1:]):
            for i in range(8): bm.faces.new((p[i], p[i + 1], q[i + 1], q[i]))
        for f in bm.faces: f.normal_update()
        o = make(bm, BARK, .022, 5)
        me = o.data # Açık kabuk: yüzler dışa baksın.
        if sum((p.center - V((p.center.x, 0, C))).dot(p.normal) for p in me.polygons) < 0: me.flip_normals()
        b.koy(o, name)
        for s in (-1, 1):
            bm = bmesh.new(); c = bm.verts.new((s * (L + .012), 0, C)); e = [bm.verts.new(P(k, s * (L + .004), Rr * (.99 if s < 0 else 1.03))) for k in ks]
            for i in range(8): bm.faces.new((c, e[i], e[i + 1]))
            o = make(bm, CORE, 0)
            if o.data.polygons[0].normal.x * s < 0: o.data.flip_normals()
            b.koy(o, name)
        bm = bmesh.new(); sy = 1 if a0 == 0 else -1; f = [bm.verts.new((x, sy * .002, C + z * Rr * 1.0)) for x, z in ((-L, -.97), (-L, .97), (0, 1), (L, .97), (L, -.97), (0, -1))]; bm.faces.new(f); o = make(bm, IN, 0)
        if o.data.polygons[0].normal.y * sy > 0: o.data.flip_normals()
        b.koy(o, name)
        for x in (-.31, .31): # Çember demiri: iki yarım; biri paslanıp gevşemiş
            bm = bmesh.new(); S = [[bm.verts.new(P(k, x + dx, r)) for k in ks] for dx, r in ((-.062, Rr * .98), (-.055, Rr * 1.12), (.055, Rr * 1.12), (.062, Rr * .98))]
            for p, q in zip(S, S[1:]):
                for i in range(8): bm.faces.new((p[i], p[i + 1], q[i + 1], q[i]))
            o = make(bm, IRON, .004)
            if sum((p.center - V((x, 0, C))).dot(p.normal) for p in o.data.polygons) < 0: o.data.flip_normals()
            b.koy(o, name)
    for s in (-1, 1): # Araba tekerleğinin parmakları ve göbeği: ağaç bunların çevresinde büyümüş
        for k in range(6):
            a = math.tau * k / 6 + .52; d = V((0, math.sin(a), math.cos(a))); p = V((s * (L + .03), 0, C)); b.koy(tube([(p + d * .1, .042), (p + d * (.47 if k % 4 else .33), .032)], WOOD, 4), "ark_yari" if d.y > 0 else "on_yari")
        b.koy(put(lathe([(.17, 0), (.165, .09), (.14, .13)], PLATE, 7, 0), (s * (L + .01), 0, C), (0, s * math.pi / 2, 0)), "ark_yari")
    # Yüz: iki budak gözü ve kabuğun yarığı. Kamera yukarıdan bakar: yüz öne ve yukarı döner.
    def on(u, w, x, out=0.0): a = u; r = Rr * 1.0 + out; return V((x, -math.cos(a) * r, C + math.sin(a) * r))
    for s in (-1, 1):
        k = 1.0 if s > 0 else .8; b.koy(put(orb(.115 * k, DARK, 2, 0, scale=(1, .42, 1)), on(.52, 0, s * .135, -.01), (-.52, 0, 0)), "on_yari"); b.isi(put(orb(.066 * k, EYE, 2, 0, scale=(1, .5, 1)), on(.52, 0, s * .135, .032), (-.52, 0, 0)), "goz")
        b.koy(tube([(on(.72, 0, s * .03, .02), .03), (on(.80, 0, s * .13, .05), .05), (on(.70, 0, s * .23, .02), .02)], BARK, 5), "on_yari") # Kabuktan kaş
    b.koy(tube([(on(u, 0, x, .006), w) for u, x, w in ((.02, -.235, .008), (.13, -.17, .03), (.02, -.10, .042), (.12, -.03, .03), (.0, .05, .046), (.11, .12, .03), (-.02, .19, .036), (.06, .24, .008))], DARK, 4), "on_yari") # Dişli kabuk yarığı
    # Sırtında kalmış dal, iki raf mantarı, sıkışmış bir zarfın köşesi
    b.koy(tube([(V((.05, .26, C + .40)), .06), (V((.10, .36, C + .60)), .045), (V((.02, .44, C + .74)), .03), (V((-.04, .42, C + .86)), .005)], BARK, 5), "dal"); b.koy(tube([(V((.09, .35, C + .58)), .026), (V((.2, .4, C + .72)), .004)], BARK, 4), "dal")
    b.koy(put(raf(.2, CAP, 5), (-.05, .36, C + .37), (.75, 0, math.pi)), "ark_yari"); b.koy(put(raf(.14, CAP, 4), (.14, .50, C + .12), (.2, 0, math.pi)), "ark_yari")
    b.koy(levha([(-.02, .10, C + .47), (.16, .06, C + .49), (.13, .12, C + .66), (.0, .15, C + .63)], PAPER, (0, -.005, 0), (0, .005, 0)), "ark_yari"); damga(PAPER, ZARF, (.06, .11, C + .56), (0, -1, .2), (0, 0, 1), .24, .24, .1)
    b.koy(tube([(V((-.62, 0, C)), .045), (V((.62, 0, C)), .045)], IRON, 6), "dingil") # Yarılınca ortada kalan dingil
    for n, s in (("sol", 1), ("sag", -1)):
        b.koy(put(orb(.12, ROOT, 1, .01), (s * .66, 0, C)), "kol_" + n)
        b.koy(tube([(V((s * .62, .0, C)), .085), (V((s * .80, .06, .74)), .09), (V((s * .94, .05, .80)), .085), (V((s * .98, -.16, .56)), .09), (V((s * .93, -.33, .32)), .085), (V((s * .92, -.42, .18)), .06)], ROOT, 5, .012), chain(["kol_" + n, "on_" + n, "el_" + n], .08))
        b.koy(put(orb(.155, ROOT, 2, .025, 5, scale=(.95, 1.05, .9)), (s * .92, -.4, .16)), "el_" + n)
        for q in (-1, 0, 1): b.koy(tube([(V((s * .92 + q * .075, -.5, .2)), .045), (V((s * .92 + q * .085, -.60, .09)), .036), (V((s * .92 + q * .08, -.56, .01)), .01)], ROOT, 4), "el_" + n)
        b.koy(tube([(V((s * .93, .06, .84)), .035), (V((s * .98, .16, .98)), .004)], THIN, 3), "on_" + n)
    T = math.tau
    def idle(t):
        """Kütük öne arkaya usulca sallanır, yumrukları dengeler; arada parmaklarıyla yeri döver."""
        s = wave(t); tap = max(0, wave(t, 6)) * key(t, (.55, 0), (.62, 1), (.8, 0)); a = .14 * s
        return {"govde.p": (0, -.07 * s, 0), "teker": (a, 0, 0), "dal": (.12 * wave(t, 1, -.2), .05 * s, 0), "kol_sol": (.10 * s, 0, 0), "kol_sag": (.10 * s, 0, 0), "on_sol": (-.06 * s, 0, 0), "on_sag": (-.06 * s - .22 * tap, 0, 0), "el_sag": (.1 * tap, 0, 0), "goz.s": (1, 1, key(t, (.3, 1), (.33, .1), (.36, .1), (.4, 1)))}
    def arms(l, r):
        """Kürek çeker gibi: +1 öne uzanmış, -1 arkaya itmiş; havadaki kol kalkar."""
        p = {}
        for n, (a, up) in (("sol", l), ("sag", r)): p["kol_" + n] = (-.55 * a, 0, 0); p["on_" + n] = (.25 * a - .75 * up, 0, 0); p["kol_" + n + ".p"] = (0, 0, .06 * up); p["el_" + n] = (.5 * up, 0, 0)
        return p
    def run(t):
        """Kolları iki kürek gibi sırayla iter, kütük kesik kesik döner."""
        p = arms((wave(t, 2, .0), max(0, wave(t, 2, .25))), (wave(t, 2, .5), max(0, wave(t, 2, .75)))); p.update({"teker": (T * t + .10 * wave(t, 4), 0, 0), "govde.p": (0, 0, .02 * abs(wave(t, 2))), "govde": (0, .06 * wave(t, 2, .1), .10 * wave(t, 2)), "dal": (.2 * wave(t, 4, -.2), 0, 0)}); return p
    def attack(t):
        """Kollarının üstünde yükselir, kütüğü yere çarpar; kaynaşan demirler zıplar."""
        u = key(t, (0, 0), (.4, 1), (.52, 0)); d = key(t, (.42, 0), (.54, 1), (.7, .8), (1, 0)); j = yay((t - .54) * 2, 2, 4) if t > .54 else 0
        p = {"govde.p": (0, .16 * u - .26 * d, .30 * u + .05 * j), "govde": (-.18 * u + .12 * d, 0, 0), "teker": (-.7 * u + .45 * d, 0, 0), "dal": (.5 * u - .5 * j, 0, 0), "goz.s": (1, 1, 1 - .35 * d)}
        for n, s in (("sol", 1), ("sag", -1)): p["kol_" + n] = (.35 * u - .75 * d, s * .35 * u, 0); p["on_" + n] = (.25 * u + .25 * d, -s * .1 * u, 0); p["el_" + n] = (-.4 * u + .4 * d, 0, 0)
        return p
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); j = yay(t, 2, 2); return {"govde.p": (0, .15 * v, .05 * v), "govde": (-.05 * v, .12 * j, .15 * v), "teker": (-.45 * v, 0, 0), "dal": (.6 * j, .4 * j, 0), "kol_sol": (-.6 * v, -.3 * v, 0), "kol_sag": (-.6 * v, .3 * v, 0), "on_sol": (-.4 * v, 0, 0), "on_sag": (-.4 * v, 0, 0), "goz.s": (1.1, 1, 1 - .75 * v)}
    def ready(t):
        """Hücum 1.1 sn önceden bellidir: yumrukları gömer, kütük geri kurulur, sonra yerinde patinaj yapar."""
        b0 = key(t, (0, 0), (.3, 1)); sp = max(0, (t - .3) / .7); a = -.9 * b0 + (T * 2 + .9) * sp ** 2.2; sh = sp * wave(t, 14)
        p = {"govde.p": (.018 * sh, .20 * b0, .012 * abs(sh)), "teker": (a, 0, 0), "dal": (.4 * b0 - .8 * sp, .15 * sh, 0), "goz.s": 1 + .2 * sp}
        for n, s in (("sol", 1), ("sag", -1)): p["kol_" + n] = (-.35 * b0 + .02 * sh, 0, 0); p["on_" + n] = (-.12 * b0, 0, 0); p["el_" + n] = (.15 * b0, 0, 0); p["el_" + n + ".p"] = (0, -.05 * b0, -.05 * b0)
        return p
    def charge(t):
        """Tam tur: kollar arkaya savrulur, dingil çevresinde çırpınır."""
        p = {"teker": (T * t, 0, 0), "govde.p": (0, 0, .03 + .035 * wave(t, 2)), "govde": (.0, .05 * wave(t), 0), "dal": (-.5, 0, 0)}
        for n, s, q in (("sol", 1, 0), ("sag", -1, .3)): p["kol_" + n] = (1.25 + .16 * wave(t, 2, q), -s * .25, 0); p["on_" + n] = (.75 + .2 * wave(t, 2, q - .15), 0, 0); p["el_" + n] = (.5 + .25 * wave(t, 2, q - .3), 0, 0)
        return p
    def stunned(t):
        """Duvara çarpınca: geri seker, para gibi yalpalar, gözleri kısılır, kollar boş düşer."""
        k = key(t, (0, 0), (.1, 1), (.3, .0)); e = 1 - key(t, (.6, 0), (1, 1)); w = wave(t, 3) * e; up = key(t, (.84, 0), (1, 1)); v = key(t, (0, 0), (.15, 1)) * (1 - up)
        return {"govde.p": (.05 * w, .28 * k, .14 * k), "govde": (.05 * wave(t, 3, .25) * e, .16 * w, .2 * wave(t, 1.5) * e), "teker": (-.8 * k + .18 * wave(t, 3, .3) * e, 0, 0), "dal": (.3 * w, .3 * w, 0), "kol_sol": (.35 * v, .30 * v, 0), "kol_sag": (.25 * v, -.30 * v, 0), "on_sol": (.7 * v + .1 * w, 0, 0), "on_sag": (.6 * v - .1 * w, 0, 0), "goz.s": (1, 1, 1 - .75 * v)}
    def die(t):
        """Boyuna yarılır: iki yarı kitap gibi açılır, içindeki satırlar son kez yanar; dingil ortada kalır, eller parmak parmak düşer."""
        c = key(t, (0, 0), (.18, 1)); o = key(t, (.2, 0), (.56, 1)); j = yay((t - .56) * 2.2, 2, 4) if t > .56 else 0; sh = c * (1 - o) * wave(t, 16) * .02; g = key(t, (.42, 0), (.7, 1))
        p = {"govde.p": (sh, 0, .05 * c * (1 - o)), "teker": (0, 0, 0), "on_yari": (1.45 * o + .06 * j, 0, .10 * o), "on_yari.p": (0, -.03 * c - .52 * o, -.36 * o), "ark_yari": (-1.45 * o - .06 * j, 0, -.06 * o), "ark_yari.p": (0, .03 * c + .52 * o, -.36 * o), "dingil.p": (0, 0, .10 * o - .55 * g + .04 * abs(j)), "dingil": (0, .05 * g, .35 * g), "dal": (-.3 * o, 0, 0), "goz.s": max(.02, 1 - 1.2 * o)}
        for n, s in (("sol", 1), ("sag", -1)): p["kol_" + n] = (.2 * c, s * .45 * g, s * .3 * g); p["kol_" + n + ".p"] = (s * .12 * g, 0, -.38 * g); p["on_" + n] = (.1 * g, s * .75 * g, 0); p["el_" + n] = (-.5 * g, 0, 0); p["el_" + n + ".p"] = (0, 0, .12 * g)
        return p
    for n_, sec, f in (("idle", 2.6, idle), ("run", 2.2, run), ("attack", .75, attack), ("hit", .3, hit), ("die", 1.3, die), ("ready", 1.1, ready), ("charge", .433, charge), ("stunned", 1.5, stunned)): b.klip(n_, sec, f)
    return b.kapat()

if __name__ == "__main__":
    from MDL_075 import uret; uret()
