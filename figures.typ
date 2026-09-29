// =============================================================================
// MDD poster — figures. Every figure is built here from the paper's raw image
// tiles and numbers (data.typ); layout rules come from theme.typ.
// =============================================================================
#import "theme.typ": *
#import "data.typ": *

// only images that appear in the paper (figure sources of MDD_paper)
#let cel(d, k) = "assets/celeba/domain" + str(d) + "_sample" + str(k) + "_0.png"
// t: a noise level present in the paper (100, 200, 999) or "clean"
#let noise(d, t) = "assets/method/domain" + str(d) + "_" + str(t) + ".png"
#let domains = ("face", "sketch", "mask")

// small label cell right-aligned in a grid row
#let rl(body, sub: none) = align(right + horizon, {
  text(font: sans-md, size: fs-small, fill: ink, body)
  if sub != none { linebreak(); text(font: mono, size: fs-label, fill: tx-3, sub) }
})

// coloured key square + text, for row-group headers
#let group(color, body) = {
  box(width: 5mm, height: 5mm, radius: 1mm, fill: color, baseline: 0.5mm)
  h(3mm)
  text(font: sans-sb, size: fs-small, fill: ink, body)
}

// =============================================================================
// 01 — task: semi-supervised training set + every translation direction
// =============================================================================
#let fig-task(w) = {
  let rg = 2.5mm
  let name(m) = {
    let given = range(3).filter(d => m.at(d) == 1).map(d => domains.at(d))
    let gen = range(3).filter(d => m.at(d) == 0).map(d => domains.at(d))
    text(size: fs-label + 1pt, fill: tx-2, {
      if given.len() == 0 { [nothing] } else { given.join(", ") }
      [ → ]
      text(font: sans-md, fill: ink, if given.len() == 0 { [all three] } else { gen.join(", ") })
    })
  }
  let configs = ((0, 1, 1), (1, 0, 0), (0, 1, 0), (1, 0, 1), (1, 1, 0), (0, 0, 1), (0, 0, 0))
  // tile size: as large as the column's height allows (section 02 sits below)
  let s = 30mm
  // (sample id, available views)
  let pts = ((0, (1, 1, 1)), (3, (0, 1, 1)), (1, (1, 0, 0)), (8, (0, 0, 1)))
  let matrix = grid(
    columns: (auto, s, s, s), column-gutter: 2.5mm, row-gutter: rg,
    align: center + horizon,
    [], ..domains.map(d => label(d)),
    ..pts.enumerate().map(((i, (k, m))) => (
      text(size: fs-small, fill: tx-3)[$x_#(i + 1)$],
      ..range(3).map(d => if m.at(d) == 1 { tile(cel(d, k), s) } else { hole(s) }),
    )).flatten(),
  )

  let ms = 14mm // chips keep their size so every direction name stays on one line
  let target = box(width: ms, height: ms, radius: 1.2mm, stroke: 2.6pt + c-ours, fill: cyan-50,
    align(center + horizon, text(font: mono-sb, size: 20pt, fill: t-ours)[?]))
  let chip(m) = box(grid(columns: 3, column-gutter: 1.6mm,
    ..range(3).map(d => if m.at(d) == 1 { tile(cel(d, 0), ms) } else { target })))
  // the chips span exactly the matrix's four tile rows, evenly spaced; the
  // hidden first row matches the matrix's domain header
  let n = configs.len()
  let g = (4 * s + 3 * rg - n * ms) / (n - 1)
  let dirs = grid(columns: (auto, auto), column-gutter: 4mm,
    rows: (auto, ..range(n).map(_ => ms)), row-gutter: (rg, ..range(n - 1).map(_ => g)),
    align: left + horizon,
    hide(label[face]), [],
    ..configs.map(m => (chip(m), name(m))).flatten())

  // padding instead of gutter so the separator sits midway between the panels
  grid(columns: (auto, 1fr), row-gutter: 4mm,
    inset: (x, _) => if x == 0 { (right: 8mm) } else { (left: 8mm) },
    grid.vline(x: 1, stroke: 1.2pt + ui-3),
    label[training set · views go missing], label[one model · every direction],
    matrix, dirs,
  )
}

// =============================================================================
// 02 — problem: noisy conditions vs clean conditions along one generation
// (sample 23875, last row of paper Fig. 3; step 0000 is t = T, 1000 is t = 0). The noisy
// conditions are not in the paper: they are the clean sketch / mask noised with
// the paper's linear schedule (scratch script make_noisy.py); the last two noisy
// columns are drawn lighter than their true t so they stay readable.
// =============================================================================
#let steps = ("0098", "0139", "0213", "0400", "1000")
#let drift(k) = "assets/drift/23875_" + k + ".png"

#let fig-problem(w) = {
  let n = steps.len()
  let g = 1.5mm
  let s = calc.min(37mm, (w - 30mm - g * n) / n)
  let lw = w - n * (s + g)
  let tv = steps.map(st => 1000 - int(st)) // diffusion time of each column
  let gauges(ts) = ts.map(t => gauge(t, s, h: 2.2mm))
  // time axis, drawn under each group's predictions
  let axis = ([], grid.cell(colspan: n, inset: (top: 1mm), {
    set text(font: mono, size: fs-label, fill: tx-3)
    grid(columns: (auto, 1fr, auto), column-gutter: 3mm, align: horizon,
      [t = T], line(length: 100%, stroke: 1.2pt + tx-3), [t = 0 #h(1mm) →])
  }))
  let rows(..cells) = grid(
    columns: (lw, ..range(n).map(_ => s)), column-gutter: g, row-gutter: g,
    align: center + horizon, ..cells)
  // ---- noisy condition (MSDM)
  rows(
    grid.cell(colspan: n + 1, align: left, inset: (top: 1mm, bottom: 1.5mm),
      group(c-noisy)[#MSDM — the condition is noised to the target's level]),
    rl[sketch], ..steps.map(st => tile(drift("sketch_noisy_" + st), s, role: "noisy-in")),
    rl[mask], ..steps.map(st => tile(drift("mask_noisy_" + st), s, role: "noisy-in")),
    rl(text(size: fs-label, fill: tx-3)[cond. noise]), ..gauges(tv),
    rl[face $hat(x)_0$], ..steps.map(st => tile(drift("msdm_" + st), s, role: "noisy")),
    // identity of each MSDM prediction: it switches three times before settling
    rl(text(size: fs-label, fill: tx-3)[identity]),
    ..("man", "woman", "man", "woman", "woman").enumerate().map(((i, id)) => {
      set text(size: fs-label + 1pt)
      if i in (1, 2, 3) { text(fill: t-noisy, sb[⇄ #id]) } else { text(fill: tx-2, id) }
    }),
    ..axis,
  )
  // ---- clean condition (MDD, ours), set apart in a tinted box; the outset keeps
  // its columns aligned with the MSDM rows above
  v(6mm)
  block(fill: cyan-50, stroke: 1.6pt + c-ours, radius: 3mm,
    outset: (x: 4mm), inset: (y: 4mm), rows(
    grid.cell(colspan: n + 1, align: left, inset: (bottom: 1.5mm),
      group(c-ours)[#MDD (ours) — the condition stays clean]),
    rl[inputs], tile(drift("sketch"), s), tile(drift("mask"), s),
    grid.cell(colspan: n - 2, align: left + horizon, inset: (left: 3mm),
      text(size: fs-label + 1pt, fill: tx-2)[the same clean views are fed at #sb[every] step: \
        $t^"sketch" = t^"mask" = 0$ while $t^"face"$ goes $T → 0$]),
    rl(text(size: fs-label, fill: tx-3)[cond. noise]), ..gauges(tv.map(_ => 0)),
    // MDD shows the paper's first two predictions (steps 0000, 0098), then the MSDM steps
    rl[face $hat(x)_0$], ..("0000", "0098", ..steps.slice(2)).map(st => tile(drift("mdd_" + st), s, role: "ours")),
    // MDD keeps one identity: the steps go to refining it instead of correcting it
    rl(text(size: fs-label, fill: tx-3)[identity]),
    grid.cell(colspan: n, text(size: fs-label + 1pt, fill: t-ours)[
      #sb[the same woman from the first step]: every later step refines her]),
    ..axis,
  ))
}

// =============================================================================
// 03 — method: training on one data point with a missing view
// =============================================================================
#let net-box(h, body) = box(width: 100%, height: h, radius: 3mm, fill: cyan-100, stroke: 2pt + cyan-600, inset: 3mm,
  align(center + horizon, text(fill: ink, size: fs-small, body)))

#let fig-train(w) = {
  let s = 33mm
  let num(body, c: tx-2) = text(font: mono, size: fs-small, fill: c, body)
  let rows = (
    // domain, x0, t_sup, m, T, x_T, t, loss
    ("face", tile(noise(0, "clean"), s), "100", "1", [100], noise(0, 100), 100, true),
    ("sketch", hole(s), "500", "0", sb[T], noise(1, 999), 1000, false),
    ("mask", tile(noise(2, "clean"), s), "200", "1", [200], noise(2, 200), 200, true),
  )
  let hdr(body, m: none) = align(center + bottom, {
    label(body)
    if m != none { h(1.5mm); text(size: fs-small, fill: tx-3, m) }
  })
  grid(
    columns: (auto, s, auto, auto, auto, s, auto, 1fr, auto, auto),
    column-gutter: 3.2mm, row-gutter: 3mm, align: center + horizon,
    [], hdr([data], m: $x_0$), hdr([], m: $cal(T)_"sup"$), hdr([], m: $m_"sup"$), hdr([], m: $cal(T)$), hdr([input], m: $x_cal(T)$),
    [], hdr[network], [], hdr[loss],
    ..rows.enumerate().map(((i, (d, x0, ts, m, T, xt, t, ok))) => (
      rl(d),
      x0,
      num(if ok { ts } else { strike(stroke: 1.5pt + t-noisy, ts) }),
      num(m),
      num(T, c: ink),
      stack(spacing: 1.6mm, tile(xt, s, role: if ok { "given" } else { "missing" }), gauge(t, s)),
      arrow(size: 24pt),
      ..if i == 0 { (grid.cell(rowspan: 3, net-box(3 * s + 10mm)[
        #text(size: 30pt)[$epsilon_theta (x_cal(T), cal(T))$] \
        #v(2mm)
        #text(size: fs-label, fill: tx-2)[one U-Net \ one time embedding \ per domain]
      ]),) } else { () },
      arrow(size: 24pt),
      if ok { text(size: 30pt, fill: ink)[#yes #h(1mm) $norm(epsilon - hat(epsilon))^2$] }
      else { text(size: 30pt, fill: tx-3)[#no #h(1mm) no loss] },
    )).flatten(),
  )
}

// =============================================================================
// 03 — method: conditional generation (face from sketch + mask)
// =============================================================================
#let fig-gen(w) = {
  // face at t = T, 200, 0 with clean conditions (phi = 0), then the paper's
  // phi(t) > 0 variant where the conditions are noised too
  let ts = ((999, "999"), (200, "200"), (0, "clean"))
  let n = ts.len()
  let lw = 40mm
  let g = 3.5mm
  let s = 32mm
  let tl(t) = text(font: mono, size: fs-label, fill: tx-3,
    if t >= 999 [t = T] else [t = #t])
  let cell(path, t, role: "given") = stack(spacing: 1.6mm, tile(path, s, role: role), gauge(t, s))
  let note(body) = align(left + horizon, text(size: fs-label + 1pt, fill: tx-2, body))
  grid(
    // the phi(t) > 0 column is widened by 7mm and right-aligned so the separator
    // sits midway between the two groups
    columns: (lw, s, s, s, s + 7mm, 1fr), column-gutter: (g, g, g, 7mm, g), row-gutter: 3mm,
    align: (x, _) => if x == 4 { right + horizon } else { center + horizon },
    grid.vline(x: 4, stroke: 1.2pt + ui-3),
    [], ..ts.map(((t, _)) => tl(t)),
    box(width: s, align(center, text(font: mono, size: fs-label, fill: tx-3)[$phi(t) = 250$])), [],
    rl([face], sub: [target, m=0]),
    ..ts.map(((t, k)) => cell(noise(0, k), t, role: "ours")),
    grid.cell(colspan: 2, inset: (left: 7mm), note[#sb[optional:] noise the conditions to $phi(t) > 0$: less faithful, #sb[more diverse]]),
    rl([sketch], sub: [given, m=1]),
    ..ts.map(_ => cell(noise(1, "clean"), 0)), cell(noise(1, 250), 250), [],
    rl([mask], sub: [given, m=1]),
    ..ts.map(_ => cell(noise(2, "clean"), 0)), cell(noise(2, 250), 250), [],
  )
}

// =============================================================================
// 04 — BL3NDT: MAE vs amount of full supervision
// =============================================================================
#let px(N) = (100 - N) / 100
#let fig-bl3ndt(w, ht) = {
  let bx = 1.2
  let ser(v, color, dash: none, hollow: false) = (color: color, dash: dash, hollow: hollow,
    pts: v.zip(bl-N).filter(((y, _)) => y != none).map(((y, N)) => (px(N), y)))
  plot(w: w, h: ht, x-range: (-0.05, 1.3), y-range: (0, 5),
    y-ticks: range(0, 6).map(v => (v, [#v])),
    x-ticks: bl-N.map(N => (px(N), [#N%])) + ((bx, [bridge]),),
    x-title: [fully-supervised data points $N$ #h(2mm) →  less supervision],
    y-title: [MAE (×10#super[−1]) ↓],
    pad-l: 14mm, pad-t: 12mm,
    series: (
      ser(bl.msdm, c-noisy, dash: (6pt, 4pt), hollow: true),
      ser(bl.umm, c-bin, dash: (6pt, 4pt), hollow: true),
      ser(bl.msdm-n, c-noisy),
      ser(bl.umm-n, c-bin),
      ser(bl.mdd, c-ours),
      (color: c-noisy, pts: ((bx, bl-bridge.msdm-n),)),
      (color: c-bin, pts: ((bx, bl-bridge.umm-n),)),
      (color: c-ours, pts: ((bx, bl-bridge.mdd),)),
    ),
    overlay: (fx, fy) => {
      // separator before the bridge setting
      place(top + left, dx: fx(1.1), dy: fy(5), line(angle: 90deg, length: fy(0) - fy(5), stroke: 0.8pt + ui-3))
      // selective direct labels
      let lab(x, y, body, dx: 3mm, dy: -9mm) = place(top + left, dx: fx(x) + dx, dy: fy(y) + dy,
        text(font: sans, size: fs-label + 1pt, fill: tx-2, body))
      lab(1, bl.mdd.at(4), sb[0.43], dx: 3.5mm, dy: -10mm)
      lab(bx, bl-bridge.mdd, [#sb[1.20]], dx: 4mm, dy: -3.5mm)
      lab(0.9, bl.umm.at(3), [4.60], dx: -17mm, dy: -4.5mm)
    },
  )
}

// =============================================================================
// 05 — BraTS: PSNR of T1 when fewer and fewer inputs are given (P50)
// =============================================================================
#let fig-inputs(w, ht) = {
  let pos(n) = 4 - n
  let ser(v, color) = (color: color, pts: v.enumerate().map(((i, y)) => (i, y)))
  plot(w: w, h: ht, x-range: (-0.2, 3.35), y-range: (18, 23.5),
    y-ticks: range(18, 24).map(v => (v, [#v])),
    x-ticks: (4, 3, 2, 1).map(n => (pos(n), [#n])),
    x-title: [number of input modalities],
    y-title: [T1 PSNR ↑],
    pad-l: 14mm, pad-t: 12mm, pad-r: 18mm,
    series: (ser(br-in.msdm-n, c-noisy), ser(br-in.umm-n, c-bin), ser(br-in.mdd, c-ours)),
    overlay: (fx, fy) => {
      let lab(y, body, dy: -3mm) = place(top + left, dx: fx(3) + 4mm, dy: fy(y) + dy,
        text(font: mono, size: fs-label, fill: tx-2, body))
      let drop(v) = calc.round((v.at(3) / v.at(0) - 1) * 100)
      lab(br-in.mdd.at(3), [#drop(br-in.mdd)%], dy: -7mm)
      lab(br-in.umm-n.at(3), [#drop(br-in.umm-n)%], dy: 0mm)
      lab(br-in.msdm-n.at(3), [#drop(br-in.msdm-n)%])
    },
  )
}

// =============================================================================
// 05 — BraTS: every modality at P50 (half of the views missing), dot plot
// =============================================================================
#let fig-p50(w, ht) = {
  let mods = ("T1", "T1ce", "T2", "FLAIR")
  let ser(k, color, hollow: false) = (color: color, hollow: hollow, line: false,
    pts: mods.enumerate().map(((i, mo)) => (br-p50.at(mo).at(k), 4 - i)))
  plot(w: w, h: ht, x-range: (10, 28.5), y-range: (0.4, 4.6),
    y-ticks: mods.enumerate().map(((i, mo)) => (4 - i, text(fill: tx-2)[#mo])),
    x-ticks: (10, 15, 20, 25).map(v => (v, [#v])),
    x-title: [PSNR → at P50 (each view kept with prob. 0.5)],
    pad-l: 18mm, pad-t: 4mm,
    series: (
      ser("msdm", c-noisy, hollow: true), ser("umm", c-bin, hollow: true),
      ser("msdm-n", c-noisy), ser("umm-n", c-bin), ser("mdd", c-ours),
    ),
  )
}

#let legend-methods(full: true, size: fs-small) = {
  let items = if full { (
    key(c-noisy, [MSDM], hollow: true, dash: (6pt, 4pt), size: size),
    key(c-bin, [UMM-CSGM], hollow: true, dash: (6pt, 4pt), size: size),
  ) } else { () }
  items += (key(c-noisy, [MSDM[N]], size: size), key(c-bin, [UMM[N]], size: size),
    key(c-ours, [#sb[MDD] (ours)], size: size))
  items.join(h(if size < fs-small { 4mm } else { 6mm }))
}

// =============================================================================
// qualitative grids
// =============================================================================
#let colhead(body) = align(center + bottom, label(body, size: fs-label - 1pt))

// MDD row/column highlight: a (cw x ch) cell that also paints a solid teal band of
// (bw x bh) from its top-left corner, under the cells that follow it in the grid
#let mdd-band(cw, ch, bw, bh, body, pad: 1.2mm) = box(width: cw, height: ch, {
  place(top + left, dx: -pad, dy: -pad,
    box(width: bw + 2 * pad, height: bh + 2 * pad, fill: c-ours, radius: 2mm))
  body
})

// BraTS T1 regenerated from all other modalities, rows = supervision level
#let fig-brats-t1(w, id: "1581") = {
  let models = (("msdm", [MSDM]), ("umm_csgm", [UMM]), ("msdm_noise", [MSDM[N]]),
    ("umm_csgm_noise", [UMM[N]]), ("model_clean", [MDD]))
  let lw = 16mm
  let g = 1.5mm
  let n = models.len() + 1
  let s = (w - lw - g * n - 2mm) / n
  let p(m, sup) = "assets/brats/t1_imgnb_" + id + "_" + m + "_" + sup + ".png"
  let hh = 6mm
  let band-head(nm) = mdd-band(s, hh, s, hh + 3 * (s + g),
    align(center + bottom, label(nm, size: fs-label - 1pt, fill: paper)))
  grid(columns: (lw, ..range(n - 1).map(_ => s), 2mm, s), rows: (hh, s, s, s),
    column-gutter: g, row-gutter: g, align: center + horizon,
    [], ..models.map(((m, nm)) => if m == "model_clean" { band-head(nm) } else { colhead(nm) }),
    [], colhead[GT],
    ..("100", "80", "50").map(sup => (
      text(font: mono, size: fs-label, fill: tx-2)[P#sup],
      ..models.map(((m, _)) => tile(p(m, sup), s,
        role: if m == "model_clean" { "plain" } else { "given" })),
      [],
      if sup == "100" { tile("assets/brats/t1_imgnb_" + id + "_gt.png", s) } else { [] },
    )).flatten(),
  )
}

// CelebAMask-HQ: (sketch, mask) -> face, N = 0 %
#let fig-celeba(w, ids: ("8567", "8958", "10858", "16160")) = {
  let cols = (("cond0", [sketch]), ("cond1", [mask]), ("gen_p0_msdm_noise", [MSDM[N]]),
    ("gen_p0_umm_csgm_noise", [UMM[N]]), ("gen_p0_mdd_condition", [MDD]), ("gt", [GT]))
  let g = 1.5mm
  let n = cols.len()
  let gap = 3mm
  let s = (w - g * (n - 1) - 2 * gap) / n
  let hh = 6mm
  grid(columns: (s, s, gap, s, s, s, gap, s), rows: (hh, ..ids.map(_ => s)),
    column-gutter: g, row-gutter: g, align: center + horizon,
    colhead[sketch], colhead[mask], [], colhead[MSDM[N]], colhead[UMM[N]],
    mdd-band(s, hh, s, hh + ids.len() * (s + g),
      align(center + bottom, label([MDD], size: fs-label - 1pt, fill: paper))),
    [], colhead[GT],
    ..ids.map(id => {
      let f(k) = "assets/faces/" + id + "_" + k + ".png"
      (tile(f("cond0"), s), tile(f("cond1"), s), [],
        tile(f("gen_p0_msdm_noise"), s), tile(f("gen_p0_umm_csgm_noise"), s),
        tile(f("gen_p0_mdd_condition"), s, role: "plain"), [], tile(f("gt"), s))
    }).flatten(),
  )
}

// BraTS: T1 regenerated with 4 -> 1 input modalities (sample 2500, P50)
#let fig-brats-rm(w, id: "2500") = {
  let rows = (([MSDM[N]], "given"), ([UMM[N]], "given"), ([MDD], "plain"))
  let lw = 22mm
  let g = 1.5mm
  let s = (w - lw - g * 5 - 2mm) / 5
  grid(columns: (lw, s, s, s, s, 2mm, s), column-gutter: g, row-gutter: g, align: center + horizon,
    [], ..(4, 3, 2, 1).map(n => colhead[#n in]), [], colhead[GT],
    ..rows.enumerate().map(((r, (nm, role))) => (
      if r == 2 {
        mdd-band(lw, s, lw + 4 * (s + g), s,
          align(center + horizon, text(font: mono-sb, size: fs-label, fill: paper, nm)))
      } else { text(font: mono, size: fs-label, fill: tx-2, nm) },
      ..range(4).map(c => tile("assets/brats/rm_" + id + "_r" + str(r) + "_c" + str(c) + ".png", s, role: role)),
      [],
      if r == 0 { tile("assets/brats/rm_" + id + "_r0_c4.png", s) } else { [] },
    )).flatten())
}

// BL3NDT: two data points (cube, pyramid, icosphere)
#let fig-bl3ndt-data(s) = {
  let t(k, c) = tile("assets/blender/" + str(k) + "_" + c + ".png", s)
  grid(columns: 7, column-gutter: 1.5mm, t(0, "A"), t(0, "B"), t(0, "C"), h(3mm), t(9, "A"), t(9, "B"), t(9, "C"))
}

// Line icons for the BL3NDT shapes, sized to the surrounding text
#let shape-icon(segs, s: 1.1em) = box(width: s, height: s, baseline: 18%, {
  let st = (paint: tx-2, thickness: 0.09em, join: "round", cap: "round")
  for pts in segs {
    place(polygon(stroke: st, ..pts.map(((x, y)) => (x * s, y * s))))
  }
})
#let ico-cube = shape-icon((
  ((.5, .05), (.95, .28), (.95, .75), (.5, .98), (.05, .75), (.05, .28)),
  ((.05, .28), (.5, .51), (.95, .28), (.5, .51), (.5, .98), (.5, .51)),
))
#let ico-pyramid = shape-icon((
  ((.5, .05), (.97, .8), (.6, .97), (.03, .8)),
  ((.5, .05), (.6, .97)),
))
#let ico-sphere = shape-icon((
  ((.5, .03), (.91, .27), (.91, .74), (.5, .97), (.09, .74), (.09, .27)),
  ((.5, .03), (.09, .74), (.91, .74)),
))
