// Verify all four output modes (draft, diff, revised, final), full metadata
// schema, untagged edits in `revised`, and layout parity between `revised` and `final`.
#import "../lib.typ": *

#let mode = sys.inputs.at("mode", default: "draft")

#set page(paper: "a4", margin: 2.5cm)
#show: zebra-init.with(mode: mode)

= Section One #todo(by: "alice")[check heading]

Opening paragraph #comment(by: "bob", on: [with anchored prose])[verify claim] and an inline #note[keep short].

We improved accuracy from #replace(by: "alice", tag: ("R1-Q1", "R2-Q1"), note: [5-seed avg])[88.1%][91.4%] #add(by: "alice", tag: "R1-Q1")[with lower variance]. #del(by: "bob", tag: "R1-Q2")[Old heuristic removed.] The result is #hl(by: "carol", tag: "R2-Q1")[statistically significant].

Untagged edits stay visible in revised mode without margin pills: #add[with tighter error bounds], #replace[roughly][strictly] matching the #hl[key takeaway].

#del(by: "bob", tag: "R1-Q3", block: true)[
  Removed legacy block formulation for parity checking.
]

#placeholder(by: "eve", height: 3cm)[Pending Figure]

Final anchor line #context [#metadata(here().position()) <end-marker>]

#context {
  let marks = query(<zebra-mark>)
  assert.eq(marks.len(), 12, message: "expected 12 marks, got " + str(marks.len()))

  let vis = marks.filter(m => m.value.visible)
  let mvis = marks.filter(m => m.value.margin-visible)
  let expected-vis = if mode == "draft" { 12 }
    else if mode == "diff" { 8 }
    else if mode == "revised" { 6 }
    else { 0 }
  let expected-mvis = if mode == "draft" { 12 }
    else if mode == "diff" { 8 }
    else if mode == "revised" { 3 }
    else { 0 }
  assert.eq(vis.len(), expected-vis, message: "unexpected visible count in " + mode)
  assert.eq(mvis.len(), expected-mvis, message: "unexpected margin-visible count in " + mode)

  if mode == "revised" {
    let untagged-vis = vis.filter(m => m.value.tags.len() == 0)
    assert.eq(untagged-vis.len(), 3, message: "expected 3 untagged revised-visible marks")
    for m in untagged-vis {
      assert.eq(m.value.margin-visible, false, message: "untagged mark must not be margin-visible in revised mode")
    }
  }

  let required-keys = (
    "kind", "category", "visible", "margin-visible", "by", "tags",
    "body", "old", "anchor", "note", "color", "del-color", "fill", "symbol", "is-block",
  )
  for m in marks {
    assert.eq(m.value.len(), required-keys.len(), message: "unexpected metadata field count")
    for k in required-keys {
      assert(k in m.value, message: "missing metadata field '" + k + "'")
    }
    assert.eq(type(m.value.tags), array, message: "metadata.tags must be an array")
    assert.eq(type(m.value.by), array, message: "metadata.by must be an array")
    if m.value.category == "note" {
      assert.eq(m.value.symbol, auto, message: "built-in note symbol should serialize as auto")
    }
  }
}
