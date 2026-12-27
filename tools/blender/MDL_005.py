"""MDL_005 Mezar Bekçisi: kukuletalı dev, elinde kürek, belinde fener. Ön yüz -Y."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(5)
CLOTH, DEEP, STONE, WOOD = "2b2740", "17152a", "6a7396", "4a3220"
cone((0, 0, 0.75), 1.05, 0.75, 1.5, CLOTH, sides=10)
cone((0, 0.05, 1.95), 0.95, 0.6, 1.0, CLOTH, sides=10)
box((0, 0, 1.42), (1.7, 1.45, 0.16), WOOD, bevel=0.04)
ball((0, -0.12, 2.6), 0.55, DEEP, detail=2)
cone((0, 0.12, 2.85), 0.68, 0.05, 1.0, "3a3458", sides=9, rot=(-0.3, 0, 0))
for s in (-1, 1):
    ball((s * 0.2, -0.6, 2.62), 0.105, "3dff9a", detail=2, shine=glow("3dff9a", 1))
    ball((s * 0.95, 0.02, 2.2), 0.45, STONE, detail=2, scale=(1, 1, 0.8))
    cone((s * 1.0, 0.05, 2.6), 0.14, 0.0, 0.45, "8089ab", sides=5, rot=(0, s * 0.4, 0))
    cone((s * 1.12, -0.2, 1.65), 0.27, 0.2, 1.05, CLOTH, sides=8, rot=(0.35, -s * 0.15, 0))
    ball((s * 1.17, -0.42, 1.12), 0.24, "4c4a66", detail=2)
    box((s * 0.45, -0.25, 0.12), (0.5, 0.8, 0.24), DEEP, bevel=0.06)
# Kürek (sağ el).
cone((-1.17, -0.5, 1.75), 0.065, 0.065, 3.1, WOOD, sides=6)
box((-1.17, -0.5, 3.5), (0.62, 0.09, 0.8), "8089ab", bevel=0.03)
box((-1.17, -0.5, 3.95), (0.4, 0.07, 0.2), "a8b0cc", bevel=0.02)
# Bel feneri ve mezar taşı sırtlığı.
box((0.45, -0.82, 1.2), (0.24, 0.24, 0.32), "ff7a2e", shine=glow("ff7a2e", 1.5))
box((0.45, -0.82, 1.39), (0.32, 0.32, 0.06), DEEP)
box((0, 0.85, 1.95), (0.95, 0.2, 1.3), STONE, bevel=0.07, rot=(-0.12, 0, 0))
box((0, 0.97, 2.1), (0.12, 0.05, 0.6), DEEP, rot=(-0.12, 0, 0))
box((0, 0.98, 2.2), (0.42, 0.05, 0.12), DEEP, rot=(-0.12, 0, 0))
for x in (-0.55, 0, 0.55):
    cone((x, -0.02, 0.06), 0.5, 0.3, 0.12, "2f6b52", sides=6)
finish("MDL_005")
