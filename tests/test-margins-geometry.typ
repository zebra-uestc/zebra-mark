// Verify margin placement modes, asymmetric/narrow/em/ratio/relative/auto-height/tiny
// geometry, explicit & auto RTL binding (`dir: rtl` and `lang: "ar"`), block-level
// `#columns(2)`, manual & composed `#zebra-margin-layer()` foregrounds, vertical
// push-down & bottom clamping, long/1-char tag truncation, and `revised`-mode tag dedup.
// Variants (`--input variant=...`):
//   outside (default), left, right, align-right, ratio-rel-margin, nearest-cols, narrow,
//   tiny-margin, bottom-clamp, tag-trunc, custom-fg, custom-fg-outside, custom-fg-before,
//   custom-fg-after, binding-rtl, rtl-auto, ar-auto-rtl, em-margin, auto-height,
//   revised-dedup, thesis-pages
#import "../lib.typ": *

#let variant = sys.inputs.at("variant", default: "outside")

#let page-args = if variant in ("outside", "rtl-auto", "ar-auto-rtl") {
  (paper: "a4", margin: (inside: 3cm, outside: 1.8cm))
} else if variant == "binding-rtl" {
  (paper: "a4", binding: right, margin: (inside: 3cm, outside: 1.8cm))
} else if variant == "narrow" {
  (paper: "a4", margin: 1.2cm)
} else if variant == "tiny-margin" {
  (paper: "a4", margin: (left: 0.15cm, right: 2.2cm))
} else if variant == "tag-trunc" {
  (paper: "a4", margin: 1.0cm)
} else if variant == "bottom-clamp" {
  (width: 14cm, height: 8cm, margin: (x: 1.6cm, y: 0.8cm))
} else if variant == "ratio-rel-margin" {
  (paper: "a4", margin: (left: 10%, right: 1.5cm + 3%))
} else if variant == "em-margin" {
  (paper: "a4", margin: 5em)
} else if variant == "auto-height" {
  (width: 16cm, height: auto, margin: auto)
} else if variant == "custom-fg" {
  (paper: "a4", margin: 2.5cm, foreground: zebra-margin-layer())
} else if variant == "custom-fg-outside" {
  (paper: "a4", margin: (inside: 3cm, outside: 1.8cm), foreground: zebra-margin-layer(margin: "outside"))
} else if variant == "custom-fg-before" {
  (
    paper: "a4",
    margin: 2.5cm,
    foreground: {
      box(context [#metadata(here().position()) <wm-pos>] + text(size: 36pt, fill: luma(220))[DRAFT])
      zebra-margin-layer()
    },
  )
} else if variant == "custom-fg-after" {
  (
    paper: "a4",
    margin: 2.5cm,
    foreground: {
      zebra-margin-layer()
      box(context [#metadata(here().position()) <wm-pos>] + text(size: 36pt, fill: luma(220))[DRAFT])
    },
  )
} else if variant == "thesis-pages" {
  (paper: "a4", margin: (inside: 3cm, outside: 1.8cm), numbering: "i")
} else {
  (paper: "a4", margin: 2.2cm)
}

#set page(..page-args)
#set text(dir: rtl) if variant == "rtl-auto"
#set text(lang: "ar") if variant == "ar-auto-rtl"

#let init-args = if variant in ("outside", "binding-rtl", "rtl-auto", "ar-auto-rtl") {
  (mode: "draft", margin: "outside")
} else if variant == "left" {
  (mode: "draft", margin: "left")
} else if variant == "right" {
  (mode: "draft", margin: "right")
} else if variant == "align-right" {
  (mode: "draft", margin: right)
} else if variant == "ratio-rel-margin" {
  (mode: "draft", margin: left)
} else if variant == "tiny-margin" {
  (mode: "draft", margin: left, summary: false)
} else if variant == "nearest-cols" {
  (mode: "draft", margin: "nearest")
} else if variant in ("custom-fg", "custom-fg-outside", "custom-fg-before", "custom-fg-after") {
  (mode: "draft", margin: none)
} else if variant in ("auto-height", "bottom-clamp", "tag-trunc") {
  (mode: "draft", summary: false)
} else if variant == "revised-dedup" {
  (mode: "revised", margin: auto)
} else if variant == "thesis-pages" {
  (mode: "draft", margin: "outside", summary: false)
} else {
  (mode: "draft", margin: auto)
}

#show: zebra-init.with(..init-args)

= Margin Geometry (#variant)

#if variant == "nearest-cols" [
  #columns(2)[
    Left column mark. #todo(by: "alice", tag: "L1")[left side]
    #colbreak()
    Right column mark. #comment(by: "bob", tag: "R1")[right side]
  ]
] else if variant == "narrow" [
  Same-line triple: #todo(tag: "MAJOR-1")[one] #comment(tag: "REV-101")[two] #add(tag: "A1")[three]. \
  Consecutive line 1: #note(tag: "N1")[tight vertical neighbor 1] \
  Consecutive line 2: #fixed(tag: "F1")[tight vertical neighbor 2] \
  Consecutive line 3: #replace(tag: "R1")[old][tight vertical neighbor 3]
] else if variant == "tiny-margin" [
  Ultra-narrow left margin skips gracefully: #todo(tag: "T1")[skip check] and #comment[second mark].
] else if variant == "bottom-clamp" [
  #v(2.6cm)
  Bottom line 1: #todo(tag: ("B1", "C1"))[c1] \
  Bottom line 2: #comment(tag: ("B2", "C2"))[c2] \
  Bottom line 3: #note(tag: ("B3", "C3"))[c3] \
  Bottom line 4: #fixed(tag: ("B4", "C4"))[c4] \
  Bottom line 5: #add(tag: ("B5", "C5"))[c5] \
  Bottom line 6: #replace(tag: ("B6", "C6"))[old][c6]
] else if variant == "tag-trunc" [
  Long tag: #add(tag: "SUPER-LONG-REVIEWER-TAG-EXCEEDING-MARGIN")[long tag check]. \
  Single-char tags: #todo(tag: "A")[ascii 1-char] and #comment(tag: "审")[cjk 1-char]. \
  Multi-tag chip: #replace(tag: ("R1-Q2", "R2-Q1"))[old][new].
] else if variant == "revised-dedup" [
  Same-line duplicate tags: #add(tag: "R1-Q1")[first] and #replace(tag: ("R1-Q1", "R2-Q1"))[old][second] and #hl(tag: "R1-Q1")[third].
] else if variant == "auto-height" [
  Single-line auto-height page with #todo(by: "alice", tag: "A1")[check auto margin] and #comment(by: "bob")[second mark].
] else if variant in ("rtl-auto", "ar-auto-rtl") [
  فقرة الصفحة الأولى مع #comment(by: "bob", on: [جملة مراجعة])[ملاحظة على النص] و#replace(by: "alice", tag: "R1")[النص القديم][النص الجديد] و#add(by: "alice", note: [توضيح إضافي])[إضافة جديدة].
  #del(by: "bob", block: true)[فقرة محذوفة لاختبار الاتجاه من اليمين إلى اليسار.]
  #pagebreak()
  فقرة الصفحة الثانية مع #todo(by: "alice", tag: "P2")[تحقق من الهامش الخارجي].
] else if variant == "thesis-pages" [
  Frontmatter page i. #todo(by: "alice")[frontmatter i]
  #pagebreak()
  Frontmatter page ii. #comment(by: "bob")[frontmatter ii]
  #set page(numbering: "1")
  #counter(page).update(1)
  Mainmatter page 1. #note(by: "carol")[mainmatter 1]
  #pagebreak()
  #page(numbering: none)[Unnumbered plate on logical page 2. #fixed(by: "dave")[plate 2]]
  Mainmatter page 3. #todo(by: "alice")[mainmatter 3]
  #pagebreak()
  #set page(numbering: (n, ..) => "App-" + numbering("I", n))
  #counter(page).update(1)
  Appendix page I. #comment(by: "bob")[appendix I]
  #zebra-summary()
] else [
  Page one mark. #todo(by: "alice", tag: "P1")[odd page check]
  #pagebreak()
  Page two mark. #comment(by: "bob", tag: "P2")[even page check]
]

#context {
  let marks = query(<zebra-mark>)
  assert(marks.len() >= 2, message: "expected at least 2 marks")
  if variant in ("outside", "binding-rtl", "rtl-auto", "ar-auto-rtl", "left", "right", "align-right", "ratio-rel-margin", "custom-fg", "custom-fg-outside", "custom-fg-before", "custom-fg-after", "em-margin") {
    assert(here().page() >= 2, message: "expected multi-page document for " + variant)
  }
  if variant in ("custom-fg-before", "custom-fg-after") {
    let wms = query(<wm-pos>)
    assert(wms.len() >= 2, message: "expected centered watermark metadata on every page")
    for wm in wms {
      let y = wm.value.y
      assert(y > 350pt and y < 470pt, message: "watermark must remain centered on page in " + variant + ", got y=" + repr(y))
    }
  }
  if variant == "bottom-clamp" {
    assert.eq(here().page(), 1, message: "bottom-clamp must keep all 6 marked lines on page 1")
    assert.eq(marks.len(), 6, message: "expected 6 marks in bottom-clamp")
  }
  if variant == "revised-dedup" {
    assert.eq(marks.filter(m => m.value.margin-visible).len(), 3, message: "all 3 tagged edits should be margin-visible in revised")
  }
  if variant == "thesis-pages" {
    import "../src/core.typ": format-page-num, format-page-num-content
    assert.eq(marks.len(), 6, message: "expected 6 thesis-pages marks")
    let plain = marks.map(m => format-page-num(m.location()))
    let rich = marks.map(m => format-page-num-content(m.location()))
    assert.eq(plain, ("i", "ii", "1", "2", "3", "1"), message: "expected plain logical page numbers (i, ii, 1, 2, 3, 1), got " + repr(plain))
    assert.eq(rich, ("i", "ii", "1", "2", "3", "App-I"), message: "expected rich logical page numbers (i, ii, 1, 2, 3, App-I), got " + repr(rich))
  }
}
