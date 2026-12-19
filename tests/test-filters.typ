// Verify all `filter:` dimensions (`types` str/array, `by` single/multi-author,
// `tags` single/multi-tag, combined filters) across `draft` and `revised` modes,
// plus manual `zebra-summary(filter: ...)` overrides including `filter: none`.
#import "../lib.typ": *

#let mode = sys.inputs.at("mode", default: "draft")
#let case = sys.inputs.at("filter", default: "all")

#let active-filter = if case == "types-str" {
  (types: "todo")
} else if case == "types-arr" {
  (types: ("add", "hl"))
} else if case == "by" {
  (by: "alice")
} else if case == "tags" {
  (tags: "R1-Q2")
} else if case == "combo" {
  (types: ("fixed", "add", "replace"), by: ("alice",), tags: ("R1-Q2",))
} else {
  auto
}

#set page(paper: "a4", margin: 2.5cm)
#show: zebra-init.with(
  mode: mode,
  summary: false,
  filter: active-filter,
)

= Filter Matrix (#case / #mode)

Task for Alice. #todo(by: "alice", tag: "R1-Q1")[t1]
Anchored feedback on #comment(by: "bob", on: [anchor text], tag: "R1-Q2")[c1].
Joint fix. #fixed(by: ("alice", "bob"), tag: ("R1-Q2", "R2-Q1"))[f1]
New text #add(by: "alice", tag: "R1-Q2")[added by alice] and #replace(by: "bob", tag: "R2-Q1")[old][new by bob].
Emphasized span #hl(by: "carol", tag: ("R1-Q1", "R2-Q1"))[highlighted by carol].

// Manual summaries with explicit filter overrides (must evaluate against mode-visible marks).
#zebra-summary(sort: "type", filter: (by: "bob"))
#zebra-summary(sort: "document", filter: none)

#context {
  let marks = query(<zebra-mark>)
  assert.eq(marks.len(), 6, message: "expected 6 total marks, got " + str(marks.len()))
  let vis = marks.filter(m => m.value.visible)
  let expected = if mode == "revised" {
    if case == "types-str" { 0 }
    else if case == "types-arr" { 2 }
    else if case == "by" { 1 }
    else if case == "tags" { 1 }
    else if case == "combo" { 1 }
    else { 3 }
  } else {
    if case == "types-str" { 1 }
    else if case == "types-arr" { 2 }
    else if case == "by" { 3 }
    else if case == "tags" { 3 }
    else if case == "combo" { 2 }
    else { 6 }
  }
  assert.eq(vis.len(), expected, message: "filter case '" + case + "' (" + mode + ") expected " + str(expected) + " visible, got " + str(vis.len()))
}
