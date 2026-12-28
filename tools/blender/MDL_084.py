"""MDL_084 Lamp Eater / Fener Yutan (ENM_021): sönen lambaların yağını içen karanlık. Gözü yoktur; başı bir yağ hunisidir, ağzından yanık fitil dili sarkar.
Karnı içtiği alevlerle parlar (kehribar: hepsi başkasının ışığıydı) ve içeriden el izleri basılıdır: lambasını kaybedenlerin elleri. Karnını eğilmiş lamba
kafesi telleri tutar. Sırtında kuruttuğu üç boş lamba tıkırdar. Dört kol: ikisi yürür, ikisi uzanır.
Klipler: idle run attack hit die + hide (karnını dört koluyla örter, kömür yığını olur) rise (açılır, .4 sn'de vurur) swallow (1.2 sn'de yutar, karnı şişer). Atlas MDL_083 ile ortak."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from ocak import *
BC, BR = V((0, -.10, .60)), .30

def karin_boya(m):
    """İçten aydınlık zar: ortası kor, kenarı is; damarlar ve yatık alevler."""
    d = Dugum(m); c, h = d.boya(); geo = d.nt.nodes.new("ShaderNodeNewGeometry"); rel = d.n("ShaderNodeVectorMath", "SUBTRACT", i0=geo.outputs["Position"], i1=BC).outputs[0]; x, y, z = d.sep(rel)
    r = d.M("SQRT", d.M("ADD", d.M("MULTIPLY", x, x), d.M("MULTIPLY", d.M("ADD", z, .06), d.M("ADD", z, .06)))); r = d.M("ADD", d.M("DIVIDE", r, BR), d.M("MULTIPLY", d.M("SUBTRACT", d.noi(rel, 7.0, 4.0), .5), .9))
    glow = d.ramp(d.M("MULTIPLY", r, .85), [(0.0, linear("ffe6a0")), (.30, linear("ffac3c")), (.62, linear("b04a10")), (.95, linear("1c0c0c"))]); e = d.vor(rel, 9.0, True).outputs[0]; v = d.S(e, .09, .02)
    c = d.X(d.S(y, .16, .0), c, glow); return d.bitir(d.X(d.M("MULTIPLY", v, .75), c, linear("180a0a")), d.M("ADD", h, v))

def eater():
    SKIN = paint("e_deri", "050409", "1a1622", "5a4c5e", scale=2.2, stroke=(1.8, 1.8, .45), bump=.9, edge=1.0, stain="6a3a10"); LIMB = paint("e_kol", "07060b", "221c28", "6e5a5c", scale=2.8, stroke=(2.4, 2.4, .4), bump=.8, edge=1.0, stain="6a3a10")
    BELLY = karin_boya(paint("e_karin", "0a070a", "2a1814", "6a3a1c", scale=2, bump=.4, edge=.3)); IRON = paint("e_demir", "120d0c", "4c3a2a", "b08a54", scale=2.6, edge=1.0, stain="8a4a22"); BRASS = paint("e_pirinc", "2a1a0c", "8a6028", "ecc070", scale=3, edge=1.0); GLASS = paint("e_cam", "0a0a10", "20222c", "5a6474", scale=2, edge=1.0); WICK = paint("e_fitil", "1a120e", "7c6246", "e0c290", scale=4, edge=.6); DARK = paint("e_kara", "020204", "07060a", "100e14", edge=.1)
    FIRE = light("alev2", KEHRI)
    for x, z, w, a in ((.07, .72, .17, -.4), (-.12, .50, .20, .5), (.16, .52, .16, -.7)): damga(BELLY, EL_IZI, BC + V((x, -.24, z - .60)), (x * 1.6, -1, (z - .60) * 1.6), (0, 0, 1), w, w, .16, guc=.85, don=a)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .12, .55)), "gogus": ("govde", (0, .12, .92)), "boyun": ("gogus", (0, .0, 1.16)), "kafa": ("boyun", (0, -.16, 1.28)), "dil": ("kafa", (0, -.40, 1.13)), "karin": ("govde", (0, .04, .66)), "isik": ("karin", tuple(BC)), "bos1": ("gogus", (.16, .26, 1.08)), "bos2": ("gogus", (-.13, .28, 1.02))}
    A = {}
    for n, s in (("sol", 1), ("sag", -1)):
        A["u" + n] = [V((s * .15, .08, 1.10)), V((s * .56, .10, 1.36)), V((s * .74, -.30, 1.04))] # Üst kollar: uzanır
        A["a" + n] = [V((s * .16, .10, .88)), V((s * .56, .16, .74)), V((s * .56, -.12, .10))] # Alt kollar: yürür
        for k in "ua":
            q = A[k + n]
            for w, p, up in (("kol_", q[0], "gogus"), ("on_", q[1], "kol_" + k + n), ("el_", q[2], "on_" + k + n)): bones[w + k + n] = (up, tuple(p))
        bones["but_" + n] = ("govde", (s * .12, .16, .50)); bones["diz_" + n] = ("but_" + n, (s * .22, .08, .27))
    b = Beden("MDL_084", bones)
    # Kambur omurga, karnın arkasından geçen kuru gövde
    b.koy(tube([(V((0, .18, .42)), .12), (V((0, .22, .62)), .13), (V((0, .20, .88)), .15), (V((0, .13, 1.08)), .165), (V((0, .0, 1.20)), .09), (V((0, -.12, 1.27)), .07)], SKIN, 8, .014), chain(["govde", "gogus", "boyun", "kafa"], .1))
    for z, y in ((.60, .34), (.78, .35), (.96, .32)): b.koy(diken((0, y - .05, z), (0, y + .10, z + .08), .05, SKIN, 4), "govde" if z < .8 else "gogus")
    # Baş: yağ hunisi; ağzı kameraya dönük, dişsiz, dudağı pirinç
    m = yonel((0, -.17, 1.29), (0, -1, .30)); b.koy(tr(lathe([(.055, -.12), (.115, -.05), (.125, .04), (.10, .12), (.165, .25)], SKIN, 9, .006), m), "kafa")
    b.koy(tr(lathe([(.172, .235), (.180, .262), (.150, .268)], BRASS, 10, 0), m), "kafa"); b.koy(tr(lathe([(.150, .2695), (.05, .271)], DARK, 9, 0), m), "kafa")
    for s in (-1, 1): b.koy(tr(put(orb(.040, DARK, 1, 0, scale=(1, 1.3, .5)), (s * .078, .075, .03)), m), "kafa") # Göz yerleri kapanmış çukur
    M0 = m @ V((0, -.03, .25)); b.koy(tube([(M0 + V((0, .1, 0)), .030), (M0 + V((.01, -.05, -.06)), .034), (M0 + V((.03, -.07, -.20)), .028), (M0 + V((.0, -.04, -.30)), .036)], WICK, 5), chain(["kafa", "dil"], .05)); b.isi(put(orb(.024, FIRE, 0, 0), M0 + V((.0, -.045, -.325))), "dil") # Ucu hâlâ kor
    # Karın: zar, tel kafes, içindeki alevler
    b.koy(put(orb(BR, BELLY, 2, .012, 4, scale=(.98, .92, 1.22)), BC), "karin"); [setattr(v, "co", V((v.co.x * (1 - .55 * max(0, v.co.z - .62) / .35), BC.y + (v.co.y - BC.y) * (1 - .4 * max(0, v.co.z - .62) / .35), v.co.z))) for v in b.o[-1].data.vertices] # Armut: ağır yağ dibe çöker
    dis_ = lambda a, z, k=1.0: V((math.sin(a) * BR * .98 * k, -math.cos(a) * BR * .92 * k, 0)) * math.sqrt(max(.02, 1 - ((z - .60) / (BR * 1.22)) ** 2)) * (1 - .5 * max(0, z - .62) / .35) + V((0, BC.y, z))
    for a, z, h in ((.05, .36, .17), (-.42, .43, .13), (.50, .45, .12), (-.12, .57, .12), (.30, .62, .09), (-.33, .68, .07)): # Yutulan lambaların alevleri: incecik, hepsi donma yönüne yatık
        q, w = dis_(a, z, .99), dis_(a + .10, z + h, 1.01); b.isi(tube([(q, .006), (q.lerp(w, .28) + V((-.012, -.004, 0)), h * .17), (q.lerp(w, .62), h * .09), (w, .002)], FIRE, 4), "isik")
    for a in (-1.25, -.72, .78, 1.3): b.koy(tube([(dis_(a, z, 1.06), .014) for z in (.26, .42, .60, .78, .93)], IRON, 3), "karin")
    for z in (.42, .80): b.koy(tube([(dis_(a, z, 1.07) + V((0, 0, .02 * math.sin(a * 2))), .016) for a in (-1.9, -1.25, -.62, 0, .62, 1.25, 1.9)], IRON, 3), "karin")
    # Kollar: her uçta üç uzun parmak, uçları yağdan parlak
    for n, s in (("sol", 1), ("sag", -1)):
        for k in "ua":
            sh, el, wr = A[k + n]; r = .062 if k == "u" else .070; b.koy(tube([(sh, r * 1.25), (sh.lerp(el, .5) + V((0, 0, .03)), r * .8), (el, r * 1.05), (el.lerp(wr, .5), r * .72), (wr, r * .7)], LIMB, 5, .006), chain(["gogus", "kol_" + k + n, "on_" + k + n, "el_" + k + n], .06))
            b.koy(diken(el - (wr - el).normalized() * .02, el + V((s * .06, .10, .10)), .04, LIMB, 4), "on_" + k + n)
            for q in (-1, 0, 1):
                if k == "u": p1 = wr + V((q * .055 + s * .01, -.12, -.01)); p2 = wr + V((q * .085, -.21, -.13))
                else: p1 = wr + V((q * .075, -.10, -.02)); p2 = wr + V((q * .115, -.19, -.095))
                b.koy(tube([(wr + V((q * .02, 0, 0)), .032), (p1, .025), (p2, .004)], LIMB, 3), "el_" + k + n)
        b.koy(tube([(V((s * .11, .17, .50)), .085), (V((s * .24, .05, .28)), .06), (V((s * .18, .13, .07)), .045), (V((s * .20, -.05, .03)), .03)], LIMB, 5, .005), chain(["but_" + n, "diz_" + n], .05))
    # Sırtında boş lambalar
    for (bn, p, sc, rz) in (("bos1", (.17, .31, .98), 1.0, .3), ("bos2", (-.16, .34, .93), .85, -.4), ("bos1", (.05, .37, .78), .8, .1)):
        for o in (lathe([(.07, 0), (.072, .03), (.05, .04)], BRASS, 6, 0), lathe([(.045, .04), (.055, .09), (.045, .14)], GLASS, 6, 0), lathe([(.062, .14), (.05, .175), (.015, .20)], BRASS, 6, 0)): b.koy(put(o, p, (.25, rz, 0), sc), bn)
    LO = {"isik.s": 1.0}
    def dis(u, s_): # Üst kollar yana/öne
        return {"kol_usol": (u, 0, 0), "kol_usag": (s_, 0, 0)}
    def idle(t):
        """Havayı koklar gibi huniyi gezdirir; karnı alev alev solur; üst elleri karnını okşar."""
        s = wave(t, 2); l = wave(t, 2, -.15); look = key(t, (.05, 0), (.22, 1), (.45, 1), (.60, -1), (.85, -1), (.97, 0)); fl = wave(t, 11) * .5 + wave(t, 7, .3) * .5
        return {"govde.p": (.02 * look, 0, .015 * s), "gogus": (.03 * s, .03 * look, 0), "boyun": (.05 * l, 0, .25 * look), "kafa": (-.12 + .10 * wave(t, 5) * abs(look), .15 * look, .30 * look), "dil": (.15 * wave(t, 3), .2 * wave(t, 2, .2), 0), "karin.s": (1 + .035 * l, 1 + .05 * l, 1 + .03 * l), "isik.s": (1, 1, 1 + .10 * fl), "bos1": (0, .10 * wave(t, 3), .06 * s), "bos2": (0, -.12 * wave(t, 3, .3), 0), "kol_usol": (-.06 * s, .10 + .05 * s, .10), "on_usol": (.35, .30, .35 + .12 * s), "el_usol": (.5 + .15 * wave(t, 4), 0, 0), "kol_usag": (-.06 * l, -.05 * s, 0), "on_usag": (.05 * l, 0, -.10 * look), "el_usag": (.10 + .2 * wave(t, 4, .3), 0, 0), "kol_asol": (.02 * s, .02 * s, 0), "kol_asag": (.02 * s, -.02 * s, 0)}
    def run(t):
        """Örümcek gibi: alt kollar ve bacaklar çapraz, üst kollar karanlığı yoklar; karnı yere sürtecek gibi sallanır."""
        s, c = wave(t), wave(t, 1, .25); u1, u2 = max(0, c), max(0, -c)
        return {"govde.p": (.03 * c, -.04, -.07 + .035 * abs(c)), "govde": (.25, .07 * c, .10 * s), "gogus": (.18, -.05 * c, -.08 * s), "boyun": (-.20, 0, 0), "kafa": (-.18 + .08 * wave(t, 2), 0, -.10 * s), "dil": (-.5 + .2 * wave(t, 2, -.2), .3 * wave(t, 1, -.2), 0), "karin": (-.18 + .10 * wave(t, 2, -.15), .14 * wave(t, 1, -.15), 0), "bos1": (.2 * wave(t, 2, -.2), .3 * wave(t, 1, -.2), 0), "bos2": (.2 * wave(t, 2, -.3), .3 * wave(t, 1, -.3), 0),
            "kol_asol": (-.55 * s, -.35 * u1, 0), "on_asol": (-.25 * s - .4 * u1, 0, 0), "el_asol": (.4 * u1, 0, 0), "kol_asag": (.55 * s, .35 * u2, 0), "on_asag": (.25 * s - .4 * u2, 0, 0), "el_asag": (.4 * u2, 0, 0), "but_sol": (.60 * s, 0, 0), "diz_sol": (.5 * u2, 0, 0), "but_sag": (-.60 * s, 0, 0), "diz_sag": (.5 * u1, 0, 0), "kol_usol": (-.35 + .18 * s, .1, -.15), "on_usol": (-.1 + .25 * wave(t, 1, .1), 0, 0), "kol_usag": (-.35 - .18 * s, -.1, .15), "on_usag": (-.1 - .25 * wave(t, 1, .1), 0, 0)}
    def attack(t):
        """Dört kol geriye açılır, sonra hepsi birden kapanır: lambayı kucaklayıp sökmek için."""
        u = key(t, (0, 0), (.45, 1), (.58, 1.08), (.70, 0)); d = key(t, (.58, 0), (.70, 1), (.82, .85), (1, 0)); p = {"govde.p": (0, .12 * u - .26 * d, .10 * u - .08 * d), "govde": (-.15 * u + .25 * d, 0, 0), "gogus": (-.25 * u + .30 * d, 0, 0), "boyun": (-.2 * u + .15 * d, 0, 0), "kafa": (-.35 * u + .35 * d, 0, 0), "dil": (-1.0 * d + .3 * u, 0, 0), "karin.s": 1 + .10 * u - .08 * d, "isik.s": 1 + .05 * d, "but_sol": (-.25 * d, 0, 0), "but_sag": (.15 * d, 0, 0)}
        for n, s in (("sol", 1), ("sag", -1)): p["kol_u" + n] = (-.55 * u + .05 * d, -s * .35 * u + s * .30 * d, s * .45 * u - s * .75 * d); p["on_u" + n] = (-.45 * u + .15 * d, 0, s * .3 * u - s * .55 * d); p["el_u" + n] = (-.6 * u + .6 * d, 0, 0); p["kol_a" + n] = (-.35 * u - .55 * d, -s * .45 * u, -s * .35 * d); p["on_a" + n] = (-.3 * u - .5 * d, 0, 0)
        return p
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); return {"govde.p": (0, .13 * v, -.03 * v), "gogus": (-.30 * v, .12 * v, .2 * v), "kafa": (-.55 * v, 0, .35 * v), "dil": (-.9 * v, 0, 0), "karin.s": (1 - .14 * v, 1 - .10 * v, 1 + .10 * v), "isik.s": 1 - .5 * v, "bos1": (.6 * v, .5 * v, 0), "bos2": (.6 * v, -.5 * v, 0), "kol_usol": (.35 * v, .45 * v, -.4 * v), "kol_usag": (.35 * v, -.45 * v, .4 * v), "on_usol": (.3 * v, .5 * v, -.8 * v), "on_usag": (.3 * v, -.5 * v, .8 * v), "but_sol": (.2 * v, 0, 0)}
    def die(t):
        """Karnı balon gibi şişer, telleri gerilir, .45'te patlar ve söner; kalan kuru deri kollarını toplayıp üstüne kapanır."""
        g = key(t, (0, 0), (.40, 1), (.47, 1.25), (.52, 0)); f = key(t, (.48, 0), (.80, 1)); sh = .04 * wave(t, 15) * g; j = yay((t - .8) * 4, 2, 4) if t > .8 else 0; k = 1 - key(t, (.46, 0), (.54, 1))
        p = {"govde.p": (sh, 0, .06 * g - .36 * f + .02 * abs(j)), "govde": (-.10 * g + .35 * f, 0, 0), "gogus": (-.35 * g + .75 * f, sh, 0), "boyun": (-.3 * g + .5 * f, 0, 0), "kafa": (-.6 * g + .6 * f, .2 * f, .5 * f), "dil": (-.8 * g + .5 * f, 0, 0), "karin.s": (1 + .42 * g - .55 * f, 1 + .42 * g - .65 * f, 1 + .30 * g - .72 * f), "isik.s": max(.02, k * (1 + .06 * g)), "bos1": (0, .6 * f, 0), "bos2": (0, -.6 * f, 0), "but_sol": (-1.0 * f, -.4 * f, 0), "but_sag": (-1.0 * f, .4 * f, 0), "diz_sol": (1.0 * f, 0, 0), "diz_sag": (1.0 * f, 0, 0)}
        for n, s in (("sol", 1), ("sag", -1)): p["kol_u" + n] = (-.7 * g + .55 * f, s * (-.3 * g + .75 * f), 0); p["on_u" + n] = (-.5 * g - .5 * f, s * .5 * f, -s * .5 * f); p["el_u" + n] = (.6 * f, 0, 0); p["kol_a" + n] = (-.2 * f, s * (-.25 * g - .05 * f), 0); p["on_a" + n] = (-1.1 * f, 0, 0); p["el_a" + n] = (.9 * f, 0, 0)
        return p
    def ort(v):
        """v=1: karnını örtmüş, huniyi göğsüne sokmuş kömür yığını; ışık sızmaz."""
        p = {"govde.p": (0, .06 * v, -.30 * v), "govde": (.30 * v, 0, 0), "gogus": (.42 * v, 0, 0), "boyun": (.55 * v, 0, 0), "kafa": (.65 * v, 0, 0), "dil": (.6 * v, 0, 0), "karin": (-.4 * v, 0, 0), "karin.s": 1 - .88 * v, "isik.s": max(.02, 1 - v), "but_sol": (-1.15 * v, 0, .3 * v), "but_sag": (-1.15 * v, 0, -.3 * v), "diz_sol": (1.2 * v, 0, 0), "diz_sag": (1.2 * v, 0, 0)}
        for n, s in (("sol", 1), ("sag", -1)): p["kol_u" + n] = (-.15 * v, s * .80 * v, -s * .75 * v); p["on_u" + n] = (-.25 * v, s * .35 * v, -s * .70 * v); p["el_u" + n] = (.6 * v, 0, 0); p["kol_a" + n] = (-.75 * v, s * .1 * v, -s * .75 * v); p["on_a" + n] = (-.55 * v, 0, -s * .5 * v); p["el_a" + n] = (.7 * v, 0, 0)
        return p
    def hide(t): v = key(t, (0, 0), (.8, 1)); return ekle(ort(v), {"govde.p": (0, 0, .06 * key(t, (0, 0), (.2, 1), (.45, 0)))})
    def rise(t):
        """Önce karnında tek kıvılcım (uyarı), sonra dört kol birden açılır; %70'te en geniş hâlinde."""
        v = 1 - key(t, (.28, 0), (.66, 1)); u = key(t, (.30, 0), (.70, 1), (1, 0)); p = ekle(ort(v), {"govde.p": (0, -.14 * u, .16 * u), "gogus": (-.35 * u, 0, 0), "kafa": (-.45 * u, 0, 0), "dil": (-.6 * u, 0, 0), "karin.s": 1 + .12 * u})
        for n, s in (("sol", 1), ("sag", -1)): p = ekle(p, {"kol_u" + n: (-.35 * u, -s * .40 * u, 0), "on_u" + n: (-.5 * u, 0, 0), "el_u" + n: (-.5 * u, 0, 0), "kol_a" + n: (-.2 * u, -s * .30 * u, 0)})
        p["isik.s"] = max(.02, max(1 - v, .35 * key(t, (0, 0), (.12, 1))) * (1 + .04 * u)); return p
    def swallow(t):
        """1.7 sn; 1.2'de yutar: eğilir, huniyi lambaya dayar, boğazı inip kalkar; %70'te başını geri atar ve karnı bir alev daha büyür."""
        lo = key(t, (0, 0), (.22, 1), (.56, 1), (.70, 0)); g = wave(t, 6) * lo; up = key(t, (.58, 0), (.70, 1), (.84, .9), (1, 0)); full = key(t, (.62, 0), (.74, 1.1), (.85, .9), (1, 0)); dim = lo * .35
        p = {"govde.p": (0, -.16 * lo + .05 * up, -.12 * lo + .08 * up), "govde": (.30 * lo - .12 * up, 0, 0), "gogus": (.35 * lo - .30 * up, 0, 0), "boyun": (.25 * lo - .35 * up + .06 * g, 0, 0), "boyun.s": 1 + .10 * max(0, g), "kafa": (.15 * lo - .75 * up + .08 * g, 0, 0), "dil": (-.9 * lo + .8 * up, 0, 0), "karin.s": tuple(1 + a * full + .03 * g for a in (.22, .26, .16)), "isik.s": (1 - dim + .05 * full, 1 - dim + .05 * full, 1 - dim + .25 * full), "bos1": (0, .2 * g, 0), "bos2": (0, -.2 * g, 0), "but_sol": (-.35 * lo, 0, 0), "but_sag": (-.35 * lo, 0, 0), "diz_sol": (.5 * lo, 0, 0), "diz_sag": (.5 * lo, 0, 0)}
        for n, s in (("sol", 1), ("sag", -1)): p["kol_u" + n] = (.25 * lo + .30 * up, s * (.35 * lo - .35 * up), -s * .70 * lo); p["on_u" + n] = (.15 * lo + .2 * up, 0, -s * .5 * lo); p["el_u" + n] = (.4 * lo - .3 * up, 0, 0); p["kol_a" + n] = (-.35 * lo, 0, 0); p["on_a" + n] = (.25 * lo, 0, 0)
        return p
    for n, sec, f in (("idle", 3.2, idle), ("run", .56, run), ("attack", .62, attack), ("hit", .27, hit), ("die", 1.2, die), ("hide", .6, hide), ("rise", .567, rise), ("swallow", 1.7, swallow)): b.klip(n, sec, f)
    return b.kapat()

if __name__ == "__main__":
    from MDL_083 import uret; uret()
