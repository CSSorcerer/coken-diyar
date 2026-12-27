"""MDL_017 iksir şişesi; rengi oyundan gelir."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(17)
ball((0, 0, 0.16), 0.16, "ffffff", detail=2)
cone((0, 0, 0.34), 0.055, 0.055, 0.14, "c0c0c0", sides=8)
cone((0, 0, 0.44), 0.07, 0.07, 0.07, "403020", sides=8)
finish("MDL_017")
