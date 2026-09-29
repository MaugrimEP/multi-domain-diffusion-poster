# Slightly noisier conditions for the phi(t) > 0 column of fig-gen: the paper's
# t = 200 sketch / mask tiles pushed on to t = 250 with the forward process
# q(x_250 | x_200) (linear betas 1e-4..2e-2, T = 1000).
import numpy as np
from PIL import Image
D = "/home/tmayet/PycharmProjects/MDD_poster/assets/method/"
abar = np.cumprod(1 - np.linspace(1e-4, 2e-2, 1000))
T0, T1 = 200, 250
r = abar[T1 - 1] / abar[T0 - 1]
rng = np.random.default_rng(250)
for d in (1, 2):
    x = np.asarray(Image.open(D + f"domain{d}_{T0}.png").convert("RGB"), dtype=np.float64) / 127.5 - 1
    x = np.sqrt(r) * x + np.sqrt(1 - r) * rng.standard_normal(x.shape)
    Image.fromarray(np.round((np.clip(x, -1, 1) + 1) * 127.5).astype(np.uint8)).save(D + f"domain{d}_{T1}.png")
