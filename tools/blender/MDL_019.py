"""MDL_019 eşya çıkını; nadirlik rengi oyundan gelir."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(19)
ball((0, 0, 0.18), 0.24, "ffffff", detail=2, scale=(1, 1, 0.8))
cone((0, 0, 0.39), 0.1, 0.05, 0.08, "505050", sides=8)
cone((0, 0, 0.47), 0.04, 0.11, 0.1, "e0e0e0", sides=8)
finish("MDL_019")
