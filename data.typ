// Numbers copied from the paper's tables (MDD_paper/tables/*.tex).

// BL3NDT, cube -> (pyramid, icosphere), MAE x 1e-1 (blender_table_results.tex)
#let bl-N = (100, 70, 40, 10, 0)
#let bl = (
  msdm: (1.962, 2.028, 2.186, 2.925, none),
  umm: (0.359, 0.503, 0.852, 4.601, none),
  msdm-n: (1.976, 1.944, 1.971, 2.060, 2.321),
  umm-n: (0.353, 0.422, 0.443, 0.544, 3.324),
  mdd: (0.316, 0.338, 0.361, 0.399, 0.434),
)
#let bl-bridge = (msdm-n: 3.036, umm-n: 3.444, mdd: 1.199)

// BraTS 2020, T1 at P50 with 4 -> 1 input domains, PSNR
// (brats2020_bymetric_t1_missing_scan.tex)
#let br-in = (
  msdm-n: (21.456, 21.336, 20.615, 18.711),
  umm-n: (22.188, 22.175, 22.055, 21.758),
  mdd: (22.928, 22.934, 22.503, 22.075),
)

// BraTS 2020, PSNR at P50 for every modality (brats2020_big_table.tex)
#let br-p50 = (
  "T1": (msdm: 11.077, umm: 13.280, msdm-n: 21.456, umm-n: 22.188, mdd: 22.928),
  "T1ce": (msdm: 19.067, umm: 26.558, msdm-n: 16.943, umm-n: 26.680, mdd: 27.285),
  "T2": (msdm: 15.844, umm: 23.980, msdm-n: 12.321, umm-n: 24.036, mdd: 24.788),
  "FLAIR": (msdm: 17.764, umm: 22.059, msdm-n: 12.366, umm-n: 22.726, mdd: 23.663),
)

// CelebAMask-HQ, (sketch, mask) -> face (celebahq_face.tex)
#let cel-face = (
  // (LPIPS 100 %, LPIPS 0 %, SSIM 100 %, SSIM 0 %)
  msdm-n: (0.3814, 0.3785, 0.1483, 0.1306),
  umm-n: (0.2930, 0.3500, 0.2902, 0.2177),
  mdd: (0.2305, 0.3023, 0.4385, 0.3381),
)

// generation time in s for n translated domains, A100 (generation_speed.tex)
#let speed = (mdd: 20.1, ctrl-1: 7.5, ctrl-5: 37.3)
