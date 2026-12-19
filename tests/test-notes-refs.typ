// Verify notes, anchored spans (including nested marks inside `on:` and anchored block
// `placeholder`), custom note types, native `@label` / `#zebra-ref` supplements across
// all modes (including filtered-out refs in `draft`), unnumbered fallback, NFD Unicode,
// `str` arguments, multi-line formatted / `#linebreak()` line-1 pinning, and zero
// line-break / punctuation / kerning / spacing / paragraph drift in `revised`/`final`.
#import "../lib.typ": *

#let mode = sys.inputs.at("mode", default: "draft")
#let numbering = sys.inputs.at("numbering", default: "true") == "true"
#let filter-out = sys.inputs.at("filter-out", default: "false") == "true"

#set page(paper: "a4", margin: 2.5cm)
#show: zebra-init.with(
  mode: mode,
  numbering: numbering,
  filter: if filter-out { (by: "alice") } else { auto },
)

#let question = zebra-new-note("question", color: teal.darken(15%), symbol: [?])

= References Test

First item. #todo(by: "alice")[first todo] <t1>
Anchored item with #comment(by: "bob", on: [key #add[revised] phrase])[clarify this] <c1>.
Custom item. #question(by: "carol")[is this needed?] <q1>
Revision item #replace(by: "alice", tag: "R1")[old][new] <r1>.
Anchored diagram #placeholder(by: "eve", on: [diagram region], height: 2cm)[Anchored Diagram] <p1>.

Attached spans: word#add[s], word#add[, clause], 测试中文标点效果#add[，紧随其后], ligature f#add[i], spaces A #add[ ] B.

#add[#par[Block paragraph inside add.]]

NFD & string args: #add[#("e\u{0301}clair")], #comment(on: [#("cafe\u{0301}")])[nfd anchor], #add("str add"), #replace("str old", "str new"), #hl("str hl"), #comment(on: "str anchor")[str note].

#block(width: 6cm)[
  #context [#metadata(here().position()) <ml-start-strong>]
  #add[*This long bold span wraps across several narrow lines to test line-one pinning* rest] <ml-strong>
]
#block(width: 6cm)[
  #context [#metadata(here().position()) <ml-start-styled>]
  #add[#text(style: "italic")[This long styled span wraps across several narrow lines to test line-one pinning]] <ml-styled>
]
#block(width: 6cm)[
  #context [#metadata(here().position()) <ml-start-link>]
  #add[#link("https://example.com")[This long link span wraps across several narrow lines to test line-one pinning]] <ml-link>
]
#block(width: 6cm)[
  #context [#metadata(here().position()) <ml-start-lb>]
  #add[FirstLine#linebreak()SecondLine#linebreak()ThirdLine] <ml-lb>
]
#block(width: 6cm)[
  #context [#metadata(here().position()) <ml-start-quote>]
  #add[#quote[This long inline quotation wraps across several narrow lines to test line-one pinning] rest] <ml-quote>
]

Cross-references: @t1, @c1, @q1, @r1, @p1, bare @t1[], explicit #zebra-ref(<t1>), no-prefix #zebra-ref(<t1>, supplement: none), custom #zebra-ref(<t1>, supplement: [Task]).

#context {
  import "../src/core.typ": is-block-leading
  assert.eq(is-block-leading([#quote[inline] tail]), false, message: "inline quote must not be classified as block-leading")
  assert.eq(is-block-leading([#quote(block: true)[block]]), true, message: "block quote must be classified as block-leading")

  let marks = query(<zebra-mark>)
  assert.eq(marks.len(), 23, message: "expected 23 marks, got " + str(marks.len()))

  let near = (a, b, msg) => assert(calc.abs(a.pt() - b.pt()) < 0.01, message: msg + " (" + str(a.pt()) + "pt vs " + str(b.pt()) + "pt)")

  // Multi-line formatted spans and `#linebreak()` must pin their `<zebra-mark>` to line 1.
  for pair in (
    (<ml-start-strong>, <ml-strong>, "strong"),
    (<ml-start-styled>, <ml-styled>, "styled"),
    (<ml-start-link>, <ml-link>, "link"),
    (<ml-start-lb>, <ml-lb>, "linebreak"),
    (<ml-start-quote>, <ml-quote>, "inline-quote"),
  ) {
    let start-y = query(pair.at(0)).first().value.y
    let mark-loc = query(pair.at(1)).first().location()
    let zm = query(selector(<zebra-mark>).after(mark-loc, inclusive: true)).first()
    let dy = zm.location().position().y - start-y
    assert(dy < 12pt, message: pair.at(2) + " margin mark drifted below line 1 (dy=" + repr(dy) + ")")
  }

  let w-plain = measure[A B].width
  let w-with-note = measure[A #todo[hidden in final] B].width
  let w-f-add-i = measure[f#add[i]].width
  [#metadata((
    mode: mode,
    w-plain: w-plain.pt(),
    w-with-note: w-with-note.pt(),
    w-f-add-i: w-f-add-i.pt(),
  ))<space-metrics>]

  if mode in ("revised", "final") {
    near(w-plain, w-with-note, mode + " mode must collapse surrounding spaces cleanly")
    near(w-f-add-i, measure[f#text(fill: blue)[i]].width, "f#add[i] must keep revised/final parity")
  }

  if mode == "final" {
    // Zero ligature, width, whitespace, mid-word break, punctuation-strand, or block-par drift.
    near(measure[#add[fi]].width, measure[fi].width, "#add[fi] must match plain fi ligature width in final")
    near(measure[word#add[s]].width, measure[words].width, "word#add[s] must match plain words width in final")
    near(measure[A #add[ ] B].width, measure[A B].width, "A #add[ ] B must match plain A B width in final")

    let w-word = measure[Alpha word].width + 1pt
    near(
      measure(block(width: w-word)[Alpha word#add[s] beta]).height,
      measure(block(width: w-word)[Alpha words beta]).height,
      "word#add[s] must not split mid-word in final",
    )
    near(
      measure(block(width: w-word)[Alpha word#add[, clause]]).height,
      measure(block(width: w-word)[Alpha word, clause]).height,
      "word#add[, clause] must not strand comma at line start in final",
    )
    let w-cjk = measure[测试中文标点效果].width + 0.5pt
    near(
      measure(block(width: w-cjk)[测试中文标点效果#add[，紧随其后]]).height,
      measure(block(width: w-cjk)[测试中文标点效果，紧随其后]).height,
      "CJK attached #add must preserve kinsoku punctuation wrapping in final",
    )
    near(
      measure(block(width: 10cm)[Before #add[#par[Inner par]] After]).height,
      measure(block(width: 10cm)[Before #par[Inner par] After]).height,
      "#add[#par[...]] must not inject a blank paragraph in final",
    )
  }

  let w-hidden = measure[\[hidden mark\]].width

  if mode == "draft" and filter-out and numbering {
    near(measure[@t1].width, measure[Todo 1].width, "unfiltered @t1 should render 'Todo 1'")
    near(measure[@r1].width, measure[Replaced 1].width, "unfiltered @r1 should render 'Replaced 1'")
    near(measure[@c1].width, w-hidden, "filtered-out @c1 must render [hidden mark] in draft")
    near(measure[@q1].width, w-hidden, "filtered-out @q1 must render [hidden mark] in draft")
    near(measure[@p1].width, w-hidden, "filtered-out @p1 must render [hidden mark] in draft")
  } else if mode == "draft" and numbering {
    near(measure[@t1].width, measure[Todo 1].width, "@t1 should render 'Todo 1'")
    near(measure[@c1].width, measure[Comment 1].width, "@c1 with nested #add in on: must still resolve to 'Comment 1'")
    near(measure[@q1].width, measure[Question 1].width, "@q1 should render 'Question 1'")
    near(measure[@r1].width, measure[Replaced 1].width, "@r1 should render 'Replaced 1'")
    near(measure[@p1].width, measure[Placeholder 1].width, "@p1 anchored block placeholder should render 'Placeholder 1'")
    near(measure[@t1[]].width, measure[#zebra-ref(<t1>, supplement: none)].width, "@t1[] and zebra-ref(supplement: none) should match")
    near(measure[#zebra-ref(<t1>, supplement: none)].width, measure[1].width, "supplement: none should not add a leading space")
  } else if mode == "draft" and not numbering {
    near(measure[@t1].width, measure[Todo].width, "unnumbered @t1 should render 'Todo'")
    near(measure[@t1[]].width, measure[Todo].width, "unnumbered @t1[] must fall back to kind label")
    near(measure[#zebra-ref(<t1>, supplement: none)].width, measure[Todo].width, "unnumbered supplement: none must fall back to kind label")
  } else if mode == "diff" and numbering {
    near(measure[@t1].width, w-hidden, "note ref @t1 must render [hidden mark] in diff mode")
    near(measure[@c1].width, w-hidden, "anchored note ref @c1 must render [hidden mark] in diff mode")
    near(measure[@p1].width, w-hidden, "anchored placeholder ref @p1 must render [hidden mark] in diff mode")
    near(measure[@r1].width, measure[Replaced 1].width, "change ref @r1 must remain clickable in diff mode")
  } else if mode in ("revised", "final") {
    near(measure[@t1].width, w-hidden, "@t1 must render [hidden mark] in " + mode)
    near(measure[@r1].width, w-hidden, "visible change ref @r1 must also render [hidden mark] in " + mode + " for layout parity")
    near(measure[@p1].width, w-hidden, "@p1 must render [hidden mark] in " + mode)
  }
}
