// Verify Chinese i18n, author/type/document sorting, and `by:` author filtering.
#import "../lib.typ": *

#let sort = sys.inputs.at("sort", default: "author")
#let filter-alice = sys.inputs.at("alice", default: "false") == "true"

#set page(paper: "a4", margin: 2.5cm)
#set text(lang: "zh")

#show: zebra-init.with(
  mode: "draft",
  sort: sort,
  filter: if filter-alice { (by: ("alice",)) } else { auto },
)

= 中文与筛选排序测试

这是一条待办 #todo(by: "alice", tag: "R1-Q1")[补充消融实验] <t-zh>，
以及另一位作者的意见 #comment(by: "bob", on: [核心结论])[建议量化指标]。
还有未指派的备忘 #note[统一符号命名] 和两人协作项 #fixed(by: ("alice", "bob"))[修正公式编号]。
引文测试：见 @t-zh。

#context {
  let marks = query(<zebra-mark>)
  assert.eq(marks.len(), 4, message: "expected 4 marks, got " + str(marks.len()))
  let vis = marks.filter(m => m.value.visible)
  let expected = if filter-alice { 2 } else { 4 }
  assert.eq(vis.len(), expected, message: "unexpected visible count after author filter")
}
