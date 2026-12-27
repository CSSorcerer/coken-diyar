"""MDL_003 Gözcü: havada süzülen kukuletalı tek göz."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(3)
cone((0, 0, 0.55), 0.03, 0.34, 0.6, "17282e", sides=8)
cone((0, 0.02, 1.02), 0.36, 0.2, 0.4, "1f3a40", sides=8)
cone((0, 0.08, 1.34), 0.22, 0.0, 0.32, "1f3a40", sides=8, rot=(-0.35, 0, 0))
ball((0, -0.29, 1.03), 0.15, "3dff9a", detail=2, shine=glow("3dff9a", 1))
ball((0, -0.425, 1.03), 0.055, "0c1410")
for s in (-1, 1):
    cone((s * 0.42, -0.05, 0.82), 0.02, 0.09, 0.42, "2f5560", sides=5, rot=(0, -s * 0.5, 0))
finish("MDL_003")
