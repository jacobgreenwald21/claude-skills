// md2pdf house style. Pandoc's typst writer imports `conf` from this file.

#let ink = rgb("#1f2328")
#let muted = rgb("#6a737d")
#let rule = rgb("#d0d7de")
#let codebg = rgb("#f6f8fa")
#let accent = rgb("#0b5cad")

#let to-string(c) = {
  if c == none { "" }
  else if type(c) == str { c }
  else if c.has("text") { c.text }
  else if c.has("children") { c.children.map(to-string).join("") }
  else if c.has("body") { to-string(c.body) }
  else if c == [ ] { " " }
  else { "" }
}

// GitHub alerts, emitted by alerts.lua.
#let callout(kind, body) = {
  let colors = (
    note: rgb("#0969da"), tip: rgb("#1a7f37"), important: rgb("#8250df"),
    warning: rgb("#9a6700"), caution: rgb("#cf222e"),
  )
  let c = colors.at(kind, default: muted)
  block(
    width: 100%, inset: (left: 10pt, rest: 7pt), radius: (right: 3pt),
    stroke: (left: 2.5pt + c), fill: c.lighten(93%), breakable: false,
    {
      text(font: "Avenir Next", size: 8.5pt, weight: "bold", fill: c, upper(kind))
      v(0.2em, weak: true)
      body
    },
  )
}

#let conf(
  title: none,
  subtitle: none,
  authors: (),
  date: none,
  toc: false,
  doc,
) = {
  set document(title: to-string(title)) if title != none
  set page(
    paper: "us-letter",
    margin: 1in,
    header: context {
      if title != none and here().page() > 1 {
        set text(8pt, fill: muted, font: "Avenir Next")
        to-string(title)
        v(-6pt)
        line(length: 100%, stroke: 0.4pt + rule)
      }
    },
    footer: context {
      set text(8pt, fill: muted, font: "Avenir Next")
      align(center, counter(page).display("1 / 1", both: true))
    },
  )

  set text(font: ("Charter", "Apple Color Emoji"), size: 10.5pt, fill: ink, lang: "en")
  set par(justify: false, leading: 0.68em, spacing: 1.05em)

  // Headings: sans, never stranded at the bottom of a page.
  show heading: set text(font: "Avenir Next", fill: ink)
  show heading: it => block(above: 1.6em, below: 0.7em, sticky: true, it)
  show heading.where(level: 1): set text(17pt, weight: "bold")
  show heading.where(level: 2): set text(13.5pt, weight: "bold")
  show heading.where(level: 3): set text(11.5pt, weight: "bold")
  show heading.where(level: 4): set text(10.5pt, weight: "bold")
  show heading.where(level: 2): it => {
    it
    v(-0.55em)
    line(length: 100%, stroke: 0.4pt + rule)
    v(0.2em)
  }

  show link: set text(fill: accent)

  // Code
  show raw: set text(font: ("Menlo", "Apple Color Emoji"), size: 8.5pt)
  show raw.where(block: false): box.with(fill: codebg, outset: (x: 1.5pt, y: 2.5pt), radius: 2pt)
  show raw.where(block: true): block.with(
    fill: codebg, inset: 9pt, radius: 3pt, width: 100%, stroke: 0.4pt + rule,
  )

  // Tables: header rule, light row rules, small type, header row repeats across pages.
  set table(
    inset: (x: 6pt, y: 5pt),
    stroke: (x, y) => (
      top: if y == 0 { 0.8pt + ink } else { 0.4pt + rule },
      bottom: 0.8pt + ink,
    ),
  )
  show table: set text(9pt)
  show table: set align(left)
  show table.cell.where(y: 0): set text(weight: "bold", font: "Avenir Next")
  show figure.where(kind: table): set block(breakable: true)

  show quote.where(block: true): it => block(
    inset: (left: 10pt, y: 2pt),
    stroke: (left: 2pt + rule),
    text(fill: muted, it.body),
  )

  set list(indent: 0.6em, body-indent: 0.5em)
  set enum(indent: 0.6em, body-indent: 0.5em)

  // Title block
  if title != none {
    block(below: 1.4em, {
      text(font: "Avenir Next", size: 22pt, weight: "bold", title)
      if subtitle != none {
        linebreak()
        text(font: "Avenir Next", size: 13pt, fill: muted, subtitle)
      }
      let meta = ()
      if authors != none and authors.len() > 0 {
        meta.push(authors.map(a => a.name).join(", "))
      }
      if date != none { meta.push(date) }
      if meta.len() > 0 {
        v(0.3em)
        text(font: "Avenir Next", size: 9.5pt, fill: muted, meta.join("  ·  "))
      }
      v(0.4em)
      line(length: 100%, stroke: 0.8pt + ink)
    })
  }

  if toc {
    show outline.entry.where(level: 1): set text(weight: "bold")
    outline(title: [Contents], depth: 3)
    pagebreak(weak: true)
  }

  doc
}
