// Verify zero-mark and 0-match-filter documents compile cleanly across modes
// with `zebra-summary`, `zebra-margin-layer`, and `strict` checks active.
// Cases (`--input case=...`): zero (default), no-match
#import "../lib.typ": *

#let mode = sys.inputs.at("mode", default: "draft")
#let case = sys.inputs.at("case", default: "zero")

#set page(paper: "a4", margin: 2.5cm)
#show: zebra-init.with(
  mode: mode,
  summary: true,
  strict: case == "zero",
  filter: if case == "no-match" { (by: "nobody") } else { auto },
)

= Empty Mark Set (#case / #mode)

#if case == "no-match" [
  Filtered-out marks: #todo(by: "alice", tag: "R1")[hidden todo] and #add(by: "alice")[hidden add].
] else [
  Plain prose with no marks at all.
]

// Explicit manual summary must also return cleanly when no marks match.
#zebra-summary()

#context {
  let marks = query(<zebra-mark>)
  let expected-total = if case == "no-match" { 2 } else { 0 }
  assert.eq(marks.len(), expected-total, message: "expected " + str(expected-total) + " total marks, got " + str(marks.len()))
  assert.eq(marks.filter(m => m.value.visible).len(), 0, message: "expected 0 visible marks")
}
