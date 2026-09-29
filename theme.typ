// =============================================================================
// MDD poster — design system
//
// Palette: Flexoki by Steph Ango (https://stephango.com/flexoki), an "inky"
// palette modelled on flexographic printing, built in Oklab. Warm paper, ink
// black text, saturated accents that survive being printed.
//
// Rules of the poster (used by every figure, keep them consistent):
//   R1  Colour = identity, never decoration.
//         teal   -> MDD (ours)
//         orange -> noisy-condition paradigm (MSDM family)
//         purple -> clean-condition paradigm with a binary code (UMM family)
//       Text never wears a series colour in charts; marks carry it.
//   R2  A view's noise level is always drawn the same way: a gauge under the
//       tile, filled in proportion to t/T (neutral ink, it is a quantity).
//   R3  View roles are drawn by their frame:
//         given / clean view  -> thin ink frame
//         view MDD generates  -> thick teal frame
//         view MSDM generates -> thick orange frame
//         missing view        -> dashed grey frame
//   R4  Figure labels are small caps mono (`label`), body text is sans.
//   R5  Sections are numbered 01..0n, one thin rule, no boxes around panels:
//       whitespace separates, tinted callouts only for the one key message;
//       the exceptions are the light `panel` boxes around the method's training /
//       generation panels and the MDD group of section 02.
// =============================================================================

// -- Flexoki tokens ------------------------------------------------------------
#let paper = rgb("#FFFCF0")
#let bg-2 = rgb("#F2F0E5")   // base-50
#let ui = rgb("#E6E4D9")     // base-100
#let ui-2 = rgb("#DAD8CE")   // base-150
#let ui-3 = rgb("#CECDC3")   // base-200
#let tx-4 = rgb("#9F9D96")   // base-400
#let tx-3 = rgb("#6F6E69")   // base-600 (muted text)
#let tx-2 = rgb("#403E3C")   // base-800 (secondary text)
#let ink = rgb("#282726")    // base-900 (text; no pure black anywhere)
#let ink-2 = rgb("#1C1B1A")  // base-950

#let cyan-50 = rgb("#DDF1E4")
#let cyan-100 = rgb("#BFE8D9")
#let cyan-300 = rgb("#5ABDAC")
#let cyan-600 = rgb("#24837B")
#let cyan-800 = rgb("#164F4A")
#let orange-50 = rgb("#FFE7CE")
#let orange-100 = rgb("#FED3AF")
#let orange-300 = rgb("#EC8B49")
#let orange-600 = rgb("#BC5215")
#let purple-50 = rgb("#F0EAEC")
#let purple-600 = rgb("#5E409D")
#let yellow-100 = rgb("#F6E2A0")
#let red-600 = rgb("#AF3029")
#let green-600 = rgb("#66800B")

// -- semantic roles (R1) ---------------------------------------------------------
// chart marks: validated as a categorical set on `paper` (all pairs, CVD and
// normal vision; dataviz validate_palette.js). The Flexoki cyan-600 was
// re-stepped to #00897B because it sits below the 0.1 chroma floor.
#let c-ours = rgb("#00897B")
#let c-noisy = rgb("#DA702C") // Flexoki orange-400
#let c-bin = rgb("#735EB5")   // Flexoki purple-500
// text / UI versions
#let t-ours = cyan-600
#let t-noisy = orange-600
// dark surfaces (header band, take-home box): deep teal, no black blocks
#let band = cyan-800
#let on-band = paper      // main text on `band`
#let on-band-2 = cyan-100 // labels, captions and secondary text on `band`
#let band-track = cyan-600 // gauge track on `band`

// -- type -----------------------------------------------------------------------
#let sans = "IBM Plex Sans"
#let sans-md = "IBM Plex Sans Medm"
#let sans-sb = "IBM Plex Sans SmBld"
#let mono = "IBM Plex Mono"
#let mono-sb = "IBM Plex Mono SmBld"

#let fs-body = 26pt
#let fs-small = 22pt
#let fs-label = 17pt
#let fs-h = 42pt

#let sb(body) = text(font: sans-sb, body)
#let md(body) = text(font: sans-md, body)

// small caps mono label (R4)
#let label(body, fill: tx-3, size: fs-label) = text(font: mono-sb, size: size,
  fill: fill, tracking: 0.08em, upper(body))

// model names, typeset once so they are spelled the same everywhere
#let MDD = text(font: sans-sb, fill: t-ours)[MDD]
#let MSDM = [MSDM]
#let MSDMn = [MSDM[N]]
#let UMM = [UMM-CSGM]
#let UMMn = [UMM[N]]

// -- sections (R5) ---------------------------------------------------------------
#let section(num, title, sub: none) = block(width: 100%, above: 0pt, below: 8mm, {
  // inline number so it sits on the first line; a wrapped title hangs under the title
  let n = text(font: mono, size: 28pt, fill: t-ours, baseline: -2pt)[#num]
  context par(hanging-indent: measure(n).width + 5mm, {
    n
    h(5mm)
    text(font: sans-sb, size: fs-h, fill: ink, tracking: -0.01em, title)
  })
  v(2.5mm, weak: false)
  line(length: 100%, stroke: 1.6pt + ui-3)
  if sub != none {
    v(3mm)
    text(size: fs-small, fill: tx-3, sub)
  }
})

// -- callouts ---------------------------------------------------------------------
#let callout(body, tint: cyan-50, bar: t-ours, inset: (x: 8mm, y: 6mm)) = block(
  width: 100%, fill: tint, radius: (right: 3mm), inset: inset,
  stroke: (left: 2.4mm + bar), body)

// light box grouping one method panel (its title, figure and caption)
#let panel(body) = block(width: 100%, fill: color.mix((paper, 55%), (bg-2, 45%)),
  stroke: 1pt + ui-2, radius: 3mm, inset: (x: 6mm, y: 5mm), body)

// -- view tiles (R2, R3) -------------------------------------------------------------
#let frame-of(role) = (
  given: 1.2pt + tx-3,
  ours: 3.4pt + c-ours,
  noisy: 3.4pt + c-noisy,
  noisy-in: 2pt + c-noisy.lighten(20%),
  missing: (paint: tx-4, thickness: 1.6pt, dash: (6pt, 4pt)),
  plain: none,
).at(role)

// image tile; `role` picks the frame
#let tile(path, s, role: "given", radius: 1.2mm) = box(width: s, height: s,
  radius: radius, clip: true, stroke: frame-of(role),
  image(path, width: s, height: s, fit: "cover"))

// empty slot for a missing view
#let hole(s, body: none) = box(width: s, height: s, radius: 1.2mm,
  stroke: frame-of("missing"), fill: bg-2,
  align(center + horizon, if body == none {
    text(font: mono, size: 0.3 * s, fill: tx-4)[?]
  } else { body }))

// noise gauge: t in [0, T]
#let gauge(t, w, T: 1000, h: 2.6mm, fill: tx-2, track: ui) = {
  let f = calc.clamp(t / T, 0, 1)
  box(width: w, height: h, radius: h / 2, fill: track, clip: true,
    if f > 0 { place(left, box(width: w * f, height: h, radius: h / 2, fill: fill)) })
}

// tile with its gauge and a caption such as "t = 200"
#let view(path, s, t: none, role: "given", cap: auto, T: 1000, missing: false) = {
  let c = if cap == auto {
    if t == none { none } else if t >= T { [t = T] } else { [t = #t] }
  } else { cap }
  box(width: s, stack(dir: ttb, spacing: 1.8mm,
    if missing and path == none { hole(s) } else { tile(path, s, role: role) },
    if t != none { gauge(t, s, T: T) },
    if c != none { align(center, text(font: mono, size: fs-label, fill: tx-2, c)) },
  ))
}

// small arrow glyph for diagrams
#let arrow(size: 30pt, fill: tx-3) = text(size: size, fill: fill, font: sans)[→]

// -- tables ----------------------------------------------------------------------------
#let best(body) = text(font: sans-sb, body)

// fixed number of decimals (calc.round drops trailing zeros)
#let fmt(x, d: 4) = {
  let s = str(calc.round(x, digits: d))
  let p = s.split(".")
  let f = if p.len() > 1 { p.at(1) } else { "" }
  p.at(0) + "." + f + "0" * (d - f.len())
}

// -- charts (native, no plotting package) ------------------------------------------------------
// line/dot chart. Coordinates are data space; mapped into a plot box of
// size (w, h) that excludes the axis bands. Marks follow the dataviz specs:
// 2px-equivalent lines, >= 8px markers with a surface ring, hairline solid grid.
#let _lw = 3.2pt  // line width on A0
#let _mr = 2.3mm  // marker radius

#let marker(cx, cy, color, hollow: false, r: _mr) = place(top + left,
  dx: cx - r, dy: cy - r,
  circle(radius: r, fill: if hollow { paper } else { color },
    stroke: if hollow { 2.6pt + color } else { 2pt + paper }))

#let plot(
  w: 150mm, h: 90mm,
  x-range: (0, 1), y-range: (0, 1),
  x-ticks: (), y-ticks: (),  // ((value, label), ...)
  x-title: none, y-title: none,
  series: (),                // (color, pts: ((x, y), ...), dash, hollow)
  overlay: none,             // (fx, fy) => content placed in plot space
  pad-l: 20mm, pad-b: 16mm, pad-t: 6mm, pad-r: 4mm,
) = {
  let pw = w - pad-l - pad-r
  let ph = h - pad-t - pad-b
  let fx(x) = pad-l + (x - x-range.at(0)) / (x-range.at(1) - x-range.at(0)) * pw
  let fy(y) = pad-t + ph - (y - y-range.at(0)) / (y-range.at(1) - y-range.at(0)) * ph
  box(width: w, height: h, {
    set text(font: mono, size: fs-label, fill: tx-3)
    // grid + y ticks
    for (v, l) in y-ticks {
      place(top + left, dx: pad-l, dy: fy(v), line(length: pw, stroke: 0.8pt + ui-2))
      place(top + left, dx: 0mm, dy: fy(v) - 3mm, box(width: pad-l - 3mm, height: 6mm,
        align(right + horizon, l)))
    }
    // baseline
    place(top + left, dx: pad-l, dy: pad-t + ph, line(length: pw, stroke: 1.2pt + tx-3))
    for (v, l) in x-ticks {
      place(top + left, dx: fx(v), dy: pad-t + ph, line(angle: 90deg, length: 2mm, stroke: 1.2pt + tx-3))
      place(top + left, dx: fx(v) - 15mm, dy: pad-t + ph + 3mm, box(width: 30mm, align(center, l)))
    }
    if x-title != none {
      place(top + left, dx: pad-l, dy: h - 6.5mm, box(width: pw, align(center, x-title)))
    }
    if y-title != none {
      place(top + left, dx: 0mm, dy: 0mm, box(height: 5mm, y-title))
    }
    // series: lines first, then markers on top
    for s in series {
      let pts = s.pts.map(((x, y)) => (fx(x), fy(y)))
      if pts.len() > 1 and s.at("line", default: true) {
        place(top + left, curve(
          stroke: (paint: s.color, thickness: _lw, cap: "round", join: "round",
            dash: s.at("dash", default: none)),
          curve.move(pts.at(0)), ..pts.slice(1).map(p => curve.line(p))))
      }
    }
    for s in series {
      for (x, y) in s.pts.map(((x, y)) => (fx(x), fy(y))) {
        marker(x, y, s.color, hollow: s.at("hollow", default: false))
      }
    }
    if overlay != none { overlay(fx, fy) }
  })
}

// legend key: a short line + marker, then the (ink) label
#let key(color, body, hollow: false, dash: none, size: fs-small) = box(baseline: -1.2mm, {
  box(width: 13mm, height: 5mm, {
    place(left + horizon, line(length: 13mm, stroke: (paint: color, thickness: _lw, dash: dash)))
    place(top + left, dx: 6.5mm - _mr, dy: 2.5mm - _mr,
      circle(radius: _mr, fill: if hollow { paper } else { color },
        stroke: if hollow { 2.6pt + color } else { 2pt + paper }))
  })
  h(2.5mm)
  text(size: size, fill: tx-2, body)
})

// check / cross glyphs (Plex has none)
#let yes = text(font: "DejaVu Sans", fill: ink)[✓]
#let no = text(font: "DejaVu Sans", fill: tx-3)[✗]
