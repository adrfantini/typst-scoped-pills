// Tests for pillole. Run from the repo root:
//
//   typst compile --root . tests/tests.typ tests/tests.pdf
//
// The asserts at the top break the build if something basic is wrong.
// For the rest, look at the PDF: each section says what it should look like.
// PDF bookmarks are checked separately: python3 tests/bookmarks.py

#import "../lib.typ": pill

#set page(paper: "a4", margin: 15mm, numbering: "1")
#set text(11pt)
#set heading(numbering: "1.")
#show heading.where(level: 1): it => {
  context if counter(heading).get().first() > 1 { pagebreak(weak: true) }
  it
}

#let expect(body) = block(
  fill: rgb("#fff4d6"),
  inset: 6pt,
  radius: 3pt,
  width: 100%,
  text(9pt)[*EXPECT:* #body],
)
// Fixed width box, so lines break where we want them to.
#let frame(width, body) = block(width: width, stroke: 0.3pt + luma(170), inset: 0pt, body)
// Red bar to push the pill a bit further along the line.
#let shift(n, step: 0.37em) = box(width: n * step, height: 0.3em, fill: red.lighten(40%))
#let long-value = "the right side goes to a new line, breaking somewhere."

#align(center, text(18pt, weight: "bold")[Pillole tests])

= Asserts

#context {
  // All option combinations should work.
  for r in (0%, 1%, 30%, 50%, 99%, 100%, 250%) {
    for o in (true, false) {
      for s in (0%, 40%, 100%, rgb("#ffd166")) {
        let w = measure(pill("k", "v", radius: r, outline: o, secondary: s)).width
        assert(w > 0pt, message: "empty pill for radius " + repr(r))
      }
    }
  }
  // Longer value, wider pill.
  assert(measure(pill("k", "vvvvvv")).width > measure(pill("k", "v")).width)
  // Should scale with the font size.
  let small = measure(text(8pt, pill("k", "v"))).width
  let big = measure(text(16pt, pill("k", "v"))).width
  assert(calc.abs(big / small - 2) < 0.05, message: "pill does not scale with text size")
  // pt and em for height/drop.
  assert(measure(pill("k", "v", height: 16pt, drop: 4pt)).width > 0pt)
  assert(measure(pill("k", "v", height: 1.4em, drop: 0.4em)).width > 0pt)
  // Empty stuff.
  assert(measure(pill("", "")).width > 0pt)
  assert(measure(pill([], [])).width > 0pt)
  assert(measure(pill(none, none)).width > 0pt)
  // The caps use a big font size internally, make sure the line doesn't
  // get taller because of it.
  let plain = measure(par[Ag]).height
  let with-pill = measure(par[Ag #pill("k", "v")]).height
  assert(with-pill - plain < 0.5em.to-absolute(), message: "pill makes the line taller")
  // The pill is drawn in a context block, which has no plain text. A hidden
  // plain-text copy outside it keeps headings' PDF bookmarks complete.
  let tree = repr(pill("KEYTEXT", "VALUETEXT"))
  assert(tree.contains("KEYTEXT") and tree.contains("VALUETEXT"),
    message: "key/value hidden inside context: lost from bookmarks")
  // Same with nested markup: strong around raw.
  let tree = repr(pill([*#raw("RAWTEXT")*], "OTHERTEXT"))
  assert(tree.contains("RAWTEXT") and tree.contains("OTHERTEXT"),
    message: "strong raw key lost from bookmarks")
  [All asserts OK.]
}

= Line breaks

#expect[The left cap is always on the same line as the start of the key, the
right cap on the same line as the end of the value. No cap alone on a line,
no missing caps.]

#for radius in (30%, 100%) [
  == radius: #radius
  #frame(8cm)[
    #for n in range(0, 22) [
      #shift(n) aa bb #pill("Sometimes", long-value, radius: radius) end.
      #v(-0.4em) #line(length: 100%, stroke: 0.2pt + luma(200)) #v(-0.4em)
    ]
  ]
]

== Long key, short value
#frame(6cm)[
  #for n in range(0, 14) [
    #shift(n) aa #pill("a fairly long key that wraps around", "v") end.
    #v(-0.4em) #line(length: 100%, stroke: 0.2pt + luma(200)) #v(-0.4em)
  ]
]

== Single words
#expect[The whole pill moves to the next line.]
#frame(3.5cm)[
  #for n in range(0, 14) [#shift(n) aa #pill("key", "value") bb \ ]
]

= Line starts and ends

#expect[Both caps are there, also when the pill starts a paragraph or ends
right at the margin.]

#frame(6cm)[
  #pill("start", "of paragraph") then text text text text text text text text
  text text text text #pill("mid", "dle") text text text text text text.
]
#v(4pt)
#frame(6cm)[
  #for n in range(0, 12) [#("x" * (14 + n)) #pill("k", "v") z \ ]
]

= Punctuation

#expect[No line starts with a closing bracket or punctuation, no line ends with
an opening bracket.]

#frame(7cm)[
  #for (o, c) in (("(", ")"), ("[", "]"), ("“", "”"), ("«", "»"), ("", "."), ("", ","), ("", ";"), ("", ":"), ("", "!"), ("", "?"), ("", "…")) [
    words words words #o#pill("k", "value here")#c words words words words words words words
  ]
]

#v(6pt)
Adjacent pills: #pill("a", "1")#pill("b", "2")#pill("c", "3") — and with spaces:
#pill("a", "1") #pill("b", "2") #pill("c", "3").

= Justification

#expect[Caps and padding look the same on both sides. Only normal spaces get
stretched.]

#grid(
  columns: (1fr, 1fr),
  gutter: 8mm,
  [
    *ragged*
    #for w in lorem(40).split(" ") [#w #pill("k", "v", radius: 100%) ]
  ],
  [
    *justified*
    #set par(justify: true)
    #for w in lorem(40).split(" ") [#w #pill("k", "v", radius: 100%) ]
  ],
)

#set par(justify: true)
#lorem(25) #pill("justified", "a long pill in a justified paragraph, it should break normally and keep its caps", radius: 100%) #lorem(25)
#set par(justify: false)

= Radius and outline

#expect[0% is square, 100% is a half circle. Outline is the same thickness
everywhere, no steps or thin gaps where the parts meet.]

#table(
  columns: 3,
  stroke: none,
  align: left + horizon,
  [*radius*], [*outline*], [*no outline*],
  ..for r in (0%, 10%, 20%, 30%, 40%, 50%, 75%, 100%, 200%) {
    ([#r], pill("key", "value", radius: r), pill("key", "value", radius: r, outline: false))
  }
)

#expect[No thin vertical line just left of the left cap, at any zoom level.
Check this one in a real PDF viewer (Okular, VS Code), it doesn't show up in
every renderer.]
#for r in (40%, 45%, 50%, 60%, 100%) [#pill("key", "value", radius: r) ]

#text(40pt)[#pill("Left", "Right", radius: 100%)]
#v(2pt)
#text(40pt)[#pill("Left", "Right", radius: 30%)]
#v(2pt)
#text(40pt)[#pill("Left", "Right", radius: 0%)]

#expect[Same space before "Left" and after "Right", and the same on both sides
of the seam.]

= Sizes

#for s in (5pt, 6pt, 8pt, 10pt, 11pt, 14pt, 20pt, 28pt, 48pt) [
  #text(s)[#s: text #pill("env", "prod") text #pill("tag", "round", radius: 100%) text] \
]

= Colours

#expect[Text is readable everywhere: white on dark, black on light.]

#for c in (
  rgb("#1f7a8c"), rgb("#386641"), rgb("#bc4749"), rgb("#6a4c93"), rgb("#000000"),
  rgb("#ffffff"), rgb("#ffd166"), rgb("#f4a261"), luma(128), red, blue, yellow,
) [#pill("key", "value", primary: c) ]

#for s in (0%, 20%, 50%, 90%, 100%) [#pill("secondary", repr(s), secondary: s) ]
#pill("custom", "secondary", primary: rgb("#264653"), secondary: rgb("#e9c46a"))
#pill("cmyk", "colour", primary: cmyk(80%, 20%, 0%, 30%))
#pill("oklch", "colour", primary: oklch(55%, 0.15, 30deg))

= Scripts and fonts

#expect[Caps stay attached also with CJK text, where Unicode would normally
allow a break between any two characters. Emoji covering the outline a bit is
a known limitation.]

#frame(6cm)[
  #pill("ключ", "значение довольно длинное, чтобы перенестись") \
  #pill("κλειδί", "τιμή αρκετά μεγάλη για να αναδιπλωθεί") \
  #pill("中文", "日本語のテキストが長くなるとどうなるか確認します") \
  #pill("キー", "値") #pill("키", "값이 길어지면 줄바꿈이 됩니다 확인해 보세요") \
  #pill("emoji", "🚀 ✅ 🔥") #pill("mixed", "text текст テキスト")
]

#for f in ("Libertinus Serif", "New Computer Modern", "DejaVu Sans Mono") [
  #text(font: f)[#f: text #pill("env", "prod") text #pill("tag", "round", radius: 100%)] \
]

== Right-to-left
#expect[Broken for now, caps and halves end up on the wrong side. Just here to
see what it currently does.]
#text(lang: "ar")[نص #pill("مفتاح", "قيمة") نص] \
#text(lang: "he")[טקסט #pill("מפתח", "ערך") טקסט]

= Content inside pills

#expect[No gaps in the background between different kinds of text (needs Typst 0.15).
Math is the exception: it has no background, known limitation.]

#pill("raw", `let x = 1;`) #pill("math", $x^2 + sqrt(y)$) #pill("emph", [_italic_ and *bold*]) \
#pill("link", link("https://typst.app")[typst.app]) #pill("mixed", [plain `raw` $x$ _it_ *b*]) \
#pill([*bold key*], [value]) #pill(sym.arrow.r, sym.checkmark) #pill("number", 42) \
#pill("sub/super", [H#sub[2]O and x#super[2]]) #pill("smallcaps", smallcaps[Small Caps])

= Pills in other elements

== Heading with #pill("in", "heading")
- List item #pill("in", "list")
- Long list item with a pill that wraps #pill("wraps", "over the end of the line inside a list item")
+ Enum #pill("in", "enum")

/ Term #pill("in", "term"): description

#table(
  columns: (auto, 4cm),
  [cell], [#pill("in", "table")],
  [narrow], [#pill("narrow", "cell that forces the pill to wrap a few times")],
)

Footnote#footnote[Footnote with #pill("in", "footnote").] and a quote:
#quote(block: true)[Quoted #pill("in", "quote") text.]

#figure(rect(width: 2cm, height: 1cm), caption: [Caption with #pill("in", "caption")])

#columns(2)[
  #lorem(30) #pill("columns", "a pill that flows inside a two-column layout and wraps") #lorem(30)
]

#block(fill: luma(235), inset: 8pt)[On a grey background: #pill("bg", "grey")]
#block(fill: black, inset: 8pt)[#text(white)[On black: #pill("bg", "black")]]

== Paragraph settings
#set par(leading: 0.3em)
Tight leading (0.3em): #lorem(10) #pill("tight", "leading lets pills touch neighbouring lines") #lorem(10)

#set par(leading: 1.2em)
Loose leading (1.2em): #lorem(10) #pill("loose", "leading") #lorem(10)
#set par(leading: 0.65em)

#set text(top-edge: "ascender", bottom-edge: "descender")
Custom text edges: #pill("edges", "ascender/descender") text.
#set text(top-edge: "cap-height", bottom-edge: "baseline")

#set text(hyphenate: false)
No hyphenation: #frame(5cm)[#pill("hyphenate", "Supercalifragilisticexpialidocious extraordinarily")]
#set text(hyphenate: auto)

== Narrow frames
#expect[Pills only break at spaces. If the box is narrower than a word the pill
sticks out, that's fine.]
#for w in (1cm, 2cm, 3cm) [
  #frame(w)[#pill("narrow", "frame forcing many breaks")]
  #v(4pt)
]

= Custom height and drop

#for (h, d) in ((1.0em, 0.25em), (1.15em, 0.3em), (1.4em, 0.4em), (1.6em, 0.5em), (14pt, 4pt)) [
  height #repr(h), drop #repr(d): text #pill("k", "value", height: h, drop: d) text \
]

= Mixed styling

#expect[Every pill has the same height and edges as a plain one, whatever the
size or font of the text inside: the band must not shrink or grow with it.]

#let styles = (
  ("plain", [key], [value]),
  ("smallcaps", smallcaps[Key], [value]),
  ("raw", raw("key"), [value]),
  ("mono font", text(font: "DejaVu Sans Mono")[key], [value]),
  ("smaller value", [key], text(size: 0.8em)[small]),
  ("bigger key", [key #text(size: 1.3em)[big]], [value]),
  ("strong / emph", strong[KEY], emph[value]),
  ("strong raw", [*#raw("some-text")*], "some-other-text"),
)
#for (name, k, v) in styles [
  #name: text #pill(k, v) text #pill(k, v, radius: 100%) text \
]
#frame(4cm)[Breaking: #pill(raw("raw key"), text(size: 0.8em)[a smaller value that wraps])]

= Headings with #pill("pill", "in heading")

#expect[The PDF bookmark for this section (and the one above) reads "pill in
heading", not just "Headings with". Check with a PDF viewer's sidebar, or
`qpdf --json tests/tests.pdf | grep in.heading`.]

== Subsection #pill("CM", "P(V) limit") trailing text

== Strong raw #pill([*#raw("some-text")*], "some-other-text") trailing text
