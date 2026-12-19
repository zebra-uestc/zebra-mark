// Verify two-column margin routing, same-line clustering, and marks inside
// lists, tables, figures, and footnotes.
#import "../lib.typ": *

#set page(paper: "a4", columns: 2, margin: 2cm)
#show: zebra-init.with(mode: "draft")

= Left Column

Same-line collision: #todo[first] and #comment[second] and #note[third].

- List item with #todo(by: "alice")[list note]
- Second item with #fixed(by: "bob")[done]

#table(
  columns: 2,
  [Metric], [Value],
  [Latency], [#replace(tag: "R1")[12ms][8ms]],
)

#colbreak()

= Right Column

Right column note #todo(by: "carol")[goes to right margin] and footnote#footnote[Footnote note #note[inside footnote]].

#figure(
  placeholder(height: 2cm)[Chart],
  caption: [Figure caption with #comment[caption check]],
)

#context {
  let marks = query(<zebra-mark>)
  assert.eq(marks.len(), 10, message: "expected 10 marks, got " + str(marks.len()))
  assert.eq(marks.filter(m => m.value.margin-visible).len(), 10, message: "all marks should be margin-visible in draft")
}
