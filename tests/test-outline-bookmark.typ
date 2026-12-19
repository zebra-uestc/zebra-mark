// Verify outline deduplication, transform-style `#show outline.entry`, running header
// replay suppression, PDF bookmark cleanliness, nested `zebra-suppress`, `#outline()` +
// nested-mark convergence, `strip-mark-labels` with live spans / `footnote` / `grid` /
// `quote` / `enum.item` / `terms.item`, and summary preview sanitization (labels,
// headings, figures, footnotes, citations including `chicago-notes`, equations,
// outlines, and bibliographies).
#import "../lib.typ": *

#let mode = sys.inputs.at("mode", default: "draft")
#let bib-style = sys.inputs.at("bib-style", default: "ieee")

#set page(
  paper: "a4",
  margin: 2.5cm,
  header: context {
    let hs = query(selector(heading).before(here()))
    if hs.len() > 0 {
      zebra-suppress(text(size: 8.5pt, fill: luma(120))[#hs.last().body])
    }
  },
)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)")
#show: zebra-init.with(mode: mode)
#show outline.entry.where(level: 1): strong

#let _bib-data = bytes("@article{k84, author = {Donald Knuth}, title = {Literate Programming}, journal = {CJ}, year = {1984}}")

#outline()

#heading[Plain Heading #todo[should not appear in outline or bookmark]<h-todo>]
= #comment(on: [Anchored Heading])[rename me]
= #add[Added Heading]
= #replace[Old Heading][New Heading]
= #hl[Highlighted Heading]
#heading[Intro #add[added] #hl[highlighted] #todo[fix]<h-t>]
#heading[With Extras#footnote[fn #todo[fn task]<h-fn>] #grid(columns: 1, [#note[grid note]<h-grid>])]
#heading[With Containers #quote[quoted #todo[q task]<h-q>] #quote(block: true, attribution: [Attr #note[attr note]<h-qa>])[blk] #enum[item #todo[e task]<h-e>] #terms(terms.item([term #todo[t task]<h-tm1>], [desc #note[d task]<h-tm2>]))]

#pagebreak()

= #add[Added with #todo[inner]<h-in-add>]

Body text with a note #note[body note referencing @h-todo, @h-fn, @h-grid, @h-q, @h-qa, @h-e, @h-tm1, @h-tm2 with footnote#footnote[Footnote inside note] and citations @k84 and #cite(<k84>)] and citation @k84.
Nested body marks alongside outline: #comment(on: [#add[foo] bar])[baz].

#add[
  == Added Subsection #note[nested heading note]

  Added equation referenced below:
  $ y = k x + b $ <eq-added>

  #figure(rect(width: 2.4cm, height: 0.8cm), caption: [Added diagram]) <fig-added>
  #outline()
  #bibliography(_bib-data, title: none, style: bib-style)
]

See @eq-added and @fig-added.

// Nested suppression must not leak marks on inner block exit.
#zebra-suppress[
  Outer suppressed text
  #zebra-suppress[Inner suppressed text]
  #todo[must never register]
]

#context {
  let marks = query(<zebra-mark>)
  assert.eq(marks.len(), 22, message: "expected 22 marks (no outline/header/summary/suppress leaks), got " + str(marks.len()))
  assert.eq(query(<h-todo>).len(), 1, message: "outline/summary replay must not duplicate labels inside headings")
  assert.ne(query(<h-todo>).first().func(), heading, message: "<h-todo> must attach directly to #todo inside heading")
  assert.eq(query(<h-t>).len(), 1, message: "outline/header replay must not duplicate <h-t>")
  assert.eq(query(<h-fn>).len(), 1, message: "outline/header replay must not duplicate <h-fn> inside heading footnote")
  assert.eq(query(<h-grid>).len(), 1, message: "outline/header replay must not duplicate <h-grid> inside heading grid")
  assert.eq(query(<h-q>).len(), 1, message: "outline/header replay must not duplicate <h-q> inside heading quote")
  assert.eq(query(<h-qa>).len(), 1, message: "outline/header replay must not duplicate <h-qa> inside heading quote attribution")
  assert.eq(query(<h-e>).len(), 1, message: "outline/header replay must not duplicate <h-e> inside heading enum.item")
  assert.eq(query(<h-tm1>).len(), 1, message: "outline/header replay must not duplicate <h-tm1> inside heading terms.item term")
  assert.eq(query(<h-tm2>).len(), 1, message: "outline/header replay must not duplicate <h-tm2> inside heading terms.item description")
  assert.eq(query(<h-in-add>).len(), 1, message: "outline/summary replay must not duplicate <h-in-add>")
  assert.eq(query(heading.where(outlined: true)).len(), 10, message: "summary replay must not duplicate outlined headings")
  assert.eq(query(figure).len(), 1, message: "summary replay must not duplicate figures")
  assert.eq(query(outline).len(), 2, message: "summary replay must not duplicate outlines")
  assert.eq(query(bibliography).len(), 1, message: "summary replay must not duplicate bibliographies")
  let base-fn = if mode == "draft" { 2 } else { 1 }
  let cite-fn = if bib-style == "chicago-notes" { if mode == "draft" { 3 } else { 1 } } else { 0 }
  assert.eq(query(footnote).len(), base-fn + cite-fn, message: "summary/outline replay must not duplicate footnotes or chicago-notes citations")
  assert.eq(query(<eq-added>).len(), 1, message: "summary replay must not duplicate labels")
}
