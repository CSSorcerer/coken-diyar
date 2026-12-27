"""MDL_007 sütun: kırık taş sütun, yosunlu."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(7)
box((0, 0, 0.15), (1.3, 1.3, 0.3), "4a4a68", bevel=0.06)
cone((0, 0, 1.25), 0.46, 0.38, 1.9, "6a7396", sides=8)
for z in (0.42, 2.05):
    cone((0, 0, z), 0.52, 0.52, 0.16, "565d80", sides=8)
box((0.05, -0.02, 2.32), (1.05, 1.05, 0.3), "6a7396", rot=(0.1, -0.12, 0.3), bevel=0.06)
box((-0.15, 0.1, 2.62), (0.45, 0.4, 0.35), "565d80", rot=(0.3, 0.2, 0.8), bevel=0.05)
for p in ((0.45, -0.3, 0.33), (-0.5, 0.2, 0.34), (0.2, -0.38, 0.55)):
    ball(p, 0.16, "2f6b52", scale=(1.2, 1, 0.55))
finish("MDL_007")
