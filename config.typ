#let body-font = "EB Garamond"
#let extra-font = "Libre Baskerville"

#let config(body) = {
  // ==========================================
  // Page Layout
  // ==========================================
  let paper = sys.inputs.at("paper", default: "a5")
  set page(
    paper: paper,
    // margin: (
    //   top: 20mm,
    //   bottom: 20mm,
    //   left: 20mm,
    //   right: 20mm,
    // ),

    numbering: "1",
  )

  // ==========================================
  // Language and Typography
  // ==========================================

  set text(
    lang: "en",
    region: "US",
    font: body-font,
    size: 12pt,
    hyphenate: true,
  )
  show raw: set text(font: extra-font)

  // ==========================================
  // Paragraph Formatting
  // ==========================================

  set par(
    // justify: true,
    linebreaks: "optimized",
    first-line-indent: (
      amount: 1.2em,
      all: true,
    ),

    leading: 0.55em,
    spacing: 0.65em,
    justification-limits: (
      spacing: (
        min: 80%,
        max: 120%,
      ),
      tracking: (
        min: 0pt,
        max: 0pt,
      ),
    ),
  )
  // ==========================================
  // Hyperlinks
  // ==========================================

  show link: set text(
    fill: rgb("#1769B0"),
  )

  show link: underline

  show heading.where(level: 1): it => {
    set text(
      size: 24pt,
    )
    set align(center)
    set block(
      above: 1.2em,
      below: 1.5em,
    )
    pagebreak(weak: true)
    it
  }

  set terms(
    indent: 1.2em,
    tight: false,
    // spacing: 1.5em,
    separator: h(1em),
  )

  body
}

#let cover(body) = {
  set page(numbering: "1", footer: none)
  align(center)[
    #v(3cm)

    #set text(size: 32pt, weight: "bold")
    #title()

    #v(0.5cm)
    #set text(size: 16pt, style: "italic")
    #context document.description

    #v(2cm)
    #set text(size: 14pt)
    #context document.author.join(" & ")

    #v(1em)
    #set text(size: 12pt)
    #datetime.today().display("[year]-[month]-[day]")
  ]

  pagebreak(weak: true)
  body
}

#let toc(
  title: [Contents],
  depth: 2,
  numbering: "I",
  body,
) = {
  pagebreak(weak: true)
  counter(page).update(1)

  set page(numbering: numbering, number-align: right + top)

  outline(
    title: title,
    depth: depth,
  )

  pagebreak(weak: true)
  body
}

#let chapters(body) = {
  show heading.where(level: 1): set heading(numbering: "I")

  show heading.where(level: 2): set text(
    style: "italic",
  )

  // Reset page numbering
  counter(page).update(1)
  set page(
    numbering: "1",

    header: context {
      let physical = here().page()
      let current = counter(page).get().first()
      let chapters = query(
        heading.where(
          level: 1,
          numbering: "I",
        ),
      )

      let is-opening = chapters.any(
        chapter => counter(page).at(chapter.location()).first() == current,
      )

      let previous = query(
        heading
          .where(
            level: 1,
            numbering: "I",
          )
          .before(here()),
      )

      if not is-opening and previous.len() > 0 {
        let chapter = upper(previous.last().body)

        set text(
          font: extra-font,
          // size: 9pt,
        )

        if calc.odd(physical) {
          align(right)[#chapter]
        } else {
          align(left)[#chapter]
        }
      }
    },

    // One page number only, centered at the bottom
    footer: context [
      #set text(
        font: extra-font,
        // size: 9pt,
      )
      #align(center)[
        #counter(page).display("1")
      ]
    ],
  )

  body
}

#let blank(
  words: [The End],
  body,
) = {
  pagebreak(weak: true)
  page(
    header: none,
    footer: none,
    numbering: none,
  )[
    #v(1fr)
    #align(center)[#words]
    #v(1fr)
  ]
  body
}

#let pagination(
  breaks: 0,
  reset: false,
  numbering: "1",
  body,
) = {
  for _ in range(breaks) {
    // pagebreak()
    pagebreak(weak: true)
    page(
      header: none,
      footer: none,
      numbering: none,
    )[]
  }

  if reset {
    counter(page).update(1)
  }

  set page(
    numbering: numbering,
    number-align: right + top,
  )

  body
}
