// Single-column example covering all four output modes, localization, and sorting:
//   typst compile --root . examples/demo.typ ../demo-draft.pdf --input mode=draft
//   typst compile --root . examples/demo.typ ../demo-diff.pdf --input mode=diff
//   typst compile --root . examples/demo.typ ../demo-revised.pdf --input mode=revised
//   typst compile --root . examples/demo.typ ../demo-final.pdf --input mode=final
// Optional inputs: --input lang=zh, --input sort=type|author

#import "../lib.typ": *

#let mode = sys.inputs.at("mode", default: "draft")
#let lang = sys.inputs.at("lang", default: "en")
#let sort = sys.inputs.at("sort", default: "document")

#set page(paper: "a4", margin: (x: 2.6cm, y: 2.4cm), numbering: "1")
#set text(lang: lang, size: 10.5pt)
#set heading(numbering: "1.1")

#show: zebra-init.with(
  mode: mode,
  sort: sort,
  types: (
    fixed: (symbol: text(weight: "bold")[#sym.checkmark]),
  ),
)

#let question = zebra-new-note("question", color: teal.darken(15%), symbol: text(weight: "bold")[?])

#align(center)[
  #text(size: 16pt, weight: "bold")[Adaptive Queue Scheduling (#mode mode)]
  #v(0.3em)
  #text(fill: luma(100), size: 9.5pt)[Draft notes, track changes, and margin markers with zebra-mark]
]

#outline(indent: auto)

= Introduction #todo(by: "alice")[Tighten the section title]

The motivation section still feels too vague and would benefit from a concrete running example to walk the reader through the scheduling bottleneck. #todo(by: "alice")[revise the opening paragraph before submission] <todo-intro> We also need stronger evidence for #comment(by: "bob", on: [the central claim of this paper])[consider quantifying the speedup with exact numbers] <cmt-claim> before presenting the formal model.

Two checks apply to the background definitions: verify queue-depth notation #note(by: "carol")[check notation] and keep terminology aligned with Section 2. #fixed(by: "alice")[aligned terminology with Section 2] #note(by: "carol")[Also cross-check @todo-intro and @cmt-claim (explicit ref: #zebra-ref(<todo-intro>)).]

= #replace(tag: "R1-Q1")[Preliminary Method][Adaptive Scheduling Method]

Compared to the baseline scheduler, p99 latency drops from #replace(by: "alice", tag: ("R1-Q2", "R2-Q1"), note: [Updated after 5-seed evaluation])[15.2 ms][11.4 ms] while throughput improves #add(by: "alice", tag: "R1-Q2")[by 34% across all evaluated workloads]. #del(by: "bob", tag: "R1-Q3")[An earlier heuristic approximation was omitted for brevity.] Under bursty arrivals, #hl(by: "carol", tag: "R2-Q1", note: [Keep this sentence emphasized for reviewers])[tail latency stays bounded without manual queue tuning].

#del(by: "bob", tag: "R1-Q4", block: true)[
  *Legacy formulation (removed):* Earlier drafts estimated load as
  $ L(x) = sum_(i=1)^n w_i x_i $
  which was replaced by the adaptive estimator introduced in Section 2.
]

= Experimental Results

#placeholder(by: "eve", height: 3.4cm)[Figure 1: End-to-end architecture diagram (to be inserted before camera-ready)]

The ablation study leaves one open modeling question #question(by: "frank")[Should we move the hyperparameter sensitivity table to the appendix?] while the benchmark summary is ready for final review. #fixed(by: ("alice", "bob"))[verified against latest logs]
