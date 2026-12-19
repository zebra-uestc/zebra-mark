// Verify strict mode checks (unresolved todo/placeholder, custom strict-types,
// filtered-out todo still blocked, `strict-types: none`, ref inside hidden note
// allowed, dangling mark references in revised/final, non-blocking in draft/diff),
// non-mark & missing `zebra-ref`, and explicit option validation asserts.
// Cases (`--input case=...`):
//   todo (default), placeholder, custom, filtered-todo, strict-types-none, ref-in-note,
//   dangling-ref, dangling-ref-revised, non-mark-ref, missing-ref, invalid-mode,
//   invalid-sort, invalid-margin, invalid-summary, invalid-filter, invalid-lang,
//   invalid-new-note-empty, invalid-new-note-builtin,
//   invalid-summary-sort, invalid-summary-filter, invalid-margin-layer
#import "../lib.typ": *

#let mode = sys.inputs.at("mode", default: "final")
#let has-unresolved = sys.inputs.at("unresolved", default: "true") == "true"
#let strict = sys.inputs.at("strict", default: "true") == "true"
#let case = sys.inputs.at("case", default: "todo")

#set page(paper: "a4", margin: 2.5cm)

#let init-args = if case == "custom" {
  (mode: mode, strict: strict, strict-types: "comment")
} else if case == "filtered-todo" {
  (mode: mode, strict: strict, filter: (by: "alice"))
} else if case == "strict-types-none" {
  (mode: mode, strict: strict, strict-types: none)
} else if case == "invalid-mode" {
  (mode: "bogus")
} else if case == "invalid-sort" {
  (mode: "draft", sort: "bogus")
} else if case == "invalid-margin" {
  (mode: "draft", margin: "center")
} else if case == "invalid-summary" {
  (mode: "draft", summary: "yes")
} else if case == "invalid-filter" {
  (mode: "draft", filter: (author: "alice"))
} else if case == "invalid-lang" {
  (mode: "draft", lang: "fr")
} else if case in ("non-mark-ref", "missing-ref", "invalid-summary-sort", "invalid-summary-filter", "invalid-margin-layer", "invalid-new-note-empty", "invalid-new-note-builtin") {
  (mode: "draft", strict: false)
} else {
  (mode: mode, strict: strict)
}

#show: zebra-init.with(..init-args)

= Strict & Validation Checks <sec-heading>

Resolved edits are always allowed: #fixed(by: "alice")[done] <f-resolved>, #add(by: "alice")[new sentence] <a-visible>, #replace[old][new].

#if case == "todo" and has-unresolved [
  Unresolved task: #todo(by: "bob")[must finish before submission].
] else if case == "placeholder" and has-unresolved [
  #placeholder(height: 2cm)[Pending figure]
] else if case == "custom" and has-unresolved [
  Open reviewer comment: #comment(by: "bob")[needs response].
] else if case == "filtered-todo" and has-unresolved [
  Filtered-out task must still block strict mode: #todo(by: "bob")[filtered unresolved].
] else if case == "strict-types-none" [
  Unresolved task allowed when strict-types is none: #todo(by: "bob")[allowed].
] else if case == "ref-in-note" [
  Internal mark reference inside a hidden note passes strict mode: #note[See @f-resolved].
] else if case == "dangling-ref" [
  Dangling mark reference in body prose: @f-resolved.
] else if case == "dangling-ref-revised" [
  Dangling reference to a visible change in revised mode: @a-visible.
] else if case == "non-mark-ref" [
  Invalid non-mark reference: #zebra-ref(<sec-heading>).
] else if case == "missing-ref" [
  Missing label reference: #zebra-ref(<nonexistent-label>).
] else if case == "invalid-summary-sort" [
  #zebra-summary(sort: "bogus")
] else if case == "invalid-summary-filter" [
  #zebra-summary(filter: (who: "alice"))
] else if case == "invalid-margin-layer" [
  #zebra-margin-layer(margin: "center")
] else if case == "invalid-new-note-empty" [
  #let bad = zebra-new-note("")
  #bad[empty kind]
] else if case == "invalid-new-note-builtin" [
  #let bad = zebra-new-note("todo")
  #bad[colliding kind]
]
