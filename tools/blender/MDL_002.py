"""MDL_002 Tümsek: basık, boynuzlu öbek canavarı."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(2)
ball((0, 0, 0.36), 0.42, "1c1a2b", detail=2, scale=(1, 1, 0.82))
for s in (-1, 1):
    ball((s * 0.15, -0.36, 0.46), 0.075, "3dff9a", shine=glow("3dff9a", 1))
    cone((s * 0.26, -0.05, 0.72), 0.1, 0.0, 0.3, "4a3a66", sides=5, rot=(0, s * 0.45, 0))
    ball((s * 0.26, -0.12, 0.07), 0.13, "2c2842", scale=(1, 1.3, 0.55))
for y, z in ((0.18, 0.68), (0.34, 0.52)):
    cone((0, y, z), 0.09, 0.0, 0.2, "4a3a66", sides=4, rot=(-0.6, 0, 0))
finish("MDL_002")
