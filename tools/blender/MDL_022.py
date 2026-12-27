"""MDL_022 alev çatlağı (TRP_002). Parçalar: taban, alev."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from common import *

reset(22)
base, fire = [], []
for n in range(5):
    x, y = (n - 2) * 0.34, (0.16 if n % 2 else -0.16)
    base.append(box((x, y, 0.02), (0.42, 0.26, 0.04), "17111c", rot=(0, 0, 0.6 if n % 2 else -0.6)))
    base.append(box((x, y, 0.045), (0.34, 0.08, 0.02), "ff6a1f", rot=(0, 0, 0.6 if n % 2 else -0.6), shine=glow("ff6a1f", 1.6)))
    high = 1.0 + random.uniform(-0.2, 0.35)
    fire.append(cone((x, y, high / 2), 0.2, 0.0, high, "ff7a24", sides=5, shine=glow("ff7a24", 2.2)))
    fire.append(cone((x + 0.08, y + 0.05, high * 0.3), 0.12, 0.0, high * 0.6, "ffd36a", sides=5, shine=glow("ffd36a", 2.6)))
join(base, "taban")
join(fire, "alev")
finish("MDL_022", True)
