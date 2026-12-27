"""MDL_006 mezarlık karosu: pahlı taş, altında kaya. Orijin üst yüzün ortası; renk oyundan gelir."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(6)
def ring(half, z):
    return [(-half, -half, z), (half, -half, z), (half, half, z), (-half, half, z)]
verts = ring(0.88, 0) + ring(0.96, -0.07) + ring(0.9, -0.4)
faces, shades = [[0, 1, 2, 3]], [1.0]
for top, bottom, shade in ((0, 4, 0.78), (4, 8, 0.5)):
    for i in range(4):
        faces.append([top + i, top + (i + 1) % 4, bottom + (i + 1) % 4, bottom + i])
        shades.append(shade)
faces.append([11, 10, 9, 8])
shades.append(0.3)
mesh(verts, faces, None, 0.03, shades=shades)
cone((0.1, -0.05, -0.72), 0.02, 0.62, 0.65, "606060", sides=6, vary=0.25)
for x, y, s in ((-0.5, 0.35, 0.11), (0.45, -0.5, 0.08)):
    box((x, y, 0.0), (s * 2, s, 0.02), "b0b0b0", rot=(0, 0, x * 2))
finish("MDL_006")
