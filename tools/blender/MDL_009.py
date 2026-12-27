"""MDL_009 mezar taşı."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(9)
box((0, 0, 0.07), (0.8, 0.4, 0.14), "3d3c5c", bevel=0.03)
outline = [(-0.3, 0.12), (0.3, 0.12), (0.3, 0.68), (0.2, 0.86), (0, 0.94), (-0.2, 0.86), (-0.3, 0.68)]
n = len(outline)
verts = [(x, -0.09, z) for x, z in outline] + [(x, 0.09, z) for x, z in outline]
faces = [list(range(n)), list(range(2 * n - 1, n - 1, -1))] + [[i, i + n, (i + 1) % n + n, (i + 1) % n] for i in range(n)]
mesh(verts, faces, "8089ab")
box((0, -0.1, 0.62), (0.07, 0.03, 0.3), "2e2d4c")
box((0, -0.1, 0.67), (0.22, 0.03, 0.07), "2e2d4c")
ball((0.26, -0.08, 0.17), 0.1, "2f6b52", scale=(1.3, 1, 0.6))
finish("MDL_009")
