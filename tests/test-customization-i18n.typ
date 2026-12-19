// Verify `types:` overrides (`symbol: none`, function symbols including `c => none`,
// `add: (symbol: auto)`, `hl: (fill: ...)` and `hl: (fill: none)`), custom & forced
// `lang:` overrides (including `figure-label`), non-ASCII custom note kinds, host
// `grid`/`block`/`box`/italic isolation, preserved `#text(...)` inside `#add` in `final`,
// `_sanitize-preview` hardening (enum `3.`, `pagebreak`, `place`, `columns`, `smallcaps`,
// `quote(attribution:)`, math, uncaptioned figure), empty arguments (`replace`, `on:`,
// `note:`), `by:`/`tag:` dedup, block `del`/`placeholder` variants, nested change notes,
// and `#zebra-suppress` in a custom running header.
#import "../lib.typ": *

#let mode = sys.inputs.at("mode", default: "draft")
#let lang-mode = sys.inputs.at("lang", default: "custom")
#let doc-lang = sys.inputs.at("doc-lang", default: "en")
#let hl-none = sys.inputs.at("hl-none", default: "false") == "true"

#let lang-opt = if lang-mode == "custom" {
  (
    summary-title: "Editorial Checklist",
    list-title: "Tracked Entries",
    dangling-ref: "[omitted]",
    figure-label: "Fig.",
    kind-labels: (todo: "Task", question: "Ask"),
  )
} else {
  lang-mode
}

#set text(lang: doc-lang)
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
#set grid(stroke: 0.75pt + red, inset: 4pt)
#set table(gutter: 6pt)
#set line(angle: 15deg)
#set curve(fill: rgb("#ec4899"))
#set block(fill: rgb("#fff1f2"), stroke: 0.6pt + purple, inset: 4pt)
#set box(stroke: 0.6pt + orange, inset: 2pt, baseline: 3pt)

#show: zebra-init.with(
  mode: mode,
  lang: lang-opt,
  types: (
    todo: (color: orange.darken(10%), symbol: [!]),
    comment: (symbol: none),
    note: (symbol: c => circle(radius: 2.5pt, fill: c)),
    fixed: (symbol: c => none),
    add: (symbol: auto),
    replace: (color: teal.darken(15%), del-color: maroon),
    hl: if hl-none { (fill: none) } else { (fill: rgb("#fde68a")) },
  ),
)

#let question = zebra-new-note("question", color: purple, symbol: [?])
#let review-zh = zebra-new-note("审阅", color: olive, symbol: auto)

= Custom Styling & Header Replay #todo(by: "alice")[heading task]

Testing custom symbols & dedup: #comment[no margin symbol], #note[circle symbol], #fixed[fn-none symbol], #question[custom type], #review-zh(by: "alice")[Non-ASCII custom kind], and #replace(by: ("alice", "alice"), tag: ("C1", "C1"))[old][new].

Highlights (custom first, default second): #hl(color: rgb("#bbf7d0"), note: [pastel green highlight])[custom fill span] and #hl[default fill span].

Nested change notes: #add(by: "alice", note: [outer note])[outer text #add(by: "bob", note: [inner note])[inner text]].

Preserved inline styling: #add[#text(weight: "bold")[BOLD]], bare highlight #todo[See #highlight[bare highlight] here], and #text(style: "italic")[italic host #note[must stay upright]].

Empty argument hygiene: #replace[][only new], #replace[only old][], #todo(on: [])[empty anchor], #add(note: [])[empty note], #todo(""), #todo(on: "")[empty-str anchor], #add(note: "")[empty-str note], and #placeholder(height: 1cm, "").

Tall display math in summary:
#add(note: [Integral check])[
  $ integral_0^infinity e^(-x^2) dif x = sqrt(pi) / 2 $
]
#replace(note: [Matrix to cases])[
  $ mat(1, 2; 3, 4) $
][
  $ cases(x & "if" x > 0, 0 & "otherwise") $
]
#hl(note: [Sum highlight])[
  $ sum_(i=1)^n frac(1, i^2) = frac(pi^2, 6) $
]

#add[
  #block[== Block Heading <h-blk>]
  #quote(block: true, attribution: [`Attr`<attr-lbl>])[Quoted passage#footnote[Quote footnote]]
  #table(columns: 2, [A], [B#footnote[Table footnote]]) <tbl-in-add>
  `labeled raw` <raw-in-add>
  + Auto first item
  3. Explicit third item
  5. Explicit fifth item
  #smallcaps[SmallCaps #text[labeled]<sc-lbl>]
  #place(top + right)[Placed note]
  #columns(2)[Col A #colbreak() Col B]
  $ x^2 + y^2 = z^2 $ <eq-in-add>
  #figure(rect(width: 1.5cm, height: 0.5cm))
]

#add[Before break #pagebreak() After break]

#del(by: "bob", block: true)[
  Deleted block without trailing note.
]

#del(by: "bob", block: true, note: [Moved to supplement])[
  Deleted block with trailing note.
]

#placeholder(block: true)[Auto-height block placeholder]

#placeholder(width: 60%)[Width-triggered block placeholder]

#placeholder(height: 1.4cm)[Short block placeholder]

#placeholder(height: 0.9cm)[Compact placeholder]

#placeholder(height: 1.2cm)[]

#context {
  let marks = query(<zebra-mark>)
  // Must equal 34 even with running header and summary preview replay.
  assert.eq(marks.len(), 34, message: "expected 34 marks (zero header/summary replay inflation), got " + str(marks.len()))

  let rep = marks.filter(m => m.value.kind == "replace").first().value
  assert.eq(rep.by, ("alice",), message: "duplicate by: entries must be deduplicated")
  assert.eq(rep.tags, ("C1",), message: "duplicate tag: entries must be deduplicated")

  let add-sym = marks.filter(m => m.value.kind == "add").first().value.symbol
  assert.ne(add-sym, auto, message: "types: (add: (symbol: auto)) must keep add's built-in '+' symbol")

  let hl-items = marks.filter(m => m.value.kind == "hl")
  assert.eq(hl-items.len(), 3)
  assert.eq(hl-items.at(0).value.fill, rgb("#bbf7d0"), message: "custom hl fill must be stored in metadata")
  assert.eq(hl-items.at(0).value.color, rgb("#bbf7d0").darken(55%), message: "custom hl accent must be auto-darkened")
  if hl-none {
    assert.eq(hl-items.at(1).value.fill, none, message: "types.hl.fill: none must be stored without panicking")
  } else {
    assert.eq(hl-items.at(1).value.fill, rgb("#fde68a"), message: "types.hl.fill must apply to default hl")
    assert.eq(hl-items.at(1).value.color, rgb("#fde68a").darken(55%), message: "types.hl.fill without color must auto-darken accent")
  }

  let block-items = marks.filter(m => m.value.is-block)
  assert.eq(block-items.len(), 8, message: "expected 8 block marks (2 del + 6 placeholder), got " + str(block-items.len()))

  // Empty `""` strings must match empty `[]` rendering (no stray colons or empty note tails).
  if mode == "draft" {
    let near = (a, b, msg) => assert(calc.abs(a.pt() - b.pt()) < 0.01, message: msg)
    near(measure[#todo("")].width, measure[#todo[]].width, "#todo(\"\") must match #todo[] width (no stray colon)")
    near(measure[#add(note: "")[x]].width, measure[#add[x]].width, "#add(note: \"\") must not emit an empty note tail")
    near(measure[#placeholder(height: 1cm, "")].height, measure[#placeholder(height: 1cm)[]].height, "empty-str placeholder must match []")
  }

  // Preview sanitization must not duplicate headings, footnotes, figures, or labels inside containers.
  assert.eq(query(heading).len(), 2, message: "summary preview must not duplicate headings inside block containers")
  assert.eq(query(footnote).len(), 2, message: "summary preview must not duplicate footnotes inside quote/table containers")
  assert.eq(query(figure).len(), 1, message: "summary preview must not duplicate uncaptioned figures")
  assert.eq(query(<h-blk>).len(), 1, message: "summary preview must not duplicate heading label inside block")
  assert.eq(query(<tbl-in-add>).len(), 1, message: "summary preview must not duplicate table label")
  assert.eq(query(<raw-in-add>).len(), 1, message: "summary preview must not duplicate raw label")
  assert.eq(query(<attr-lbl>).len(), 1, message: "summary preview must not duplicate quote attribution label")
  assert.eq(query(<sc-lbl>).len(), 1, message: "summary preview must not duplicate smallcaps label")
  assert.eq(query(<eq-in-add>).len(), 1, message: "summary preview must not duplicate math label")

  // `#add[#text(weight: "bold")[BOLD]]` must keep bold weight in all modes including `final`.
  let w-add-bold = measure[#add[#text(weight: "bold")[BOLD]]].width
  let w-bold = measure[#text(weight: "bold")[BOLD]].width
  let w-plain = measure[BOLD].width
  assert(
    calc.abs(w-add-bold.pt() - w-bold.pt()) < 0.01,
    message: "add must preserve inner text(weight: \"bold\") in " + mode,
  )
  assert(
    calc.abs(w-bold.pt() - w-plain.pt()) > 0.2,
    message: "sanity check: bold and regular BOLD widths should differ",
  )
}
