"""Saatçi'nin klipleri (MDL_113). Ortak yasa: her hareketin üstünde ince bir tık vardır (saniye saniye), elleri titrer, iş yaparken titremez.
Sağ elde akrep ya da asa, solda yelkovan; asa kendi yönünü tutar, elin dönüşünden bağımsızdır (`asa`)."""
from koylu import *

HL, HR, W = V(.37, -.21, .84), V(-.37, -.21, .84), V(.02, -.205, 1.17)
SAG, SOL = (1.95, 0, -.42), (2.0, 0, .38) # Dururken ibreler öne, aşağı ve dışa bakar.
def tik(t, n, k=.7):
    """Saniye adımları: her n'de bir hızla geçer, durur."""
    x = t * n; i = math.floor(x); return (i + soft((x - i) / (1 - k * .8))) / n
def el(p, sag, rsag, sol, rsol, asa=(0, 0, 0)):
    uzan(p, "sag", tuple(sag), rsag, (-1, .5, -.3)); uzan(p, "sol", tuple(sol), rsol, (1, .5, -.3))
    p["sarkac"] = tuple((Euler(rsag, 'XYZ').to_quaternion().inverted() @ Euler(asa, 'XYZ').to_quaternion()).to_euler('XYZ')); return p
def mix(a, b, k): return tuple(x + (y - x) * k for x, y in zip(a, b))
def kumas(t, turns, amp, lag=0.0):
    a, b, c = wave(t, turns, -.1), wave(t, turns, -.22), wave(t, turns, -.36)
    return {"etek_sol": (lag + amp * a, 0, amp * .8 * b), "etek_sag": (lag + amp * b, 0, -amp * .8 * a), "onluk": (-lag * .25 + amp * .5 * b, 0, 0), "tutam": (lag * .5 + amp * b, 0, amp * a), "tutam2": (lag * .8 + amp * 1.5 * c, 0, amp * 1.3 * b), "agirlik": (amp * 1.6 * b, amp * 3.5 * wave(t, turns), 0), "koli": (0, amp * .4 * a, 0)}
def idle(t):
    s = wave(t); look = key(t, (.5, 0), (.56, 1), (.74, 1), (.8, 0)); saat = key(t, (.12, 0), (.18, 1), (.36, 1), (.42, 0)); q = tik(t, 8) # Dört saniye, sekiz tık: önce saatine, sonra yola bakar.
    p = kumas(t, 1, .035); tr = .006 * math.sin(t * 160)
    p.update({"kalca.p": (0, 0, -.006 + .005 * s), "gogus": (.05 + .015 * s, 0, .03 * look), "gogus.p": (0, 0, .004 * s), "kafa": (-.24 + .02 * s + .3 * saat, 0, .4 * look - .04 * saat), "kapak.p": kirp(t, .08, .47, .9), "ibre": (0, .12 * (wave(t, 8) > 0), 0), "saatkapak": (.05 * s, 0, 0), "agirlik": (0, .32 * wave(t, 2), 0)})
    return el(p, HR + V(0, 0, .006 * s), (SAG[0] + tr, 0, SAG[2] + .04 * wave(q, 2)), HL + V(-.02 * saat, -.02 * saat, .03 * saat + .006 * s), (SOL[0] - tr, 0, SOL[2]), (.05, 0, 0))
def run(t):
    s, b = wave(t), wave(t, 2, -.05); p = kumas(t, 2, .10, .62) # Uzun, tam aralıklı adım; ibreler geride süzülür.
    for n, u in (("sol", t), ("sag", t + .5)): p["bacak_" + n] = (-.82 * wave(u), 0, 0); p["diz_" + n] = (.12 + 1.05 * max(0, wave(u, 1, .25)), 0, 0)
    p.update({"kalca.p": (0, 0, -.02 + .04 * b), "kalca": (.12, .03 * s, .10 * s), "gogus": (.16 + .02 * b, -.02 * s, -.16 * s), "kafa": (-.36 - .02 * b, 0, .06 * s), "kapak.p": kirp(t, .5, sure=.07), "onluk": (-.38 * abs(s) - .05, 0, 0), "saat": (.12 * b, .1 * s, 0), "raf": (-.03 * b, .03 * s, 0), "agirlik": (.5 + .15 * b, .2 * s, 0)})
    return el(p, (-.38, .02 + .16 * s, .92 + .03 * b), (-2.05 + .08 * b, 0, .28), (.38, .02 - .16 * s, .92 + .03 * b), (-2.05 - .08 * b, 0, -.28), (.95, 0, .15))
def makas(t, p, full=1.0):
    """İki vuruş: akrep %45'te, yelkovan %75'te iner; dönüşleri bir çarkın dişleri gibi birbirini iter."""
    a = key(t, (0, 0), (.24, -1), (.45, .8), (.56, 1), (1, 0)); b = key(t, (0, 0), (.3, -.35), (.52, -1), (.75, .8), (.85, 1), (1, 0)); ua, ub = key(t, (0, 0), (.16, 1), (.7, 1), (1, 0)), key(t, (.1, 0), (.36, 1), (.9, 1), (1, 0)); tw = .42 * a * (1 - ub * .5) - .5 * b * ub
    sa = mix(HR, (-.30 + .36 * a, -.42 - .1 * max(a, 0), 1.16 - .16 * a), ua); so = mix(HL, (.30 - .36 * b, -.42 - .1 * max(b, 0), 1.16 - .16 * b), ub)
    ra = mix(SAG, (1.35 - .9 * max(-a, 0) + .3 * max(a, 0), 0, -.75 + 1.75 * soft(a * .5 + .5)), ua); rb = mix(SOL, (1.35 - .9 * max(-b, 0) + .3 * max(b, 0), 0, .75 - 1.75 * soft(b * .5 + .5)), ub)
    p.update({"gogus": (.12 * max(ua, ub), 0, tw * full), "kalca": (.05 * ua, 0, tw * .4 * full), "kafa": (-.2, 0, -tw * full), "kapak.p": (0, 0, 0), "etek_sol": (.25 * ua, 0, -.5 * tw), "etek_sag": (.25 * ua, 0, -.5 * tw), "tutam2": (.2, 0, -.7 * tw), "saat": (0, .3 * tw, 0)})
    return el(p, sa, ra, so, rb, (.3 * ua, .5 * a, 0)), a, b
def attack(t):
    p, a, b = makas(t, idle(0)); v = max(a, b, 0); p.update({"kalca.p": (0, -.09 * v, -.05 * v), "bacak_sol": (-.5 * max(a, 0), 0, 0), "diz_sol": (.35 * max(a, 0), 0, 0), "bacak_sag": (-.45 * max(b, 0) + .3 * max(a, 0), 0, 0), "diz_sag": (.3 * v, 0, 0)}); return p
def run_attack(t): return makas(t, run(t), .7)[0]
def sweep(t):
    """Asa: iki elle kaldırır, savurur; ağırlık ucundan kurtulur, gider, döner."""
    u = key(t, (0, 0), (.24, 1), (.45, .3), (.7, .1), (1, 0)); v = key(t, (.1, 0), (.26, -.5), (.45, 1), (.62, .8), (1, 0)); p = idle(0)
    p.update({"kalca.p": (0, -.06 * max(v, 0), -.03 * abs(v)), "gogus": (-.1 * u + .16 * v, 0, .3 * v), "kafa": (-.16, 0, -.28 * v), "bacak_sol": (-.35 * max(v, 0), 0, 0), "diz_sol": (.25 * max(v, 0), 0, 0), "agirlik": (1.3 * max(v, 0) - .8 * u, 0, 0), "agirlik.s": max(.001, 1 - key(t, (.44, 0), (.47, 1), (.82, 1), (.95, 0))), "etek_sol": (.2 * abs(v), 0, 0), "etek_sag": (.2 * abs(v), 0, 0), "tutam2": (.4 * v, 0, 0)})
    return el(p, mix(HR, (-.22, -.42, 1.02 + .22 * u), max(u, abs(v))), mix(SAG, (.2, 0, 0), max(u, abs(v))), HL + V(-.05 * u, -.1 * u, .12 * u), SOL, (-.45 * u + 1.0 * max(v, 0), 0, .2 * v))
def cast(t):
    """Göğsündeki saatin düğmesine basar: tık. İbreler elinde, baş parmağı düğmede."""
    v = key(t, (0, 0), (.28, 1), (.66, 1), (1, 0)); c = key(t, (.38, 0), (.44, 1), (.52, 0)); o = key(t, (.42, 0), (.58, 1), (.74, .8), (1, 0)); p = idle(0)
    p.update({"kalca.p": (0, 0, -.02 * c), "gogus": (-.06 * o, 0, .06 * v), "kafa": (.12 * v - .3 * o, 0, 0), "saat": (-.2 * v, 0, 0), "saat.p": (0, -.05 * v - .01 * c, .02 * v), "saatkapak": (-.5 * o, 0, 0), "ibre": (0, 5.0 * o, 0), "etek_sol": (.35 * o, 0, .3 * o), "etek_sag": (.35 * o, 0, -.3 * o), "tutam": (.3 * o, 0, 0), "tutam2": (.5 * o, 0, 0), "onluk": (-.18 * o, 0, 0), "agirlik": (0, .5 * wave(t, 2) * v, 0)})
    return el(p, mix(HR, (-.42, -.34, 1.02), o), mix(SAG, (1.2, 0, -.9), o), mix(HL, (.075, -.33, 1.285), v), mix(SOL, (.35, 0, -.5), v), (-.1 * o, 0, 0))
def throw(t):
    """Saniyeyi fırlatır: bileğinden, terzi iğnesi atar gibi."""
    v = key(t, (0, 0), (.24, -1), (.45, 1), (.62, .8), (1, 0)); u = key(t, (0, 0), (.18, 1), (.7, 1), (1, 0)); p = idle(0)
    p.update({"kalca.p": (0, -.05 * v, -.02 * abs(v)), "gogus": (.1 * v, 0, .45 * v), "kalca": (0, 0, .15 * v), "kafa": (-.16, 0, -.45 * v), "bacak_sol": (-.3 * v, 0, 0), "diz_sol": (.2 * abs(v), 0, 0), "bacak_sag": (.25 * v, 0, 0), "etek_sol": (.15, 0, -.4 * v), "etek_sag": (.15, 0, -.4 * v), "tutam2": (.2, 0, -.5 * v), "saat": (0, .2 * v, 0)})
    return el(p, mix(HR, (-.36 + .2 * v, -.3 - .22 * v, 1.26 - .06 * v), u), mix(SAG, (.55 + .95 * v, 0, -.5 + .5 * v), u), HL + V(.03 * u, .05 * v, .06 * u), SOL, (.1 + .5 * u * v, 0, 0))
def wind(t):
    """Kurar: sol el yayı tutar, sağ el anahtarı çevirir. Elleri titremez. Döner."""
    a = math.tau * t; p = idle(0); p.update(kumas(t, 1, .05)); c = max(0, wave(t, 2))
    p.update({"kalca.p": (0, .02, -.05 - .008 * c), "gogus": (.22 + .02 * c, 0, .05 * math.sin(a)), "kafa": (.02, 0, -.05 * math.sin(a)), "gozluk": (.75, 0, 0), "gozluk.p": (0, -.03, -.05), "bacak_sol": (-.22, 0, .05), "diz_sol": (.3, 0, 0), "bacak_sag": (.1, 0, -.05), "diz_sag": (.12, 0, 0), "raf": (0, .02 * math.sin(a), 0)})
    return el(p, (-.05 + .085 * math.cos(a), -.44, 1.1 + .085 * math.sin(a)), (.6, 0, .9), (.13, -.44, 1.08), (1.1, 0, -1.1), (.3, .2 * math.sin(a), 0))
def blink(t): # Bir saniyeyi atlar: gövdesi ince bir çizgiye çekilir, ceketi geride kalır.
    p = run(.12); p.update(kumas(t, 3, .1, 1.0)); p.update({"kalca": (.4, 0, 0), "gogus": (.2, 0, 0), "kafa": (-.5, 0, 0), "kok.s": (.8 + .05 * wave(t), 1.25, 1.02)}); return el(p, (-.24, .14, 1.0), (-1.7, 0, .1), (.24, .14, 1.0), (-1.7, 0, -.1), (1.3, 0, 0))
def rewind(t):
    """Hareketi geriye oynar: düşen toplanır, uzanan çekilir; üç kez takılır, saatin ibresi ters döner."""
    q = 1 - tik(t, 3, .5); a, b = attack(.2 + .5 * q), run((q * 1.5) % 1); v = key(t, (0, 0), (.14, 1), (.84, 1), (1, 0)); p = idle(0)
    for k in set(a) | set(b):
        if k.endswith(".s"): continue
        x, y, z = p.get(k, (0, 0, 0)), a.get(k, (0, 0, 0)), b.get(k, (0, 0, 0)); p[k] = tuple(i + ((j * .55 + l * .45) - i) * v for i, j, l in zip(x, y, z))
    p.update({"ibre": (0, -12 * t, 0), "kok.p": (0, .10 * v * math.sin(q * 9), .08 * v), "gogus": (-.22 * v, 0, .3 * v * (q - .5)), "kafa": (.1 * v, 0, 0), "saatkapak": (-.4 * v, 0, 0)}); return p
def hit(t):
    v = key(t, (0, .4), (.2, 1), (1, 0)); q = v * wave(t, 5); p = idle(0)
    p.update({"kalca.p": (0, .06 * v, -.03 * v), "gogus": (-.24 * v, 0, -.2 * v), "kafa": (-.3 * v - .1, .05 * q, .25 * v), "kapak.p": (0, -.05 * min(1, v * 1.5), 0), "bacak_sag": (.25 * v, 0, 0), "diz_sag": (.2 * v, 0, 0), "saat": (.4 * v, .4 * q, 0), "tutam2": (.5 * v, 0, .4 * q), "etek_sol": (-.3 * v, 0, 0), "etek_sag": (-.3 * v, 0, 0), "koli": (.1 * q, .08 * q, 0), "agirlik": (.5 * v, .6 * q, 0)})
    return el(p, HR + V(.06 * v, -.1 * v, .2 * v), mix(SAG, (.8, 0, .4), v), HL + V(-.12 * v, -.14 * v, .3 * v), mix(SOL, (.6, 0, -.9), v), (.2 * v, .1 * q, 0))
def die(t):
    """Düşer; yarı yolda, 11:59'da bir an durur: borçlu olduğu saniye. Sonra düşüş biter, saatin kapağı kapanır."""
    k = key(t, (.04, 0), (.3, .5), (.56, .53), (.7, 1)); f = key(t, (.62, 0), (.76, 1)); th = key(t, (.72, 0), (.78, 1), (.88, 0)); s = soft(min(1, k * 2)); p = idle(0); w = k - .5
    p.update({"kok": (1.32 * f, 0, 0), "kok.p": (0, -.18 * k + .1 * f, .05 * th + .1 * f), "kalca.p": (0, .02 * s, -.44 * s + .1 * f), "kalca": (.12 * s, 0, .12 * s), "gogus": (.3 * s - .15 * f, 0, .22 * s), "kafa": (.25 * s - .3 * f, .2 * f, .35 * s), "kapak.p": (0, -.05 * key(t, (.72, 0), (.8, 1)), 0),
        "bacak_sol": (-1.15 * s + .9 * f, 0, .1), "diz_sol": (1.75 * s - 1.2 * f, 0, 0), "bacak_sag": (.05 * s + .15 * f, 0, -.08), "diz_sag": (1.35 * s - 1.0 * f, 0, 0), "etek_sol": (.5 * s - .3 * f, 0, .3 * s), "etek_sag": (.4 * s - .3 * f, 0, -.3 * s), "tutam2": (.6 * s - .4 * f, 0, .3 * s), "onluk": (-.7 * s + .7 * f, 0, 0), "saatkapak": (1.5 * key(t, (.84, 0), (.96, 1)), 0, 0), "saat": (.3 * s - .3 * f, .5 * th, 0), "agirlik": (.6 * s, 0, 0)})
    return el(p, mix(HR, (-.42, -.38, .98 - .1 * f), s), mix(SAG, (1.5, 0, -1.0), s), mix(HL, (.12, -.42, 1.12), s), mix(SOL, (1.4, 0, .9), s), (1.1 * s + .3 * f, 0, -.5 * s))
def rest(t):
    """Yirmi saniye beklerse: saatini açar, kulağına tutar, dinler. Ses yok. Kapatır, başını sallar."""
    v = key(t, (.02, 0), (.12, 1), (.8, 1), (.92, 0)); e = key(t, (.2, 0), (.3, 1), (.62, 1), (.7, 0)); no = key(t, (.68, 0), (.72, 1), (.8, 1), (.84, 0)) * wave((t - .68) / .16, 2); s = wave(t, 4); p = kumas(t, 3, .03)
    at = yol(t, (.02, tuple(W)), (.12, (.1, -.36, 1.28)), (.2, (.1, -.36, 1.3)), (.3, (.235, -.16, 1.6)), (.62, (.235, -.16, 1.6)), (.7, (.1, -.36, 1.3)), (.8, (.1, -.36, 1.28)), (.92, tuple(W)))
    p.update({"kalca.p": (.02 * v, 0, -.012 * v), "kalca": (0, .03 * v, 0), "gogus": (.04 + .015 * s, 0, 0), "kafa": (-.1 + .3 * v * (1 - e), .22 * e, .12 * no + .1 * e), "kapak.p": (0, -.05 * max(key(t, (.34, 0), (.38, 1), (.58, 1), (.61, 0)), key(t, (.86, 0), (.88, 1), (.9, 0))), 0), "saat.p": tuple(at[k] - W[k] for k in range(3)), "saat": (-.5 * v * (1 - e), 0, 1.35 * e), "saatkapak": (1.6 * key(t, (.01, 0), (.08, 1), (.14, 1), (.18, 0)) + 1.6 * key(t, (.72, 0), (.77, 1), (.95, 1), (.99, 0)), 0, 0), "agirlik": (0, .2 * wave(t, 5) * (1 - v), 0)})
    return el(p, HR + V(.02 * v, 0, 0), SAG, mix(HL, (at[0] + .03, at[1] + .02, at[2] - .09), v), mix(SOL, (-2.4, 0, -.5), v), (.05, 0, 0))
KLIPLER = (("idle", 4.0, idle), ("run", .54, run), ("attack", .5, attack), ("run_attack", .54, run_attack), ("sweep", .5, sweep), ("throw", .4, throw), ("cast", .55, cast), ("hit", .3, hit), ("die", 1.9, die), ("wind", .5, wind), ("blink", .3, blink), ("rewind", .6, rewind), ("rest", 8.0, rest))
