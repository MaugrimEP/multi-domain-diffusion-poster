// =============================================================================
// Multiple Noises in Diffusion Model for Semi-Supervised Multi-Domain
// Translation (MDD) — TMLR 2025 poster.
// Build: typst compile --font-path fonts poster.typ
// =============================================================================
#import "@preview/tiaoma:0.3.0"
#import "theme.typ": *
#import "data.typ": *
#import "figures.typ": *

// A0 landscape
#let W = 1189mm
#let H = 841mm
#let mx = 28mm

#set page(width: W, height: H, margin: 0pt, fill: paper)
#set text(font: sans, size: fs-body, fill: ink, lang: "en", hyphenate: false)
#set par(justify: false, leading: 0.52em, spacing: 0.9em)
#set list(marker: text(fill: t-ours)[■], indent: 0mm, body-indent: 4mm, spacing: 0.7em)
#show math.equation: set text(font: "New Computer Modern Math")

#let paper-url = "https://openreview.net/forum?id=vYdT26kDYM"
#let code-url = "https://github.com/MaugrimEP/multi-domain-diffusion"
// =============================================================================
// header — teal band
// =============================================================================
#let hero = {
  let s = 60mm
  let item(path, t, name) = stack(spacing: 2.2mm,
    box(width: s, height: s, radius: 1.5mm, clip: true, image(path, width: s, height: s)),
    gauge(t, s, h: 3mm, fill: on-band, track: band-track),
    align(center, text(font: mono, size: fs-label, fill: on-band-2)[#name · #if t >= 1000 [T] else [#t]]),
  )
  set text(fill: on-band)
  stack(spacing: 5mm,
    grid(columns: 3, column-gutter: 4mm,
      item(noise(0, "clean"), 0, "face"), item(noise(1, 999), 1000, "sketch"), item(noise(2, 200), 200, "mask")),
    align(center, text(size: fs-small, fill: on-band-2)[one data point · #text(fill: on-band)[one noise level per domain]]),
  )
}

#block(width: 100%, fill: band, inset: (x: mx, top: 9mm, bottom: 9mm), {
  grid(columns: (1fr, auto), column-gutter: 20mm, align: horizon,
    {
      grid(columns: 2, column-gutter: 5mm, align: horizon,
        box(fill: on-band-2, radius: 2mm, inset: (x: 5.5mm, y: 3.5mm),
          label(fill: band, size: 30pt)[Accepted at TMLR]),
        label(fill: on-band-2, size: 25pt)[Transactions on Machine Learning Research · 09/2025])
      v(6mm)
      text(font: sans-sb, size: 70pt, fill: on-band, tracking: -0.015em)[
        Multiple Noises in Diffusion Model for Semi-Supervised Multi-Domain Translation]
      v(6mm)
      text(size: 38pt, fill: on-band)[
        Tsiry Mayet#super[1] #h(8mm) Simon Bernard#super[2] #h(8mm)
        Romain Hérault#super[3] #h(8mm) Clément Chatelain#super[1]]
      v(3mm)
      text(size: 24pt, fill: on-band-2)[
        #super[1]INSA Rouen Normandie, LITIS UR 4108 #h(5mm)
        #super[2]Université Rouen Normandie, LITIS UR 4108 #h(5mm)
        #super[3]Université Caen Normandie, ENSICAEN, CNRS, GREYC UMR 6072]
    },
    hero,
  )
})

// TL;DR strip
#block(width: 100%, fill: cyan-50, inset: (x: mx, y: 6mm), {
  set text(size: 29pt, fill: ink)
  grid(columns: (auto, 1fr), column-gutter: 8mm, align: horizon,
    label(fill: t-ours, size: 22pt)[tl;dr],
    [Give #sb[every domain its own diffusion time]: a missing view is a view at $t = T$, a condition
      a view at $t = 0$. #sb[One diffusion model] then learns #sb[every translation], #sb[from incomplete data].])
})

// =============================================================================
// body — four columns
// =============================================================================
#let colA = {
  section[01][Translate between any domains]
  [
    $L$ domains $cal(D) = {D_1, ..., D_L}$, here #md[face], #md[sketch] and #md[mask].
    We want #sb[one model] for every translation $S → cal(D) without S$ ($2^L$ configurations),
    trained on data points that #sb[miss some views].
  ]
  v(8mm)
  layout(sz => fig-task(sz.width))
  v(12mm)

  section[02][Noisy conditions drift]
  [
    Joint diffusion models with one shared time $t$ (e.g. #MSDM) must noise the condition to the
    target's level. Near $t = T$ the condition is erased: the model predicts an average face,
    then #sb[switches identity] as the condition re-appears. #sb[Ours], #box[Multi-Domain] Diffusion
    (#MDD), gives each domain its own time and keeps the condition clean.
  ]
  v(8mm)
  layout(sz => fig-problem(sz.width))
  v(7mm)
}

#let colB = {
  section[03][Multi-Domain Diffusion (MDD): one noise level per domain]
  callout[
    Replace the scalar time by a #sb[vector] $cal(T) = (t^((1)), ..., t^((L)))$, one per view: \
    #h(1fr) $t^((i)) ~ cal(U)({1..T})$ if view $i$ is available, #h(3mm)
    $t^((i)) = T$ if it is missing #h(1fr) \
    and noise each view independently:
    $ x_cal(T) = sqrt(macron(alpha)_cal(T)) dot.o x_0 + sqrt(1 - macron(alpha)_cal(T)) dot.o epsilon $
    #v(-2mm)
    #label(fill: t-ours)[missing views are replaced with pure noise]
  ]
  v(6mm)
  panel({
    label(fill: ink, size: 21pt)[training · the sketch is missing]
    v(5mm)
    layout(sz => fig-train(sz.width))
    v(5mm)
    // the key idea of the design: a solid teal band, larger type
    // (A random subset of views is also set clean ($t = 0$) so that conditions are seen as they are at inference.)
    block(width: 100%, fill: band, radius: 3mm, inset: (x: 8mm, y: 7mm), {
      set par(leading: 0.5em)
      text(font: sans-sb, size: 38pt, fill: on-band)[Independent times turn denoising into translation]
      v(2mm)
      text(size: fs-body + 2pt, fill: on-band-2)[rebuilding noisier views from cleaner ones
        #text(font: sans-sb, fill: on-band)[learns the joint distribution]]
    })
  })
  v(6mm)
  panel({
    label(fill: ink, size: 21pt)[generation · face from (sketch + mask)]
    v(5mm)
    layout(sz => fig-gen(sz.width))
    v(5mm)
    text(size: fs-small, fill: tx-2)[
      $cal(T) = t dot.o (1 - m) + phi(t) dot.o m$: only the target is denoised, conditions stay clean
      ($phi(t) = 0$) and #sb[guide sampling from the first step].
    ]
  })
}

#let colC = {
  section[04][BL3NDT: semantic inversion]
  text(size: fs-small, fill: tx-2)[
    #ico-cube → (#ico-pyramid, #ico-sphere); position, camera and colour are #sb[swapped] across shapes.
  ]
  v(3mm)
  align(center, layout(sz => fig-bl3ndt-data(calc.min((sz.width - 12mm) / 6, 33mm))))
  v(4mm)
  label(fill: ink)[Training data · x-axis of the plot]
  v(2.5mm)
  text(size: fs-small, fill: tx-2, {
    // hanging indent keeps the term on the same baseline as its (icon-tall) first line
    let item(term, body) = context {
      let w = measure(sb[bridge]).width + 3mm
      par(hanging-indent: w, box(width: w, sb(term)) + body)
    }
    item[$N$%][of the training triplets are complete, the others miss one shape.]
    v(1.5mm)
    item[bridge][only (#ico-cube #ico-pyramid) and (#ico-pyramid #ico-sphere) pairs: #ico-cube → #ico-sphere must go through #ico-pyramid.]
  })
  v(2.5mm)
  text(size: fs-small, fill: tx-2)[With no complete triplet ($N = 0$%), #sb[only MDD still learns the task].]
  v(4mm)
  legend-methods()
  v(2mm)
  text(size: fs-label, fill: tx-3)[dashed: original, trained on complete points only · solid: [N], missing views as noise]
  v(3mm)
  layout(sz => fig-bl3ndt(sz.width, 76mm))
  v(5mm)

  section[05][BraTS 2020: missing MRI]
  text(size: fs-small, fill: tx-2)[
    FLAIR, T1, T1ce, T2 + tumour mask. At #sb[P50] each view is kept with prob. 0.5: only 3 %
    of patients have complete data. #sb[One MDD] regenerates every modality.
  ]
  v(6mm)
  label(fill: ink)[T1 from all other modalities]
  v(3mm)
  layout(sz => fig-brats-t1(sz.width))
  v(8mm)
  label(fill: ink)[PSNR ↑ of every modality at P50]
  v(2mm)
  legend-methods(size: fs-label)
  layout(sz => fig-p50(sz.width, 72mm))
}

#let colD = {
  section[06][Fewer inputs, still stable]
  text(size: fs-small, fill: tx-2)[
    BraTS, P50: input modalities are dropped from the conditioning one by one (mask, T1ce, T2, until only FLAIR is given)
    and T1 is regenerated. #MDD stays the most accurate at every step, even with FLAIR alone.
  ]
  v(4mm)
  legend-methods(full: false)
  v(3mm)
  grid(columns: (1.05fr, 1fr), column-gutter: 6mm, align: top,
    layout(sz => fig-inputs(sz.width, 80mm)),
    layout(sz => fig-brats-rm(sz.width)))
  v(11mm)

  section[07][CelebAMask-HQ: faces]
  text(size: fs-small, fill: tx-2)[
    (sketch, mask) → face with #sb[no complete data point] ($N = 0$%): every training point misses one view.
  ]
  v(5mm)
  layout(sz => fig-celeba(sz.width))
  v(6mm)
  {
    set text(size: fs-small)
    let r(name, v, bold: false) = {
      let f(x) = if bold { best(fmt(x)) } else { fmt(x) }
      (name, ..v.map(f))
    }
    table(columns: (1fr, auto, auto, auto, auto), stroke: none, align: (left, right, right, right, right),
      inset: (x: 3mm, y: 2mm),
      table.hline(stroke: 1.2pt + ink),
      [], table.cell(colspan: 2, align: center, label[LPIPS ↓]), table.cell(colspan: 2, align: center, label[SSIM ↑]),
      [], label[N = 100%], label[N = 0%], label[N = 100%], label[N = 0%],
      table.hline(stroke: 0.8pt + ui-3),
      ..r([MSDM[N]], cel-face.msdm-n), ..r([UMM[N]], cel-face.umm-n),
      table.hline(stroke: 0.8pt + ui-3),
      ..r(MDD, cel-face.mdd, bold: true),
      table.hline(stroke: 1.2pt + ink),
    )
  }
  v(9mm)

  block(width: 100%, fill: band, radius: 3mm, inset: (x: 9mm, y: 6mm), {
    set text(fill: on-band, size: 25pt)
    label(fill: on-band-2, size: 21pt)[take-home]
    v(6mm)
    let item(n, body) = grid(columns: (9mm, 1fr), column-gutter: 3mm,
      text(font: mono, fill: on-band-2)[#n], body)
    stack(spacing: 10mm,
      item("1", [#sb[Missing = noise at $t = T$]: semi-supervised training needs no extra machinery.]),
      item("2", [#sb[Clean conditions] guide sampling from the first step: no mode switching.]),
      item("3", [#sb[One network] for every direction, and the gap grows as supervision drops.]),
    )
  })
}

#block(width: 100%, inset: (x: mx, top: 10mm), {
  grid(columns: (0.98fr, 1.18fr, 1fr, 1fr), column-gutter: 20mm, colA, colB, colC, colD)
})

// =============================================================================
// footer
// =============================================================================
#place(bottom + left, block(width: 100%, inset: (x: mx, bottom: 8mm), {
  line(length: 100%, stroke: 1.2pt + ink)
  v(5mm)
  let qr(url, name) = stack(spacing: 2mm,
    tiaoma.qrcode(url, width: 22mm, options: (fg-color: ink, bg-color: paper)),
    align(center, label(name)))
  grid(columns: (auto, 1fr, auto), column-gutter: 16mm, align: horizon,
    grid(columns: 3, column-gutter: 12mm, align: horizon,
      image("assets/logos/litis.png", height: 18mm), image("assets/logos/anr.png", height: 13mm),
      image("assets/logos/insa.png", height: 15mm)),
    text(size: fs-label, fill: tx-3)[
      #sb[MSDM]: Mariani et al., Multi-Source Diffusion Models for Simultaneous Music Generation and Separation, ICLR 2024. #h(3mm)
      #sb[UMM-CSGM]: Meng et al., A Novel Unified Conditional Score-based Generative Framework for Multi-modal Medical Image Completion, 2022. #h(3mm)
      [N]: our adaptation that replaces missing views by noise. \
      Code and data: #text(font: mono)[github.com/MaugrimEP/multi-domain-diffusion]
    ],
    grid(columns: 2, column-gutter: 8mm, qr(paper-url, "paper"), qr(code-url, "code")),
  )
}))
