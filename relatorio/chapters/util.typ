#import "../template/lib.typ": *
// Tabela simples: cabeçalho a negrito, texto pequeno, alinhamento à esquerda.
#let tbl(widths, head, ..cells) = {
  set text(size: 8pt, hyphenate: true)
  set par(justify: false, first-line-indent: 0em)
  table(
    columns: widths,
    align: left + horizon,
    inset: 4pt,
    stroke: 0.5pt,
    fill: (x, y) => if y == 0 { luma(225) },
    table.header(..head.map(h => strong(h))),
    ..cells,
  )
}
#let todo(body) = highlight(fill: rgb("#fff3a0"), body)
