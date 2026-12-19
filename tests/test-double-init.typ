// Verify nested/repeated `zebra-init` calls (e.g. template + user document):
// innermost config wins for summary emission, strict checks, and auto margin layer.
// Combos (`--input combo=...`):
//   draft-draft (default), draft-revised, strict-override, margin-none
#import "../lib.typ": *

#let combo = sys.inputs.at("combo", default: "draft-draft")

#set page(paper: "a4", margin: 2.5cm)

#show table: it => {
  [#metadata("summary-table") <zm-test-table>]
  it
}
#show curve: it => {
  [#metadata("margin-curve") <zm-test-curve>]
  it
}

#let outer-args = if combo == "strict-override" {
  (mode: "final", strict: true)
} else if combo == "margin-none" {
  (mode: "draft", margin: auto, summary: false)
} else {
  (mode: "draft")
}

#let inner-args = if combo == "draft-revised" {
  (mode: "revised")
} else if combo == "strict-override" {
  (mode: "draft", strict: false)
} else if combo == "margin-none" {
  (mode: "draft", margin: none, summary: false)
} else {
  (mode: "draft")
}

#show: zebra-init.with(..outer-args)
#show: zebra-init.with(..inner-args)

= Nested Initialization (#combo)

Body paragraph with #todo(by: "alice")[unresolved task] and #add(by: "bob", tag: "R1")[added span].

#context {
  let tables = query(<zm-test-table>)
  let curves = query(<zm-test-curve>)
  if combo == "draft-draft" {
    assert.eq(tables.len(), 1, message: "draft+draft must emit exactly 1 summary table, got " + str(tables.len()))
    assert(curves.len() > 0, message: "draft+draft should render margin icons")
  } else if combo == "draft-revised" {
    assert.eq(tables.len(), 0, message: "draft outer + revised inner must not emit a summary, got " + str(tables.len()))
  } else if combo == "strict-override" {
    assert.eq(tables.len(), 1, message: "final+strict outer + draft inner must emit 1 summary table without panicking")
  } else if combo == "margin-none" {
    assert.eq(tables.len(), 0, message: "summary: false must emit 0 tables")
    assert.eq(curves.len(), 0, message: "margin: auto outer + margin: none inner must suppress outer auto margin layer, got " + str(curves.len()))
  }
}
