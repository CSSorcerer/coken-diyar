"""MDL_004 Toslayan: iri, ileri boynuzlu hücumcu."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(4)
ball((0, 0.1, 0.55), 0.48, "33202e", detail=2, scale=(1.05, 1.25, 0.95))
ball((0, -0.42, 0.52), 0.3, "251824", detail=1, scale=(1.15, 1, 0.9))
for s in (-1, 1):
    ball((s * 0.13, -0.69, 0.58), 0.055, "3dff9a", shine=glow("3dff9a", 1))
    cone((s * 0.34, -0.55, 0.72), 0.11, 0.06, 0.34, "b8b0a0", sides=6, rot=(0, s * 1.2, 0))
    cone((s * 0.47, -0.72, 0.8), 0.065, 0.0, 0.36, "d8d0c0", sides=6, rot=(1.45, 0, 0))
    for y in (-0.18, 0.42):
        box((s * 0.3, y, 0.14), (0.2, 0.22, 0.3), "1c121c", bevel=0.04)
for y in (-0.05, 0.22, 0.48):
    cone((0, y, 1.02 - abs(y - 0.15) * 0.3), 0.1, 0.0, 0.22, "ff7a2e", sides=4)
finish("MDL_004")
