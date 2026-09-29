# MSDM noisy conditions for sample 23875 (last row of paper Fig. 3): the clean
# sketch / mask noised to the face's level with the paper's forward process
# (linear betas 1e-4..2e-2, T = 1000). At the true level the last two noisy
# columns (t = 787, 600) are almost pure noise on the poster, so they are drawn
# at a lighter level (SHOWN_T); the gauges still show the true t.
import numpy as np
from PIL import Image
D = "/home/tmayet/PycharmProjects/MDD_poster/assets/drift/"
abar = np.cumprod(1 - np.linspace(1e-4, 2e-2, 1000))
SHOWN_T = {"0213": 400, "0400": 250}
rng = np.random.default_rng(23875)
for kind in ("sketch", "mask"):
    x0 = np.asarray(Image.open(D + f"23875_{kind}.png").convert("RGB"), dtype=np.float64) / 127.5 - 1
    for st in ("0098", "0139", "0213", "0400", "1000"):
        t = SHOWN_T.get(st, 1000 - int(st))
        xt = x0 if t == 0 else np.sqrt(abar[t - 1]) * x0 + np.sqrt(1 - abar[t - 1]) * rng.standard_normal(x0.shape)
        Image.fromarray(np.round((np.clip(xt, -1, 1) + 1) * 127.5).astype(np.uint8)).save(D + f"23875_{kind}_noisy_{st}.png")
