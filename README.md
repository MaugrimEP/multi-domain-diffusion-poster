# MDD poster

Poster for *Multiple Noises in Diffusion Model for Semi-Supervised Multi-Domain
Translation* (TMLR 2025). A0 landscape, Typst.

```sh
typst compile --font-path fonts poster.typ
```

- `poster.typ`: layout and text
- `figures.typ`: every figure, built from the paper's raw image tiles
- `theme.typ`: palette, type, tiles, noise gauges and the chart builder; the
  poster's design rules are listed at the top of this file
- `data.typ`: numbers copied from `MDD_paper/tables`
- `fonts/`: IBM Plex Sans and Mono (SIL OFL)

Palette: [Flexoki](https://stephango.com/flexoki) by Steph Ango. The chart
colours (teal, orange, purple) pass a colourblind-safety check on the paper
background.
