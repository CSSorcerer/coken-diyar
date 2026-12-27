"""MDL_018 tomar; rengi oyundan gelir."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(18)
cone((0, 0, 0.09), 0.08, 0.08, 0.44, "f0f0f0", sides=8, rot=(0, 1.5708, 0))
for x in (-0.24, 0.24):
    cone((x, 0, 0.09), 0.095, 0.095, 0.05, "806040", sides=8, rot=(0, 1.5708, 0))
cone((0, 0, 0.09), 0.088, 0.088, 0.09, "a03028", sides=8, rot=(0, 1.5708, 0))
finish("MDL_018")
