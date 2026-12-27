"""MDL_001 Kurye: ayrı parçalar (animasyon Godot'da). Ön yüz -Y, sağ el -X."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(1)
CLOAK, DARK, SKIN, BOX, STRAP, METAL = "c8332b", "26202b", "e0a878", "b98a52", "4a3220", "8089ab"

def part(name, joint, pieces):
    o = join(pieces, name)
    pivot(o, joint)
    return o

# Gövde: pelerin ve atkı.
part("govde", (0, 0, 0.45), [
    cone((0, 0.02, 0.74), 0.38, 0.2, 0.68, CLOAK, sides=10),
    cone((0, 0.0, 0.5), 0.3, 0.27, 0.12, DARK, sides=10),
    box((0, -0.02, 0.62), (0.52, 0.42, 0.06), STRAP),
    cone((0, 0, 1.08), 0.25, 0.19, 0.12, "a02820", sides=10),
])
part("kafa", (0, 0, 1.12), [
    ball((0, -0.02, 1.32), 0.23, SKIN, detail=2),
    ball((0, 0.05, 1.39), 0.27, CLOAK, detail=2, scale=(1.02, 0.95, 0.95)),
    box((0, -0.19, 1.3), (0.34, 0.1, 0.24), SKIN, bevel=0.04),
    box((-0.08, -0.245, 1.33), (0.05, 0.02, 0.06), DARK),
    box((0.08, -0.245, 1.33), (0.05, 0.02, 0.06), DARK),
    box((0, -0.17, 1.5), (0.42, 0.22, 0.07), "a02820", rot=(0.25, 0, 0), bevel=0.02),
])
for side, name in ((1, "sol"), (-1, "sag")):
    part("ayak_" + name, (side * 0.13, 0, 0.45), [
        box((side * 0.13, 0, 0.29), (0.15, 0.17, 0.34), DARK, bevel=0.03),
        box((side * 0.13, -0.05, 0.08), (0.19, 0.31, 0.16), STRAP, bevel=0.05),
    ])
arm = lambda side: [
    cone((side * 0.33, 0, 0.86), 0.11, 0.08, 0.42, CLOAK, sides=8, rot=(0, -side * 0.35, 0)),
    ball((side * 0.42, -0.02, 0.63), 0.085, SKIN),
]
part("kol_sol", (0.26, 0, 1.04), arm(1))
part("kol_sag", (-0.26, 0, 1.04), arm(-1) + [
    cone((-0.46, -0.08, 0.86), 0.028, 0.028, 1.35, STRAP, sides=6),
    box((-0.46, -0.08, 1.56), (0.22, 0.22, 0.04), "1d1a22"),
    box((-0.46, -0.08, 1.68), (0.16, 0.16, 0.2), "ffd36b", shine=glow("ffd36b", 4)),
    cone((-0.46, -0.08, 1.85), 0.17, 0.01, 0.14, "1d1a22", sides=4, rot=(0, 0, 0.785)),
])
part("koli", (0, 0.25, 0.9), [
    box((0, 0.43, 0.92), (0.62, 0.36, 0.52), BOX, bevel=0.035),
    box((0, 0.43, 0.92), (0.11, 0.38, 0.54), STRAP),
    box((0, 0.43, 0.92), (0.64, 0.38, 0.08), STRAP),
    box((0.19, 0.615, 1.04), (0.14, 0.02, 0.1), "e8e2d0"),
    box((-0.25, 0.22, 1.1), (0.07, 0.05, 0.3), STRAP),
    box((0.25, 0.22, 1.1), (0.07, 0.05, 0.3), STRAP),
])
finish("MDL_001", parts=True)
