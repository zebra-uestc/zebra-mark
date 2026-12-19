// Two-column paper example using automatic left/right nearest margins:
//   typst compile --root . examples/demo-twocol.typ ../demo-twocol-draft.pdf --input mode=draft
//   typst compile --root . examples/demo-twocol.typ ../demo-twocol-revised.pdf --input mode=revised
// Supports --input mode=draft|diff|revised|final

#import "../lib.typ": *

#set page(
  paper: "a4",
  columns: 2,
  margin: (x: 2.1cm, y: 2.0cm),
  numbering: "1",
)
#set text(size: 9.5pt)
#set heading(numbering: "1.")

#show: zebra-init.with(
  mode: sys.inputs.at("mode", default: "draft"),
  types: (
    comment: (symbol: sym.suit.club.filled),
    fixed: (symbol: sym.checkmark),
  ),
)

#place(top + center, scope: "parent", float: true, pad(bottom: 1em)[
  #align(center)[
    #text(size: 14pt, weight: "bold")[Compact Two-Column Revision Example]
    #v(0.2em)
    #text(size: 9pt, fill: luma(100))[Left-column marks route to the left margin; right-column marks route to the right margin.]
  ]
])

= Overview #comment[revise heading]

This draft still needs polish. #todo(by: "alice")[revise the introduction] <t-intro> The opening paragraph should state the main contribution more plainly. #note(by: "bob")[add supporting citation] A brief roadmap sentence would also make the structure easier to scan.

The summary table now aligns properly. #fixed(by: "carol")[alignment corrected] One architecture figure is still pending. #placeholder(by: "eve")[insert overview figure] #note(by: "alice")[The scope check in @t-intro also applies to the conclusion.] Overall throughput improved by #replace(by: "alice", tag: "R1-Q1")[18%][27%] across all tested benchmarks.

#placeholder(by: "eve", height: 2.6cm)[System Overview Figure]

#colbreak()

= Evaluation

Please verify the totals #note(by: "frank")[check the numbers] and confirm the wording in #comment(by: "tom", on: [the last paragraph])[is this sentence too strong?]. A minor typo in the appendix table has already been corrected. #fixed(by: "heidi")[typo corrected]

Compared with the prior baseline, our #add(by: "alice", tag: "R2-Q3")[streaming scheduler reduces tail latency by 41% under bursty loads]. #del(by: "tom", tag: "R2-Q3")[The older batch scheduler was disabled.] Once the narrative is stable, we will add a brief takeaway paragraph. #todo(by: "judy")[summarize the findings]

A short closing note tracks the remaining data table #placeholder[insert throughput breakdown table] alongside #hl(by: "alice", tag: "R2-Q4")[the primary latency improvements] for reviewers.
