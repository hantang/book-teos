#import "config.typ": extra-font, para-indent
#let set_font() = {
  set text(
    font: extra-font,
    size: 10pt,
    fill: gray.darken(60%),
  )
}

// ==========================================
// 1. Quote Style (Internal)
// ==========================================

#let quote-style(body, inset: 0.5em, term: false, extra: false) = {
  set par(
    spacing: 0.5em,
    leading: 0.3em,
  )
  set_font()

  pad(left: inset, right: inset)[
    #if term {
      h(para-indent)
    }
    #body
    #if extra {
      parbreak()
    }
  ]
}

// ==========================================
// 2. Quotation
// ==========================================

#let quotation(
  body,
  inset: 0.5em,
  above: 0.5em,
  below: 0.5em,
  term: false,
) = {
  linebreak()
  box(
    inset: inset,
    // fill: rgb("#ff000022"),
    // stroke: (paint: red, thickness: 0.5pt),
    // radius: 2pt,
    block(
      width: 100%,
      above: above,
      below: below,
      breakable: false,
      // fill: rgb("#00ff0022"),
      // stroke: (paint: green, thickness: 0.5pt),
    )[
      #quote-style(body, inset: inset, term: term, extra: true)
    ],
  )
}

// ==========================================
// 3. Two-Column Comparison
// ==========================================

#let compares(
  left: (),
  right: (),
  header: ([], []),
  show-header: true,
  gutter: 12pt,
  row-gutter: 8pt,
  inset: 0.5em,
  term: false,
) = {
  assert(
    type(left) == array and type(right) == array,
    message: "left and right must be arrays.",
  )
  assert(
    left.len() == right.len(),
    message: "The number of rows does not match!",
  )

  let make-cell(body, indent: true) = {
    box(
      // fill: rgb("#ff000033"),
      quote-style(
        body,
        inset: inset,
        extra: indent,
        term: term,
      ),
    )
  }

  let cells = left
    .zip(right)
    .map(pair => (
      make-cell(pair.at(0)),
      make-cell(pair.at(1)),
    ))
    .flatten()

  if show-header {
    cells = (
      align(center)[#make-cell(strong(header.at(0)), indent: false)],
      align(center)[#make-cell(strong(header.at(1)), indent: false)],
      ..cells,
    )
  }

  linebreak()
  box(
    // fill: rgb("#00ff0022"),
    grid(
      columns: (1fr, 1fr),
      column-gutter: gutter,
      row-gutter: row-gutter,
      ..cells,
    ),
  )
}

#let vocabulary(
  body,
  cols: 3,
  gutter: 1.5em,
  row-gutter: 0.4em,
  inset: 2.5em,
  stroke: none,
) = {
  let is-blank(c) = {
    if c == [ ] or c.func() == [ ].func() {
      true
    } else if c.func() == parbreak {
      true
    } else if c.func() == text {
      c.text.trim() == ""
    } else if c.func() == sequence {
      c.children.all(is-blank)
    } else {
      false
    }
  }
  let words = body.children.filter(c => not is-blank(c))
  let rows = calc.ceil(words.len() / cols)
  set_font()
  linebreak()
  pad(left: inset, right: inset)[#table(
    columns: (1fr,) * cols,
    inset: 0pt,
    stroke: stroke,
    column-gutter: gutter,
    row-gutter: row-gutter,

    ..range(rows)
      .map(i => range(cols).map(j => {
        let index = j * rows + i

        if index < words.len() {
          words.at(index)
        } else {
          []
        }
      }))
      .flatten(),
  )]
}

#let small-upper(txt, size: 0.85em) = text(size: size, upper(txt))

#let poem(body, par-spacing: 2em) = {
  let count = state("poem-line", 0)

  align(center)[
    #block(width: auto)[
      #set align(left)
      #set par(
        justify: false,
        spacing: par-spacing,
        first-line-indent: 0pt,
      )

      #show par: it => {
        count.update(0)
        it
      }

      #show linebreak: it => {
        count.update(n => n + 1)
        context {
          it
          if calc.rem(count.get(), 2) == 1 {
            h(para-indent)
          }
        }
      }

      #quote-style(body, inset: 0pt)
    ]
  ]
}

#import "@preview/in-dexter:0.7.2": index, indextype
#let index-start = index.with(index-type: indextype.Start)
#let index-end = index.with(index-type: indextype.End)
