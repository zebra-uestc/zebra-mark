// Verify graceful fallback to `default-config` when marks, `#zebra-ref`, and
// `#zebra-summary()` are called without `#show: zebra-init`.
#import "../lib.typ": *

#set page(paper: "a4", margin: 2.5cm)

= Without zebra-init

Inline note. #todo(by: "alice")[fallback todo] <t-noinit>
Anchored note on #comment(by: "bob", on: [fallback phrase])[fallback comment].
Track changes: #add[added], #del[deleted], #replace[old][new], #hl[highlighted].
Explicit ref: #zebra-ref(<t-noinit>).

#placeholder(height: 2cm)[Fallback placeholder]

#zebra-summary()

#context {
  let marks = query(<zebra-mark>)
  assert.eq(marks.len(), 7, message: "expected 7 marks without zebra-init, got " + str(marks.len()))
}
