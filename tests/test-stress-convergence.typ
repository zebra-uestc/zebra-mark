// Stress test: multi-page outline (margin persistence on p.1), 60+ marks across
// multiple pages, justified + first-line-indented CJK+English academic prose,
// host `table(fill: ...)` isolation, and multi-page `revised` vs `final` parity.
#import "../lib.typ": *

#let mode = sys.inputs.at("mode", default: "draft")

#set page(paper: "a4", margin: 2.4cm, numbering: "1")
#set text(size: 10pt)
#set par(justify: true, first-line-indent: 1.5em)
#set table(fill: luma(242))
#set heading(numbering: "1.")

#show: zebra-init.with(mode: mode)

= Preamble #todo(by: "alice", tag: "P0")[mark before multi-page outline]

#outline()

#for i in range(1, 31) [
  = Section #i: Adaptive Scheduling Analysis (#i)

  In workload #i, our scheduler balances tail latency and throughput across mixed English and 中文实验数据. #if calc.rem(i, 3) == 0 [#todo(by: "alice", tag: "R1-Q" + str(i))[verify seed variance for section #i]] #comment(by: "bob", on: [observed speedup $alpha_#i = #(1 + i / 10)$])[confirm confidence interval]. Latency shifted from #replace(by: "alice", tag: "R1-Q1")[#(12 + i) ms][#(9 + i) ms] #add(by: "carol", tag: "R2-Q1")[under bursty arrivals]. #if calc.rem(i, 5) == 0 [#del(by: "bob", tag: "R1-Q2", block: true)[Deprecated approximation for run #i removed.]] #if calc.rem(i, 6) == 0 [#hl(by: "carol", tag: "R2-Q2")[key result for run #i]]

  == Subsection #i.1: Latency Breakdown (#i)
  Steady-state percentile summary for run #i.
]

Final convergence anchor #context [#metadata(here().position()) <end-marker>]

#context {
  let marks = query(<zebra-mark>)
  // 1 preamble + 30*(comment + replace + add) + 10 todo + 6 del + 5 hl = 112 marks.
  assert.eq(marks.len(), 112, message: "expected 112 marks, got " + str(marks.len()))
  let outlined = query(heading.where(outlined: true))
  assert.eq(outlined.len(), 61, message: "expected 61 outlined headings, got " + str(outlined.len()))
  assert(
    outlined.at(1).location().page() >= 2,
    message: "outline must span page 1 onto page 2+ (first body section landed on page " + str(outlined.at(1).location().page()) + ")",
  )
  assert(here().page() >= 4, message: "expected multi-page stress output (>= 4 pages)")
}
